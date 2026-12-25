import {
  cpSync,
  existsSync,
  mkdirSync,
  readFileSync,
  readdirSync,
  rmSync,
  writeFileSync,
} from "node:fs";
import { dirname, join } from "node:path";
import { ATLAS, ROOT, loadLedger, loadMachines, readSources } from "./cli";
import {
  type CoverageReport,
  computeCoverage,
  coverageMarkdown,
  coverageSvg,
} from "./coverage";
import {
  atlasSvg,
  curiositiesMarkdown,
  functionsMarkdown,
  glossaryMarkdown,
  indexMarkdown,
  machineMarkdown,
  questionsMarkdown,
  sliceMarkdown,
} from "./docs";
import {
  type Term,
  retailCoverage,
  retailCuriosities,
  retailGlossary,
  modOnlyFile,
  retailMachines,
  validateRetailCitations,
  validateRetailMachines,
} from "./editions";
import {
  type KnowledgeGraph,
  type ProcedureData,
  buildKnowledgeGraph,
  withProcedures,
} from "./graph";
import {
  type Build,
  MOD_BUILDS,
  RETAIL_BUILDS,
  buildProcedureGraph,
  parsePascal,
} from "./pascal";
import { scan, sliceOf } from "./scan";
import { type Curiosity, type Machine, validateCuriosities } from "./schema";
import {
  type LayoutNode,
  chartData,
  settledLayout,
  unitOf,
} from "./site/graph-layout";
import { renderSvg } from "./svg";

function loadGlossary(): Term[] {
  const path = join(ATLAS, "glossary.json");
  if (!existsSync(path)) return [];
  const terms = JSON.parse(readFileSync(path, "utf8")) as Term[];
  return terms.sort((a, b) => a.term.localeCompare(b.term));
}

// Hand-written list of surprising game behaviour; validated by check and build.
function loadCuriosities(): unknown {
  const path = join(ATLAS, "curiosities.json");
  return existsSync(path) ? JSON.parse(readFileSync(path, "utf8")) : [];
}

function write(path: string, text: string): void {
  mkdirSync(dirname(path), { recursive: true });
  writeFileSync(path, text);
}

// Remove generated files whose machine no longer exists.
function prune(dir: string, keep: Set<string>, ext: string): void {
  if (!existsSync(dir)) return;
  for (const slice of readdirSync(dir, { withFileTypes: true })) {
    if (!slice.isDirectory()) continue;
    for (const f of readdirSync(join(dir, slice.name))) {
      if (
        f.endsWith(ext) &&
        f !== "README.md" &&
        !keep.has(`${slice.name}/${f}`)
      )
        rmSync(join(dir, slice.name, f));
    }
  }
}

export async function main(
  cmd: string | undefined,
  args: string[],
): Promise<void> {
  if (cmd !== "build" && cmd !== "check") {
    console.error(
      "usage: cli.ts scan | validate [slice] | refs [revision] | build [--site-only] | check",
    );
    process.exit(2);
  }
  const scanned = scan(ROOT);
  const loaded = loadMachines(scanned.all);
  const { errors } = loaded;
  // With --allow-errors, machines that fail validation are left out instead of stopping the build.
  const machines = args.includes("--allow-errors")
    ? loaded.machines.filter((m) => !loaded.broken.has(m.id))
    : loaded.machines;
  const ledger = loadLedger();
  errors.push(...ledger.errors);
  const report = computeCoverage(scanned, ledger.rows, machines);
  errors.push(...report.errors);
  const retail = retailMachines(machines);
  errors.push(...validateRetailMachines(retail));
  const retailBuilds = parsePascal(
    readSources(scanned.all.filter((f) => !modOnlyFile(f))),
    RETAIL_BUILDS,
  );
  errors.push(...validateRetailCitations(retail, retailBuilds));
  const retailIds = new Set(retail.map((m) => m.id));
  const retailReport = retailCoverage(scanned, ledger.rows, retail);
  errors.push(...retailReport.errors.map((error) => `original: ${error}`));
  const curiosities = loadCuriosities();
  const curiosityErrors = validateCuriosities(
    curiosities,
    new Set(loaded.machines.map((m) => m.id)),
  );
  errors.push(...curiosityErrors);
  const curiosityList = curiosityErrors.length
    ? []
    : (curiosities as Curiosity[]);
  const glossary = loadGlossary();
  for (const e of errors) console.error(e);
  console.log(
    `${machines.length} machines, ${report.ruled}/${report.candidates} files ruled (${report.pct.toFixed(1)}%), ${errors.length} errors`,
  );
  if (cmd === "check") {
    for (const f of report.files)
      if (f.verdict === "unruled") console.error(`unruled: ${f.file}`);
    process.exit(errors.length ? 1 : 0);
  }
  if (errors.length && !args.includes("--allow-errors")) process.exit(1);

  const bySlice = new Map<string, Machine[]>();
  for (const m of machines)
    bySlice.set(m.subsystem, [...(bySlice.get(m.subsystem) ?? []), m]);
  const svgs = new Map<string, string>();
  for (const m of machines) {
    try {
      svgs.set(m.id, await renderSvg(m));
    } catch (err) {
      console.error(
        `${m.id}: layout failed: ${String((err as Error).message).split("\n")[0]}`,
      );
      process.exit(1);
    }
  }

  if (!args.includes("--site-only")) {
    const keepSvg = new Set<string>();
    const keepMd = new Set<string>();
    for (const m of machines) {
      write(
        join(ATLAS, "svg", m.subsystem, `${m.id}.svg`),
        svgs.get(m.id) as string,
      );
      write(
        join(ATLAS, "machines", m.subsystem, `${m.id}.md`),
        machineMarkdown(m, machines, retailIds),
      );
      keepSvg.add(`${m.subsystem}/${m.id}.svg`);
      keepMd.add(`${m.subsystem}/${m.id}.md`);
    }
    prune(join(ATLAS, "svg"), keepSvg, ".svg");
    prune(join(ATLAS, "machines"), keepMd, ".md");
    for (const [slice, list] of bySlice)
      write(
        join(ATLAS, "machines", slice, "README.md"),
        sliceMarkdown(slice, list, report, retailIds),
      );
    write(join(ATLAS, "README.md"), indexMarkdown(machines, report, retailIds));
    write(join(ATLAS, "coverage.md"), coverageMarkdown(report));
    write(join(ATLAS, "functions.md"), functionsMarkdown(machines, retailIds));
    write(
      join(ATLAS, "open-questions.md"),
      questionsMarkdown(machines, retailIds),
    );
    write(join(ATLAS, "GLOSSARY.md"), glossaryMarkdown(glossary));
    write(
      join(ATLAS, "curiosities.md"),
      curiositiesMarkdown(curiosityList, machines, retailIds),
    );
    write(join(ATLAS, "svg", "coverage.svg"), coverageSvg(report));
    write(join(ATLAS, "svg", "atlas.svg"), atlasSvg(machines, report));
  }
  const fullModels = new Map(machines.map((m) => [m.id, JSON.stringify(m)]));
  const retailSvgs = new Map<string, string>();
  for (const m of retail) {
    try {
      retailSvgs.set(
        m.id,
        (fullModels.get(m.id) === JSON.stringify(m)
          ? svgs.get(m.id)
          : undefined) ?? (await renderSvg(m)),
      );
    } catch (err) {
      console.error(
        `original/${m.id}: layout failed: ${String((err as Error).message).split("\n")[0]}`,
      );
      process.exit(1);
    }
  }
  const dist = await buildSite();
  writeSiteData(
    dist,
    retail,
    retailSvgs,
    retailReport,
    retailCuriosities(curiosityList, retailIds),
    retailGlossary(glossary),
  );
  writeSiteData(
    join(dist, "mod"),
    machines,
    svgs,
    report,
    curiosityList,
    glossary,
  );
  writeGraph(
    dist,
    retailBuilds,
    retail,
    retailCuriosities(curiosityList, retailIds),
  );
  writeGraph(
    join(dist, "mod"),
    parsePascal(readSources(scanned.all), MOD_BUILDS),
    machines,
    curiosityList,
  );
  console.log(`site: ${dist}`);
}

// The machine graph, the Pascal routines behind it, and settled node positions for both views of the graph page.
function writeGraph(
  dist: string,
  builds: readonly Build[],
  machines: Machine[],
  curiosities: Curiosity[],
): void {
  const { nodes, edges } = buildProcedureGraph(builds, machines);
  const data: ProcedureData = {
    nodes: nodes.map(({ id, file, name, line, end, machines }) => ({
      id,
      name,
      file,
      line,
      end,
      slice: sliceOf(file),
      machines,
    })),
    edges,
  };
  const graph = buildKnowledgeGraph(machines, curiosities);
  const byId = new Map(machines.map((m) => [m.id, m]));
  const procedures = new Map(data.nodes.map((p) => [p.id, p]));
  const layoutNodes = (g: KnowledgeGraph): LayoutNode[] =>
    g.nodes.map(({ id }) => {
      const m = byId.get(id);
      const p = procedures.get(id);
      return m
        ? {
            level: m.level,
            subsystem: m.subsystem,
            procedure: false,
            unit: `${m.subsystem}/${unitOf(m.sources.find((s) => s.file)?.file)}`,
          }
        : {
            level: 5,
            subsystem: p?.slice ?? "",
            procedure: true,
            unit: `${p?.slice}/${unitOf(p?.file)}`,
          };
    });
  const full = withProcedures(graph, data);
  writeFileSync(
    join(dist, "data/graph.json"),
    JSON.stringify({
      ...graph,
      layout: settledLayout(layoutNodes(graph), graph.edges),
    }),
  );
  const nodesOf = layoutNodes(full);
  const layout = settledLayout(nodesOf, full.edges);
  writeFileSync(
    join(dist, "data/procedures.json"),
    JSON.stringify({ ...data, layout }),
  );
  writeFileSync(
    join(dist, "data/chart.json"),
    JSON.stringify(chartData(nodesOf, layout, full.edges)),
  );
}

async function buildSite(): Promise<string> {
  const dist = join(ROOT, "tools/fsm-atlas/dist");
  rmSync(dist, { recursive: true, force: true });
  mkdirSync(dist, { recursive: true });
  const site = join(ROOT, "tools/fsm-atlas/src/site");
  const hash = (f: string): string =>
    new Bun.CryptoHasher("sha256")
      .update(new Uint8Array(readFileSync(join(dist, f))))
      .digest("hex")
      .slice(0, 12);
  const result = await Bun.build({
    entrypoints: [join(site, "app.ts")],
    outdir: dist,
    minify: true,
    target: "browser",
  });
  if (!result.success) {
    for (const l of result.logs) console.error(l);
    process.exit(1);
  }
  cpSync(join(site, "style.css"), join(dist, "style.css"));
  // Pages caches assets for 10 minutes; content-hashed URLs keep a new page from loading an old script.
  const html = readFileSync(join(site, "index.html"), "utf8")
    .replace('href="style.css"', `href="style.css?v=${hash("style.css")}"`)
    .replace('src="app.js"', `src="app.js?v=${hash("app.js")}"`);
  if (!html.includes("style.css?v=") || !html.includes("app.js?v="))
    throw new Error("index.html: style.css or app.js reference not found");
  writeFileSync(join(dist, "index.html"), html);
  for (const f of ["favicon.svg", "social.png"])
    cpSync(join(site, f), join(dist, f));
  writeFileSync(join(dist, ".nojekyll"), "");
  const mods = join(ROOT, "tools/fsm-atlas/node_modules");
  const fontFiles: [string, string][] = [
    [
      "@fontsource-variable/ibm-plex-sans/files/ibm-plex-sans-latin-wght-normal.woff2",
      "plex-sans.woff2",
    ],
    ["@fontsource-variable/ibm-plex-sans/LICENSE", "plex-sans-LICENSE.txt"],
    [
      "@fontsource/barlow-condensed/files/barlow-condensed-latin-600-normal.woff2",
      "barlow-condensed-600.woff2",
    ],
    [
      "@fontsource/barlow-condensed/files/barlow-condensed-latin-800-normal.woff2",
      "barlow-condensed-800.woff2",
    ],
    ["@fontsource/barlow-condensed/LICENSE", "barlow-condensed-LICENSE.txt"],
    [
      "@fontsource-variable/jetbrains-mono/files/jetbrains-mono-latin-wght-normal.woff2",
      "mono.woff2",
    ],
    ["@fontsource-variable/jetbrains-mono/LICENSE", "mono-LICENSE.txt"],
  ];
  mkdirSync(join(dist, "fonts"), { recursive: true });
  for (const [src, dst] of fontFiles)
    cpSync(join(mods, src), join(dist, "fonts", dst));
  return dist;
}

function writeSiteData(
  dist: string,
  machines: Machine[],
  svgs: Map<string, string>,
  report: CoverageReport,
  curiosities: Curiosity[],
  glossary: Term[],
): void {
  mkdirSync(join(dist, "data/m"), { recursive: true });
  mkdirSync(join(dist, "svg"), { recursive: true });
  const index = machines.map((m) => ({
    id: m.id,
    title: m.title,
    level: m.level,
    parent: m.parent,
    subsystem: m.subsystem,
    kind: m.kind,
    summary: m.summary,
    states: m.states.length,
    transitions: m.transitions.length,
    native: m.sources.some((s) => s.basis === "native"),
    stateNames: m.states.flatMap((s) => [s.id, s.label]),
    functions: m.sources.map((s) => s.function),
    unit: `${m.subsystem}/${unitOf(m.sources.find((s) => s.file)?.file)}`,
  }));
  writeFileSync(join(dist, "data/index.json"), JSON.stringify(index));
  writeFileSync(join(dist, "data/coverage.json"), JSON.stringify(report));
  const noted = machines.filter((m) => m.notes?.length || m.findings?.length);
  writeFileSync(
    join(dist, "data/notes.json"),
    JSON.stringify(
      noted.map((m) => ({
        id: m.id,
        title: m.title,
        subsystem: m.subsystem,
        notes: m.notes ?? [],
        findings: m.findings ?? [],
      })),
    ),
  );
  writeFileSync(join(dist, "data/glossary.json"), JSON.stringify(glossary));
  writeFileSync(
    join(dist, "data/curiosities.json"),
    JSON.stringify(curiosities),
  );
  for (const m of machines) {
    writeFileSync(join(dist, "data/m", `${m.id}.json`), JSON.stringify(m));
    writeFileSync(join(dist, "svg", `${m.id}.svg`), svgs.get(m.id) as string);
  }
}
