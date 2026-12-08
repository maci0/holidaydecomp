Summary: check Pascal unit interfaces, uses clauses and shared declarations
Signals: `src/main/*.PAS`, `tools/pascal_templates`, `rebrew-project.toml`

Review interface and implementation sections for conflicting signatures, scattered or duplicate definitions, unnecessary public types, redundant `uses` dependencies and symbols whose declared owner disagrees with observed storage or native unit evidence. Compare parameters, `var` semantics, signedness, record packing, published RTTI names, near/far directives and edition guards across declarations and callers. Keep private helpers private only when evidence and exact builds support it.

Prefer the owning unit's existing declaration over ad hoc casts or aliases. Do not move declarations or remove dependencies based only on style: Delphi compilation order, interface cycles, RTTI and initialization can affect output. Make one evidenced change at a time through the generator owner and apply the [review index](README.md) verification requirements.
