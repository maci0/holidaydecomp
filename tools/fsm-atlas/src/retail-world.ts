import type { Machine } from "./schema";

export function retail(m: Machine): Machine | null {
  switch (m.id) {
    case "world-overview":
      m.notes = [
        "The atlas follows independent game call sites. The German overview activation is in DATEN.PAS:1737 and both retail builds call MAPTOOLS.ApplySelectedMapTool. The REACH support unit is unlinked from the retail program.",
      ];
      break;
    case "overview-window":
      m.notes = [
        "Closing also plays sound 14 and deactivates main mode button 5. This lifecycle starts from fresh initialization and follows the menu close path. Layout resizing and saved window state are outside its scope.",
      ];
      break;
    case "oil-spill-picking":
      if (m.notes) {
        m.notes[0] = "Choosing a qualifying sample sets AttemptIndex to 1000 to end the search after the walk. The effect is applied at the final walk coordinate, or at the last sampled coordinate if no sample qualifies.";
      }
      break;
  }
  return m;
}
