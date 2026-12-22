"""Translate Pascal routines that have no C yet, compile them, and keep the ones that match byte for byte.

    uv run python tools/cbuild/convert.py [UNIT ...] [--show NAME]

For every addressed routine of src/main outside src/c, translate.py writes C; each unit's translations are
compiled in one file through the c_build.py pipeline (Borland C++, asmopt, wasm, delphify) with SPLICE
defined, and each routine's code is compared with the original EXE: same length as the span up to the
next routine, same bytes outside relocated positions. Prints one line per routine: EXACT, diff, or the
construct that blocked translation.
"""

from __future__ import annotations

import argparse
import collections
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = next(p for p in Path(__file__).resolve().parents if (p / "rebrew-project.toml").is_file())
sys.path.insert(0, str(ROOT / "tools"))
sys.path.insert(0, str(ROOT / "tools" / "cbuild"))

from c_build import C_ADDRESS, compile_unit  # noqa: E402
from sources import c_sources  # noqa: E402
from decompile import ORIGINAL, logical_segment_bytes  # noqa: E402
from omf import listing, mask, mask_far_calls, read_omf  # noqa: E402
from pascal import Routine  # noqa: E402
from rebrew.formats.ne_analysis import NeImage  # noqa: E402
from oracle import Oracle  # noqa: E402
from sema import Program  # noqa: E402
from translate import Output, Translator, Unsupported  # noqa: E402

PRELUDE = '#include "types.h"\n'
ENTER = 0xC8
PUBLIC_NAME = 32  # Borland C++ keeps the first 32 characters of an identifier
WORK = ROOT / ".scratch" / "convert"


COMPILERS = 4  # compiler containers run at once; each batch has its own file names
MAX_VARIANTS = 64  # choice vectors tried per routine: all of them up to this many, else a sample


def choice_vectors(points: int) -> list[tuple[int, ...]]:
    """Every 0/1 vector over the decision points when they fit MAX_VARIANTS; else all-zero, all-one and
    each single flip of all-zero."""
    if 2 ** points <= MAX_VARIANTS:
        return [tuple((n >> b) & 1 for b in range(points)) for n in range(2 ** points)]
    zero = (0,) * points
    return [zero, (1,) * points] + [zero[:b] + (1,) + zero[b + 1:] for b in range(points)]


def next_case_table(rest: bytes, end: int, after: int) -> bool:
    """True when the bytes after a routine's code, up to the next routine at segment offset `end`, are none or
    that routine's `case` jump table (Delphi places it before the routine): words all inside [end, after),
    the next routine's span."""
    if len(rest) % 2:
        return False
    return all(end <= (rest[k] | rest[k + 1] << 8) < after for k in range(0, len(rest), 2))


def addressed(program: Program) -> list[tuple[str, Routine]]:
    out = []
    for name, unit in program.units.items():
        for r in unit.implementation:
            if isinstance(r, Routine) and r.address is not None:
                out.append((name, r))
    return out


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("units", nargs="*", help="Pascal unit names (default: all)")
    parser.add_argument("--converted", action="store_true",
                        help="translate the routines src/c already has instead: measures the translator where a "
                             "matching C is known to exist")
    parser.add_argument("--show", action="append", default=[], help="print C and listings for this routine")
    args = parser.parse_args()
    done = {int(a, 16) for f in c_sources().values() for a in C_ADDRESS.findall(f.read_text(encoding="latin-1"))}
    oracle = Oracle(WORK / "oracle.json", WORK / "probe")
    program = Program(ROOT / "src" / "main", oracle=oracle)
    routines = addressed(program)
    starts = sorted({r.address for _, r in routines})
    image = NeImage(ORIGINAL)
    segments: dict[int, bytes] = {}

    def reference(address: int) -> bytes:
        seg = address >> 16
        raw = segments.setdefault(seg, logical_segment_bytes(image, seg))
        end = next((a & 0xFFFF for a in starts if a > address and a >> 16 == seg), len(raw))
        return raw[address & 0xFFFF:end]

    def is_far(symbol) -> bool:
        value = symbol.value
        if isinstance(value, Routine) and value.address is not None:
            ref = reference(value.address)
            return ref[-1] == 0xCB or len(ref) >= 3 and ref[-3] == 0xCA
        return True

    WORK.mkdir(parents=True, exist_ok=True)
    blocked: collections.Counter[str] = collections.Counter()
    results: dict[str, int] = collections.Counter()
    by_unit: dict[str, list] = collections.defaultdict(list)
    shared: dict[str, Output] = collections.defaultdict(Output)  # per unit: one struct name per record type
    for unit, r in routines:
        if (r.address in done) != args.converted or args.units and unit not in [u.lower() for u in args.units]:
            continue
        out = shared[unit]
        try:
            first = Translator(program, unit, r, out, is_far)
            first.translate()
            variants = []
            for choices in choice_vectors(first.points):
                variants.append((choices, Translator(program, unit, r, out, is_far, choices).translate(), out))
        except Unsupported as e:
            blocked[str(e)] += 1
            continue
        ref = reference(r.address)
        frame = f"/* FRAME {ref[1] | ref[2] << 8} */\n" if ref and ref[0] == ENTER else ""
        by_unit[unit].append((len(by_unit[unit]), r, variants, frame))
    batches = [(unit, unit.upper(), items) for unit, items in sorted(by_unit.items())]
    def build(batch: tuple) -> dict | str:
        """The batch's compiled routines, or the compiler's output when it rejects the file."""
        unit, stem, items = batch
        structs: dict[str, str] = {}
        externs: dict[str, str] = {}
        body = []
        for k, r, variants, frame in items:
            name = r.header.name.replace(".", "__")
            for v, (_, text, out) in enumerate(variants):
                structs.update(out.structs)
                externs.update(out.externs)
                text = text.replace(f" {name}(", f" CV{k}_{v}(", 1)  # one public per variant
                body.append(f"#ifdef SPLICE\n/* ADDRESS: MAIN {r.address:#010x} */\n{frame}{text}\n#endif\n")
        source = WORK / f"{stem}.c"
        source.write_text(PRELUDE + "\n".join(structs.values()) + "\n" + "\n".join(externs.values()) + "\n\n"
                          + "\n".join(body), encoding="latin-1")
        try:
            return read_omf(compile_unit(ROOT, source, stem.lower(), WORK, ("SPLICE",)))
        except SystemExit as e:
            return str(e)

    built = []
    with ThreadPoolExecutor(COMPILERS) as pool:
        while batches:
            retry = []
            for (unit, stem, items), objects in zip(batches, pool.map(build, batches)):
                if isinstance(objects, str) and len(items) > 1:  # find the routines Borland rejects: each alone
                    retry += [(unit, f"{stem[:5]}{k:03d}", [item]) for k, item in enumerate(items)]
                else:
                    built.append((unit, items, objects))
            batches = retry
    for unit, items, objects in built:
        if isinstance(objects, str):
            errors = [line for line in objects.splitlines() if "rror" in line]
            print(f"  {unit}:{items[0][1].address:#010x} {items[0][1].header.name:40} compile failed: {errors[:1]}")
            blocked["C compile error"] += 1
            continue
        compiled = {k.upper(): v for k, v in objects.items()}
        for k, r, variants, _ in items:
            want = reference(r.address)
            verdict, shown = "diff", None
            for v, (choices, text, _) in enumerate(variants):
                hit = compiled.get(f"CV{k}_{v}")
                if hit is None:
                    continue
                code, relocated, _ = hit
                if shown is None:
                    shown = (text, code)
                head, rest = want[:len(code)], want[len(code):]
                end = (r.address & 0xFFFF) + len(want)
                after = end + len(reference((r.address & ~0xFFFF) | end))
                if len(code) <= len(want) and next_case_table(rest, end, after) \
                        and mask(mask_far_calls(head), relocated) == mask(mask_far_calls(code), relocated):
                    verdict, shown = "EXACT", (text, code)
                    break
            note = ""
            before = max((a for a in starts if a < r.address and a >> 16 == r.address >> 16), default=None)
            if verdict == "EXACT" and "switch (" in shown[0] and before not in done:
                # Delphi puts the jump table before the entry, at the end of the routine before; c_build can
                # link it into a filler only when that routine is C too
                note = f" (jump table: needs the routine at {before:#010x} in C)"
            results[verdict] += 1
            print(f"  {unit}:{r.address:#010x} {r.header.name:40} {verdict}"
                  + (f" (variant {v + 1} of {len(variants)})" if verdict == "EXACT" and v else "") + note)
            if r.header.name in args.show and shown is not None:
                print(shown[0])
                for a, b in zip(listing(want) + [""] * 80, listing(shown[1]) + [""] * 80):
                    if a or b:
                        print(f"      {a:44} | {b}")
    print("blocked:")
    for reason, n in blocked.most_common(25):
        print(f"  {n:4} {reason}")
    print(" ".join(f"{k} {v}" for k, v in results.items()), f"blocked {sum(blocked.values())}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
