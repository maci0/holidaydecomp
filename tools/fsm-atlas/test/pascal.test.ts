import { expect, test } from "bun:test";
import { loadMachines, readSources } from "../src/cli";
import { modOnlyFile, retailMachines, validateRetailCitations } from "../src/editions";
import { buildKnowledgeGraph, withProcedures } from "../src/graph";
import { RETAIL_BUILDS, activeCode, buildProcedureGraph, citationErrors, parsePascal } from "../src/pascal";
import { scan } from "../src/scan";
import { ROOT } from "../src/cli";
import type { Machine } from "../src/schema";

const ALPHA = `unit ALPHA;
interface
uses BETA;
type
  TBase = class
    procedure Stop;
  end;
  TChild = class(TBase)
    Handler: procedure of object;
    procedure Run;
  end;
procedure Open(Mode: Integer);
implementation
var
  Child: TChild;
procedure TBase.Stop;
begin
end;
procedure TChild.Run;
var
  Close: Integer;
  procedure Inner;
  begin
    BETA.Close;
  end;
begin
  Close := 1; { Shared('x') }
  case Close of
    1: begin Inner; Stop; end;
  end;
end;
procedure Open(Mode: Integer);
begin
{$IFDEF ENGLISH}
  Shared('BETA.Close');
{$ELSE}
  Child.Run;
{$ENDIF}
  TChild(nil).Stop;
end;
end.
`;
const BETA = `unit BETA;
interface
procedure Shared(const S: string);
procedure Close;
implementation
procedure Shared(const S: string); begin end;
procedure Close; begin Hidden end;
initialization
  Close;
end.
`;
const files: [string, string][] = [
  ["src/main/ALPHA.PAS", ALPHA],
  ["src/main/BETA.PAS", BETA],
];
const lineOf = (text: string, part: string): number => text.slice(0, text.indexOf(part)).split("\n").length;

function calls(symbols: string[]): string[] {
  const { nodes, edges } = buildProcedureGraph(parsePascal(files, [symbols]), []);
  return edges.map(([s, t]) => `${nodes[s].id} > ${nodes[t].id}`);
}

test("a build leaves out inactive code, comments and strings but keeps line numbers", () => {
  const code = activeCode("a {b}\n{$IFDEF X}\nc 'd'\n{$ELSE}\ne\n{$ENDIF}\nf", ["X"]);
  expect(code.split("\n").map((l) => l.trim())).toEqual(["a", "", "c ' '", "", "", "", "f"]);
  expect(activeCode("{$IFNDEF X}{$IFDEF Y}a{$ELSE}b{$ENDIF}{$ELSE}c{$ENDIF}").trim()).toBe("b");
});

test("calls resolve through units, variables, casts, ancestors and nested routines, per build", () => {
  const always = ["ALPHA.TChild.Run > ALPHA.TBase.Stop", "ALPHA.TChild.Run > BETA.Close"];
  expect(calls([]).sort()).toEqual(["ALPHA.Open > ALPHA.TBase.Stop", "ALPHA.Open > ALPHA.TChild.Run", ...always]);
  expect(calls(["ENGLISH"]).sort()).toEqual(["ALPHA.Open > ALPHA.TBase.Stop", "ALPHA.Open > BETA.Shared", ...always]);
});

test("routines cover their nested routines and nothing beyond their end", () => {
  const { nodes } = buildProcedureGraph(parsePascal(files, RETAIL_BUILDS), []);
  const run = nodes.find((n) => n.id === "ALPHA.TChild.Run");
  expect([run?.line, run?.end]).toEqual([lineOf(ALPHA, "procedure TChild.Run;"), lineOf(ALPHA, "procedure Open(Mode: Integer);\nbegin") - 1]);
  expect(nodes.some((n) => n.name === "Inner")).toBe(false);
});

test("a citation outside the machine's code is an error", () => {
  const machine = (src: string): Machine => ({
    id: "m", title: "M", level: 2, parent: null, subsystem: "app", kind: "fsm", summary: "Test.",
    sources: [{ file: "src/main/BETA.PAS", function: "Close", basis: "source" }],
    variables: [], events: [], initial: "a", states: [{ id: "a", label: "A", doc: "A." }],
    transitions: [{ from: "a", to: "a", src, doc: "Step." }],
  });
  const builds = parsePascal(files, RETAIL_BUILDS);
  const check = (src: string): string[] => citationErrors(builds, [machine(src)]).get("m") ?? [];
  expect(check(`BETA.PAS:${lineOf(BETA, "procedure Close; begin")}`)).toEqual([]);
  expect(check(`BETA.PAS:${lineOf(BETA, "initialization") + 1}`)).toEqual([]);
  expect(check(`ALPHA.PAS:${lineOf(ALPHA, "BETA.Close;")}`)).toEqual([]);
  expect(check(`BETA.PAS:${lineOf(BETA, "procedure Shared(const S: string); begin")}`)[0]).toContain("is in BETA.Shared");
  expect(check(`ALPHA.PAS:${lineOf(ALPHA, "{$ELSE}")}`)[0]).toContain("not compiled in any build");
});

test("the original game's graph reaches every modeled procedure and no mod code", () => {
  const { all } = scan(ROOT);
  const retail = retailMachines(loadMachines(all).machines);
  const builds = parsePascal(readSources(all.filter((f) => !modOnlyFile(f))), RETAIL_BUILDS);
  expect(validateRetailCitations(retail, builds)).toEqual([]);
  const { nodes, edges } = buildProcedureGraph(builds, retail);
  expect(nodes.length).toBeGreaterThan(1300);
  expect(edges.length).toBeGreaterThan(2400);
  expect(nodes.filter((n) => n.unit.startsWith("LAN") || n.unit === "PLUSVIEW")).toEqual([]);
  for (const m of retail)
    for (const s of m.sources) if (s.basis === "source") expect(nodes.some((n) => n.file === s.file && n.machines.includes(m.id))).toBe(true);
  const base = buildKnowledgeGraph(retail, []);
  const graph = withProcedures(base, { nodes: nodes.map((n) => ({ ...n, slice: "app" })), edges });
  expect(graph.nodes.length).toBe(retail.length + nodes.length);
  expect(graph.edges.every((e) => graph.nodes[e.s] && graph.nodes[e.t])).toBe(true);
  expect(graph.edges.filter((e) => e.k === "models").length).toBe(nodes.reduce((a, n) => a + n.machines.length, 0));
}, 30_000);
