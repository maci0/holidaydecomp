import type { CoverageReport } from "../coverage";
import type { Curiosity } from "../schema";
import { type Child, art, count, h } from "./dom";
import { landmark, landmarkMarkup } from "./landmarks";
import { KIND_NAMES, LEVELS, REPO, displayName, groupInfo } from "./names";
import type { Entry } from "./search";

export type NoteEntry = {
  id: string;
  title: string;
  subsystem: string;
  notes: string[];
  findings: string[];
};
export type Term = { term: string; meaning: string };

export const CATEGORY_NAMES: Record<Curiosity["category"], string> = {
  exploit: "Exploit",
  bug: "Bug",
  dead: "Dead code",
  odd: "Odd",
};
const BASIS_TEXT: Record<Curiosity["basis"], string> = {
  native: "Read in the shipped program's code",
  source: "Read in the recovered Pascal source",
  observed: "Seen in a recorded game",
};
const VERDICTS: Record<string, { name: string; text: string }> = {
  machine: { name: "Machine", text: "has a state machine of its own" },
  "part-of": { name: "Part of one", text: "covered by another file's machine" },
  lookup: { name: "Table", text: "looks values up, keeps no state" },
  stateless: { name: "No state", text: "keeps no state between calls" },
  unruled: { name: "Open", text: "not read yet" },
};

export type Band = {
  title: string;
  lede: Child;
  color: string;
  group: string;
  dark?: boolean;
  crumbs?: [string, string][];
  aside?: Child[];
};

// The head of a page: a strip of poster with a landmark in front of a low sun, cut by the page's own horizon.
export function band({
  title,
  lede,
  color,
  group,
  dark,
  crumbs = [],
  aside = [],
}: Band): HTMLElement {
  return h(
    "header",
    { class: `band${dark ? " dark" : ""}`, style: `--band:${color}` },
    h(
      "div",
      { class: "wrap" },
      h(
        "nav",
        { class: "crumbs", "aria-label": "Place in the atlas" },
        h("a", { href: "#/" }, "Atlas"),
        ...crumbs.map(([text, href]) => h("a", { href }, text)),
      ),
      h("h1", {}, title),
      h("p", { class: "lede" }, lede),
      aside.length ? h("div", { class: "controls" }, ...aside) : null,
    ),
    art(
      `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 320 180" aria-hidden="true"><circle cx="170" cy="180" r="136" class="sun-3"/><circle cx="170" cy="180" r="112" class="sun-2"/><circle cx="170" cy="180" r="88" class="sun-1"/><g transform="translate(106 60) scale(2)">${landmarkMarkup(group)}</g></svg>`,
      "sunset",
    ),
  );
}

export const sheet = (...content: Child[]): HTMLElement =>
  h("div", { class: "wrap sheet" }, ...content);

// Text with the parts that match the filter marked.
function marked(text: string, needle: string): Child[] {
  const at = needle ? text.toLowerCase().indexOf(needle) : -1;
  return at < 0
    ? [text]
    : [
        text.slice(0, at),
        h("mark", {}, text.slice(at, at + needle.length)),
        text.slice(at + needle.length),
      ];
}

type Option = { id: string; text: string; n: number };

// A filter box with optional choice buttons. Both rows keep their value while the list under them changes.
function filterBar(
  label: string,
  options: Option[],
  change: (text: string, option: string) => number,
): { el: HTMLElement; run: () => void } {
  let option = options[0]?.id ?? "";
  const found = h("p", { class: "found", role: "status" });
  const input = h("input", {
    class: "field",
    type: "search",
    placeholder: label,
    "aria-label": label,
    autocomplete: "off",
    spellcheck: "false",
    oninput: () => run(),
  }) as HTMLInputElement;
  const chips = options.map((o) => {
    const b = h(
      "button",
      { class: "chip", type: "button", onclick: () => pick(o.id) },
      o.text,
      h("b", {}, String(o.n)),
    );
    b.dataset.id = o.id;
    return b;
  });
  const pick = (id: string): void => {
    option = id;
    run();
  };
  const run = (): void => {
    for (const c of chips)
      c.setAttribute("aria-pressed", String(c.dataset.id === option));
    const n = change(input.value.trim().toLowerCase(), option);
    found.textContent = n
      ? `${n.toLocaleString("en")} shown`
      : "Nothing matches. Try a shorter word.";
  };
  return {
    el: h(
      "div",
      { class: "filterbar" },
      input,
      chips.length
        ? h(
            "div",
            { class: "chips", role: "group", "aria-label": "Show" },
            ...chips,
          )
        : null,
      found,
    ),
    run,
  };
}

const groupOptions = (groups: string[]): Option[] => [
  { id: "", text: "All", n: groups.length },
  ...[...new Set(groups)].sort().map((g) => ({
    id: g,
    text: displayName(g),
    n: groups.filter((x) => x === g).length,
  })),
];

export function machineRows(list: Entry[]): HTMLElement {
  return h(
    "ul",
    { class: "rows" },
    ...list.map((e) =>
      h(
        "li",
        {},
        h(
          "a",
          { class: "row", href: `#/m/${e.id}` },
          h("i", {
            class: "k-machine",
            style: `background:${groupInfo(e.subsystem).color}`,
          }),
          h("b", {}, e.title),
          h("span", { class: "sum" }, e.summary),
          h(
            "span",
            { class: "size" },
            h("span", {}, count(e.states, "state")),
            h("span", {}, count(e.transitions, "transition")),
          ),
        ),
      ),
    ),
  );
}

export function slicePage(slice: string, list: Entry[]): Child[] {
  const g = groupInfo(slice);
  const levels = LEVELS.map((name, level) => ({
    name,
    list: list
      .filter((e) => e.level === level)
      .sort((a, b) => a.title.localeCompare(b.title)),
  })).filter((l) => l.list.length);
  return [
    band({
      title: displayName(slice),
      lede: `${g.about}. ${count(list.length, "machine")} with ${count(
        list.reduce((a, e) => a + e.states, 0),
        "state",
      )} and ${count(
        list.reduce((a, e) => a + e.transitions, 0),
        "transition",
      )}.`,
      color: g.color,
      group: slice,
      aside: [
        h(
          "a",
          { class: "btn", href: `#/graph?slice=${encodeURIComponent(slice)}` },
          "Show it in the graph",
        ),
      ],
    }),
    sheet(
      ...levels.map((l) =>
        h(
          "section",
          { class: "block" },
          h("h2", {}, l.name),
          machineRows(l.list),
        ),
      ),
    ),
  ];
}

export function coveragePage(
  cov: CoverageReport,
  byId: ReadonlyMap<string, Entry>,
): Child[] {
  const list = h("div", { class: "cov" });
  const short = (file: string): string => file.split("/").pop() ?? file;
  const files = [...cov.files].sort((a, b) =>
    short(a.file).localeCompare(short(b.file)),
  );
  const bar = filterBar(
    "Filter files, machines and reasons",
    [
      { id: "", text: "All", n: files.length },
      ...Object.entries(VERDICTS)
        .map(([id, v]) => ({
          id,
          text: v.name,
          n: files.filter((f) => f.verdict === id).length,
        }))
        .filter((o) => o.n),
    ],
    (text, verdict) => {
      const shown = files.filter(
        (f) =>
          (!verdict || f.verdict === verdict) &&
          `${f.file} ${f.slice} ${f.machine ?? ""} ${f.machine ? (byId.get(f.machine)?.title ?? "") : ""} ${f.reason ?? ""}`
            .toLowerCase()
            .includes(text),
      );
      const slices = [...new Set(shown.map((f) => f.slice))].sort();
      list.replaceChildren(
        ...slices.map((s) => {
          const own = shown.filter((f) => f.slice === s);
          return h(
            "section",
            { class: "covgroup", style: `--group:${groupInfo(s).color}` },
            h(
              "h2",
              {},
              landmark(s),
              h("a", { href: `#/s/${s}` }, displayName(s)),
              h("small", {}, count(own.length, "file")),
            ),
            h(
              "ul",
              {},
              ...own.map((f) =>
                h(
                  "li",
                  {},
                  h(
                    "a",
                    {
                      class: "file",
                      href: REPO + f.file,
                      rel: "noopener",
                      title: "Open the file on GitHub",
                    },
                    h("code", {}, ...marked(short(f.file), text)),
                  ),
                  h(
                    "span",
                    {
                      class: `verdict v-${f.verdict}`,
                      title: VERDICTS[f.verdict]?.text,
                    },
                    VERDICTS[f.verdict]?.name ?? f.verdict,
                  ),
                  h(
                    "p",
                    {},
                    f.machine
                      ? h(
                          "a",
                          { href: `#/m/${f.machine}` },
                          ...marked(
                            byId.get(f.machine)?.title ?? f.machine,
                            text,
                          ),
                        )
                      : null,
                    f.reason ? h("span", {}, ...marked(f.reason, text)) : null,
                  ),
                ),
              ),
            ),
          );
        }),
      );
      return shown.length;
    },
  );
  bar.run();
  const share = (a: number, b: number): string =>
    b ? `${Number(((100 * a) / b).toFixed(1))}%` : "none";
  return [
    band({
      title: "Coverage",
      lede: `${cov.ruled} of ${cov.candidates} Pascal files have a ruling: which machine describes the file, or why it has none.`,
      color: "#2e9be6",
      group: "world",
    }),
    sheet(
      h(
        "dl",
        { class: "tally" },
        h(
          "div",
          {},
          h("dt", {}, "Machines"),
          h("dd", {}, cov.machines.toLocaleString("en")),
        ),
        h(
          "div",
          {},
          h("dt", {}, "States"),
          h("dd", {}, cov.states.toLocaleString("en")),
        ),
        h(
          "div",
          {},
          h("dt", {}, "Transitions"),
          h("dd", {}, cov.transitions.toLocaleString("en")),
        ),
        h(
          "div",
          {},
          h("dt", {}, "Transitions with a source line"),
          h("dd", {}, share(cov.transitionsWithSrc, cov.transitions)),
        ),
        h(
          "div",
          {},
          h("dt", {}, "Procedures cited"),
          h("dd", {}, cov.sourceFunctions.toLocaleString("en")),
        ),
      ),
      h(
        "p",
        { class: "note" },
        `Counted are all units under src/main and HOLIDAY.DPR. The share of files with a ruling, ${share(cov.ruled, cov.candidates)}, says nothing about how complete each machine is. `,
        h("a", { href: "#/questions" }, "Open questions"),
        " lists what was not verified.",
      ),
      bar.el,
      list,
    ),
  ];
}

export function functionsPage(index: Entry[]): Child[] {
  const users = new Map<string, Entry[]>();
  for (const e of index)
    for (const f of new Set(e.functions))
      users.set(f, [...(users.get(f) ?? []), e]);
  const rows = [...users].sort((a, b) => a[0].localeCompare(b[0]));
  const list = h("div", { class: "fns" });
  const letters = h("nav", {
    class: "letters",
    "aria-label": "Jump to a letter",
  });
  const bar = filterBar("Filter procedures and machines", [], (text) => {
    const shown = rows.filter(
      ([f, es]) =>
        f.toLowerCase().includes(text) ||
        es.some((e) => e.title.toLowerCase().includes(text)),
    );
    const groups = new Map<string, typeof rows>();
    for (const r of shown)
      groups.set(r[0][0].toUpperCase(), [
        ...(groups.get(r[0][0].toUpperCase()) ?? []),
        r,
      ]);
    letters.replaceChildren(
      ...[...groups.keys()].map((l) =>
        h(
          "button",
          {
            type: "button",
            onclick: () =>
              list
                .querySelector(`[data-letter="${l}"]`)
                ?.scrollIntoView({ block: "start" }),
          },
          l,
        ),
      ),
    );
    list.replaceChildren(
      ...[...groups].map(([letter, own]) =>
        h(
          "section",
          { "data-letter": letter },
          h("h2", {}, letter),
          h(
            "ul",
            {},
            ...own.map(([f, es]) =>
              h(
                "li",
                {},
                h("code", {}, ...marked(f, text)),
                h(
                  "span",
                  {},
                  ...es.flatMap((e, i) => [
                    i ? ", " : null,
                    h(
                      "a",
                      {
                        href: `#/m/${e.id}`,
                        style: `--group:${groupInfo(e.subsystem).color}`,
                      },
                      ...marked(e.title, text),
                    ),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return shown.length;
  });
  bar.run();
  return [
    band({
      title: "Functions",
      lede: `${count(rows.length, "game function")}, each with the machines that were read from it.`,
      color: "#12b5b0",
      group: "ui",
    }),
    sheet(h("div", { class: "sticky" }, bar.el, letters), list),
  ];
}

export function questionsPage(all: NoteEntry[]): Child[] {
  const findings = all.filter((e) => e.findings.length);
  const noted = all.filter((e) => e.notes.length);
  const list = h("div", { class: "qas" });
  const bar = filterBar(
    "Filter machines and notes",
    groupOptions(noted.map((e) => e.subsystem)),
    (text, group) => {
      const shown = noted
        .filter((e) => !group || e.subsystem === group)
        .map((e) => ({
          e,
          notes: e.title.toLowerCase().includes(text)
            ? e.notes
            : e.notes.filter((n) => n.toLowerCase().includes(text)),
        }))
        .filter((x) => x.notes.length);
      list.replaceChildren(
        ...shown.map(({ e, notes }) =>
          h(
            "section",
            { class: "qa", style: `--group:${groupInfo(e.subsystem).color}` },
            h(
              "h3",
              {},
              h("a", { href: `#/m/${e.id}` }, ...marked(e.title, text)),
              h("small", {}, displayName(e.subsystem)),
            ),
            h("ul", {}, ...notes.map((n) => h("li", {}, ...marked(n, text)))),
          ),
        ),
      );
      return shown.length;
    },
  );
  bar.run();
  return [
    band({
      title: "Open questions",
      lede: "What the atlas does not claim: parts of a machine that were not traced line by line, and places where the code does something else than it first suggests.",
      color: "#8fe2d9",
      group: "app",
    }),
    sheet(
      findings.length
        ? h(
            "section",
            { class: "block" },
            h("h2", {}, "Findings"),
            h(
              "div",
              { class: "findings" },
              ...findings.flatMap((e) =>
                e.findings.map((f) =>
                  h(
                    "div",
                    {},
                    h("h3", {}, h("a", { href: `#/m/${e.id}` }, e.title)),
                    h("p", {}, f),
                  ),
                ),
              ),
            ),
          )
        : null,
      h(
        "section",
        { class: "block" },
        h("h2", {}, "Notes and unverified parts"),
        bar.el,
        list,
      ),
    ),
  ];
}

function evidence(ref: string): HTMLElement {
  const m = /^(src\/[\w./-]+):(\d+)(?:-(\d+))?$/.exec(ref);
  if (!m) return h("code", {}, ref);
  return h(
    "a",
    {
      href: `${REPO}${m[1]}#L${m[2]}${m[3] ? `-L${m[3]}` : ""}`,
      rel: "noopener",
    },
    h("code", {}, ref.replace("src/main/", "")),
  );
}

const slug = (title: string): string =>
  title
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/^-|-$/g, "");

export function curiositiesPage(
  all: Curiosity[],
  byId: ReadonlyMap<string, Entry>,
): Child[] {
  const list = h("div", { class: "curios" });
  const chips = h("div", {
    class: "chips",
    role: "group",
    "aria-label": "Show",
  });
  const show = (cat: string): void => {
    list.replaceChildren(
      ...all
        .filter((c) => cat === "" || c.category === cat)
        .map((c) => {
          const group = byId.get(c.machine)?.subsystem ?? "";
          const others = (c.machines ?? []).filter((id) => byId.has(id));
          return h(
            "article",
            {
              class: "curio",
              id: slug(c.title),
              style: `--group:${groupInfo(group).color}`,
            },
            h("div", { class: "plate" }, landmark(group)),
            h(
              "div",
              {},
              h(
                "p",
                { class: "what" },
                h("b", {}, CATEGORY_NAMES[c.category]),
                ` in ${displayName(group)}`,
              ),
              h("h2", {}, c.title),
              h("p", {}, c.text),
              h(
                "div",
                { class: "controls" },
                h(
                  "a",
                  { class: "btn solid", href: `#/m/${c.machine}` },
                  `Run ${byId.get(c.machine)?.title ?? c.machine}`,
                ),
              ),
              others.length
                ? h(
                    "p",
                    { class: "also" },
                    "Also in ",
                    ...others.flatMap((id, i) => [
                      i ? ", " : null,
                      h("a", { href: `#/m/${id}` }, byId.get(id)?.title ?? id),
                    ]),
                  )
                : null,
              h(
                "details",
                {},
                h("summary", {}, BASIS_TEXT[c.basis]),
                h(
                  "p",
                  {},
                  ...c.evidence.flatMap((e, i) => [
                    i ? ", " : null,
                    evidence(e),
                  ]),
                ),
              ),
            ),
          );
        }),
    );
    for (const b of chips.querySelectorAll("button"))
      b.setAttribute("aria-pressed", String(b.dataset.cat === cat));
  };
  const chip = (cat: string, text: string, n: number): HTMLElement => {
    const b = h(
      "button",
      { class: "chip", type: "button", onclick: () => show(cat) },
      text,
      h("b", {}, String(n)),
    );
    b.dataset.cat = cat;
    return b;
  };
  chips.append(chip("", "All", all.length));
  for (const [cat, text] of Object.entries(CATEGORY_NAMES)) {
    const n = all.filter((c) => c.category === cat).length;
    if (n) chips.append(chip(cat, text, n));
  }
  show("");
  return [
    band({
      title: "Curiosities",
      lede: "Strange, unused and broken things found in the resort's code. Every entry cites the lines that show it; none was tried in a running game unless it says so.",
      color: "#ffbf3c",
      group: "objects",
    }),
    sheet(
      all.length ? chips : null,
      all.length ? list : h("p", { class: "empty" }, "None recorded yet."),
    ),
  ];
}

export function glossaryPage(terms: Term[]): Child[] {
  const list = h("dl", { class: "gloss" });
  const bar = filterBar("Filter terms", [], (text) => {
    const shown = terms.filter((t) =>
      `${t.term} ${t.meaning}`.toLowerCase().includes(text),
    );
    list.replaceChildren(
      ...shown.map((t) =>
        h(
          "div",
          {},
          h("dt", {}, ...marked(t.term, text)),
          h("dd", {}, ...marked(t.meaning, text)),
        ),
      ),
    );
    return shown.length;
  });
  bar.run();
  return [
    band({
      title: "Glossary",
      lede: "Words used in machine titles, states, events and notes.",
      color: "#d9a066",
      group: "storage",
    }),
    sheet(
      terms.length ? bar.el : null,
      terms.length
        ? list
        : h("p", { class: "empty" }, "No terms recorded yet."),
    ),
  ];
}

export function messagePage(
  title: string,
  text: Child,
  ...actions: Child[]
): Child[] {
  return [
    band({ title, lede: text, color: "#2e9be6", group: "app", aside: actions }),
  ];
}

export const kindName = (kind: string): string => KIND_NAMES[kind] ?? kind;
