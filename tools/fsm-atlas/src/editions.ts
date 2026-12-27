import { computeCoverage, isHub } from "./coverage";
import { type Build, citationErrors } from "./pascal";
import { retail as app } from "./retail-app";
import { retail as economy } from "./retail-economy";
import { retail as media } from "./retail-media";
import { retail as objects } from "./retail-objects";
import { retail as storage } from "./retail-storage";
import { retail as ui } from "./retail-ui";
import { retail as world } from "./retail-world";
import { type Curiosity, type Machine, validateMachine } from "./schema";

export type Term = { term: string; meaning: string };

const PROJECT = new Map<string, (machine: Machine) => Machine | null>([
  ["app", app],
  ["economy", economy],
  ["media", media],
  ["objects", objects],
  ["storage", storage],
  ["ui", ui],
  ["world", world],
]);

export function modOnlyFile(file: string): boolean {
  return /^src\/(?:win32|plus)\//.test(file) ||
    /(?:^|\/)(?:LAN\w*|FRAMES|MAPRENDER|PLUSKEYS|PLUSTEXT|PLUSVIEW|HDKEYS|HDTEXT|HDVIEW|PERFVIEW|SPANDATA|ACHIEVE|ACHSTORE)\.PAS$/i.test(file);
}

export function retailMachines(machines: Machine[]): Machine[] {
  const projected = machines.flatMap((original) => {
    if (original.subsystem === "network") return [];
    const copy = structuredClone(original);
    const project = PROJECT.get(copy.subsystem);
    const m = project ? project(copy) : copy;
    if (!m) return [];
    m.sources = m.sources.filter((s) => !s.file || !modOnlyFile(s.file));
    if (m.id === "holiday-island") {
      m.notes = [
        "The steps on this page navigate the atlas. They do not run the game. Source links point to the code behind each topic.",
        "The reconstructed German and English Win16 editions are the basis for these diagrams.",
      ];
    }
    return [m];
  });

  const ids = new Set(projected.map((m) => m.id));
  for (const m of projected) {
    if (isHub(m.id)) {
      // Overview states exist to navigate to the model they link to.
      const removed = new Set(m.states.filter((s) => s.machine && !ids.has(s.machine)).map((s) => s.id));
      m.states = m.states.filter((s) => !removed.has(s.id));
      m.transitions = m.transitions.filter((t) => !removed.has(t.from) && !removed.has(t.to));
      const events = new Set(m.transitions.map((t) => t.event));
      m.events = m.events.filter((e) => events.has(e.id));
    } else {
      for (const s of m.states) if (s.machine && !ids.has(s.machine)) delete s.machine;
    }
  }
  return projected;
}

export function validateRetailCitations(machines: Machine[], builds: readonly Build[]): string[] {
  return [...citationErrors(builds, machines)].flatMap(([id, errors]) => errors.map((error) => `original/${id}: ${error}`));
}

export function validateRetailMachines(machines: Machine[]): string[] {
  const byId = new Map(machines.map((m) => [m.id, m]));
  return machines.flatMap((m) => {
    const errors = validateMachine(m);
    const parent = m.parent && byId.get(m.parent);
    if (m.id !== "holiday-island" && (!parent || parent.level >= m.level)) {
      errors.push(`parent ${m.parent} must exist at a lower level`);
    }
    for (const state of m.states) {
      if (state.machine && !byId.has(state.machine)) errors.push(`state ${state.id} links to missing machine ${state.machine}`);
    }
    for (const transition of m.transitions) {
      if (!transition.src) errors.push(`transition ${transition.from} -> ${transition.to} needs a source reference`);
      else if (modOnlyFile(transition.src.split(":")[0])) errors.push(`transition cites mod-only source ${transition.src}`);
    }
    return errors.map((error) => `original/${m.id}: ${error}`);
  });
}

export function retailCoverage(
  scanned: Parameters<typeof computeCoverage>[0],
  rows: Parameters<typeof computeCoverage>[1],
  machines: Machine[],
): ReturnType<typeof computeCoverage> {
  const ids = new Set(machines.map((m) => m.id));
  const excluded = new Set(rows.filter((row) => row.machine && !ids.has(row.machine)).map((row) => row.file));
  const include = (file: string): boolean => !modOnlyFile(file) && !excluded.has(file);
  const retailRows = rows.filter((row) => include(row.file)).map((row) => row.file === "src/main/MONITOR.PAS"
    ? { ...row, reason: "Handles the game save stream, terrain export and news playback." }
    : row);
  return computeCoverage({
    all: scanned.all.filter(include),
    candidates: scanned.candidates.filter((candidate) => include(candidate.file)),
  }, retailRows, machines);
}

export function retailGlossary(terms: Term[]): Term[] {
  return terms.filter(({ term }) => !/\b(?:LAN|HD)\b/.test(term)).map((entry) => ({
    ...entry,
    meaning: entry.meaning.replace("such as ENGLISH or PLUS", "such as ENGLISH"),
  }));
}

export function retailCuriosities(curiosities: Curiosity[], ids: ReadonlySet<string>): Curiosity[] {
  return curiosities.filter((c) => ids.has(c.machine)).map((c) => ({
    ...c,
    machines: c.machines?.filter((id) => ids.has(id)),
    text: c.text.replace(" for company 1 outside LAN matches", " for company 1"),
  }));
}
