"""Bindings and routine extents read from committed Pascal sources."""
import json
from pathlib import Path
import tempfile
import tomllib
import unittest
from unittest.mock import patch

import gen_rebrew_functions
import pascal_source

UNIT = """unit UIBASE;
interface
type
  TNotify = procedure(Sender: Pointer) of object;
  { ADDRESS: MAIN 0x00227376 }
var Data: Pointer;
implementation
type
  TVariant = record
    case Kind: Byte of
      0: (Value: Word);
      1: (Bytes: array[0..1] of Byte);
  end;
{ ADDRESS: MAIN 0x00180431 }
function TBitmapList.Mouse(A: Integer): Boolean;
begin
  Result := True;
end;
{ ADDRESS: MAIN 0x00180002 }
constructor TBitmapControl.Initialize;
begin end;
{ ADDRESS: MAIN 0x00180010 }
destructor TBitmapControl.Done;
begin end;
{ ADDRESS: MAIN 0x00180020 }
procedure Outer(X: Word);
var Callback: procedure;
{$F-}
{ ADDRESS: MAIN 0x00180030 }
  procedure Inner;
  begin end;
{$F+}
begin
  case X of
    0: Inner;
  end;
end;
procedure Forwarded; forward;
procedure Forwarded;
begin
  Outer(0);
end;
end.
"""

PROGRAM = "{ ADDRESS: MAIN 0x00000043 }\nprogram HOLIDAY;\nbegin\nend.\n"


class PascalSourceTest(unittest.TestCase):
    def setUp(self):
        scratch = pascal_source.ROOT / ".scratch"
        scratch.mkdir(exist_ok=True)
        temp = tempfile.TemporaryDirectory(prefix="pascal-source-", dir=scratch)
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        (self.root / "src/main").mkdir(parents=True)
        (self.root / "src/main/HOLIDAY.DPR").write_text(PROGRAM)
        self.unit = self.root / "src/main/UIBASE.PAS"
        self.unit.write_text(UNIT)

    def test_address_comments_bind_routines_and_skip_interface_data(self):
        self.assertEqual(pascal_source.bindings("MAIN", self.root), {
            0x43: ("src/main/HOLIDAY.DPR", "HOLIDAY", False),
            0x180431: ("src/main/UIBASE.PAS", "TBitmapList.Mouse", False),
            0x180002: ("src/main/UIBASE.PAS", "TBitmapControl.Initialize", True),
            0x180010: ("src/main/UIBASE.PAS", "TBitmapControl.Done", False),
            0x180020: ("src/main/UIBASE.PAS", "Outer", False),
            0x180030: ("src/main/UIBASE.PAS", "Inner", True),
        })
        self.assertEqual(pascal_source.bindings("ENGLISH", self.root), {})

    def test_routines_return_top_level_definitions_only(self):
        found = pascal_source.routines(UNIT)
        self.assertEqual([header for header, _ in found], [
            "function TBitmapList.Mouse(A: Integer): Boolean;",
            "constructor TBitmapControl.Initialize;",
            "destructor TBitmapControl.Done;",
            "procedure Outer(X: Word);",
            "procedure Forwarded;",
        ])
        outer = dict(found)["procedure Outer(X: Word);"]
        self.assertTrue(outer.endswith("    0: Inner;\n  end;\nend;"))
        self.assertIn("  procedure Inner;\n  begin end;", outer)

    def test_conditional_arms_follow_the_selected_edition(self):
        text = """unit U;
interface
implementation
procedure Save(Slot: Word);
begin
{$IFDEF ENGLISH}
  case Slot of
    0: Exit;
  end;
{$ELSE}
  Inc(Slot);
{$ENDIF}
end;
{$IFNDEF ENGLISH}
procedure GermanOnly;
begin end;
{$ENDIF}
procedure Later;
begin end;
end.
"""
        for defines, names in ((frozenset(), ["Save", "GermanOnly", "Later"]),
                               (frozenset({"ENGLISH"}), ["Save", "Later"])):
            with self.subTest(defines=sorted(defines)):
                found = pascal_source.routines(text, defines)
                self.assertEqual([header.split()[1].rstrip(";").split("(")[0] for header, _ in found], names)
                self.assertTrue(found[0][1].endswith("{$ENDIF}\nend;"))

    def test_modules_are_read_with_the_conditionals_of_their_build(self):
        config = tomllib.loads((pascal_source.ROOT / "rebrew-project.toml").read_text())["targets"]
        for target in ("main", "english", "erweitert"):
            flags = config[target].get("compiler", {}).get("cflags", "").split()
            self.assertEqual(pascal_source.DEFINES[config[target]["module"]],
                             {flag[2:] for flag in flags if flag.startswith("-D")})
        self.unit.write_text("""unit UIBASE;
interface
implementation
{$IFDEF EXPANDED}
{ ADDRESS: ENGLISH 0x00180002 }
{ ADDRESS: ERWEITERT 0x00180004 }
procedure Added;
begin {$IFDEF ERWEITERT}Halt{$ENDIF} end;
{$ENDIF}
end.
""")
        for module, va, empty in (("ENGLISH", 0x180002, True), ("ERWEITERT", 0x180004, False)):
            self.assertEqual(pascal_source.bindings(module, self.root), {va: ("src/main/UIBASE.PAS", "Added", empty)})

    def test_address_above_a_non_routine_is_refused(self):
        self.unit.write_text(UNIT.replace("procedure Forwarded; forward;", "{ ADDRESS: MAIN 0x00180040 }\nvar Late: Word;"))
        with self.assertRaisesRegex(ValueError, "ADDRESS comment above a non-routine line"):
            pascal_source.bindings("MAIN", self.root)

    def test_duplicate_address_is_refused(self):
        self.unit.write_text(UNIT.replace("0x00180010", "0x00180002"))
        with self.assertRaisesRegex(ValueError, "0x180002 bound twice"):
            pascal_source.bindings("MAIN", self.root)

    def test_metadata_rows_keep_reviewed_names_and_retired_claims(self):
        mouse, ctor, retired = 0x180431, 0x180002, 0x180050
        (self.root / "src/main/function_structure.json").write_text(json.dumps(
            [{"va": va, "size": 7, "name": f"native_{va:x}"}
             for va in sorted({*pascal_source.bindings("MAIN", self.root), retired})]))
        state = {
            ("MAIN", mouse): {"file": "src/main/UIBASE.PAS", "name": "Proc24_0431", "symbol": "TBitmapList.Mouse"},
            ("MAIN", retired): {"name": "Proc24_0050", "binding_history": [{
                "action": "retire", "reason": "test", "changed_at": "2026-01-01T00:00:00+00:00",
                "previous": {}, "replacement": {}, "counterpart_va": 0}]},
        }
        with patch.object(gen_rebrew_functions, "ROOT", self.root), \
                patch.object(gen_rebrew_functions, "load_metadata", return_value=state):
            rows = {row["va"]: row for row in gen_rebrew_functions.rows()}
        self.assertEqual(rows[mouse]["identity"]["name"], "Proc24_0431")
        self.assertEqual(rows[mouse]["fields"]["note"], "Source body: candidate; not a byte-match verdict.")
        self.assertEqual(rows[ctor]["identity"]["name"], "TBitmapControl.Initialize")
        self.assertEqual(rows[ctor]["fields"]["note"], "Source body: empty stub; not a byte-match verdict.")
        self.assertEqual(rows[retired]["identity"], {})

    def test_both_editions_of_the_program_bind_from_the_comments_on_top(self):
        (self.root / "src/main/HOLIDAY.DPR").write_text("{ ADDRESS: ENGLISH 0x00000053 }\n" + PROGRAM + "{ ADDRESS: ENGLISH 0x00000063 }\n")
        self.assertEqual(pascal_source.bindings("ENGLISH", self.root), {0x53: ("src/main/HOLIDAY.DPR", "HOLIDAY", False)})
        self.assertIn(0x43, pascal_source.bindings("MAIN", self.root))

    def test_a_comment_with_an_address_that_no_inventory_lists_is_refused(self):
        (self.root / "src/main/function_structure.json").write_text("[]")
        with patch.object(gen_rebrew_functions, "ROOT", self.root), \
                patch.object(gen_rebrew_functions, "load_metadata", return_value={}), \
                self.assertRaisesRegex(SystemExit, "MAIN address comments .* 0x43, 0x180002"):
            gen_rebrew_functions.rows()


if __name__ == "__main__":
    unittest.main()
