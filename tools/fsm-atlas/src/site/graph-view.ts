import {
  type Adjacency,
  type EdgeKind,
  type GraphEdge,
  type GraphPath,
  type KnowledgeGraph,
  type ProcedureInfo,
  buildAdjacency,
  collectNeighborhood,
  computeSliceCoupling,
  findShortestPath,
} from "../graph";
import type { Curiosity } from "../schema";
import {
  type Child,
  count,
  h,
  phoneWidth,
  reducedMotion,
  refill,
  tablist,
} from "./dom";
import { attachGestures } from "./gestures";
import { forces, islands, unitOf } from "./graph-layout";
import {
  type Camera,
  ChartPainter,
  type Mark,
  type Spotlight,
} from "./graph-paint";
import { type ForceConfig, ForceSimulation } from "./graph-sim";
import { KIND_NAMES, LEVELS, REPO, displayName, groupInfo } from "./names";
import type { Entry } from "./search";

export type GraphMachineEntry = Entry & { procedure?: ProcedureInfo };

const PROCEDURE_LEVEL = 5;

export function procedureEntry(p: ProcedureInfo): GraphMachineEntry {
  const file = p.file.split("/").pop();
  return {
    id: p.id,
    title: p.name,
    level: PROCEDURE_LEVEL,
    parent: null,
    subsystem: p.slice,
    kind: "procedure",
    summary: `${file}, lines ${p.line} to ${p.end}.`,
    states: 0,
    transitions: 0,
    native: false,
    stateNames: [],
    functions: [p.name],
    unit: `${p.slice}/${unitOf(p.file)}`,
    procedure: p,
  };
}

const sourceUrl = (p: ProcedureInfo): string =>
  `${REPO}${p.file}#L${p.line}-L${p.end}`;

export type GraphViewContext = {
  main: HTMLElement;
  byId: Map<string, GraphMachineEntry>;
  graph: KnowledgeGraph;
  // Settled positions of the nodes, x and y in turn.
  layout: readonly number[];
  // Whether the graph has the Pascal procedures too, and how to switch.
  detailed: boolean;
  onDetail: (query: URLSearchParams) => void;
  curiosities: Curiosity[];
  query: URLSearchParams;
  onUrlChange?: (query: URLSearchParams) => void;
};

type ColorMode = "subsystem" | "kind" | "level" | "evidence";
type Tab = "inspect" | "layers" | "path";

const MACHINE_KINDS = [
  "fsm",
  "sequence",
  "dispatcher",
  "lifecycle",
  "protocol",
  "flags",
] as const;
const EDGE_KINDS: EdgeKind[] = [
  "hierarchy",
  "calls",
  "link",
  "shared",
  "models",
  "code",
];
const DEFAULT_EDGES: EdgeKind[] = [
  "hierarchy",
  "calls",
  "link",
  "models",
  "code",
];
const noEdges = (): Record<EdgeKind, number> => ({
  hierarchy: 0,
  calls: 0,
  link: 0,
  shared: 0,
  models: 0,
  code: 0,
});

const EDGE_META: Record<EdgeKind, { label: string; desc: string }> = {
  hierarchy: { label: "Parts", desc: "A machine contains another machine" },
  calls: {
    label: "Machine calls",
    desc: "A transition runs a procedure that another machine describes",
  },
  link: {
    label: "State links",
    desc: "A state opens a machine outside its own branch",
  },
  shared: {
    label: "Shared code",
    desc: "Two machines describe the same procedure",
  },
  models: {
    label: "Described code",
    desc: "A machine describes this Pascal procedure",
  },
  code: {
    label: "Code calls",
    desc: "A Pascal procedure calls another or sets it as a handler",
  },
};

const DOT = "#0b3a4c";
const KIND_COLORS: Record<string, string> = {
  fsm: "#ffbf3c",
  sequence: "#d9a066",
  dispatcher: "#12b5b0",
  lifecycle: "#58b878",
  protocol: "#b39cf0",
  flags: "#9db4c4",
  procedure: DOT,
};
const LEVEL_COLORS = [
  "#f58bb0",
  "#ffbf3c",
  "#12b5b0",
  "#b39cf0",
  "#9db4c4",
  DOT,
];
const EVIDENCE: [string, string][] = [
  ["With a finding", "#f58bb0"],
  ["With a curiosity", "#ffbf3c"],
  ["Read in the shipped program", "#12b5b0"],
  ["Read in the Pascal source", "#e8e2d0"],
];

type NodeRecord = {
  idx: number;
  entry: GraphMachineEntry;
  curiosities: number;
  findings: number;
  stateVar?: string;
  degree: number;
  inCalls: number;
  outCalls: number;
};

export function renderGraphView(ctx: GraphViewContext): () => void {
  const { main, byId, graph, detailed, curiosities, query, onUrlChange } = ctx;
  const edgeKinds = EDGE_KINDS.filter(
    (k) => detailed || (k !== "models" && k !== "code"),
  );
  const nodeKinds: string[] = detailed
    ? [...MACHINE_KINDS, "procedure"]
    : [...MACHINE_KINDS];
  const levels = LEVELS.map((_, i) => i).filter(
    (lv) => detailed || lv !== PROCEDURE_LEVEL,
  );

  const phone = window.matchMedia(phoneWidth);
  const idToIdx = new Map<string, number>();
  const records: NodeRecord[] = [];
  graph.nodes.forEach((meta, i) => {
    const entry = byId.get(meta.id);
    if (!entry) throw new Error(`graph node ${meta.id} has no entry`);
    idToIdx.set(meta.id, i);
    records.push({
      idx: i,
      entry,
      curiosities: meta.curiosities,
      findings: meta.findings,
      stateVar: meta.stateVar,
      degree: 0,
      inCalls: 0,
      outCalls: 0,
    });
  });
  const curioByMachine = new Map<string, Curiosity[]>();
  for (const c of curiosities)
    for (const id of new Set([c.machine, ...(c.machines ?? [])]))
      curioByMachine.set(id, [...(curioByMachine.get(id) ?? []), c]);
  for (const e of graph.edges) {
    const a = records[e.s];
    const b = records[e.t];
    a.degree++;
    b.degree++;
    if (e.k === "calls" || e.k === "code") {
      a.outCalls++;
      b.inCalls++;
    }
  }

  const subsystems = records.map((r) => r.entry.subsystem);
  const allSlices = [...new Set(subsystems)].sort();
  const machinesIn = (slice: string): number =>
    records.filter((r) => !r.entry.procedure && r.entry.subsystem === slice)
      .length;
  const { nodes: simNodes } = islands(
    records.map((r) => ({
      level: r.entry.level,
      subsystem: r.entry.subsystem,
      procedure: !!r.entry.procedure,
      unit: r.entry.unit,
    })),
    graph.edges,
  );
  // The build ships the finished chart. Compute it here only if it does not fit the nodes.
  const settled = ctx.layout.length === simNodes.length * 2 ? ctx.layout : null;
  const settle = (): void => {
    simNodes.forEach((n, i) => {
      if (settled) {
        n.x = settled[i * 2];
        n.y = settled[i * 2 + 1];
      }
      n.vx = 0;
      n.vy = 0;
    });
  };
  settle();
  const sim = new ForceSimulation(simNodes);
  sim.alphaDecay = 0.965;
  sim.alpha = settled ? 0 : 1;

  // ---------- state ----------
  const enabledEdges = new Set<EdgeKind>(DEFAULT_EDGES);
  const enabledKinds = new Set<string>(nodeKinds);
  const enabledLevels = new Set<number>(levels);
  const wantedSlice = query.get("slice");
  let sliceFilter =
    wantedSlice && allSlices.includes(wantedSlice) ? wantedSlice : "";
  let includeCrossSlice = true;
  let onlyCuriosities = false;
  let onlyFindings = false;
  let onlyNative = false;
  let hideOrphans = false;
  let colorMode: ColorMode = "subsystem";
  let searchText = query.get("q") ?? "";
  let { clusterPull, repulsion } = forces(detailed);

  const focusId = query.get("focus");
  let selected: number | null =
    (focusId ? idToIdx.get(focusId) : undefined) ?? null;
  let hovered: number | null = null;
  let egoDepth = 0;
  let egoHops: Map<number, number> | null = null;
  let pathFrom: number | null = selected;
  let pathTo: number | null = null;
  let pathDirected = false;
  let pickingPathTarget = false;
  let activePath: GraphPath | null = null;
  let pathStart = 0;

  let tab: Tab = "inspect";
  let activeAdj: Adjacency = buildAdjacency(
    records.length,
    graph.edges,
    enabledEdges,
  );
  let visibleEdges: GraphEdge[] = [];
  let edgeCounts = noEdges();
  let matches = new Set<number>();

  const nodeColor = (i: number): string => {
    const r = records[i];
    if (r.entry.procedure) return DOT;
    if (colorMode === "subsystem") return groupInfo(r.entry.subsystem).color;
    if (colorMode === "kind") return KIND_COLORS[r.entry.kind] ?? "#9db4c4";
    if (colorMode === "level") return LEVEL_COLORS[r.entry.level] ?? "#9db4c4";
    if (r.findings > 0) return EVIDENCE[0][1];
    if (r.curiosities > 0) return EVIDENCE[1][1];
    return r.entry.native ? EVIDENCE[2][1] : EVIDENCE[3][1];
  };

  // ---------- drawing ----------
  const base = document.createElement("canvas");
  const overlay = document.createElement("canvas");
  overlay.tabIndex = 0;
  overlay.setAttribute("role", "img");
  overlay.setAttribute(
    "aria-label",
    "Chart of the machines and procedures. Arrow keys move it, plus and minus zoom, 0 shows all. The lists beside it hold the same links.",
  );
  const marks: Mark[] = records.map((r) => ({
    title: r.entry.title,
    group: r.entry.subsystem,
    unit: r.entry.unit,
    level: r.entry.level,
    degree: r.degree,
    procedure: !!r.entry.procedure,
  }));
  const painter = new ChartPainter(
    base,
    overlay,
    simNodes,
    marks,
    displayName,
    detailed,
  );
  const cam: Camera = { x: 0, y: 0, zoom: 0.4 };
  let flight: { from: Camera; to: Camera; start: number; ms: number } | null =
    null;
  let baseDirty = true;
  let overlayDirty = true;
  let frame = 0;
  let disposed = false;
  let surveyed = 0;

  const wake = (what: "all" | "overlay" = "all"): void => {
    if (what === "all") baseDirty = true;
    overlayDirty = true;
    if (!frame && !disposed) frame = requestAnimationFrame(tick);
  };

  const flyTo = (x: number, y: number, zoom: number, ms = 380): void => {
    const to = { x, y, zoom: Math.min(Math.max(zoom, 0.12), 6) };
    if (reducedMotion() || ms === 0) {
      Object.assign(cam, to);
      flight = null;
    } else flight = { from: { ...cam }, to, start: performance.now(), ms };
    wake();
  };

  // The filter bar lies over the top of the sheet, the legend over its foot, and the note about a route or a
  // neighborhood under the first or, on a phone, over the second.
  const margins = (): { top: number; foot: number } => {
    const note = egoHops !== null || activePath !== null;
    if (phone.matches) return { top: 112, foot: note ? 180 : 62 };
    return { top: note ? 150 : painter.width < 700 ? 112 : 92, foot: 52 };
  };

  const fit = (ms = 380): void => {
    const own = simNodes.filter(
      (n) =>
        n.visible && (!sliceFilter || egoHops || n.subsystem === sliceFilter),
    );
    if (!own.length || painter.width < 10) return;
    const xs = own.map((n) => n.x);
    const ys = own.map((n) => n.y);
    const [x0, x1, y0, y1] = [
      Math.min(...xs),
      Math.max(...xs),
      Math.min(...ys),
      Math.max(...ys),
    ];
    // Room for coasts and, above, for the names of the islands.
    const edge = detailed ? 60 : 130;
    const { top, foot } = margins();
    const w = x1 - x0 + edge * 2;
    const hh = y1 - y0 + edge * 2;
    // Names stand out beyond the coast on both sides.
    const sides = painter.width < 600 ? 36 : 170;
    const zoom = Math.min(
      (painter.width - sides) / w,
      (painter.height - top - foot) / hh,
      2,
    );
    const x = (x0 + x1) / 2;
    const y = (y0 + y1) / 2 - (top - foot) / 2 / zoom;
    painter.home = { x, y, zoom };
    flyTo(x, y, zoom, ms);
  };

  const cfg = (): ForceConfig => ({
    clusterPull,
    repulsion: egoHops ? 2600 : repulsion,
    crossPull: 0,
    egoSeed: egoHops ? selected : null,
    egoHops,
  });

  const survey = (): void => {
    painter.rings =
      egoHops && selected !== null
        ? { count: egoDepth, step: egoHops.size > 35 ? 195 : 155 }
        : null;
    painter.survey(visibleEdges);
    surveyed = performance.now();
  };

  const spotlight = (): Spotlight => {
    const focus = hovered ?? selected;
    const neighbors = new Set<number>();
    const edges: GraphEdge[] = [];
    if (focus !== null) {
      for (const e of [...activeAdj.out[focus], ...activeAdj.inc[focus]]) {
        const other = e.s === focus ? e.t : e.s;
        if (!simNodes[other].visible || edges.includes(e)) continue;
        neighbors.add(other);
        edges.push(e);
      }
    }
    const progress =
      activePath && !reducedMotion()
        ? Math.min((performance.now() - pathStart) / 700, 1)
        : 1;
    return {
      selected,
      hovered,
      edges,
      neighbors,
      matches,
      path: activePath,
      progress,
    };
  };

  // One frame. The next one is asked for only while something moves, so a settled chart costs nothing.
  function tick(now: number): void {
    frame = 0;
    if (disposed) return;
    let again = false;
    if (sim.alpha > 0) {
      again = sim.step(visibleEdges, cfg());
      if (!again) sim.alpha = 0;
      // Coasts are drawn anew a few times a second, and once more when the marks came to rest.
      if (!again || now - surveyed > 90) survey();
      baseDirty = true;
    }
    if (flight) {
      const t = Math.min((now - flight.start) / flight.ms, 1);
      const k = 1 - (1 - Math.max(t, 0)) ** 3;
      cam.x = flight.from.x + (flight.to.x - flight.from.x) * k;
      cam.y = flight.from.y + (flight.to.y - flight.from.y) * k;
      cam.zoom = flight.from.zoom * (flight.to.zoom / flight.from.zoom) ** k;
      if (t >= 1) flight = null;
      again = true;
      baseDirty = true;
    }
    const s = spotlight();
    if (s.path && s.progress < 1) again = true;
    const quiet = s.selected !== null || s.matches.size > 0 || s.path !== null;
    if (quiet !== painter.quiet) {
      painter.quiet = quiet;
      baseDirty = true;
    }
    if (baseDirty) painter.draw(cam, nodeColor);
    if (baseDirty || overlayDirty || again)
      painter.drawOverlay(cam, s, nodeColor);
    baseDirty = false;
    overlayDirty = false;
    if (again) frame = requestAnimationFrame(tick);
  }

  const reheat = (heat: number): void => {
    if (reducedMotion()) {
      sim.reheat(heat);
      const until = performance.now() + 400;
      while (performance.now() < until && sim.step(visibleEdges, cfg()));
      sim.alpha = 0;
      survey();
      wake();
      return;
    }
    sim.reheat(heat);
    wake();
  };

  // ---------- filters ----------
  const syncUrl = (): void => {
    const qs = new URLSearchParams();
    if (selected !== null) qs.set("focus", records[selected].entry.id);
    if (sliceFilter) qs.set("slice", sliceFilter);
    if (!detailed) qs.set("nodes", "machines");
    if (searchText.trim()) qs.set("q", searchText.trim());
    const next = `#/graph${qs.size ? `?${qs}` : ""}`;
    if (location.hash !== next) history.replaceState(null, "", next);
    onUrlChange?.(qs);
  };

  const recomputePath = (): void => {
    activePath =
      pathFrom === null || pathTo === null
        ? null
        : findShortestPath(activeAdj, pathFrom, pathTo, pathDirected);
    pathStart = performance.now();
    wake("overlay");
  };

  const findMatches = (): void => {
    const terms = searchText.trim().toLowerCase().split(/\s+/).filter(Boolean);
    matches = new Set();
    if (!terms.length) return;
    for (const r of records) {
      const hay =
        `${r.entry.title} ${r.entry.id} ${r.entry.subsystem} ${r.entry.functions.join(" ")} ${r.stateVar ?? ""}`.toLowerCase();
      if (terms.every((t) => hay.includes(t))) matches.add(r.idx);
    }
  };

  const applyFilters = (): void => {
    activeAdj = buildAdjacency(records.length, graph.edges, enabledEdges);
    egoHops =
      selected !== null && egoDepth > 0
        ? collectNeighborhood(activeAdj, selected, egoDepth)
        : null;
    const allowed = (r: NodeRecord): boolean =>
      enabledKinds.has(r.entry.kind) && enabledLevels.has(r.entry.level);
    const visible = new Set<number>();
    for (const r of records) {
      if (egoHops && !egoHops.has(r.idx)) continue;
      if (!allowed(r)) continue;
      if (onlyCuriosities && r.curiosities === 0) continue;
      if (onlyFindings && r.findings === 0) continue;
      if (onlyNative && !r.entry.native) continue;
      if (sliceFilter && !egoHops && r.entry.subsystem !== sliceFilter)
        continue;
      visible.add(r.idx);
    }
    if (sliceFilter && !egoHops && includeCrossSlice) {
      for (const i of [...visible]) {
        for (const e of [...activeAdj.out[i], ...activeAdj.inc[i]]) {
          const other = e.s === i ? e.t : e.s;
          if (allowed(records[other])) visible.add(other);
        }
      }
    }
    if (selected !== null && !egoHops && !sliceFilter) visible.add(selected);
    edgeCounts = noEdges();
    visibleEdges = [];
    for (const e of graph.edges) {
      if (!visible.has(e.s) || !visible.has(e.t)) continue;
      edgeCounts[e.k]++;
      if (enabledEdges.has(e.k)) visibleEdges.push(e);
    }
    if (hideOrphans) {
      const connected = new Set<number>(
        visibleEdges.flatMap((e) => [e.s, e.t]),
      );
      if (selected !== null) connected.add(selected);
      for (const i of [...visible]) if (!connected.has(i)) visible.delete(i);
    }
    for (const sn of simNodes) sn.visible = visible.has(sn.idx);
    recomputePath();
    survey();
    updateBanner();
    renderPanel();
    syncUrl();
    wake();
  };

  const select = (idx: number | null, fly = false): void => {
    if (pickingPathTarget && idx !== null && pathFrom !== null) {
      pickingPathTarget = false;
      pathTo = idx;
      tab = "path";
      recomputePath();
      renderPanel();
      updateBanner();
      return;
    }
    selected = idx;
    if (idx !== null) {
      if (pathFrom === null) pathFrom = idx;
      if (tab !== "path") tab = "inspect";
    }
    if (egoDepth > 0) {
      isolate(idx === null ? 0 : egoDepth);
      return;
    }
    if (idx !== null && !simNodes[idx].visible) applyFilters();
    renderPanel();
    pane.scrollTop = 0;
    updateBanner();
    syncUrl();
    wake("overlay");
    if (idx !== null && fly) {
      flyTo(
        simNodes[idx].x,
        simNodes[idx].y,
        Math.max(cam.zoom, detailed ? 1.1 : 0.7),
      );
      // The mark in the middle of the chart and the start of its text.
      toChart(painter.height / 3);
    }
  };

  // On a phone the chart lies above the lists: bring it back when a list changed it.
  const toChart = (from = 0): void => {
    if (phone.matches && window.scrollY > from)
      window.scrollTo({
        top: from,
        behavior: reducedMotion() ? "auto" : "smooth",
      });
  };

  // Show the neighborhood of the selection on compass rings, or with depth 0 the whole chart again.
  const isolate = (depth: number): void => {
    if (selected === null && depth > 0) return;
    toChart();
    egoDepth = depth;
    sim.alpha = 0;
    applyFilters();
    if (!egoHops) {
      if (settled) settle();
      survey();
      if (selected !== null)
        flyTo(
          simNodes[selected].x,
          simNodes[selected].y,
          Math.max(cam.zoom * 0.7, 0.6),
        );
      else fit();
      return;
    }
    const rings = [0, 0, 0, 0];
    const totals = [0, 0, 0, 0];
    for (const hop of egoHops.values()) totals[hop]++;
    const step = egoHops.size > 35 ? 195 : 155;
    for (const [i, hop] of [...egoHops].sort(
      (a, b) => a[1] - b[1] || subsystems[a[0]].localeCompare(subsystems[b[0]]),
    )) {
      const angle = (rings[hop]++ / totals[hop]) * Math.PI * 2 - Math.PI / 2;
      simNodes[i].x = Math.cos(angle) * hop * step;
      simNodes[i].y = Math.sin(angle) * hop * step;
      simNodes[i].vx = 0;
      simNodes[i].vy = 0;
    }
    sim.alpha = 0.6;
    const until = performance.now() + 220;
    while (performance.now() < until && sim.step(visibleEdges, cfg()));
    sim.alpha = 0;
    survey();
    fit();
  };

  const showAll = (): void => {
    if (egoDepth > 0) isolate(0);
    fit();
  };

  // ---------- controls ----------
  const canvasWrap = h("div", { class: "graph-canvas" }, base, overlay);
  const tip = h("div", { class: "tip", hidden: true });
  const banner = h("div", {
    class: "graph-banner",
    role: "status",
    hidden: true,
  });

  const searchInput = h("input", {
    type: "search",
    class: "field graph-search",
    placeholder: detailed ? "Find a machine or procedure" : "Find a machine",
    "aria-label": "Find on the chart",
    value: searchText,
    autocomplete: "off",
    spellcheck: "false",
    oninput: (ev) => {
      searchText = (ev.target as HTMLInputElement).value;
      findMatches();
      renderPanel();
      syncUrl();
      wake("overlay");
    },
    onkeydown: (ev) => {
      const key = (ev as KeyboardEvent).key;
      if (key === "Enter" && matches.size > 0) select(bestMatches()[0], true);
      else if (key === "Escape") clearSearch();
    },
  }) as HTMLInputElement;
  const clearSearch = (): void => {
    searchText = "";
    searchInput.value = "";
    matches = new Set();
    renderPanel();
    syncUrl();
    wake("overlay");
  };
  const bestMatches = (): number[] => {
    const wanted = searchText.trim().toLowerCase();
    const exact = (i: number): number =>
      Number(
        [records[i].entry.title, records[i].entry.id].some(
          (name) => name.toLowerCase() === wanted,
        ),
      );
    return [...matches].sort(
      (a, b) =>
        exact(b) - exact(a) ||
        records[a].entry.level - records[b].entry.level ||
        records[b].degree - records[a].degree,
    );
  };

  const choice = (
    label: string,
    options: [string, string][],
    value: string,
    pick: (value: string) => void,
  ): HTMLSelectElement =>
    h(
      "select",
      {
        class: "field",
        "aria-label": label,
        title: label,
        onchange: (ev) => pick((ev.target as HTMLSelectElement).value),
      },
      ...options.map(([v, text]) =>
        h("option", { value: v, selected: v === value }, text),
      ),
    ) as HTMLSelectElement;
  const sliceSelect = choice(
    "Group to show",
    [
      ["", "All groups"],
      ...allSlices.map((s): [string, string] => [
        s,
        `${displayName(s)} (${machinesIn(s)})`,
      ]),
    ],
    sliceFilter,
    (v) => showSlice(v),
  );
  const showSlice = (slice: string): void => {
    sliceFilter = slice;
    sliceSelect.value = slice;
    if (egoDepth > 0) {
      egoDepth = 0;
      settle();
    }
    applyFilters();
    fit();
  };
  const detailSelect = choice(
    "Marks to show",
    [
      ["procedures", "Machines and code"],
      ["machines", "Machines only"],
    ],
    detailed ? "procedures" : "machines",
    (v) => {
      const next = new URLSearchParams();
      if (selected !== null) next.set("focus", records[selected].entry.id);
      if (sliceFilter) next.set("slice", sliceFilter);
      if (searchText.trim()) next.set("q", searchText.trim());
      if (v === "machines") next.set("nodes", "machines");
      ctx.onDetail(next);
    },
  );
  const colorSelect = choice(
    "Color of the machines",
    [
      ["subsystem", "Color by group"],
      ["kind", "Color by kind"],
      ["level", "Color by level"],
      ["evidence", "Color by evidence"],
    ],
    colorMode,
    (v) => {
      colorMode = v as ColorMode;
      renderPanel();
      wake();
    },
  );
  const zoomBy = (
    factor: number,
    x = painter.width / 2,
    y = painter.height / 2,
  ): void => {
    flight = null;
    const zoom = Math.min(Math.max(cam.zoom * factor, 0.12), 6);
    const wx = cam.x + (x - painter.width / 2) / cam.zoom;
    const wy = cam.y + (y - painter.height / 2) / cam.zoom;
    cam.zoom = zoom;
    cam.x = wx - (x - painter.width / 2) / zoom;
    cam.y = wy - (y - painter.height / 2) / zoom;
    wake();
  };
  const stepZoom = (factor: number): void => {
    const target = flight?.to ?? cam;
    flyTo(target.x, target.y, target.zoom * factor, 180);
  };
  const legend = h(
    "div",
    { class: "graph-legend" },
    h("span", {}, h("i", { class: "k-machine" }), "state machine"),
    detailed
      ? h("span", {}, h("i", { class: "k-code" }), "Pascal procedure")
      : null,
    h("span", {}, h("i", { class: "k-lane" }), "calls between groups, counted"),
  );
  canvasWrap.append(
    banner,
    legend,
    h(
      "div",
      { class: "zoom" },
      h(
        "button",
        {
          class: "btn icon",
          type: "button",
          "aria-label": "Zoom in",
          onclick: () => stepZoom(1.4),
        },
        "+",
      ),
      h(
        "button",
        {
          class: "btn icon",
          type: "button",
          "aria-label": "Zoom out",
          onclick: () => stepZoom(1 / 1.4),
        },
        "−",
      ),
      h(
        "button",
        { class: "btn", type: "button", onclick: showAll },
        "Show all",
      ),
    ),
    tip,
  );

  const pane = h("div", {
    class: "pane",
    role: "tabpanel",
    id: "graph-pane",
    tabindex: "-1",
  });
  const tabs = tablist<Tab>(
    "Chart panel",
    [
      ["inspect", "Inspect"],
      ["layers", "Layers"],
      ["path", "Route"],
    ],
    "graph-pane",
    (t) => {
      tab = t;
      renderPanel();
      pane.scrollTop = 0;
    },
  );

  const nodeCounts = (): string => {
    const visible = simNodes.filter((n) => n.visible);
    const procedures = visible.filter(
      (n) => records[n.idx].entry.procedure,
    ).length;
    return `${count(visible.length - procedures, "machine")}${detailed ? `, ${count(procedures, "procedure")}` : ""} and ${count(visibleEdges.length, "link")}`;
  };

  const updateBanner = (): void => {
    const button = (text: string, onclick: () => void): HTMLElement =>
      h("button", { class: "btn", type: "button", onclick }, text);
    let items: Child[] = [];
    if (pickingPathTarget && pathFrom !== null) {
      items = [
        h(
          "span",
          {},
          "Pick the end of the route from ",
          h("b", {}, records[pathFrom].entry.title),
        ),
        button("Cancel", () => {
          pickingPathTarget = false;
          updateBanner();
        }),
      ];
    } else if (egoDepth > 0 && selected !== null) {
      items = [
        h(
          "span",
          {},
          `${count(egoDepth, "step")} around `,
          h("b", {}, records[selected].entry.title),
        ),
        egoDepth < 3
          ? button("One step more", () => isolate(egoDepth + 1))
          : null,
        button("Back to the chart", () => isolate(0)),
      ];
    } else if (activePath) {
      const { nodes } = activePath;
      items = [
        h(
          "span",
          {},
          `${count(activePath.edges.length, "step")} from `,
          h("b", {}, records[nodes[0]].entry.title),
          " to ",
          h("b", {}, records[nodes[nodes.length - 1]].entry.title),
        ),
        button("Clear route", () => {
          pathTo = null;
          recomputePath();
          updateBanner();
          renderPanel();
        }),
      ];
    }
    banner.hidden = items.length === 0;
    banner.replaceChildren(...(items.filter(Boolean) as Node[]));
  };

  // ---------- panel ----------
  const nodeRow = (
    idx: number,
    side?: string,
    detail?: string,
  ): HTMLElement => {
    const { entry } = records[idx];
    return h(
      "button",
      {
        type: "button",
        class: `g-link${entry.procedure ? " code" : ""}`,
        "data-key": `n${idx}`,
        onclick: () => select(idx, true),
        onpointerenter: () => {
          hovered = idx;
          wake("overlay");
        },
        onpointerleave: () => {
          hovered = null;
          wake("overlay");
        },
      },
      h("i", {
        class: entry.procedure ? "k-code" : "k-machine",
        style: entry.procedure ? undefined : `background:${nodeColor(idx)}`,
      }),
      h("span", {}, entry.title),
      side ? h("small", {}, side) : null,
      detail ? h("em", {}, detail) : null,
    );
  };
  const rows = (
    title: string,
    note: string,
    list: HTMLElement[],
  ): HTMLElement | null =>
    list.length
      ? h(
          "section",
          {},
          h("h3", {}, title, h("span", {}, note)),
          h("div", { class: "g-links" }, ...list),
        )
      : null;

  const overviewPane = (): Child[] => {
    const shown = records.filter((r) => simNodes[r.idx].visible);
    const top = (
      procedures: boolean,
      by: "inCalls" | "outCalls",
    ): NodeRecord[] =>
      shown
        .filter((r) => !!r.entry.procedure === procedures && r[by] > 0)
        .sort((a, b) => b[by] - a[by])
        .slice(0, 6);
    const bridges = computeSliceCoupling(
      visibleEdges,
      subsystems,
      enabledEdges,
    ).slice(0, 8);
    const colors: [string, string][] =
      colorMode === "subsystem"
        ? allSlices.map((s) => [displayName(s), groupInfo(s).color])
        : colorMode === "kind"
          ? nodeKinds.map((k) => [KIND_NAMES[k], KIND_COLORS[k]])
          : colorMode === "level"
            ? levels.map((i) => [`${i} ${LEVELS[i]}`, LEVEL_COLORS[i]])
            : EVIDENCE;
    return [
      h(
        "div",
        { class: "g-intro" },
        h(
          "h2",
          {},
          sliceFilter
            ? `The ${displayName(sliceFilter)} island`
            : "The whole game on one chart",
        ),
        h(
          "p",
          {},
          sliceFilter
            ? `${nodeCounts()}, with the neighbors on other islands.`
            : `${nodeCounts()}.`,
        ),
        h(
          "p",
          {},
          detailed
            ? "Each island is a group of the code and each headland one Pascal file. Click a mark to see what it calls and what calls it. Double-click opens the machine, or the source of a procedure."
            : "Each island is a group of machines. Click a mark to see what it calls and what calls it. Double-click opens the machine.",
        ),
      ),
      h(
        "div",
        { class: "legend" },
        ...colors.map(([text, col]) =>
          h("span", {}, h("i", { style: `background:${col}` }), text),
        ),
      ),
      rows(
        "Most called machines",
        "callers",
        top(false, "inCalls").map((r) => nodeRow(r.idx, String(r.inCalls))),
      ),
      rows(
        "Machines that call the most",
        "calls",
        top(false, "outCalls").map((r) => nodeRow(r.idx, String(r.outCalls))),
      ),
      rows(
        "Most called procedures",
        "callers",
        top(true, "inCalls").map((r) => nodeRow(r.idx, String(r.inCalls))),
      ),
      rows(
        "Busiest pairs of groups",
        "links",
        bridges.map((b) =>
          h(
            "button",
            {
              type: "button",
              class: "g-link",
              "data-key": `b${b.a}${b.b}`,
              onclick: () => showSlice(b.a),
            },
            h("i", {
              class: "k-pair",
              style: `background:linear-gradient(90deg, ${groupInfo(b.a).color} 50%, ${groupInfo(b.b).color} 50%)`,
            }),
            h("span", {}, `${displayName(b.a)} and ${displayName(b.b)}`),
            h("small", {}, String(b.count)),
          ),
        ),
      ),
    ];
  };

  const inspectPane = (): Child[] => {
    const hits = matches.size ? bestMatches() : [];
    const found = searchText.trim()
      ? h(
          "section",
          { "aria-live": "polite" },
          h(
            "h3",
            {},
            `Found for “${searchText.trim()}”`,
            h("span", {}, String(matches.size)),
          ),
          hits.length
            ? h(
                "div",
                { class: "g-links" },
                ...hits
                  .slice(0, 10)
                  .map((i) => nodeRow(i, displayName(subsystems[i]))),
              )
            : h("p", { class: "empty" }, "Nothing on the chart has that name."),
        )
      : null;
    if (selected === null) return [found, ...overviewPane()];

    const r = records[selected];
    const own = selected;
    const { procedure } = r.entry;
    const outEdges = activeAdj.out[own];
    const incEdges = activeAdj.inc[own];
    const linked = (title: string, list: GraphEdge[]): HTMLElement | null => {
      const other = (e: GraphEdge): number => (e.s === own ? e.t : e.s);
      const sorted = [...list].sort((a, b) =>
        records[other(a)].entry.title.localeCompare(
          records[other(b)].entry.title,
        ),
      );
      const more = sorted.length - 40;
      return rows(title, String(sorted.length), [
        ...sorted.slice(0, 40).map((e) => {
          const t = other(e);
          const names = e.w ?? [];
          return nodeRow(
            t,
            records[t].entry.procedure
              ? unitOf(records[t].entry.procedure?.file)
              : displayName(subsystems[t]),
            names.length
              ? names.slice(0, 3).join(", ") +
                  (names.length > 3 ? ` and ${names.length - 3} more` : "")
              : undefined,
          );
        }),
        ...(more > 0
          ? [h("p", { class: "empty" }, `${more} more are on the chart.`)]
          : []),
      ]);
    };
    const kind = (list: GraphEdge[], k: EdgeKind): GraphEdge[] =>
      list.filter((e) => e.k === k);
    const ownCurios = curioByMachine.get(r.entry.id) ?? [];
    const facts = procedure
      ? [
          `${displayName(r.entry.subsystem)} group`,
          count(procedure.end - procedure.line + 1, "line"),
          count(r.inCalls, "caller"),
          count(r.outCalls, "call"),
        ]
      : [
          `${displayName(r.entry.subsystem)} group`,
          KIND_NAMES[r.entry.kind] ?? r.entry.kind,
          count(r.entry.states, "state"),
          count(r.entry.transitions, "transition"),
        ];
    return [
      h(
        "div",
        { class: "now" },
        h("h2", { class: procedure ? "mono" : undefined }, r.entry.title),
        h("p", {}, r.entry.summary),
        h("ul", { class: "facts" }, ...facts.map((f) => h("li", {}, f))),
        h(
          "div",
          { class: "controls" },
          procedure
            ? h(
                "a",
                {
                  class: "btn solid",
                  href: sourceUrl(procedure),
                  rel: "noopener",
                },
                "Open source",
              )
            : h(
                "a",
                { class: "btn solid", href: `#/m/${r.entry.id}` },
                "Open and run",
              ),
          h(
            "button",
            {
              class: "btn",
              type: "button",
              "data-key": "around",
              onclick: () => isolate(egoDepth ? 0 : 1),
            },
            egoDepth ? "Whole chart" : "Only its neighbors",
          ),
          h(
            "button",
            {
              class: "btn",
              type: "button",
              "data-key": "route",
              onclick: () => {
                pathFrom = own;
                pickingPathTarget = true;
                updateBanner();
              },
            },
            "Route to…",
          ),
          simNodes[own].pinned
            ? h(
                "button",
                {
                  class: "btn",
                  type: "button",
                  onclick: () => {
                    simNodes[own].pinned = false;
                    reheat(0.2);
                    renderPanel();
                  },
                },
                "Unpin",
              )
            : null,
          h(
            "button",
            {
              class: "btn",
              type: "button",
              "data-key": "close",
              onclick: () => select(null),
            },
            "Close",
          ),
        ),
      ),
      found,
      r.stateVar
        ? h(
            "dl",
            { class: "kv" },
            h("dt", {}, "State variable"),
            h("dd", {}, h("code", {}, r.stateVar)),
          )
        : null,
      h(
        "p",
        { class: "g-key" },
        h("i", { class: "k-out" }),
        "leaves it",
        h("i", { class: "k-in" }),
        "arrives",
      ),
      linked("Part of", kind(incEdges, "hierarchy")),
      linked("Sub-machines", kind(outEdges, "hierarchy")),
      linked("Calls", kind(outEdges, "calls")),
      linked("Called by", kind(incEdges, "calls")),
      linked("States that open other machines", kind(outEdges, "link")),
      linked("Opened from states of", kind(incEdges, "link")),
      linked("Describes the same procedure", kind(outEdges, "shared")),
      linked("Described by", kind(incEdges, "models")),
      linked("Calls in the code", kind(outEdges, "code")),
      linked("Called in the code by", kind(incEdges, "code")),
      linked("Procedures it describes", kind(outEdges, "models")),
      !detailed && r.entry.functions.length
        ? h(
            "section",
            {},
            h(
              "h3",
              {},
              "Procedures it describes",
              h("span", {}, String(r.entry.functions.length)),
            ),
            h(
              "p",
              { class: "empty" },
              h("code", {}, r.entry.functions.join(", ")),
            ),
          )
        : null,
      ownCurios.length
        ? h(
            "section",
            {},
            h("h3", {}, "Curiosities", h("span", {}, String(ownCurios.length))),
            h(
              "ul",
              { class: "notes" },
              ...ownCurios.map((c) =>
                h("li", {}, h("b", {}, `${c.title}. `), c.text),
              ),
            ),
          )
        : null,
    ];
  };

  const layersPane = (): Child[] => {
    const toggle = <T>(
      set: Set<T>,
      value: T,
      key: string,
      text: Child[],
      title?: string,
    ): HTMLElement =>
      h(
        "button",
        {
          type: "button",
          class: "chip",
          "data-key": key,
          title,
          "aria-pressed": String(set.has(value)),
          onclick: () => {
            if (!set.delete(value)) set.add(value);
            applyFilters();
          },
        },
        ...text,
      );
    const option = (
      label: string,
      value: boolean,
      change: (v: boolean) => void,
    ): HTMLElement => {
      const id = `o-${label.replace(/\W+/g, "-").toLowerCase()}`;
      const input = h("input", {
        type: "checkbox",
        class: "switch",
        id,
        "data-key": id,
        onchange: (ev) => change((ev.target as HTMLInputElement).checked),
      }) as HTMLInputElement;
      input.checked = value;
      return h(
        "div",
        { class: "var opt" },
        h("label", { for: id }, label),
        input,
      );
    };
    const slider = (
      label: string,
      min: number,
      max: number,
      step: number,
      value: number,
      change: (v: number) => void,
    ): HTMLElement => {
      const id = `o-${label.replace(/\W+/g, "-").toLowerCase()}`;
      return h(
        "div",
        { class: "var opt" },
        h("label", { for: id }, label),
        h("input", {
          type: "range",
          id,
          min,
          max,
          step,
          value,
          oninput: (ev) =>
            change(Number((ev.target as HTMLInputElement).value)),
        }),
      );
    };
    const applied = (set: (v: boolean) => void) => (v: boolean) => {
      set(v);
      applyFilters();
    };
    return [
      h(
        "section",
        {},
        h("h3", {}, "Links"),
        h(
          "div",
          { class: "chips" },
          ...edgeKinds.map((k) =>
            toggle(
              enabledEdges,
              k,
              `e-${k}`,
              [EDGE_META[k].label, h("b", {}, String(edgeCounts[k]))],
              EDGE_META[k].desc,
            ),
          ),
        ),
      ),
      h(
        "section",
        {},
        h("h3", {}, "Kinds"),
        h(
          "div",
          { class: "chips" },
          ...nodeKinds.map((k) =>
            toggle(enabledKinds, k, `k-${k}`, [KIND_NAMES[k]]),
          ),
        ),
      ),
      h(
        "section",
        {},
        h("h3", {}, "Levels, from the whole program to one procedure"),
        h(
          "div",
          { class: "chips" },
          ...levels.map((lv) =>
            toggle(enabledLevels, lv, `l-${lv}`, [
              h("b", {}, String(lv)),
              LEVELS[lv],
            ]),
          ),
        ),
      ),
      h(
        "section",
        {},
        h("h3", {}, "Show only"),
        h(
          "div",
          { class: "vars" },
          option(
            "Machines with curiosities",
            onlyCuriosities,
            applied((v) => {
              onlyCuriosities = v;
            }),
          ),
          option(
            "Machines with findings",
            onlyFindings,
            applied((v) => {
              onlyFindings = v;
            }),
          ),
          option(
            "Machines read in the shipped program",
            onlyNative,
            applied((v) => {
              onlyNative = v;
            }),
          ),
          option(
            "Marks with a link",
            hideOrphans,
            applied((v) => {
              hideOrphans = v;
            }),
          ),
          option(
            "With one group: its neighbors in other groups",
            includeCrossSlice,
            applied((v) => {
              includeCrossSlice = v;
            }),
          ),
        ),
      ),
      h("section", {}, h("h3", {}, "Colors"), colorSelect),
      h(
        "section",
        {},
        h("h3", {}, "Arrangement"),
        h(
          "div",
          { class: "vars" },
          slider("Pull to the headland", 0, 0.12, 0.005, clusterPull, (v) => {
            clusterPull = v;
            reheat(0.3);
          }),
          slider(
            "Distance between marks",
            60,
            detailed ? 1400 : 8000,
            20,
            repulsion,
            (v) => {
              repulsion = v;
              reheat(0.3);
            },
          ),
        ),
      ),
      h(
        "div",
        { class: "controls" },
        h(
          "button",
          {
            class: "btn",
            type: "button",
            "data-key": "reset",
            onclick: () => {
              for (const k of EDGE_KINDS) enabledEdges.delete(k);
              for (const k of DEFAULT_EDGES) enabledEdges.add(k);
              for (const k of nodeKinds) enabledKinds.add(k);
              for (const lv of levels) enabledLevels.add(lv);
              onlyCuriosities = onlyFindings = onlyNative = hideOrphans = false;
              includeCrossSlice = true;
              ({ clusterPull, repulsion } = forces(detailed));
              for (const n of simNodes) n.pinned = false;
              sim.alpha = 0;
              settle();
              egoDepth = 0;
              clearSearch();
              showSlice("");
            },
          },
          "Reset the chart",
        ),
      ),
    ];
  };

  const pathPane = (): Child[] => {
    const picker = (
      label: string,
      current: number | null,
      pick: (idx: number) => void,
    ): HTMLElement => {
      const id = `route-${label.toLowerCase()}`;
      const list = h("div", { class: "g-links" });
      let first: number | undefined;
      const input = h("input", {
        type: "search",
        class: "field",
        id,
        autocomplete: "off",
        placeholder: detailed ? "Machine or procedure" : "Machine",
        value: current === null ? "" : records[current].entry.title,
        onkeydown: (ev) => {
          if ((ev as KeyboardEvent).key === "Enter" && first !== undefined)
            pick(first);
        },
        oninput: (ev) => {
          const val = (ev.target as HTMLInputElement).value
            .trim()
            .toLowerCase();
          const found = val
            ? records
                .filter((r) =>
                  `${r.entry.title} ${r.entry.id} ${r.entry.functions.join(" ")}`
                    .toLowerCase()
                    .includes(val),
                )
                .slice(0, 8)
            : [];
          first = found[0]?.idx;
          list.replaceChildren(
            ...found.map((r) => {
              const row = nodeRow(
                r.idx,
                displayName(r.entry.subsystem),
              ).cloneNode(true) as HTMLElement;
              row.addEventListener("click", () => pick(r.idx));
              return row;
            }),
          );
        },
      });
      return h(
        "div",
        { class: "g-picker" },
        h("label", { for: id }, label),
        input,
        list,
      );
    };
    const changed = (idx?: number): void => {
      recomputePath();
      updateBanner();
      renderPanel();
      if (activePath) {
        toChart();
        const pts = activePath.nodes.map((i) => simNodes[i]);
        const xs = pts.map((p) => p.x);
        const ys = pts.map((p) => p.y);
        const w = Math.max(...xs) - Math.min(...xs) + 260;
        const hh = Math.max(...ys) - Math.min(...ys) + 80;
        const { top, foot } = margins();
        const zoom = Math.min(
          painter.width / w,
          (painter.height - top - foot) / hh,
          1.6,
        );
        flyTo(
          (Math.max(...xs) + Math.min(...xs)) / 2,
          (Math.max(...ys) + Math.min(...ys)) / 2 - (top - foot) / 2 / zoom,
          zoom,
        );
      } else if (idx !== undefined)
        flyTo(simNodes[idx].x, simNodes[idx].y, Math.max(cam.zoom, 0.9));
    };
    const directed = h("input", {
      type: "checkbox",
      class: "switch",
      id: "route-directed",
      "data-key": "route-directed",
      onchange: (ev) => {
        pathDirected = (ev.target as HTMLInputElement).checked;
        changed();
      },
    }) as HTMLInputElement;
    directed.checked = pathDirected;
    const result: Child[] = [];
    if (pathFrom !== null && pathTo !== null && !activePath)
      result.push(
        h(
          "p",
          { class: "empty" },
          `No ${pathDirected ? "route in the direction of the links" : "route"} with the links that are shown. More links can be turned on under Layers.`,
        ),
      );
    if (activePath) {
      const { nodes, edges } = activePath;
      result.push(
        h(
          "section",
          {},
          h(
            "h3",
            {},
            "Shortest route",
            h("span", {}, count(edges.length, "step")),
          ),
          h(
            "ol",
            { class: "log route" },
            h(
              "li",
              {},
              h(
                "button",
                { type: "button", onclick: () => select(nodes[0], true) },
                records[nodes[0]].entry.title,
              ),
            ),
            ...edges.map((e, i) => {
              const back = e.k !== "shared" && e.s === nodes[i + 1];
              return h(
                "li",
                {},
                h(
                  "small",
                  {},
                  `${EDGE_META[e.k].label}${back ? ", against the direction" : ""}`,
                ),
                h(
                  "button",
                  { type: "button", onclick: () => select(nodes[i + 1], true) },
                  records[nodes[i + 1]].entry.title,
                ),
                e.w?.length ? h("code", {}, e.w.join(", ")) : null,
              );
            }),
          ),
        ),
      );
    }
    const act = (
      text: string,
      disabled: boolean,
      onclick: () => void,
    ): HTMLElement =>
      h(
        "button",
        {
          class: "btn",
          type: "button",
          "data-key": `p-${text}`,
          disabled,
          onclick,
        },
        text,
      );
    return [
      h(
        "p",
        { class: "empty" },
        `How any two ${detailed ? "machines or procedures" : "machines"} connect.`,
      ),
      picker("From", pathFrom, (idx) => {
        pathFrom = idx;
        changed(idx);
        if (pathTo === null) document.getElementById("route-to")?.focus();
      }),
      picker("To", pathTo, (idx) => {
        pathTo = idx;
        changed(idx);
      }),
      h(
        "div",
        { class: "var opt" },
        h(
          "label",
          { for: "route-directed" },
          "Only in the direction of the links",
        ),
        directed,
      ),
      h(
        "div",
        { class: "controls" },
        act("Pick the end on the chart", pathFrom === null, () => {
          pickingPathTarget = true;
          updateBanner();
        }),
        act("Swap", pathFrom === null && pathTo === null, () => {
          [pathFrom, pathTo] = [pathTo, pathFrom];
          changed();
        }),
        act("Clear", pathFrom === null && pathTo === null, () => {
          pathFrom = pathTo = null;
          pickingPathTarget = false;
          changed();
        }),
      ),
      ...result,
    ];
  };

  function renderPanel(): void {
    tabs.mark(tab);
    hovered = null;
    refill(
      pane,
      tab === "inspect"
        ? inspectPane()
        : tab === "layers"
          ? layersPane()
          : pathPane(),
    );
  }

  // ---------- pointer and keys ----------
  const hitNode = (x: number, y: number, slack = 7): number | null => {
    const wx = cam.x + (x - painter.width / 2) / cam.zoom;
    const wy = cam.y + (y - painter.height / 2) / cam.zoom;
    let best: number | null = null;
    let bestD = Infinity;
    for (const n of simNodes) {
      if (!n.visible) continue;
      // Machines win over the procedures around them.
      const d =
        Math.hypot(n.x - wx, n.y - wy) * cam.zoom -
        painter.radius(n.idx, cam.zoom) -
        (records[n.idx].entry.procedure ? 0 : 3);
      if (d <= slack && d < bestD) {
        bestD = d;
        best = n.idx;
      }
    }
    return best;
  };

  const showTip = (idx: number | null, x = 0, y = 0): void => {
    tip.hidden = idx === null;
    if (idx === null) return;
    const r = records[idx];
    const extra = [
      r.curiosities ? count(r.curiosities, "curiosity", "curiosities") : "",
      r.findings ? count(r.findings, "finding") : "",
    ]
      .filter(Boolean)
      .join(", ");
    tip.replaceChildren(
      h("b", {}, r.entry.title),
      h(
        "small",
        {},
        r.entry.procedure
          ? `${unitOf(r.entry.procedure.file)}.PAS, ${count(r.inCalls, "caller")}, ${count(r.outCalls, "call")}`
          : `${displayName(r.entry.subsystem)}, ${count(r.entry.states, "state")}, ${count(r.degree, "link")}`,
      ),
      extra ? h("small", {}, extra) : "",
    );
    tip.style.left = `${Math.min(Math.max(x + 16, 12), Math.max(painter.width - tip.offsetWidth - 14, 12))}px`;
    tip.style.top = `${y + 24 + tip.offsetHeight > painter.height ? y - tip.offsetHeight - 14 : y + 18}px`;
  };

  attachGestures(overlay, {
    pan(dx, dy) {
      flight = null;
      cam.x -= dx / cam.zoom;
      cam.y -= dy / cam.zoom;
      wake();
    },
    zoom: (factor, x, y) => {
      showTip(null);
      zoomBy(factor, x, y);
    },
    grab(x, y) {
      const hit = hitNode(x, y, 3);
      showTip(null);
      if (hit === null) return null;
      const n = simNodes[hit];
      return (px, py) => {
        n.x = cam.x + (px - painter.width / 2) / cam.zoom;
        n.y = cam.y + (py - painter.height / 2) / cam.zoom;
        n.pinned = true;
        reheat(0.12);
      };
    },
    drop: () => renderPanel(),
    tap(_, x, y) {
      const hit = hitNode(x, y, 10);
      if (hit !== null || !pickingPathTarget) select(hit);
    },
    hover(x, y, inside) {
      const hit = inside ? hitNode(x, y) : null;
      overlay.style.cursor = hit === null ? "" : "pointer";
      if (hit !== hovered) {
        hovered = hit;
        wake("overlay");
      }
      // The name plate on the chart carries the title; the tip adds the facts.
      showTip(hit, x, y);
    },
  });
  overlay.addEventListener("dblclick", (ev) => {
    const r = overlay.getBoundingClientRect();
    const hit = hitNode(ev.clientX - r.left, ev.clientY - r.top);
    if (hit === null) {
      zoomBy(1.6, ev.clientX - r.left, ev.clientY - r.top);
      return;
    }
    const { entry } = records[hit];
    if (entry.procedure)
      window.open(sourceUrl(entry.procedure), "_blank", "noopener");
    else location.hash = `#/m/${entry.id}`;
  });
  overlay.addEventListener("keydown", (ev) => {
    const step = 90 / cam.zoom;
    const moves: Record<string, () => void> = {
      ArrowLeft: () => flyTo(cam.x - step, cam.y, cam.zoom, 120),
      ArrowRight: () => flyTo(cam.x + step, cam.y, cam.zoom, 120),
      ArrowUp: () => flyTo(cam.x, cam.y - step, cam.zoom, 120),
      ArrowDown: () => flyTo(cam.x, cam.y + step, cam.zoom, 120),
      "+": () => stepZoom(1.4),
      "=": () => stepZoom(1.4),
      "-": () => stepZoom(1 / 1.4),
      "0": showAll,
      Escape: () => select(null),
    };
    const move = moves[ev.key];
    if (!move || ev.ctrlKey || ev.metaKey) return;
    ev.preventDefault();
    move();
  });

  // ---------- mount ----------
  main.replaceChildren(
    h(
      "div",
      { class: "graph-view" },
      h("h1", { class: "sr" }, "Graph of the machines and the code"),
      h(
        "div",
        { class: "graph-stage" },
        h(
          "div",
          { class: "graph-bar" },
          searchInput,
          sliceSelect,
          detailSelect,
        ),
        canvasWrap,
      ),
      h(
        "aside",
        { class: "panel", "aria-label": "Chart panel" },
        tabs.el,
        pane,
      ),
    ),
  );
  let framed = false;
  const resize = (): void => {
    const r = canvasWrap.getBoundingClientRect();
    if (
      r.width < 2 ||
      r.height < 2 ||
      (r.width === painter.width && r.height === painter.height && framed)
    )
      return;
    painter.resize(r.width, r.height);
    if (!framed) {
      framed = true;
      if (selected !== null)
        flyTo(
          simNodes[selected].x,
          simNodes[selected].y,
          detailed ? 1.15 : 0.8,
          0,
        );
      else fit(0);
    }
    wake();
  };
  findMatches();
  applyFilters();
  resize();
  const observer = new ResizeObserver(resize);
  observer.observe(canvasWrap);

  return () => {
    disposed = true;
    cancelAnimationFrame(frame);
    observer.disconnect();
  };
}
