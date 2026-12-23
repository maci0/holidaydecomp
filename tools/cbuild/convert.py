"""Translate Pascal routines that have no C yet, compile them, and keep the ones that match byte for byte.

    uv run python tools/cbuild/convert.py [UNIT ...] [--show NAME]

For every addressed routine of src/main outside src/c, translate.py writes C; each unit's translations are
compiled in one file through the c_build.py pipeline (Borland C++, asmopt, wasm, delphify) with SPLICE
defined, and each routine's code is compared with the original EXE: the same bytes outside relocated
positions, up to the return. Prints one line per routine: EXACT, diff, or the
construct that blocked translation.
"""

from __future__ import annotations

import argparse
import collections
import difflib
import itertools
import math
import re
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


COMPILERS = 8  # compiler containers run at once; each batch has its own file names
UNMERGED = "/* -O- */"  # ends the text of a variant compiled without -O
BATCH_CODE = 24000  # bytes of original code times variants per compiled file
MAX_CODE = 48000  # and per routine
MAX_VARIANTS = 64  # choice vectors tried per routine: all of them up to this many, else a sample


def choice_vectors(points: list[tuple[int, str]]) -> tuple[list[tuple[int, ...]], list[tuple[int, ...]]]:
    """Choice vectors over decision points (option count, kind): every combination that spells a kind alike throughout,
    then all the others when they fit MAX_VARIANTS, else all-zero with one point changed."""
    kinds: dict[str, int] = {}
    for n, kind in points:
        kinds[kind] = max(n, kinds.get(kind, 0))  # a point with fewer options takes its last one (see choose)
    alike = [tuple(dict(zip(kinds, pick))[kind] for _, kind in points)
             for pick in itertools.product(*map(range, kinds.values()))]
    if math.prod(n for n, _ in points) <= MAX_VARIANTS:
        others = list(itertools.product(*(range(n) for n, _ in points)))
    else:
        zero = (0,) * len(points)
        others = [zero[:b] + (k,) + zero[b + 1:] for b, (n, _) in enumerate(points) for k in range(1, n)]
    return alike, [v for v in others if v not in set(alike)]


def code_length(code: bytes) -> int:
    """The length up to and including the first return: Delphi and Borland code here has only one."""
    size = 0
    for line in listing(code):
        encoded, op = line.split()[:2]
        size += len(encoded) // 2
        if op in ("ret", "retf"):
            return size
    return len(code)


def mnemonics(code: bytes) -> list[str]:
    """The listing without operand bytes, jump targets or data addresses, to compare spellings."""
    return [re.sub(r"^(j\w+|l?call) .*|\[0x\w+\]|\[0\]", r"\1", " ".join(line.split()[1:])) for line in listing(code)]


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
        return raw[address & 0xFFFF:end] + (b"\0\0" if end == len(raw) else b"")  # the file drops a segment's last zeros

    def literals(address: int):
        """text -> offset of the string constant Delphi put between the previous routine's code and address"""
        seg, at = address >> 16, address & 0xFFFF
        reference(address)
        before = max((a & 0xFFFF for a in starts if a < address and a >> 16 == seg), default=0)
        region = segments[seg][before:at]
        def find(text: str) -> int | None:
            k = region.rfind(bytes([len(text)]) + text.encode("latin-1")) if text else -1
            return before + k if k >= 0 else None
        return find

    def is_far(symbol) -> bool:
        value = symbol.value
        if isinstance(value, Routine) and value.address is not None:
            # the first return: the next routine's jump table may follow the code
            return next((op == "retf" for x in listing(reference(value.address))
                         if (op := x.split()[1]) in ("ret", "retf")), True)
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
            first = Translator(program, unit, r, out, is_far, literal=literals(r.address))
            first.translate()
            variants = []
            alike, single = choice_vectors(first.points)
            for vectors in (alike, single):
                spelled = [(c, Translator(program, unit, r, out, is_far, c, literals(r.address)).translate(), out) for c in vectors]
                if any(" else " in text or "goto" in text or "for (;;)" in text for _, text, _ in spelled):
                    # Borland's -O merges equal arm tails and threads jumps
                    spelled += [(c, f"{text}\n{UNMERGED}", o) for c, text, o in spelled]
                seen = {text for _, text, _ in variants}
                for spelling in spelled:
                    if spelling[1] not in seen:
                        seen.add(spelling[1])
                        variants.append(spelling)
        except Unsupported as e:
            blocked[str(e)] += 1
            continue
        ref = reference(r.address)
        del variants[max(1, MAX_CODE // max(1, len(ref))):]
        frame = f"/* FRAME {ref[1] | ref[2] << 8} */\n" if ref and ref[0] == ENTER else ""
        by_unit[unit].append((len(by_unit[unit]), r, variants, frame))
    batches = []
    for unit, items in sorted(by_unit.items()):  # one object holds under 64K of code
        size = BATCH_CODE
        for item in items:
            code = len(reference(item[1].address)) * len(item[2])
            if size + code > BATCH_CODE:
                batches.append((unit, f"{unit.upper()[:6]}{len(batches):02d}", []))
                size = 0
            batches[-1][2].append(item)
            size += code
    refusals: dict[tuple[str, str], str] = {}

    def build(batch: tuple) -> dict | str:
        """The batch's compiled routines, or the compiler's output when it rejects the file. Spellings an error names
        are dropped and the rest compiled again."""
        unit, stem, items = batch
        structs: dict[str, str] = {}
        externs: dict[str, str] = {}
        bodies: dict[str, str] = {}
        for k, r, variants, frame in items:
            name = r.header.name.replace(".", "__")
            chain = "" if "('case', " in repr(r.body) else "/* IF CHAIN */\n"  # asmopt.py may not make one a `case`
            for v, (_, text, out) in enumerate(variants):
                structs.update(out.structs)
                externs.update(out.externs)
                text = text.replace(f" {name}(", f" CV{k}_{v}(", 1)  # one public per variant
                unmerged = text.endswith(UNMERGED)
                body = f"#ifdef SPLICE\n/* ADDRESS: MAIN {r.address:#010x} */\n{chain}{frame}{text}\n#endif\n"
                bodies[f"CV{k}_{v}"] = f"#pragma option -O-\n{body}#pragma option -O\n" if unmerged else body
        work = WORK / stem.lower()  # its own directory
        work.mkdir(exist_ok=True)
        source = work / f"{stem}.c"
        while True:
            source.write_text(PRELUDE + "\n".join(structs.values()) + "\n" + "\n".join(externs.values()) + "\n\n"
                              + "\n".join(bodies.values()), encoding="latin-1")
            try:
                return read_omf(compile_unit(ROOT, source, stem.lower(), work, ("SPLICE",), WORK / "listings"))
            except SystemExit as e:
                rejected = {n for line in str(e).splitlines() if "rror" in line or "FRAME" in line
                            for n in re.findall(r"\bCV\d+_\d+\b", line)} & set(bodies)
                if not rejected or len(rejected) == len(bodies):
                    return str(e)
                for n in rejected:
                    del bodies[n]
                    refusals[n, stem] = next(x.strip() for x in str(e).splitlines() if re.search(rf"\b{n}\b", x))

    built = []
    with ThreadPoolExecutor(COMPILERS) as pool:
        while batches:
            retry = []
            for (unit, stem, items), objects in zip(batches, pool.map(build, batches), strict=True):
                if isinstance(objects, str) and len(items) > 1:  # find the routines Borland rejects: each alone
                    retry += [(unit, f"{stem[-2:]}R{k:03d}", [item]) for k, item in enumerate(items)]
                else:
                    built.append((unit, stem, items, objects))
            batches = retry
    for unit, stem, items, objects in built:
        if isinstance(objects, str):
            errors = [line for line in objects.splitlines() if "rror" in line]
            print(f"  {unit}:{items[0][1].address:#010x} {items[0][1].header.name:40} compile failed: {(errors or objects.splitlines())[:1]}")
            blocked["C compile error"] += 1
            continue
        compiled = {k.upper(): v for k, v in objects.items()}
        for k, r, variants, _ in items:
            want = reference(r.address)
            verdict, shown, closest = "diff", None, -1.0
            for v, (choices, text, _) in enumerate(variants):
                hit = compiled.get(f"CV{k}_{v}")
                if hit is None:
                    continue
                code, relocated, _ = hit
                code = code[:code_length(code)]  # the next variant's jump table may follow
                if shown is None or (r.header.name in args.show or args.show == ["all"]):  # show the spelling closest to the original
                    likeness = difflib.SequenceMatcher(None, mnemonics(want), mnemonics(code), False).ratio()
                    if likeness > closest:
                        shown, closest = (text, code), likeness
                # Delphi's only return ends the code; the next routine's jump table or constants may follow it
                head = want[:len(code)]
                if len(code) <= len(want) and mask(mask_far_calls(head), relocated) == mask(mask_far_calls(code), relocated):
                    verdict, shown = "EXACT", (text, code)
                    break
            if shown is None:
                verdict = "rejected"  # the compiler or asmopt refused every spelling
            results[verdict] += 1
            print(f"  {unit}:{r.address:#010x} {r.header.name:40} {verdict}"
                  + (f" (variant {v + 1} of {len(variants)})" if verdict == "EXACT" and v else ""))
            if shown is None:
                print(f"      {refusals.get((f'CV{k}_0', stem), '')}")
            if (r.header.name in args.show or args.show == ["all"]) and shown is not None:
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
