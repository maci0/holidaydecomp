export type Box = { x0: number; y0: number; x1: number; y1: number };

export const overlap = (a: Box, b: Box): boolean =>
  a.x0 < b.x1 && a.x1 > b.x0 && a.y0 < b.y1 && a.y1 > b.y0;

// Boxes in square buckets, so a collision test looks at the neighborhood only.
export class BoxGrid {
  private readonly buckets = new Map<string, { box: Box; owner: number }[]>();
  constructor(private readonly size = 64) {}

  private *keys(b: Box): Generator<string> {
    const s = this.size;
    for (let j = Math.floor(b.y0 / s); j <= Math.floor(b.y1 / s); j++)
      for (let i = Math.floor(b.x0 / s); i <= Math.floor(b.x1 / s); i++)
        yield `${i},${j}`;
  }

  add(box: Box, owner = -1): void {
    for (const k of this.keys(box)) {
      const list = this.buckets.get(k);
      if (list) list.push({ box, owner });
      else this.buckets.set(k, [{ box, owner }]);
    }
  }

  hits(box: Box, except = -2): boolean {
    for (const k of this.keys(box))
      for (const e of this.buckets.get(k) ?? [])
        if (e.owner !== except && overlap(e.box, box)) return true;
    return false;
  }
}

// A label of size w by h for the marker of radius r at x, y. Forced labels are placed even without room.
export type LabelRequest = {
  id: number;
  x: number;
  y: number;
  r: number;
  w: number;
  h: number;
  force?: boolean;
};
export type PlacedLabel = {
  id: number;
  box: Box;
  side: "right" | "left" | "center";
};

// Give every request, in order, the first free place around its marker. Labels never cover each other or
// another marker in `taken`; a label without room is left out. With a sheet, all of them stay inside it.
export function placeLabels(
  requests: readonly LabelRequest[],
  taken: BoxGrid,
  sheet?: Box,
): PlacedLabel[] {
  const out: PlacedLabel[] = [];
  for (const q of requests) {
    const gap = q.r + 5;
    const up = q.y - q.h / 2;
    const spots: [number, number, PlacedLabel["side"]][] = [
      [q.x + gap, up, "right"],
      [q.x - gap - q.w, up, "left"],
      [q.x - q.w / 2, q.y + gap, "center"],
      [q.x - q.w / 2, q.y - gap - q.h, "center"],
      [q.x + gap * 0.7, q.y + gap * 0.7, "right"],
      [q.x + gap * 0.7, q.y - gap * 0.7 - q.h, "right"],
      [q.x - gap * 0.7 - q.w, q.y + gap * 0.7, "left"],
      [q.x - gap * 0.7 - q.w, q.y - gap * 0.7 - q.h, "left"],
    ];
    const boxAt = ([x, y]: (typeof spots)[number]): Box => ({
      x0: x - 2,
      y0: y - 1,
      x1: x + q.w + 2,
      y1: y + q.h + 1,
    });
    const inside = (b: Box): boolean =>
      !sheet ||
      (b.x0 >= sheet.x0 &&
        b.x1 <= sheet.x1 &&
        b.y0 >= sheet.y0 &&
        b.y1 <= sheet.y1);
    const spot =
      spots.find((s) => inside(boxAt(s)) && !taken.hits(boxAt(s), q.id)) ??
      (q.force ? spots[0] : undefined);
    if (!spot) continue;
    const box = boxAt(spot);
    if (sheet && !inside(box)) {
      const dx =
        Math.max(sheet.x0 - box.x0, 0) || Math.min(sheet.x1 - box.x1, 0);
      const dy =
        Math.max(sheet.y0 - box.y0, 0) || Math.min(sheet.y1 - box.y1, 0);
      box.x0 += dx;
      box.x1 += dx;
      box.y0 += dy;
      box.y1 += dy;
    }
    taken.add(box, -1);
    out.push({ id: q.id, box, side: spot[2] });
  }
  return out;
}

// Break a title into at most `lines` lines of about `width` characters at spaces.
export function wrapTitle(title: string, width = 22, lines = 2): string[] {
  const out: string[] = [];
  let line = "";
  const words = title.split(/\s+/);
  for (let i = 0; i < words.length; i++) {
    const next = line ? `${line} ${words[i]}` : words[i];
    if (next.length <= width || !line) {
      line = next;
      continue;
    }
    if (out.length === lines - 1) {
      line = `${line.replace(/[,:;(]+$/, "")}…`;
      return [...out, line];
    }
    out.push(line);
    line = words[i];
  }
  return [...out, line];
}
