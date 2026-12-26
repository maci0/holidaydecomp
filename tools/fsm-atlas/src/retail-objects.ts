import type { Machine } from "./schema";

export function retail(m: Machine): Machine | null {
  switch (m.id) {
    case "objects-overview":
      if (m.notes) {
        m.notes[1] = "TIMEEVNT models the English edition's timed events. The map tool dispatcher in SABOTAGE is specific to the German edition.";
      }
      break;
    case "timed-event-row":
      m.variables = m.variables.filter((v) => v.name !== "lan_match");
      m.transitions = m.transitions.filter((t) => t.guard !== "lan_match");
      break;
    case "company-loan": {
      const ai = m.variables.find((v) => v.name === "is_ai");
      if (ai) ai.doc = "Actor > 1 identifies a computer opponent for the difficulty refund.";
      m.notes?.pop();
      break;
    }
    case "construction-placement":
      m.notes?.splice(2, 1);
      break;
    case "actor-slot-lifecycle":
      if (m.notes) {
        m.notes[4] = "The slot search sets the loop variable to the end when it finds a slot (ANIM.PAS:234).";
      }
      break;
    case "plane-landing":
      if (m.notes) {
        m.notes[5] = "The actor slot layout is checked at compile time (EREIGN.PAS:1245).";
      }
      break;
    case "road-traffic-step":
    case "sabotage-window":
      m.notes?.pop();
      break;
  }
  return m;
}
