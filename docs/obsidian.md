# Obsidian vault

The **repository root** is the vault; GitHub and Obsidian share Markdown and relative links, and `.obsidian/` stays local.

## Open it

1. Run `make vault` from the repo root.
2. In Obsidian, choose **Open folder as vault** → `holidaydecomp`.
3. Open [docs/README.md](README.md).

Requires no community plugins; core backlinks, outgoing links, search, outline and graph work with standard Markdown links.

## Local settings

`make vault` creates `.obsidian/app.json`, `community-plugins.json` and `templates.json` only if absent (preserving existing files), enables relative Markdown links, sets new notes to `docs/`, and creates/targets `docs/assets/` for attachments (tracked only once populated). `.obsidian/` is gitignored; defaults live in [gen_docs_index.py](../tools/gen_docs_index.py).

## Notes and attachments

Keep one topic owner linked from [docs/README.md](README.md). Use [finding template](templates/finding.md) (`make vault` sets Templates folder to `docs/templates`). Link [STATUS.md](../STATUS.md) and managed metadata for current metrics. Keep EXEs, copied artwork, binary dumps and toolchains out of attachments; project diagrams/receipts belong in `docs/assets/` or `docs/evidence/`.

## Check and maintain

```sh
make docs
make docs-check
```

Validates local Markdown destinations and heading anchors (including form indexes), without checking external URLs or launching Obsidian. Update incoming relative links when moving a page.
