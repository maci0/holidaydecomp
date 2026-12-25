// Coastlines and depth contours around groups of points: a density field and its level curves.

export type Field = {
  x0: number;
  y0: number;
  w: number;
  h: number;
  cell: number;
  v: Float32Array;
};
export type Loop = [number, number][];

// Smooth deterministic noise in 0..1, so that coasts have bays and headlands.
function hash(x: number, y: number): number {
  let n = Math.imul(x, 374761393) + Math.imul(y, 668265263);
  n = Math.imul(n ^ (n >>> 13), 1274126177);
  return ((n ^ (n >>> 16)) >>> 0) / 4294967295;
}

export function noise(x: number, y: number): number {
  const ix = Math.floor(x);
  const iy = Math.floor(y);
  const fx = x - ix;
  const fy = y - iy;
  const u = fx * fx * (3 - 2 * fx);
  const v = fy * fy * (3 - 2 * fy);
  const top = hash(ix, iy) * (1 - u) + hash(ix + 1, iy) * u;
  const low = hash(ix, iy + 1) * (1 - u) + hash(ix + 1, iy + 1) * u;
  return top * (1 - v) + low * v;
}

// Sum of one bell curve of the given width per point, scaled by the point's weight. The outer cells stay empty, so every contour closes.
export function densityField(
  points: readonly { x: number; y: number; weight?: number }[],
  sigma: number,
  cell = sigma * 0.42,
): Field {
  const reach = sigma * 3.2;
  let minX = Infinity;
  let minY = Infinity;
  let maxX = -Infinity;
  let maxY = -Infinity;
  for (const p of points) {
    minX = Math.min(minX, p.x);
    minY = Math.min(minY, p.y);
    maxX = Math.max(maxX, p.x);
    maxY = Math.max(maxY, p.y);
  }
  if (!points.length)
    return { x0: 0, y0: 0, w: 0, h: 0, cell, v: new Float32Array(0) };
  // Snap to the grid, so a moving point does not make distant coasts flicker.
  const x0 = Math.floor((minX - reach) / cell - 2) * cell;
  const y0 = Math.floor((minY - reach) / cell - 2) * cell;
  const w = Math.ceil((maxX + reach - x0) / cell) + 3;
  const h = Math.ceil((maxY + reach - y0) / cell) + 3;
  const v = new Float32Array(w * h);
  const k = 1 / (2 * sigma * sigma);
  const span = Math.ceil(reach / cell);
  for (const p of points) {
    const weight = p.weight ?? 1;
    const cx = Math.round((p.x - x0) / cell);
    const cy = Math.round((p.y - y0) / cell);
    for (let j = Math.max(1, cy - span); j <= Math.min(h - 2, cy + span); j++) {
      const dy = y0 + j * cell - p.y;
      for (
        let i = Math.max(1, cx - span);
        i <= Math.min(w - 2, cx + span);
        i++
      ) {
        const dx = x0 + i * cell - p.x;
        v[j * w + i] += weight * Math.exp(-(dx * dx + dy * dy) * k);
      }
    }
  }
  const rough = sigma * 1.9;
  for (let j = 1; j < h - 1; j++) {
    for (let i = 1; i < w - 1; i++) {
      const x = (x0 + i * cell) / rough;
      const y = (y0 + j * cell) / rough;
      v[j * w + i] *=
        0.45 + 0.8 * noise(x, y) + 0.3 * noise(x * 2.7 + 9, y * 2.7);
    }
  }
  return { x0, y0, w, h, cell, v };
}

// Closed level curves of a field (marching squares, corners joined cell by cell).
export function contour(f: Field, level: number): Loop[] {
  const { w, h, v, cell, x0, y0 } = f;
  // A crossing lies on a grid edge: 2 * index for the edge to the right of a grid point, + 1 for the one below it.
  const next = new Map<number, number>();
  const at = (i: number, j: number): number => v[j * w + i] - level;
  for (let j = 0; j < h - 1; j++) {
    for (let i = 0; i < w - 1; i++) {
      const a = at(i, j) > 0;
      const b = at(i + 1, j) > 0;
      const c = at(i + 1, j + 1) > 0;
      const d = at(i, j + 1) > 0;
      if (a === b && b === c && c === d) continue;
      const n = j * w + i;
      const top = 2 * n;
      const left = 2 * n + 1;
      const right = 2 * (n + 1) + 1;
      const bottom = 2 * (n + w);
      // Walk with the land on the left hand, so segments of neighboring cells join head to tail.
      const joins: [number, number][] = [];
      const code = (a ? 8 : 0) | (b ? 4 : 0) | (c ? 2 : 0) | (d ? 1 : 0);
      if (code === 1) joins.push([bottom, left]);
      else if (code === 2) joins.push([right, bottom]);
      else if (code === 3) joins.push([right, left]);
      else if (code === 4) joins.push([top, right]);
      else if (code === 5) joins.push([top, left], [bottom, right]);
      else if (code === 6) joins.push([top, bottom]);
      else if (code === 7) joins.push([top, left]);
      else if (code === 8) joins.push([left, top]);
      else if (code === 9) joins.push([bottom, top]);
      else if (code === 10) joins.push([left, bottom], [right, top]);
      else if (code === 11) joins.push([right, top]);
      else if (code === 12) joins.push([left, right]);
      else if (code === 13) joins.push([bottom, right]);
      else if (code === 14) joins.push([left, bottom]);
      for (const [from, to] of joins) next.set(from, to);
    }
  }
  const point = (key: number): [number, number] => {
    const n = key >> 1;
    const i = n % w;
    const j = Math.floor(n / w);
    const down = key & 1;
    const p = at(i, j);
    const q = down ? at(i, j + 1) : at(i + 1, j);
    const t = p === q ? 0.5 : p / (p - q);
    return [x0 + (i + (down ? 0 : t)) * cell, y0 + (j + (down ? t : 0)) * cell];
  };
  const loops: Loop[] = [];
  while (next.size) {
    const start = next.keys().next().value as number;
    const loop: Loop = [];
    let key: number | undefined = start;
    while (key !== undefined) {
      loop.push(point(key));
      const to: number | undefined = next.get(key);
      next.delete(key);
      key = to === start ? undefined : to;
    }
    if (loop.length > 5) loops.push(loop);
  }
  return loops;
}

type Pen = {
  moveTo(x: number, y: number): void;
  quadraticCurveTo(cx: number, cy: number, x: number, y: number): void;
  closePath(): void;
};

// Draw a loop as one smooth curve through the middles of its sides.
export function traceLoop(pen: Pen, loop: Loop): void {
  const n = loop.length;
  const mid = (i: number): [number, number] => {
    const p = loop[i % n];
    const q = loop[(i + 1) % n];
    return [(p[0] + q[0]) / 2, (p[1] + q[1]) / 2];
  };
  const [sx, sy] = mid(n - 1);
  pen.moveTo(sx, sy);
  for (let i = 0; i < n; i++) {
    const [x, y] = mid(i);
    pen.quadraticCurveTo(loop[i][0], loop[i][1], x, y);
  }
  pen.closePath();
}

export const loopArea = (loop: Loop): number => {
  let a = 0;
  for (let i = 0; i < loop.length; i++) {
    const p = loop[i];
    const q = loop[(i + 1) % loop.length];
    a += p[0] * q[1] - q[0] * p[1];
  }
  return Math.abs(a) / 2;
};
