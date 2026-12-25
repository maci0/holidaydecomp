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
  ForceSimulation,
  type SimNode,
  type SliceAnchor,
  computeSliceAnchors,
  createSimNodes,
} from "./graph-sim";
import { REPO, displayName } from "./names";

export type GraphMachineEntry = {
  id: string;
  title: string;
  level: number;
  parent: string | null;
  subsystem: string;
  kind: string;
  summary: string;
  states: number;
  transitions: number;
  native: boolean;
  functions: string[];
  procedure?: ProcedureInfo;
};

export function procedureEntry(p: ProcedureInfo): GraphMachineEntry {
  const unit = p.file.split("/").pop();
  return {
    id: p.id,
    title: p.name,
    level: PROCEDURE_LEVEL,
    parent: null,
    subsystem: p.slice,
    kind: "procedure",
    summary: `${unit}, lines ${p.line} to ${p.end}.`,
    states: 0,
    transitions: 0,
    native: false,
    functions: [p.name],
    procedure: p,
  };
}

const sourceUrl = (p: ProcedureInfo): string => `${REPO}${p.file}#L${p.line}-L${p.end}`;

export type GraphViewContext = {
  main: HTMLElement;
  byId: Map<string, GraphMachineEntry>;
  graph: KnowledgeGraph;
  // Whether the graph has the Pascal procedures too, and how to switch.
  detailed: boolean;
  onDetail: (query: URLSearchParams) => void;
  curiosities: Curiosity[];
  query: URLSearchParams;
  onUrlChange?: (query: URLSearchParams) => void;
};

type Child = Node | string | null | undefined | false;
type Attrs = Record<
  string,
  string | number | boolean | ((e: Event) => void) | undefined
>;
type ColorMode = "subsystem" | "kind" | "level" | "evidence";

const LEVELS = ["Process", "Slice overview", "Feature", "Component", "Micro", "Procedure"];
const PROCEDURE_LEVEL = 5;
const ALL_KINDS = [
  "fsm",
  "sequence",
  "dispatcher",
  "lifecycle",
  "protocol",
  "flags",
  "procedure",
] as const;
const EDGE_KINDS: EdgeKind[] = ["hierarchy", "calls", "link", "shared", "models", "code"];
const DEFAULT_EDGES: EdgeKind[] = ["hierarchy", "calls", "link", "models", "code"];
const noEdges = (): Record<EdgeKind, number> => ({ hierarchy: 0, calls: 0, link: 0, shared: 0, models: 0, code: 0 });

const EDGE_META: Record<
  EdgeKind,
  { label: string; color: string; desc: string }
> = {
  hierarchy: {
    label: "Hierarchy",
    color: "#ffbf3c",
    desc: "Parent machine contains child machine",
  },
  calls: {
    label: "Calls",
    color: "#3fe6c8",
    desc: "Transition invokes a procedure owned by target machine",
  },
  link: {
    label: "State links",
    color: "#7fa2ff",
    desc: "State drills down into another machine outside its parent",
  },
  shared: {
    label: "Shared fn",
    color: "#c58cff",
    desc: "Two machines share the same source procedure",
  },
  models: {
    label: "Models",
    color: "#ff9d6e",
    desc: "Machine describes this Pascal procedure",
  },
  code: {
    label: "Code calls",
    color: "#4f9fb5",
    desc: "Pascal procedure calls another or sets it as a handler",
  },
};

const KIND_COLORS: Record<string, string> = {
  fsm: "#ffbf3c",
  sequence: "#ffdc7e",
  dispatcher: "#2fd3c1",
  lifecycle: "#7fa2ff",
  protocol: "#c58cff",
  flags: "#98a2c6",
  procedure: "#5c9eb0",
};

const LEVEL_COLORS = ["#ffdc7e", "#ffbf3c", "#2fd3c1", "#7fa2ff", "#98a2c6", "#5c9eb0"];

const SLICE_PALETTE = [
  "#ffbf3c",
  "#2fd3c1",
  "#ff7f66",
  "#7fa2ff",
  "#c58cff",
  "#7be882",
  "#f48fb1",
  "#dfe9ec",
  "#ffd54f",
  "#64b5f6",
  "#a5d6a7",
  "#ce93d8",
];

function h(tag: string, attrs: Attrs = {}, ...kids: Child[]): HTMLElement {
  const el = document.createElement(tag);
  for (const [k, v] of Object.entries(attrs)) {
    if (v === undefined || v === false) continue;
    if (typeof v === "function")
      el.addEventListener(k.slice(2), v as EventListener);
    else if (k === "class") el.className = String(v);
    else if (v === true) el.setAttribute(k, "");
    else el.setAttribute(k, String(v));
  }
  for (const c of kids) if (c) el.append(c);
  return el;
}

type NodeRecord = {
  idx: number;
  entry: GraphMachineEntry;
  curiosities: number;
  findings: number;
  notes: number;
  stateVar?: string;
  degree: number;
  inCalls: number;
  outCalls: number;
};

type Camera = {
  x: number;
  y: number;
  zoom: number;
  tx: number;
  ty: number;
  tzoom: number;
  animating: boolean;
};

type Box = { x0: number; y0: number; x1: number; y1: number };

// Badge positions relative to a slice's centroid, nearest first.
const BADGE_OFFSETS: readonly (readonly [number, number])[] = [
  0, -24, 24, -48, 48, -72, 72, -96, 96,
]
  .flatMap((dy) =>
    [0, -40, 40, -80, 80, -120, 120].map((dx) => [dx, dy] as const),
  )
  .sort((a, b) => Math.hypot(...a) - Math.hypot(...b));

function overlaps(boxes: Box[], b: Box): boolean {
  for (const o of boxes) {
    if (b.x0 < o.x1 && b.x1 > o.x0 && b.y0 < o.y1 && b.y1 > o.y0) return true;
  }
  return false;
}

export function renderGraphView(ctx: GraphViewContext): () => void {
  const { main, byId, graph, detailed, curiosities, query, onUrlChange } = ctx;
  const edgeKinds = EDGE_KINDS.filter((k) => detailed || (k !== "models" && k !== "code"));
  const nodeKinds = ALL_KINDS.filter((k) => detailed || k !== "procedure");
  const levels = LEVELS.map((_, i) => i).filter((lv) => detailed || lv !== PROCEDURE_LEVEL);

  // Map graph nodes to index entries.
  const idToIdx = new Map<string, number>();
  const records: NodeRecord[] = [];
  const subsystems: string[] = [];
  const sliceSet = new Set<string>();
  const curioByMachine = new Map<string, Curiosity[]>();
  for (const c of curiosities) {
    for (const id of new Set([c.machine, ...(c.machines ?? [])])) {
      const list = curioByMachine.get(id);
      if (list) list.push(c);
      else curioByMachine.set(id, [c]);
    }
  }

  graph.nodes.forEach((meta, i) => {
    const entry = byId.get(meta.id);
    if (!entry) return;
    idToIdx.set(meta.id, i);
    sliceSet.add(entry.subsystem);
    subsystems.push(entry.subsystem);
    records.push({
      idx: i,
      entry,
      curiosities: meta.curiosities,
      findings: meta.findings,
      notes: meta.notes,
      stateVar: meta.stateVar,
      degree: 0,
      inCalls: 0,
      outCalls: 0,
    });
  });

  // Compute global degree & call degrees for sizing and hub rankings.
  for (const e of graph.edges) {
    const a = records[e.s];
    const b = records[e.t];
    if (!a || !b) continue;
    a.degree++;
    b.degree++;
    if (e.k === "calls" || e.k === "code") {
      a.outCalls++;
      b.inCalls++;
    }
  }

  const allSlices = [...sliceSet].sort();
  const sliceColor = new Map<string, string>();
  for (const [i, s] of allSlices.entries())
    sliceColor.set(s, SLICE_PALETTE[i % SLICE_PALETTE.length]);

  const anchors: Map<string, SliceAnchor> = computeSliceAnchors(subsystems);
  const simNodes: SimNode[] = createSimNodes(
    records.map((r) => {
      const base =
        r.entry.level === 0
          ? 14
          : r.entry.level === 1
            ? 10
            : r.entry.procedure
              ? 2.6 + Math.min(Math.sqrt(r.degree) * 0.75, 6)
              : 4.6 + Math.min(Math.sqrt(r.degree) * 1.15, 7.5);
      return {
        idx: r.idx,
        level: r.entry.level,
        subsystem: r.entry.subsystem,
        radius: base,
        mass: 1 + base * 0.22,
      };
    }),
    anchors,
  );
  const sim = new ForceSimulation(simNodes);

  // ---------- interactive state ----------
  const initialFocus = query.get("focus");
  const initialSlice = query.get("slice");
  const initialQ = query.get("q") ?? "";

  const enabledEdges = new Set<EdgeKind>(DEFAULT_EDGES);
  const enabledKinds = new Set<string>(ALL_KINDS);
  const enabledLevels = new Set<number>(levels);
  let sliceFilter =
    initialSlice && sliceSet.has(initialSlice) ? initialSlice : "";
  let includeCrossSlice = true;
  let onlyCuriosities = false;
  let onlyFindings = false;
  let onlyNative = false;
  let hideOrphans = false;
  let colorMode: ColorMode = "subsystem";
  let searchText = initialQ;
  let clusterPull = 0.032;
  let repulsion = 2400;
  let physicsRunning = true;

  let selectedIdx: number | null =
    initialFocus && idToIdx.has(initialFocus)
      ? (idToIdx.get(initialFocus) as number)
      : null;
  let hoveredIdx: number | null = null;
  let egoDepth = 0; // 0 = full filtered graph, 1..3 = isolated neighborhood around selectedIdx
  let egoHops: Map<number, number> | null = null;

  let pathFrom: number | null = selectedIdx;
  let pathTo: number | null = null;
  let pathDirected = false;
  let pickingPathTarget = false;
  let activePath: GraphPath | null = null;
  let pathNodeSet = new Set<number>();
  let pathEdgeSet = new Set<GraphEdge>();

  let tab: "inspect" | "filters" | "path" = "inspect";
  let activeAdj: Adjacency = buildAdjacency(
    records.length,
    graph.edges,
    enabledEdges,
  );
  let visibleEdges: GraphEdge[] = [];
  let availableEdgeCounts = noEdges();
  let visibleCount = records.length;
  let searchMatches = new Set<number>();

  // Camera state (world coords at viewport center + zoom scale).
  const cam: Camera = {
    x: 0,
    y: 0,
    zoom: 0.72,
    tx: 0,
    ty: 0,
    tzoom: 0.72,
    animating: false,
  };
  let pulsePhase = 0;

  // ---------- color & helpers ----------
  const nodeColor = (r: NodeRecord): string => {
    if (colorMode === "subsystem")
      return sliceColor.get(r.entry.subsystem) ?? "#ffbf3c";
    if (colorMode === "kind") return KIND_COLORS[r.entry.kind] ?? "#98a2c6";
    if (colorMode === "level") return LEVEL_COLORS[r.entry.level] ?? "#98a2c6";
    if (r.findings > 0) return "#ff6f59";
    if (r.curiosities > 0) return "#ffdc7e";
    if (r.entry.native) return "#3fe6c8";
    return "#5c9eb0";
  };

  const syncUrl = (): void => {
    const qs = new URLSearchParams();
    if (selectedIdx !== null) qs.set("focus", records[selectedIdx].entry.id);
    if (sliceFilter) qs.set("slice", sliceFilter);
    if (!detailed) qs.set("nodes", "machines");
    if (searchText.trim()) qs.set("q", searchText.trim());
    const next = `#/graph${qs.size ? `?${qs}` : ""}`;
    if (location.hash !== next) history.replaceState(null, "", next);
    onUrlChange?.(qs);
  };

  const flyTo = (wx: number, wy: number, targetZoom?: number): void => {
    cam.tx = wx;
    cam.ty = wy;
    cam.tzoom = targetZoom ?? Math.max(cam.zoom, 1.15);
    cam.animating = true;
  };

  const fitVisible = (animate = true): void => {
    const rect = canvasWrap.getBoundingClientRect();
    let minX = Infinity;
    let minY = Infinity;
    let maxX = -Infinity;
    let maxY = -Infinity;
    let n = 0;
    for (const sn of simNodes) {
      if (!sn.visible) continue;
      n++;
      if (sn.x < minX) minX = sn.x;
      if (sn.y < minY) minY = sn.y;
      if (sn.x > maxX) maxX = sn.x;
      if (sn.y > maxY) maxY = sn.y;
    }
    if (!n || rect.width < 10 || rect.height < 10) return;
    const pad = 90;
    const w = Math.max(maxX - minX + pad * 2, 220);
    const hh = Math.max(maxY - minY + pad * 2, 220);
    const z = Math.min(
      Math.max(Math.min(rect.width / w, rect.height / hh), 0.16),
      2.2,
    );
    const cx = (minX + maxX) * 0.5;
    const cy = (minY + maxY) * 0.5;
    if (animate) {
      flyTo(cx, cy, z);
    } else {
      cam.x = cam.tx = cx;
      cam.y = cam.ty = cy;
      cam.zoom = cam.tzoom = z;
      cam.animating = false;
    }
  };

  const recomputePath = (): void => {
    activePath = null;
    pathNodeSet = new Set();
    pathEdgeSet = new Set();
    if (pathFrom === null || pathTo === null) return;
    const p = findShortestPath(activeAdj, pathFrom, pathTo, pathDirected);
    if (!p) return;
    activePath = p;
    pathNodeSet = new Set(p.nodes);
    pathEdgeSet = new Set(p.edges);
  };

  const applyFilters = (reheatSim = true): void => {
    activeAdj = buildAdjacency(records.length, graph.edges, enabledEdges);
    if (selectedIdx !== null && egoDepth > 0) {
      egoHops = collectNeighborhood(activeAdj, selectedIdx, egoDepth);
    } else {
      egoHops = null;
    }

    // Search matches (non-filtering highlight unless jumped).
    const terms = searchText.trim().toLowerCase().split(/\s+/).filter(Boolean);
    searchMatches = new Set();
    if (terms.length) {
      for (const r of records) {
        const hay =
          `${r.entry.title} ${r.entry.id} ${r.entry.subsystem} ${r.entry.functions.join(" ")} ${r.stateVar ?? ""}`.toLowerCase();
        if (terms.every((t) => hay.includes(t))) searchMatches.add(r.idx);
      }
    }

    // Base filter pass.
    const baseVis = new Set<number>();
    for (const r of records) {
      if (egoHops && !egoHops.has(r.idx)) continue;
      if (!enabledKinds.has(r.entry.kind)) continue;
      if (!enabledLevels.has(r.entry.level)) continue;
      if (onlyCuriosities && r.curiosities === 0) continue;
      if (onlyFindings && r.findings === 0) continue;
      if (onlyNative && !r.entry.native) continue;
      if (sliceFilter && !egoHops && r.entry.subsystem !== sliceFilter)
        continue;
      baseVis.add(r.idx);
    }

    // Optionally include 1-hop cross-slice neighbors when filtering by slice.
    if (sliceFilter && !egoHops && includeCrossSlice) {
      const extra: number[] = [];
      for (const i of baseVis) {
        for (const e of activeAdj.out[i]) extra.push(e.s === i ? e.t : e.s);
        for (const e of activeAdj.inc[i]) extra.push(e.t === i ? e.s : e.t);
      }
      for (const x of extra) {
        const r = records[x];
        if (!r) continue;
        if (
          !enabledKinds.has(r.entry.kind) ||
          !enabledLevels.has(r.entry.level)
        )
          continue;
        baseVis.add(x);
      }
    }

    // Keep selected node visible when active outside explicit ego/slice scopes.
    if (selectedIdx !== null && !egoHops && !sliceFilter)
      baseVis.add(selectedIdx);

    availableEdgeCounts = noEdges();
    visibleEdges = [];
    for (const e of graph.edges) {
      if (!baseVis.has(e.s) || !baseVis.has(e.t)) continue;
      availableEdgeCounts[e.k]++;
      if (enabledEdges.has(e.k)) visibleEdges.push(e);
    }

    if (hideOrphans) {
      const connected = new Set<number>();
      for (const e of visibleEdges) {
        connected.add(e.s);
        connected.add(e.t);
      }
      if (selectedIdx !== null) connected.add(selectedIdx);
      for (const i of [...baseVis]) {
        if (!connected.has(i)) baseVis.delete(i);
      }
    }

    visibleCount = 0;
    for (const sn of simNodes) {
      sn.visible = baseVis.has(sn.idx);
      if (sn.visible) visibleCount++;
    }

    recomputePath();
    if (reheatSim) sim.reheat(egoHops ? 0.65 : 0.4);
    updateToolbarCounts();
    updateBanner();
    renderPanel();
    syncUrl();
  };

  const selectNode = (idx: number | null, fly = false): void => {
    if (pickingPathTarget && idx !== null && pathFrom !== null) {
      pickingPathTarget = false;
      pathTo = idx;
      tab = "path";
      recomputePath();
      renderPanel();
      updateBanner();
      return;
    }
    selectedIdx = idx;
    if (idx !== null && pathFrom === null) pathFrom = idx;
    if (idx === null && egoDepth > 0) {
      egoDepth = 0;
      applyFilters(true);
    } else if (egoDepth > 0 && idx !== null) {
      applyFilters(true);
      fitVisible(true);
    } else {
      renderPanel();
      updateBanner();
      syncUrl();
    }
    if (idx !== null && fly) {
      const sn = simNodes[idx];
      if (sn) flyTo(sn.x, sn.y, Math.max(cam.zoom, 1.2));
    }
  };

  const setEgoDepth = (depth: number): void => {
    if (selectedIdx === null) return;
    egoDepth = depth;
    applyFilters(true);
    const egoCfg = {
      clusterPull,
      repulsion,
      egoSeed: egoHops ? selectedIdx : null,
      egoHops,
    };
    for (let i = 0; i < 28; i++) sim.step(visibleEdges, egoCfg);
    fitVisible(true);
  };

  // ---------- DOM construction ----------
  const canvas = document.createElement("canvas");
  const canvasWrap = h("div", { class: "graph-canvas" }, canvas);
  const tip = h("div", { class: "tip", hidden: true });
  const banner = h("div", { class: "graph-banner", hidden: true });
  const statusHint = h("div", { class: "hint" });

  // Top control bar
  const searchInput = h("input", {
    type: "search",
    class: "graph-search",
    placeholder: "Find a machine or procedure",
    "aria-label": "Filter knowledge graph",
    value: searchText,
    oninput: (ev) => {
      searchText = (ev.target as HTMLInputElement).value;
      applyFilters(false);
    },
    onkeydown: (ev) => {
      const ke = ev as KeyboardEvent;
      if (ke.key === "Enter" && searchMatches.size > 0) {
        const wanted = searchText.trim().toLowerCase();
        const exact = (i: number): number =>
          Number([records[i].entry.title, records[i].entry.id].some((name) => name.toLowerCase() === wanted));
        const best = [...searchMatches].sort(
          (a, b) =>
            exact(b) - exact(a) ||
            records[a].entry.level - records[b].entry.level ||
            records[b].degree - records[a].degree,
        )[0];
        selectNode(best, true);
      } else if (ke.key === "Escape") {
        searchText = "";
        (searchInput as HTMLInputElement).value = "";
        applyFilters(false);
      }
    },
  });

  const sliceSelect = h(
    "select",
    {
      class: "graph-select",
      "aria-label": "Filter by slice",
      onchange: (ev) => {
        sliceFilter = (ev.target as HTMLSelectElement).value;
        egoDepth = 0;
        applyFilters(true);
        setTimeout(() => fitVisible(true), 50);
      },
    },
    h(
      "option",
      { value: "", selected: !sliceFilter },
      `All ${allSlices.length} slices`,
    ),
    ...allSlices.map((s) =>
      h(
        "option",
        { value: s, selected: sliceFilter === s },
        `${displayName(s)} (${anchors.get(s)?.count ?? 0})`,
      ),
    ),
  );

  const colorSelect = h(
    "select",
    {
      class: "graph-select",
      "aria-label": "Color nodes by",
      onchange: (ev) => {
        colorMode = (ev.target as HTMLSelectElement).value as ColorMode;
        renderPanel();
      },
    },
    h("option", { value: "subsystem", selected: true }, "Color: Subsystem"),
    h("option", { value: "kind" }, "Color: Kind"),
    h("option", { value: "level" }, "Color: Level"),
    h("option", { value: "evidence" }, "Color: Evidence"),
  );

  const edgePills = new Map<
    EdgeKind,
    { btn: HTMLElement; count: HTMLElement }
  >();
  const edgeGroup = h(
    "div",
    { class: "graph-pills", role: "group", "aria-label": "Relationship types" },
    ...edgeKinds.map((k) => {
      const cnt = h("b", {}, "0");
      const btn = h(
        "button",
        {
          type: "button",
          class: "graph-pill",
          "aria-pressed": String(enabledEdges.has(k)),
          title: EDGE_META[k].desc,
          onclick: () => {
            if (enabledEdges.has(k)) enabledEdges.delete(k);
            else enabledEdges.add(k);
            btn.setAttribute("aria-pressed", String(enabledEdges.has(k)));
            applyFilters(true);
          },
        },
        h("i", { style: `background:${EDGE_META[k].color}` }),
        EDGE_META[k].label,
        cnt,
      );
      edgePills.set(k, { btn, count: cnt });
      return btn;
    }),
  );

  const detailSelect = h(
    "select",
    {
      class: "graph-select",
      "aria-label": "Nodes to show",
      onchange: (ev) => {
        const next = new URLSearchParams();
        if (selectedIdx !== null) next.set("focus", records[selectedIdx].entry.id);
        if (sliceFilter) next.set("slice", sliceFilter);
        if (searchText.trim()) next.set("q", searchText.trim());
        if ((ev.target as HTMLSelectElement).value === "machines") next.set("nodes", "machines");
        ctx.onDetail(next);
      },
    },
    h("option", { value: "procedures", selected: detailed }, "Machines + code"),
    h("option", { value: "machines", selected: !detailed }, "Machines only"),
  );

  const toolbar = h(
    "div",
    { class: "graph-bar" },
    searchInput,
    detailSelect,
    sliceSelect,
    colorSelect,
    edgeGroup,
  );

  const pauseBtn = h(
    "button",
    {
      class: "btn",
      type: "button",
      title: "Pause or resume force layout",
      onclick: () => {
        physicsRunning = !physicsRunning;
        pauseBtn.textContent = physicsRunning ? "Pause" : "Resume";
        if (physicsRunning) sim.reheat(0.35);
      },
    },
    "Pause",
  );

  canvasWrap.append(
    banner,
    statusHint,
    h(
      "div",
      { class: "zoom" },
      pauseBtn,
      h(
        "button",
        {
          class: "btn",
          type: "button",
          title: "Re-energize physics simulation",
          onclick: () => {
            physicsRunning = true;
            pauseBtn.textContent = "Pause";
            sim.reheat(0.85);
          },
        },
        "Re-layout",
      ),
      h(
        "button",
        {
          class: "btn icon",
          type: "button",
          "aria-label": "Zoom in",
          onclick: () => flyTo(cam.tx, cam.ty, Math.min(cam.tzoom * 1.35, 5)),
        },
        "+",
      ),
      h(
        "button",
        {
          class: "btn icon",
          type: "button",
          "aria-label": "Zoom out",
          onclick: () =>
            flyTo(cam.tx, cam.ty, Math.max(cam.tzoom / 1.35, 0.14)),
        },
        "−",
      ),
      h(
        "button",
        { class: "btn", type: "button", onclick: () => fitVisible(true) },
        "Fit",
      ),
    ),
    tip,
  );

  // Right inspector panel
  const pane = h("div", { class: "pane", role: "tabpanel" });
  const tabButtons = (["inspect", "filters", "path"] as const).map((t) =>
    h(
      "button",
      {
        type: "button",
        role: "tab",
        "data-tab": t,
        onclick: () => {
          tab = t;
          renderPanel();
        },
      },
      t === "inspect" ? "Inspect" : t === "filters" ? "Filters" : "Path",
    ),
  );

  const nodeCounts = (): string => {
    const procedures = simNodes.filter((sn) => sn.visible && records[sn.idx].entry.procedure).length;
    return `${visibleCount - procedures} machines${detailed ? ` · ${procedures} procedures` : ""}`;
  };

  const updateToolbarCounts = (): void => {
    for (const k of edgeKinds) {
      const p = edgePills.get(k);
      if (!p) continue;
      p.count.textContent = String(availableEdgeCounts[k]);
    }
    statusHint.textContent = `${nodeCounts()} · ${visibleEdges.length} links · Drag node to pin · Double-click to open`;
  };

  const updateBanner = (): void => {
    const items: Child[] = [];
    if (pickingPathTarget && pathFrom !== null) {
      items.push(
        h(
          "span",
          {},
          "Click any node to find a path from ",
          h("b", {}, records[pathFrom].entry.title),
        ),
        h(
          "button",
          {
            class: "btn",
            type: "button",
            onclick: () => {
              pickingPathTarget = false;
              updateBanner();
            },
          },
          "Cancel",
        ),
      );
    } else if (egoDepth > 0 && selectedIdx !== null) {
      items.push(
        h(
          "span",
          {},
          `Neighborhood (${egoDepth}-hop) of `,
          h("b", {}, records[selectedIdx].entry.title),
        ),
        egoDepth < 3
          ? h(
              "button",
              {
                class: "btn",
                type: "button",
                onclick: () => setEgoDepth(egoDepth + 1),
              },
              `${egoDepth + 1}-hop`,
            )
          : null,
        h(
          "button",
          {
            class: "btn",
            type: "button",
            onclick: () => {
              egoDepth = 0;
              applyFilters(true);
              setTimeout(() => fitVisible(true), 60);
            },
          },
          "Show full graph",
        ),
      );
    } else if (activePath) {
      items.push(
        h(
          "span",
          {},
          `Path (${activePath.edges.length} hops): `,
          h("b", {}, records[activePath.nodes[0]].entry.title),
          " → ",
          h(
            "b",
            {},
            records[activePath.nodes[activePath.nodes.length - 1]].entry.title,
          ),
        ),
        h(
          "button",
          {
            class: "btn",
            type: "button",
            onclick: () => {
              pathTo = null;
              recomputePath();
              updateBanner();
              renderPanel();
            },
          },
          "Clear path",
        ),
      );
    }
    banner.hidden = items.length === 0;
    banner.replaceChildren(...(items.filter(Boolean) as (Node | string)[]));
  };

  // ---------- inspector panes ----------
  const neighborRow = (
    idx: number,
    badge?: string,
    detail?: string,
  ): HTMLElement => {
    const r = records[idx];
    return h(
      "button",
      {
        type: "button",
        class: "g-link",
        onclick: () => selectNode(idx, true),
      },
      h("i", { class: "g-dot", style: `background:${nodeColor(r)}` }),
      h("span", { class: "g-link-title" }, r.entry.title),
      badge ? h("span", { class: "g-link-sub" }, badge) : null,
      detail ? h("small", {}, h("code", {}, detail)) : null,
    );
  };

  const inspectPane = (): Child[] => {
    if (selectedIdx === null) {
      // Overview: top hubs & cross-slice coupling bridges
      const topCalled = [...records]
        .filter((r) => !r.entry.procedure && simNodes[r.idx].visible && r.inCalls > 0)
        .sort((a, b) => b.inCalls - a.inCalls)
        .slice(0, 8);
      const topCallers = [...records]
        .filter((r) => !r.entry.procedure && simNodes[r.idx].visible && r.outCalls > 0)
        .sort((a, b) => b.outCalls - a.outCalls)
        .slice(0, 8);
      const topProcedures = records
        .filter((r) => r.entry.procedure && simNodes[r.idx].visible && r.inCalls > 0)
        .sort((a, b) => b.inCalls - a.inCalls)
        .slice(0, 8);
      const bridges = computeSliceCoupling(
        visibleEdges,
        subsystems,
        enabledEdges,
      ).slice(0, 10);

      const legendItems: [string, string][] =
        colorMode === "subsystem"
          ? allSlices.map((s) => [s, sliceColor.get(s) ?? "#ffbf3c"])
          : colorMode === "kind"
            ? nodeKinds.map((k): [string, string] => [k, KIND_COLORS[k]])
            : colorMode === "level"
              ? levels.map((i) => [`L${i} ${LEVELS[i]}`, LEVEL_COLORS[i]])
              : [
                  ["Finding", "#ff6f59"],
                  ["Curiosity", "#ffdc7e"],
                  ["Native", "#3fe6c8"],
                  ["Pascal source", "#5c9eb0"],
                ];

      return [
        h(
          "div",
          { class: "now" },
          h("span", { class: "eyebrow" }, "Dynamic knowledge graph"),
          h("b", {}, `${nodeCounts()} · ${visibleEdges.length} links`),
          h(
            "p",
            {},
            detailed
              ? "Large nodes are state machines, small ones the Pascal procedures of the game. Click a node to inspect it. Double-click opens a machine's simulator or a procedure's source."
              : "Click any node to inspect its callers, callees, hierarchy, and curiosities. Double-click to open its simulator.",
          ),
        ),
        topCalled.length
          ? h(
              "section",
              {},
              h("h3", {}, "Most called hubs", h("span", {}, "in-calls")),
              h(
                "div",
                { class: "g-links" },
                ...topCalled.map((r) =>
                  neighborRow(
                    r.idx,
                    String(r.inCalls),
                    displayName(r.entry.subsystem),
                  ),
                ),
              ),
            )
          : null,
        topCallers.length
          ? h(
              "section",
              {},
              h("h3", {}, "Top orchestrators", h("span", {}, "out-calls")),
              h(
                "div",
                { class: "g-links" },
                ...topCallers.map((r) =>
                  neighborRow(
                    r.idx,
                    String(r.outCalls),
                    displayName(r.entry.subsystem),
                  ),
                ),
              ),
            )
          : null,
        topProcedures.length
          ? h(
              "section",
              {},
              h("h3", {}, "Most called procedures", h("span", {}, "callers")),
              h("div", { class: "g-links" }, ...topProcedures.map((r) => neighborRow(r.idx, String(r.inCalls), r.entry.id))),
            )
          : null,
        bridges.length
          ? h(
              "section",
              {},
              h("h3", {}, "Strongest cross-slice bridges"),
              h(
                "div",
                { class: "g-links" },
                ...bridges.map((b) =>
                  h(
                    "button",
                    {
                      type: "button",
                      class: "g-link",
                      onclick: () => {
                        sliceFilter = b.a;
                        (sliceSelect as HTMLSelectElement).value = b.a;
                        includeCrossSlice = true;
                        egoDepth = 0;
                        applyFilters(true);
                        setTimeout(() => fitVisible(true), 60);
                      },
                    },
                    h("i", {
                      class: "g-dot",
                      style: `background:${sliceColor.get(b.a) ?? "#ffbf3c"}`,
                    }),
                    h(
                      "span",
                      { class: "g-link-title" },
                      `${displayName(b.a)} ↔ ${displayName(b.b)}`,
                    ),
                    h("span", { class: "g-link-sub" }, `${b.count} links`),
                  ),
                ),
              ),
            )
          : null,
        h(
          "section",
          {},
          h("h3", {}, `Legend (${colorMode})`),
          h(
            "div",
            { class: "legend" },
            ...legendItems.map(([label, col]) =>
              h(
                "span",
                {},
                h("i", { style: `background:${col}` }),
                displayName(label),
              ),
            ),
          ),
        ),
      ];
    }

    const r = records[selectedIdx];
    const sn = simNodes[selectedIdx];
    const outEdges = activeAdj.out[selectedIdx];
    const incEdges = activeAdj.inc[selectedIdx];

    const parents = incEdges.filter((e) => e.k === "hierarchy");
    const children = outEdges.filter((e) => e.k === "hierarchy");
    const callsOut = outEdges.filter((e) => e.k === "calls");
    const callsIn = incEdges.filter((e) => e.k === "calls");
    const stateOut = outEdges.filter((e) => e.k === "link");
    const stateIn = incEdges.filter((e) => e.k === "link");
    const shared = outEdges.filter((e) => e.k === "shared");
    const models = outEdges.filter((e) => e.k === "models");
    const modeledBy = incEdges.filter((e) => e.k === "models");
    const codeOut = outEdges.filter((e) => e.k === "code");
    const codeIn = incEdges.filter((e) => e.k === "code");
    const procedure = r.entry.procedure;
    const ownCurios = curioByMachine.get(r.entry.id) ?? [];

    const edgeSection = (
      title: string,
      list: GraphEdge[],
      pickTarget: (e: GraphEdge) => number,
      badge: string,
    ): HTMLElement | null => {
      if (!list.length) return null;
      const sorted = [...list].sort((a, b) =>
        records[pickTarget(a)].entry.title.localeCompare(
          records[pickTarget(b)].entry.title,
        ),
      );
      return h(
        "section",
        {},
        h("h3", {}, title, h("span", {}, String(sorted.length))),
        h(
          "div",
          { class: "g-links" },
          ...sorted.slice(0, 40).map((e) => {
            const target = pickTarget(e);
            const detail = e.w?.length
              ? e.w.slice(0, 3).join(", ") +
                (e.w.length > 3 ? ` +${e.w.length - 3}` : "")
              : undefined;
            return neighborRow(
              target,
              badge || (records[target].entry.procedure ? records[target].entry.id.split(".")[0] : displayName(records[target].entry.subsystem)),
              detail,
            );
          }),
          sorted.length > 40
            ? h("p", { class: "empty" }, `…and ${sorted.length - 40} more`)
            : null,
        ),
      );
    };

    return [
      h(
        "div",
        { class: "now" },
        h(
          "span",
          { class: "eyebrow" },
          procedure ? `${displayName(r.entry.subsystem)} · ${LEVELS[r.entry.level]}` : `${displayName(r.entry.subsystem)} · L${r.entry.level} ${LEVELS[r.entry.level]}`,
        ),
        h("b", {}, r.entry.title),
        h("p", {}, r.entry.summary),
        h(
          "div",
          { class: "now-links" },
          h("span", { class: "tag gold" }, r.entry.kind),
          ...(procedure
            ? [h("span", { class: "tag" }, `${procedure.end - procedure.line + 1} lines`)]
            : [h("span", { class: "tag" }, `${r.entry.states} states`), h("span", { class: "tag" }, `${r.entry.transitions} transitions`)]),
          r.entry.native ? h("span", { class: "tag teal" }, "native") : null,
          r.findings > 0
            ? h(
                "span",
                { class: "tag seal" },
                `${r.findings} finding${r.findings > 1 ? "s" : ""}`,
              )
            : null,
          r.curiosities > 0
            ? h(
                "span",
                { class: "tag gold" },
                `${r.curiosities} curiosit${r.curiosities > 1 ? "ies" : "y"}`,
              )
            : null,
        ),
      ),
      h(
        "div",
        { class: "controls" },
        procedure
          ? h("a", { class: "btn primary", href: sourceUrl(procedure), rel: "noopener" }, "Open source")
          : h("a", { class: "btn primary", href: `#/m/${r.entry.id}` }, "Open simulator"),
        h(
          "button",
          {
            class: "btn",
            type: "button",
            onclick: () =>
              setEgoDepth(egoDepth === 1 ? 2 : egoDepth === 2 ? 0 : 1),
          },
          egoDepth === 0
            ? "Isolate 1-hop"
            : egoDepth === 1
              ? "Expand 2-hop"
              : "Full graph",
        ),
        h(
          "button",
          {
            class: "btn",
            type: "button",
            onclick: () => {
              pathFrom = selectedIdx;
              pickingPathTarget = true;
              updateBanner();
            },
          },
          "Find path to…",
        ),
        h(
          "button",
          {
            class: "btn",
            type: "button",
            onclick: () => {
              sn.pinned = !sn.pinned;
              if (!sn.pinned) sim.reheat(0.3);
              renderPanel();
            },
          },
          sn.pinned ? "Unpin" : "Pin",
        ),
        h(
          "button",
          { class: "btn", type: "button", onclick: () => selectNode(null) },
          "Clear",
        ),
      ),
      r.stateVar
        ? h(
            "dl",
            { class: "kv" },
            h("dt", {}, "State var"),
            h("dd", {}, h("code", {}, r.stateVar)),
          )
        : null,
      edgeSection("Parent", parents, (e) => e.s, ""),
      edgeSection("Sub-machines", children, (e) => e.t, ""),
      edgeSection("Calls →", callsOut, (e) => e.t, ""),
      edgeSection("Called by ←", callsIn, (e) => e.s, ""),
      edgeSection("State links →", stateOut, (e) => e.t, ""),
      edgeSection("Linked from ←", stateIn, (e) => e.s, ""),
      edgeSection(
        "Shared source procedure",
        shared,
        (e) => (e.s === selectedIdx ? e.t : e.s),
        "",
      ),
      edgeSection("Modeled by", modeledBy, (e) => e.s, ""),
      edgeSection("Calls in the code →", codeOut, (e) => e.t, ""),
      edgeSection("Called in the code by ←", codeIn, (e) => e.s, ""),
      edgeSection("Procedures it models", models, (e) => e.t, ""),
      !detailed && r.entry.functions.length
        ? h(
            "section",
            {},
            h(
              "h3",
              {},
              "Source procedures",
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
                h("li", {}, h("b", {}, c.title), ": ", c.text),
              ),
            ),
          )
        : null,
    ];
  };

  const filtersPane = (): Child[] => {
    const kindChips = h(
      "div",
      { class: "chips" },
      ...nodeKinds.map((k) =>
        h(
          "button",
          {
            type: "button",
            class: "chip",
            "aria-pressed": String(enabledKinds.has(k)),
            onclick: () => {
              if (enabledKinds.has(k)) enabledKinds.delete(k);
              else enabledKinds.add(k);
              applyFilters(true);
            },
          },
          h("i", { class: "g-dot", style: `background:${KIND_COLORS[k]}` }),
          displayName(k),
        ),
      ),
    );

    const levelChips = h(
      "div",
      { class: "chips" },
      ...levels.map((lv) =>
        h(
          "button",
          {
            type: "button",
            class: "chip",
            "aria-pressed": String(enabledLevels.has(lv)),
            onclick: () => {
              if (enabledLevels.has(lv)) enabledLevels.delete(lv);
              else enabledLevels.add(lv);
              applyFilters(true);
            },
          },
          `L${lv}`,
          h("b", {}, LEVELS[lv].split(" ")[0]),
        ),
      ),
    );

    const toggleRow = (
      label: string,
      checked: boolean,
      onChange: (v: boolean) => void,
    ): HTMLElement => {
      const inp = h("input", {
        type: "checkbox",
        class: "switch",
        onchange: (ev) => onChange((ev.target as HTMLInputElement).checked),
      }) as HTMLInputElement;
      inp.checked = checked;
      return h("div", { class: "var opt" }, h("label", {}, label), inp);
    };

    return [
      h("section", {}, h("h3", {}, "Machine kinds"), kindChips),
      h("section", {}, h("h3", {}, "Hierarchy levels"), levelChips),
      h(
        "section",
        {},
        h("h3", {}, "Highlights & scope"),
        h(
          "div",
          { class: "vars" },
          toggleRow(
            "Cross-slice neighbors (slice filter)",
            includeCrossSlice,
            (v) => {
              includeCrossSlice = v;
              applyFilters(true);
            },
          ),
          toggleRow("Only machines with curiosities", onlyCuriosities, (v) => {
            onlyCuriosities = v;
            applyFilters(true);
          }),
          toggleRow("Only machines with findings", onlyFindings, (v) => {
            onlyFindings = v;
            applyFilters(true);
          }),
          toggleRow("Only native-evidence machines", onlyNative, (v) => {
            onlyNative = v;
            applyFilters(true);
          }),
          toggleRow("Hide unconnected nodes", hideOrphans, (v) => {
            hideOrphans = v;
            applyFilters(true);
          }),
        ),
      ),
      h(
        "section",
        {},
        h("h3", {}, "Force physics"),
        h(
          "div",
          { class: "vars" },
          h(
            "div",
            { class: "var opt" },
            h("label", {}, "Cluster gravity"),
            h("input", {
              type: "range",
              min: 0,
              max: 80,
              value: Math.round(clusterPull * 1000),
              oninput: (ev) => {
                clusterPull =
                  Number((ev.target as HTMLInputElement).value) / 1000;
                sim.reheat(0.45);
              },
            }),
          ),
          h(
            "div",
            { class: "var opt" },
            h("label", {}, "Node repulsion"),
            h("input", {
              type: "range",
              min: 600,
              max: 5000,
              step: 100,
              value: repulsion,
              oninput: (ev) => {
                repulsion = Number((ev.target as HTMLInputElement).value);
                sim.reheat(0.45);
              },
            }),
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
            onclick: () => {
              enabledEdges.clear();
              for (const k of DEFAULT_EDGES) enabledEdges.add(k);
              for (const k of edgeKinds)
                edgePills
                  .get(k)
                  ?.btn.setAttribute(
                    "aria-pressed",
                    String(enabledEdges.has(k)),
                  );
              enabledKinds.clear();
              for (const k of ALL_KINDS) enabledKinds.add(k);
              enabledLevels.clear();
              for (const lv of levels) enabledLevels.add(lv);
              sliceFilter = "";
              (sliceSelect as HTMLSelectElement).value = "";
              searchText = "";
              (searchInput as HTMLInputElement).value = "";
              onlyCuriosities = false;
              onlyFindings = false;
              onlyNative = false;
              hideOrphans = false;
              includeCrossSlice = true;
              egoDepth = 0;
              clusterPull = 0.032;
              repulsion = 2400;
              for (const sn of simNodes) sn.pinned = false;
              applyFilters(true);
              setTimeout(() => fitVisible(true), 60);
            },
          },
          "Reset all filters",
        ),
      ),
    ];
  };

  const pathPane = (): Child[] => {
    const makePicker = (
      label: string,
      current: number | null,
      onPick: (idx: number) => void,
    ): HTMLElement => {
      const box = h("div", { class: "g-picker" });
      const list = h("div", { class: "g-links" });
      const inp = h("input", {
        type: "search",
        class: "filter",
        style: "margin-bottom:8px;max-width:none",
        placeholder: `Search ${label.toLowerCase()}…`,
        value: current !== null ? records[current].entry.title : "",
        oninput: (ev) => {
          const val = (ev.target as HTMLInputElement).value
            .trim()
            .toLowerCase();
          if (!val) {
            list.replaceChildren();
            return;
          }
          const hits = records
            .filter((r) =>
              `${r.entry.title} ${r.entry.id} ${r.entry.functions.join(" ")}`
                .toLowerCase()
                .includes(val),
            )
            .slice(0, 8);
          list.replaceChildren(
            ...hits.map((r) =>
              h(
                "button",
                {
                  type: "button",
                  class: "g-link",
                  onclick: () => {
                    onPick(r.idx);
                  },
                },
                h("i", { class: "g-dot", style: `background:${nodeColor(r)}` }),
                h("span", { class: "g-link-title" }, r.entry.title),
                h(
                  "span",
                  { class: "g-link-sub" },
                  displayName(r.entry.subsystem),
                ),
              ),
            ),
          );
        },
      });
      box.append(h("h3", {}, label), inp, list);
      return box;
    };

    const dirInp = h("input", {
      type: "checkbox",
      class: "switch",
      onchange: (ev) => {
        pathDirected = (ev.target as HTMLInputElement).checked;
        recomputePath();
        updateBanner();
        renderPanel();
      },
    }) as HTMLInputElement;
    dirInp.checked = pathDirected;

    const resultEls: Child[] = [];
    if (pathFrom !== null && pathTo !== null) {
      if (!activePath) {
        resultEls.push(
          h(
            "p",
            { class: "empty" },
            `No ${pathDirected ? "directed " : ""}path found with the currently enabled relationship types.`,
          ),
        );
      } else {
        const steps = h("ol", { class: "log" });
        activePath.edges.forEach((e, i) => {
          const fromIdx = activePath?.nodes[i] as number;
          const toIdx = activePath?.nodes[i + 1] as number;
          const reversed = e.k !== "shared" && e.s === toIdx && e.t === fromIdx;
          const arrow = reversed ? "←" : "→";
          steps.append(
            h(
              "li",
              {
                onclick: () => selectNode(toIdx, true),
              },
              h(
                "div",
                { class: "hd" },
                h(
                  "b",
                  {},
                  `${records[fromIdx].entry.title} ${arrow} ${records[toIdx].entry.title}`,
                ),
                h("i", {}, EDGE_META[e.k].label),
              ),
              e.w?.length ? h("code", {}, e.w.join(", ")) : null,
            ),
          );
        });
        resultEls.push(
          h(
            "h3",
            {},
            `Shortest path (${activePath.edges.length} hop${activePath.edges.length === 1 ? "" : "s"})`,
          ),
          steps,
        );
      }
    }

    return [
      h(
        "p",
        { class: "empty" },
        detailed ? "Find how any two machines or procedures connect. Turn on directed edges to follow calls from caller to callee." : "Find how any two state machines connect through hierarchy, procedure calls, state links, or shared source procedures.",
      ),
      makePicker("Start", pathFrom, (idx) => {
        pathFrom = idx;
        recomputePath();
        updateBanner();
        renderPanel();
        flyTo(simNodes[idx].x, simNodes[idx].y, Math.max(cam.zoom, 0.95));
      }),
      makePicker("Target", pathTo, (idx) => {
        pathTo = idx;
        recomputePath();
        updateBanner();
        renderPanel();
        flyTo(simNodes[idx].x, simNodes[idx].y, Math.max(cam.zoom, 0.95));
      }),
      h(
        "div",
        { class: "var opt" },
        h("label", {}, "Directed edges only"),
        dirInp,
      ),
      h(
        "div",
        { class: "controls" },
        h(
          "button",
          {
            class: "btn",
            type: "button",
            disabled: pathFrom === null,
            onclick: () => {
              pickingPathTarget = true;
              updateBanner();
            },
          },
          "Pick target on graph",
        ),
        h(
          "button",
          {
            class: "btn",
            type: "button",
            disabled: pathFrom === null && pathTo === null,
            onclick: () => {
              const tmp = pathFrom;
              pathFrom = pathTo;
              pathTo = tmp;
              recomputePath();
              updateBanner();
              renderPanel();
            },
          },
          "Swap",
        ),
        h(
          "button",
          {
            class: "btn",
            type: "button",
            disabled: pathFrom === null && pathTo === null,
            onclick: () => {
              pathFrom = null;
              pathTo = null;
              pickingPathTarget = false;
              recomputePath();
              updateBanner();
              renderPanel();
            },
          },
          "Clear",
        ),
      ),
      ...resultEls,
    ];
  };

  function renderPanel(): void {
    for (const b of tabButtons)
      b.setAttribute(
        "aria-selected",
        String(b.getAttribute("data-tab") === tab),
      );
    const scroll = pane.scrollTop;
    const content =
      tab === "inspect"
        ? inspectPane()
        : tab === "filters"
          ? filtersPane()
          : pathPane();
    pane.replaceChildren(...(content.filter(Boolean) as Node[]));
    pane.scrollTop = scroll;
  }

  // ---------- canvas interaction ----------
  const screenToWorld = (sx: number, sy: number): [number, number] => {
    const r = canvasWrap.getBoundingClientRect();
    return [
      (sx - r.width * 0.5) / cam.zoom + cam.x,
      (sy - r.height * 0.5) / cam.zoom + cam.y,
    ];
  };

  const hitNode = (sx: number, sy: number): number | null => {
    const [wx, wy] = screenToWorld(sx, sy);
    let best: number | null = null;
    let bestD = Infinity;
    const hitPad = 7 / cam.zoom;
    for (const sn of simNodes) {
      if (!sn.visible) continue;
      const d = Math.hypot(sn.x - wx, sn.y - wy);
      if (d <= sn.radius + hitPad && d < bestD) {
        bestD = d;
        best = sn.idx;
      }
    }
    return best;
  };

  let dragMode:
    | null
    | {
        kind: "pan";
        sx: number;
        sy: number;
        cx: number;
        cy: number;
        moved: boolean;
      }
    | { kind: "node"; idx: number; sx: number; sy: number; moved: boolean } =
    null;

  canvas.addEventListener(
    "wheel",
    (ev) => {
      ev.preventDefault();
      cam.animating = false;
      const r = canvasWrap.getBoundingClientRect();
      const sx = ev.clientX - r.left;
      const sy = ev.clientY - r.top;
      const [wx, wy] = screenToWorld(sx, sy);
      const factor = ev.deltaY > 0 ? 0.87 : 1.15;
      cam.zoom = Math.min(Math.max(cam.zoom * factor, 0.12), 6);
      cam.x = wx - (sx - r.width * 0.5) / cam.zoom;
      cam.y = wy - (sy - r.height * 0.5) / cam.zoom;
      cam.tx = cam.x;
      cam.ty = cam.y;
      cam.tzoom = cam.zoom;
    },
    { passive: false },
  );

  canvas.addEventListener("pointerdown", (ev) => {
    const r = canvasWrap.getBoundingClientRect();
    const sx = ev.clientX - r.left;
    const sy = ev.clientY - r.top;
    const hit = hitNode(sx, sy);
    cam.animating = false;
    if (hit !== null) {
      dragMode = {
        kind: "node",
        idx: hit,
        sx: ev.clientX,
        sy: ev.clientY,
        moved: false,
      };
    } else {
      dragMode = {
        kind: "pan",
        sx: ev.clientX,
        sy: ev.clientY,
        cx: cam.x,
        cy: cam.y,
        moved: false,
      };
    }
    canvas.setPointerCapture(ev.pointerId);
  });

  canvas.addEventListener("pointermove", (ev) => {
    const r = canvasWrap.getBoundingClientRect();
    const sx = ev.clientX - r.left;
    const sy = ev.clientY - r.top;
    if (dragMode) {
      const dx = ev.clientX - dragMode.sx;
      const dy = ev.clientY - dragMode.sy;
      if (!dragMode.moved && Math.hypot(dx, dy) > 4) {
        dragMode.moved = true;
        canvasWrap.classList.add("drag");
      }
      if (dragMode.moved) {
        if (dragMode.kind === "pan") {
          cam.x = dragMode.cx - dx / cam.zoom;
          cam.y = dragMode.cy - dy / cam.zoom;
          cam.tx = cam.x;
          cam.ty = cam.y;
        } else {
          const [wx, wy] = screenToWorld(sx, sy);
          const sn = simNodes[dragMode.idx];
          sn.x = wx;
          sn.y = wy;
          sn.vx = 0;
          sn.vy = 0;
          sn.pinned = true;
          if (physicsRunning) sim.reheat(0.28);
        }
        tip.hidden = true;
        return;
      }
    }

    const hit = hitNode(sx, sy);
    hoveredIdx = hit;
    canvas.style.cursor =
      hit !== null ? "pointer" : dragMode ? "grabbing" : "grab";
    if (hit !== null) {
      const rec = records[hit];
      const tipKids: (Node | string)[] = [
        h("b", {}, rec.entry.title),
        h(
          "small",
          {},
          rec.entry.procedure
            ? `${rec.entry.id.split(".")[0]} · ${displayName(rec.entry.subsystem)} · ${rec.inCalls} callers · ${rec.outCalls} calls`
            : `${displayName(rec.entry.subsystem)} · ${displayName(rec.entry.kind)} · L${rec.entry.level} · ${rec.entry.states} states · ${rec.degree} links`,
        ),
      ];
      if (rec.curiosities > 0 || rec.findings > 0) {
        tipKids.push(
          h(
            "small",
            { style: "color:var(--gold-hi)" },
            [
              rec.curiosities ? `${rec.curiosities} curiosity` : "",
              rec.findings ? `${rec.findings} finding` : "",
            ]
              .filter(Boolean)
              .join(" · "),
          ),
        );
      }
      tip.replaceChildren(...tipKids);
      tip.hidden = false;
      tip.style.left = `${Math.min(ev.clientX + 14, window.innerWidth - 360)}px`;
      tip.style.top = `${Math.min(ev.clientY + 16, window.innerHeight - 90)}px`;
    } else {
      tip.hidden = true;
    }
  });

  const finishDrag = (ev: PointerEvent): void => {
    if (!dragMode) return;
    const mode = dragMode;
    dragMode = null;
    canvasWrap.classList.remove("drag");
    if (canvas.hasPointerCapture(ev.pointerId))
      canvas.releasePointerCapture(ev.pointerId);
    if (!mode.moved) {
      if (mode.kind === "node") selectNode(mode.idx, false);
      else if (!pickingPathTarget) selectNode(null, false);
    } else if (mode.kind === "node" && selectedIdx === mode.idx) {
      renderPanel();
    }
  };
  canvas.addEventListener("pointerup", finishDrag);
  canvas.addEventListener("pointercancel", finishDrag);

  canvas.addEventListener("dblclick", (ev) => {
    const r = canvasWrap.getBoundingClientRect();
    const hit = hitNode(ev.clientX - r.left, ev.clientY - r.top);
    if (hit === null) return;
    const { entry } = records[hit];
    if (entry.procedure) window.open(sourceUrl(entry.procedure), "_blank", "noopener");
    else location.hash = `#/m/${entry.id}`;
  });

  // ---------- canvas rendering ----------
  const g2d = canvas.getContext("2d") as CanvasRenderingContext2D;
  let width = 800;
  let height = 600;
  let dpr = Math.min(window.devicePixelRatio || 1, 2);

  const resize = (): void => {
    const r = canvasWrap.getBoundingClientRect();
    if (r.width < 2 || r.height < 2) return;
    width = r.width;
    height = r.height;
    dpr = Math.min(window.devicePixelRatio || 1, 2);
    canvas.width = Math.round(width * dpr);
    canvas.height = Math.round(height * dpr);
  };

  const badgeOffset = new Map<string, readonly [number, number]>();

  function draw(): void {
    g2d.setTransform(dpr, 0, 0, dpr, 0, 0);
    g2d.clearRect(0, 0, width, height);

    const focusIdx = hoveredIdx ?? selectedIdx;
    const focusNeighbors = new Set<number>();
    const focusEdges = new Set<GraphEdge>();
    if (focusIdx !== null) {
      focusNeighbors.add(focusIdx);
      for (const e of activeAdj.out[focusIdx]) {
        const other = e.s === focusIdx ? e.t : e.s;
        if (simNodes[other]?.visible) {
          focusNeighbors.add(other);
          focusEdges.add(e);
        }
      }
      for (const e of activeAdj.inc[focusIdx]) {
        const other = e.t === focusIdx ? e.s : e.t;
        if (simNodes[other]?.visible) {
          focusNeighbors.add(other);
          focusEdges.add(e);
        }
      }
    }

    const hasSearch = searchMatches.size > 0;
    const hasPath = activePath !== null;
    const hasHighlight = focusIdx !== null || hasSearch || hasPath;

    g2d.save();
    g2d.translate(width * 0.5, height * 0.5);
    g2d.scale(cam.zoom, cam.zoom);
    g2d.translate(-cam.x, -cam.y);

    // Ego-mode concentric compass hop rings.
    if (egoHops && selectedIdx !== null) {
      const ringStep = visibleCount > 35 ? 195 : 155;
      g2d.save();
      g2d.setLineDash([6 / cam.zoom, 6 / cam.zoom]);
      g2d.lineWidth = 1 / cam.zoom;
      g2d.strokeStyle = "rgba(255, 191, 60, 0.28)";
      for (let hop = 1; hop <= egoDepth; hop++) {
        g2d.beginPath();
        g2d.arc(0, 0, hop * ringStep, 0, Math.PI * 2);
        g2d.stroke();
      }
      g2d.restore();
    }

    // 1. Background edges (batched by kind for 60 FPS).
    const baseAlpha = hasHighlight
      ? 0.08
      : visibleEdges.length > 500
        ? 0.22
        : 0.34;
    for (const kind of EDGE_KINDS) {
      if (!enabledEdges.has(kind)) continue;
      g2d.beginPath();
      g2d.strokeStyle = EDGE_META[kind].color;
      g2d.globalAlpha =
        kind === "hierarchy" ? Math.min(baseAlpha * 1.45, 0.55) : baseAlpha;
      g2d.lineWidth =
        (kind === "hierarchy" ? 1.25 : 0.95) /
        Math.sqrt(Math.max(cam.zoom, 0.4));
      for (const e of visibleEdges) {
        if (e.k !== kind) continue;
        if (focusEdges.has(e) || pathEdgeSet.has(e)) continue;
        const a = simNodes[e.s];
        const b = simNodes[e.t];
        g2d.moveTo(a.x, a.y);
        g2d.lineTo(b.x, b.y);
      }
      g2d.stroke();
    }

    // 2. Highlighted focus edges & arrows.
    const drawArrowEdge = (
      e: GraphEdge,
      color: string,
      lineW: number,
      alpha: number,
      pulse: boolean,
    ): void => {
      const a = simNodes[e.s];
      const b = simNodes[e.t];
      const dx = b.x - a.x;
      const dy = b.y - a.y;
      const dist = Math.hypot(dx, dy);
      if (dist < 1) return;
      const ux = dx / dist;
      const uy = dy / dist;
      const sx = a.x + ux * (a.radius + 1);
      const sy = a.y + uy * (a.radius + 1);
      const ex = b.x - ux * (b.radius + 2);
      const ey = b.y - uy * (b.radius + 2);

      g2d.save();
      g2d.globalAlpha = alpha;
      g2d.strokeStyle = color;
      g2d.fillStyle = color;
      g2d.lineWidth = lineW / Math.sqrt(Math.max(cam.zoom, 0.5));
      if (e.k === "shared") g2d.setLineDash([4 / cam.zoom, 4 / cam.zoom]);
      g2d.beginPath();
      g2d.moveTo(sx, sy);
      g2d.lineTo(ex, ey);
      g2d.stroke();
      g2d.setLineDash([]);

      // Directional arrowhead for non-shared edges.
      if (e.k !== "shared") {
        const ah = Math.max(5.5, 7 / Math.sqrt(Math.max(cam.zoom, 0.45)));
        const aw = ah * 0.55;
        g2d.beginPath();
        g2d.moveTo(ex, ey);
        g2d.lineTo(ex - ux * ah - uy * aw, ey - uy * ah + ux * aw);
        g2d.lineTo(ex - ux * ah + uy * aw, ey - uy * ah - ux * aw);
        g2d.closePath();
        g2d.fill();
      }

      // Animated traveling bead along highlighted edges.
      if (pulse) {
        const t = pulsePhase % 1;
        const px = sx + (ex - sx) * t;
        const py = sy + (ey - sy) * t;
        g2d.beginPath();
        g2d.arc(
          px,
          py,
          2.6 / Math.sqrt(Math.max(cam.zoom, 0.5)),
          0,
          Math.PI * 2,
        );
        g2d.fillStyle = "#ffdc7e";
        g2d.fill();
      }
      g2d.restore();
    };

    if (focusEdges.size > 0) {
      for (const e of focusEdges) {
        if (pathEdgeSet.has(e)) continue;
        drawArrowEdge(e, EDGE_META[e.k].color, 1.8, 0.9, focusEdges.size <= 32);
      }
    }
    if (pathEdgeSet.size > 0) {
      for (const e of pathEdgeSet) {
        drawArrowEdge(e, "#ffdc7e", 2.6, 1, true);
      }
    }

    // 3. Nodes.
    g2d.globalAlpha = 1;
    for (const sn of simNodes) {
      if (!sn.visible) continue;
      const rec = records[sn.idx];
      const isSelected = sn.idx === selectedIdx;
      const isHovered = sn.idx === hoveredIdx;
      const isMatch = searchMatches.has(sn.idx);
      const inPath = pathNodeSet.has(sn.idx);
      const inFocus = focusNeighbors.has(sn.idx);
      const dimmed = hasHighlight && !inFocus && !isMatch && !inPath;

      g2d.globalAlpha = dimmed ? 0.18 : 1;
      const col = nodeColor(rec);
      const rad = sn.radius * (isSelected || isHovered ? 1.25 : 1);

      // Subtle glow for selected, hovered, path, or search match.
      if (!dimmed && (isSelected || isHovered || inPath || isMatch)) {
        g2d.beginPath();
        g2d.arc(
          sn.x,
          sn.y,
          rad + 5 / Math.sqrt(Math.max(cam.zoom, 0.5)),
          0,
          Math.PI * 2,
        );
        g2d.fillStyle =
          isSelected || inPath
            ? "rgba(255, 220, 126, 0.30)"
            : "rgba(63, 230, 200, 0.26)";
        g2d.fill();
      }

      g2d.beginPath();
      g2d.arc(sn.x, sn.y, rad, 0, Math.PI * 2);
      g2d.fillStyle = col;
      g2d.fill();

      // Evidence rings (finding = coral seal, curiosity = gold halo, selected/pinned = warm ink).
      if (isSelected || isHovered || inPath) {
        g2d.lineWidth = 2.2 / Math.sqrt(Math.max(cam.zoom, 0.5));
        g2d.strokeStyle = isSelected ? "#fff4de" : "#ffdc7e";
        g2d.stroke();
      } else if (sn.pinned) {
        g2d.lineWidth = 1.6 / Math.sqrt(Math.max(cam.zoom, 0.5));
        g2d.strokeStyle = "#fff4de";
        g2d.stroke();
      } else if (rec.findings > 0 && !dimmed) {
        g2d.lineWidth = 1.5 / Math.sqrt(Math.max(cam.zoom, 0.5));
        g2d.strokeStyle = "#ff6f59";
        g2d.stroke();
      } else if (rec.curiosities > 0 && !dimmed) {
        g2d.lineWidth = 1.3 / Math.sqrt(Math.max(cam.zoom, 0.5));
        g2d.strokeStyle = "#ffdc7e";
        g2d.stroke();
      }
    }
    g2d.restore();

    // 4. Screen-space crisp labels (collision-free).
    g2d.globalAlpha = 1;
    const placed: Box[] = [];
    // Keep labels clear of the status line and the zoom buttons.
    for (const el of canvasWrap.querySelectorAll<HTMLElement>(
      ".hint, .zoom, .graph-banner:not([hidden])",
    ))
      if (el.offsetWidth)
        placed.push({
          x0: el.offsetLeft,
          y0: el.offsetTop,
          x1: el.offsetLeft + el.offsetWidth,
          y1: el.offsetTop + el.offsetHeight,
        });
    const toScreen = (wx: number, wy: number): [number, number] => [
      (wx - cam.x) * cam.zoom + width * 0.5,
      (wy - cam.y) * cam.zoom + height * 0.5,
    ];

    const nodeBoxes: Box[] = [];
    for (const sn of simNodes) {
      if (!sn.visible) continue;
      const [x, y] = toScreen(sn.x, sn.y);
      const r = sn.radius * cam.zoom + 1;
      nodeBoxes[sn.idx] = { x0: x - r, y0: y - r, x1: x + r, y1: y + r };
    }
    const nodesHit = (b: Box, self = -1): number => {
      let hits = 0;
      for (const sn of simNodes)
        if (
          sn.visible &&
          sn.idx !== self &&
          // In the full graph there is no room between the procedures.
          (sn.level !== PROCEDURE_LEVEL || visibleCount <= 120) &&
          overlaps([nodeBoxes[sn.idx]], b)
        )
          hits++;
      return hits;
    };

    // Slice cluster badges when zoomed out in full-atlas mode.
    if (!egoHops && !sliceFilter && cam.zoom < 1.05) {
      const sums = new Map<string, { x: number; y: number; n: number }>();
      for (const sn of simNodes) {
        if (!sn.visible || sn.level === 0) continue;
        const s = sums.get(sn.subsystem) ?? { x: 0, y: 0, n: 0 };
        s.x += sn.x;
        s.y += sn.y;
        s.n++;
        sums.set(sn.subsystem, s);
      }
      g2d.font = '700 12.5px "IBM Plex Sans", system-ui, sans-serif';
      g2d.textAlign = "center";
      g2d.textBaseline = "middle";
      const orderedSlices = [...sums.entries()].sort((a, b) => b[1].n - a[1].n);
      for (const [slice, s] of orderedSlices) {
        const [cx, baseSy] = toScreen(s.x / s.n, s.y / s.n);
        if (cx < -60 || cx > width + 60 || baseSy < -30 || baseSy > height + 30)
          continue;
        const labelText = slice.toUpperCase();
        const tw = g2d.measureText(labelText).width + 14;
        const margin = tw * 0.5 + 6;
        const sx = Math.min(Math.max(cx, margin), width - margin);
        const at = ([dx, dy]: readonly [number, number]): Box => ({
          x0: sx + dx - tw * 0.5,
          y0: baseSy + dy - 11,
          x1: sx + dx + tw * 0.5,
          y1: baseSy + dy + 11,
        });
        const free = (b: Box): boolean =>
          b.x0 >= 4 &&
          b.x1 <= width - 4 &&
          !overlaps(placed, b) &&
          !nodesHit(b);
        // Reuse the last offset while it stays free, so badges do not hop between frames.
        const last = badgeOffset.get(slice);
        const offset =
          last && free(at(last))
            ? last
            : (BADGE_OFFSETS.find((o) => free(at(o))) ??
              BADGE_OFFSETS.find((o) => !overlaps(placed, at(o))) ??
              BADGE_OFFSETS[0]);
        badgeOffset.set(slice, offset);
        const box = at(offset);
        g2d.fillStyle = "rgba(5, 32, 43, 0.86)";
        g2d.strokeStyle = sliceColor.get(slice) ?? "#ffbf3c";
        g2d.lineWidth = 1.2;
        g2d.beginPath();
        g2d.roundRect(box.x0, box.y0, tw, 22, 6);
        g2d.fill();
        g2d.stroke();
        g2d.fillStyle = "#fff4de";
        g2d.fillText(labelText, sx + offset[0], baseSy + offset[1] + 0.5);
        placed.push(box);
      }
    }

    // Prioritized node labels.
    const labelCandidates: { idx: number; prio: number; force: boolean }[] = [];
    for (const sn of simNodes) {
      if (!sn.visible) continue;
      const rec = records[sn.idx];
      const isSelected = sn.idx === selectedIdx;
      const isHovered = sn.idx === hoveredIdx;
      const inPath = pathNodeSet.has(sn.idx);
      const isMatch = searchMatches.has(sn.idx);
      const inFocus = focusIdx !== null && focusNeighbors.has(sn.idx);

      let prio = rec.degree + (4 - rec.entry.level) * 18;
      let force = false;
      if (hasHighlight && !inFocus && !isMatch && !inPath) continue;
      if (isSelected || isHovered) {
        prio += 10000;
        force = true;
      } else if (inPath) {
        prio += 5000;
        force = true;
      } else if (isMatch) {
        prio += 2000;
      } else if (inFocus) {
        prio += 1000;
      } else if (egoHops || visibleCount <= 120) {
        prio += 200;
      } else if (detailed && !rec.entry.procedure) {
        prio += 200;
      } else if (cam.zoom < 0.55 && rec.entry.level > 0 && rec.degree < 20) {
        continue;
      } else if (cam.zoom < 0.95 && rec.entry.level > 1 && rec.degree < 8) {
        continue;
      }
      labelCandidates.push({ idx: sn.idx, prio, force });
    }
    labelCandidates.sort((a, b) => b.prio - a.prio);

    g2d.font = '500 11.5px "IBM Plex Sans", system-ui, sans-serif';
    g2d.textAlign = "left";
    g2d.textBaseline = "middle";
    const maxLabels = egoHops || visibleCount <= 120 ? 96 : 52;
    let drawn = 0;

    for (const cand of labelCandidates) {
      if (drawn >= maxLabels && !cand.force) break;
      const sn = simNodes[cand.idx];
      const rec = records[cand.idx];
      const [sx, sy] = toScreen(sn.x, sn.y);
      if (sx < -40 || sx > width + 40 || sy < -20 || sy > height + 20) continue;
      const text =
        rec.entry.title.length > 34
          ? `${rec.entry.title.slice(0, 33)}…`
          : rec.entry.title;
      const tw = g2d.measureText(text).width;
      const gap = sn.radius * cam.zoom + 6;
      const boxAt = (x: number, y: number): Box => ({
        x0: x - 4,
        y0: y - 8,
        x1: x + tw + 4,
        y1: y + 8,
      });
      const spots: [number, number][] = [
        [sx + gap, sy],
        [sx - gap - tw, sy],
        [sx - tw * 0.5, sy + gap + 5],
        [sx - tw * 0.5, sy - gap - 5],
      ];
      const inside = ([x]: [number, number]): boolean =>
        x >= 4 && x + tw + 4 <= width;
      const spot =
        spots.find((s) => {
          const b = boxAt(...s);
          return inside(s) && !overlaps(placed, b) && !nodesHit(b, cand.idx);
        }) ?? (cand.force ? (spots.find(inside) ?? spots[0]) : null);
      if (!spot) continue;
      const [lx, ly] = spot;
      const box = boxAt(lx, ly);
      placed.push(box);
      drawn++;

      const strong =
        cand.idx === selectedIdx ||
        cand.idx === hoveredIdx ||
        pathNodeSet.has(cand.idx);
      if (strong) {
        g2d.fillStyle = "rgba(12, 51, 66, 0.95)";
        g2d.strokeStyle = "#ffbf3c";
        g2d.lineWidth = 1;
        g2d.beginPath();
        g2d.roundRect(box.x0, box.y0, box.x1 - box.x0, box.y1 - box.y0, 4);
        g2d.fill();
        g2d.stroke();
      } else {
        // A halo keeps text legible over edges without hiding them behind a box.
        const lit =
          !hasHighlight ||
          focusNeighbors.has(cand.idx) ||
          searchMatches.has(cand.idx);
        g2d.globalAlpha = lit ? 1 : 0.35;
        g2d.strokeStyle = "#05202b";
        g2d.lineWidth = 3.5;
        g2d.lineJoin = "round";
        g2d.strokeText(text, lx, ly + 0.5);
      }
      g2d.fillStyle = strong ? "#ffdc7e" : "#fff4de";
      g2d.fillText(text, lx, ly + 0.5);
      g2d.globalAlpha = 1;
    }

    // Edge procedure labels along shortest path or compact ego focus.
    if (
      pathEdgeSet.size > 0 ||
      (focusEdges.size > 0 && focusEdges.size <= 14)
    ) {
      const labeled = pathEdgeSet.size > 0 ? [...pathEdgeSet] : [...focusEdges];
      g2d.font = '500 10px "JetBrains Mono", ui-monospace, monospace';
      g2d.textAlign = "center";
      g2d.textBaseline = "middle";
      for (const e of labeled) {
        if (!e.w?.length) continue;
        const a = simNodes[e.s];
        const b = simNodes[e.t];
        const [mx, my] = toScreen((a.x + b.x) * 0.5, (a.y + b.y) * 0.5);
        const text = e.w[0] + (e.w.length > 1 ? ` +${e.w.length - 1}` : "");
        const tw = g2d.measureText(text).width + 8;
        const box: Box = {
          x0: mx - tw * 0.5,
          y0: my - 8,
          x1: mx + tw * 0.5,
          y1: my + 8,
        };
        if (overlaps(placed, box)) continue;
        placed.push(box);
        g2d.fillStyle = "rgba(5, 32, 43, 0.90)";
        g2d.beginPath();
        g2d.roundRect(box.x0, box.y0, tw, 16, 4);
        g2d.fill();
        g2d.fillStyle = EDGE_META[e.k].color;
        g2d.fillText(text, mx, my + 0.5);
      }
    }
  }

  // ---------- mount & loop ----------
  main.replaceChildren(
    h(
      "div",
      { class: "graph-view" },
      h("div", { class: "graph-stage" }, toolbar, canvasWrap),
      h(
        "aside",
        { class: "panel", "aria-label": "Graph inspector" },
        h("div", { class: "tabs", role: "tablist" }, ...tabButtons),
        pane,
      ),
    ),
  );

  resize();
  const ro = new ResizeObserver(resize);
  ro.observe(canvasWrap);

  applyFilters(true);
  // Pre-warm a few ticks synchronously so the initial frame is already neatly relaxed.
  const cfg = () => ({
    clusterPull,
    repulsion,
    egoSeed: egoHops ? selectedIdx : null,
    egoHops,
  });
  for (let i = 0; i < 32; i++) sim.step(visibleEdges, cfg());

  if (selectedIdx !== null) {
    const sn = simNodes[selectedIdx];
    cam.x = cam.tx = sn.x;
    cam.y = cam.ty = sn.y;
    cam.zoom = cam.tzoom = 1.25;
  } else {
    fitVisible(false);
  }

  let rafId = 0;
  let disposed = false;
  const tick = (): void => {
    if (disposed || !canvas.isConnected) return;
    if (physicsRunning) sim.step(visibleEdges, cfg());
    if (cam.animating) {
      cam.x += (cam.tx - cam.x) * 0.16;
      cam.y += (cam.ty - cam.y) * 0.16;
      cam.zoom += (cam.tzoom - cam.zoom) * 0.16;
      if (
        Math.abs(cam.tx - cam.x) < 0.5 &&
        Math.abs(cam.ty - cam.y) < 0.5 &&
        Math.abs(cam.tzoom - cam.zoom) < 0.004
      ) {
        cam.x = cam.tx;
        cam.y = cam.ty;
        cam.zoom = cam.tzoom;
        cam.animating = false;
      }
    }
    pulsePhase += 0.008;
    draw();
    rafId = requestAnimationFrame(tick);
  };
  rafId = requestAnimationFrame(tick);

  return () => {
    disposed = true;
    cancelAnimationFrame(rafId);
    ro.disconnect();
  };
}
