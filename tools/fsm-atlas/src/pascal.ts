import { basename } from "node:path";
import { sourcePathOfUnit } from "./scan";
import type { Machine } from "./schema";

export type Routine = {
  unit: string;
  file: string;
  // Declared name, with its class: "TLanPeer.Tick".
  name: string;
  line: number;
  end: number;
  // Routines declared inside this one; their lines and calls belong to it.
  nested: string[];
};

export type ProcedureNode = Omit<Routine, "nested"> & { id: string; machines: string[] };
export type ProcedureGraph = { nodes: ProcedureNode[]; edges: [number, number][] };

// Symbols of the retail builds: German in 1996, English and German in 1997.
export const RETAIL_BUILDS: readonly string[][] = [[], ["EXPANDED", "ENGLISH"], ["EXPANDED", "ERWEITERT"]];
// The Plus build (build.sh), and the same without ENGLISH for the German routines the full atlas covers.
const MOD = ["PLUS", "WIN32"];
export const MOD_BUILDS: readonly string[][] = [[...MOD, "EXPANDED", "ENGLISH"], MOD];

const SKIPPED = /'(?:''|[^'\r\n])*'|\{[^}]*\}|\(\*[\s\S]*?\*\)|\/\/[^\r\n]*/g;
const DIRECTIVE = /^\{\$(IFDEF|IFNDEF|ELSE|ENDIF|DEFINE|UNDEF)\b\s*(\w*)/i;

// Blank out comments, the text of strings and the code one build leaves out. Lines keep their numbers.
export function activeCode(text: string, symbols: Iterable<string> = []): string {
  const defined = new Set(symbols);
  const stack: { on: boolean; outer: boolean }[] = [];
  const blank = (s: string): string => s.replace(/[^\r\n]/g, " ");
  let on = true;
  let out = "";
  let at = 0;
  for (const m of text.matchAll(SKIPPED)) {
    const code = text.slice(at, m.index);
    out += on ? code : blank(code);
    out += on && m[0][0] === "'" ? `'${blank(m[0].slice(2))}'` : blank(m[0]);
    at = m.index + m[0].length;
    const directive = DIRECTIVE.exec(m[0]);
    if (!directive) continue;
    const symbol = directive[2].toUpperCase();
    switch (directive[1].toUpperCase()) {
      case "IFDEF":
      case "IFNDEF":
        stack.push({ on, outer: on });
        on = on && defined.has(symbol) === (directive[1].toUpperCase() === "IFDEF");
        stack[stack.length - 1].on = on;
        break;
      case "ELSE": {
        const top = stack.at(-1);
        if (top) on = top.outer && !top.on;
        break;
      }
      case "ENDIF":
        on = stack.pop()?.outer ?? true;
        break;
      case "DEFINE":
        if (on) defined.add(symbol);
        break;
      default:
        if (on) defined.delete(symbol);
    }
  }
  const rest = text.slice(at);
  return out + (on ? rest : blank(rest));
}

type Token = { text: string; key: string; line: number };
type Body = Routine & { from: number; to: number; locals: Set<string> };
type Unit = {
  name: string;
  tokens: Token[];
  bodies: Body[];
  uses: string[];
  exported: Set<string>;
  // Variable, field and parameter names with their declared types; a name declared twice keeps both.
  types: Map<string, Set<string>>;
  ancestors: Map<string, string>;
};

const ROUTINE = new Set(["PROCEDURE", "FUNCTION", "CONSTRUCTOR", "DESTRUCTOR"]);
const WORD = /^[A-Za-z_]/;

function tokenize(code: string): Token[] {
  const tokens: Token[] = [];
  let line = 1;
  for (const m of code.matchAll(/\n|[A-Za-z_]\w*|\$?\d\w*|:=|[^\s\w]/g)) {
    if (m[0] === "\n") line++;
    else tokens.push({ text: m[0], key: m[0].toUpperCase(), line });
  }
  return tokens;
}

function parseUnit(file: string, code: string): Unit {
  const tokens = tokenize(code);
  const key = (i: number): string => tokens[i]?.key ?? "";
  const name = basename(file).replace(/\.\w+$/, "").toUpperCase();
  const program = /\.DPR$/i.test(file);
  const unit: Unit = { name, tokens, bodies: [], uses: [], exported: new Set(), types: new Map(), ancestors: new Map() };
  const until = (i: number, end: string): number => {
    while (i < tokens.length && key(i) !== end) i++;
    return i;
  };
  const group = (i: number): number => {
    let depth = 0;
    for (; i < tokens.length; i++) {
      if (key(i) === "(" || key(i) === "[") depth++;
      else if ((key(i) === ")" || key(i) === "]") && --depth === 0) return i + 1;
    }
    return i;
  };
  // Type declarations with members run to their own `end`.
  const opensMembers = (i: number): boolean => {
    if (key(i) === "RECORD") return true;
    if (key(i) !== "CLASS" && key(i) !== "OBJECT") return false;
    if (key(i - 1) !== "=" && key(i - 1) !== "PACKED") return false;
    const after = key(i + 1) === "(" ? group(i + 1) : i + 1;
    return key(after) !== ";" && key(after) !== "OF";
  };
  const skipMembers = (i: number): number => {
    let depth = 0;
    for (; i < tokens.length; i++) {
      if (opensMembers(i)) depth++;
      else if (key(i) === "END" && --depth === 0) return i + 1;
    }
    return i;
  };

  for (let i = 0; i < tokens.length; i++) {
    if (key(i) === "USES") {
      const end = until(i, ";");
      for (let j = i + 1; j < end; j++) if (WORD.test(tokens[j].text) && key(j) !== "IN") unit.uses.push(key(j));
    }
    if ((key(i) === "CLASS" || key(i) === "OBJECT") && key(i - 1) === "=" && key(i + 1) === "(") unit.ancestors.set(key(i - 2), key(i + 2));
    if (key(i) !== ":" || !WORD.test(tokens[i + 1]?.text ?? "")) continue;
    const type = key(i + 2) === "." && key(i + 1) !== "ARRAY" ? key(i + 3) : key(i + 1);
    for (let j = i - 1; WORD.test(tokens[j]?.text ?? ""); j -= 2) {
      unit.types.set(key(j), (unit.types.get(key(j)) ?? new Set()).add(type));
      if (key(j - 1) !== ",") break;
    }
  }

  // Header, declarations and statements of the routine whose keyword is at `i`.
  const routine = (i: number, outer: Body | null): number => {
    const start = i++;
    let routineName = tokens[i++]?.text ?? "";
    while (key(i) === ".") {
      routineName += `.${tokens[i + 1].text}`;
      i += 2;
    }
    const locals = new Set<string>();
    const declare = (from: number, to: number): void => {
      for (let j = from; j < to; j++)
        if (WORD.test(tokens[j].text) && (key(j + 1) === "," || key(j + 1) === ":" || key(j + 1) === "=" || (key(j + 1) === ")" && key(j - 1) === ","))) locals.add(key(j));
    };
    if (key(i) === "(") {
      const end = group(i);
      declare(i, end);
      i = end;
    }
    i = until(i, ";") + 1;
    const body: Body = { unit: name, file, name: routineName, line: tokens[start].line, end: tokens[start].line, nested: [], from: start, to: i, locals };
    while (i < tokens.length) {
      const k = key(i);
      if (k === "FORWARD" || k === "EXTERNAL") return until(i, ";") + 1;
      if (ROUTINE.has(k) && key(i - 1) === ";") {
        const nested = tokens[i + 1].text;
        i = routine(i, outer ?? body);
        (outer ?? body).nested.push(nested);
        locals.add(nested.toUpperCase());
      } else if (opensMembers(i)) {
        i = skipMembers(i);
      } else if (k === "BEGIN" || k === "ASM") {
        let depth = 0;
        for (; i < tokens.length; i++) {
          const t = key(i);
          if (key(i - 1) === "." || key(i - 1) === "@") continue;
          if (t === "BEGIN" || t === "ASM" || t === "CASE" || t === "TRY") depth++;
          else if (t === "END" && --depth === 0) break;
        }
        i++;
        break;
      } else {
        declare(i, i + 1);
        i++;
      }
    }
    body.to = i;
    body.end = tokens[Math.min(i, tokens.length) - 1].line;
    if (outer) for (const local of locals) outer.locals.add(local);
    else unit.bodies.push(body);
    return i;
  };

  let implementation = program;
  for (let i = 0; i < tokens.length; ) {
    const k = key(i);
    if (k === "IMPLEMENTATION") {
      implementation = true;
      i++;
    } else if (opensMembers(i)) {
      i = skipMembers(i);
    } else if (ROUTINE.has(k) && key(i - 1) !== "=" && key(i - 1) !== ":") {
      if (implementation) i = routine(i, null);
      else {
        unit.exported.add(key(i + 1));
        i = until(key(i + 2) === "(" ? group(i + 2) : i, ";") + 1;
      }
    } else if (program && k === "BEGIN") {
      const title = tokens[until(0, "PROGRAM") + 1]?.text ?? name;
      unit.bodies.push({ unit: name, file, name: title, line: tokens[i].line, end: tokens[tokens.length - 1].line, nested: [], from: i, to: tokens.length, locals: new Set() });
      break;
    } else i++;
  }
  return unit;
}

// The units of one build by name, and the lines of code it compiles in each file.
export type Build = { units: ReadonlyMap<string, Unit>; code: ReadonlyMap<string, string[]> };

export function parsePascal(files: Iterable<[string, string]>, builds: readonly string[][]): Build[] {
  const texts = [...files];
  return builds.map((symbols) => {
    const units = new Map<string, Unit>();
    const code = new Map<string, string[]>();
    for (const [file, text] of texts) {
      const active = activeCode(text, symbols);
      const unit = parseUnit(file, active);
      units.set(unit.name, unit);
      code.set(file, active.split("\n"));
    }
    return { units, code };
  });
}

function callsOf(body: Body, unit: Unit, units: ReadonlyMap<string, Unit>, classes: ReadonlyMap<string, { unit: Unit; ancestor?: string }>): Set<string> {
  const { tokens } = unit;
  const key = (i: number): string => (i < body.to ? (tokens[i]?.key ?? "") : "");
  const found = new Set<string>();
  const add = (owner: Unit | undefined, name: string): boolean => {
    const hit = owner?.bodies.find((b) => b.name.toUpperCase() === name);
    if (!hit || !owner) return false;
    if (hit.unit !== body.unit || hit.name !== body.name) found.add(`${owner.name}.${hit.name}`);
    return true;
  };
  const method = (type: string | undefined, name: string): boolean => {
    for (let t = type, hops = 0; t && classes.has(t) && hops < 8; hops++) {
      const owner = classes.get(t);
      if (add(owner?.unit, `${t}.${name}`)) return true;
      t = owner?.ancestor;
    }
    return false;
  };
  const self = body.name.includes(".") ? body.name.split(".")[0].toUpperCase() : undefined;
  for (let i = body.from + 1; i < body.to; i++) {
    const k = key(i);
    if (!WORD.test(tokens[i].text) || key(i - 1) === "@" && key(i - 2) === "@") continue;
    if (key(i - 1) === ".") {
      // A cast before the dot: TClass(expression).Method
      if (key(i - 2) !== ")") continue;
      let depth = 0;
      let j = i - 2;
      for (; j > body.from; j--) {
        if (key(j) === ")") depth++;
        else if (key(j) === "(" && --depth === 0) break;
      }
      method(key(j - 1), k);
      continue;
    }
    if (ROUTINE.has(key(i - 1))) continue;
    if (key(i + 1) === "." && WORD.test(tokens[i + 2]?.text ?? "")) {
      const member = key(i + 2);
      const other = body.locals.has(k) ? undefined : units.get(k);
      if (other) {
        add(other, member);
        continue;
      }
      if (k === "SELF") method(self, member);
      else {
        const types = unit.types.get(k);
        if (types?.size === 1) method([...types][0], member);
        else if (classes.has(k)) method(k, member);
      }
    }
    if (body.locals.has(k)) continue;
    if (key(i - 1) === "INHERITED") {
      method(self && classes.get(self)?.ancestor, k);
      continue;
    }
    if (self && method(self, k)) continue;
    if (add(unit, k)) continue;
    for (let u = unit.uses.length - 1; u >= 0; u--) {
      const used = units.get(unit.uses[u]);
      if (used?.exported.has(k)) {
        add(used, k);
        break;
      }
    }
  }
  return found;
}

// Routines and the calls between them, joined over the given builds. A routine passed as a handler counts as called.
export function buildProcedureGraph(builds: readonly Build[], machines: readonly Pick<Machine, "id" | "sources">[]): ProcedureGraph {
  const nodes = new Map<string, ProcedureNode>();
  const owners = new Map<string, string>();
  const calls = new Map<string, Set<string>>();
  for (const { units } of builds) {
    const classes = new Map<string, { unit: Unit; ancestor?: string }>();
    for (const u of units.values())
      for (const b of u.bodies)
        if (b.name.includes(".")) {
          const cls = b.name.split(".")[0].toUpperCase();
          classes.set(cls, { unit: u, ancestor: u.ancestors.get(cls) });
        }
    for (const u of units.values())
      for (const b of u.bodies) {
        const id = `${u.name}.${b.name}`;
        if (!nodes.has(id)) nodes.set(id, { id, unit: b.unit, file: b.file, name: b.name, line: b.line, end: b.end, machines: [] });
        for (const n of [b.name, ...b.nested]) owners.set(`${b.file}\t${n.toUpperCase()}`, id);
        const set = calls.get(id) ?? new Set<string>();
        for (const c of callsOf(b, u, units, classes)) set.add(c);
        calls.set(id, set);
      }
  }
  for (const m of machines)
    for (const s of m.sources) {
      const node = nodes.get(owners.get(`${s.file}\t${s.function.toUpperCase()}`) ?? "");
      if (node && !node.machines.includes(m.id)) node.machines.push(m.id);
    }
  const sorted = [...nodes.values()].sort((a, b) => a.id.localeCompare(b.id));
  const at = new Map(sorted.map((n, i) => [n.id, i]));
  const edges = sorted.flatMap((n, s) =>
    [...(calls.get(n.id) ?? [])].map((c) => [s, at.get(c) as number] as [number, number]).sort((a, b) => a[1] - b[1]),
  );
  return { nodes: sorted, edges };
}

// Citations that do not point at the code their machine describes. A cited line must be compiled in some build and lie in
// a routine of the machine or of a machine its states link to, in a routine that calls one of those, or in a unit's
// initialization.
export function citationErrors(builds: readonly Build[], machines: readonly Machine[]): Map<string, string[]> {
  const graph = buildProcedureGraph(builds, machines);
  const callees = new Map<string, Set<string>>();
  for (const [s, t] of graph.edges) callees.set(graph.nodes[s].id, (callees.get(graph.nodes[s].id) ?? new Set()).add(graph.nodes[t].id));
  const owned = new Map<string, Set<string>>();
  for (const n of graph.nodes) for (const id of n.machines) owned.set(id, (owned.get(id) ?? new Set()).add(n.id));
  const spans = new Map<string, Body[]>();
  for (const { units } of builds) for (const u of units.values()) for (const b of u.bodies) spans.set(b.file, [...(spans.get(b.file) ?? []), b]);
  const out = new Map<string, string[]>();
  for (const m of machines) {
    const near = new Set(m.states.flatMap((s) => (s.machine ? [...(owned.get(s.machine) ?? [])] : [])).concat([...(owned.get(m.id) ?? [])]));
    for (const { from, to, src } of m.transitions) {
      const [unit, line] = (src ?? "").split(":");
      const file = sourcePathOfUnit(unit);
      const n = Number(line);
      const inside = (spans.get(file) ?? []).filter((b) => b.line <= n && n <= b.end).map((b) => `${b.unit}.${b.name}`);
      const compiled = builds.some(({ code }) => /\S/.test(code.get(file)?.[n - 1] ?? ""));
      const related = inside.length ? inside.some((id) => near.has(id) || [...(callees.get(id) ?? [])].some((c) => near.has(c))) : m.sources.some((s) => s.file === file) || [...near].some((id) => id.startsWith(`${unit.split(".")[0]}.`));
      if (compiled && related) continue;
      const why = compiled ? `is in ${inside[0] ?? "no routine"}, which the machine does not name or call from` : "is not compiled in any build";
      out.set(m.id, [...(out.get(m.id) ?? []), `transition ${from} -> ${to}: ${src} ${why}`]);
    }
  }
  return out;
}
