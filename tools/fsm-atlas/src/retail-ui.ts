import type { Machine } from "./schema";

function removeVariables(m: Machine, ...names: string[]): void {
  m.variables = m.variables.filter(({ name }) => !names.includes(name));
}

function removeGuardedTransitions(m: Machine, ...guards: string[]): void {
  m.transitions = m.transitions.filter(({ guard }) => guard === undefined || !guards.includes(guard));
}

function replaceGuards(m: Machine, guards: Record<string, string | null>): void {
  for (const transition of m.transitions) {
    if (transition.guard === undefined || !Object.hasOwn(guards, transition.guard)) continue;
    const replacement = guards[transition.guard];
    if (replacement === null) delete transition.guard;
    else transition.guard = replacement;
  }
}

function projectTimer(m: Machine): void {
  removeVariables(m, "lanGuest", "lanPaused");
  removeGuardedTransitions(m, "!lanGuest && lanPaused", "lanGuest");
  replaceGuards(m, {
    "lanGuest || !lanPaused": null,
    "!lanGuest && !simulationPaused": "!simulationPaused",
    "lanGuest || simulationPaused": "simulationPaused",
    "!lanGuest": null,
    "earthquake && !lanGuest && accountingTicks == 1": "earthquake && accountingTicks == 1",
    "earthquake && !lanGuest && accountingTicks != 1": "earthquake && accountingTicks != 1",
    "!earthquake || lanGuest": "!earthquake",
  });
  const callNames: Record<string, string> = {
    "EREIGN.AdvanceEventActors (authoritative only)": "EREIGN.AdvanceEventActors",
    "EREIGN.SpawnWorldAndViewportActors (authoritative only)": "EREIGN.SpawnWorldAndViewportActors",
  };
  for (const transition of m.transitions) {
    if (transition.guard === "!simulationPaused") {
      transition.doc = "Increment the calendar and accounting counters while simulation is unpaused.";
    }
    if (transition.guard === "simulationPaused") {
      transition.doc = "Skip calendar and accounting while the simulation is paused.";
    }
    if (transition.guard === "!earthquake") {
      transition.doc = "Continue without earthquake effects when no quake is active.";
    }
    if (transition.calls) transition.calls = transition.calls.map(call => callNames[call] ?? call);
  }
  m.notes = [
    "Each timer event runs the automatic phases once. Context hint hit tests, actor and monitor work, and viewport geometry remain calls.",
    "Status, calendar, accounting and phase counters initialize at zero for simulation. Game speed is supplied as a tick period.",
  ];
}

export function retail(m: Machine): Machine | null {
  switch (m.id) {
    case "ui-info-box":
      removeVariables(m, "lanMatch", "lanGuest");
      removeGuardedTransitions(
        m,
        "lanMatch && lanGuest && action <= 3",
        "lanMatch && !lanGuest && action <= 3",
        "lanMatch && action == 4",
      );
      replaceGuards(m, {
        "action == 0 && !lanMatch": "action == 0",
        "action == 1 && !lanMatch": "action == 1",
        "action == 2 && !lanMatch": "action == 2",
        "action == 3 && !lanMatch": "action == 3",
        "action == 4 && !lanMatch && retailAuctionIdle": "action == 4 && retailAuctionIdle",
        "!lanMatch && !retailAuctionIdle && action == 4": "!retailAuctionIdle && action == 4",
      });
      break;
    case "ui-main-animation-timer":
      projectTimer(m);
      break;
    case "ui-main-shortcuts":
      removeVariables(m, "lanMatch");
      removeGuardedTransitions(m, "mods == 3 && lanMatch");
      replaceGuards(m, { "mods == 3 && !lanMatch": "mods == 3" });
      m.notes = [
        "Key events group aliases. Numpad direction keys share the directional pan events. DATEN.FacingRotationTables controls next and previous orientation.",
        "The German game of 1996 also exposes two timer-interval adjustments under the triple modifier combination.",
      ];
      break;
    case "ui-vertical-scrollbar":
      removeVariables(m, "hd");
      removeGuardedTransitions(m, "leftHeld && hd");
      replaceGuards(m, { "leftHeld && interior && !hd": "leftHeld && interior" });
      m.notes = [
        "Press input is the hit result after the left-only Shift check and the arrow, track and thumb boundary tests.",
        "Thumb dragging accepts only interior pointer Y positions.",
      ];
      break;
    case "ui-overview":
      m.notes = [
        "The links open local panel lifecycles and callable subsystems. The variants of 1996 and 1997 appear where their source branches differ.",
      ];
      break;
    case "ui-build-menu":
      m.notes = [
        "Hit tests and button priority are exposed as a decoded control number. List selection and preview rendering are delegated to Pascal calls. Title drag and list scrolling are outside this model.",
        "The key handler of the 1997 builds skips menu item 10 when cycling in scenario 10.",
      ];
      break;
    case "ui-building-overview":
      m.notes = ["Table construction, scrolling and row hit tests provide the selection and mode inputs."];
      break;
    case "ui-compass":
      m.notes = [
        "Map facing can also change elsewhere. The facing input represents the current value when the compass reopens. The selected facing output tracks the displayed choice.",
      ];
      for (const transition of m.transitions) {
        if (transition.event === "collapse-button") {
          transition.calls = ["CollapseCompass", "CompassToggle.ClearSelection", "CompassImage.Refresh"];
        }
      }
      break;
    case "ui-credits":
      m.notes = [
        "Each visit creates a credits form. The 1997 editions load the background from the upgrade directory.",
      ];
      break;
  }
  return m;
}
