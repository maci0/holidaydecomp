import { describe, expect, test } from "bun:test";
import { contour, densityField, loopArea } from "../src/site/coast";
import {
  BoxGrid,
  type LabelRequest,
  overlap,
  placeLabels,
  wrapTitle,
} from "../src/site/labels";
import { type Entry, matchReason, searchMachines } from "../src/site/search";

describe("coasts", () => {
  test("contours close and enclose their points", () => {
    const loops = contour(
      densityField(
        [
          { x: 0, y: 0 },
          { x: 30, y: 0 },
        ],
        40,
      ),
      0.4,
    );
    expect(loops.length).toBeGreaterThan(0);
    const all = loops.flat();
    expect(Math.min(...all.map((p) => p[0]))).toBeLessThan(0);
    expect(Math.max(...all.map((p) => p[0]))).toBeGreaterThan(30);
    for (const loop of loops) {
      const [a, b] = [loop[0], loop[loop.length - 1]];
      expect(Math.hypot(a[0] - b[0], a[1] - b[1])).toBeLessThan(40);
      expect(loopArea(loop)).toBeGreaterThan(0);
    }
  });

  test("the same points give the same coast, and none gives none", () => {
    const points = [
      { x: 3, y: 4 },
      { x: 50, y: 10 },
    ];
    expect(contour(densityField(points, 30), 0.5)).toEqual(
      contour(densityField(points, 30), 0.5),
    );
    expect(contour(densityField([], 30), 0.5)).toEqual([]);
  });
});

describe("chart names", () => {
  const request = (
    id: number,
    x: number,
    y: number,
    force = false,
  ): LabelRequest => ({ id, x, y, r: 5, w: 80, h: 14, force });

  test("names never cover each other", () => {
    const requests = Array.from({ length: 60 }, (_, i) =>
      request(i, (i % 10) * 34, Math.floor(i / 10) * 22),
    );
    const placed = placeLabels(requests, new BoxGrid());
    expect(placed.length).toBeGreaterThan(5);
    for (const a of placed)
      for (const b of placed)
        if (a.id < b.id) expect(overlap(a.box, b.box)).toBe(false);
  });

  test("a sheet keeps even forced names inside", () => {
    const sheet = { x0: 0, y0: 0, x1: 200, y1: 100 };
    for (const p of placeLabels(
      [request(1, 198, 50, true), request(2, 2, 98, true), request(3, 100, 50)],
      new BoxGrid(),
      sheet,
    )) {
      expect(p.box.x0).toBeGreaterThanOrEqual(0);
      expect(p.box.x1).toBeLessThanOrEqual(200);
      expect(p.box.y1).toBeLessThanOrEqual(100);
    }
  });

  test("long titles break at spaces and end in an ellipsis", () => {
    expect(wrapTitle("Auction lifecycle")).toEqual(["Auction lifecycle"]);
    const lines = wrapTitle("Start window: new island, scenario, load or quit");
    expect(lines).toHaveLength(2);
    expect(lines[1].endsWith("…")).toBe(true);
  });
});

describe("search", () => {
  const entry = (
    id: string,
    title: string,
    level: number,
    more: Partial<Entry> = {},
  ): Entry => ({
    id,
    title,
    level,
    parent: null,
    subsystem: "economy",
    kind: "fsm",
    summary: "",
    states: 2,
    transitions: 2,
    native: false,
    stateNames: [],
    functions: [],
    unit: "economy/X",
    ...more,
  });
  const index = [
    entry("clock", "Accounting tick", 2, {
      functions: ["DispatchAccountingTick"],
    }),
    entry("money", "Economy overview", 1, {
      functions: ["DispatchAccountingTick"],
    }),
    entry("sale", "Auction", 2, { stateNames: ["wait", "Waiting for news"] }),
  ];

  test("every word must match, titles come first", () => {
    expect(searchMachines(index, "accounting").map((e) => e.id)).toEqual([
      "clock",
      "money",
    ]);
    expect(searchMachines(index, "news waiting").map((e) => e.id)).toEqual([
      "sale",
    ]);
    expect(searchMachines(index, "accounting whale")).toEqual([]);
    expect(searchMachines(index, "  ")).toEqual([]);
  });

  test("a match outside the title names its reason", () => {
    expect(matchReason(index[0], "tick")).toBeNull();
    expect(matchReason(index[1], "tick")).toBe(
      "procedure DispatchAccountingTick",
    );
    expect(matchReason(index[2], "news")).toBe("state Waiting for news");
  });
});
