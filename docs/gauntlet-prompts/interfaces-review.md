Summary: check Pascal unit interfaces, uses clauses and shared declarations
Signals: `src/main/*.PAS`, `rebrew-project.toml`

Audit interface/implementation sections for conflicting signatures, duplicate definitions, unnecessary public types, redundant `uses` and mismatched declared owners. Compare params, `var` semantics, signedness, packing, published RTTI names, near/far directives and edition guards across declarations and callers; privatize helpers only with evidence and exact builds.

Prefer the owning unit's declaration over ad hoc casts/aliases. Never move declarations or drop dependencies on style alone (Delphi compile order, cycles, RTTI and init affect bytes). Apply one evidenced change at a time via the generator owner and follow [review index](README.md) verification rules.
