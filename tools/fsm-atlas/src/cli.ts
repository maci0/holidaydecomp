import { existsSync, mkdirSync, readFileSync, readdirSync, writeFileSync } from "node:fs";
import { join, resolve } from "node:path";
import { MOD_BUILDS, RETAIL_BUILDS, citationErrors, parsePascal } from "./pascal";
import { scan, sliceOf, sourcePathOfUnit } from "./scan";
import { type LedgerRow, type Machine, validateMachine } from "./schema";

export const ROOT = resolve(import.meta.dir, "../../..");
export const ATLAS = join(ROOT, "docs/statemachines");

export function pascalDeclarations(text: string, program: boolean): Set<string> {
  const code = text.replace(/'(?:''|[^'\r\n])*'|\{[^}]*\}|\(\*[\s\S]*?\*\)/g, (match) => match.replace(/[^\r\n]+/g, " "));
  if (program) return new Set([...code.matchAll(/^[ \t]*program\s+(\w+)\b/gim)].map((m) => m[1]));
  const implementation = /^[ \t]*implementation\b/im.exec(code);
  if (!implementation) return new Set();
  const bodies = code.slice(implementation.index);
  return new Set([...bodies.matchAll(/^[ \t]*(?:procedure|function|constructor|destructor)\s+(\w+(?:\.\w+)*)\b/gim)].map((m) => m[1]));
}

type PascalFile = { declarations: ReadonlySet<string>; lines: number };

export function indexPascalFiles(files: Iterable<[string, string]>): Map<string, PascalFile> {
  const indexed = new Map<string, PascalFile>();
  for (const [file, text] of files) {
    indexed.set(file, {
      declarations: pascalDeclarations(text, file.endsWith(".DPR")),
      lines: text.replace(/\r?\n$/, "").split(/\r?\n/).length,
    });
  }
  return indexed;
}

export function validatePascalSources(m: Machine, files: ReadonlyMap<string, PascalFile>): string[] {
  const errors: string[] = [];
  for (const source of m.sources) {
    if (source.basis !== "source" || !source.file) continue;
    const file = files.get(source.file);
    if (!file) {
      errors.push(`source file must be a tracked Pascal unit or program: ${source.file}`);
    } else if (!file.declarations.has(source.function)) {
      errors.push(`source declaration not found: ${source.file}: ${source.function}`);
    }
  }
  for (const transition of m.transitions) {
    if (transition.src === undefined) {
      errors.push(`transition ${transition.from} -> ${transition.to} needs a source reference`);
      continue;
    }
    const ref = /^(\w+\.(?:PAS|DPR)):([1-9]\d*)$/.exec(transition.src);
    if (!ref) {
      errors.push(`invalid transition source reference: ${transition.src}`);
      continue;
    }
    const lines = files.get(sourcePathOfUnit(ref[1]))?.lines;
    if (lines === undefined) errors.push(`transition source file not found: ${ref[1]}`);
    else if (Number(ref[2]) > lines) errors.push(`transition source reference past end of file: ${transition.src}`);
  }
  return errors;
}

export const readSources = (files: string[]): [string, string][] => files.map((file) => [file, readFileSync(join(ROOT, file), "utf8")]);

export function loadMachines(sourceFiles = scan(ROOT).all): { machines: Machine[]; errors: string[]; broken: Set<string> } {
  const broken = new Set<string>();
  const machines: Machine[] = [];
  const errors: string[] = [];
  const dataDir = join(ATLAS, "data");
  if (!existsSync(dataDir)) return { machines, errors: ["atlas data directory missing"], broken };
  const texts = readSources(sourceFiles);
  const files = indexPascalFiles(texts);
  for (const slice of readdirSync(dataDir).sort()) {
    for (const f of readdirSync(join(dataDir, slice)).sort()) {
      if (!f.endsWith(".json")) continue;
      const path = `docs/statemachines/data/${slice}/${f}`;
      try {
        const m = JSON.parse(readFileSync(join(ROOT, path), "utf8")) as Machine;
        const errs = validateMachine(m);
        if (m.id !== f.slice(0, -5)) errs.push(`id ${m.id} must equal the file name`);
        if (m.subsystem !== slice) errs.push(`subsystem ${m.subsystem} must equal the directory ${slice}`);
        if (errs.length === 0) errs.push(...validatePascalSources(m, files));
        for (const err of errs) errors.push(`${path}: ${err}`);
        if (errs.length) broken.add(m.id);
        machines.push(m);
      } catch (err) {
        errors.push(`${path}: ${(err as Error).message}`);
      }
    }
  }
  const ids = new Map<string, Machine>();
  for (const m of machines) {
    if (ids.has(m.id)) errors.push(`duplicate machine id ${m.id}`);
    ids.set(m.id, m);
  }
  const root = ids.get("holiday-island");
  if (root?.level !== 0 || root.parent !== null) errors.push("holiday-island must be the level 0 root");
  for (const m of machines) {
    if (m.id !== "holiday-island") {
      const parent = m.parent && ids.get(m.parent);
      if (!parent) errors.push(`${m.id}: parent ${m.parent} does not exist`);
      else if (parent.level >= m.level) errors.push(`${m.id}: parent ${m.parent} must have a lower level`);
    }
    for (const s of m.states ?? []) {
      if (s.machine && !ids.has(s.machine)) errors.push(`${m.id}: state ${s.id} links to missing machine ${s.machine}`);
    }
  }
  for (const [id, list] of citationErrors(parsePascal(texts, [...RETAIL_BUILDS, ...MOD_BUILDS]), machines.filter((m) => !broken.has(m.id)))) {
    for (const err of list) errors.push(`docs/statemachines/data/${ids.get(id)?.subsystem}/${id}.json: ${err}`);
    broken.add(id);
  }
  return { machines, errors, broken };
}

export function loadLedger(): { rows: LedgerRow[]; errors: string[] } {
  const rows: LedgerRow[] = [];
  const errors: string[] = [];
  const dir = join(ATLAS, "coverage");
  if (!existsSync(dir)) return { rows, errors };
  for (const f of readdirSync(dir).sort()) {
    if (!f.endsWith(".json")) continue;
    try {
      const entries = JSON.parse(readFileSync(join(dir, f), "utf8")) as LedgerRow[];
      if (!Array.isArray(entries)) throw new Error("expected an array");
      for (const row of entries) {
        if (typeof row?.file !== "string") {
          errors.push(`coverage/${f}: row needs a file`);
        } else {
          if (sliceOf(row.file) !== f.slice(0, -5)) errors.push(`coverage/${f}: ${row.file} belongs to ${sliceOf(row.file)}`);
          rows.push(row);
        }
      }
    } catch (err) {
      errors.push(`coverage/${f}: ${(err as Error).message}`);
    }
  }
  return { rows, errors };
}

if (import.meta.main) {
  const cmd = process.argv[2];
  if (cmd === "scan") {
    const { all, candidates } = scan(ROOT);
    const out = join(ROOT, ".scratch/fsm/candidates");
    mkdirSync(out, { recursive: true });
    const bySlice = new Map<string, typeof candidates>();
    for (const c of candidates) bySlice.set(c.slice, [...(bySlice.get(c.slice) ?? []), c]);
    for (const [slice, list] of [...bySlice].sort()) {
      writeFileSync(join(out, `${slice}.tsv`), `${list.map((c) => `${c.file}\t${c.signals.join(",")}\t${c.lines}`).join("\n")}\n`);
      console.log(`${slice}\t${list.length} files\t${list.reduce((a, c) => a + c.lines, 0)} lines`);
    }
    console.log(`${candidates.length} candidates of ${all.length} source files`);
  } else if (cmd === "validate") {
    const only = process.argv[3];
    const { machines, errors } = loadMachines();
    const shown = only ? errors.filter((e) => e.includes(`/data/${only}/`) || !e.includes("/data/")) : errors;
    for (const e of shown) console.error(e);
    console.log(`${machines.length} machines, ${shown.length} errors`);
    process.exit(shown.length ? 1 : 0);
  } else if (cmd === "refs") {
    const { updateRefs } = await import("./refs");
    updateRefs(process.argv[3]);
  } else {
    const { main } = await import("./build");
    await main(cmd, process.argv.slice(3));
  }
}
