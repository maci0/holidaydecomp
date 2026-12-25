import type { Machine } from "./schema";

export function retail(m: Machine): Machine | null {
  const notes = m.notes ?? [];
  switch (m.id) {
    case "holiday-island":
      m.events = m.events.filter((e) => e.id !== "explore-network");
      m.states = m.states.filter((s) => s.id !== "network");
      m.transitions = m.transitions.filter((t) => t.from !== "network" && t.to !== "network");
      m.sources = m.sources.filter((s) => s.function !== "StartLanGame");
      m.notes = [notes[0], "The diagrams follow the reconstructed German and English Win16 editions."];
      break;
    case "app-overview":
      m.notes = ["The diagrams follow the reconstructed German and English Win16 editions.", ...notes.slice(1)];
      break;
    case "app-end-menu":
      m.notes = [...notes.slice(0, 2), "The caller that shows TEndeform is outside this slice."];
      break;
    case "app-progress-window":
      m.notes = [notes[0], "The percent bar is drawn through PMenuControlDispatchView (WASNUN.PAS:140-147)."];
      break;
    case "app-program-entry":
      m.summary = "The Win16 program checks the module usage count to refuse a second running copy. The first copy creates the background form, validates installation paths, creates the other seventeen forms and enters Application.Run.";
      m.variables = m.variables.filter((v) => v.name !== "win32");
      for (const v of m.variables) {
        if (v.name === "other_copy") v.doc = "GetModuleUsage exceeds one because another Holiday Island instance is running.";
      }
      for (const s of m.states) {
        if (s.id === "already-running") s.doc = "The program exits before creating any windows.";
        if (s.id === "shutdown") s.doc = "Application.Run returned. The English edition restores the saved error mode.";
      }
      m.transitions = m.transitions.filter((t) => t.guard !== "other_copy && win32");
      for (const t of m.transitions) {
        if (t.guard === "other_copy && !win32") t.guard = "other_copy";
        if (t.to === "shutdown") t.doc = "The message loop ended. The English edition restores the saved error mode.";
      }
      break;
  }
  if (m.notes) m.notes = m.notes.filter((note) => !note.startsWith("Experimental:"));
  return m;
}
