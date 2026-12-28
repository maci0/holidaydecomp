import type { Machine } from "./schema";

const MIDI_HD_VARIABLES = new Set(["hd_win32", "player_open", "reopen_ok"]);
const MIDI_HD_GUARDS = new Set([
  "hd_win32",
  "hd_win32 && reopen_ok",
  "hd_win32 && !reopen_ok",
  "hd_win32 && !player_open",
]);

export function retail(m: Machine): Machine | null {
  switch (m.id) {
    case "hd-outline-text":
    case "map-atlas-blit":
      return null;
    case "media-overview":
      for (const state of m.states) {
        if (state.machine === "map-atlas-blit") delete state.machine;
      }
      m.notes = [
        "The sequence follows the shared GAMELOAD definitions. Other media models cover the calendar, MIDI, wave mixer, sound replay and building events.",
      ];
      break;
    case "map-rect-redraw":
      m.notes = [
        "The visibility query summarizes the projected range, viewport bounds and terrain heights at DARSTELL.PAS:1119.",
      ];
      break;
    case "english-midi-playlist":
      m.variables = m.variables.filter((v) => !MIDI_HD_VARIABLES.has(v.name));
      m.transitions = m.transitions.filter((t) => !t.guard || !MIDI_HD_GUARDS.has(t.guard));
      for (const t of m.transitions) {
        switch (t.guard) {
          case "!hd_win32":
            delete t.guard;
            break;
          case "(!hd_win32 || player_open) && position != saved_position":
            t.guard = "position != saved_position";
            break;
          case "(!hd_win32 || player_open) && position == saved_position":
            t.guard = "position == saved_position";
            break;
        }
      }
      m.notes = [
        "Retail checks MPlayer.Error before Stop, Eject, Open and Play during track changes. The simulator groups those calls. CloseMidiPlayer releases the player and leaves the music option enabled.",
      ];
      break;
  }
  return m;
}
