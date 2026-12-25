import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";
import { basename, join } from "node:path";

export const SRC_ROOT = "src/main";

const SLICE_UNITS = {
  app: "HOLIDAY BACKGROU DUMMY START SESSION PAUSE ENDE SCHLUSS WASNUN",
  ui: "BAUMENU UBERMENU OPTIONEN HIGHSCOR CREDIT HELP INFOBOXU UIBASE SCHIRM KOMPASS COMMONTX PERFVIEW FRAMES HDKEYS",
  world: "MAP MAPTOOLS BAUEN UEMAP2 REACH",
  objects: "ANIM OBJEKT EREIGN WORLDOBJ TIMEEVNT SABOTAGE",
  economy: "ABRECHNE AUKTION GELDMENU",
  media: "DARSTELL GFX HDTEXT HDVIEW MIDIPLAY SOUND WAVEFX",
  storage: "DATEN DATMENU DATVIEWS GAMELOAD LADEN MONITOR SPANDATA STATEIO",
};
const UNIT_SLICES = new Map(
  Object.entries(SLICE_UNITS).flatMap(([slice, units]) =>
    units.split(" ").map((unit) => [unit, slice] as const),
  ),
);
const TOP_LEVEL_UNIT = /^src\/main\/([^/]+)\.(PAS|DPR)$/i;
const GENERATED_UNITS = new Set(["DATAVAL", "GRAPHICS", "POOLS", "TABLES"]);
const CASE = /\bcase\b[^;]*\bof\b/i;
const STATE_WRITE =
  /\b\w*(?:state|phase|mode|status|step|stage|progress|countdown|timer|pending)\w*(?:\s*\[[^\]]+\])?\s*:=/i;
const NAMED_PROCEDURE =
  /\b(?:procedure|function)\s+(?:\w+\.)?(?:\w+_)?(?:Run|Step|Update|Tick|Handle|Dispatch|Process|Advance|Poll|Start|Begin|Finish|End|Enter|Leave|Exit|Open|Close|Set\w*(?:State|Mode|Phase|Status))\w*/i;
const STRINGS_AND_COMMENTS = /'(?:''|[^'\r\n])*'|\{[^}]*\}|\(\*[\s\S]*?\*\)/g;

export type Candidate = { file: string; signals: string[]; slice: string; lines: number };

export function sliceOf(file: string): string {
  const unit = basename(file)
    .replace(/\.(PAS|DPR)$/i, "")
    .toUpperCase();
  if (unit.startsWith("LAN")) return "network";
  return UNIT_SLICES.get(unit) ?? "unassigned";
}

export function scan(root: string): { all: string[]; candidates: Candidate[] } {
  const tracked = execFileSync("git", ["ls-files", "-z", "--", SRC_ROOT], {
    cwd: root,
    encoding: "utf8",
  });
  const all = [...new Set(tracked.split("\0"))]
    .filter((file) => {
      const match = TOP_LEVEL_UNIT.exec(file);
      if (!match || GENERATED_UNITS.has(match[1].toUpperCase())) return false;
      return match[2].toUpperCase() === "PAS" || match[1].toUpperCase() === "HOLIDAY";
    })
    .sort();
  const candidates: Candidate[] = [];
  for (const file of all) {
    const text = readFileSync(join(root, file), "utf8");
    const code = text.replace(STRINGS_AND_COMMENTS, " ");
    const signals: string[] = [];
    if (CASE.test(code)) signals.push("case");
    if (STATE_WRITE.test(code)) signals.push("state-write");
    if (NAMED_PROCEDURE.test(code)) signals.push("name");
    if (signals.length)
      candidates.push({ file, signals, slice: sliceOf(file), lines: text.split("\n").length });
  }
  return { all, candidates };
}
