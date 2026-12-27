import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";
import { basename, join } from "node:path";

export const SRC_ROOT = "src/main";
export const SRC_ROOTS = ["src/main", "src/win32", "src/plus"] as const;

const SLICE_UNITS = {
  app: "HOLIDAY BACKGROU DUMMY START SESSION MODEBAR PAUSE ENDE SCHLUSS WASNUN",
  ui: "BAUMENU MAPCURS UBERMENU OPTIONEN HIGHSCOR CREDIT HELP INFOBOXU UIBASE SCHIRM KOMPASS COMMONTX PERFVIEW FRAMES PLUSKEYS ACHIEVE ACHSTORE",
  world: "MAP MAPTOOLS BAUEN UEMAP2",
  objects: "ANIM OBJEKT EREIGN WORLDOBJ TIMEEVNT SABOTAGE",
  economy: "ABRECHNE AUKTION GELDMENU",
  media: "DARSTELL GFX MAPRENDER PLUSTEXT PLUSVIEW MIDIPLAY SOUND WAVEFX",
  storage: "DATEN DATMENU GAMELOAD LADEN MONITOR SPANDATA STATEIO",
};
const UNIT_SLICES = new Map(
  Object.entries(SLICE_UNITS).flatMap(([slice, units]) =>
    units.split(" ").map((unit) => [unit, slice] as const),
  ),
);
const TRACKED_UNIT = /^src\/(?:main|win32|plus(?:\/[^/]+)*)\/([^/]+)\.(PAS|DPR)$/i;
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

export function sourcePathOfUnit(unitFile: string): string {
  const upper = unitFile.toUpperCase();
  if (upper === "SPANDATA.PAS") return `src/win32/${unitFile}`;
  if (upper.startsWith("LAN") && upper.endsWith(".PAS")) return `src/plus/lan/${unitFile}`;
  if (upper === "ACHIEVE.PAS" || upper === "ACHSTORE.PAS") return `src/plus/achievements/${unitFile}`;
  if (/^(?:FRAMES|MAPRENDER|PERFVIEW|PLUSKEYS|PLUSTEXT|PLUSVIEW)\.PAS$/.test(upper)) return `src/plus/${unitFile}`;
  return `${SRC_ROOT}/${unitFile}`;
}

export function scan(root: string): { all: string[]; candidates: Candidate[] } {
  const tracked = execFileSync("git", ["ls-files", "-z", "--", ...SRC_ROOTS], {
    cwd: root,
    encoding: "utf8",
  });
  const all = [...new Set(tracked.split("\0"))]
    .filter((file) => {
      const match = TRACKED_UNIT.exec(file);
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
