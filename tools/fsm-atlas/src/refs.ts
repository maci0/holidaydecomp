import { spawnSync } from "node:child_process";
import { readFileSync, readdirSync, writeFileSync } from "node:fs";
import { basename, join } from "node:path";
import { ATLAS, ROOT } from "./cli";
import { SRC_ROOTS } from "./scan";

// Commit used by Pascal line references.
const REV_FILE = join(ATLAS, "refs-rev.txt");

export type Hunk = { oldStart: number; oldCount: number; newStart: number; newCount: number };

export function parseDiff(diff: string): Map<string, Hunk[]> {
  const out = new Map<string, Hunk[]>();
  let file = "";
  for (const line of diff.split("\n")) {
    if (line.startsWith("--- a/")) file = line.split("/").pop() as string;
    if (line === "--- /dev/null") file = ""; // a new file has no old lines
    const m = /^@@ -(\d+)(?:,(\d+))? \+(\d+)(?:,(\d+))? @@/.exec(line);
    if (!m || !file) continue;
    const hunk = { oldStart: Number(m[1]), oldCount: Number(m[2] ?? 1), newStart: Number(m[3]), newCount: Number(m[4] ?? 1) };
    out.set(file, [...(out.get(file) ?? []), hunk]);
  }
  return out;
}

// New number of an old line. `edited` marks a line the diff replaced or removed.
export function moveLine(hunks: Hunk[], line: number): { line: number; edited: boolean } {
  let offset = 0;
  for (const h of hunks) {
    // A pure insertion is reported at the line it follows.
    const end = h.oldCount === 0 ? h.oldStart + 1 : h.oldStart + h.oldCount;
    if (line >= end) offset += h.newCount - h.oldCount;
    else if (h.oldCount > 0 && line >= h.oldStart) return { line: h.newStart + Math.min(line - h.oldStart, Math.max(h.newCount - 1, 0)), edited: true };
  }
  return { line: line + offset, edited: false };
}

const REF = /(?<![\w.])(\w+\.(?:PAS|DPR)):(\d+(?:(?:-|\.\.|, ?:?| and :?)\d+(?![\w.%]))*)/g;

export function moveRefs(text: string, changes: Map<string, Hunk[]>, edited: string[] = []): string {
  return text.replace(REF, (all: string, file: string, lines: string) => {
    const hunks = changes.get(file);
    if (!hunks) return all;
    return `${file}:${lines.replace(/\d+/g, (n) => {
      const to = moveLine(hunks, Number(n));
      if (to.edited) edited.push(`${file}:${n} -> ${to.line}`);
      return String(to.line);
    })}`;
  });
}

function git(...args: string[]): string {
  const r = spawnSync("git", ["-C", ROOT, ...args], { encoding: "utf8", timeout: 60_000, maxBuffer: 1 << 28 });
  if (r.status !== 0) throw new Error(`git ${args[0]}: ${r.error?.message ?? r.stderr.trim()}`);
  return r.stdout;
}

export function updateRefs(from?: string): void {
  const base = git("rev-parse", "--verify", "--end-of-options", `${from ?? readFileSync(REV_FILE, "utf8").trim()}^{commit}`).trim();
  const head = git("rev-parse", "HEAD").trim();
  const changes = parseDiff(git("diff", "-U0", "--no-renames", "--no-ext-diff", base, head, "--", ...SRC_ROOTS));
  const files = readdirSync(ATLAS, { recursive: true })
    .map(String)
    .filter((f) => /^(data|coverage)\/.*\.json$|^curiosities\.json$/.test(f))
    .map((f) => join(ATLAS, f));
  // The original game models replace some citations in code.
  for (const f of readdirSync(import.meta.dir)) if (/^retail-\w+\.ts$/.test(f)) files.push(join(import.meta.dir, f));
  let updated = 0;
  for (const path of files) {
    const text = readFileSync(path, "utf8");
    const edited: string[] = [];
    const moved = moveRefs(text, changes, edited);
    for (const e of edited) console.log(`review ${basename(path)}: ${e} (the line was edited)`);
    if (moved === text) continue;
    writeFileSync(path, moved);
    updated++;
  }
  writeFileSync(REV_FILE, `${head}\n`);
  console.log(`${changes.size} changed Pascal files, ${updated} definition files updated, now at ${head.slice(0, 9)}`);
}
