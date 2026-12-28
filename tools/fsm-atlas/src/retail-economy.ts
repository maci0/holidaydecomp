import type { Machine } from "./schema";

export function retail(m: Machine): Machine | null {
  const removeState = (id: string) => {
    m.states = m.states.filter((state) => state.id !== id);
    m.transitions = m.transitions.filter((edge) => edge.from !== id && edge.to !== id);
  };
  const dropGuard = (guard: string) => {
    m.transitions = m.transitions.filter((edge) => edge.guard !== guard);
  };
  const dropVariable = (name: string) => {
    m.variables = m.variables.filter((variable) => variable.name !== name);
  };
  const reviseNote = (prefix: string, replacement?: string) => {
    m.notes = m.notes?.flatMap((note) =>
      note.startsWith(prefix) ? (replacement ? [replacement] : []) : [note]);
  };
  const usesLanMatch = new Set([
    "auction-lifecycle", "finance-actions", "finance-ledger",
    "rival-bankruptcy-watch", "scenario-outcome-check",
  ]);

  switch (m.id) {
    case "economy-overview":
      reviseNote("Retail means the Win16", "The original Win16 releases are the German game of 1996 (MAIN) and those of 1997 (ENGLISH and the German ERWEITERT).");
      break;
    case "accounting-month-phases":
      reviseNote("In PLUS builds", "Finance bookings in this phase schedule apply to owner 1.");
      break;
    case "accounting-annual-rollover": {
      const playerOwned = m.variables.find((variable) => variable.name === "ownedByPlayer");
      if (playerOwned) playerOwned.doc = "1 when the building belongs to the player (owner 1).";
      reviseNote("Rival buildings get Condition", "Rival buildings get Condition 127 without paying. Only the player's balance is charged.");
      reviseNote("The renovation period table", "The renovation period table is indexed by owner id through DATEN.RenovationPeriods. Its period values come from the finance window cycle tables (finance-actions).");
      break;
    }
    case "auction-lifecycle":
      dropGuard("lanMatch != 0");
      reviseNote("ResolveAuctionWithComputerBid: Win16", "ResolveAuctionWithComputerBid sets Attempt := 100 to stop the offer loop.");
      reviseNote("Bid window scaling");
      break;
    case "auction-settlement":
      reviseNote("Win16 ends the offer loop", "A successful offer ends the loop by setting Attempt := 100.");
      break;
    case "rival-bankruptcy-watch": {
      dropGuard("lanMatch != 0");
      const scan = m.transitions.find((edge) => edge.from === "start" && edge.to === "scan-rivals");
      if (scan) scan.doc = "Scan the rival companies for bankruptcy at accounting phase 100.";
      break;
    }
    case "scenario-outcome-check": {
      removeState("lan-decide");
      const test = m.transitions.find((edge) => edge.from === "start" && edge.to === "test-win");
      if (test) test.doc = "Check the victory condition while the scenario remains undecided.";
      reviseNote("The LAN branch");
      break;
    }
    case "finance-actions": {
      m.summary = "On tab 0 a button pressed on mouse-down acts on mouse-up if the pointer is still over it. The six actions take or repay a loan step, cycle renovation, or adjust advertising between 0 and 7.";
      m.sources = m.sources.filter((source) => source.function !== "ApplyLanFinanceAction");
      dropVariable("isGuest");
      dropGuard("stillOver != 0 && lanMatch != 0 && isGuest != 0");
      dropGuard("stillOver != 0 && lanMatch != 0 && isGuest == 0");
      for (const edge of m.transitions) {
        if (edge.guard === "toggleHit != 0 && lanMatch == 0") {
          edge.doc = "A value toggle consumed the click.";
        }
        if (edge.guard) edge.guard = edge.guard.replace("(toggleHit == 0 || lanMatch != 0)", "toggleHit == 0");
      }
      reviseNote("The LAN host path");
      break;
    }
    case "finance-ledger": {
      removeState("lan-tracking");
      m.states.push({
        id: "clearing", label: "Clear accounts", kind: "choice",
        doc: "ClearFinanceAccountValues zeros the previous and current account rows.",
      });
      for (const edge of m.transitions) {
        if (edge.event === "book") edge.doc = "Add the amount to the finance window's row.";
        if (edge.event === "new-game") {
          edge.to = "clearing";
          edge.doc = "Start clearing both accounting years for a new game.";
          edge.src = "GELDMENU.PAS:1201";
          delete edge.actions;
        }
      }
      m.transitions.push({
        from: "clearing", to: "tracking", actions: ["current = 0", "previous = 0"],
        doc: "Zero the current and previous accounting rows and return to tracking.",
        src: "GELDMENU.PAS:1206",
      });
      break;
    }
  }
  if (usesLanMatch.has(m.id)) {
    dropVariable("lanMatch");
    for (const edge of m.transitions) {
      if (edge.guard === "lanMatch == 0") {
        delete edge.guard;
      } else if (edge.guard) {
        edge.guard = edge.guard.replace("lanMatch == 0 && ", "").replace(" && lanMatch == 0", "");
      }
    }
  }
  return m;
}
