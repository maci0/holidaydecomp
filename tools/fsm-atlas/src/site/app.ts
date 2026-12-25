import type { CoverageReport } from "../coverage";
import {
  type KnowledgeGraph,
  type ProcedureData,
  withProcedures,
} from "../graph";
import type { Curiosity, Machine } from "../schema";
import { type Child, count, h, phoneWidth } from "./dom";
import type { ChartData } from "./graph-layout";
import {
  type GraphMachineEntry,
  procedureEntry,
  renderGraphView,
} from "./graph-view";
import { renderHome } from "./home";
import { landmark } from "./landmarks";
import { renderMachineView } from "./machine-view";
import { displayName, groupInfo } from "./names";
import {
  type NoteEntry,
  type Term,
  coveragePage,
  curiositiesPage,
  functionsPage,
  glossaryPage,
  kindName,
  messagePage,
  questionsPage,
  slicePage,
} from "./pages";
import { type Entry, matchReason, searchMachines } from "./search";

const isMod = new URLSearchParams(location.search).get("edition") === "mod";
const assetRoot = isMod ? "mod/" : "";
const SITE = "Holiday Island state machine atlas";

const byKey = <T extends HTMLElement>(id: string): T =>
  document.getElementById(id) as T;
const main = byKey("main");
const side = byKey("side");
const menu = byKey<HTMLButtonElement>("menu");
const more = byKey<HTMLButtonElement>("more");
const moreList = byKey("more-list");
const phone = window.matchMedia(phoneWidth);
const q = byKey<HTMLInputElement>("q");
const results = byKey("results");
const originalLink = byKey<HTMLAnchorElement>("edition-original");
const modLink = byKey<HTMLAnchorElement>("edition-mod");

let index: Entry[] = [];
let originalIndex: Entry[] = [];
const byId = new Map<string, Entry>();
const kids = new Map<string, Entry[]>();
const fnMachine = new Map<string, string>();
let cleanupView: (() => void) | undefined;

// ---------- data ----------

async function getJson<T>(path: string, root = assetRoot): Promise<T> {
  const url = root + path;
  const r = await fetch(url);
  if (!r.ok) throw new Error(`${url}: ${r.status}`);
  return (await r.json()) as T;
}

// Each file is fetched once. A failed fetch is tried again the next time.
const files = new Map<string, Promise<unknown>>();
function load<T>(path: string, root = assetRoot): Promise<T> {
  const key = root + path;
  let file = files.get(key) as Promise<T> | undefined;
  if (!file) {
    file = getJson<T>(path, root);
    files.set(key, file);
    file.catch(() => files.delete(key));
  }
  return file;
}
const loadOtherIndex = (): Promise<Entry[]> =>
  load<Entry[]>("data/index.json", isMod ? "" : "mod/");
const loadCuriosities = (): Promise<Curiosity[]> =>
  load<Curiosity[]>("data/curiosities.json");

const slices = (): string[] =>
  [...new Set(index.map((e) => e.subsystem))].sort();
const childrenOf = (id: string): Entry[] => kids.get(id) ?? [];
const machinesOf = (c: Curiosity): string[] => [
  c.machine,
  ...(c.machines ?? []),
];

// ---------- editions ----------

function editionUrl(mod: boolean, hash = location.hash): URL {
  const url = new URL(location.href);
  if (mod) url.searchParams.set("edition", "mod");
  else url.searchParams.delete("edition");
  url.hash = hash;
  return url;
}

function updateEditionLinks(
  kind: string,
  id?: string,
  query?: URLSearchParams,
): void {
  const hash = location.hash;
  modLink.href = editionUrl(true, hash).href;
  let originalHash = hash;
  if (isMod && kind === "graph" && query) {
    const clean = new URLSearchParams(query);
    const focus = clean.get("focus");
    if (focus && !originalIndex.some((e) => e.id === focus))
      clean.delete("focus");
    const slice = clean.get("slice");
    if (slice && !originalIndex.some((e) => e.subsystem === slice))
      clean.delete("slice");
    originalHash = `#/graph${clean.size ? `?${clean}` : ""}`;
  } else if (
    isMod &&
    (kind === "m" || kind === "s") &&
    !originalIndex.some((e) => (kind === "m" ? e.id : e.subsystem) === id)
  ) {
    originalHash = "#/";
  }
  originalLink.href = editionUrl(false, originalHash).href;
}

// ---------- the machine directory ----------

function treeNode(e: Entry, slice: string): HTMLElement {
  const own = childrenOf(e.id).filter((c) => c.subsystem === slice);
  return h(
    "li",
    {},
    h("a", { href: `#/m/${e.id}`, "data-id": e.id, title: e.summary }, e.title),
    own.length ? h("ul", {}, ...own.map((c) => treeNode(c, slice))) : null,
  );
}

function renderSide(): void {
  const groups = slices().map((s) => {
    const own = index.filter((e) => e.subsystem === s);
    const roots = own
      .filter((e) => !(e.parent && byId.get(e.parent)?.subsystem === s))
      .sort((a, b) => a.level - b.level || a.title.localeCompare(b.title));
    const list = h(
      "ul",
      { id: `side-${s}` },
      ...roots.map((e) => treeNode(e, s)),
    );
    const section = h("section", {
      "data-slice": s,
      style: `--group:${groupInfo(s).color}`,
    });
    const fold = h("button", {
      type: "button",
      class: "fold",
      "aria-expanded": "false",
      "aria-controls": `side-${s}`,
      "aria-label": `Machines in ${displayName(s)}`,
      onclick: () =>
        fold.setAttribute(
          "aria-expanded",
          String(section.classList.toggle("unfolded")),
        ),
    });
    section.append(
      h(
        "h2",
        {},
        landmark(s),
        h("a", { href: `#/s/${s}` }, displayName(s)),
        h("small", {}, String(own.length)),
        fold,
      ),
      list,
    );
    return section;
  });
  side.append(h("div", { class: "directory" }, ...groups));
}

function markSide(id: string | null, slice: string | null): void {
  for (const el of side.querySelectorAll("[aria-current=page]"))
    el.removeAttribute("aria-current");
  for (const el of side.querySelectorAll(".unfolded")) {
    el.classList.remove("unfolded");
    el.querySelector(".fold")?.setAttribute("aria-expanded", "false");
  }
  const el = id
    ? side.querySelector(`a[data-id="${CSS.escape(id)}"]`)
    : slice
      ? side.querySelector(`section[data-slice="${CSS.escape(slice)}"] h2 a`)
      : null;
  el?.setAttribute("aria-current", "page");
  const section = el?.closest("section");
  section?.classList.add("unfolded");
  section?.querySelector(".fold")?.setAttribute("aria-expanded", "true");
}

// ---------- header ----------

function setSide(open: boolean): void {
  side.classList.toggle("open", open);
  menu.setAttribute("aria-expanded", String(open));
  document.body.classList.toggle("sheet-open", open && phone.matches);
  if (open) {
    setMore(false);
    const here = side.querySelector("[aria-current=page]");
    if (here) here.scrollIntoView({ block: "nearest" });
    else side.scrollTop = 0;
    side.focus({ preventScroll: true });
  }
}

// On a phone these links are part of the menu sheet and always shown.
function setMore(open: boolean): void {
  moreList.hidden = !open && !phone.matches;
  more.setAttribute("aria-expanded", String(open));
}

function setupHeader(): void {
  // On a phone the links and the edition switch live in the menu sheet.
  const links = byKey("links");
  const edition = byKey("edition");
  const header = document.querySelector(".top") as HTMLElement;
  const place = (): void => {
    setSide(false);
    setMore(phone.matches);
    if (phone.matches) side.prepend(links, edition);
    else {
      menu.after(links);
      header.append(edition);
    }
    (menu.firstElementChild as HTMLElement).textContent = phone.matches
      ? "Menu"
      : "Machines";
  };
  place();
  const roomy = window.matchMedia("(min-width: 1241px)");
  const hint = (): void => {
    q.placeholder = roomy.matches
      ? "Search machines, procedures, states"
      : "Search";
  };
  hint();
  roomy.addEventListener("change", hint);
  phone.addEventListener("change", place);
  menu.addEventListener("click", () =>
    setSide(!side.classList.contains("open")),
  );
  more.addEventListener("click", () => {
    setSide(false);
    setMore(!!moreList.hidden);
  });
  document.addEventListener("click", (ev) => {
    const t = ev.target as HTMLElement;
    if (!phone.matches && !t.closest("#more, #more-list")) setMore(false);
    if (
      side.classList.contains("open") &&
      (t.closest("#side a") || !t.closest("#side, #menu"))
    )
      setSide(false);
  });
  side.addEventListener("focusout", (ev) => {
    const next = ev.relatedTarget as HTMLElement | null;
    if (next && !next.closest("#side, #menu")) setSide(false);
  });
  moreList.addEventListener("focusout", (ev) => {
    const next = ev.relatedTarget as HTMLElement | null;
    if (!phone.matches && next && !next.closest("#more-list, #more"))
      setMore(false);
  });
  document.addEventListener("keydown", (ev) => {
    if (ev.key !== "Escape") return;
    if (side.classList.contains("open")) {
      setSide(false);
      menu.focus();
    } else if (!phone.matches && !moreList.hidden) {
      setMore(false);
      more.focus();
    }
  });
}

function setupSearch(): void {
  let active = -1;
  const close = (): void => {
    results.hidden = true;
    q.setAttribute("aria-expanded", "false");
    q.removeAttribute("aria-activedescendant");
  };
  const mark = (at: number): void => {
    active = at;
    const options = [...results.querySelectorAll<HTMLElement>("[role=option]")];
    options.forEach((o, i) =>
      o.setAttribute("aria-selected", String(i === at)),
    );
    options[at]?.scrollIntoView({ block: "nearest" });
    if (options[at]) q.setAttribute("aria-activedescendant", options[at].id);
    else q.removeAttribute("aria-activedescendant");
  };
  const show = (): void => {
    if (!q.value.trim()) {
      close();
      return;
    }
    const found = searchMachines(index, q.value);
    results.replaceChildren(
      ...found.map((e, i) =>
        h(
          "div",
          { role: "option", id: `result-${i}`, "aria-selected": "false" },
          h(
            "a",
            { href: `#/m/${e.id}`, tabindex: "-1" },
            h("i", {
              class: "k-machine",
              style: `background:${groupInfo(e.subsystem).color}`,
            }),
            h("b", {}, e.title),
            h(
              "small",
              {},
              matchReason(e, q.value) ??
                `${displayName(e.subsystem)}, ${kindName(e.kind).toLowerCase()} with ${count(e.states, "state")}`,
            ),
          ),
        ),
      ),
    );
    if (!found.length)
      results.replaceChildren(
        h(
          "div",
          { class: "empty" },
          "No machine matches. Try a procedure name such as DispatchAccountingTick, or a word such as auction.",
        ),
      );
    results.hidden = false;
    q.setAttribute("aria-expanded", "true");
    mark(found.length ? 0 : -1);
  };
  q.addEventListener("input", show);
  q.addEventListener("focus", show);
  q.addEventListener("keydown", (ev) => {
    const links = [...results.querySelectorAll<HTMLAnchorElement>("a[href]")];
    if (
      (ev.key === "ArrowDown" || ev.key === "ArrowUp") &&
      !results.hidden &&
      links.length
    ) {
      ev.preventDefault();
      mark(
        (active + (ev.key === "ArrowDown" ? 1 : -1) + links.length) %
          links.length,
      );
    } else if (ev.key === "Enter" && !results.hidden && links.length) {
      location.hash = links[Math.max(active, 0)].getAttribute("href") as string;
      close();
      q.blur();
    } else if (ev.key === "Escape") {
      close();
      q.blur();
    }
  });
  q.addEventListener("blur", (ev) => {
    if (!results.contains(ev.relatedTarget as Node | null))
      setTimeout(close, 150);
  });
  document.addEventListener("click", (ev) => {
    const t = ev.target as HTMLElement;
    if (!t.closest(".search") || t.closest("a")) close();
  });
  document.addEventListener("keydown", (ev) => {
    const t = ev.target as HTMLElement;
    if (
      ev.key !== "/" ||
      ev.ctrlKey ||
      ev.metaKey ||
      ev.altKey ||
      /^(INPUT|SELECT|TEXTAREA)$/.test(t.tagName)
    )
      return;
    ev.preventDefault();
    q.focus();
    q.select();
  });
}

// ---------- pages ----------

function page(content: Child[]): void {
  main.replaceChildren(h("div", { class: "page" }, ...content));
  window.scrollTo(0, 0);
}

function notFound(): void {
  page(
    messagePage(
      "Not on this chart",
      "No page has this address. Search for a machine, or go back to the start.",
      h("a", { class: "btn solid", href: "#/" }, "Back to the start"),
      h("a", { class: "btn", href: "#/graph" }, "Open the graph"),
    ),
  );
}

// Offer the other edition when only it has the machine or group.
async function elsewhere(
  find: (e: Entry) => boolean,
  name: (e: Entry) => string,
): Promise<void> {
  const hash = location.hash;
  const other = isMod
    ? undefined
    : (await loadOtherIndex().catch(() => [])).find(find);
  if (location.hash !== hash) return;
  if (!other) {
    notFound();
    return;
  }
  page(
    messagePage(
      name(other),
      "This is behavior the HD + network mod adds. The original game does not have it.",
      h(
        "a",
        { class: "btn solid", href: editionUrl(true, hash).href },
        "Open in HD + network mod",
      ),
    ),
  );
}

async function viewGraph(query: URLSearchParams): Promise<void> {
  const detailed = query.get("nodes") !== "machines";
  type Laid<T> = T & { layout: number[] };
  const [graph, curios, procedures] = await Promise.all([
    load<Laid<KnowledgeGraph>>("data/graph.json"),
    loadCuriosities(),
    detailed ? load<Laid<ProcedureData>>("data/procedures.json") : undefined,
  ]);
  if (!location.hash.startsWith("#/graph")) return;
  const nodes = new Map<string, GraphMachineEntry>(byId);
  for (const p of procedures?.nodes ?? []) nodes.set(p.id, procedureEntry(p));
  window.scrollTo(0, 0);
  cleanupView = renderGraphView({
    main,
    byId: nodes,
    graph: procedures ? withProcedures(graph, procedures) : graph,
    layout: (procedures ?? graph).layout,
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

async function viewMachine(id: string, query: URLSearchParams): Promise<void> {
  const entry = byId.get(id);
  if (!entry) {
    await elsewhere(
      (e) => e.id === id,
      (e) => e.title,
    );
    return;
  }
  const [machine, svgText, curios] = await Promise.all([
    load<Machine>(`data/m/${id}.json`),
    fetch(`${assetRoot}svg/${id}.svg`).then((r) => {
      if (!r.ok) throw new Error(`svg/${id}.svg: ${r.status}`);
      return r.text();
    }),
    loadCuriosities(),
  ]);
  if (location.hash.split("?")[0] !== `#/m/${encodeURIComponent(id)}`) return;
  window.scrollTo(0, 0);
  cleanupView = renderMachineView({
    main,
    entry,
    machine,
    svgText,
    curiosities: curios.filter((c) => machinesOf(c).includes(id)),
    byId,
    childrenOf,
    fnMachine,
    assetRoot,
    query,
    shareUrl: (hash) => editionUrl(isMod, hash).href,
  });
}

type Route = { title: string; about?: string; view: () => Promise<void> };

function routeOf(
  kind: string,
  arg: string | undefined,
  query: URLSearchParams,
): Route | null {
  const list = (title: string, view: () => Promise<Child[]>): Route => ({
    title,
    view: async () => {
      const hash = location.hash;
      const content = await view();
      if (location.hash === hash) page(content);
    },
  });
  if (!kind) {
    return {
      title: "",
      view: async () => {
        const hash = location.hash;
        const [chart, curios, cov] = await Promise.all([
          load<ChartData>("data/chart.json"),
          loadCuriosities(),
          load<CoverageReport>("data/coverage.json"),
        ]);
        if (location.hash === hash)
          cleanupView = renderHome({
            main,
            index,
            byId,
            chart,
            curiosities: curios,
            coverage: cov,
            isMod,
          });
      },
    };
  }
  if (kind === "graph")
    return {
      title: "Graph",
      about:
        "A chart of every state machine and Pascal procedure of Holiday Island, and what calls what.",
      view: () => viewGraph(query),
    };
  if (kind === "m" && arg)
    return {
      title: byId.get(arg)?.title ?? "Machine",
      about: byId.get(arg)?.summary,
      view: () => viewMachine(arg, query),
    };
  if (kind === "s" && arg) {
    const own = index.filter((e) => e.subsystem === arg);
    return own.length
      ? list(displayName(arg), async () => slicePage(arg, own))
      : {
          title: displayName(arg),
          view: () =>
            elsewhere(
              (e) => e.subsystem === arg,
              () => displayName(arg),
            ),
        };
  }
  if (kind === "coverage")
    return list("Coverage", async () =>
      coveragePage(await load<CoverageReport>("data/coverage.json"), byId),
    );
  if (kind === "functions")
    return list("Functions", async () => functionsPage(index));
  if (kind === "questions")
    return list("Open questions", async () =>
      questionsPage(await load<NoteEntry[]>("data/notes.json")),
    );
  if (kind === "curiosities")
    return list("Curiosities", async () =>
      curiositiesPage(await loadCuriosities(), byId),
    );
  if (kind === "glossary")
    return list("Glossary", async () =>
      glossaryPage(await load<Term[]>("data/glossary.json")),
    );
  return null;
}

const homeAbout =
  document.querySelector("meta[name=description]")?.getAttribute("content") ??
  "";

async function route(first = false): Promise<void> {
  cleanupView?.();
  cleanupView = undefined;
  const [path, qs = ""] = location.hash.replace(/^#\/?/, "").split("?");
  const [kind, raw] = path.split("/");
  const query = new URLSearchParams(qs);
  let arg: string | undefined;
  try {
    arg = raw && decodeURIComponent(raw);
  } catch {
    arg = raw;
  }
  setSide(false);
  for (const a of document.querySelectorAll("[data-nav]")) {
    if (a.getAttribute("data-nav") === kind)
      a.setAttribute("aria-current", "page");
    else a.removeAttribute("aria-current");
  }
  more.classList.toggle("on", !!moreList.querySelector("[aria-current]"));
  menu.classList.toggle("on", kind === "m" || kind === "s");
  markSide(
    kind === "m" ? (arg ?? null) : null,
    kind === "s" ? (arg ?? null) : null,
  );
  updateEditionLinks(kind, arg, query);
  const found = routeOf(kind, arg, query);
  document.title = found?.title ? `${found.title}: ${SITE}` : SITE;
  document
    .querySelector("meta[name=description]")
    ?.setAttribute("content", found?.about ?? homeAbout);
  document.body.classList.toggle("fixed", kind === "graph" || kind === "m");
  try {
    if (found) await found.view();
    else notFound();
  } catch (err) {
    page(
      messagePage(
        "This page did not load",
        `The file could not be read (${(err as Error).message}). Check the connection, then try again.`,
        h(
          "button",
          { class: "btn solid", type: "button", onclick: () => void route() },
          "Try again",
        ),
      ),
    );
  }
  document.body.classList.add("ready");
  // The link that was followed is gone or closed again: the next Tab starts in the new page.
  if (!first) main.focus({ preventScroll: true });
}

// The first page is laid out in its real fonts, but a slow font never holds it back for long.
const fonts = (): Promise<unknown> =>
  Promise.race([
    Promise.all(
      [
        "800 20px 'Barlow Condensed'",
        "600 20px 'Barlow Condensed'",
        "400 16px 'IBM Plex Sans'",
      ].map((f) => document.fonts.load(f)),
    ),
    new Promise((done) => setTimeout(done, 900)),
  ]);

async function boot(): Promise<void> {
  if (isMod) {
    originalLink.removeAttribute("aria-current");
    modLink.setAttribute("aria-current", "true");
  }
  setupHeader();
  setupSearch();
  [index, originalIndex] = await Promise.all([
    load<Entry[]>("data/index.json"),
    isMod ? loadOtherIndex().catch(() => []) : [],
    fonts(),
  ]);
  for (const e of index) byId.set(e.id, e);
  for (const e of index)
    if (e.parent) kids.set(e.parent, [...(kids.get(e.parent) ?? []), e]);
  for (const e of [...index].sort((a, b) => b.level - a.level))
    for (const f of e.functions) if (!fnMachine.has(f)) fnMachine.set(f, e.id);
  for (const list of kids.values())
    list.sort((a, b) => a.level - b.level || a.title.localeCompare(b.title));
  renderSide();
  window.addEventListener("hashchange", () => void route());
  // The address after the # is the route, so this link moves the focus itself.
  byKey("skip").addEventListener("click", (ev) => {
    ev.preventDefault();
    main.focus();
  });
  await route(true);
}

boot().catch((err) => {
  page(
    messagePage(
      "The atlas did not load",
      `The list of machines could not be read (${(err as Error).message}). Check the connection, then reload the page.`,
    ),
  );
  document.body.classList.add("ready");
});
