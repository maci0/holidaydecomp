// Draws the graph as a sea chart. The base canvas holds water, islands, marks and names; the overlay holds what
// the pointer, the selection, a search or a path adds, so hovering never repaints the chart.
import type { EdgeKind, GraphEdge } from "../graph";
import { contour, densityField, loopArea, traceLoop } from "./coast";
import type { SimNode } from "./graph-sim";
import {
  type Box,
  BoxGrid,
  type LabelRequest,
  type PlacedLabel,
  placeLabels,
  wrapTitle,
} from "./labels";

export const INK = "#05202b";
const DEEP = "#0b3a4c";
const SKY = "#2e9be6";
const LAGOON = "#12b5b0";
const SHOAL = "#54aeec";
const SHALLOW = "#8fe2d9";
const SAND = "#fff1d2";
const UPLAND = "#ffe3ab";
const FOAM = "#ffffff";
const CORAL = "#ff6b4a";
const SUN = "#ffbf3c";
const DISPLAY = '"Barlow Condensed", "Arial Narrow", sans-serif';
const TEXT = '"IBM Plex Sans", system-ui, sans-serif';
const CODE = '"JetBrains Mono", ui-monospace, monospace';

export type Mark = {
  title: string;
  group: string;
  unit: string;
  level: number;
  degree: number;
  procedure: boolean;
};

export type Camera = { x: number; y: number; zoom: number };

// What the overlay shows.
export type Spotlight = {
  selected: number | null;
  hovered: number | null;
  edges: readonly GraphEdge[];
  neighbors: ReadonlySet<number>;
  matches: ReadonlySet<number>;
  path: { nodes: readonly number[]; edges: readonly GraphEdge[] } | null;
  // How much of the path is drawn, 0 to 1.
  progress: number;
};

type Island = { name: string; x: number; y: number; top: number; land: Path2D };
type Lane = { path: Path2D; count: number; x: number; y: number };
type EdgeBatch = { kind: EdgeKind; across: boolean; path: Path2D };

const ramp = (z: number, from: number, to: number): number =>
  Math.min(Math.max((z - from) / (to - from), 0), 1);

export class ChartPainter {
  width = 800;
  height = 600;
  private dpr = 1;
  private readonly g: CanvasRenderingContext2D;
  private readonly o: CanvasRenderingContext2D;
  private bands: Path2D[] = [];
  private islands: Island[] = [];
  private uplands = new Path2D();
  private lanes: Lane[] = [];
  private batches: EdgeBatch[] = [];
  private units: { name: string; x: number; y: number }[] = [];
  private labels: {
    key: string;
    placed: PlacedLabel[];
    names: { name: string; box: Box; ashore: boolean }[];
    units: { name: string; box: Box }[];
    counts: { text: string; x: number; y: number }[];
  } | null = null;
  private widths = new Map<string, number>();
  private version = 0;
  // Ids of the machines and procedures whose name is on the chart at the moment.
  shown = new Set<number>();
  // Leaves the names of single marks to the overlay, which names what it lights up.
  quiet = false;
  // Compass rings around the selection instead of islands, when a neighborhood is isolated.
  rings: { count: number; step: number } | null = null;
  // The view of "Show all": at its scale the names of the marks on that sheet stay inside the border.
  home: Camera | null = null;

  constructor(
    private readonly base: HTMLCanvasElement,
    private readonly overlay: HTMLCanvasElement,
    private readonly nodes: SimNode[],
    private readonly marks: Mark[],
    private readonly groupName: (group: string) => string,
    private readonly detailed: boolean,
  ) {
    this.g = base.getContext("2d", {
      alpha: false,
    }) as CanvasRenderingContext2D;
    this.o = overlay.getContext("2d") as CanvasRenderingContext2D;
  }

  resize(width: number, height: number): void {
    this.width = width;
    this.height = height;
    this.dpr = Math.min(window.devicePixelRatio || 1, 2);
    for (const c of [this.base, this.overlay]) {
      c.width = Math.round(width * this.dpr);
      c.height = Math.round(height * this.dpr);
    }
  }

  // Marks keep a readable size when the chart is far away.
  radius(i: number, zoom: number): number {
    const r = this.nodes[i].radius * zoom;
    return this.marks[i].procedure
      ? Math.max(r, 1.1)
      : Math.max(r, this.marks[i].level <= 1 ? 7.5 : 5);
  }

  // Coastlines and routes follow the nodes; call after they moved or the filters changed.
  survey(edges: readonly GraphEdge[]): void {
    this.version++;
    this.labels = null;
    const visible = this.nodes.filter((n) => n.visible);
    const point = (n: SimNode): { x: number; y: number; weight: number } => ({
      x: n.x,
      y: n.y,
      weight: this.marks[n.idx].procedure ? 1 : 1.7,
    });
    const sigma = this.detailed ? 25 : 58;
    this.bands = [];
    this.islands = [];
    this.lanes = [];
    this.units = [];
    this.uplands = new Path2D();
    if (!this.rings && visible.length) {
      const all = densityField(visible.map(point), sigma * 1.9);
      for (const level of [0.12, 0.42, 1]) {
        const band = new Path2D();
        for (const loop of contour(all, level)) traceLoop(band, loop);
        this.bands.push(band);
      }
      const groups = new Map<string, SimNode[]>();
      const units = new Map<string, SimNode[]>();
      for (const n of visible) {
        const m = this.marks[n.idx];
        (groups.get(m.group) ?? groups.set(m.group, []).get(m.group))?.push(n);
        if (m.procedure)
          (units.get(m.unit) ?? units.set(m.unit, []).get(m.unit))?.push(n);
      }
      for (const [name, list] of groups) {
        const field = densityField(list.map(point), sigma);
        const land = new Path2D();
        const loops = contour(field, 0.72);
        for (const loop of loops) traceLoop(land, loop);
        for (const loop of contour(field, this.detailed ? 3.4 : 1.7))
          if (loopArea(loop) > sigma * sigma * 3) traceLoop(this.uplands, loop);
        const top = Math.min(
          ...loops.flat().map((p) => p[1]),
          ...list.map((n) => n.y),
        );
        this.islands.push({
          name,
          x: list.reduce((a, n) => a + n.x, 0) / list.length,
          y: list.reduce((a, n) => a + n.y, 0) / list.length,
          top,
          land,
        });
      }
      for (const [name, list] of units) {
        if (list.length < 4) continue;
        this.units.push({
          name: name.split("/")[1] ?? name,
          x: list.reduce((a, n) => a + n.x, 0) / list.length,
          y: Math.min(...list.map((n) => n.y)),
        });
      }
      this.chartLanes(edges);
    }
    const batches = new Map<string, EdgeBatch>();
    for (const e of edges) {
      const a = this.nodes[e.s];
      const b = this.nodes[e.t];
      const across = a.subsystem !== b.subsystem;
      const key = `${e.k}${across}`;
      let batch = batches.get(key);
      if (!batch) {
        batch = { kind: e.k, across, path: new Path2D() };
        batches.set(key, batch);
      }
      batch.path.moveTo(a.x, a.y);
      batch.path.lineTo(b.x, b.y);
    }
    this.batches = [...batches.values()];
  }

  // One shipping lane per pair of islands, bent away from the middle of the chart.
  private chartLanes(edges: readonly GraphEdge[]): void {
    const between = new Map<string, number>();
    for (const e of edges) {
      if (e.k === "hierarchy" || e.k === "models") continue;
      const [a, b] = [
        this.nodes[e.s].subsystem,
        this.nodes[e.t].subsystem,
      ].sort();
      if (a !== b)
        between.set(`${a}\t${b}`, (between.get(`${a}\t${b}`) ?? 0) + 1);
    }
    const at = new Map(this.islands.map((i) => [i.name, i]));
    const busiest = [...between].sort((x, y) => y[1] - x[1]).slice(0, 14);
    for (const [key, count] of busiest.reverse()) {
      const [a, b] = key.split("\t").map((s) => at.get(s));
      if (!a || !b) continue;
      const mx = (a.x + b.x) / 2;
      const my = (a.y + b.y) / 2;
      const dist = Math.hypot(b.x - a.x, b.y - a.y) || 1;
      const nx = -(b.y - a.y) / dist;
      const ny = (b.x - a.x) / dist;
      const side = nx * mx + ny * my >= 0 ? 1 : -1;
      const bend = dist * 0.16 * side;
      const path = new Path2D();
      path.moveTo(a.x, a.y);
      path.quadraticCurveTo(mx + nx * bend * 2, my + ny * bend * 2, b.x, b.y);
      this.lanes.push({ path, count, x: mx + nx * bend, y: my + ny * bend });
    }
  }

  get far(): boolean {
    return this.islands.length > 1;
  }

  private textWidth(text: string, font: string): number {
    const key = `${font}|${text}`;
    let w = this.widths.get(key);
    if (w === undefined) {
      this.g.font = font;
      w = this.g.measureText(text).width;
      this.widths.set(key, w);
    }
    return w;
  }

  private lines(i: number): string[] {
    const m = this.marks[i];
    return m.procedure ? [m.title] : wrapTitle(m.title);
  }

  private request(i: number, zoom: number, force = false): LabelRequest {
    const n = this.nodes[i];
    const font = this.nameFont(i);
    const lines = this.lines(i);
    return {
      id: i,
      x: n.x * zoom,
      y: n.y * zoom,
      r: this.radius(i, zoom),
      w: Math.ceil(Math.max(...lines.map((l) => this.textWidth(l, font)))),
      h: lines.length * 14,
      force,
    };
  }

  private nameFont(i: number): string {
    const m = this.marks[i];
    if (m.procedure) return `400 11px ${CODE}`;
    return m.level <= 1 ? `700 13px ${TEXT}` : `600 12px ${TEXT}`;
  }

  // Names are placed in chart coordinates at the current scale, so they stay put while the chart is moved.
  private place(cam: Camera): NonNullable<ChartPainter["labels"]> {
    const z = cam.zoom;
    const close = z > 1.5 || (this.rings !== null && this.nodes.length > 0);
    const step = 240;
    const window_ = close
      ? `${Math.round((cam.x * z) / step)},${Math.round((cam.y * z) / step)}`
      : "";
    const home =
      this.home && Math.abs(z - this.home.zoom) < 1e-4 ? this.home : null;
    const key = `${this.version}|${z.toFixed(4)}|${window_}|${this.width}x${this.height}|${home ? `${home.x},${home.y}` : ""}`;
    if (this.labels?.key === key) return this.labels;
    const taken = new BoxGrid();
    const take = (procedures: boolean): void => {
      for (const n of this.nodes) {
        if (!n.visible || this.marks[n.idx].procedure !== procedures) continue;
        const r = this.radius(n.idx, z) + 1;
        taken.add(
          {
            x0: n.x * z - r,
            y0: n.y * z - r,
            x1: n.x * z + r,
            y1: n.y * z + r,
          },
          n.idx,
        );
      }
    };
    take(false);
    const names: { name: string; box: Box; ashore: boolean }[] = [];
    if (this.far && z < 1.5) {
      const size = this.nameSize(z);
      for (const i of this.islands) {
        const name = this.groupName(i.name);
        const w = this.textWidth(name, `800 ${size}px ${DISPLAY}`);
        const y = i.top * z - 10;
        const box = {
          x0: i.x * z - w / 2,
          y0: y - size * 0.76,
          x1: i.x * z + w / 2,
          y1: y,
        };
        // On a small sheet a name can come to lie on the shore of the next island.
        const ashore = this.islands.some((other) =>
          [0, 0.25, 0.5, 0.75, 1].some((at) =>
            [box.y0, y].some((edge) =>
              this.g.isPointInPath(other.land, (box.x0 + w * at) / z, edge / z),
            ),
          ),
        );
        names.push({ name, box, ashore });
        taken.add(
          ashore ? { ...box, x0: box.x0 - 5, x1: box.x1 + 5, y1: y + 5 } : box,
        );
      }
    }
    // On a small sheet only the head machine of each island is named until the chart is closer.
    const small = z < 0.19;
    const order = this.nodes
      .filter(
        (n) =>
          n.visible &&
          !this.marks[n.idx].procedure &&
          !(small && this.far && this.marks[n.idx].level > 0),
      )
      .map((n) => n.idx);
    order.sort(
      (a, b) =>
        this.marks[a].level - this.marks[b].level ||
        this.marks[b].degree - this.marks[a].degree,
    );
    // Machines come first and may cover the dot of a procedure; names of procedures keep off every mark.
    const requests = order.map((i) => this.request(i, z));
    const sheet = home && this.sheet(home);
    const inside = (q: LabelRequest): boolean =>
      !!sheet &&
      q.x > sheet.x0 &&
      q.x < sheet.x1 &&
      q.y > sheet.y0 &&
      q.y < sheet.y1;
    const placed = sheet
      ? placeLabels(requests.filter(inside), taken, sheet)
      : [];
    placed.push(
      ...placeLabels(
        requests.filter((q) => !inside(q)),
        taken,
      ),
    );
    if (close) take(true);
    const units: { name: string; box: Box }[] = [];
    if (z > 0.62 && z < 4) {
      for (const u of this.units) {
        const w = this.textWidth(u.name, `600 15px ${DISPLAY}`);
        for (const y of [u.y * z - 16, u.y * z - 34]) {
          const box = {
            x0: u.x * z - w / 2 - 2,
            y0: y - 8,
            x1: u.x * z + w / 2 + 2,
            y1: y + 7,
          };
          if (taken.hits(box)) continue;
          taken.add(box);
          units.push({ name: u.name, box });
          break;
        }
      }
    }
    if (close) {
      const mx = this.width / 2 + step;
      const my = this.height / 2 + step;
      const near = this.nodes
        .filter(
          (n) =>
            n.visible &&
            this.marks[n.idx].procedure &&
            Math.abs(n.x - cam.x) * z < mx &&
            Math.abs(n.y - cam.y) * z < my,
        )
        .map((n) => n.idx);
      near.sort((a, b) => this.marks[b].degree - this.marks[a].degree);
      placed.push(
        ...placeLabels(
          near.slice(0, 260).map((i) => this.request(i, z)),
          taken,
        ),
      );
    }
    const counts: { text: string; x: number; y: number }[] = [];
    if (this.lanesVisible(z) > 0.3) {
      for (const l of [...this.lanes].reverse()) {
        const text = String(l.count);
        const w = this.textWidth(text, `600 15px ${DISPLAY}`) + 8;
        const box = {
          x0: l.x * z - w / 2,
          y0: l.y * z - 9,
          x1: l.x * z + w / 2,
          y1: l.y * z + 9,
        };
        const ashore = this.islands.some((i) =>
          this.g.isPointInPath(i.land, l.x, l.y),
        );
        if (ashore || taken.hits(box)) continue;
        taken.add(box);
        counts.push({ text, x: l.x * z, y: l.y * z });
      }
    }
    this.shown = new Set(placed.map((p) => p.id));
    this.labels = { key, placed, names, units, counts };
    return this.labels;
  }

  // The visible part of the chart inside its border, in pixels from the origin of the chart.
  private sheet(cam: Camera): Box {
    const x = cam.x * cam.zoom;
    const y = cam.y * cam.zoom;
    return {
      x0: x - this.width / 2 + 9,
      y0: y - this.height / 2 + 9,
      x1: x + this.width / 2 - 9,
      y1: y + this.height / 2 - 9,
    };
  }

  private nameSize(z: number): number {
    return Math.round(
      Math.min(Math.max(16 + z * 34, this.width < 600 ? 20 : 27), 58),
    );
  }

  private lanesVisible(z: number): number {
    return this.far ? 1 - ramp(z, 0.95, 1.35) : 0;
  }

  draw(cam: Camera, color: (i: number) => string): void {
    const { g, width, height } = this;
    const z = cam.zoom;
    // isPointInPath in place() needs plain chart coordinates.
    g.setTransform(1, 0, 0, 1, 0, 0);
    const labels = this.place(cam);
    g.setTransform(this.dpr, 0, 0, this.dpr, 0, 0);
    g.globalAlpha = 1;
    g.fillStyle = SKY;
    g.fillRect(0, 0, width, height);
    const ox = width / 2 - cam.x * z;
    const oy = height / 2 - cam.y * z;
    this.graticule(ox, oy, z);

    g.save();
    g.translate(ox, oy);
    g.scale(z, z);
    [SHOAL, LAGOON, SHALLOW].forEach((fill, i) => {
      if (!this.bands[i]) return;
      g.fillStyle = fill;
      g.fill(this.bands[i], "evenodd");
    });
    if (this.rings) {
      g.strokeStyle = INK;
      g.lineWidth = 1.4 / z;
      g.setLineDash([2 / z, 7 / z]);
      g.lineCap = "round";
      for (let r = this.rings.count; r > 0; r--) {
        g.beginPath();
        g.arc(0, 0, r * this.rings.step, 0, Math.PI * 2);
        g.fillStyle =
          r === this.rings.count ? SHOAL : r === 1 ? SHALLOW : LAGOON;
        g.fill();
        g.stroke();
      }
      g.setLineDash([]);
    }
    const lanes = this.lanesVisible(z);
    if (lanes > 0) {
      g.strokeStyle = FOAM;
      g.lineCap = "round";
      g.globalAlpha = lanes;
      for (const l of this.lanes) {
        const w = 1.6 + Math.sqrt(l.count) * 0.34;
        g.lineWidth = w / z;
        g.setLineDash([0.1 / z, (w * 2.1) / z]);
        g.stroke(l.path);
      }
      g.setLineDash([]);
      g.globalAlpha = 1;
    }
    g.lineJoin = "round";
    for (const i of this.islands) {
      g.fillStyle = SAND;
      g.fill(i.land, "evenodd");
    }
    g.fillStyle = UPLAND;
    g.fill(this.uplands, "evenodd");
    g.strokeStyle = INK;
    g.lineWidth = Math.min(1.8 / z, 5);
    for (const i of this.islands) g.stroke(i.land);
    this.routes(z);
    g.restore();

    this.markers(ox, oy, z, color);
    this.names(ox, oy, z, labels);
    this.neatline(ox, oy, z);
  }

  private graticule(ox: number, oy: number, z: number): void {
    const { g, width, height } = this;
    const step = 400 * z * 2 ** Math.round(Math.log2(0.55 / z));
    g.beginPath();
    for (let x = ((ox % step) + step) % step; x < width; x += step) {
      g.moveTo(Math.round(x) + 0.5, 0);
      g.lineTo(Math.round(x) + 0.5, height);
    }
    for (let y = ((oy % step) + step) % step; y < height; y += step) {
      g.moveTo(0, Math.round(y) + 0.5);
      g.lineTo(width, Math.round(y) + 0.5);
    }
    g.strokeStyle = DEEP;
    g.globalAlpha = 0.22;
    g.lineWidth = 1;
    g.stroke();
    g.globalAlpha = 1;
  }

  // The scale border of a printed chart; it moves with the sheet.
  private neatline(ox: number, oy: number, z: number): void {
    const { g, width, height } = this;
    const step = (400 * z * 2 ** Math.round(Math.log2(0.55 / z))) / 4;
    const b = 7;
    g.fillStyle = FOAM;
    g.fillRect(0, 0, width, b);
    g.fillRect(0, height - b, width, b);
    g.fillRect(0, 0, b, height);
    g.fillRect(width - b, 0, b, height);
    g.fillStyle = INK;
    const start = (o: number): number =>
      (((o % (step * 2)) + step * 2) % (step * 2)) - step * 2;
    for (let x = start(ox); x < width; x += step * 2) {
      g.fillRect(x, 0, step, b);
      g.fillRect(x, height - b, step, b);
    }
    for (let y = start(oy); y < height; y += step * 2) {
      g.fillRect(0, y, b, step);
      g.fillRect(width - b, y, b, step);
    }
    g.strokeStyle = INK;
    g.lineWidth = 1.5;
    g.strokeRect(b + 0.5, b + 0.5, width - 2 * b - 1, height - 2 * b - 1);
  }

  private routes(z: number): void {
    const { g } = this;
    const alpha = (kind: EdgeKind, across: boolean): number => {
      if (!this.far || !this.detailed)
        return kind === "hierarchy" ? 0.7 : kind === "code" ? 0.28 : 0.42;
      if (kind === "hierarchy") return across ? 0.4 : 0.6;
      if (kind === "calls" || kind === "link" || kind === "shared")
        return 0.5 * ramp(z, across ? 1.1 : 0.55, 1.4);
      if (kind === "models") return 0.3 * ramp(z, 0.6, 1.4);
      return (across ? 0.12 : 0.26) * ramp(z, across ? 1.2 : 0.6, 1.8);
    };
    g.strokeStyle = DEEP;
    g.lineCap = "butt";
    for (const { kind, across, path } of this.batches) {
      const a = alpha(kind, across);
      if (a < 0.02) continue;
      g.globalAlpha = a;
      g.lineWidth = (kind === "hierarchy" ? 1.6 : 1) / z;
      if (kind === "calls" || kind === "shared") g.setLineDash([5 / z, 4 / z]);
      g.stroke(path);
      g.setLineDash([]);
    }
    g.globalAlpha = 1;
  }

  private markers(
    ox: number,
    oy: number,
    z: number,
    color: (i: number) => string,
  ): void {
    const { g, width, height } = this;
    const fills = new Map<string, Path2D>();
    const machines: number[] = [];
    for (const n of this.nodes) {
      if (!n.visible) continue;
      const x = n.x * z + ox;
      const y = n.y * z + oy;
      if (x < -20 || x > width + 20 || y < -20 || y > height + 20) continue;
      if (!this.marks[n.idx].procedure) {
        machines.push(n.idx);
        continue;
      }
      const c = color(n.idx);
      let path = fills.get(c);
      if (!path) {
        path = new Path2D();
        fills.set(c, path);
      }
      const r = this.radius(n.idx, z);
      path.moveTo(x + r, y);
      path.arc(x, y, r, 0, Math.PI * 2);
    }
    for (const [c, path] of fills) {
      g.fillStyle = c;
      g.fill(path);
    }
    g.lineWidth = 1.8;
    g.strokeStyle = INK;
    for (const i of machines) {
      const n = this.nodes[i];
      const r = this.radius(i, z);
      g.beginPath();
      g.arc(n.x * z + ox, n.y * z + oy, r, 0, Math.PI * 2);
      g.fillStyle = color(i);
      g.fill();
      g.stroke();
      if (this.marks[i].level <= 1 || n.pinned) {
        g.beginPath();
        g.arc(n.x * z + ox, n.y * z + oy, r * 0.42, 0, Math.PI * 2);
        g.fillStyle = INK;
        g.fill();
      }
    }
  }

  private names(
    ox: number,
    oy: number,
    z: number,
    labels: NonNullable<ChartPainter["labels"]>,
  ): void {
    const { g, width, height } = this;
    const inside = (b: Box): boolean =>
      b.x1 + ox > 0 && b.x0 + ox < width && b.y1 + oy > 0 && b.y0 + oy < height;
    g.textBaseline = "middle";
    g.textAlign = "center";
    g.lineJoin = "round";
    g.fillStyle = INK;
    const lanes = this.lanesVisible(z);
    if (labels.counts.length && lanes > 0.3 && !this.quiet) {
      g.globalAlpha = lanes;
      g.font = `600 15px ${DISPLAY}`;
      g.strokeStyle = SKY;
      g.lineWidth = 6;
      for (const c of labels.counts) {
        g.strokeText(c.text, c.x + ox, c.y + oy);
        g.fillText(c.text, c.x + ox, c.y + oy);
      }
      g.globalAlpha = 1;
    }
    g.font = `600 15px ${DISPLAY}`;
    for (const u of labels.units) {
      if (!inside(u.box)) continue;
      const x = (u.box.x0 + u.box.x1) / 2 + ox;
      const y = (u.box.y0 + u.box.y1) / 2 + oy;
      g.strokeStyle = SAND;
      g.lineWidth = 4;
      g.strokeText(u.name, x, y);
      g.fillStyle = "#8a5a00";
      g.fillText(u.name, x, y);
    }
    g.fillStyle = INK;
    if (!this.quiet)
      for (const p of labels.placed)
        if (inside(p.box)) this.label(g, p, ox, oy, false);
    g.textAlign = "center";
    g.textBaseline = "alphabetic";
    g.font = `800 ${this.nameSize(z)}px ${DISPLAY}`;
    g.strokeStyle = SAND;
    g.lineWidth = 7;
    for (const n of labels.names) {
      const x = (n.box.x0 + n.box.x1) / 2 + ox;
      if (n.ashore) g.strokeText(n.name, x, n.box.y1 + oy);
      g.fillText(n.name, x, n.box.y1 + oy);
    }
  }

  private label(
    g: CanvasRenderingContext2D,
    p: PlacedLabel,
    ox: number,
    oy: number,
    plate: boolean,
    fill = FOAM,
  ): void {
    const { box } = p;
    const x =
      p.side === "right"
        ? box.x0 + 2
        : p.side === "left"
          ? box.x1 - 2
          : (box.x0 + box.x1) / 2;
    g.textAlign =
      p.side === "right" ? "left" : p.side === "left" ? "right" : "center";
    g.textBaseline = "middle";
    g.font = this.nameFont(p.id);
    if (plate) {
      g.fillStyle = fill;
      g.strokeStyle = INK;
      g.lineWidth = 1.5;
      g.beginPath();
      g.roundRect(
        box.x0 + ox - 4,
        box.y0 + oy - 2,
        box.x1 - box.x0 + 8,
        box.y1 - box.y0 + 4,
        4,
      );
      g.fill();
      g.stroke();
      g.fillStyle = INK;
    }
    this.lines(p.id).forEach((line, k) => {
      const y = box.y0 + 1 + 7 + k * 14 + oy;
      if (!plate) {
        g.strokeStyle = SAND;
        g.lineWidth = 3.5;
        g.strokeText(line, x + ox, y);
      }
      g.fillText(line, x + ox, y);
    });
  }

  drawOverlay(cam: Camera, s: Spotlight, color: (i: number) => string): void {
    const { o, width, height } = this;
    const z = cam.zoom;
    const ox = width / 2 - cam.x * z;
    const oy = height / 2 - cam.y * z;
    o.setTransform(this.dpr, 0, 0, this.dpr, 0, 0);
    o.clearRect(0, 0, width, height);
    const focus = s.hovered ?? s.selected;
    const held = s.selected !== null || s.matches.size > 0 || s.path !== null;
    if (held) {
      // Fog over the chart; the marks in the spotlight are drawn again above it.
      o.globalAlpha = 0.5;
      o.fillStyle = "#bfe0f6";
      o.fillRect(8, 8, width - 16, height - 16);
      o.globalAlpha = 1;
    }
    const at = (i: number): [number, number] => [
      this.nodes[i].x * z + ox,
      this.nodes[i].y * z + oy,
    ];
    const route = (
      e: GraphEdge,
      width_: number,
      line: string,
      casing: string,
      dash: number[] = [],
    ): void => {
      const [ax, ay] = at(e.s);
      const [bx, by] = at(e.t);
      const d = Math.hypot(bx - ax, by - ay);
      const ra = this.radius(e.s, z) + 1;
      const rb = this.radius(e.t, z) + 3;
      if (d < ra + rb) return;
      const ux = (bx - ax) / d;
      const uy = (by - ay) / d;
      const x1 = ax + ux * ra;
      const y1 = ay + uy * ra;
      const arrow = e.k === "shared" ? 0 : 6 + width_ * 1.4;
      const x2 = bx - ux * rb;
      const y2 = by - uy * rb;
      for (const [w, c] of [
        [width_ + 3, casing],
        [width_, line],
      ] as const) {
        o.strokeStyle = c;
        o.lineWidth = w;
        o.setLineDash(c === line ? dash : []);
        o.beginPath();
        o.moveTo(x1, y1);
        o.lineTo(x2 - ux * arrow * 0.8, y2 - uy * arrow * 0.8);
        o.stroke();
      }
      o.setLineDash([]);
      if (!arrow) return;
      o.beginPath();
      o.moveTo(x2, y2);
      o.lineTo(
        x2 - ux * arrow - uy * arrow * 0.5,
        y2 - uy * arrow + ux * arrow * 0.5,
      );
      o.lineTo(
        x2 - ux * arrow + uy * arrow * 0.5,
        y2 - uy * arrow - ux * arrow * 0.5,
      );
      o.closePath();
      o.fillStyle = line === FOAM ? INK : line;
      o.fill();
    };
    o.lineCap = "round";
    // Routes that arrive are white, routes that leave are dark.
    for (const e of s.edges)
      route(
        e,
        1.8,
        e.s === focus ? INK : FOAM,
        e.s === focus ? "rgba(255,255,255,.55)" : INK,
        e.k === "shared" ? [4, 5] : [],
      );
    if (s.path) {
      const total = s.path.edges.length;
      s.path.edges.forEach((e, i) => {
        if (s.progress * total >= i + 1 - 1e-6) route(e, 4, CORAL, INK);
      });
    }
    const lit = new Set<number>([
      ...s.matches,
      ...(focus === null ? [] : s.neighbors),
      ...(s.path?.nodes ?? []),
    ]);
    if (focus !== null) lit.add(focus);
    if (s.selected !== null) lit.add(s.selected);
    const strong = new Set<number>([
      ...(s.path?.nodes ?? []),
      ...(s.selected === null ? [] : [s.selected]),
    ]);
    o.strokeStyle = INK;
    for (const i of lit) {
      if (!this.nodes[i]?.visible) continue;
      const [x, y] = at(i);
      if (x < -40 || x > width + 40 || y < -40 || y > height + 40) continue;
      const r = Math.max(this.radius(i, z), strong.has(i) ? 7 : 3);
      o.beginPath();
      o.arc(x, y, r + (strong.has(i) ? 2 : 0), 0, Math.PI * 2);
      o.fillStyle = strong.has(i)
        ? CORAL
        : i === s.hovered
          ? SUN
          : this.marks[i].procedure
            ? DEEP
            : color(i);
      o.fill();
      o.lineWidth = strong.has(i) || i === s.hovered ? 2.5 : 1.6;
      o.stroke();
    }
    // Names in the spotlight: the current ones always, the others where there is room on the visible sheet.
    const grid = new BoxGrid();
    for (const i of lit) {
      if (!this.nodes[i]?.visible) continue;
      const r = this.radius(i, z) + 1;
      const n = this.nodes[i];
      grid.add(
        { x0: n.x * z - r, y0: n.y * z - r, x1: n.x * z + r, y1: n.y * z + r },
        i,
      );
    }
    const first = [
      ...new Set([...(s.hovered === null ? [] : [s.hovered]), ...strong]),
    ];
    const rest = held
      ? [...lit]
          .filter((i) => !first.includes(i))
          .sort(
            (a, b) =>
              Number(this.marks[a].procedure) -
                Number(this.marks[b].procedure) ||
              this.marks[b].degree - this.marks[a].degree,
          )
      : [];
    const onSheet = (i: number): boolean => {
      const [x, y] = at(i);
      return (
        this.nodes[i]?.visible && x > 0 && x < width && y > 0 && y < height
      );
    };
    const wanted = [...first, ...rest.slice(0, 90)].filter(onSheet).map((i) => {
      const q = this.request(i, z, first.includes(i));
      return { ...q, w: q.w + 10, h: q.h + 6 };
    });
    for (const p of placeLabels(wanted, grid, this.sheet(cam))) {
      const box = {
        x0: p.box.x0 + 5,
        y0: p.box.y0 + 3,
        x1: p.box.x1 - 5,
        y1: p.box.y1 - 3,
      };
      this.label(
        o,
        { ...p, box },
        ox,
        oy,
        true,
        strong.has(p.id) ? CORAL : p.id === s.hovered ? SUN : FOAM,
      );
    }
  }
}
