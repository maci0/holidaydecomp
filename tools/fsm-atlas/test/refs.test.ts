import { expect, test } from "bun:test";
import { moveLine, moveRefs, parseDiff } from "../src/refs";

const changes = parseDiff(
  ["--- a/src/x/FOO.PAS", "+++ b/src/x/FOO.PAS", "@@ -5,0 +6,2 @@ f", "@@ -10,3 +12 @@ f", "--- a/src/x/GONE.PAS", "+++ /dev/null", "@@ -1,9 +0,0 @@"].join("\n"),
);
const foo = changes.get("FOO.PAS") ?? [];

test("lines move by the insertions and deletions before them", () => {
  expect([1, 5, 6, 9, 13].map((n) => moveLine(foo, n).line)).toEqual([1, 5, 8, 11, 13]);
  expect(moveLine(foo, 13).edited).toBe(false);
});

test("a reference to an edited line is kept inside the new text and reported", () => {
  expect(moveLine(foo, 12)).toEqual({ line: 12, edited: true });
  const edited: string[] = [];
  expect(moveRefs("see FOO.PAS:11 and BAR.PAS:11", changes, edited)).toBe("see FOO.PAS:12 and BAR.PAS:11");
  expect(edited).toEqual(["FOO.PAS:11 -> 12"]);
});

test("ranges and lists move, qualified filenames and addresses do not", () => {
  expect(moveRefs("FOO.PAS:6-9, 13 (0x00401234)", changes)).toBe("FOO.PAS:8-11, 13 (0x00401234)");
  expect(moveRefs("GOLD.FOO.PAS:6", changes)).toBe("GOLD.FOO.PAS:6");
});

test("program citations move with Pascal unit citations", () => {
  const programChanges = parseDiff("--- a/src/main/HOLIDAY.DPR\n+++ b/src/main/HOLIDAY.DPR\n@@ -3,0 +4,2 @@");
  expect(moveRefs("HOLIDAY.DPR:3, 4", programChanges)).toBe("HOLIDAY.DPR:3, 6");
});

test("lines of a new file do not move the references of the file before it", () => {
  const changes = parseDiff("--- a/OLD.PAS\n+++ b/OLD.PAS\n@@ -5,0 +6,2 @@\n--- /dev/null\n+++ b/NEW.PAS\n@@ -0,0 +1,90 @@\n");
  expect(moveRefs("OLD.PAS:9", changes)).toBe("OLD.PAS:11");
});
