Summary: review stale artifacts, project consistency and verification gates
Signals: `AGENTS.md`, `Makefile`, `build.sh`, `verify.sh`, `docs`, `tools`

Audit stale comments, generated sources, unreferenced build rules, obsolete temp artifacts and docs contradicting code/verification. Separate user/research inputs from disposable outputs; delete only confirmed stale or self-created artifacts. Ensure status/docs reflect current targets and report skipped checks visibly.

Verify build/check commands against `rebrew-project.toml` and project rules; preserve pinned tools, switches, forms, originals, hashes and gates. Run `make check` (`make docs-check` for docs, `make forms` for form-model edits) and [review index](README.md) build checks for code/build edits. Never relabel skipped or failed checks as passes.
