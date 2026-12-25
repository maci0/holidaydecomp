import { createRequire } from "node:module";
import type { Machine } from "./schema";

// Palette of the generated overview pictures (docs.ts, coverage.ts): printed on sand.
export const THEME = {
  bg: "#fff1d2",
  panel: "#ffffff",
  panelHi: "#d3efec",
  ink: "#05202b",
  muted: "#46606a",
  teal: "#0a6e74",
  line: "#0b3a4c",
  coral: "#b8351a",
  guard: "#0b3a4c",
};

// Palette of a machine diagram: states are islands in shallow water, transitions the routes between them.
export const SEA = {
  water: "#12b5b0",
  shoal: "#45cbc3",
  shallow: "#8fe2d9",
  land: "#fff1d2",
  sub: "#ffffff",
  plate: "#ffffff",
  ink: "#05202b",
  route: "#0b3a4c",
};

const SANS =
  "'IBM Plex Sans','Segoe UI',system-ui,-apple-system,'Helvetica Neue',Arial,sans-serif";
const DISPLAY =
  "'Barlow Condensed','Arial Narrow','Helvetica Neue',Arial,sans-serif";
const MONO = "'IBM Plex Mono',ui-monospace,'SF Mono',Menlo,Consolas,monospace";

export const esc = (s: string): string =>
  s
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;");

const clip = (s: string, n: number): string =>
  s.length > n ? `${s.slice(0, n - 1)}…` : s;
const sansW = (s: string, px: number): number => s.length * px * 0.58;
const monoW = (s: string, px: number): number => s.length * px * 0.61;

type Pt = { x: number; y: number };

const f1 = (n: number): string => n.toFixed(1);

// ELK spline sections list cubic control points after the start point.
function curvePath(pts: Pt[]): string {
  let d = `M${f1(pts[0].x)},${f1(pts[0].y)}`;
  const rest = pts.slice(1);
  if (rest.length % 3 === 0) {
    for (let i = 0; i < rest.length; i += 3) {
      d += ` C${f1(rest[i].x)},${f1(rest[i].y)} ${f1(rest[i + 1].x)},${f1(rest[i + 1].y)} ${f1(rest[i + 2].x)},${f1(rest[i + 2].y)}`;
    }
    return d;
  }
  if (rest.length === 1) return `${d} L${f1(rest[0].x)},${f1(rest[0].y)}`;
  // Fallback: smooth through the midpoints.
  for (let i = 0; i < rest.length - 1; i++) {
    const mx = (rest[i].x + rest[i + 1].x) / 2;
    const my = (rest[i].y + rest[i + 1].y) / 2;
    const end = i === rest.length - 2 ? rest[i + 1] : { x: mx, y: my };
    d += ` Q${f1(rest[i].x)},${f1(rest[i].y)} ${f1(end.x)},${f1(end.y)}`;
  }
  return d;
}

const eventLabel = (m: Machine, id: string): string =>
  m.events.find((e) => e.id === id)?.label ?? id;

// The parts of a transition as shown on its label: event, guard, first action.
type LabelPart = { cls: "fa-ev" | "fa-gd" | "fa-ac"; text: string };

export function labelParts(m: Machine, i: number): LabelPart[] {
  const t = m.transitions[i];
  const parts: LabelPart[] = [];
  if (t.event)
    parts.push({ cls: "fa-ev", text: clip(eventLabel(m, t.event), 32) });
  if (t.guard) parts.push({ cls: "fa-gd", text: `[${clip(t.guard, 34)}]` });
  const acts = [
    ...(t.actions ?? []),
    ...(t.returns ? [`return ${t.returns}`] : []),
  ];
  if (acts.length)
    parts.push({
      cls: "fa-ac",
      text: `/ ${clip(acts[0], acts.length > 1 ? 30 : 32)}${acts.length > 1 ? " …" : ""}`,
    });
  return parts;
}

// In a list every transition needs a name, also the automatic one without a guard.
const rowParts = (m: Machine, i: number): LabelPart[] => {
  const parts = labelParts(m, i);
  return parts.length ? parts : [{ cls: "fa-ev", text: "automatic" }];
};

const PART_GAP = 7;
const partW = (p: LabelPart): number =>
  p.cls === "fa-ev" ? sansW(p.text, 11.5) : monoW(p.text, 10.5);
const rowW = (parts: LabelPart[]): number =>
  parts.reduce((a, p) => a + partW(p) + PART_GAP, -PART_GAP);

// Transitions that stay in a state are listed inside it, and transitions between the same two states
// share one route, so a state with forty shortcuts stays one island instead of forty loops.
export type Route = { from: string; to: string; members: number[] };

export function groupTransitions(m: Machine): {
  routes: Route[];
  internal: Map<string, number[]>;
} {
  const routes = new Map<string, Route>();
  const internal = new Map<string, number[]>();
  m.transitions.forEach((t, i) => {
    if (t.from === t.to) {
      internal.set(t.from, [...(internal.get(t.from) ?? []), i]);
      return;
    }
    const key = `${t.from}\t${t.to}`;
    const r = routes.get(key);
    if (r) r.members.push(i);
    else routes.set(key, { from: t.from, to: t.to, members: [i] });
  });
  return { routes: [...routes.values()], internal };
}

// Polyline with rounded corners, for wrapped chains (ELK cannot wrap spline routes).
function roundedPath(pts: Pt[], r: number): string {
  let d = `M${f1(pts[0].x)},${f1(pts[0].y)}`;
  for (let i = 1; i < pts.length - 1; i++) {
    const p = pts[i];
    const a = pts[i - 1];
    const b = pts[i + 1];
    const la = Math.hypot(p.x - a.x, p.y - a.y);
    const lb = Math.hypot(b.x - p.x, b.y - p.y);
    const k = Math.min(r, la / 2, lb / 2);
    if (k < 0.5) {
      d += ` L${f1(p.x)},${f1(p.y)}`;
      continue;
    }
    d += ` L${f1(p.x + ((a.x - p.x) * k) / la)},${f1(p.y + ((a.y - p.y) * k) / la)} Q${f1(p.x)},${f1(p.y)} ${f1(p.x + ((b.x - p.x) * k) / lb)},${f1(p.y + ((b.y - p.y) * k) / lb)}`;
  }
  const last = pts[pts.length - 1];
  return `${d} L${f1(last.x)},${f1(last.y)}`;
}

const KIND_LABEL: Record<string, string> = {
  fsm: "State machine",
  dispatcher: "Dispatcher",
  sequence: "Sequence",
  lifecycle: "Lifecycle",
  protocol: "Protocol",
  flags: "Flags",
};

type ElkNode = {
  id: string;
  width: number;
  height: number;
  x?: number;
  y?: number;
};
type ElkLabel = {
  text: string;
  width: number;
  height: number;
  x?: number;
  y?: number;
  layoutOptions?: Record<string, string>;
};
type ElkEdge = {
  id: string;
  sources: string[];
  targets: string[];
  labels?: ElkLabel[];
  sections?: { startPoint: Pt; endPoint: Pt; bendPoints?: Pt[] }[];
};

type Elk = { layout(graph: unknown): Promise<unknown> };

// elkjs picks its in-process worker only when `self` is undefined; Bun defines it.
function loadElk(): Elk {
  const g = globalThis as { self?: unknown };
  const saved = g.self;
  try {
    delete g.self;
    const Ctor = createRequire(import.meta.url)(
      "elkjs/lib/elk.bundled.js",
    ) as new () => Elk;
    return new Ctor();
  } finally {
    g.self = saved;
  }
}
let elkInstance: Elk | undefined;

const ROW = 18;
const ROWS_PER_COLUMN = 14;
const HEAD = 44;

// Size of a state with its list of transitions that stay in it.
type Box = {
  width: number;
  height: number;
  head: number;
  columns: { x: number; width: number; rows: number[] }[];
};

function stateBox(
  m: Machine,
  titleWidth: number,
  headHeight: number,
  rows: number[],
): Box {
  if (!rows.length)
    return {
      width: titleWidth,
      height: headHeight,
      head: headHeight,
      columns: [],
    };
  const per = Math.min(
    ROWS_PER_COLUMN,
    Math.ceil(rows.length / Math.ceil(rows.length / ROWS_PER_COLUMN)),
  );
  const columns: Box["columns"] = [];
  let x = 14;
  for (let at = 0; at < rows.length; at += per) {
    const part = rows.slice(at, at + per);
    const width =
      Math.ceil(Math.max(...part.map((i) => rowW(rowParts(m, i))))) + 24;
    columns.push({ x, width, rows: part });
    x += width + 10;
  }
  const width = Math.max(titleWidth, x + 4);
  // Center short lists under a wide title.
  const slack = (width - (x + 4)) / 2;
  if (slack > 0) for (const c of columns) c.x += slack;
  return {
    width,
    height:
      headHeight + Math.max(...columns.map((c) => c.rows.length)) * ROW + 12,
    head: headHeight,
    columns,
  };
}

const LOOP =
  "M2.4,-6.6 a4,4 0 1 1 -2.4,3.6 M2.4,-6.6 l-.4,3.2 M2.4,-6.6 l-3.2,-.4";

type Laid = {
  width: number;
  height: number;
  children: ElkNode[];
  edges: ElkEdge[];
};

// Lay the diagram out downward and to the right, long sequences also in wrapped rows, and keep the
// one that shows largest in a window of common proportions.
async function layout(
  elk: Elk,
  m: Machine,
  nodes: ElkNode[],
  edges: ElkEdge[],
): Promise<{ graph: Laid; chain: boolean }> {
  const run = async (
    direction: "DOWN" | "RIGHT",
    wrap: boolean,
  ): Promise<Laid> =>
    (await elk.layout({
      id: "root",
      layoutOptions: {
        "elk.algorithm": "layered",
        "elk.direction": direction,
        // States are listed in reading order, the initial one first.
        "elk.layered.cycleBreaking.strategy": "MODEL_ORDER",
        "elk.edgeRouting": wrap ? "ORTHOGONAL" : "SPLINES",
        "elk.layered.spacing.nodeNodeBetweenLayers": "46",
        "elk.layered.wrapping.strategy": wrap ? "MULTI_EDGE" : "OFF",
        "elk.layered.wrapping.additionalEdgeSpacing": "18",
        "elk.aspectRatio": "1.5",
        "elk.spacing.nodeNode": "44",
        "elk.spacing.edgeNode": "26",
        "elk.spacing.edgeEdge": "14",
        "elk.spacing.edgeLabel": "6",
        "elk.layered.spacing.edgeNodeBetweenLayers": "24",
        "elk.layered.spacing.edgeEdgeBetweenLayers": "14",
        "elk.layered.nodePlacement.strategy": "NETWORK_SIMPLEX",
        "elk.layered.thoroughness": "12",
        "elk.padding": "[top=30,left=30,bottom=30,right=30]",
      },
      // The layout writes into its input.
      children: structuredClone(nodes),
      edges: structuredClone(edges),
    })) as Laid;
  const first =
    m.kind === "dispatcher" || m.states.length > 14 ? "RIGHT" : "DOWN";
  const scale = (g: Laid): number =>
    Math.min(1000 / g.width, 660 / g.height, 1);
  let best = { graph: await run(first, false), chain: false };
  // The usual direction wins ties, and near ones.
  let score = scale(best.graph) * 1.25;
  const consider = (graph: Laid, chain: boolean): void => {
    if (scale(graph) <= score) return;
    best = { graph, chain };
    score = scale(graph);
  };
  if (score < 1.25) {
    consider(await run(first === "DOWN" ? "RIGHT" : "DOWN", false), false);
    if (m.states.length > 9) consider(await run("RIGHT", true), true);
  }
  return best;
}

export async function renderSvg(m: Machine): Promise<string> {
  elkInstance ??= loadElk();
  const elk = elkInstance;
  const { routes, internal } = groupTransitions(m);
  const boxes = new Map<string, Box>();
  const nodes: ElkNode[] = [{ id: "__init", width: 16, height: 16 }];
  const usesAny = m.transitions.some((t) => t.from === "*");
  if (usesAny) {
    const box = stateBox(m, 92, 32, internal.get("*") ?? []);
    boxes.set("__any", box);
    nodes.push({ id: "__any", width: box.width, height: box.height });
  }
  const ordered = [...m.states].sort(
    (a, b) => Number(b.id === m.initial) - Number(a.id === m.initial),
  );
  for (const s of ordered) {
    const label = clip(s.label, 40);
    const box = stateBox(
      m,
      Math.max(s.machine ? 152 : 108, Math.ceil(sansW(label, 14.5)) + 44),
      HEAD + (s.machine ? 16 : 0),
      internal.get(s.id) ?? [],
    );
    boxes.set(s.id, box);
    nodes.push({ id: s.id, width: box.width, height: box.height });
  }
  const edges: ElkEdge[] = [
    { id: "__e_init", sources: ["__init"], targets: [m.initial] },
  ];
  routes.forEach((r, k) => {
    const e: ElkEdge = {
      id: `r${k}`,
      sources: [r.from === "*" ? "__any" : r.from],
      targets: [r.to],
    };
    const parts = r.members.map((i) => rowParts(m, i));
    // One transition stacks its parts; several take one line each.
    const single = parts.length === 1;
    if (single && !labelParts(m, r.members[0]).length) {
      edges.push(e);
      return;
    }
    const width =
      Math.ceil(Math.max(...(single ? parts[0].map(partW) : parts.map(rowW)))) +
      16;
    const height = single ? parts[0].length * 14 + 8 : parts.length * ROW + 6;
    e.labels = [
      {
        text: "x",
        width,
        height,
        layoutOptions: { "elk.edgeLabels.inline": "true" },
      },
    ];
    edges.push(e);
  });
  const { graph, chain } = await layout(elk, m, nodes, edges);

  const headH = 78;
  const W = Math.max(Math.ceil(graph.width), 520);
  const H = Math.ceil(graph.height) + headH;
  const ox = (W - graph.width) / 2;
  const out: string[] = [];
  out.push(
    `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${W} ${H}" width="${W}" height="${H}" role="img" aria-labelledby="t d" data-machine="${esc(m.id)}" data-body="0 ${headH} ${W} ${H - headH}">`,
    `<title id="t">${esc(m.title)}</title><desc id="d">${esc(m.summary)}</desc>`,
    `<style>
.fa-bg{fill:${SEA.water}}
.fa-title{font:800 27px ${DISPLAY};fill:${SEA.ink}}
.fa-header .fa-sub{font:500 12px ${SANS};fill:${SEA.ink}}
.fa-rule{stroke:${SEA.ink};stroke-width:2}
.fa-shoal rect{fill:none;stroke:${SEA.shoal};stroke-width:44;stroke-linejoin:round}
.fa-shallow rect{fill:${SEA.shallow};stroke:${SEA.shallow};stroke-width:20;stroke-linejoin:round}
.fa-state>rect{fill:${SEA.land};stroke:${SEA.ink};stroke-width:1.6}
.fa-state>text{font:600 14.5px ${SANS};fill:${SEA.ink}}
.fa-state>.fa-child{font:500 11px ${SANS};fill:${SEA.route}}
.fa-state>.fa-inner{fill:none;stroke-width:1.2}
.fa-state.fa-choice>rect{stroke-dasharray:6 4}
.fa-state.fa-sub>rect{fill:${SEA.sub}}
.fa-list{stroke:${SEA.ink};stroke-width:1;opacity:.35}
.fa-any>rect{fill:${SEA.water};stroke:${SEA.ink};stroke-width:1.4;stroke-dasharray:3 4}
.fa-any>text{font:600 12.5px ${SANS};fill:${SEA.ink}}
.fa-dot{fill:${SEA.ink}}
.fa-line{fill:none;stroke:${SEA.route};stroke-width:1.6}
.fa-hit{fill:none;stroke:transparent;stroke-width:14}
.fa-plate{fill:${SEA.plate}}
.fa-row{fill:transparent}
.fa-ev{font:600 11.5px ${SANS};fill:${SEA.ink}}
.fa-gd,.fa-ac{font:400 10.5px ${MONO};fill:${SEA.route}}
.fa-loop{fill:none;stroke:${SEA.route};stroke-width:1.3}
.fa-head{fill:${SEA.route}}
</style>`,
    `<defs><marker id="fa-arrow" viewBox="0 0 10 10" refX="9" refY="5" markerUnits="userSpaceOnUse" markerWidth="11" markerHeight="11" orient="auto-start-reverse"><path class="fa-head" d="M0,0.6 L10,5 L0,9.4 z"/></marker></defs>`,
    `<rect class="fa-bg" width="${W}" height="${H}"/>`,
    `<g class="fa-header"><text class="fa-title" x="24" y="37">${esc(clip(m.title, Math.floor((W - 48) / 11)))}</text>`,
    `<text class="fa-sub" x="24" y="57">${esc(`${KIND_LABEL[m.kind]}, level ${m.level}, ${m.subsystem}: ${m.states.length} states, ${m.transitions.length} transitions`)}</text>`,
    `<line class="fa-rule" x1="24" y1="${headH - 8}" x2="${W - 24}" y2="${headH - 8}"/></g>`,
    `<g class="fa-body" transform="translate(${ox.toFixed(1)},${headH})">`,
  );
  const placed = graph.children.map((n) => ({
    ...n,
    x: n.x ?? 0,
    y: n.y ?? 0,
  }));
  const radius = (h: number): number => Math.min(h / 2, 22);
  // Two depths of shallow water around the states, drawn first so that neighbors share one bank.
  for (const cls of ["fa-shoal", "fa-shallow"]) {
    out.push(`<g class="${cls}">`);
    for (const n of placed)
      if (!n.id.startsWith("__"))
        out.push(
          `<rect x="${f1(n.x)}" y="${f1(n.y)}" width="${n.width}" height="${n.height}" rx="${radius(n.height)}"/>`,
        );
    out.push("</g>");
  }
  const texts = (parts: LabelPart[], x: number, y: number): string =>
    `<text x="${f1(x)}" y="${f1(y)}">${parts.map((p, k) => `<tspan class="${p.cls}"${k ? ` dx="${PART_GAP}"` : ""}>${esc(p.text)}</tspan>`).join("")}</text>`;
  // Routes below states: all lines first, then the plates, so a line never crosses a label.
  const plates: string[] = [];
  for (const e of graph.edges) {
    const sec = e.sections?.[0];
    if (!sec) continue;
    const pts = [sec.startPoint, ...(sec.bendPoints ?? []), sec.endPoint];
    const d = chain ? roundedPath(pts, 26) : curvePath(pts);
    const route = e.id.startsWith("r")
      ? routes[Number(e.id.slice(1))]
      : undefined;
    out.push(
      `<g class="fa-route" ${route ? `data-r="${route.members.join(" ")}"` : `data-init="1"`}>${route ? `<path class="fa-hit" d="${d}"/>` : ""}<path class="fa-line" d="${d}" marker-end="url(#fa-arrow)"/></g>`,
    );
    const l = e.labels?.[0];
    if (!route || !l || l.x === undefined || l.y === undefined) continue;
    const { x: lx, y: ly } = l;
    if (route.members.length === 1) {
      const [i] = route.members;
      plates.push(
        `<g class="fa-edge" data-i="${i}"><rect class="fa-plate" x="${f1(lx)}" y="${f1(ly)}" width="${l.width}" height="${l.height}" rx="4"/>`,
      );
      labelParts(m, i).forEach((p, k) => {
        plates.push(
          `<text class="${p.cls}" x="${f1(lx + l.width / 2)}" y="${f1(ly + 14.5 + k * 14)}" text-anchor="middle">${esc(p.text)}</text>`,
        );
      });
      plates.push("</g>");
      continue;
    }
    plates.push(
      `<rect class="fa-plate" x="${f1(lx)}" y="${f1(ly)}" width="${l.width}" height="${l.height}" rx="4"/>`,
    );
    route.members.forEach((i, k) => {
      const y = ly + 3 + k * ROW;
      plates.push(
        `<g class="fa-edge" data-i="${i}"><rect class="fa-row" x="${f1(lx + 2)}" y="${f1(y)}" width="${l.width - 4}" height="${ROW}" rx="3"/>${texts(rowParts(m, i), lx + 8, y + 13)}</g>`,
      );
    });
  }
  out.push(...plates);
  const internalRows = (n: { x: number; y: number }, box: Box): void => {
    if (!box.columns.length) return;
    out.push(
      `<line class="fa-list" x1="${f1(n.x + 14)}" x2="${f1(n.x + box.width - 14)}" y1="${f1(n.y + box.head)}" y2="${f1(n.y + box.head)}"/>`,
    );
    for (const c of box.columns) {
      c.rows.forEach((i, k) => {
        const x = n.x + c.x;
        const y = n.y + box.head + 5 + k * ROW;
        out.push(
          `<g class="fa-edge fa-stay" data-i="${i}"><rect class="fa-row" x="${f1(x - 4)}" y="${f1(y)}" width="${c.width + 4}" height="${ROW}" rx="3"/><path class="fa-loop" transform="translate(${f1(x + 4)},${f1(y + 12)})" d="${LOOP}"/>${texts(rowParts(m, i), x + 16, y + 13)}</g>`,
        );
      });
    }
  };
  for (const n of placed) {
    const { x, y } = n;
    if (n.id === "__init") {
      out.push(
        `<circle class="fa-dot" cx="${f1(x + 8)}" cy="${f1(y + 8)}" r="6.5"/>`,
      );
      continue;
    }
    const box = boxes.get(n.id);
    if (!box) continue;
    if (n.id === "__any") {
      out.push(
        `<g class="fa-any"><rect x="${f1(x)}" y="${f1(y)}" width="${n.width}" height="${n.height}" rx="${Math.min(n.height / 2, 16)}"/><text x="${f1(x + n.width / 2)}" y="${f1(y + 20)}" text-anchor="middle">any state</text>`,
      );
      internalRows(n, box);
      out.push("</g>");
      continue;
    }
    const s = m.states.find((q) => q.id === n.id);
    if (!s) continue;
    const cls = ["fa-state"];
    if (s.id === m.initial) cls.push("fa-initial");
    if (s.kind === "final") cls.push("fa-final");
    if (s.kind === "choice") cls.push("fa-choice");
    if (s.machine) cls.push("fa-sub");
    const r = radius(n.height);
    out.push(
      `<g class="${cls.join(" ")}" data-id="${esc(s.id)}"${s.machine ? ` data-child="${esc(s.machine)}"` : ""}>`,
    );
    out.push(
      `<rect x="${f1(x)}" y="${f1(y)}" width="${n.width}" height="${n.height}" rx="${r}"/>`,
    );
    if (s.kind === "final")
      out.push(
        `<rect class="fa-inner" x="${f1(x + 4)}" y="${f1(y + 4)}" width="${n.width - 8}" height="${n.height - 8}" rx="${r - 4}"/>`,
      );
    out.push(
      `<text x="${f1(x + n.width / 2)}" y="${f1(y + (s.machine ? 25 : 27.5))}" text-anchor="middle">${esc(clip(s.label, 40))}</text>`,
    );
    if (s.machine)
      out.push(
        `<text class="fa-child" x="${f1(x + n.width / 2)}" y="${f1(y + 43)}" text-anchor="middle">opens a sub-machine</text>`,
      );
    internalRows(n, box);
    out.push("</g>");
  }
  out.push("</g></svg>");
  return `${out.join("\n")}\n`;
}
