#!/usr/bin/env python3
"""emit_chains.py: write the original's resolved far-call operand form into a rebuild.

Original internal far calls store callee offset in-place and chain segment words to the next call site's segment field, with one atype-2 record at the chain head. Reference splits 1973 chains across `(source, target)` pairs; for provable splits (covered chain for `T` + uncovered sibling whose per-node entry-candidate sets intersect in `{T}`: 20 pairs, 23 sibling chains after complete call-head walks; see `.scratch/chain_split.py`, `.scratch/split_pairs.py`, `.scratch/decode-far-segment-words.md`), follow reference boundaries (unmatched nodes get no link); other pairs keep one address-ordered chain.

Writes operand form only (does not rewrite relocations; run `tools/prune_chain_records.py` then `tools/convert_atype2.py` afterward):
    offset word  <- record addend (rule 4)
    segment word <- next node's segment-word field, `next_offset + 2` / `next_site + 3` (rule 3)
    terminal     <- unchanged (`0000`/`FFFF` placeholder)

Caveat: link words use rebuilt addresses (matching original only where layout converged); 1,004 of 1,973 chains lack records and stay unresolved.

Usage:
    python3 tools/emit_chains.py bin/main/HOLIDAY.EXE build/chained.exe
    uv run --frozen python tools/emit_chains.py bin/main/HOLIDAY.EXE build/chained.exe --score
    uv run --frozen python tools/emit_chains.py bin/main/HOLIDAY.EXE build/chained.exe --score --window 32

`--score` compares `raw`, `folded` (`tools/fold_far.py`, temp scratch file), and `chained` against original.
"""

from __future__ import annotations

import argparse
import struct
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(REPO / "tools"))

import decompile as D  # noqa: E402
import fold_far  # noqa: E402
from rebrew.formats import ne_analysis  # noqa: E402

#: Score window (docs/roadmap.md). Gates use 32.
DEFAULT_WINDOW = 16
#: Where the `--score` comparison parks its temporary folded image.
SCRATCH = REPO / ".scratch"


def segment_starts(image: D.Image, out: bytearray) -> list[int]:
    ne = struct.unpack_from("<I", out, 0x3C)[0]
    return [
        struct.unpack_from("<H", out, ne + 0x40 + index * 8)[0] * image.align
        for index in range(len(image.segments))
    ]


def reference_chains(image: D.Image) -> tuple[dict[tuple[int, int], tuple[int, int]],
                                              set[tuple[int, int]], dict[str, int]]:
    """Chain membership in the reference for provable split pairs (20 pairs, 23 sibling chains).

    Mirrors `.scratch/chain_split.py`: walks from each unlinked far-call head via segment words to terminal
    (records never break walks). Selects `(source, T)` pairs with a covered chain plus an uncovered sibling
    whose per-node `entry_point_at` candidate sets intersect in `{T}` (ignoring sibling terminal values).
    """
    # Head records, including chains whose head segment word is not a
    # far call itself (see decompile.chained_head_call_site): without
    # them those chains start at their first call with no record and
    # read as uncovered. Targets are stored 1-based here, as recorded.
    rec = {(segment, site): target + 1
           for (segment, site), target in D.fixup_call_targets(image).items()}

    sites: dict[tuple[int, int], tuple[int, int]] = {}
    for segment in range(len(image.segments)):
        part = image.segments[segment]
        for function in D.discover(part):
            for instruction in D.procedure_body(part, function):
                if instruction.mnemonic not in ("lcall", "ljmp") or len(instruction.operands) < 2:
                    continue
                raw = part.at(instruction.address, 5)
                if len(raw) == 5 and raw[0] == 0x9A:
                    sites[(segment, instruction.address)] = (
                        raw[1] | raw[2] << 8, raw[3] | raw[4] << 8)

    anchors: dict[int, dict[int, int]] = {}
    for (segment, address) in sites:
        anchors.setdefault(segment, {})[address + 3] = address
    predecessor: set[tuple[int, int]] = set()
    for (segment, address), (_offset_word, segment_word) in sites.items():
        following = anchors.get(segment, {}).get(segment_word)
        if following is not None and following != address:
            predecessor.add((segment, following))
    chains: list[list[tuple[int, int]]] = []
    seen: set[tuple[int, int]] = set()
    for head in sorted(key for key in sites if key not in predecessor):
        if head in seen:
            continue
        path: list[tuple[int, int]] = []
        current: tuple[int, int] | None = head
        while current is not None and current not in seen:
            seen.add(current)
            path.append(current)
            following = anchors.get(current[0], {}).get(sites[current][1])
            current = (current[0], following) if following is not None else None
        chains.append(path)

    covered = [path for path in chains if path[0] in rec]
    covered_pairs = {(path[0][0], rec[path[0]]) for path in covered}
    candidates: dict[int, list[int]] = {}

    def entry_candidates(offset: int) -> list[int]:
        if offset not in candidates:
            candidates[offset] = [
                index for index in range(len(image.segments))
                if D.entry_point_at(image.segments[index], offset)
            ]
        return candidates[offset]

    membership: dict[tuple[int, int], tuple[int, int]] = {}
    split_pairs: set[tuple[int, int]] = set()
    siblings = 0
    for path in (item for item in chains if item[0] not in rec):
        common = [set(entry_candidates(sites[node][0])) for node in path]
        shared = set.intersection(*common) if common else set()
        if len(shared) != 1:
            continue
        target = next(iter(shared)) + 1
        pair = (path[0][0], target)
        if pair not in covered_pairs:
            continue
        split_pairs.add(pair)
        siblings += 1
    chain_number = 0
    for path in chains:
        if path[0] in rec:
            pair: tuple[int, int] | None = (path[0][0], rec[path[0]])
        else:
            common = [set(entry_candidates(sites[node][0])) for node in path]
            shared = set.intersection(*common) if common else set()
            pair = (path[0][0], next(iter(shared)) + 1) if len(shared) == 1 else None
        if pair not in split_pairs:
            continue
        chain_number += 1
        for position, node in enumerate(path):
            membership[node] = (chain_number, position)
    return membership, split_pairs, {"pairs": len(split_pairs), "siblings": siblings,
                                     "chains": len(chains), "covered": len(covered)}


def node_groups(image: D.Image) -> tuple[dict[tuple, list[tuple[int, int, int, int | None]]],
                                          set[tuple[int, int]], dict]:
    """Group the image's internal far-call records, for linking and for pruning.

    The reference's own chain boundaries group the records of a proven split
    pair; every other record joins its `(source, target)` group. Groups come
    back sorted (walk order for a chain group, address order otherwise) with
    the record's source offset in slot 1, which is what both writers need.
    """
    membership, split_pairs, structure = reference_chains(
        D.Image(REPO / "original" / "holiday.exe"))
    grouped: dict[tuple, list[tuple[int, int, int, int | None]]] = {}
    skipped = 0
    for segment, atype, rtype, offset, target, _addend in D.relocation_records(image):
        if atype != 3 or rtype != 0 or offset + 4 > len(image.segments[segment].data):
            continue
        entry = membership.get((segment, offset - 1))
        if entry is not None:
            grouped.setdefault(("chain", entry[0]), []).append((segment, offset, 0, entry[1]))
        elif (segment, target) in split_pairs:
            skipped += 1                  # a proven split pair, and no reference chain to place it in
        else:
            grouped.setdefault(("pair", segment, target), []).append((segment, offset, 0, None))
    for key, nodes in grouped.items():
        if key[0] == "chain":
            nodes.sort(key=lambda node: node[3])       # the reference's walk order
        else:
            nodes.sort(key=lambda node: node[1])
    return grouped, split_pairs, {
        "chains": len(grouped),
        "subchains": sum(1 for key in grouped if key[0] == "chain"),
        "split_pairs": structure["pairs"],
        "sibling_chains": structure["siblings"],
        "split_unmatched": skipped,
        "single_node": sum(1 for nodes in grouped.values() if len(nodes) == 1),
    }


def chain(image: D.Image) -> tuple[bytearray, dict]:
    """Return the image with resolved offsets and chain links, and what was written."""
    out = bytearray(image.data)
    starts = segment_starts(image, out)
    grouped, _split_pairs, group_stats = node_groups(image)

    # rule 4 applies to every internal record, wherever its segment word ends up
    offsets_written = 0
    for segment, atype, rtype, offset, _target, addend in D.relocation_records(image):
        if atype != 3 or rtype != 0:
            continue                      # imports: the addend is an ordinal, not an offset
        if offset + 4 > len(image.segments[segment].data):
            continue                      # the segment word is outside the segment
        struct.pack_into("<H", out, starts[segment] + offset, addend)
        offsets_written += 1

    links_written = 0
    for nodes in grouped.values():        # rule 3: sorted groups from node_groups
        start = starts[nodes[0][0]]
        for index, (_segment, offset, _addend, _position) in enumerate(nodes):
            if index + 1 == len(nodes):
                continue                  # terminal: keep the placeholder the file already has
            # `next_offset + 2` is the next node's segment-word field: the record's
            # source offset points at the instruction's operand, so the instruction
            # starts at `offset - 1` and its segment word at `offset + 2`.
            struct.pack_into("<H", out, start + offset + 2, nodes[index + 1][1] + 2)
            links_written += 1
    return out, {
        **group_stats,
        "offsets": offsets_written,
        "links": links_written,
    }


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("source", type=Path, help="the EXE to emit into")
    ap.add_argument("out", type=Path, help="where to write the chained image")
    ap.add_argument("--score", action="store_true",
                    help="print the raw, folded and chained content scores against the original")
    ap.add_argument("--window", type=int, default=DEFAULT_WINDOW,
                    help=f"score window, default {DEFAULT_WINDOW}")
    args = ap.parse_args()

    image = D.Image(args.source)
    data, stats = chain(image)
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_bytes(bytes(data))
    print(
        f"chained {stats['links']} segment words across {stats['chains']} group(s) "
        f"({stats['subchains']} follow the reference's splits, {stats['split_pairs']} proven "
        f"pairs with {stats['sibling_chains']} siblings, {stats['split_unmatched']} node(s) "
        f"left unlinked, {stats['single_node']} single-node) and resolved "
        f"{stats['offsets']} offsets in {args.source} -> {args.out} ({len(data)} bytes)"
    )
    if args.score:
        original = ne_analysis.NeImage(REPO / "original" / "holiday.exe")
        SCRATCH.mkdir(exist_ok=True)
        folded = SCRATCH / "emit-chains-folded.tmp.exe"
        folded_data, _stats = fold_far.fold(image)
        folded.write_bytes(bytes(folded_data))
        try:
            for label, path in (("raw", args.source), ("folded", folded),
                                ("chained", args.out)):
                covered, total = ne_analysis.byte_score(
                    original, ne_analysis.NeImage(path), args.window)
                print(f"{label:7} {covered:,} / {total:,} = "
                      f"{100.0 * covered / total:.2f} % (window {args.window})")
        finally:
            folded.unlink(missing_ok=True)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
