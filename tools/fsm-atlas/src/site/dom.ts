export type Child = Node | string | null | undefined | false;
export type Attrs = Record<
  string,
  string | number | boolean | ((e: Event) => void) | undefined
>;

export function h(
  tag: string,
  attrs: Attrs = {},
  ...kids: Child[]
): HTMLElement {
  const el = document.createElement(tag);
  for (const [k, v] of Object.entries(attrs)) {
    if (v === undefined || v === false) continue;
    if (typeof v === "function")
      el.addEventListener(k.slice(2), v as EventListener);
    else if (k === "class") el.className = String(v);
    else if (v === true) el.setAttribute(k, "");
    else el.setAttribute(k, String(v));
  }
  for (const c of kids) if (c) el.append(c);
  return el;
}

// Markup written in this site's own source, never data.
export function art(markup: string, cls?: string): Element {
  const t = document.createElement("template");
  t.innerHTML = markup.trim();
  const el = t.content.firstElementChild as Element;
  if (cls) el.setAttribute("class", cls);
  return el;
}

// The same width as the first phone rule of the style sheet.
export const phoneWidth = "(max-width: 860px)";
export const reducedMotion = (): boolean =>
  window.matchMedia("(prefers-reduced-motion: reduce)").matches;

export function toast(text: string): void {
  const el = h("div", { class: "toast", role: "status" }, text);
  document.body.append(el);
  setTimeout(() => el.remove(), 2200);
}

export const count = (n: number, one: string, many = `${one}s`): string =>
  `${n.toLocaleString("en")} ${n === 1 ? one : many}`;

// Replace the content of a live pane. The control that had the keyboard keeps it, found again by its data-key.
export function refill(
  pane: HTMLElement,
  content: Child[],
  fallback?: string,
): void {
  const active = document.activeElement;
  const key =
    active instanceof HTMLElement && pane.contains(active)
      ? (active.dataset.key ?? "")
      : null;
  const scroll = pane.scrollTop;
  pane.replaceChildren(...(content.filter(Boolean) as Node[]));
  pane.scrollTop = scroll;
  if (key === null) return;
  const same = key
    ? pane.querySelector<HTMLElement>(
        `[data-key="${CSS.escape(key)}"]:not(:disabled)`,
      )
    : null;
  (
    same ??
    (fallback ? pane.querySelector<HTMLElement>(fallback) : null) ??
    pane
  ).focus({ preventScroll: true });
}

// Tabs with the usual keys: arrows move between them.
export function tablist<T extends string>(
  label: string,
  tabs: readonly (readonly [T, string])[],
  panel: string,
  pick: (tab: T) => void,
): { el: HTMLElement; mark(tab: T): void } {
  const buttons = tabs.map(([id, text]) =>
    h(
      "button",
      {
        type: "button",
        role: "tab",
        id: `tab-${id}`,
        "aria-controls": panel,
        "data-tab": id,
        onclick: () => pick(id),
      },
      text,
    ),
  );
  const el = h(
    "div",
    { class: "tabs", role: "tablist", "aria-label": label },
    ...buttons,
  );
  el.addEventListener("keydown", (ev) => {
    const step = ev.key === "ArrowRight" ? 1 : ev.key === "ArrowLeft" ? -1 : 0;
    const at = buttons.indexOf(document.activeElement as HTMLElement);
    if (!step || at < 0) return;
    ev.preventDefault();
    const next = (at + step + buttons.length) % buttons.length;
    pick(tabs[next][0]);
    buttons[next].focus();
  });
  const mark = (tab: T): void => {
    for (const b of buttons) {
      const on = b.dataset.tab === tab;
      b.setAttribute("aria-selected", String(on));
      b.tabIndex = on ? 0 : -1;
    }
  };
  return { el, mark };
}
