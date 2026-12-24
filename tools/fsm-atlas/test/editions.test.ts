import { expect, test } from "bun:test";
import { readFileSync } from "node:fs";
import { join } from "node:path";
import { ATLAS, ROOT, loadLedger, loadMachines } from "../src/cli";
import { computeCoverage } from "../src/coverage";
import { type Term, modOnlyFile, retailCoverage, retailCuriosities, retailGlossary, retailMachines, validateRetailMachines } from "../src/editions";
import { scan } from "../src/scan";
import type { Curiosity } from "../src/schema";

const modTerms = /\b(?:LAN|HD|WIN32|MULTIPLAYER|BILINGUAL)\b|\b(?:hd[_-]|lan[_-])/i;
const full = loadMachines().machines;
const original = retailMachines(full);
const fullById = new Map(full.map((machine) => [machine.id, machine]));
const originalById = new Map(original.map((machine) => [machine.id, machine]));

test("original models and their overview links exclude the HD and network mod", () => {
  expect(validateRetailMachines(original)).toEqual([]);
  for (const id of ["network-overview", "lan-control", "hd-outline-text", "win32-data-spans"]) {
    expect(fullById.has(id)).toBe(true);
    expect(originalById.has(id)).toBe(false);
  }
  expect(fullById.get("holiday-island")?.states.some((state) => state.machine === "network-overview")).toBe(true);
  expect(originalById.get("holiday-island")?.states.some((state) => state.machine === "network-overview")).toBe(false);
  expect(originalById.get("holiday-island")?.states.some((state) => state.machine === "world-overview")).toBe(true);
  expect(fullById.get("ui-main-shortcuts")?.variables.some((variable) => variable.name === "lanMatch")).toBe(true);
  expect(originalById.get("ui-main-shortcuts")?.variables.some((variable) => variable.name === "lanMatch")).toBe(false);
  expect(original.filter((machine) => modTerms.test(JSON.stringify(machine))).map((machine) => machine.id)).toEqual([]);
});

test("edition coverage, glossary and curiosities use the same original scope", () => {
  const scanned = scan(ROOT);
  const { rows } = loadLedger();
  const fullCoverage = computeCoverage(scanned, rows, full);
  const originalCoverage = retailCoverage(scanned, rows, original);
  expect(fullCoverage.files.some((row) => modOnlyFile(row.file))).toBe(true);
  expect(originalCoverage.errors).toEqual([]);
  expect(originalCoverage.files.some((row) => modOnlyFile(row.file) || Boolean(row.reason && modTerms.test(row.reason)))).toBe(false);
  expect(originalCoverage.files.find((row) => row.file === "src/main/STATEIO.PAS")?.reason).toBe("Owns fixed core read and write traversal and the terrain snapshot payload.");

  const glossary = JSON.parse(readFileSync(join(ATLAS, "glossary.json"), "utf8")) as Term[];
  expect(glossary.some((entry) => entry.term === "LAN host")).toBe(true);
  expect(retailGlossary(glossary).some((entry) => modTerms.test(entry.term) || modTerms.test(entry.meaning))).toBe(false);

  const curiosities = JSON.parse(readFileSync(join(ATLAS, "curiosities.json"), "utf8")) as Curiosity[];
  expect(curiosities.some((entry) => modTerms.test(entry.text))).toBe(true);
  const filtered = retailCuriosities(curiosities, new Set(originalById.keys()));
  expect(filtered.some((entry) => modTerms.test(entry.text))).toBe(false);
  expect(filtered.every((entry) => [entry.machine, ...(entry.machines ?? [])].every((id) => originalById.has(id)))).toBe(true);
});
