Summary: review stale artifacts, project consistency and verification gates
Signals: `AGENTS.md`, `Makefile`, `build.sh`, `verify.sh`, `docs`, `tools`

Check for stale comments, generated sources, unreferenced build rules, obsolete temporary artifacts and documentation that contradicts current code or verification. Distinguish user files and research inputs from disposable task outputs; remove only known stale or self-created artifacts. Check that status and documentation describe current targets and that skipped checks remain visible.

Review build and verification commands against `rebrew-project.toml` and project rules. Preserve pinned tools, compiler switches, forms, original images, hashes and all acceptance gates. Use `make check`, `make docs-check` after documentation changes, and `make forms` after form-model changes. For code or build changes follow the complete-build checks in the [review index](README.md). Report unavailable reference-dependent checks and any failed command without relabeling them as passes.
