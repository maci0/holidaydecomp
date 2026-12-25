import type { GraphEdge } from "../graph";
import { contour, densityField, loopArea } from "./coast";
import {
  type ForceConfig,
  ForceSimulation,
  type SimNode,
  type SliceAnchor,
  computeSliceAnchors,
  createSimNodes,
  packCircles,
} from "./graph-sim";

// `unit` is the Pascal file a node belongs to. Each file is one headland of its island.
export type LayoutNode = {
  level: number;
  subsystem: string;
  procedure: boolean;
  unit: string;
};

// Forces of the settled chart; the graph page starts from the same values.
export const forces = (
  detailed: boolean,
): Pick<ForceConfig, "clusterPull" | "repulsion" | "crossPull"> =>
  detailed
    ? { clusterPull: 0.05, repulsion: 420, crossPull: 0 }
    : { clusterPull: 0.05, repulsion: 2600, crossPull: 0 };

export function markerRadius(n: LayoutNode, degree: number): number {
  if (n.level === 0) return 15;
  if (n.level === 1) return 12;
  return n.procedure
    ? 2.4 + Math.min(Math.sqrt(degree) * 0.6, 4.6)
    : 6 + Math.min(Math.sqrt(degree) * 0.9, 5);
}

export type Chart = {
  nodes: SimNode[];
  anchors: Map<string, SliceAnchor>;
  units: Map<string, { slice: string; count: number }>;
};

export function islands(
  nodes: readonly LayoutNode[],
  edges: readonly GraphEdge[],
): Chart {
  const detailed = nodes.some((n) => n.procedure);
  const spacing = detailed ? 26 : 84;
  const degree = new Array<number>(nodes.length).fill(0);
  for (const e of edges) {
    degree[e.s]++;
    degree[e.t]++;
  }
  const units: Chart["units"] = new Map();
  for (const n of nodes) {
    const u = units.get(n.unit);
    if (u) u.count++;
    else units.set(n.unit, { slice: n.subsystem, count: 1 });
  }
  const homes = new Map<string, { x: number; y: number }>();
  const reach = new Map<string, number>();
  [...new Set(nodes.map((n) => n.subsystem))].sort().forEach((slice, i) => {
    const own = [...units].filter(([, u]) => u.slice === slice);
    const patch = packCircles(
      own.map(([key, u]) => ({
        key,
        r: Math.sqrt(u.count) * spacing * 0.54 + spacing * 0.45,
      })),
      i + 1,
    );
    for (const c of patch) homes.set(c.key, { x: c.x, y: c.y });
    reach.set(slice, Math.max(...patch.map((c) => Math.hypot(c.x, c.y) + c.r)));
  });
  const anchors = computeSliceAnchors(
    nodes.map((n) => n.subsystem),
    nodes.find((n) => n.level === 0)?.subsystem,
    (s) => reach.get(s) ?? spacing,
    spacing * (detailed ? 3 : 1.3),
  );
  const specs = nodes.map((n, idx) => {
    const radius = markerRadius(n, degree[idx]);
    return {
      idx,
      level: n.level,
      subsystem: n.subsystem,
      radius,
      mass: n.procedure ? 1 : 2.4 + radius * 0.12,
      home: homes.get(n.unit),
    };
  });
  return { nodes: createSimNodes(specs, anchors), anchors, units };
}

// The settled positions, x and y in turn, so that the page opens with a finished chart instead of computing it.
export function settledLayout(
  nodes: readonly LayoutNode[],
  edges: GraphEdge[],
): number[] {
  const chart = islands(nodes, edges);
  const sim = new ForceSimulation(chart.nodes);
  const cfg: ForceConfig = {
    ...forces(nodes.some((n) => n.procedure)),
    egoSeed: null,
    egoHops: null,
  };
  while (sim.step(edges, cfg));
  return chart.nodes.flatMap((n) => [Math.round(n.x), Math.round(n.y)]);
}

// The islands of the start page: the coast of each group on the settled chart, around its own middle, and the calls between two groups.
export type ChartData = {
  islands: { slice: string; machines: number; coast: number[][] }[];
  lanes: { from: string; to: string; calls: number }[];
  links: number;
};

export function chartData(
  nodes: readonly LayoutNode[],
  layout: readonly number[],
  edges: readonly GraphEdge[],
): ChartData {
  const islands = [
    ...new Set(nodes.filter((n) => !n.procedure).map((n) => n.subsystem)),
  ]
    .sort()
    .map((slice) => {
      const points = nodes.flatMap((n, i) =>
        n.subsystem === slice
          ? [
              {
                x: layout[i * 2],
                y: layout[i * 2 + 1],
                weight: n.procedure ? 1 : 1.7,
              },
            ]
          : [],
      );
      const loops = contour(densityField(points, 30, 17), 0.9).filter(
        (l) => loopArea(l) > 9000,
      );
      const all = loops.flat();
      const mid = (k: 0 | 1): number =>
        (Math.min(...all.map((p) => p[k])) +
          Math.max(...all.map((p) => p[k]))) /
        2;
      const [mx, my] = [mid(0), mid(1)];
      return {
        slice,
        machines: nodes.filter((n) => !n.procedure && n.subsystem === slice)
          .length,
        coast: loops
          .sort((a, b) => loopArea(b) - loopArea(a))
          .map((l) =>
            l.flatMap(([x, y]) => [Math.round(x - mx), Math.round(y - my)]),
          ),
      };
    });
  const known = new Set(islands.map((i) => i.slice));
  const between = new Map<string, number>();
  for (const e of edges) {
    if (e.k === "hierarchy" || e.k === "models") continue;
    const [from, to] = [nodes[e.s].subsystem, nodes[e.t].subsystem].sort();
    if (from !== to && known.has(from) && known.has(to))
      between.set(`${from} ${to}`, (between.get(`${from} ${to}`) ?? 0) + 1);
  }
  const lanes = [...between]
    .sort((a, b) => b[1] - a[1])
    .map(([key, calls]) => ({
      from: key.split(" ")[0],
      to: key.split(" ")[1],
      calls,
    }));
  // The graph opens without the "Shared code" layer, so the start page counts without it too.
  const links = edges.filter((e) => e.k !== "shared").length;
  return { islands, lanes, links };
}

export const unitOf = (file: string | undefined): string =>
  (file?.split("/").pop() ?? "").replace(/\.[A-Za-z]+$/, "").toUpperCase();
