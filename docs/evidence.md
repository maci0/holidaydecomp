# Evidence rules

Record claim, inputs, scope and receipt. See [comparison terms](measurement.md) and [managed verification state](workflow.md).

## Confidence vocabulary

| Label | Meaning |
| --- | --- |
| Observation | Directly read from a named artifact or source revision. |
| Inference | Proposed meaning or ownership consistent with observations. |
| Candidate | Source exists; complete semantics or native byte agreement unestablished. |
| Reproduced | Named check rerun with recorded inputs produced the stated result. |
| Rejected | Bounded hypothesis failed its stated check; does not prove every spelling fails. |
| Unresolved | Required evidence or unique interpretation still missing. |

Native offsets, field widths and form wiring may be observations while names and original ownership remain inferred; never collapse them into one claim.

Source existence or candidate coverage is not emitted linkage. Report linkage as unverified until checked, and keep window overlap separate from percent decompiled.

## A useful receipt

Record target/reference hash, native identity/extent, source revision/fingerprint, toolchain/switches, exact command, result and remaining differences. For masked comparisons, list every excluded operand and its binding evidence. For semantic claims, state modeled inputs, bounds and unmodeled calls.

Examples: [comment-syntax receipt](evidence/comment-syntax.json) (failing and passing controls), [status receipt](../status.json) (build fingerprints and overlap), and [native tests](../tools/test_native_recovery.py) (independently checked contracts).

## Historical evidence

Old notebook entries apply only to their revision; unavailable private probe receipts cannot be called freshly reproduced. Record corrections as new [provenance](provenance.md) entries.

Never transplant archived overlap totals or EXACT labels into [rebrew-functions.toml](../rebrew-functions.toml); current verified state comes from the Rebrew matching/verification workflow.
