// Pan, zoom, pinch and tap on a drawing, for mouse, pen and touch.
export type Gestures = {
  pan(dx: number, dy: number): void;
  // Zoom by a factor around a point of the element.
  zoom(factor: number, x: number, y: number): void;
  // Take hold of what lies under the pointer; the returned function follows it. Null pans instead.
  grab?(x: number, y: number): ((x: number, y: number) => void) | null;
  drop?(): void;
  tap?(target: Element, x: number, y: number): void;
  hover?(x: number, y: number, inside: boolean): void;
};

const SLACK = 4;

export function attachGestures(el: HTMLElement, on: Gestures): void {
  const down = new Map<number, { x: number; y: number }>();
  let start: { x: number; y: number; target: Element } | null = null;
  let moved = false;
  let held: ((x: number, y: number) => void) | null = null;
  let spread = 0;
  const local = (ev: PointerEvent | WheelEvent): { x: number; y: number } => {
    const r = el.getBoundingClientRect();
    return { x: ev.clientX - r.left, y: ev.clientY - r.top };
  };

  el.addEventListener(
    "wheel",
    (ev) => {
      ev.preventDefault();
      const lines = ev.deltaMode === 1 ? 33 : ev.deltaMode === 2 ? 400 : 1;
      const delta = Math.min(
        Math.max(ev.deltaY * lines * (ev.ctrlKey ? 4 : 1), -240),
        240,
      );
      const p = local(ev);
      on.zoom(Math.exp(-delta * 0.0014), p.x, p.y);
    },
    { passive: false },
  );
  el.addEventListener("pointerdown", (ev) => {
    const p = local(ev);
    down.set(ev.pointerId, p);
    if (down.size === 1) {
      start = { ...p, target: ev.target as Element };
      moved = false;
      held = null;
      return;
    }
    // A second finger turns the drag into a pinch.
    held = null;
    moved = true;
    const [a, b] = [...down.values()];
    spread = Math.hypot(a.x - b.x, a.y - b.y);
  });
  el.addEventListener("pointermove", (ev) => {
    const last = down.get(ev.pointerId);
    const p = local(ev);
    if (!last) {
      if (ev.pointerType !== "touch") on.hover?.(p.x, p.y, true);
      return;
    }
    if (down.size > 1) {
      const other = [...down].find(([id]) => id !== ev.pointerId)?.[1];
      down.set(ev.pointerId, p);
      if (!other) return;
      const now = Math.hypot(p.x - other.x, p.y - other.y);
      on.pan((p.x - last.x) / 2, (p.y - last.y) / 2);
      if (spread > 0 && now > 0)
        on.zoom(now / spread, (p.x + other.x) / 2, (p.y + other.y) / 2);
      spread = now;
      return;
    }
    if (!moved) {
      if (!start || Math.hypot(p.x - start.x, p.y - start.y) < SLACK) return;
      moved = true;
      el.setPointerCapture(ev.pointerId);
      el.classList.add("drag");
      held = on.grab?.(start.x, start.y) ?? null;
    }
    down.set(ev.pointerId, p);
    if (held) held(p.x, p.y);
    else on.pan(p.x - last.x, p.y - last.y);
  });
  const release = (ev: PointerEvent): void => {
    if (!down.delete(ev.pointerId) || down.size) return;
    el.classList.remove("drag");
    if (held) on.drop?.();
    else if (!moved && start && ev.type === "pointerup")
      on.tap?.(start.target, start.x, start.y);
    held = null;
    start = null;
  };
  el.addEventListener("pointerup", release);
  el.addEventListener("pointercancel", release);
  el.addEventListener("pointerleave", (ev) => {
    if (!down.size) on.hover?.(local(ev).x, local(ev).y, false);
  });
}
