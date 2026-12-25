export type Entry = {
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
  // Group and Pascal file of its first source, for its place on the chart.
  unit: string;
};

const termsOf = (text: string): string[] =>
  text.toLowerCase().split(/\s+/).filter(Boolean);

// Machines whose title, id, group, procedures, states or summary contain every word; titles first, broad machines before narrow ones.
export function searchMachines(index: readonly Entry[], text: string): Entry[] {
  const terms = termsOf(text);
  if (!terms.length) return [];
  const scored: [number, Entry][] = [];
  for (const e of index) {
    const title = e.title.toLowerCase();
    const hay =
      `${title} ${e.id} ${e.subsystem} ${e.functions.join(" ")} ${e.stateNames.join(" ")} ${e.summary}`.toLowerCase();
    if (!terms.every((t) => hay.includes(t))) continue;
    let score = e.level;
    for (const t of terms)
      if (title.includes(t) || e.id.includes(t)) score -= 10;
    scored.push([score, e]);
  }
  return scored
    .sort((a, b) => a[0] - b[0])
    .slice(0, 30)
    .map((s) => s[1]);
}

// Why a machine was found when its title does not show it: the procedure or state that matched.
export function matchReason(e: Entry, text: string): string | null {
  const terms = termsOf(text);
  if (!terms.length || terms.every((t) => e.title.toLowerCase().includes(t)))
    return null;
  const hit = (list: readonly string[]): string | undefined =>
    list.find((n) => terms.some((t) => n.toLowerCase().includes(t)));
  const fn = hit(e.functions);
  if (fn) return `procedure ${fn}`;
  // State names come in pairs of id and label.
  const at = e.stateNames.findIndex((n) =>
    terms.some((t) => n.toLowerCase().includes(t)),
  );
  if (at >= 0)
    return `state ${e.stateNames[at - (at % 2) + 1] ?? e.stateNames[at]}`;
  return null;
}
