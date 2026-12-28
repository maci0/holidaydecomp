import type { CoverageReport } from "../coverage";
import type { Curiosity } from "../schema";
import { type Child, art, count, h, reducedMotion } from "./dom";
import type { ChartData } from "./graph-layout";
import { landmark, picture } from "./landmarks";
import { displayName, groupInfo } from "./names";
import { type Isle, type Point, type Scene, course, drawScene } from "./scene";
import type { Entry } from "./search";

export type HomeContext = {
  main: HTMLElement;
  index: Entry[];
  byId: ReadonlyMap<string, Entry>;
  chart: ChartData;
  curiosities: Curiosity[];
  coverage: CoverageReport;
  isMod: boolean;
};

// Good machines to begin with: what you do there, and what the code shows. Left out where an edition lacks the machine.
const FIRST: [string, string, string][] = [
  [
    "whale-actor",
    "Send a whale across the bay",
    "It swims one tile at a time and vanishes when the water ahead is not deep enough.",
  ],
  [
    "plane-landing",
    "Land a plane on soap",
    "It circles, waits for the runway, and skids off the end if a rival soaped it.",
  ],
  [
    "auction-hammer",
    "Bid against the rivals",
    "Each bid raises the price by five percent and starts the hammer again.",
  ],
  [
    "sabotage-window",
    "Order an act of sabotage",
    "Pick one from the list, press Apply, and the next click hits a rival's tile.",
  ],
  [
    "island-disaster",
    "Shake the island",
    "A storm surge, an earthquake or an oil spill, from start to end.",
  ],
  [
    "ui-main-shortcuts",
    "Press the hidden money key",
    "One shortcut on the main screen asks for a billion.",
  ],
  [
    "company-loan",
    "Borrow from the bank",
    "One step at a time, up to the limit, with interest worked out after every change.",
  ],
  [
    "lan-peer",
    "Connect two players",
    "Dial or accept, approve, play, and clean up when the line drops.",
  ],
  [
    "app-end-menu",
    "Try to leave",
    "Two ways to cancel, one to quit, and a farewell movie.",
  ],
];

export function renderHome(ctx: HomeContext): () => void {
  const { main, index, byId, chart, curiosities, isMod } = ctx;
  const groups = chart.islands.map((i) => i.slice);
  const chartPicture = h("div", { class: "picture" });
  const isles = h(
    "nav",
    { class: "isles", "aria-label": "Groups of machines" },
    ...groups.map((s) =>
      h(
        "a",
        { href: `#/s/${s}`, "data-slice": s },
        h(
          "span",
          {},
          h("b", {}, displayName(s)),
          h(
            "small",
            {},
            count(
              chart.islands.find((i) => i.slice === s)?.machines ?? 0,
              "machine",
            ),
          ),
        ),
      ),
    ),
  );
  const words = h(
    "div",
    { class: "words" },
    h("h1", {}, "Take the island apart"),
    h(
      "p",
      {},
      `Holiday Island is a resort game from 1996. This chart holds its code as ${index.length} state machines, read from the recovered Pascal source. Every one runs in your browser.`,
    ),
    h(
      "div",
      { class: "controls" },
      h(
        "a",
        { class: "btn go big", href: "#/m/auction-lifecycle" },
        "Run an auction",
      ),
      h("a", { class: "btn big", href: "#/graph" }, "Open the graph"),
    ),
  );
  const hero = h("section", { class: "hero" }, chartPicture, words, isles);

  // ---------- the boat ----------
  let scene: Scene | null = null;
  let boat: SVGGElement | null = null;
  let plot: SVGPathElement | null = null;
  let at: Point = { x: 0, y: 0 };
  let scale = 1;
  let frame = 0;
  const put = (p: Point, k: number, flip: boolean): void => {
    at = p;
    scale = k;
    boat?.setAttribute(
      "transform",
      `translate(${p.x.toFixed(1)},${p.y.toFixed(1)}) scale(${(flip ? -k : k).toFixed(3)},${k.toFixed(3)})`,
    );
  };
  // At the shore of the island, above its name.
  const berth = (i: Isle): Point & { k: number } => {
    const k = 0.62 + i.k * 0.5;
    return {
      x: Math.min(i.x + i.w * 0.5, hero.clientWidth - 24 * k),
      y: Math.min(i.y + i.h * 0.42, i.label.y0 - 2),
      k,
    };
  };
  const sail = (slice: string, ms: number): void => {
    const isle = scene?.isles.find((i) => i.slice === slice);
    if (!isle || !plot) return;
    cancelAnimationFrame(frame);
    const from = { ...at };
    const fromScale = scale;
    const to = berth(isle);
    const { mid, d } = course(from, to, scene?.isles.map((i) => i.label) ?? []);
    plot.setAttribute("d", d);
    if (reducedMotion()) {
      plot.setAttribute("d", "");
      put(to, to.k, false);
      return;
    }
    const start = performance.now();
    const step = (now: number): void => {
      const t = Math.min(Math.max((now - start) / ms, 0), 1);
      const e = t < 0.5 ? 2 * t * t : 1 - (2 - 2 * t) ** 2 / 2;
      const u = 1 - e;
      put(
        {
          x: u * u * from.x + 2 * u * e * mid.x + e * e * to.x,
          y: u * u * from.y + 2 * u * e * mid.y + e * e * to.y,
        },
        fromScale + (to.k - fromScale) * e,
        to.x < from.x,
      );
      if (t < 1) frame = requestAnimationFrame(step);
    };
    frame = requestAnimationFrame(step);
  };

  // ---------- the picture ----------
  let drawn = "";
  const draw = (): void => {
    const w = hero.clientWidth;
    const tall = w <= 860;
    hero.style.minHeight = tall
      ? `${words.offsetHeight + 12 + Math.min(Math.max(w * 1.12, 400), 620)}px`
      : "";
    const height = hero.clientHeight;
    if (!w || drawn === `${w}x${height}`) return;
    const first = !drawn;
    drawn = `${w}x${height}`;
    const horizon = tall ? words.offsetHeight + 34 : Math.round(height * 0.36);
    scene = drawScene(
      chart,
      w,
      height,
      horizon,
      tall
        ? 0
        : Math.round(
            Math.min(w * 0.42, words.offsetLeft + words.offsetWidth + 10),
          ),
      (slice) => {
        const name = isles.querySelector<HTMLElement>(
          `[data-slice="${slice}"] span`,
        );
        return { w: name?.offsetWidth ?? 0, h: name?.offsetHeight ?? 0 };
      },
    );
    const svg = art(scene.svg);
    chartPicture.replaceChildren(svg);
    boat = svg.querySelector<SVGGElement>(".boat");
    plot = svg.querySelector<SVGPathElement>(".plot");
    for (const i of scene.isles) {
      const link = isles.querySelector<HTMLElement>(
        `[data-slice="${i.slice}"]`,
      );
      if (!link) continue;
      const above = 74 * i.k;
      link.style.cssText = `left:${(i.x - i.w / 2).toFixed(1)}px;top:${(i.y - above).toFixed(1)}px;width:${i.w.toFixed(1)}px;height:${(i.label.y0 + 2 - i.y + above).toFixed(1)}px`;
    }
    cancelAnimationFrame(frame);
    const harbor = scene.isles.find((i) => i.slice === "app") ?? scene.isles[0];
    if (first && !reducedMotion()) {
      put(scene.start, 1.15, false);
      sail(harbor.slice, 2200);
    } else {
      const b = berth(harbor);
      put(b, b.k, false);
    }
  };
  for (const link of isles.querySelectorAll<HTMLElement>("a")) {
    const go = (): void => sail(link.dataset.slice as string, 620);
    link.addEventListener("pointerenter", (ev) => {
      if (ev.pointerType === "mouse") go();
    });
    link.addEventListener("focus", () => {
      if (link.matches(":focus-visible")) go();
    });
  }

  // ---------- below the picture ----------
  const first = FIRST.filter(([id]) => byId.has(id)).slice(0, 8);
  const postcards = curiosities.filter((c) => byId.has(c.machine));
  let postcardIndex = Math.max(
    0,
    postcards.findIndex((c) => c.machine === "ui-main-shortcuts"),
  );
  const postcardTitle = h("h2", {});
  const postcardText = h("p", {});
  const postcardLink = h("a", { class: "btn solid big" }, "Run this machine");
  const showPostcard = (): void => {
    const postcard = postcards[postcardIndex];
    postcardTitle.textContent = postcard.title;
    postcardText.textContent = postcard.text;
    postcardLink.setAttribute("href", `#/m/${postcard.machine}`);
  };
  if (postcards.length) showPostcard();

  const total = (pick: (e: Entry) => number): number =>
    index.reduce((a, e) => a + pick(e), 0);
  const content: Child[] = [
    h(
      "section",
      { class: "trips" },
      h(
        "div",
        { class: "wrap" },
        h("h2", {}, "Start with one of these"),
        h(
          "p",
          { class: "lede" },
          "A machine is a diagram you can run. Press an event and watch where it leads, or change a value to open another route.",
        ),
        h(
          "ul",
          {},
          ...first.map(([id, verb, text]) => {
            const e = byId.get(id) as Entry;
            return h(
              "li",
              {},
              h(
                "a",
                {
                  href: `#/m/${id}`,
                  style: `--group:${groupInfo(e.subsystem).color}`,
                },
                h("span", { class: "stamp" }, picture(id, e.subsystem)),
                h("b", {}, verb),
                h("span", { class: "sum" }, text),
                h(
                  "small",
                  {},
                  `${count(e.states, "state")}, ${count(e.transitions, "transition")}`,
                ),
              ),
            );
          }),
        ),
      ),
    ),
    h(
      "section",
      { class: "tiles", "aria-label": "All groups" },
      ...groups.map((s) =>
        h(
          "a",
          { href: `#/s/${s}`, style: `--group:${groupInfo(s).color}` },
          h("h2", {}, displayName(s)),
          h("p", {}, groupInfo(s).about),
          h(
            "small",
            {},
            count(index.filter((e) => e.subsystem === s).length, "machine"),
          ),
          landmark(s),
        ),
      ),
      h(
        "a",
        {
          href: "#/graph",
          class: `chart-tile${groups.length % 2 ? "" : " full"}`,
        },
        h("h2", {}, "The whole chart"),
        h(
          "p",
          {},
          `Every machine and Pascal procedure, and the ${chart.links.toLocaleString("en")} links between them. Find the shortest route from one to another.`,
        ),
        h("small", {}, "Open the graph"),
      ),
    ),
    postcards.length
      ? h(
          "section",
          { class: "teaser" },
          h(
            "div",
            { class: "wrap" },
            h(
              "div",
              {
                class: "postcard",
                "aria-live": "polite",
                "aria-atomic": "true",
              },
              postcardTitle,
              postcardText,
            ),
            h(
              "div",
              { class: "controls" },
              postcardLink,
              postcards.length > 1
                ? h(
                    "button",
                    {
                      class: "btn big",
                      type: "button",
                      onclick: () => {
                        postcardIndex =
                          (postcardIndex +
                            1 +
                            Math.floor(
                              Math.random() * (postcards.length - 1),
                            )) %
                          postcards.length;
                        showPostcard();
                      },
                    },
                    "Surprise me",
                  )
                : null,
              h(
                "a",
                { href: "#/curiosities" },
                `See all ${curiosities.length} curiosities`,
              ),
            ),
          ),
        )
      : null,
    h(
      "section",
      { class: "wrap tail" },
      h("h2", {}, "Where it comes from"),
      h(
        "div",
        {},
        h(
          "p",
          {},
          `The ${count(index.length, "machine")} have ${count(
            total((e) => e.states),
            "state",
          )} and ${count(
            total((e) => e.transitions),
            "transition",
          )}. Each transition names the line of Pascal it was read from.`,
        ),
        h(
          "p",
          {},
          h("a", { href: "#/coverage" }, "Coverage"),
          " shows which files were read, ",
          h("a", { href: "#/functions" }, "Functions"),
          " finds a procedure, ",
          h("a", { href: "#/questions" }, "Open questions"),
          " lists what is not verified, and the ",
          h("a", { href: "#/glossary" }, "Glossary"),
          " explains the words.",
        ),
        h(
          "p",
          {},
          isMod
            ? "You are looking at Plus, this project's 32-bit version of the game with HD graphics, LAN play and both languages."
            : "You are looking at the original German and English game. Plus is this project's 32-bit version with HD graphics, LAN play and both languages.",
        ),
      ),
    ),
  ];
  main.replaceChildren(h("div", { class: "home" }, hero, ...content));
  window.scrollTo(0, 0);
  draw();
  const observer = new ResizeObserver(draw);
  observer.observe(hero);
  return () => {
    observer.disconnect();
    cancelAnimationFrame(frame);
  };
}
