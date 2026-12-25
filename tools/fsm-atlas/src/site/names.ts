export const REPO = "https://github.com/maci0/holidaydecomp/blob/main/";

const ACRONYMS = new Set(["fsm", "ui"]);

// Display form of a slice or kind id: "economy" becomes "Economy", "ui" becomes "UI".
export const displayName = (id: string): string =>
  ACRONYMS.has(id)
    ? id.toUpperCase()
    : id.charAt(0).toUpperCase() + id.slice(1);

export const LEVELS = [
  "Process",
  "Overview",
  "Feature",
  "Component",
  "Micro",
  "Procedure",
];

export const KIND_NAMES: Record<string, string> = {
  fsm: "State machine",
  dispatcher: "Dispatcher",
  sequence: "Sequence",
  lifecycle: "Lifecycle",
  protocol: "Protocol",
  flags: "Flags",
  procedure: "Procedure",
};

export type GroupInfo = { color: string; about: string };

// One color per group of machines, all readable with ink text on them, and what a player finds in it.
const GROUPS: Record<string, GroupInfo> = {
  app: {
    color: "#ffbf3c",
    about: "Starting, pausing, ending and leaving the game",
  },
  economy: {
    color: "#58b878",
    about: "Monthly accounts, auctions, finance and scenario results",
  },
  media: {
    color: "#f58bb0",
    about: "Drawing, music, sound effects and the calendar",
  },
  network: {
    color: "#8fe2d9",
    about: "Two players on one island over a network",
  },
  objects: {
    color: "#b39cf0",
    about: "Planes, whales, traffic, building sites, loans and disasters",
  },
  storage: {
    color: "#9db4c4",
    about: "Save games, map files, resources and the news",
  },
  ui: {
    color: "#bcd84e",
    about: "Buttons, menus, shortcuts, hints and high scores",
  },
  world: {
    color: "#d9a066",
    about: "Terrain, rivers, rival companies and sabotage",
  },
};

export const groupInfo = (slice: string): GroupInfo =>
  GROUPS[slice] ?? { color: "#fff1d2", about: "" };
