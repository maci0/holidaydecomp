import { describe, expect, test } from "bun:test";
import type { Machine } from "../src/schema";
import { chartData, settledLayout } from "../src/site/graph-layout";
import { drawScene } from "../src/site/scene";
import { groupTransitions, labelParts, renderSvg } from "../src/svg";

const machine = {
  id: "door",
  title: "Door",
  level: 2,
  parent: null,
  subsystem: "ui",
  kind: "fsm",
  summary: "A door.",
  initial: "shut",
  states: [
    { id: "shut", label: "Shut" },
    { id: "open", label: "Open" },
    { id: "gone", label: "Gone", kind: "final" },
  ],
  events: [
    { id: "push", label: "Push" },
    { id: "pull", label: "Pull" },
  ],
  variables: [],
  transitions: [
    { from: "shut", to: "open", event: "push" },
    { from: "shut", to: "open", event: "pull" },
    { from: "open", to: "open", event: "push", guard: "a < b" },
    { from: "open", to: "shut", event: "pull" },
    { from: "*", to: "gone", event: "push" },
  ],
  sources: [],
} as unknown as Machine;

describe("machine diagrams", () => {
  test("parallel transitions share a route and self transitions stay in their state", () => {
    const { routes, internal } = groupTransitions(machine);
    const shared = routes.flatMap(
      (r) => Object.values(r).filter(Array.isArray) as number[][],
    );
    expect(shared.some((list) => list.includes(0) && list.includes(1))).toBe(
      true,
    );
    expect(internal.get("open")).toEqual([2]);
  });

  test("every transition is in the picture exactly once", async () => {
    const svg = await renderSvg(machine);
    const found = [...svg.matchAll(/data-i="(\d+)"/g)]
      .map((m) => Number(m[1]))
      .sort((a, b) => a - b);
    expect(found).toEqual([0, 1, 2, 3, 4]);
    const routed = [...svg.matchAll(/data-r="([\d ]+)"/g)]
      .flatMap((m) => m[1].split(" ").map(Number))
      .sort((a, b) => a - b);
    expect(routed).toEqual([0, 1, 3, 4]);
    for (const id of ["shut", "open", "gone"])
      expect(svg).toContain(`data-id="${id}"`);
  });

  test("guards are escaped", async () => {
    expect(labelParts(machine, 2).map((p) => p.text)).toContain("[a < b]");
    expect(await renderSvg(machine)).toContain("[a &lt; b]");
  });
});

describe("opening picture", () => {
  const nodes = [0, 1, 2, 3, 4, 5].map((i) => ({
    level: 2,
    subsystem: i < 3 ? "app" : "ui",
    procedure: false,
    unit: i < 3 ? "app/A" : "ui/B",
  }));
  const edges = [
    { s: 0, t: 3, k: "calls" as const },
    { s: 1, t: 4, k: "calls" as const },
    { s: 0, t: 1, k: "hierarchy" as const },
  ];

  test("the layout is finite and the same on every build", () => {
    const layout = settledLayout(nodes, edges as never);
    expect(layout).toHaveLength(12);
    expect(layout.every(Number.isFinite)).toBe(true);
    expect(settledLayout(nodes, edges as never)).toEqual(layout);
  });

  test("islands carry their machines and calls, and stay in the picture", () => {
    const chart = chartData(
      nodes,
      settledLayout(nodes, edges as never),
      edges as never,
    );
    expect(chart.islands.map((i) => [i.slice, i.machines])).toEqual([
      ["app", 3],
      ["ui", 3],
    ]);
    expect(chart.lanes).toEqual([{ from: "app", to: "ui", calls: 2 }]);
    for (const [w, h, horizon, left] of [
      [1440, 780, 240, 600],
      [390, 860, 380, 0],
    ]) {
      const scene = drawScene(chart, w, h, horizon, left, () => ({
        w: 120,
        h: 30,
      }));
      expect(scene.svg).not.toContain("NaN");
      for (const i of scene.isles) {
        expect(i.x).toBeGreaterThan(left);
        expect(i.x).toBeLessThan(w);
        expect(i.y).toBeGreaterThan(horizon);
        expect(i.y).toBeLessThan(h);
      }
      // No dot of a route lies on a name.
      const lanes = /class="lanes" d="([^"]*)"/.exec(scene.svg)?.[1] ?? "";
      const dots = [...lanes.matchAll(/M([\d.-]+),([\d.-]+)/g)].map((d) => [
        Number(d[1]),
        Number(d[2]),
      ]);
      expect(dots.length).toBeGreaterThan(3);
      for (const [x, y] of dots)
        for (const { label } of scene.isles)
          expect(
            x > label.x0 && x < label.x1 && y > label.y0 && y < label.y1,
          ).toBe(false);
    }
  });
});
