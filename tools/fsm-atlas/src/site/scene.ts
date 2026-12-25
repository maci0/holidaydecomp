// The opening picture: the real coasts of the chart as islands on a flat sea under a low sun, drawn for the given size.
import type { ChartData } from "./graph-layout";
import { BOAT, landmarkMarkup } from "./landmarks";
import { groupInfo } from "./names";

export type Isle = {
  slice: string;
  machines: number;
  x: number;
  y: number;
  k: number;
  w: number;
  h: number;
  top: number;
};
export type Scene = {
  svg: string;
  isles: Isle[];
  start: { x: number; y: number };
};

// Place of each group: across the free water from left to right, and from the horizon to the foreground.
const WIDE: Record<string, [number, number]> = {
  storage: [0.15, 0.08],
  media: [0.5, 0.05],
  ui: [0.85, 0.09],
  world: [0.13, 0.42],
  app: [0.5, 0.41],
  objects: [0.86, 0.45],
  economy: [0.3, 0.77],
  network: [0.7, 0.78],
};
const TALL: Record<string, [number, number]> = {
  storage: [0.18, 0.09],
  media: [0.5, 0.07],
  ui: [0.82, 0.09],
  world: [0.18, 0.42],
  app: [0.51, 0.4],
  objects: [0.83, 0.42],
  economy: [0.28, 0.78],
  network: [0.73, 0.78],
};
const RINGS: [number, string][] = [
  [4.5, "#55b1ee"],
  [3.45, "#86cfee"],
  [2.6, "#c5e9ee"],
  [1.95, "#fff1d2"],
  [1.45, "#ffe08a"],
  [1, "#ffbf3c"],
];
const SQUASH = 0.44;

const f = (n: number): string => n.toFixed(1);

export function drawScene(
  chart: ChartData,
  w: number,
  h: number,
  horizon: number,
  left: number,
): Scene {
  const tall = w <= 860;
  const sea = h - horizon;
  const span = w - left;
  const sun = {
    x: left + span * 0.49,
    r: Math.min(span * (tall ? 0.2 : 0.21), horizon * 0.8),
  };
  const out: string[] = [`<rect width="${w}" height="${h}" fill="#2e9be6"/>`];
  for (const [r, color] of RINGS)
    out.push(
      `<circle cx="${f(sun.x)}" cy="${f(horizon - sun.r * 0.12)}" r="${f(sun.r * r)}" fill="${color}"/>`,
    );

  // The sea: flat strips, a graticule that runs to the sun, and the sun's path on the water.
  out.push(
    `<rect y="${f(horizon)}" width="${w}" height="${f(sea)}" fill="#0f8f9c"/><rect y="${f(horizon + sea * 0.035)}" width="${w}" height="${f(sea)}" fill="#12b5b0"/>`,
  );
  let net = "";
  for (let i = -14; i <= 14; i++)
    net += `M${f(sun.x)},${f(horizon)}L${f(sun.x + i * w * (tall ? 0.34 : 0.17))},${h}`;
  for (let i = 1; i < 7; i++)
    net += `M0,${f(horizon + sea * (i / 7) ** 1.7)}H${w}`;
  out.push(
    `<path d="${net}" fill="none" stroke="#05202b" stroke-width="1" opacity=".16"/>`,
  );
  let glint = "";
  for (let i = 0; i < 9; i++) {
    const y = horizon + sea * 0.008 + sea * 0.3 * (i / 9) ** 1.4;
    const half = sun.r * (0.95 - i * 0.07) * (i % 2 ? 0.62 : 1);
    const x = sun.x + ((i % 3) - 1) * sun.r * 0.16;
    const t = 1.3 + i * 0.3;
    glint += `M${f(x - half)},${f(y)}L${f(x)},${f(y - t)}L${f(x + half)},${f(y)}L${f(x)},${f(y + t)}Z`;
  }
  out.push(`<path d="${glint}" fill="#ffbf3c"/>`);

  const places = tall ? TALL : WIDE;
  const unit =
    Math.min(span / (tall ? 3.1 : 3), sea * (tall ? 0.42 : 0.52)) / 700;
  const isles = chart.islands
    .map((island): Isle & { coast: number[][] } => {
      const [px, py] = places[island.slice] ?? [0.5, 0.5];
      const k = (tall ? 0.74 : 0.62) + 0.5 * py;
      const s = unit * k * 1.06;
      const x = left + span * px;
      const y = horizon + sea * py;
      const coast = island.coast.map((loop) =>
        loop.map((v, i) => (i % 2 ? y + v * s * SQUASH : x + v * s)),
      );
      const xs = coast.flatMap((l) => l.filter((_, i) => i % 2 === 0));
      const ys = coast.flatMap((l) => l.filter((_, i) => i % 2 === 1));
      const width = Math.max(...xs) - Math.min(...xs);
      return {
        slice: island.slice,
        machines: island.machines,
        x,
        y,
        k: s / 0.42,
        w: width,
        h: Math.max(...ys) - Math.min(...ys),
        top: Math.min(...ys),
        coast,
      };
    })
    .sort((a, b) => a.y - b.y);

  // Plotted routes: the busiest calls between two groups.
  const at = new Map(isles.map((i) => [i.slice, i]));
  let lanes = "";
  for (const { from, to } of chart.lanes.slice(0, 9)) {
    const [a, b] = [at.get(from), at.get(to)];
    if (!a || !b) continue;
    lanes += `M${f(a.x)},${f(a.y)}Q${f((a.x + b.x) / 2 + (b.y - a.y) * 0.18)},${f((a.y + b.y) / 2 + Math.abs(b.x - a.x) * 0.1)},${f(b.x)},${f(b.y)}`;
  }
  out.push(
    `<path d="${lanes}" fill="none" stroke="#fff" stroke-width="3" stroke-linecap="round" stroke-dasharray=".1 9"/>`,
  );

  // The course of the boat, set by the page.
  out.push(
    '<path class="plot" fill="none" stroke="#05202b" stroke-width="3" stroke-linecap="round" stroke-dasharray=".1 9"/>',
  );

  for (const i of isles) {
    const path = (scale: number, dy: number): string =>
      i.coast
        .map((l) => {
          let d = "";
          for (let p = 0; p < l.length; p += 2)
            d += `${p ? "L" : "M"}${f(i.x + (l[p] - i.x) * scale)},${f(i.y + (l[p + 1] - i.y) * scale + dy)}`;
          return `${d}Z`;
        })
        .join("");
    const cliff = 15 * i.k;
    const size = (tall ? 118 : 132) * i.k;
    out.push(
      `<g stroke-linejoin="round"><path d="${path(1, cliff)}" fill="#45cbc3" stroke="#45cbc3" stroke-width="${f(54 * i.k)}"/>`,
      `<path d="${path(1, cliff)}" fill="#8fe2d9" stroke="#8fe2d9" stroke-width="${f(24 * i.k)}"/>`,
      ...[1, 0.66, 0.33].map(
        (t) => `<path d="${path(1, cliff * t)}" fill="#d9a066"/>`,
      ),
      `<path d="${path(1, 0)}" fill="#fff1d2"/><path d="${path(0.72, 0)}" fill="${groupInfo(i.slice).color}"/></g>`,
      `<svg x="${f(i.x - size / 2)}" y="${f(i.y - size * 0.9)}" width="${f(size)}" height="${f(size)}" viewBox="0 0 64 64">${landmarkMarkup(i.slice)}</svg>`,
    );
  }
  out.push(`<g class="boat">${BOAT}</g>`);
  return {
    svg: `<svg xmlns="http://www.w3.org/2000/svg" class="scene" viewBox="0 0 ${w} ${h}" width="${w}" height="${h}" aria-hidden="true">${out.join("")}</svg>`,
    isles: isles.map(({ coast: _, ...i }) => i),
    start: {
      x: tall ? w * 0.9 : left - span * 0.12,
      y: horizon + sea * (tall ? 0.97 : 0.95),
    },
  };
}
