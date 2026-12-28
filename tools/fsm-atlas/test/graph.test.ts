import { expect, test } from "bun:test";
import { loadMachines } from "../src/cli";
import { retailMachines } from "../src/editions";
import {
  type EdgeKind,
  buildAdjacency,
  buildKnowledgeGraph,
  collectNeighborhood,
  computeSliceCoupling,
  findShortestPath,
} from "../src/graph";
import type { Curiosity, Machine } from "../src/schema";
import {
  ForceSimulation,
  computeSliceAnchors,
  createSimNodes,
} from "../src/site/graph-sim";

function stubMachine(
  id: string,
  opts: Partial<Machine> & { subsystem: string; level: Machine["level"] },
): Machine {
  return {
    id,
    title: id,
    level: opts.level,
    parent: opts.parent ?? null,
    subsystem: opts.subsystem,
    kind: opts.kind ?? "fsm",
    summary: "A test state machine for verifying graph extraction.",
    sources: opts.sources ?? [
      {
        function: `Proc_${id.replace(/-/g, "_")}`,
        file: `src/main/${id.replace(/-/g, "_").toUpperCase()}.PAS`,
        basis: "source",
      },
    ],
    variables: [],
    events: [{ id: "go", label: "go", doc: "Trigger transition." }],
    initial: "a",
    states: opts.states ?? [
      { id: "a", label: "Start", doc: "Initial state." },
      { id: "b", label: "End", doc: "Final state.", kind: "final" },
    ],
    transitions: opts.transitions ?? [
      { from: "a", to: "b", event: "go", doc: "Step forward." },
    ],
    notes: opts.notes,
    findings: opts.findings,
  };
}

test("buildKnowledgeGraph extracts hierarchy, state links, bare and unit-qualified calls, shared procedures, and metadata", () => {
  const root = stubMachine("app-overview", {
    level: 1,
    parent: null,
    subsystem: "app",
    sources: [
      { function: "ProcShared", file: "src/main/SHARED.PAS", basis: "source" },
    ],
    states: [
      { id: "a", label: "Loop", doc: "Runs main loop.", machine: "main-loop" },
      {
        id: "b",
        label: "Auction",
        doc: "Opens auction.",
        machine: "economy-auction",
      },
    ],
  });
  const loop = stubMachine("main-loop", {
    level: 2,
    parent: "app-overview",
    subsystem: "app",
    sources: [
      { function: "RunLoop", file: "src/main/SCHIRM.PAS", basis: "source" },
    ],
    transitions: [
      {
        from: "a",
        to: "b",
        event: "go",
        calls: ["AUKTION.RunAuction"],
        doc: "Starts auction.",
      },
    ],
    findings: ["Shipped binary skips one tick."],
  });
  const auction = stubMachine("economy-auction", {
    level: 2,
    parent: "economy-overview",
    subsystem: "economy",
    sources: [
      { function: "RunAuction", file: "src/main/AUKTION.PAS", basis: "source" },
    ],
  });
  const auctionBid = stubMachine("economy-auction-bid", {
    level: 3,
    parent: "economy-auction",
    subsystem: "economy",
    sources: [
      { function: "RunAuction", file: "src/main/AUKTION.PAS", basis: "source" },
    ],
  });
  const curios: Curiosity[] = [
    {
      title: "Zero-day auction",
      category: "bug",
      machine: "economy-auction",
      machines: ["main-loop"],
      text: "An auction can settle immediately.",
      evidence: ["AUKTION.PAS:10"],
      basis: "source",
    },
  ];

  const g = buildKnowledgeGraph([root, loop, auction, auctionBid], curios);
  const idx = new Map(g.nodes.map((n, i) => [n.id, i]));

  expect(g.nodes[idx.get("economy-auction") as number].curiosities).toBe(1);
  expect(g.nodes[idx.get("main-loop") as number].curiosities).toBe(1);
  expect(g.nodes[idx.get("main-loop") as number].findings).toBe(1);

  // Hierarchy edge annotated with state label from app-overview -> main-loop
  const hier = g.edges.find(
    (e) =>
      e.k === "hierarchy" &&
      e.s === idx.get("app-overview") &&
      e.t === idx.get("main-loop"),
  );
  expect(hier?.w).toEqual(["Loop"]);

  // Cross-hierarchy state.machine link from app-overview -> economy-auction
  const link = g.edges.find(
    (e) =>
      e.k === "link" &&
      e.s === idx.get("app-overview") &&
      e.t === idx.get("economy-auction"),
  );
  expect(link?.w).toEqual(["Auction"]);

  // Unit-qualified Pascal call resolves AUKTION.RunAuction to the most specific owner (level 3 economy-auction-bid)
  const call = g.edges.find(
    (e) =>
      e.k === "calls" &&
      e.s === idx.get("main-loop") &&
      e.t === idx.get("economy-auction-bid"),
  );
  expect(call?.w).toEqual(["AUKTION.RunAuction"]);

  // Shared source procedure edge between non-hub economy-auction and economy-auction-bid
  const shared = g.edges.find((e) => e.k === "shared");
  expect(shared?.w).toEqual(["RunAuction"]);
});

test("neighborhood, shortest path, and slice coupling work over filtered edge kinds", () => {
  const m0 = stubMachine("m-a", { level: 2, parent: null, subsystem: "alpha" });
  const m1 = stubMachine("m-b", { level: 2, parent: "m-a", subsystem: "beta" });
  const m2 = stubMachine("m-c", {
    level: 2,
    parent: "m-b",
    subsystem: "gamma",
    transitions: [
      {
        from: "a",
        to: "b",
        event: "go",
        calls: ["Proc_m_a"],
        doc: "Calls back.",
      },
    ],
  });
  const g = buildKnowledgeGraph([m0, m1, m2], []);
  const adjAll = buildAdjacency(
    g.nodes.length,
    g.edges,
    new Set<EdgeKind>(["hierarchy", "calls"]),
  );

  const ego1 = collectNeighborhood(adjAll, 0, 1);
  expect([...ego1.entries()].sort((a, b) => a[0] - b[0])).toEqual([
    [0, 0],
    [1, 1],
    [2, 1],
  ]);

  const dirPath = findShortestPath(adjAll, 0, 2, true);
  expect(dirPath?.nodes).toEqual([0, 1, 2]);
  const undirPath = findShortestPath(adjAll, 0, 2, false);
  expect(undirPath?.nodes).toEqual([0, 2]);

  const bridges = computeSliceCoupling(
    g.edges,
    ["alpha", "beta", "gamma"],
    new Set<EdgeKind>(["hierarchy", "calls"]),
  );
  expect(bridges).toEqual([
    { a: "alpha", b: "beta", count: 1 },
    { a: "alpha", b: "gamma", count: 1 },
    { a: "beta", b: "gamma", count: 1 },
  ]);
});

test("full and original atlas graphs build cleanly and force simulation settles without NaN coordinates", () => {
  const { machines } = loadMachines();
  const retail = retailMachines(machines);

  const fullGraph = buildKnowledgeGraph(machines, []);
  const retailGraph = buildKnowledgeGraph(retail, []);

  expect(fullGraph.nodes.length).toBe(machines.length);
  expect(fullGraph.edges.length).toBeGreaterThan(200);
  expect(retailGraph.nodes.length).toBe(retail.length);
  expect(retailGraph.edges.length).toBeGreaterThan(150);
  expect(
    retailGraph.nodes.some(
      (n) => n.id.startsWith("lan-") || n.id === "network-overview",
    ),
  ).toBe(false);

  const byId = new Map(machines.map((m) => [m.id, m]));
  const subs = fullGraph.nodes.map(
    (n) => byId.get(n.id)?.subsystem ?? "unknown",
  );
  const anchors = computeSliceAnchors(subs);
  const nodes = createSimNodes(
    fullGraph.nodes.map((n, idx) => {
      const m = byId.get(n.id) as Machine;
      return {
        idx,
        level: m.level,
        subsystem: m.subsystem,
        radius: 5,
        mass: 2,
      };
    }),
    anchors,
  );
  const sim = new ForceSimulation(nodes);
  for (let i = 0; i < 15; i++) {
    sim.step(fullGraph.edges, {
      clusterPull: 0.032,
      repulsion: 2400,
      egoSeed: null,
      egoHops: null,
    });
  }
  expect(nodes.every((n) => Number.isFinite(n.x) && Number.isFinite(n.y))).toBe(
    true,
  );
}, 30_000);
