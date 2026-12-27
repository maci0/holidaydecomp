import { mermaidOf } from "../mermaid";
import type { Curiosity, Machine, State, Transition } from "../schema";
import { Sim, type Step } from "../sim";
import {
  type Child,
  art,
  count,
  h,
  reducedMotion,
  refill,
  tablist,
  toast,
} from "./dom";
import { attachGestures } from "./gestures";
import { BOAT } from "./landmarks";
import { KIND_NAMES, LEVELS, REPO, displayName, groupInfo } from "./names";
import type { Entry } from "./search";

export type MachineContext = {
  main: HTMLElement;
  entry: Entry;
  machine: Machine;
  svgText: string;
  curiosities: Curiosity[];
  byId: ReadonlyMap<string, Entry>;
  childrenOf: (id: string) => Entry[];
  // The most specific machine that describes a procedure.
  fnMachine: ReadonlyMap<string, string>;
  assetRoot: string;
  query: URLSearchParams;
  shareUrl: (hash: string) => string;
};

type View = { x: number; y: number; w: number; h: number };
type Tab = "sim" | "details" | "table";
type Snap = {
  state: string;
  env: Record<string, number>;
  visited: string[];
  log: number;
};
type LogItem = { step?: Step; note?: string; n: number };

// Heights in pixels of what lies over the canvas: the legend at the top, the route so far and the zoom buttons at the foot.
const HEAD = 48;
const CHROME = 64;

// Transition sources read "BASENAME.PAS:123"; resolve the unit's source directory.
function srcLink(src: string): HTMLElement {
  const m = /^([A-Za-z0-9_]+\.(?:PAS|DPR|INC)):(\d+)$/i.exec(src);
  if (!m) return h("code", {}, src);
  const upper = m[1].toUpperCase();
  let dir = "src/main/";
  if (upper === "SPANDATA.PAS") dir = "src/win32/";
  else if (upper.startsWith("LAN") && upper.endsWith(".PAS")) dir = "src/plus/lan/";
  else if (upper === "ACHIEVE.PAS" || upper === "ACHSTORE.PAS") dir = "src/plus/achievements/";
  else if (/^(?:FRAMES|MAPRENDER|PERFVIEW|PLUSKEYS|PLUSTEXT|PLUSVIEW)\.PAS$/.test(upper)) dir = "src/plus/";
  return h(
    "a",
    {
      href: `${REPO}${dir}${m[1]}#L${m[2]}`,
      rel: "noopener",
      title: "Open this line on GitHub",
    },
    h("code", {}, src),
  );
}

// A note in brackets at the end of a title is set smaller.
function heading(title: string): HTMLElement {
  const m = /^(.+?) \((.+)\)$/.exec(title);
  return m ? h("h1", {}, m[1], " ", h("small", {}, m[2])) : h("h1", {}, title);
}

export function renderMachineView(ctx: MachineContext): () => void {
  const { main, entry, machine: m, byId, childrenOf, assetRoot, query } = ctx;
  const sim = new Sim(m);
  const stateById = new Map(m.states.map((s) => [s.id, s]));
  const label = (sid: string): string =>
    sid === "*" ? "any state" : (stateById.get(sid)?.label ?? sid);
  const eventLabel = (eid: string | undefined): string =>
    eid ? (m.events.find((e) => e.id === eid)?.label ?? eid) : "automatic";
  const fnLinks = (names: string[]): Child[] =>
    names.flatMap((n, i) => {
      const target = ctx.fnMachine.get(n);
      const el =
        target && target !== m.id
          ? h("a", { href: `#/m/${target}`, title: byId.get(target)?.title }, n)
          : n;
      return i ? [", ", el] : [el];
    });

  // ---------- state ----------
  const startState = query.get("s");
  if (startState && stateById.has(startState)) sim.state = startState;
  for (const pair of (query.get("v") ?? "").split(",")) {
    const [name, value] = pair.split(":");
    if (name in sim.env && /^-?\d+$/.test(value ?? ""))
      sim.env[name] = Number(value) | 0;
  }
  let visited = new Set<string>([sim.state]);
  let history: Snap[] = [];
  let log: LogItem[] = [];
  let counter = 0;
  let lastTaken = -1;
  let selState: string | null = null;
  let selEdge: number | null = null;
  let timer: number | undefined;
  let changed = new Set<string>();
  let tab: Tab = "sim";

  // ---------- diagram ----------
  const doc = new DOMParser().parseFromString(ctx.svgText, "image/svg+xml");
  const svg = document.importNode(
    doc.documentElement,
    true,
  ) as unknown as SVGSVGElement;
  for (const a of ["width", "height", "aria-labelledby"])
    svg.removeAttribute(a);
  svg.setAttribute("role", "group");
  svg.setAttribute(
    "aria-label",
    "Diagram. Arrow keys move between states, Enter shows one.",
  );
  svg.querySelector("title")?.remove();
  const bodyG = svg.querySelector(".fa-body") as SVGGElement;
  const shift = bodyG.transform.baseVal.consolidate()?.matrix;
  const offset = { x: shift?.e ?? 0, y: shift?.f ?? 0 };
  const boat = art(
    `<svg xmlns="http://www.w3.org/2000/svg"><g class="boat" aria-hidden="true">${BOAT}</g></svg>`,
  ).firstElementChild as SVGGElement;
  bodyG.append(boat);
  const box = (svg.getAttribute("data-body") ?? "0 0 100 100")
    .split(" ")
    .map(Number);
  // The boat needs room above the first state.
  const home: View = { x: box[0], y: box[1] - 14, w: box[2], h: box[3] + 14 };
  let view: View = { ...home };
  const canvas = h("div", { class: "canvas" });
  canvas.append(svg as unknown as Node);
  const stateEls = new Map<string, SVGGElement>();
  for (const g of svg.querySelectorAll<SVGGElement>(".fa-state"))
    stateEls.set(g.dataset.id as string, g);
  const edgeEls = [...svg.querySelectorAll<SVGGElement>(".fa-edge[data-i]")];
  const routeEls = [
    ...svg.querySelectorAll<SVGGElement>(".fa-route[data-r]"),
  ].map((el) => ({ el, members: (el.dataset.r ?? "").split(" ").map(Number) }));

  let glide = 0;
  const applyView = (): void =>
    svg.setAttribute("viewBox", `${view.x} ${view.y} ${view.w} ${view.h}`);
  const moveView = (to: View, ms = 260): void => {
    cancelAnimationFrame(glide);
    const from = { ...view };
    if (ms === 0 || reducedMotion()) {
      view = to;
      applyView();
      return;
    }
    const start = performance.now();
    const step = (now: number): void => {
      const t = Math.min(Math.max((now - start) / ms, 0), 1);
      const k = 1 - (1 - t) ** 3;
      view = {
        x: from.x + (to.x - from.x) * k,
        y: from.y + (to.y - from.y) * k,
        w: from.w + (to.w - from.w) * k,
        h: from.h + (to.h - from.h) * k,
      };
      applyView();
      if (t < 1) glide = requestAnimationFrame(step);
    };
    glide = requestAnimationFrame(step);
  };
  const wholeView = (): View => {
    const r = canvas.getBoundingClientRect();
    const usable = Math.max(r.height - CHROME - HEAD, 1);
    const ar = r.width / usable;
    // Do not blow small machines up past 1.5x.
    const w = Math.max(home.w, home.h * ar, r.width / 1.5);
    const hh = w / ar;
    return {
      x: home.x - (w - home.w) / 2,
      y: home.y - (hh - home.h) / 2 - (HEAD * hh) / usable,
      w,
      h: (hh * r.height) / usable,
    };
  };
  const boxOf = (rect: SVGGraphicsElement): DOMRect => {
    const b = rect.getBBox();
    return new DOMRect(b.x + offset.x, b.y + offset.y, b.width, b.height);
  };
  const stateBox = (sid: string): DOMRect | null => {
    const rect = stateEls.get(sid)?.querySelector("rect");
    return rect ? boxOf(rect) : null;
  };
  // The current state with the plates of its open routes, then the states they lead to: the nearest first, as many
  // as fit into the given room.
  const stage = (w: number, hh: number): DOMRect | null => {
    const state = stateBox(sim.state);
    if (!state) return null;
    const open = edgeEls.filter((g) => g.classList.contains("is-enabled"));
    const far = (b: DOMRect): number =>
      Math.hypot(
        b.x + b.width / 2 - state.x - state.width / 2,
        b.y + b.height / 2 - state.y - state.height / 2,
      );
    const near = (boxes: (DOMRect | null)[]): DOMRect[] =>
      boxes.filter((b) => b !== null).sort((x, y) => far(x) - far(y));
    const plates = open.map((g) => {
      const rect = g.querySelector("rect");
      return rect && boxOf(rect);
    });
    const next = open.map((g) =>
      stateBox(m.transitions[Number(g.dataset.i)].to),
    );
    // The boat lies on top of the state.
    let all = new DOMRect(
      state.x,
      state.y - 34,
      state.width,
      state.height + 34,
    );
    for (const b of [...near(plates), ...near(next)]) {
      const x = Math.min(all.x, b.x);
      const y = Math.min(all.y, b.y);
      const grown = new DOMRect(
        x,
        y,
        Math.max(all.right, b.right) - x,
        Math.max(all.bottom, b.bottom) - y,
      );
      if (grown.width <= w && grown.height <= hh) all = grown;
    }
    return all;
  };
  // Where a view of the given size may start so that it does not leave the diagram.
  const keep = (
    center: number,
    size: number,
    start: number,
    total: number,
  ): number =>
    size >= total
      ? start - (size - total) / 2
      : Math.min(Math.max(center - size / 2, start), start + total - size);
  const within = (cx: number, cy: number, w: number, hh: number): View => {
    const scale = hh / Math.max(canvas.clientHeight, 1);
    return {
      x: keep(cx, w, home.x, home.w),
      y: keep(cy, hh, home.y - HEAD * scale, home.h + (HEAD + CHROME) * scale),
      w,
      h: hh,
    };
  };
  // Free of the legend above, the buttons below and a margin, in pixels.
  const room = (): { w: number; h: number } => {
    const r = canvas.getBoundingClientRect();
    return {
      w: Math.max(r.width - 32, 1),
      h: Math.max(r.height - HEAD - CHROME - 8, 1),
    };
  };
  const show = (box: DOMRect, scale: number, ms?: number): void => {
    const r = canvas.getBoundingClientRect();
    moveView(
      within(
        box.x + box.width / 2,
        box.y + box.height / 2 + ((CHROME - HEAD) / 2) * scale,
        r.width * scale,
        r.height * scale,
      ),
      ms,
    );
  };
  // First view: the whole diagram if its text stays readable, else the current state and what can happen next.
  const initialView = (): void => {
    const whole = wholeView();
    const { w, h: hh } = room();
    const box = stage(w / 0.6, hh / 0.6);
    if (canvas.clientWidth / whole.w >= 0.62 || !box) {
      moveView(whole, 0);
      return;
    }
    show(box, Math.max(1 / 0.85, box.width / w, box.height / hh), 0);
  };
  const zoom = (f: number, cx = 0.5, cy = 0.5): View => {
    const w = Math.min(Math.max(view.w * f, 120), Math.max(home.w, home.h) * 6);
    const k = w / view.w;
    return {
      x: view.x + view.w * cx * (1 - k),
      y: view.y + view.h * cy * (1 - k),
      w,
      h: view.h * k,
    };
  };
  const centerOn = (sid: string): void => {
    const s = stateBox(sid);
    if (!s) return;
    const c = canvas.getBoundingClientRect();
    const scale = view.w / Math.max(c.width, 1);
    const pad = 24 * scale;
    const out =
      s.x < view.x + pad ||
      s.x + s.width > view.x + view.w - pad ||
      s.y - 40 < view.y + pad ||
      s.y + s.height > view.y + view.h - pad - CHROME * scale;
    if (!out) return;
    // A state wider than the view is shown from end to end.
    const k = Math.max(1, (s.width + pad * 2) / view.w);
    moveView(
      within(s.x + s.width / 2, s.y + s.height / 2, view.w * k, view.h * k),
    );
  };

  // After a step: move only if the state or an event that fits beside it is out of sight.
  const follow = (): void => {
    const scale = view.w / Math.max(canvas.clientWidth, 1);
    const { w, h: hh } = room();
    const box = stage(w * scale, hh * scale);
    if (!box) return;
    const seen =
      box.x >= view.x &&
      box.right <= view.x + view.w &&
      box.y >= view.y + HEAD * scale * 0.5 &&
      box.bottom <= view.y + view.h - CHROME * scale;
    // A state wider than the view is shown from end to end.
    if (!seen) show(box, Math.max(scale, box.width / w));
  };

  attachGestures(canvas, {
    pan(dx, dy) {
      cancelAnimationFrame(glide);
      const r = canvas.getBoundingClientRect();
      view = {
        ...view,
        x: view.x - (dx * view.w) / r.width,
        y: view.y - (dy * view.h) / r.height,
      };
      applyView();
    },
    zoom(factor, x, y) {
      cancelAnimationFrame(glide);
      const r = canvas.getBoundingClientRect();
      view = zoom(1 / factor, x / r.width, y / r.height);
      applyView();
    },
    tap(target) {
      if (target.closest(".chrome")) return;
      const ed = target.closest<SVGGElement>(".fa-edge[data-i]");
      const route = target.closest<SVGGElement>(".fa-route[data-r]");
      const st = target.closest<SVGGElement>(".fa-state");
      if (ed) select(null, Number(ed.dataset.i));
      else if (st) select(st.dataset.id as string, null);
      else if (route) {
        const members = (route.dataset.r ?? "").split(" ").map(Number);
        select(
          null,
          members.find((i) => sim.enabled(m.transitions[i].event) === i) ??
            members[0],
        );
      } else if (selState !== null || selEdge !== null) select(null, null);
    },
  });
  canvas.addEventListener("dblclick", (ev) => {
    const child = (ev.target as Element).closest<SVGGElement>(".fa-state")
      ?.dataset.child;
    if (child && byId.has(child)) location.hash = `#/m/${child}`;
  });

  // One state takes part in the tab order; arrows move to the nearest state in that direction.
  const focusState = (sid: string): void => {
    for (const [id, g] of stateEls)
      g.setAttribute("tabindex", id === sid ? "0" : "-1");
    stateEls.get(sid)?.focus({ preventScroll: true });
    centerOn(sid);
  };
  for (const [sid, g] of stateEls) {
    // The name repeats every line drawn in the box: the state, then its own checks.
    const drawn = [...g.querySelectorAll("text")]
      .map((t) => t.textContent?.replace(/\s+/g, " ").trim())
      .filter(Boolean)
      .join(" ");
    g.setAttribute("role", "button");
    g.setAttribute("aria-label", `State ${drawn || label(sid)}`);
    g.addEventListener("keydown", (ev) => {
      if (ev.key === "Enter" || ev.key === " ") {
        ev.preventDefault();
        select(sid, null);
        return;
      }
      const dir = (
        {
          ArrowRight: [1, 0],
          ArrowLeft: [-1, 0],
          ArrowDown: [0, 1],
          ArrowUp: [0, -1],
        } as Record<string, [number, number]>
      )[ev.key];
      const from = stateBox(sid);
      if (!dir || !from) return;
      ev.preventDefault();
      let best: string | null = null;
      let bestCost = Infinity;
      for (const other of stateEls.keys()) {
        const b = stateBox(other);
        if (other === sid || !b) continue;
        const dx = b.x + b.width / 2 - from.x - from.width / 2;
        const dy = b.y + b.height / 2 - from.y - from.height / 2;
        const ahead = dx * dir[0] + dy * dir[1];
        const aside = Math.abs(dx * dir[1]) + Math.abs(dy * dir[0]);
        if (ahead <= 4) continue;
        if (ahead + aside * 2 < bestCost) {
          bestCost = ahead + aside * 2;
          best = other;
        }
      }
      if (best) focusState(best);
    });
  }

  // ---------- the boat ----------
  let voyage = 0;
  const berth = (sid: string): { x: number; y: number } | null => {
    const b = stateBox(sid);
    return b && { x: b.x - offset.x + b.width / 2, y: b.y - offset.y + 1 };
  };
  const putBoat = (x: number, y: number, flip = false): void =>
    boat.setAttribute(
      "transform",
      `translate(${x.toFixed(1)},${y.toFixed(1)})${flip ? " scale(-1,1)" : ""}`,
    );
  const moor = (): void => {
    cancelAnimationFrame(voyage);
    const at = berth(sim.state);
    if (at) putBoat(at.x, at.y);
  };
  // Sail along the routes of the steps just taken and moor at the current state.
  const sail = (steps: readonly Step[]): void => {
    cancelAnimationFrame(voyage);
    const legs = steps.flatMap((s) => {
      const line = routeEls
        .find((r) => r.members.includes(s.index))
        ?.el.querySelector<SVGPathElement>(".fa-line");
      return line ? [{ line, length: line.getTotalLength() }] : [];
    });
    const to = berth(sim.state);
    if (!to || reducedMotion()) {
      moor();
      return;
    }
    const start = performance.now();
    if (!legs.length) {
      // The machine stays where it is: one small swell.
      const bob = (now: number): void => {
        const t = Math.min(Math.max((now - start) / 260, 0), 1);
        putBoat(to.x, to.y - Math.sin(t * Math.PI) * 9);
        if (t < 1) voyage = requestAnimationFrame(bob);
      };
      voyage = requestAnimationFrame(bob);
      return;
    }
    const total = legs.reduce((a, l) => a + l.length, 0);
    const ms = Math.min(Math.max(total * 1.1, 320), 640);
    let lastX = NaN;
    let flip = false;
    const step = (now: number): void => {
      const t = Math.min(Math.max((now - start) / ms, 0), 1);
      let at = (t < 0.5 ? 2 * t * t : 1 - (2 - 2 * t) ** 2 / 2) * total;
      if (t >= 1) {
        putBoat(to.x, to.y);
        return;
      }
      for (const l of legs) {
        if (at > l.length) {
          at -= l.length;
          continue;
        }
        const p = l.line.getPointAtLength(at);
        if (Math.abs(p.x - lastX) > 0.6) flip = p.x < lastX;
        lastX = p.x;
        putBoat(p.x, p.y + 4, flip);
        break;
      }
      voyage = requestAnimationFrame(step);
    };
    voyage = requestAnimationFrame(step);
  };

  // ---------- simulator ----------
  const snap = (): Snap => ({
    state: sim.state,
    env: { ...sim.env },
    visited: [...visited],
    log: log.length,
  });
  const stop = (): void => {
    if (timer !== undefined) clearInterval(timer);
    timer = undefined;
  };
  const record = (before: Record<string, number>): void => {
    changed = new Set(
      Object.keys(sim.env).filter((k) => sim.env[k] !== before[k]),
    );
  };
  const fire = (event: string | undefined): boolean => {
    const before = { ...sim.env };
    const s = snap();
    const res = sim.fire(event);
    if (res.steps.length) history.push(s);
    for (const st of res.steps) {
      log.unshift({ step: st, n: ++counter });
      visited.add(st.to);
      lastTaken = st.index;
    }
    if (res.error) log.unshift({ note: res.error, n: ++counter });
    record(before);
    selState = null;
    selEdge = null;
    update();
    sail(res.steps);
    follow();
    return res.steps.length > 0;
  };
  // Go back to the moment before step k of the route so far.
  const rewind = (k: number): void => {
    const s = history[k];
    if (!s) return;
    stop();
    history = history.slice(0, k);
    const before = { ...sim.env };
    sim.state = s.state;
    sim.env = { ...s.env };
    visited = new Set(s.visited);
    log = log.slice(log.length - s.log);
    lastTaken = -1;
    record(before);
    update();
    moor();
    follow();
  };
  const reset = (): void => {
    stop();
    sim.reset();
    visited = new Set([sim.state]);
    history = [];
    log = [];
    counter = 0;
    lastTaken = -1;
    changed = new Set();
    selState = null;
    selEdge = null;
    update();
    moor();
    follow();
  };
  const jump = (sid: string): void => {
    stop();
    history.push(snap());
    sim.state = sid;
    visited.add(sid);
    lastTaken = -1;
    selState = null;
    log.unshift({ note: `Moved to ${label(sid)} by hand`, n: ++counter });
    update();
    moor();
  };
  const run = (): void => {
    if (timer !== undefined) {
      stop();
      update();
      return;
    }
    const tick = (): void => {
      const next =
        sim.enabled(undefined) >= 0
          ? undefined
          : sim.availableEvents().find((e) => e.enabled)?.id;
      if (
        (next === undefined && sim.enabled(undefined) < 0) ||
        !fire(next) ||
        counter > 400
      ) {
        stop();
        update();
      }
    };
    timer = window.setInterval(tick, 800);
    tick();
    update();
  };
  const share = (): void => {
    const vars = m.variables
      .filter((v) => sim.env[v.name] !== v.init)
      .map((v) => `${v.name}:${sim.env[v.name]}`);
    const qs = new URLSearchParams({
      s: sim.state,
      ...(vars.length ? { v: vars.join(",") } : {}),
    });
    const url = ctx.shareUrl(`#/m/${m.id}?${qs}`);
    const copied = navigator.clipboard?.writeText(url);
    if (!copied) {
      toast(url);
      return;
    }
    copied.then(
      () => toast("Link to this moment copied"),
      () => toast(url),
    );
  };
  const select = (sid: string | null, edge: number | null): void => {
    selState = sid;
    selEdge = edge;
    if (sid || edge !== null) tab = "sim";
    update();
    if (sid || edge !== null)
      pane.querySelector(".sel")?.scrollIntoView({ block: "nearest" });
  };

  // ---------- panel ----------
  const pane = h("div", {
    class: "pane",
    role: "tabpanel",
    id: "machine-pane",
    tabindex: "-1",
  });
  const tabs = tablist<Tab>(
    "Machine panel",
    [
      ["sim", "Run"],
      ["details", "Details"],
      ["table", "Transitions"],
    ],
    "machine-pane",
    (t) => {
      if (tab === t) return;
      tab = t;
      update();
      pane.scrollTop = 0;
    },
  );
  const live = h("p", { class: "sr", role: "status" });
  const deed = (
    name: string,
    text: string,
    onclick: () => void,
    disabled = false,
    cls = "btn",
  ): HTMLElement =>
    h(
      "button",
      { class: cls, type: "button", "data-key": name, onclick, disabled },
      text,
    );

  const transitionCard = (t: Transition, i: number): HTMLElement => {
    const canFire = sim.enabled(t.event) === i;
    const row = (name: string, ...value: Child[]): Child[] => [
      h("dt", {}, name),
      h("dd", {}, ...value),
    ];
    return h(
      "div",
      { class: "sel" },
      h(
        "h3",
        {},
        t.from === t.to
          ? `Stays in ${label(t.from)}`
          : `${label(t.from)} to ${label(t.to)}`,
      ),
      t.doc ? h("p", {}, t.doc) : null,
      h(
        "dl",
        { class: "kv" },
        ...row("Event", eventLabel(t.event)),
        ...(t.guard ? row("Only if", h("code", {}, t.guard)) : []),
        ...(t.actions?.length
          ? row("Sets", h("code", {}, t.actions.join("; ")))
          : []),
        ...(t.calls?.length
          ? row("Calls", h("code", {}, ...fnLinks(t.calls)))
          : []),
        ...(t.returns ? row("Returns", h("code", {}, t.returns)) : []),
        ...(t.src ? row("Source", srcLink(t.src)) : []),
      ),
      h(
        "div",
        { class: "controls" },
        deed(
          "take",
          canFire ? "Take this route" : "Not open now",
          () => fire(t.event),
          !canFire,
          "btn solid",
        ),
        deed("unselect", "Close", () => select(null, null)),
      ),
    );
  };

  // Shortest transition path between two states, ignoring guards.
  const pathTo = (target: string): number[] | null => {
    if (target === sim.state) return [];
    const prev = new Map<string, { from: string; i: number }>();
    const queue = [sim.state];
    const seen = new Set(queue);
    while (queue.length) {
      const cur = queue.shift() as string;
      if (stateById.get(cur)?.kind === "final") continue;
      for (let i = 0; i < m.transitions.length; i++) {
        const t = m.transitions[i];
        if (
          t.to === "*" ||
          (t.from !== cur && t.from !== "*") ||
          seen.has(t.to)
        )
          continue;
        seen.add(t.to);
        prev.set(t.to, { from: cur, i });
        if (t.to === target) {
          const out: number[] = [];
          for (
            let at = target;
            at !== sim.state;
            at = (prev.get(at) as { from: string }).from
          )
            out.unshift((prev.get(at) as { i: number }).i);
          return out;
        }
        queue.push(t.to);
      }
    }
    return null;
  };

  const stateCard = (s: State): HTMLElement => {
    const path = pathTo(s.id);
    const into = m.transitions.filter(
      (t) => t.to === s.id && t.from !== s.id,
    ).length;
    const outOf = m.transitions.filter(
      (t) => t.from === s.id && t.to !== s.id,
    ).length;
    return h(
      "div",
      { class: "sel" },
      h("h3", {}, s.label),
      s.doc ? h("p", {}, s.doc) : null,
      h(
        "dl",
        { class: "kv" },
        ...(s.value !== undefined
          ? [h("dt", {}, "Value"), h("dd", {}, h("code", {}, s.value))]
          : []),
        ...(s.entry?.length
          ? [
              h("dt", {}, "On entry"),
              h("dd", {}, h("code", {}, s.entry.join("; "))),
            ]
          : []),
        h("dt", {}, "Routes"),
        h("dd", {}, `${into} in, ${outOf} out`),
        h("dt", {}, "From here"),
        path === null
          ? h("dd", {}, "no route from the current state")
          : path.length
            ? h(
                "dd",
                {},
                `${count(path.length, "step")}, conditions not checked:`,
                h(
                  "ol",
                  { class: "path" },
                  ...path.map((i) =>
                    h(
                      "li",
                      {},
                      `${eventLabel(m.transitions[i].event)}, to ${label(m.transitions[i].to)}`,
                    ),
                  ),
                ),
              )
            : h("dd", {}, "this is the current state"),
      ),
      h(
        "div",
        { class: "controls" },
        deed(
          "jump",
          "Go straight there",
          () => jump(s.id),
          sim.state === s.id,
          "btn solid",
        ),
        s.machine && byId.has(s.machine)
          ? h(
              "a",
              { class: "btn", href: `#/m/${s.machine}` },
              "Open sub-machine",
            )
          : null,
        deed("unselect", "Close", () => select(null, null)),
      ),
    );
  };

  const varEditor = (name: string): HTMLElement => {
    const v = m.variables.find(
      (x) => x.name === name,
    ) as Machine["variables"][number];
    const set = (n: number): void => {
      if (!Number.isFinite(n)) return;
      const before = { ...sim.env };
      sim.env[name] = n | 0;
      record(before);
      update();
    };
    const id = `v-${name}`;
    const common = {
      id,
      "data-key": id,
      "aria-describedby": v.doc ? `${id}-doc` : undefined,
    };
    let input: HTMLElement;
    if (v.type === "bool") {
      input = h("input", {
        ...common,
        type: "checkbox",
        class: "switch",
        onchange: (e) => set((e.target as HTMLInputElement).checked ? 1 : 0),
      });
      (input as HTMLInputElement).checked = sim.env[name] !== 0;
    } else if (v.values) {
      const keys = Object.keys(v.values);
      if (!keys.includes(String(sim.env[name])))
        keys.push(String(sim.env[name]));
      input = h(
        "select",
        {
          ...common,
          class: "field",
          onchange: (e) => set(Number((e.target as HTMLSelectElement).value)),
        },
        ...keys.map((k) =>
          h(
            "option",
            { value: k, selected: Number(k) === sim.env[name] },
            `${k}  ${v.values?.[k] ?? ""}`,
          ),
        ),
      );
    } else {
      input = h("input", {
        ...common,
        class: "field",
        type: "number",
        value: sim.env[name],
        min: v.min,
        max: v.max,
        step: 1,
        onchange: (e) => set(Number((e.target as HTMLInputElement).value)),
      });
    }
    return h(
      "div",
      {
        class: `var${v.values ? " wide" : ""}${changed.has(name) ? " flash" : ""}`,
      },
      h("label", { for: id, title: name }, name),
      input,
      v.doc ? h("small", { id: `${id}-doc` }, v.doc) : null,
    );
  };

  const eventButtons = (): HTMLElement[] => {
    const out: HTMLElement[] = [];
    const auto = sim.enabled(undefined);
    const button = (
      key: string,
      name: string,
      i: number,
      act: () => void,
      title?: string,
    ): void => {
      const t = m.transitions[i];
      out.push(
        h(
          "button",
          {
            class: "event",
            type: "button",
            "data-key": key,
            onclick: act,
            title,
          },
          h(
            "kbd",
            { "aria-hidden": "true" },
            out.length < 9 ? String(out.length + 1) : "",
          ),
          h("b", {}, name),
          h(
            "span",
            { class: "to" },
            t.to === t.from || t.to === "*"
              ? "stays here"
              : `to ${label(t.to)}`,
          ),
          t.doc ? h("small", {}, t.doc) : null,
          t.guard ? h("code", {}, t.guard) : null,
        ),
      );
    };
    if (auto >= 0)
      button(
        "ev-auto",
        "Continue",
        auto,
        () => fire(undefined),
        "This step needs no event",
      );
    const events = sim.availableEvents();
    for (const ev of events.filter((e) => e.enabled)) {
      const def = m.events.find((e) => e.id === ev.id);
      button(
        `ev-${ev.id}`,
        def?.label ?? ev.id,
        sim.enabled(ev.id),
        () => fire(ev.id),
        def?.doc,
      );
    }
    for (const ev of events.filter((e) => !e.enabled)) {
      const guards = m.transitions
        .filter(
          (t) => t.event === ev.id && (t.from === sim.state || t.from === "*"),
        )
        .map((t) => t.guard ?? "true");
      out.push(
        h(
          "button",
          { class: "event", type: "button", disabled: true },
          h("b", {}, eventLabel(ev.id)),
          h("span", { class: "to" }, "blocked"),
          h("small", {}, "Opens when "),
          h("code", {}, guards.join("  or  ")),
        ),
      );
    }
    return out;
  };

  const simPane = (): Child[] => {
    const cur = stateById.get(sim.state) as State;
    const events = sim.availableEvents();
    const out: Child[] = [];
    out.push(
      h(
        "div",
        { class: "now" },
        h(
          "p",
          { class: "what" },
          cur.kind === "final"
            ? "The machine has ended in"
            : "The machine is in",
        ),
        h("h2", {}, cur.label),
        cur.doc ? h("p", {}, cur.doc) : null,
        cur.value !== undefined
          ? h("p", {}, "Value ", h("code", {}, cur.value))
          : null,
        h(
          "div",
          { class: "controls" },
          deed(
            "run",
            timer === undefined ? "Play" : "Pause",
            run,
            !events.some((e) => e.enabled) &&
              sim.enabled(undefined) < 0 &&
              timer === undefined,
            "btn solid",
          ),
          deed(
            "undo",
            "Step back",
            () => rewind(history.length - 1),
            !history.length,
          ),
          deed("reset", "Start again", reset, !log.length && !history.length),
          deed("share", "Copy link", share),
          cur.machine && byId.has(cur.machine)
            ? h(
                "a",
                { class: "btn", href: `#/m/${cur.machine}` },
                "Open sub-machine",
              )
            : null,
        ),
      ),
    );
    const picked = selState ? stateById.get(selState) : undefined;
    if (picked) out.push(stateCard(picked));
    if (selEdge !== null && m.transitions[selEdge])
      out.push(transitionCard(m.transitions[selEdge], selEdge));

    const buttons = eventButtons();
    out.push(
      h(
        "section",
        {},
        h(
          "h3",
          {},
          "What can happen now",
          h("span", { class: "keyhint" }, buttons.length ? "keys 1 to 9" : ""),
        ),
        buttons.length
          ? h("div", { class: "events" }, ...buttons)
          : h(
              "p",
              { class: "empty" },
              cur.kind === "final"
                ? "This is an end state. Step back, start again, or click another state."
                : "No event leaves this state. Step back, start again, or click another state.",
            ),
      ),
    );

    if (m.variables.length) {
      const box_ = h("div", { class: "vars" });
      for (const [role, name] of [
        ["input", "Set from outside"],
        ["internal", "Kept by the machine"],
        ["output", "Results"],
      ] as const) {
        const vs = m.variables.filter((v) => v.role === role);
        if (vs.length)
          box_.append(h("h4", {}, name), ...vs.map((v) => varEditor(v.name)));
      }
      out.push(
        h(
          "section",
          {},
          h(
            "h3",
            {},
            "Values",
            h("span", {}, "change them to open other routes"),
          ),
          box_,
        ),
      );
    }

    const list = h("ol", { class: "log" });
    for (const item of log.slice(0, 200)) {
      if (!item.step) {
        list.append(h("li", { class: "note" }, item.note ?? ""));
        continue;
      }
      const st = item.step;
      const t = st.transition;
      list.append(
        h(
          "li",
          {},
          h(
            "small",
            {},
            `${item.n}. ${st.auto ? "automatic" : eventLabel(t.event)}`,
          ),
          h(
            "button",
            {
              type: "button",
              "data-key": `log-${item.n}`,
              title: "Show this transition",
              onclick: () => select(null, st.index),
            },
            st.from === st.to
              ? `Stayed in ${label(st.to)}`
              : `${label(st.from)} to ${label(st.to)}`,
          ),
          t.doc ? h("p", {}, t.doc) : null,
          t.actions?.length ? h("code", {}, t.actions.join("; ")) : null,
          t.calls?.length ? h("code", {}, "calls ", ...fnLinks(t.calls)) : null,
          t.returns ? h("code", {}, `returns ${t.returns}`) : null,
        ),
      );
    }
    if (log.length)
      out.push(
        h(
          "section",
          {},
          h(
            "h3",
            {},
            "Log",
            h("span", {}, count(log.length, "entry", "entries")),
          ),
          list,
        ),
      );
    return out;
  };

  const machineRows = (list: Entry[]): HTMLElement =>
    h(
      "div",
      { class: "g-links" },
      ...list.map((e) =>
        h(
          "a",
          { class: "g-link", href: `#/m/${e.id}` },
          h("i", {
            class: "k-machine",
            style: `background:${groupInfo(e.subsystem).color}`,
          }),
          h("span", {}, e.title),
          h("small", {}, count(e.states, "state")),
        ),
      ),
    );
  const detailsPane = (): Child[] => {
    const parent = m.parent ? byId.get(m.parent) : undefined;
    const ch = childrenOf(m.id);
    const row = (name: string, ...value: Child[]): Child[] => [
      h("dt", {}, name),
      h("dd", {}, ...value),
    ];
    return [
      h("p", { class: "pane-lede" }, m.summary),
      h(
        "dl",
        { class: "kv" },
        ...row("Kind", KIND_NAMES[m.kind] ?? m.kind),
        ...row("Level", `${m.level}, ${LEVELS[m.level].toLowerCase()}`),
        ...row(
          "Group",
          h("a", { href: `#/s/${m.subsystem}` }, displayName(m.subsystem)),
        ),
        ...(m.stateVar ? row("State variable", h("code", {}, m.stateVar)) : []),
        ...(parent
          ? row("Part of", h("a", { href: `#/m/${parent.id}` }, parent.title))
          : []),
        ...row(
          "On GitHub",
          h(
            "a",
            {
              href: `${REPO}docs/statemachines/machines/${m.subsystem}/${m.id}.md`,
              rel: "noopener",
            },
            `${m.id}.md`,
          ),
        ),
      ),
      h(
        "div",
        { class: "controls" },
        h(
          "a",
          {
            class: "btn",
            href: `${assetRoot}data/m/${m.id}.json`,
            download: `${m.id}.json`,
          },
          "Download JSON",
        ),
        h(
          "a",
          {
            class: "btn",
            href: `${assetRoot}svg/${m.id}.svg`,
            download: `${m.id}.svg`,
          },
          "Download SVG",
        ),
        deed("mermaid", "Copy as Mermaid", () => {
          const copied = navigator.clipboard?.writeText(mermaidOf(m));
          if (!copied) toast("The browser does not allow copying here");
          else
            copied.then(
              () => toast("Mermaid text copied"),
              () => toast("The browser does not allow copying here"),
            );
        }),
      ),
      ch.length
        ? h(
            "section",
            {},
            h("h3", {}, "Sub-machines", h("span", {}, String(ch.length))),
            machineRows(ch),
          )
        : null,
      h(
        "section",
        {},
        h(
          "h3",
          {},
          "Where it was read",
          h("span", {}, count(m.sources.length, "procedure")),
        ),
        h(
          "ul",
          { class: "sources" },
          ...m.sources.map((s) =>
            h(
              "li",
              {},
              s.file
                ? h(
                    "a",
                    { href: REPO + s.file, rel: "noopener" },
                    h("code", {}, s.function),
                  )
                : h("code", {}, s.function),
              h(
                "small",
                {},
                `${s.file ? s.file.split("/").pop() : ""}${s.va ? ` ${s.module ?? ""} ${s.va}` : ""}${s.basis === "native" ? ", shipped program" : ""}`.trim(),
              ),
            ),
          ),
        ),
      ),
      m.findings?.length
        ? h(
            "section",
            {},
            h("h3", {}, "Findings"),
            h(
              "ul",
              { class: "notes" },
              ...m.findings.map((n) => h("li", { class: "finding" }, n)),
            ),
          )
        : null,
      ctx.curiosities.length
        ? h(
            "section",
            {},
            h("h3", {}, "Curiosities"),
            h(
              "ul",
              { class: "notes" },
              ...ctx.curiosities.map((c) =>
                h("li", {}, h("b", {}, `${c.title}. `), c.text),
              ),
            ),
          )
        : null,
      m.notes?.length
        ? h(
            "section",
            {},
            h("h3", {}, "Notes and unverified parts"),
            h("ul", { class: "notes" }, ...m.notes.map((n) => h("li", {}, n))),
          )
        : null,
      m.events.length
        ? h(
            "section",
            {},
            h("h3", {}, "Events"),
            h(
              "dl",
              { class: "defs" },
              ...m.events.flatMap((e) => [
                h("dt", {}, e.label),
                h("dd", {}, e.doc ?? "", " ", h("code", {}, e.id)),
              ]),
            ),
          )
        : null,
    ];
  };

  const tablePane = (): Child[] => [
    h(
      "table",
      { class: "tbl" },
      h(
        "thead",
        {},
        h(
          "tr",
          {},
          h("th", {}, "From, to"),
          h("th", {}, "Event, condition, meaning"),
        ),
      ),
      h(
        "tbody",
        {},
        ...m.transitions.map((t, i) =>
          h(
            "tr",
            { class: selEdge === i ? "on" : undefined },
            h(
              "td",
              {},
              h(
                "button",
                {
                  type: "button",
                  "data-key": `t-${i}`,
                  onclick: () => select(null, i),
                },
                t.from === t.to
                  ? label(t.from)
                  : `${label(t.from)} to ${label(t.to)}`,
              ),
            ),
            h(
              "td",
              {},
              h("b", {}, eventLabel(t.event)),
              t.guard ? h("code", {}, t.guard) : null,
              t.doc ? h("p", {}, t.doc) : null,
            ),
          ),
        ),
      ),
    ),
  ];

  // ---------- the route so far ----------
  const wake = h("ol", { class: "wake", "aria-label": "Route so far" });
  const renderWake = (): void => {
    const from = Math.max(0, history.length - 14);
    wake.replaceChildren(
      ...(from ? [h("li", { class: "more" }, `${from} more`)] : []),
      ...history.slice(from).map((s, i) =>
        h(
          "li",
          {},
          h(
            "button",
            {
              type: "button",
              title: `Go back to ${label(s.state)}`,
              onclick: () => rewind(from + i),
            },
            label(s.state),
          ),
        ),
      ),
      h(
        "li",
        { class: "here", "aria-current": "step" },
        h("span", {}, label(sim.state)),
      ),
    );
    wake.scrollLeft = wake.scrollWidth;
  };

  function update(): void {
    for (const [sid, g] of stateEls) {
      g.classList.toggle("is-current", sid === sim.state);
      g.classList.toggle("is-visited", visited.has(sid) && sid !== sim.state);
      g.classList.toggle("is-selected", sid === selState);
      if (!svg.contains(document.activeElement))
        g.setAttribute("tabindex", sid === sim.state ? "0" : "-1");
    }
    const path = (selState ? pathTo(selState) : null) ?? [];
    const enabled = new Set<number>();
    const auto = sim.enabled(undefined);
    if (auto >= 0) enabled.add(auto);
    for (const ev of sim.availableEvents()) {
      const i = sim.enabled(ev.id);
      if (i >= 0) enabled.add(i);
    }
    const leaves = (i: number): boolean =>
      m.transitions[i].from === sim.state ||
      (m.transitions[i].from === "*" && !sim.isFinal());
    const mark = (el: Element, members: number[]): void => {
      const open = members.some((i) => enabled.has(i));
      el.classList.toggle("is-enabled", open);
      el.classList.toggle("is-blocked", !open && members.some(leaves));
      el.classList.toggle("is-taken", members.includes(lastTaken));
      el.classList.toggle(
        "is-selected",
        selEdge !== null && members.includes(selEdge),
      );
      el.classList.toggle(
        "is-path",
        members.some((i) => path.includes(i)),
      );
    };
    for (const g of edgeEls) mark(g, [Number(g.dataset.i)]);
    for (const r of routeEls) mark(r.el, r.members);
    // Lit routes above the others.
    for (const r of routeEls)
      if (r.el.matches(".is-enabled, .is-taken, .is-selected"))
        r.el.parentNode?.insertBefore(r.el, firstPlate);
    tabs.mark(tab);
    refill(
      pane,
      tab === "sim"
        ? simPane()
        : tab === "details"
          ? detailsPane()
          : tablePane(),
      ".event:not(:disabled)",
    );
    renderWake();
    const now = `${label(sim.state)}. ${count(enabled.size, "route")} open.`;
    if (live.textContent !== now) live.textContent = now;
    changed = new Set();
  }
  const firstPlate = routeEls.length
    ? (routeEls[routeEls.length - 1].el.nextSibling as Node | null)
    : null;

  const onKey = (ev: KeyboardEvent): void => {
    const t = ev.target as HTMLElement;
    if (
      ev.ctrlKey ||
      ev.metaKey ||
      ev.altKey ||
      /^(INPUT|SELECT|TEXTAREA)$/.test(t.tagName) ||
      document.querySelector("#side.open")
    )
      return;
    if (tab !== "sim" || !/^[1-9]$/.test(ev.key)) return;
    const button = pane.querySelectorAll<HTMLButtonElement>(
      ".event:not(:disabled)",
    )[Number(ev.key) - 1];
    if (!button) return;
    ev.preventDefault();
    button.click();
  };
  document.addEventListener("keydown", onKey);

  // ---------- page ----------
  const chain: Entry[] = [];
  for (
    let p = entry.parent ? byId.get(entry.parent) : undefined;
    p;
    p = p.parent ? byId.get(p.parent) : undefined
  )
    chain.unshift(p);
  const head = h(
    "div",
    { class: "mhead", style: `--band:${groupInfo(m.subsystem).color}` },
    h(
      "nav",
      { class: "crumbs", "aria-label": "Place in the atlas" },
      h("a", { href: "#/" }, "Atlas"),
      h("a", { href: `#/s/${m.subsystem}` }, displayName(m.subsystem)),
      ...chain
        .filter((c) => c.level > 0)
        .map((c) => h("a", { href: `#/m/${c.id}` }, c.title)),
    ),
    heading(m.title),
    h("p", { class: "mlede" }, m.summary),
    h(
      "div",
      { class: "mside" },
      h(
        "ul",
        { class: "facts" },
        h("li", { class: "kind" }, KIND_NAMES[m.kind] ?? m.kind),
        h("li", {}, count(m.states.length, "state")),
        h("li", {}, count(m.transitions.length, "transition")),
      ),
      h(
        "a",
        {
          class: "btn",
          href: `#/graph?focus=${encodeURIComponent(m.id)}`,
          title: "What this machine calls and what calls it",
        },
        "Find it in the graph",
      ),
      ctx.curiosities.length
        ? h(
            "button",
            {
              class: "btn",
              type: "button",
              onclick: () => {
                tab = "details";
                update();
                [...pane.querySelectorAll("h3")]
                  .find((x) => x.textContent === "Curiosities")
                  ?.scrollIntoView({ block: "start" });
              },
            },
            count(ctx.curiosities.length, "curiosity", "curiosities"),
          )
        : null,
    ),
  );
  canvas.append(
    h(
      "div",
      { class: "keys chrome", "aria-hidden": "true" },
      h("span", {}, h("i", { class: "k-open" }), "open now"),
      h("span", {}, h("i", { class: "k-shut" }), "blocked"),
      h("span", {}, h("i", { class: "k-last" }), "last step"),
    ),
    h(
      "div",
      { class: "chrome strip" },
      wake,
      h(
        "div",
        { class: "zoom" },
        h(
          "button",
          {
            class: "btn icon",
            type: "button",
            "aria-label": "Zoom in",
            onclick: () => moveView(zoom(0.75), 160),
          },
          "+",
        ),
        h(
          "button",
          {
            class: "btn icon",
            type: "button",
            "aria-label": "Zoom out",
            onclick: () => moveView(zoom(1.33), 160),
          },
          "−",
        ),
        h(
          "button",
          {
            class: "btn",
            type: "button",
            onclick: () => moveView(wholeView()),
          },
          "Show all",
        ),
      ),
    ),
  );
  main.replaceChildren(
    h(
      "div",
      { class: "machine" },
      head,
      canvas,
      h(
        "aside",
        { class: "panel", "aria-label": "Run the machine" },
        tabs.el,
        pane,
      ),
      live,
    ),
  );
  update();
  moor();
  initialView();
  let size = canvas.clientWidth;
  const observer = new ResizeObserver(() => {
    // Phones resize the page while the address bar slides away; only a new width is a new sheet.
    if (canvas.clientWidth === size) return;
    size = canvas.clientWidth;
    initialView();
  });
  observer.observe(canvas);

  return () => {
    stop();
    cancelAnimationFrame(voyage);
    cancelAnimationFrame(glide);
    observer.disconnect();
    document.removeEventListener("keydown", onKey);
  };
}
