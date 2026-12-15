"""Compare C-compiled functions with the Delphi 1 reference bytes.

    compare.py OBJ [--show]

Reads code and public symbols from an OMF object, cuts each function at the
next public, and compares it with the reference procedure named in TARGETS.
A far call's 4 operand bytes are relocated in both images, so they are masked.
"""

import sys
from pathlib import Path

ROOT = next(p for p in Path(__file__).resolve().parents if (p / "rebrew-project.toml").is_file())
sys.path.insert(0, str(ROOT / "tools"))

from cbuild.omf import listing, mask, mask_far_calls, read_omf  # noqa: E402
from decompile import ORIGINAL, logical_segment_bytes  # noqa: E402
from rebrew.formats.ne_analysis import NeImage  # noqa: E402

# Pascal-convention names are upper-cased; value is (NE segment, offset, size).
TARGETS = {
    "GETCALENDARDAY": (6, 0x0382, 21),
    "GETCALENDARMONTH": (6, 0x0397, 21),
    "GETCALENDARYEAR": (6, 0x03AC, 21),
    "GETBYTEBUFFERCOUNT": (6, 0x0C01, 23),
    "CLEARBYTEBUFFER": (6, 0x0C18, 17),
    "ISVALIDPACKEDMAPPOINT": (6, 0x1FC2, 25),
    "GETOPPOSITECARDINALDIRECTION": (22, 0x4BEA, 28),
    "PROJECTOVERVIEWPIXELX": (23, 0x0422, 33),
    "PROJECTOVERVIEWPIXELY": (23, 0x0443, 28),
    "PACKEDMAPPOSITIONSEQUAL": (20, 0x0002, 36),
    "GETCALENDARMONTHNAME": (6, 0x032C, 43),
    "GETROTATEDTILEVARIANT": (17, 0x4BFA, 45),
    "ISREGIONTILECLEAR": (2, 0x1EFA, 51),
    "ADDFINANCEACCOUNTVALUE": (14, 0x1419, 57),
    "CONTROLCONTAINSPOINT": (24, 0x006B, 72),
    "GETACTORBALANCE": (15, 0x0191, 84),
    "RESETMIDIPLAYLIST": (3, 0x37DE, 54),
    "INITIALIZEAUCTIONBIDLIMITS": (21, 0x0373, 51),
    "FREEPLACEMENTLIST": (13, 0x24BD, 68),
    "ENTERCELL": (22, 0x239A, 29),
    "REDRAWTOPMAPROWS": (10, 0x26AE, 26),
    "CLEARMOUSEHISTORYHOLD": (3, 0x399A, 25),
    "WRITEMODEBUTTONSTATES": (2, 0x2FCE, 28),
    "CLEARCOORDINATEQUEUE": (6, 0x0E15, 45),
    "POINTININFOBOXBUTTON": (7, 0x2478, 76),
    "RELEASEBYTEBUFFER": (6, 0x0C29, 25),
    "READCOORDINATEQUEUE": (6, 0x0EAB, 60),
    "INITIALIZECOORDINATEQUEUE": (6, 0x0C82, 45),
    "RESETMODEBUTTONSTATES": (2, 0x2FA9, 37),
    "HASVALIDLISTSELECTION": (24, 0x0409, 40),
    "STOPOVERVIEWHORIZONTALSCROLL": (23, 0x2971, 49),
}


def main() -> int:
    """A public NAME_Vn is variant n of TARGETS[NAME]; a target counts as exact if any variant is."""
    image = NeImage(ORIGINAL)
    candidates = read_omf(Path(sys.argv[1]))
    show = "--show" in sys.argv
    exact, seen = set(), set()
    for cname, (code, relocated, _) in sorted(candidates.items()):
        name = cname.split("_V")[0]
        if name not in TARGETS:
            continue
        seen.add(name)
        seg, offset, size = TARGETS[name]
        want = mask(mask_far_calls(logical_segment_bytes(image, seg)[offset:offset + size]), relocated)
        got = mask(mask_far_calls(code), relocated)
        prefix = next((i for i, (a, b) in enumerate(zip(want, got)) if a != b), min(len(want), len(got)))
        if want == got:
            exact.add(name)
        print(f"{cname:32} {'EXACT' if want == got else 'diff '} delphi {len(want):3} c {len(got):3}"
              f" same-prefix-bytes {prefix:3} positional {sum(a == b for a, b in zip(want, got))}")
        if show and want != got:
            for left, right in zip(listing(want) + [""] * 40, listing(got) + [""] * 40):
                if left or right:
                    print(f"    {left:42} | {right}")
    print(f"exact {len(exact)}/{len(seen)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
