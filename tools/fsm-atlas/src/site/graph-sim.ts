import type { EdgeKind, GraphEdge } from "../graph";

export type SimNode = {
  idx: number;
  x: number;
  y: number;
  vx: number;
  vy: number;
  anchorX: number;
  anchorY: number;
  radius: number;
  mass: number;
  level: number;
  subsystem: string;
  pinned: boolean;
  visible: boolean;
};

type Quad = {
  x0: number;
  y0: number;
  x1: number;
  y1: number;
  cx: number;
  cy: number;
  mass: number;
  node: SimNode | null;
  children: (Quad | null)[] | null;
};

const MAX_DEPTH = 22;
const THETA = 0.78;
const GOLDEN_ANGLE = Math.PI * (3 - Math.sqrt(5));

export type SliceAnchor = {
  slice: string;
  x: number;
  y: number;
  count: number;
};

type Circle = { key: string; x: number; y: number; r: number };

// Pack circles into one irregular patch around the origin, largest first, each touching the patch.
export function packCircles(
  sizes: readonly { key: string; r: number }[],
  seed = 1,
): Circle[] {
  const placed: Circle[] = [];
  const ordered = [...sizes].sort(
    (a, b) => b.r - a.r || a.key.localeCompare(b.key),
  );
  for (const { key, r } of ordered) {
    let best: Circle = { key, x: 0, y: 0, r };
    let bestCost = placed.length ? Infinity : 0;
    for (const p of placed) {
      for (let k = 0; k < 24; k++) {
        const angle = ((k + (seed % 7) / 7) / 24) * Math.PI * 2;
        const x = p.x + Math.cos(angle) * (p.r + r);
        const y = p.y + Math.sin(angle) * (p.r + r);
        if (placed.some((q) => Math.hypot(q.x - x, q.y - y) < (q.r + r) * 0.98))
          continue;
        // Wider than high, tilted by the seed, so that no two islands have the same outline.
        const tilt = seed * 1.7;
        const u = x * Math.cos(tilt) + y * Math.sin(tilt);
        const v = y * Math.cos(tilt) - x * Math.sin(tilt);
        const cost = u * u * 0.72 + v * v * 1.3;
        if (cost < bestCost) {
          bestCost = cost;
          best = { key, x, y, r };
        }
      }
    }
    placed.push(best);
  }
  const mass = placed.reduce((sum, c) => sum + c.r * c.r, 0) || 1;
  const cx = placed.reduce((sum, c) => sum + c.x * c.r * c.r, 0) / mass;
  const cy = placed.reduce((sum, c) => sum + c.y * c.r * c.r, 0) / mass;
  return placed.map((c) => ({ ...c, x: c.x - cx, y: c.y - cy }));
}

// Lay the islands out as an archipelago: the group in the center (that of the root machine) with the others on an
// ellipse around it, each with sea on all sides. `reach` is the radius of an island.
export function computeSliceAnchors(
  subsystems: string[],
  center?: string,
  reach: (slice: string, count: number) => number = (_, count) =>
    Math.sqrt(count) * 40 + 40,
  channel = 90,
): Map<string, SliceAnchor> {
  const counts = new Map<string, number>();
  for (const s of subsystems) counts.set(s, (counts.get(s) ?? 0) + 1);
  const anchors = new Map<string, SliceAnchor>();
  const ring = [...counts.keys()].sort().filter((s) => s !== center);
  const radius = (s: string): number => reach(s, counts.get(s) ?? 1);
  const hub = center !== undefined && counts.has(center);
  if (hub)
    anchors.set(center, {
      slice: center,
      x: 0,
      y: 0,
      count: counts.get(center) ?? 0,
    });
  // Neighbors on the ring need their two radii and a channel; so does every island toward the center.
  const total = ring.reduce((sum, s) => sum + 2 * radius(s) + channel, 0) || 1;
  let angle = ring.length
    ? -((2 * radius(ring[0]) + channel) / total) * Math.PI
    : 0;
  for (const s of ring) {
    const span = ((2 * radius(s) + channel) / total) * Math.PI * 2;
    const mid = angle + span / 2;
    const needed = hub ? radius(center) + radius(s) + channel : 0;
    const base =
      ring.length > 1 || hub
        ? Math.max((total / (Math.PI * 2)) * 0.95, needed)
        : 0;
    anchors.set(s, {
      slice: s,
      x: Math.cos(mid) * base * 1.18,
      y: Math.sin(mid) * Math.max(base * 0.86, needed),
      count: counts.get(s) ?? 0,
    });
    angle += span;
  }
  return anchors;
}

export function createSimNodes(
  specs: {
    idx: number;
    level: number;
    subsystem: string;
    radius: number;
    mass: number;
    // Center of the node's part of the island, relative to the island.
    home?: { x: number; y: number };
  }[],
  anchors: Map<string, SliceAnchor>,
): SimNode[] {
  const perSlice = new Map<string, number>();
  return specs.map((sp) => {
    const anchor = anchors.get(sp.subsystem) ?? {
      x: 0,
      y: 0,
      count: 1,
      slice: sp.subsystem,
    };
    const n = perSlice.get(sp.subsystem) ?? 0;
    perSlice.set(sp.subsystem, n + 1);
    const homeX = anchor.x + (sp.home?.x ?? 0);
    const homeY = anchor.y + (sp.home?.y ?? 0);
    // A spiral keeps the starting positions apart.
    const a = n * GOLDEN_ANGLE;
    const r = 8 + Math.sqrt(n + 1) * (sp.home ? 5 : 26);
    const x = homeX + Math.cos(a) * r;
    const y = homeY + Math.sin(a) * r;
    return {
      idx: sp.idx,
      x,
      y,
      vx: 0,
      vy: 0,
      anchorX: homeX,
      anchorY: homeY,
      radius: sp.radius,
      mass: sp.mass,
      level: sp.level,
      subsystem: sp.subsystem,
      pinned: false,
      visible: true,
    };
  });
}

function makeQuad(x0: number, y0: number, x1: number, y1: number): Quad {
  return { x0, y0, x1, y1, cx: 0, cy: 0, mass: 0, node: null, children: null };
}

function insertQuad(q: Quad, node: SimNode, depth: number): void {
  const totalMass = q.mass + node.mass;
  q.cx = (q.cx * q.mass + node.x * node.mass) / totalMass;
  q.cy = (q.cy * q.mass + node.y * node.mass) / totalMass;
  q.mass = totalMass;

  if (!q.children && !q.node) {
    q.node = node;
    return;
  }
  if (depth >= MAX_DEPTH) return;

  const mx = (q.x0 + q.x1) * 0.5;
  const my = (q.y0 + q.y1) * 0.5;
  const place = (n: SimNode): void => {
    const east = n.x >= mx ? 1 : 0;
    const south = n.y >= my ? 2 : 0;
    const ci = east + south;
    const kids = q.children as (Quad | null)[];
    let child = kids[ci];
    if (!child) {
      child = makeQuad(
        east ? mx : q.x0,
        south ? my : q.y0,
        east ? q.x1 : mx,
        south ? q.y1 : my,
      );
      kids[ci] = child;
    }
    insertQuad(child, n, depth + 1);
  };

  if (!q.children) {
    q.children = [null, null, null, null];
    const prev = q.node;
    q.node = null;
    if (prev) place(prev);
  }
  place(node);
}

function applyRepulsion(q: Quad, node: SimNode, strength: number): void {
  if (q.mass === 0) return;
  if (q.node === node && !q.children) return;
  const dx = node.x - q.cx;
  const dy = node.y - q.cy;
  const distSq = dx * dx + dy * dy + 24;
  const size = q.x1 - q.x0;
  if (!q.children || (size * size) / distSq < THETA * THETA) {
    const dist = Math.sqrt(distSq);
    const force = (strength * q.mass) / distSq;
    node.vx += (dx / dist) * force;
    node.vy += (dy / dist) * force;
    return;
  }
  for (const child of q.children) {
    if (child) applyRepulsion(child, node, strength);
  }
}

export type ForceConfig = {
  clusterPull: number;
  repulsion: number;
  egoSeed: number | null;
  egoHops: Map<number, number> | null;
  // Share of the pull that links between two islands keep. They would drag the islands together.
  crossPull?: number;
};

const EDGE_REST: Record<EdgeKind, number> = {
  hierarchy: 62,
  shared: 52,
  link: 96,
  calls: 136,
  models: 44,
  code: 60,
};

const EDGE_STIFF: Record<EdgeKind, number> = {
  hierarchy: 0.12,
  shared: 0.09,
  link: 0.055,
  calls: 0.022,
  models: 0.07,
  code: 0.01,
};

export class ForceSimulation {
  nodes: SimNode[];
  alpha = 1;
  readonly alphaMin = 0.004;
  alphaDecay = 0.988;
  readonly damping = 0.82;

  constructor(nodes: SimNode[]) {
    this.nodes = nodes;
  }

  reheat(target = 0.55): void {
    this.alpha = Math.max(this.alpha, target);
  }

  step(activeEdges: GraphEdge[], cfg: ForceConfig): boolean {
    if (this.alpha < this.alphaMin) return false;
    const vis: SimNode[] = [];
    let minX = Infinity;
    let minY = Infinity;
    let maxX = -Infinity;
    let maxY = -Infinity;
    for (const n of this.nodes) {
      if (!n.visible) continue;
      vis.push(n);
      if (n.x < minX) minX = n.x;
      if (n.y < minY) minY = n.y;
      if (n.x > maxX) maxX = n.x;
      if (n.y > maxY) maxY = n.y;
    }
    if (!vis.length) {
      this.alpha = 0;
      return false;
    }

    // Build quadtree covering visible bounds.
    const span = Math.max(maxX - minX, maxY - minY, 200) + 40;
    const cx = (minX + maxX) * 0.5;
    const cy = (minY + maxY) * 0.5;
    const root = makeQuad(
      cx - span * 0.5,
      cy - span * 0.5,
      cx + span * 0.5,
      cy + span * 0.5,
    );
    for (const n of vis) insertQuad(root, n, 0);

    const alpha = this.alpha;
    const compact = vis.length < 180;
    const repStrength = cfg.repulsion * (compact ? 1.5 : 1) * alpha;

    // 1. Repulsion + cluster/radial gravity.
    for (const n of vis) {
      if (n.pinned) continue;
      applyRepulsion(root, n, repStrength);
      if (cfg.egoSeed !== null && cfg.egoHops) {
        const hop = cfg.egoHops.get(n.idx);
        if (n.idx === cfg.egoSeed) {
          n.vx += (0 - n.x) * 0.16 * alpha;
          n.vy += (0 - n.y) * 0.16 * alpha;
        } else if (hop !== undefined) {
          const ringStep = vis.length > 35 ? 195 : 155;
          const targetR = hop * ringStep;
          const d = Math.hypot(n.x, n.y) || 1;
          const pull = (targetR - d) * 0.045 * alpha;
          n.vx += (n.x / d) * pull;
          n.vy += (n.y / d) * pull;
        }
      } else {
        const pull = cfg.clusterPull * alpha;
        n.vx += (n.anchorX - n.x) * pull;
        n.vy += (n.anchorY - n.y) * pull;
      }
    }

    // 2. Spring attraction along visible edges.
    const stiffBoost = compact ? 1.55 : 1;
    for (const e of activeEdges) {
      const a = this.nodes[e.s];
      const b = this.nodes[e.t];
      if (!a.visible || !b.visible) continue;
      const dx = b.x - a.x;
      const dy = b.y - a.y;
      const dist = Math.hypot(dx, dy) || 0.01;
      const rest = EDGE_REST[e.k] * (compact ? 1.15 : 1);
      const diff = (dist - rest) / dist;
      const across =
        a.subsystem === b.subsystem || cfg.egoSeed !== null
          ? 1
          : (cfg.crossPull ?? 1);
      if (across === 0) continue;
      const k = EDGE_STIFF[e.k] * stiffBoost * alpha * across;
      const fx = dx * diff * k;
      const fy = dy * diff * k;
      if (!a.pinned) {
        a.vx += fx;
        a.vy += fy;
      }
      if (!b.pinned) {
        b.vx -= fx;
        b.vy -= fy;
      }
    }

    // 3. Integrate velocities with clamping and damping.
    const maxStep = 45;
    for (const n of vis) {
      if (n.pinned) {
        n.vx = 0;
        n.vy = 0;
        continue;
      }
      n.vx *= this.damping;
      n.vy *= this.damping;
      const spd = Math.hypot(n.vx, n.vy);
      if (spd > maxStep) {
        n.vx = (n.vx / spd) * maxStep;
        n.vy = (n.vy / spd) * maxStep;
      }
      n.x += n.vx;
      n.y += n.vy;
    }

    this.alpha *= this.alphaDecay;
    return this.alpha >= this.alphaMin;
  }
}
