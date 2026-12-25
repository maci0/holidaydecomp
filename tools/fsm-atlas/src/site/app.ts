import type { CoverageReport } from "../coverage";
import { type KnowledgeGraph, type ProcedureData, withProcedures } from "../graph";
import { mermaidOf } from "../mermaid";
import type { Curiosity, Machine, State, Transition } from "../schema";
import { Sim, type Step } from "../sim";
import { type GraphMachineEntry, procedureEntry, renderGraphView } from "./graph-view";
import { REPO, displayName } from "./names";

declare const BANNER_URL: string;
declare const BANNER_SMALL_URL: string;

type Entry = {
  id: string;
  title: string;
  level: number;
  parent: string | null;
  subsystem: string;
  kind: string;
  summary: string;
  states: number;
  transitions: number;
  native: boolean;
  stateNames: string[];
  functions: string[];
};
type Child = Node | string | null | undefined | false;
type Attrs = Record<string, string | number | boolean | ((e: Event) => void) | undefined>;

const isMod = new URLSearchParams(location.search).get("edition") === "mod";
const assetRoot = isMod ? "mod/" : "";
const LEVELS = ["Process", "Slice overview", "Feature", "Component", "Micro"];
const KIND_COLORS: Record<string, string> = {
  fsm: "#ffbf3c",
  sequence: "#ffdc7e",
  dispatcher: "#2fd3c1",
  lifecycle: "#7fa2ff",
  protocol: "#c58cff",
  flags: "#98a2c6",
};
const VERDICT_COLORS: Record<string, string> = {
  machine: "#ffbf3c",
  "part-of": "#c98a3c",
  lookup: "#2fd3c1",
  stateless: "#2f6f80",
  unruled: "#ff6f59",
};

function h(tag: string, attrs: Attrs = {}, ...kids: Child[]): HTMLElement {
  const el = document.createElement(tag);
  for (const [k, v] of Object.entries(attrs)) {
    if (v === undefined || v === false) continue;
    if (typeof v === "function") el.addEventListener(k.slice(2), v as EventListener);
    else if (k === "class") el.className = String(v);
    else if (v === true) el.setAttribute(k, "");
    else el.setAttribute(k, String(v));
  }
  for (const c of kids) if (c) el.append(c);
  return el;
}

const main = document.getElementById("main") as HTMLElement;
const side = document.getElementById("side") as HTMLElement;
const q = document.getElementById("q") as HTMLInputElement;
const narrow = window.matchMedia("(max-width: 640px)");
const fitPlaceholder = (): void => {
  q.placeholder = narrow.matches ? "Search" : "Search machines, procedures, states";
};
fitPlaceholder();
narrow.addEventListener("change", fitPlaceholder);
const results = document.getElementById("results") as HTMLUListElement;
const originalLink = document.getElementById("edition-original") as HTMLAnchorElement;
const modLink = document.getElementById("edition-mod") as HTMLAnchorElement;
const editionScope = document.getElementById("edition-scope") as HTMLElement;

let index: Entry[] = [];
const byId = new Map<string, Entry>();
const kids = new Map<string, Entry[]>();
let coverage: CoverageReport | undefined;
let knowledgeGraph: KnowledgeGraph | undefined;
let cleanupView: (() => void) | undefined;
const fnMachine = new Map<string, string>();

function toast(text: string): void {
  const el = h("div", { class: "toast", role: "status" }, text);
  document.body.append(el);
  setTimeout(() => el.remove(), 1600);
}

// A called function links to the machine that documents it, when one exists.
function fnLinks(names: string[], self: string): Child[] {
  return names.flatMap((n, i) => {
    const target = fnMachine.get(n);
    const el = target && target !== self ? h("a", { href: `#/m/${target}`, title: byId.get(target)?.title }, n) : n;
    return i ? [", ", el] : [el];
  });
}

async function getJson<T>(path: string, root = assetRoot): Promise<T> {
  const url = root + path;
  const r = await fetch(url);
  if (!r.ok) throw new Error(`${url}: ${r.status}`);
  return (await r.json()) as T;
}

let otherIndex: Promise<Entry[]> | undefined;
let originalIndex: Entry[] = [];
function loadOtherIndex(): Promise<Entry[]> {
  otherIndex ??= getJson<Entry[]>("data/index.json", isMod ? "" : "mod/").catch((error) => {
    otherIndex = undefined;
    throw error;
  });
  return otherIndex;
}

function editionUrl(mod: boolean, hash = location.hash): URL {
  const url = new URL(location.href);
  if (mod) url.searchParams.set("edition", "mod");
  else url.searchParams.delete("edition");
  url.hash = hash;
  return url;
}

function updateEditionLinks(kind: string, id?: string, query?: URLSearchParams): void {
  const hash = location.hash;
  modLink.href = editionUrl(true, hash).href;
  let originalHash = hash;
  if (isMod && kind === "graph" && query) {
    const clean = new URLSearchParams(query);
    const focus = clean.get("focus");
    if (focus && !originalIndex.some((e) => e.id === focus)) clean.delete("focus");
    const slice = clean.get("slice");
    if (slice && !originalIndex.some((e) => e.subsystem === slice)) clean.delete("slice");
    originalHash = `#/graph${clean.size ? `?${clean}` : ""}`;
  } else if (isMod && (kind === "m" || kind === "s") && !originalIndex.some((e) => (kind === "m" ? e.id : e.subsystem) === id)) {
    originalHash = "#/";
  }
  originalLink.href = editionUrl(false, originalHash).href;
}

const slices = (): string[] => [...new Set(index.map((e) => e.subsystem))].sort();
const rootsOf = (slice: string): Entry[] =>
  index
    .filter((e) => e.subsystem === slice && !(e.parent && byId.get(e.parent)?.subsystem === slice))
    .sort((a, b) => a.level - b.level || a.title.localeCompare(b.title));
const childrenOf = (id: string): Entry[] => kids.get(id) ?? [];

// ---------- sidebar tree ----------

function treeNode(e: Entry, slice: string): HTMLElement {
  const ch = childrenOf(e.id).filter((c) => c.subsystem === slice);
  const row = h("a", { class: `row${ch.length ? "" : " leaf"}`, href: `#/m/${e.id}`, "data-id": e.id, title: e.summary }, e.title);
  if (!ch.length) return h("li", {}, row);
  row.prepend(h("span", { class: "caret", "aria-hidden": "true" }, "▶"));
  row.append(h("span", { class: "count" }, String(ch.length)));
  return h("li", {}, h("details", { "data-id": e.id }, h("summary", {}, row), h("ul", {}, ...ch.map((c) => treeNode(c, slice)))));
}

function renderSide(): void {
  const tree = h("ul", { class: "tree" });
  for (const s of slices()) {
    const n = index.filter((e) => e.subsystem === s).length;
    const head = h("a", { class: "row", href: `#/s/${s}`, "data-slice": s }, h("span", { class: "caret", "aria-hidden": "true" }, "▶"), displayName(s), h("span", { class: "count" }, String(n)));
    tree.append(h("li", {}, h("details", { class: "slice", "data-slice": s }, h("summary", {}, head), h("ul", {}, ...rootsOf(s).map((e) => treeNode(e, s))))));
  }
  side.replaceChildren(h("h2", {}, "Machines"), tree);
  // A summary link navigates; the caret toggles.
  side.addEventListener("click", (ev) => {
    const t = ev.target as HTMLElement;
    const sum = t.closest("summary");
    if (!sum) return;
    const det = sum.parentElement as HTMLDetailsElement;
    ev.preventDefault();
    if (t.classList.contains("caret")) {
      det.open = !det.open;
      return;
    }
    det.open = true;
    const a = sum.querySelector("a") as HTMLAnchorElement;
    location.hash = a.getAttribute("href") as string;
  });
}

function markSide(id: string | null, slice: string | null): void {
  for (const el of side.querySelectorAll(".row.on")) el.classList.remove("on");
  const sel = id ? `.row[data-id="${CSS.escape(id)}"]` : slice ? `.row[data-slice="${CSS.escape(slice)}"]` : null;
  const row = sel ? side.querySelector(sel) : null;
  if (!row) return;
  row.classList.add("on");
  for (let p = row.parentElement; p && p !== side; p = p.parentElement) if (p instanceof HTMLDetailsElement) p.open = true;
  row.scrollIntoView({ block: "nearest" });
}

// ---------- search ----------

function search(text: string): Entry[] {
  const terms = text.toLowerCase().split(/\s+/).filter(Boolean);
  if (!terms.length) return [];
  const scored: [number, Entry][] = [];
  for (const e of index) {
    const title = e.title.toLowerCase();
    const hay = `${title} ${e.id} ${e.subsystem} ${e.functions.join(" ")} ${e.stateNames.join(" ")} ${e.summary}`.toLowerCase();
    if (!terms.every((t) => hay.includes(t))) continue;
    let score = e.level;
    for (const t of terms) if (title.includes(t) || e.id.includes(t)) score -= 10;
    scored.push([score, e]);
  }
  return scored.sort((a, b) => a[0] - b[0]).slice(0, 30).map((s) => s[1]);
}

function setupSearch(): void {
  let active = -1;
  const show = (): void => {
    const found = search(q.value);
    active = -1;
    results.replaceChildren(
      ...found.map((e) => h("li", {}, h("a", { href: `#/m/${e.id}` }, e.title, h("small", {}, `${displayName(e.subsystem)} · ${displayName(e.kind)} · ${e.states} states`)))),
    );
    if (q.value && !found.length) results.replaceChildren(h("li", {}, h("a", {}, "No machine matches.", h("small", {}, "Try a function name such as DispatchAccountingTick."))));
    results.hidden = !q.value;
  };
  q.addEventListener("input", show);
  q.addEventListener("focus", show);
  q.addEventListener("keydown", (ev) => {
    const links = [...results.querySelectorAll("a[href]")] as HTMLAnchorElement[];
    if (ev.key === "ArrowDown" || ev.key === "ArrowUp") {
      ev.preventDefault();
      active = (active + (ev.key === "ArrowDown" ? 1 : -1) + links.length) % Math.max(links.length, 1);
      links.forEach((l, i) => {
        l.classList.toggle("on", i === active);
      });
      links[active]?.scrollIntoView({ block: "nearest" });
    } else if (ev.key === "Enter" && links.length) {
      location.hash = links[Math.max(active, 0)].getAttribute("href") as string;
      results.hidden = true;
      q.blur();
    } else if (ev.key === "Escape") {
      results.hidden = true;
      q.blur();
    }
  });
  document.addEventListener("click", (ev) => {
    if (!(ev.target as HTMLElement).closest(".search") || (ev.target as HTMLElement).closest("a")) results.hidden = true;
  });
  document.addEventListener("keydown", (ev) => {
    const t = ev.target as HTMLElement;
    if (ev.key === "/" && !/^(INPUT|SELECT|TEXTAREA)$/.test(t.tagName)) {
      ev.preventDefault();
      q.focus();
    }
  });
}

// ---------- shared pieces ----------

function kindBar(list: Entry[]): HTMLElement {
  const bar = h("div", { class: "bar" });
  for (const [k, c] of Object.entries(KIND_COLORS)) {
    const n = list.filter((e) => e.kind === k).length;
    if (n) bar.append(h("i", { style: `flex:${n};background:${c}`, title: `${displayName(k)}: ${n}` }));
  }
  return bar;
}

function kindLegend(list: Entry[]): HTMLElement {
  return h("div", { class: "legend" }, ...Object.entries(KIND_COLORS).filter(([k]) => list.some((e) => e.kind === k)).map(([k, c]) => h("span", {}, h("i", { style: `background:${c}` }), displayName(k))));
}

function machineList(list: Entry[]): HTMLElement {
  return h(
    "div",
    { class: "list" },
    ...list.map((e) =>
      h(
        "a",
        { href: `#/m/${e.id}` },
        h("b", {}, e.title),
        h("span", {}, h("span", { class: "tag" }, e.kind), " ", h("span", { class: "tag" }, `L${e.level}`), " ", e.native ? h("span", { class: "tag teal" }, "native") : null),
        h("small", {}, `${e.states} states · ${e.transitions} transitions · ${e.summary}`),
      ),
    ),
  );
}

const percent = (n: number): string => `${Number(n.toFixed(1))}%`;

function pageHead(crumb: string, title: string, ...aside: Child[]): Child[] {
  return [
    h("div", { class: "crumbs" }, h("a", { href: "#/" }, "Atlas"), h("span", {}, crumb)),
    h("div", { class: "page-h" }, h("h1", {}, title), ...aside),
  ];
}

function page(...content: Child[]): void {
  main.replaceChildren(h("div", { class: "page" }, ...content));
  main.scrollTo?.(0, 0);
  window.scrollTo(0, 0);
}

// Transition sources read "BASENAME.PAS:123"; every unit, HOLIDAY.DPR included, lives in src/main.
function srcLink(src: string): HTMLElement {
  const m = /^([A-Za-z0-9_]+\.(?:PAS|DPR|INC)):(\d+)$/i.exec(src);
  if (!m) return h("code", {}, src);
  return h("a", { href: `${REPO}src/main/${m[1]}#L${m[2]}`, rel: "noopener", title: "Open this line on GitHub" }, h("code", {}, src));
}

// ---------- home ----------

async function viewHome(): Promise<void> {
  const cov = await loadCoverage();
  const total = (f: (e: Entry) => number): number => index.reduce((a, e) => a + f(e), 0);
  const stat = (n: string, label: string): HTMLElement => h("div", { class: "stat" }, h("b", {}, n), h("span", {}, label));
  const top = index.filter((e) => e.level === 0).sort((a, b) => a.title.localeCompare(b.title));
  page(
    h(
      "a",
      { href: BANNER_URL, style: "display: block", "aria-label": "Open the full-size Holiday Island resort image" },
      h("img", {
        class: "banner",
        src: BANNER_SMALL_URL,
        srcset: `${BANNER_SMALL_URL} 1728w, ${BANNER_URL} 4800w`,
        sizes: "(max-width: 860px) calc(100vw - 36px), (min-width: 1472px) 1116px, calc(100vw - 356px)",
        alt: "Holiday Island resort with a blue-striped pavilion, palms, a wooden jetty and a sailboat at sunset",
        width: 4800,
        height: 1600,
      }),
    ),
    h(
      "section",
      { class: "hero" },
      h("h1", {}, h("em", {}, "HOLIDAY.DPR → states, events, guards"), "State Machine Atlas"),
      h("p", {}, "Selected state machines, dispatchers and sequenced flows recovered from the Pascal source of Holiday Island, from the program lifecycle and resort economy down to single flags. Each one is a diagram you can run."),
      h(
        "div",
        { class: "cta" },
        byId.has("holiday-island") ? h("a", { class: "btn primary big", href: "#/m/holiday-island" }, "Open the Holiday Island machine") : null,
        h("a", { class: "btn big", href: "#/graph" }, "Explore knowledge graph"),
        h("button", { class: "btn big", type: "button", onclick: () => document.getElementById("slices")?.scrollIntoView({ behavior: "smooth", block: "start" }) }, "Explore the slices"),
      ),
      h("div", { class: "orn", "aria-hidden": "true" }, "☀"),
    ),
    h(
      "div",
      { class: "stats" },
      stat(String(index.length), "machines"),
      stat(String(total((e) => e.states)), "states"),
      stat(String(total((e) => e.transitions)), "transitions"),
      stat(percent(cov.pct), "of Pascal files ruled on"),
    ),
    h("div", { class: "section-h" }, h("h2", {}, "How to use it")),
    h(
      "div",
      { class: "howto" },
      h("div", {}, "Pick a machine from the tree, a slice card or the search box (press /)."),
      h("div", {}, "Fire events in the simulator panel. Green arcs can be taken now; red dashed arcs are blocked by a guard."),
      h("div", {}, "Edit any input, internal or output variable, jump to any state, or open a state's sub-machine to go a level deeper."),
    ),
    top.length ? h("div", { class: "section-h" }, h("h2", {}, "Start at the top")) : null,
    top.length ? machineList(top) : null,
    h("div", { class: "section-h", id: "slices" }, h("h2", {}, "Slices"), kindLegend(index)),
    h(
      "div",
      { class: "cards" },
      ...slices().map((s) => {
        const list = index.filter((e) => e.subsystem === s);
        const sc = cov.slices.find((x) => x.slice === s);
        return h(
          "a",
          { class: "card", href: `#/s/${s}` },
          h("h3", {}, displayName(s), h("b", {}, String(list.length))),
          h("p", {}, `${list.reduce((a, e) => a + e.states, 0)} states · ${list.reduce((a, e) => a + e.transitions, 0)} transitions`),
          kindBar(list),
          h("p", {}, sc ? `${sc.ruled} of ${sc.candidates} files ruled on` : ""),
        );
      }),
    ),
  );
}

// ---------- slice ----------

function viewSlice(slice: string): void {
  const list = index.filter((e) => e.subsystem === slice);
  if (!list.length) {
    notFound();
    return;
  }
  const groups = [0, 1, 2, 3, 4].map((l) => list.filter((e) => e.level === l).sort((a, b) => a.title.localeCompare(b.title)));
  page(
    ...pageHead(displayName(slice), displayName(slice), h("a", { class: "btn", href: `#/graph?slice=${encodeURIComponent(slice)}` }, "View slice in graph")),
    h("p", { class: "lede" }, `${list.length} machines · ${list.reduce((a, e) => a + e.states, 0)} states · ${list.reduce((a, e) => a + e.transitions, 0)} transitions`),
    h("div", { class: "kinds" }, kindBar(list), kindLegend(list)),
    ...groups.flatMap((g, l) => (g.length ? [h("div", { class: "section-h" }, h("h2", {}, `Level ${l}: ${LEVELS[l]}`), h("span", { class: "eyebrow" }, `${g.length} machine${g.length > 1 ? "s" : ""}`)), machineList(g)] : [])),
  );
}

// ---------- coverage ----------

async function loadCoverage(): Promise<CoverageReport> {
  coverage ??= await getJson<CoverageReport>("data/coverage.json");
  return coverage;
}

async function loadGraph(): Promise<KnowledgeGraph> {
  knowledgeGraph ??= await getJson<KnowledgeGraph>("data/graph.json");
  return knowledgeGraph;
}

let procedureData: ProcedureData | undefined;
async function loadProcedures(): Promise<ProcedureData> {
  procedureData ??= await getJson<ProcedureData>("data/procedures.json");
  return procedureData;
}

async function viewGraph(query: URLSearchParams): Promise<void> {
  const detailed = query.get("nodes") !== "machines";
  const [graph, curios, procedures] = await Promise.all([loadGraph(), loadCuriosities(), detailed ? loadProcedures() : undefined]);
  if (!location.hash.startsWith("#/graph")) return;
  const nodes = new Map<string, GraphMachineEntry>(byId);
  for (const p of procedures?.nodes ?? []) nodes.set(p.id, procedureEntry(p));
  cleanupView = renderGraphView({
    main,
    byId: nodes,
    graph: procedures ? withProcedures(graph, procedures) : graph,
    detailed,
    onDetail: (next) => {
      cleanupView?.();
      cleanupView = undefined;
      void viewGraph(next);
    },
    curiosities: curios,
    query,
    onUrlChange: (nextQs) => updateEditionLinks("graph", undefined, nextQs),
  });
}

async function viewCoverage(): Promise<void> {
  const cov = await loadCoverage();
  const tip = h("div", { class: "tip", hidden: true });
  const r = 70;
  const c = 2 * Math.PI * r;
  const ring = document.createElementNS("http://www.w3.org/2000/svg", "svg");
  ring.setAttribute("viewBox", "0 0 170 170");
  const mk = (stroke: string, dash: string): SVGCircleElement => {
    const el = document.createElementNS("http://www.w3.org/2000/svg", "circle");
    for (const [k, v] of Object.entries({ cx: "85", cy: "85", r: String(r), fill: "none", stroke, "stroke-width": "14", "stroke-dasharray": dash, transform: "rotate(-90 85 85)", "stroke-linecap": "round" })) el.setAttribute(k, v);
    return el;
  };
  const txt = document.createElementNS("http://www.w3.org/2000/svg", "text");
  for (const [k, v] of Object.entries({ x: "85", y: "95", "text-anchor": "middle", fill: "#ffdc7e", "font-family": "IBM Plex Sans, system-ui, sans-serif", "font-size": "30", "font-weight": "700" })) txt.setAttribute(k, v);
  txt.textContent = percent(cov.pct);
  ring.append(mk("#134456", `${c} ${c}`), mk("#ffbf3c", `${(c * cov.pct) / 100} ${c}`), txt);
  const p = (a: number, b: number): string => (b ? percent((100 * a) / b) : "n/a");
  const rows = cov.slices
    .filter((s) => s.candidates)
    .map((s) => {
      const cells = h("div", { class: "cells" });
      const order = Object.keys(VERDICT_COLORS);
      const files = cov.files.filter((f) => f.slice === s.slice).sort((a, b) => order.indexOf(a.verdict) - order.indexOf(b.verdict));
      for (const f of files) {
        const cellEl = h(f.machine ? "a" : "span", { class: "cell", href: f.machine ? `#/m/${f.machine}` : undefined }, h("i", { style: `background:${VERDICT_COLORS[f.verdict]}` }), (f.file.split("/").pop() ?? f.file).replace(/\.PAS$/i, ""));
        cellEl.addEventListener("mouseenter", (ev) => {
          tip.replaceChildren(h("b", {}, f.file.split("/").pop() ?? f.file), h("small", {}, f.machine ? `${f.verdict}: ${byId.get(f.machine)?.title ?? f.machine}` : `${f.verdict}${f.reason ? `: ${f.reason}` : ""}`));
          tip.hidden = false;
          const me = ev as MouseEvent;
          tip.style.left = `${Math.min(me.clientX + 14, innerWidth - 440)}px`;
          tip.style.top = `${me.clientY + 16}px`;
        });
        cellEl.addEventListener("mouseleave", () => {
          tip.hidden = true;
        });
        cells.append(cellEl);
      }
      return h("div", { class: "covrow" }, s.machines ? h("a", { href: `#/s/${s.slice}` }, displayName(s.slice)) : h("span", {}, displayName(s.slice)), cells, h("span", { class: "n" }, `${s.ruled}/${s.candidates}`));
    });
  page(
    ...pageHead("Coverage", "Coverage map"),
    h(
      "div",
      { class: "ring" },
      ring,
      h(
        "dl",
        { class: "kv" },
        h("dt", {}, "Source files ruled on"), h("dd", {}, `${cov.ruled} of ${cov.candidates}`),
        h("dt", {}, "Source files"), h("dd", {}, String(cov.sourceFiles)),
        h("dt", {}, "Machines, states, transitions"), h("dd", {}, `${cov.machines}, ${cov.states}, ${cov.transitions}`),
        h("dt", {}, "Transitions with a source reference"), h("dd", {}, `${cov.transitionsWithSrc} (${p(cov.transitionsWithSrc, cov.transitions)})`),
        h("dt", {}, "Functions cited as sources"), h("dd", {}, String(cov.sourceFunctions)),
      ),
    ),
    h("p", { class: "lede" }, "Counted are all Pascal units under src/main and HOLIDAY.DPR. One is ruled on when the ledger names its machine or the reason why it has none. The percentage measures the ledger, not the completeness of each machine; unverified parts are listed in each machine's notes."),
    h("div", { class: "section-h" }, h("h2", {}, "Rulings by source file"), h("div", { class: "legend" }, ...Object.entries(VERDICT_COLORS).map(([k, col]) => h("span", {}, h("i", { style: `background:${col}` }), `${displayName(k)} ${cov.files.filter((f) => f.verdict === k).length}`)))),
    h("div", { class: "covgrid" }, ...rows),
    tip,
  );
}

type NoteEntry = { id: string; title: string; subsystem: string; notes: string[]; findings: string[] };

async function viewFunctions(): Promise<void> {
  const users = new Map<string, Entry[]>();
  for (const e of index) for (const f of new Set(e.functions)) users.set(f, [...(users.get(f) ?? []), e]);
  const rows = [...users].sort((a, b) => a[0].localeCompare(b[0]));
  const list = h("ul", { class: "fnlist" });
  const fill = (text: string): void => {
    const t = text.trim().toLowerCase();
    const shown = rows.filter(([f]) => f.toLowerCase().includes(t));
    list.replaceChildren(
      ...shown.map(([f, es]) =>
        h("li", {}, h("code", {}, f), h("small", {}, ...es.flatMap((e, i) => [i ? ", " : null, h("a", { href: `#/m/${e.id}` }, e.title)]))),
      ),
    );
    if (!shown.length) list.replaceChildren(h("li", { class: "empty" }, "No function matches."));
  };
  fill("");
  page(
    ...pageHead("Functions", "Function index"),
    h("p", { class: "lede" }, `${rows.length} game functions are cited as sources of a machine. Pick a machine below its function to open it.`),
    h("input", { class: "filter", type: "search", placeholder: "Filter functions", "aria-label": "Filter functions", oninput: (e) => fill((e.target as HTMLInputElement).value) }),
    list,
  );
}

async function viewQuestions(): Promise<void> {
  const all = await getJson<NoteEntry[]>("data/notes.json");
  const findings = all.filter((e) => e.findings.length);
  const block = (e: NoteEntry, items: string[], cls: string): HTMLElement =>
    h("section", {}, h("h3", {}, h("a", { href: `#/m/${e.id}` }, e.title), h("span", { class: "tag" }, e.subsystem)), h("ul", { class: "notes" }, ...items.map((n) => h("li", { class: cls }, n))));
  page(
    ...pageHead("Open questions", "Open questions"),
    h("p", { class: "lede" }, "What the atlas does not claim. Findings are places where the recovered behavior differs from what the code first suggests. Notes list parts of a machine that were not traced line by line."),
    h("div", { class: "section-h" }, h("h2", {}, `Findings (${findings.reduce((a, e) => a + e.findings.length, 0)})`)),
    findings.length ? h("div", { class: "qa" }, ...findings.map((e) => block(e, e.findings, "finding"))) : h("p", { class: "empty" }, "None recorded."),
    h("div", { class: "section-h" }, h("h2", {}, `Notes and unverified parts (${all.reduce((a, e) => a + e.notes.length, 0)})`)),
    h("div", { class: "qa" }, ...all.filter((e) => e.notes.length).map((e) => block(e, e.notes, ""))),
  );
}

const CURIOSITY_LABELS: Record<Curiosity["category"], string> = { exploit: "Exploit", bug: "Bug", dead: "Dead", odd: "Odd" };
const CURIOSITY_TAGS: Record<Curiosity["category"], string> = { exploit: "tag gold", bug: "tag seal", dead: "tag", odd: "tag teal" };
const BASIS_TEXT: Record<Curiosity["basis"], string> = {
  native: "read in the shipped program's code",
  source: "recovered Pascal source",
  observed: "seen in a recorded game",
};
let curiosities: Curiosity[] | undefined;

async function loadCuriosities(): Promise<Curiosity[]> {
  curiosities ??= await getJson<Curiosity[]>("data/curiosities.json");
  return curiosities;
}

const machinesOf = (c: Curiosity): string[] => [c.machine, ...(c.machines ?? [])];

function curiosityCard(c: Curiosity): HTMLElement {
  const links = machinesOf(c).flatMap((id, i) => {
    const el = h("a", { href: `#/m/${id}` }, byId.get(id)?.title ?? id);
    return i ? [", ", el] : [el];
  });
  return h(
    "section",
    { class: "curio" },
    h("h3", {}, c.title, " ", h("span", { class: CURIOSITY_TAGS[c.category] }, CURIOSITY_LABELS[c.category])),
    h("p", {}, c.text),
    h(
      "dl",
      { class: "kv" },
      h("dt", {}, "Machine"), h("dd", {}, ...links),
      h("dt", {}, "Evidence"), h("dd", {}, ...c.evidence.flatMap((e, i) => (i ? [", ", h("code", {}, e)] : [h("code", {}, e)]))),
      h("dt", {}, "Basis"), h("dd", {}, BASIS_TEXT[c.basis]),
    ),
  );
}

async function viewCuriosities(): Promise<void> {
  const all = await loadCuriosities();
  const list = h("div", { class: "qa" });
  const chips = h("div", { class: "chips", role: "group", "aria-label": "Filter by category" });
  const show = (cat: string): void => {
    list.replaceChildren(...all.filter((c) => cat === "all" || c.category === cat).map(curiosityCard));
    for (const b of chips.querySelectorAll("button")) b.setAttribute("aria-pressed", String(b.dataset.cat === cat));
  };
  const chip = (cat: string, text: string, n: number): HTMLElement => {
    const b = h("button", { class: "chip", type: "button", onclick: () => show(cat) }, text, h("b", {}, String(n)));
    b.dataset.cat = cat;
    return b;
  };
  chips.append(chip("all", "All", all.length));
  for (const [cat, text] of Object.entries(CURIOSITY_LABELS)) {
    const n = all.filter((c) => c.category === cat).length;
    if (n) chips.append(chip(cat, text, n));
  }
  page(
    ...pageHead("Curiosities", "Curiosities"),
    h(
      "p",
      { class: "lede" },
      "Funny, strange, dead or broken things found in the resort code while building the atlas, and logic bugs a player can use. Every entry cites the code that shows it. Exploits name only the steps the code shows; none was tried in a running game unless its basis says so.",
    ),
    chips,
    all.length ? list : h("p", { class: "empty" }, "None recorded yet."),
  );
  show("all");
}

async function viewGlossary(): Promise<void> {
  const terms = await getJson<{ term: string; meaning: string }[]>("data/glossary.json");
  page(
    ...pageHead("Glossary", "Glossary"),
    h("p", { class: "lede" }, "Terms used in machine titles, states, events and notes."),
    terms.length ? h("dl", { class: "gloss" }, ...terms.flatMap((t) => [h("dt", {}, t.term), h("dd", {}, t.meaning)])) : h("p", { class: "empty" }, "No terms recorded yet."),
  );
}

function notFound(): void {
  page(h("div", { class: "hero" }, h("h1", {}, "Not in the atlas"), h("p", {}, "That page does not exist. Use the tree or the search box."), h("p", {}, h("a", { href: "#/" }, "Back to the atlas"))));
}

// ---------- machine view and simulator ----------

type View = { x: number; y: number; w: number; h: number };
// Height in pixels of the canvas strip that holds the hint and the zoom buttons.
const CHROME = 60;

async function viewMachine(id: string, query: URLSearchParams): Promise<void> {
  const entry = byId.get(id);
  if (!entry) {
    const hash = location.hash;
    const modEntry = !isMod && (await loadOtherIndex().catch(() => [])).find((e) => e.id === id);
    if (location.hash !== hash) return;
    if (modEntry) {
      page(h("div", { class: "hero" }, h("h1", {}, modEntry.title),
        h("p", {}, "This machine covers behavior added by the HD + network mod."),
        h("p", {}, h("a", { class: "btn primary", href: editionUrl(true, hash).href }, "Open in HD + network mod"))));
      return;
    }
    notFound();
    return;
  }
  const [m, svgText, curios] = await Promise.all([
    getJson<Machine>(`data/m/${id}.json`),
    fetch(`${assetRoot}svg/${id}.svg`).then((r) => r.text()),
    loadCuriosities(),
  ]);
  const ownCurios = curios.filter((c) => machinesOf(c).includes(id));
  if (!location.hash.startsWith(`#/m/${id}`)) return;
  const sim = new Sim(m);
  const stateById = new Map(m.states.map((s) => [s.id, s]));
  const label = (sid: string): string => (sid === "*" ? "any state" : (stateById.get(sid)?.label ?? sid));
  const eventLabel = (eid: string | undefined): string => (eid ? (m.events.find((e) => e.id === eid)?.label ?? eid) : "automatic");

  type Snap = { state: string; env: Record<string, number>; visited: string[]; log: number };
  type LogItem = { step?: Step; error?: string; n: number };
  let visited = new Set<string>([sim.state]);
  let history: Snap[] = [];
  let log: LogItem[] = [];
  let counter = 0;
  let lastTaken = -1;
  let selState: string | null = null;
  let selEdge: number | null = null;
  let timer: number | undefined;
  let changed = new Set<string>();
  const startState = query.get("s");
  if (startState && stateById.has(startState)) {
    sim.state = startState;
    visited = new Set([startState]);
  }
  for (const pair of (query.get("v") ?? "").split(",")) {
    const [name, value] = pair.split(":");
    if (name in sim.env && /^-?\d+$/.test(value ?? "")) sim.env[name] = Number(value) | 0;
  }

  // --- diagram ---
  const doc = new DOMParser().parseFromString(svgText, "image/svg+xml");
  const svg = document.importNode(doc.documentElement, true) as unknown as SVGSVGElement;
  svg.removeAttribute("width");
  svg.removeAttribute("height");
  // Arrowheads keep one size when a highlighted line gets thicker.
  for (const mk of svg.querySelectorAll("marker")) {
    mk.setAttribute("markerUnits", "userSpaceOnUse");
    mk.setAttribute("markerWidth", "10");
    mk.setAttribute("markerHeight", "10");
  }
  const body = (svg.getAttribute("data-body") ?? "0 0 100 100").split(" ").map(Number);
  const home: View = { x: body[0], y: body[1], w: body[2], h: body[3] };
  let view: View = { ...home };
  const canvas = h("div", { class: "canvas sim-on" });
  canvas.append(svg as unknown as Node);
  const applyView = (): void => svg.setAttribute("viewBox", `${view.x} ${view.y} ${view.w} ${view.h}`);
  const fit = (): void => {
    const r = canvas.getBoundingClientRect();
    // Fit above the hint and the zoom buttons.
    const usable = Math.max(r.height - CHROME, 1);
    const ar = r.width / usable;
    let w = home.w;
    let hh = home.h;
    if (w / hh < ar) w = hh * ar;
    else hh = w / ar;
    // Do not blow small machines up past 1.6x.
    const minW = r.width / 1.6;
    if (w < minW) {
      w = minW;
      hh = w / ar;
    }
    view = { x: home.x - (w - home.w) / 2, y: home.y - (hh - home.h) / 2, w, h: (hh * r.height) / usable };
    applyView();
  };
  // First view: the whole diagram if its text stays readable, else the current state at reading size.
  const initialView = (): void => {
    fit();
    const r = canvas.getBoundingClientRect();
    if (r.width / view.w >= 0.6) return;
    const c = stateCenter(sim.state);
    if (!c) return;
    const w = r.width / 0.8;
    const hh = r.height / 0.8;
    const place = (center: number, size: number, start: number, total: number): number =>
      size >= total ? start - (size - total) / 2 : Math.min(Math.max(center - size / 2, start), start + total - size);
    view = { x: place(c.x, w, home.x, home.w), y: place(c.y, hh, home.y, home.h + CHROME / 0.8), w, h: hh };
    applyView();
  };
  const zoom = (f: number, cx = 0.5, cy = 0.5): void => {
    const w = Math.min(Math.max(view.w * f, 120), home.w * 6);
    const k = w / view.w;
    view = { x: view.x + view.w * cx * (1 - k), y: view.y + view.h * cy * (1 - k), w, h: view.h * k };
    applyView();
  };
  canvas.addEventListener(
    "wheel",
    (ev) => {
      ev.preventDefault();
      const r = canvas.getBoundingClientRect();
      zoom(ev.deltaY > 0 ? 1.12 : 0.89, (ev.clientX - r.left) / r.width, (ev.clientY - r.top) / r.height);
    },
    { passive: false },
  );
  let drag: { x: number; y: number; moved: boolean } | null = null;
  canvas.addEventListener("pointerdown", (ev) => {
    drag = { x: ev.clientX, y: ev.clientY, moved: false };
  });
  canvas.addEventListener("pointermove", (ev) => {
    if (!drag) return;
    const dx = ev.clientX - drag.x;
    const dy = ev.clientY - drag.y;
    if (!drag.moved && Math.hypot(dx, dy) < 4) return;
    if (!drag.moved) {
      drag.moved = true;
      canvas.classList.add("drag");
      canvas.setPointerCapture(ev.pointerId);
    }
    const r = canvas.getBoundingClientRect();
    view.x -= (dx * view.w) / r.width;
    view.y -= (dy * view.h) / r.height;
    drag.x = ev.clientX;
    drag.y = ev.clientY;
    applyView();
  });
  const endDrag = (): void => {
    canvas.classList.remove("drag");
    // Keep `moved` readable by the click handler that follows pointerup.
    setTimeout(() => {
      drag = null;
    }, 0);
  };
  canvas.addEventListener("pointerup", endDrag);
  canvas.addEventListener("pointercancel", endDrag);
  canvas.addEventListener("click", (ev) => {
    if (drag?.moved) return;
    const t = ev.target as Element;
    const st = t.closest(".fa-state");
    const ed = t.closest(".fa-edge[data-i]");
    if (st) select(st.getAttribute("data-id"), null);
    else if (ed) select(null, Number(ed.getAttribute("data-i")));
    else select(null, null);
  });
  canvas.addEventListener("dblclick", (ev) => {
    const st = (ev.target as Element).closest(".fa-state");
    const child = st?.getAttribute("data-child");
    if (child && byId.has(child)) location.hash = `#/m/${child}`;
  });
  for (const g of svg.querySelectorAll(".fa-state")) {
    g.setAttribute("tabindex", "0");
    g.setAttribute("role", "button");
    g.setAttribute("aria-label", `State ${label(g.getAttribute("data-id") as string)}`);
    g.addEventListener("keydown", (ev) => {
      if ((ev as KeyboardEvent).key === "Enter" || (ev as KeyboardEvent).key === " ") {
        ev.preventDefault();
        select(g.getAttribute("data-id"), null);
      }
    });
  }
  const stateCenter = (sid: string): { x: number; y: number } | null => {
    const g = svg.querySelector(`.fa-state[data-id="${CSS.escape(sid)}"]`) as SVGGraphicsElement | null;
    if (!g) return null;
    const b = g.getBBox();
    const tr = (svg.querySelector(".fa-body") as SVGGElement).transform.baseVal.consolidate()?.matrix;
    return { x: b.x + b.width / 2 + (tr?.e ?? 0), y: b.y + b.height / 2 + (tr?.f ?? 0) };
  };
  const centerOn = (sid: string): void => {
    const c = stateCenter(sid);
    if (!c) return;
    const { x: cx, y: cy } = c;
    const pad = 40;
    if (cx < view.x + pad || cx > view.x + view.w - pad || cy < view.y + pad || cy > view.y + view.h - pad - (CHROME * view.h) / canvas.clientHeight) {
      view.x = cx - view.w / 2;
      view.y = cy - view.h / 2;
      applyView();
    }
  };

  // --- simulator actions ---
  const snap = (): Snap => ({ state: sim.state, env: { ...sim.env }, visited: [...visited], log: log.length });
  const stop = (): void => {
    if (timer !== undefined) clearInterval(timer);
    timer = undefined;
  };
  const record = (before: Record<string, number>): void => {
    changed = new Set(Object.keys(sim.env).filter((k) => sim.env[k] !== before[k]));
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
    if (res.error) log.unshift({ error: res.error, n: ++counter });
    record(before);
    selState = null;
    selEdge = null;
    update();
    centerOn(sim.state);
    return res.steps.length > 0;
  };
  const undo = (): void => {
    const s = history.pop();
    if (!s) return;
    stop();
    const before = { ...sim.env };
    sim.state = s.state;
    sim.env = { ...s.env };
    visited = new Set(s.visited);
    log = log.slice(log.length - s.log);
    lastTaken = -1;
    record(before);
    update();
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
  };
  const jump = (sid: string): void => {
    stop();
    history.push(snap());
    sim.state = sid;
    visited.add(sid);
    lastTaken = -1;
    log.unshift({ error: `Jumped to ${label(sid)}`, n: ++counter });
    update();
  };
  const run = (): void => {
    if (timer !== undefined) {
      stop();
      update();
      return;
    }
    const tick = (): void => {
      const next = sim.enabled(undefined) >= 0 ? undefined : sim.availableEvents().find((e) => e.enabled)?.id;
      if ((next === undefined && sim.enabled(undefined) < 0) || !fire(next) || counter > 400) {
        stop();
        update();
      }
    };
    timer = window.setInterval(tick, 650);
    tick();
    update();
  };
  const share = (): void => {
    const vars = m.variables.filter((v) => sim.env[v.name] !== v.init).map((v) => `${v.name}:${sim.env[v.name]}`);
    const qs = new URLSearchParams({ s: sim.state, ...(vars.length ? { v: vars.join(",") } : {}) });
    const url = editionUrl(isMod, `#/m/${m.id}?${qs}`).href;
    navigator.clipboard?.writeText(url).then(
      () => toast("Link copied"),
      () => toast(url),
    );
  };
  const select = (sid: string | null, edge: number | null): void => {
    selState = sid;
    selEdge = edge;
    if (sid || edge !== null) setTab("sim");
    update();
  };

  // --- panel ---
  const pane = h("div", { class: "pane", role: "tabpanel" });
  let tab: "sim" | "details" | "table" = "sim";
  const tabButtons = (["sim", "details", "table"] as const).map((t) =>
    h("button", { type: "button", role: "tab", "data-tab": t, onclick: () => setTab(t) }, t === "sim" ? "Simulate" : t === "details" ? "Details" : "Transitions"),
  );
  const setTab = (t: typeof tab): void => {
    if (tab === t) return;
    tab = t;
    update();
  };

  const transitionCard = (t: Transition, i: number): HTMLElement => {
    const canFire = sim.enabled(t.event) === i;
    return h(
      "div",
      { class: "sel" },
      h("span", { class: "eyebrow" }, `Transition ${i}`),
      h("b", {}, `${label(t.from)} → ${label(t.to)}`),
      t.doc ? h("p", {}, t.doc) : null,
      h(
        "dl",
        { class: "kv" },
        h("dt", {}, "Event"), h("dd", {}, eventLabel(t.event)),
        t.guard ? h("dt", {}, "Guard") : null, t.guard ? h("dd", {}, h("code", {}, t.guard)) : null,
        t.actions?.length ? h("dt", {}, "Actions") : null, t.actions?.length ? h("dd", {}, h("code", {}, t.actions.join("; "))) : null,
        t.calls?.length ? h("dt", {}, "Calls") : null, t.calls?.length ? h("dd", {}, h("code", {}, ...fnLinks(t.calls, m.id))) : null,
        t.returns ? h("dt", {}, "Returns") : null, t.returns ? h("dd", {}, h("code", {}, t.returns)) : null,
        t.src ? h("dt", {}, "Source") : null, t.src ? h("dd", {}, srcLink(t.src)) : null,
      ),
      h("div", { class: "controls" }, h("button", { class: "btn primary", type: "button", disabled: !canFire, onclick: () => fire(t.event) }, canFire ? "Fire this transition" : "Not enabled now")),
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
        if (t.to === "*" || (t.from !== cur && t.from !== "*") || seen.has(t.to)) continue;
        seen.add(t.to);
        prev.set(t.to, { from: cur, i });
        if (t.to === target) {
          const out: number[] = [];
          for (let at = target; at !== sim.state; at = (prev.get(at) as { from: string }).from) out.unshift((prev.get(at) as { i: number }).i);
          return out;
        }
        queue.push(t.to);
      }
    }
    return null;
  };

  const stateCard = (s: State): HTMLElement => {
    const path = pathTo(s.id);
    return h(
      "div",
      { class: "sel" },
      h("span", { class: "eyebrow" }, "Selected state"),
      h("b", {}, s.label),
      s.doc ? h("p", {}, s.doc) : null,
      path === null
        ? h("p", {}, "Not reachable from the current state.")
        : path.length
          ? h("div", {}, h("span", { class: "eyebrow" }, `How to get here: ${path.length} step${path.length > 1 ? "s" : ""} (guards not checked)`), h("ol", { class: "path" }, ...path.map((i) => h("li", {}, `${eventLabel(m.transitions[i].event)} → ${label(m.transitions[i].to)}`))))
          : null,
      h(
        "dl",
        { class: "kv" },
        s.value !== undefined ? h("dt", {}, "Value") : null, s.value !== undefined ? h("dd", {}, h("code", {}, s.value)) : null,
        s.entry?.length ? h("dt", {}, "On entry") : null, s.entry?.length ? h("dd", {}, h("code", {}, s.entry.join("; "))) : null,
        h("dt", {}, "Arcs"), h("dd", {}, `${m.transitions.filter((t) => t.to === s.id).length} in, ${m.transitions.filter((t) => t.from === s.id).length} out`),
      ),
      h(
        "div",
        { class: "controls" },
        h("button", { class: "btn", type: "button", disabled: sim.state === s.id, onclick: () => jump(s.id) }, "Make current"),
        s.machine && byId.has(s.machine) ? h("a", { class: "btn primary", href: `#/m/${s.machine}` }, "Open sub-machine") : null,
      ),
    );
  };

  const varEditor = (name: string): HTMLElement => {
    const v = m.variables.find((x) => x.name === name) as Machine["variables"][number];
    const set = (n: number): void => {
      if (!Number.isFinite(n)) return;
      const before = { ...sim.env };
      sim.env[name] = n | 0;
      record(before);
      update();
    };
    let input: HTMLElement;
    if (v.type === "bool") {
      input = h("input", { type: "checkbox", class: "switch", id: `v-${name}`, onchange: (e) => set((e.target as HTMLInputElement).checked ? 1 : 0) });
      (input as HTMLInputElement).checked = sim.env[name] !== 0;
    } else if (v.values) {
      const keys = Object.keys(v.values);
      if (!keys.includes(String(sim.env[name]))) keys.push(String(sim.env[name]));
      input = h("select", { id: `v-${name}`, onchange: (e) => set(Number((e.target as HTMLSelectElement).value)) }, ...keys.map((k) => h("option", { value: k, selected: Number(k) === sim.env[name] }, `${k}  ${v.values?.[k] ?? ""}`)));
    } else {
      input = h("input", { type: "number", id: `v-${name}`, value: sim.env[name], min: v.min, max: v.max, step: 1, onchange: (e) => set(Number((e.target as HTMLInputElement).value)) });
    }
    return h("div", { class: `var${changed.has(name) ? " flash" : ""}` }, h("label", { for: `v-${name}`, title: name }, name), input, v.doc ? h("small", {}, v.doc) : null);
  };

  const simPane = (): Child[] => {
    const cur = stateById.get(sim.state) as State;
    const events = sim.availableEvents();
    const auto = sim.enabled(undefined);
    const out: Child[] = [];
    out.push(
      h(
        "div",
        { class: "now", "aria-live": "polite" },
        h("span", { class: "eyebrow" }, cur.kind === "final" ? "Final state" : "Current state"),
        h("b", {}, cur.label),
        cur.doc ? h("p", {}, cur.doc) : null,
        h(
          "div",
          { class: "now-links" },
          cur.value !== undefined ? h("span", { class: "tag gold" }, `value ${cur.value}`) : null,
          cur.machine && byId.has(cur.machine) ? h("a", { class: "btn", href: `#/m/${cur.machine}` }, "Open sub-machine") : null,
        ),
      ),
    );
    out.push(
      h(
        "div",
        { class: "controls" },
        h("button", { class: "btn primary", type: "button", onclick: run, disabled: !events.some((e) => e.enabled) && auto < 0 && timer === undefined }, timer !== undefined ? "Pause" : "Run"),
        h("button", { class: "btn", type: "button", onclick: undo, disabled: !history.length }, "Undo"),
        h("button", { class: "btn", type: "button", onclick: reset }, "Reset"),
        h("button", { class: "btn", type: "button", onclick: share, title: "Copy a link to this state and these variable values" }, "Copy link"),
      ),
    );
    const picked = selState ? stateById.get(selState) : undefined;
    if (picked) out.push(stateCard(picked));
    if (selEdge !== null && m.transitions[selEdge]) out.push(transitionCard(m.transitions[selEdge], selEdge));

    const evBox = h("div", { class: "events" });
    if (auto >= 0) {
      const t = m.transitions[auto];
      evBox.append(h("button", { class: "event", type: "button", onclick: () => fire(undefined) }, "Continue (automatic)", h("span", { class: "to" }, `→ ${label(t.to)}`), t.guard ? h("small", {}, h("code", {}, t.guard)) : null));
    }
    for (const ev of events) {
      const i = sim.enabled(ev.id);
      const def = m.events.find((e) => e.id === ev.id);
      if (i >= 0) {
        const t = m.transitions[i];
        evBox.append(h("button", { class: "event", type: "button", onclick: () => fire(ev.id), title: def?.doc }, def?.label ?? ev.id, h("span", { class: "to" }, `→ ${label(t.to)}`), t.doc ? h("small", {}, t.doc) : null, t.guard ? h("small", {}, h("code", {}, `[${t.guard}]`)) : null));
      } else {
        const guards = m.transitions.filter((t) => t.event === ev.id && (t.from === sim.state || t.from === "*")).map((t) => t.guard ?? "true");
        evBox.append(h("button", { class: "event", type: "button", disabled: true }, def?.label ?? ev.id, h("span", { class: "to" }, "blocked"), h("small", {}, "Needs ", h("code", {}, guards.join("  or  ")))));
      }
    }
    if (!evBox.children.length) evBox.append(h("p", { class: "empty" }, cur.kind === "final" ? "This is a final state. Reset, undo, or jump to another state." : "No event leaves this state. Reset, undo, or click a state and make it current."));
    out.push(h("section", {}, h("h3", {}, "Events"), evBox));

    if (m.variables.length) {
      const box = h("div", { class: "vars" });
      for (const role of ["input", "internal", "output"] as const) {
        const vs = m.variables.filter((v) => v.role === role);
        if (!vs.length) continue;
        box.append(h("div", { class: "role" }, role === "input" ? "Inputs" : role === "internal" ? "Internal state" : "Outputs"), ...vs.map((v) => varEditor(v.name)));
      }
      out.push(h("section", {}, h("h3", {}, "Variables"), box));
    }

    const list = h("ol", { class: "log" });
    for (const item of log.slice(0, 200)) {
      if (item.error) {
        list.append(h("li", { class: "err" }, item.error));
        continue;
      }
      const st = item.step as Step;
      const t = st.transition;
      const li = h(
        "li",
        { onclick: () => select(null, st.index) },
        h("div", { class: "hd" }, h("b", {}, `${label(st.from)} → ${label(st.to)}`), h("i", {}, `#${item.n} ${st.auto ? "auto" : (t.event ?? "")}`)),
        t.doc ? h("p", {}, t.doc) : null,
        t.guard ? h("code", {}, `[${t.guard}]`) : null,
        t.actions?.length ? h("code", {}, t.actions.join("; ")) : null,
        t.calls?.length ? h("code", { class: "calls" }, "calls ", ...fnLinks(t.calls, m.id)) : null,
        t.returns ? h("code", {}, `returns ${t.returns}`) : null,
      );
      list.append(li);
    }
    out.push(h("section", {}, h("h3", {}, "Trace", h("span", {}, log.length ? `${log.length} entries` : "")), log.length ? list : h("p", { class: "empty" }, "Fire an event to start the trace.")));
    return out;
  };

  const detailsPane = (): Child[] => {
    const parent = m.parent ? byId.get(m.parent) : undefined;
    const ch = childrenOf(m.id);
    return [
      h(
        "dl",
        { class: "kv" },
        h("dt", {}, "Kind"), h("dd", {}, displayName(m.kind)),
        h("dt", {}, "Level"), h("dd", {}, `${m.level} (${LEVELS[m.level]})`),
        h("dt", {}, "Slice"), h("dd", {}, h("a", { href: `#/s/${m.subsystem}` }, displayName(m.subsystem))),
        m.stateVar ? h("dt", {}, "State variable") : null, m.stateVar ? h("dd", {}, h("code", {}, m.stateVar)) : null,
        parent ? h("dt", {}, "Parent") : null, parent ? h("dd", {}, h("a", { href: `#/m/${parent.id}` }, parent.title)) : null,
        h("dt", {}, "Markdown page"), h("dd", {}, h("a", { href: `${REPO}docs/statemachines/machines/${m.subsystem}/${m.id}.md`, rel: "noopener" }, `${m.id}.md`)),
        h("dt", {}, "Export"),
        h(
          "dd",
          { class: "controls" },
          h("a", { class: "btn", href: `${assetRoot}data/m/${m.id}.json`, download: `${m.id}.json` }, "JSON"),
          h("a", { class: "btn", href: `${assetRoot}svg/${m.id}.svg`, download: `${m.id}.svg` }, "SVG"),
          h("button", { class: "btn", type: "button", onclick: () => navigator.clipboard?.writeText(mermaidOf(m)).then(() => toast("Mermaid copied"), () => toast("Clipboard unavailable")) }, "Copy Mermaid"),
        ),
      ),
      h(
        "section",
        {},
        h("h3", {}, "Sources"),
        h(
          "table",
          { class: "tbl" },
          h("thead", {}, h("tr", {}, h("th", {}, "Procedure"), h("th", {}, "Evidence"))),
          h(
            "tbody",
            {},
            ...m.sources.map((s) =>
              h(
                "tr",
                {},
                h("td", {}, s.file ? h("a", { href: REPO + s.file, rel: "noopener" }, h("code", {}, s.function)) : h("code", {}, s.function), s.va ? h("div", { class: "mono", style: "color:var(--muted)" }, `${s.module ?? ""} ${s.va}`) : null),
                h("td", {}, s.basis === "native" ? "native" : "Pascal source"),
              ),
            ),
          ),
        ),
      ),
      ch.length ? h("section", {}, h("h3", {}, "Sub-machines"), machineList(ch)) : null,
      m.events.length
        ? h("section", {}, h("h3", {}, "Events"), h("dl", { class: "kv" }, ...m.events.flatMap((e) => [h("dt", {}, h("code", {}, e.id)), h("dd", {}, e.doc ? `${e.label}. ${e.doc}` : e.label)])))
        : null,
      m.findings?.length ? h("section", {}, h("h3", {}, "Findings"), h("ul", { class: "notes" }, ...m.findings.map((n) => h("li", { class: "finding" }, n)))) : null,
      m.notes?.length ? h("section", {}, h("h3", {}, "Notes and unverified parts"), h("ul", { class: "notes" }, ...m.notes.map((n) => h("li", {}, n)))) : null,
    ];
  };

  const tablePane = (): Child[] => [
    h(
      "table",
      { class: "tbl" },
      h("thead", {}, h("tr", {}, h("th", {}, "#"), h("th", {}, "From → To"), h("th", {}, "Event, guard, meaning"))),
      h(
        "tbody",
        {},
        ...m.transitions.map((t, i) =>
          h(
            "tr",
            { class: `click${selEdge === i ? " on" : ""}`, onclick: () => select(null, i) },
            h("td", {}, String(i)),
            h("td", {}, `${label(t.from)} → ${label(t.to)}`),
            h("td", {}, eventLabel(t.event), t.guard ? h("div", {}, h("code", {}, `[${t.guard}]`)) : null, t.doc ? h("div", { style: "color:var(--ink-2)" }, t.doc) : null),
          ),
        ),
      ),
    ),
  ];

  function update(): void {
    for (const g of svg.querySelectorAll(".fa-state")) {
      const sid = g.getAttribute("data-id") as string;
      g.classList.toggle("is-current", sid === sim.state);
      g.classList.toggle("is-visited", visited.has(sid) && sid !== sim.state);
      g.classList.toggle("is-selected", sid === selState);
    }
    const path = (selState ? pathTo(selState) : null) ?? [];
    const enabled = new Set<number>();
    const auto = sim.enabled(undefined);
    if (auto >= 0) enabled.add(auto);
    for (const ev of sim.availableEvents()) {
      const i = sim.enabled(ev.id);
      if (i >= 0) enabled.add(i);
    }
    for (const g of svg.querySelectorAll(".fa-edge[data-i]")) {
      const i = Number(g.getAttribute("data-i"));
      const t = m.transitions[i];
      const leaves = t.from === sim.state || (t.from === "*" && !sim.isFinal());
      g.classList.toggle("is-enabled", enabled.has(i));
      g.classList.toggle("is-blocked", leaves && !enabled.has(i));
      g.classList.toggle("is-taken", i === lastTaken);
      g.classList.toggle("is-selected", i === selEdge);
      g.classList.toggle("is-path", path.includes(i));
    }
    for (const b of tabButtons) b.setAttribute("aria-selected", String(b.getAttribute("data-tab") === tab));
    const scroll = pane.scrollTop;
    pane.replaceChildren(...((tab === "sim" ? simPane() : tab === "details" ? detailsPane() : tablePane()).filter(Boolean) as Node[]));
    pane.scrollTop = scroll;
    changed = new Set();
  }

  // --- assemble ---
  const chain: Entry[] = [];
  for (let p = entry.parent ? byId.get(entry.parent) : undefined; p; p = p.parent ? byId.get(p.parent) : undefined) chain.unshift(p);
  const crumb = (c: Entry): HTMLElement => h("span", {}, h("a", { href: `#/m/${c.id}` }, c.title));
  const head = h(
    "div",
    { class: "mhead" },
    h("div", { class: "crumbs" }, h("a", { href: "#/" }, "Atlas"), ...chain.filter((c) => c.subsystem !== m.subsystem).map(crumb), h("span", {}, h("a", { href: `#/s/${m.subsystem}` }, displayName(m.subsystem))), ...chain.filter((c) => c.subsystem === m.subsystem).map(crumb)),
    h(
      "div",
      { class: "mtitle" },
      h("h1", {}, m.title),
      h("a", { class: "btn", href: `#/graph?focus=${encodeURIComponent(m.id)}`, title: "Inspect this machine's callers, callees, and neighborhood in the knowledge graph" }, "View in graph"),
    ),
    h(
      "div",
      { class: "mmeta" },
      h("span", { class: "tag gold" }, m.kind),
      h("span", { class: "tag" }, `Level ${m.level} · ${LEVELS[m.level]}`),
      h("span", { class: "tag" }, `${m.states.length} states`),
      h("span", { class: "tag" }, `${m.transitions.length} transitions`),
    ),
    h("p", {}, m.summary),
    ownCurios.length
      ? h(
          "details",
          { class: "curios" },
          h("summary", {}, `Curiosities (${ownCurios.length})`),
          h("ul", { class: "notes" }, ...ownCurios.map((c) => h("li", {}, h("b", {}, c.title), " ", h("span", { class: CURIOSITY_TAGS[c.category] }, CURIOSITY_LABELS[c.category]), " ", c.text))),
          h("a", { href: "#/curiosities" }, "All curiosities"),
        )
      : null,
  );
  canvas.append(
    h("div", { class: "hint" }, "Drag to pan · scroll to zoom · double-click a sub-machine to open it"),
    h(
      "div",
      { class: "zoom" },
      h("button", { class: "btn icon", type: "button", "aria-label": "Zoom in", onclick: () => zoom(0.8) }, "+"),
      h("button", { class: "btn icon", type: "button", "aria-label": "Zoom out", onclick: () => zoom(1.25) }, "−"),
      h("button", { class: "btn", type: "button", onclick: fit }, "Fit"),
    ),
  );
  main.replaceChildren(h("div", { class: "machine" }, h("div", { class: "stage" }, head, canvas), h("aside", { class: "panel", "aria-label": "Simulator" }, h("div", { class: "tabs", role: "tablist" }, ...tabButtons), pane)));
  initialView();
  update();
  const onResize = (): void => {
    if (!canvas.isConnected) {
      window.removeEventListener("resize", onResize);
      stop();
      return;
    }
    initialView();
  };
  window.addEventListener("resize", onResize);
  window.addEventListener("hashchange", stop, { once: true });
}

// ---------- router ----------

async function route(): Promise<void> {
  cleanupView?.();
  cleanupView = undefined;
  const [path, qs = ""] = location.hash.replace(/^#\/?/, "").split("?");
  const [kind, arg] = path.split("/");
  const query = new URLSearchParams(qs);
  const pages: Record<string, () => Promise<void>> = { coverage: viewCoverage, functions: viewFunctions, questions: viewQuestions, curiosities: viewCuriosities, glossary: viewGlossary };
  side.classList.remove("open");
  results.hidden = true;
  for (const a of document.querySelectorAll(".nav a[data-nav]")) a.classList.toggle("on", a.getAttribute("data-nav") === (kind === "graph" || kind in pages ? kind : kind ? "" : "home"));
  const nav = document.querySelector(".nav") as HTMLElement;
  const on = nav.querySelector<HTMLElement>("a.on");
  if (on && nav.scrollWidth > nav.clientWidth) nav.scrollLeft = on.offsetLeft - nav.offsetLeft - 90;
  try {
    updateEditionLinks(kind, arg && decodeURIComponent(arg), query);
    if (!kind) {
      markSide(null, null);
      await viewHome();
    } else if (kind === "graph") {
      markSide(null, null);
      await viewGraph(query);
    } else if (kind === "m" && arg) {
      markSide(decodeURIComponent(arg), null);
      await viewMachine(decodeURIComponent(arg), query);
    } else if (kind === "s" && arg) {
      markSide(null, decodeURIComponent(arg));
      viewSlice(decodeURIComponent(arg));
    } else if (kind in pages) {
      markSide(null, null);
      await pages[kind]();
    } else notFound();
  } catch (err) {
    page(h("div", { class: "hero" }, h("h1", {}, "Could not load this page"), h("p", {}, (err as Error).message)));
  }
  document.title =
    kind === "graph"
      ? "Knowledge Graph · State Machine Atlas"
      : kind === "m" && arg && byId.has(arg)
        ? `${byId.get(arg)?.title} · State Machine Atlas`
        : "Holiday Island: State Machine Atlas";
}

async function boot(): Promise<void> {
  if (isMod) {
    originalLink.removeAttribute("aria-current");
    modLink.setAttribute("aria-current", "true");
    editionScope.textContent = "Includes the project's HD and LAN multiplayer changes";
  }
  [index, originalIndex] = await Promise.all([
    getJson<Entry[]>("data/index.json"),
    isMod ? loadOtherIndex().catch(() => []) : [],
  ]);
  for (const e of index) byId.set(e.id, e);
  for (const e of index) if (e.parent) kids.set(e.parent, [...(kids.get(e.parent) ?? []), e]);
  for (const e of [...index].sort((a, b) => b.level - a.level)) for (const f of e.functions) if (!fnMachine.has(f)) fnMachine.set(f, e.id);
  for (const list of kids.values()) list.sort((a, b) => a.level - b.level || a.title.localeCompare(b.title));
  renderSide();
  setupSearch();
  const menu = document.getElementById("menu") as HTMLButtonElement;
  menu.addEventListener("click", () => menu.setAttribute("aria-expanded", String(side.classList.toggle("open"))));
  window.addEventListener("hashchange", route);
  await route();
}

boot().catch((err) => {
  main.replaceChildren(h("div", { class: "page" }, h("h1", {}, "Could not load the atlas"), h("p", {}, (err as Error).message)));
});
