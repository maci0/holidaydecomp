const ACRONYMS = new Set(["fsm", "ui"]);

// Display form of a slice or kind id: "economy" becomes "Economy", "ui" becomes "UI".
export const displayName = (id: string): string =>
  ACRONYMS.has(id)
    ? id.toUpperCase()
    : id.charAt(0).toUpperCase() + id.slice(1);
