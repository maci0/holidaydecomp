import type { Machine } from "./schema";

const modOnly = new Set([
  "lan-save-replacement",
  "lan-save-restore",
  "win32-data-spans",
]);

export function retail(m: Machine): Machine | null {
  if (modOnly.has(m.id)) return null;

  switch (m.id) {
    case "storage-overview":
      m.states = m.states.filter((state) => !modOnly.has(state.id));
      m.events = m.events.filter((event) => !modOnly.has(event.id));
      m.transitions = m.transitions.filter(
        (transition) => !modOnly.has(transition.from) && !modOnly.has(transition.to),
      );
      m.sources = m.sources.filter(
        (source) =>
          source.file !== "src/win32/SPANDATA.PAS" &&
          !(source.file === "src/main/MONITOR.PAS" &&
            (source.function === "SaveLanGame" || source.function === "LoadSavedGame")),
      );
      break;
    case "core-state-stream":
      m.notes = [
        "The routines use the caller’s open stream. SavedOnly fields have unknown purposes. The drag cursor and offset each occupy four bytes.",
      ];
      break;
    case "game-resources":
      m.notes = [
        "Both retail editions share GAMELOAD for these entry points. Terrain generation and session loading are separate caller operations.",
        "Session cleanup leaves StatusStripBackgroundBitmap and GroundAnimation2Bitmap allocated.",
      ];
      break;
    case "news-monitor-playback":
      m.notes = [
        "The source scan supplies the insertion slot. The index-25 branch shifts previous entries even when slot 25 is empty.",
        "The main animation callback updates playback while the monitor is visible. The model assumes successful media operations. The retail video completion test compares media position with length.",
        "Keyboard browsing stops playing video before changing the story. Mouse browsing updates the story without issuing a video stop.",
      ];
      break;
  }

  return m;
}
