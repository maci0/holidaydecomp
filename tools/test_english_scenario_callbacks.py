"""Check both English extended-toggle callback families and every typed VMT.

The untouched program establishes reachability. A separate Ofs/SizeOf capture
establishes source views and layouts only. Transitive callees and whole-image
identity are outside these compile-only checks; no game executable is run.
"""
from pathlib import Path
from collections import Counter
import functools
import re
import shutil
import tempfile
import unittest

from capstone.x86 import X86_OP_IMM
from rebrew.formats.ne_analysis import internal_far_calls
from rebrew.metadata.functions import load_metadata

ROOT = Path(__file__).resolve().parent.parent
REFERENCE = ROOT / "original/holiday_en.exe"
SCENARIOS = (1, 2, 3, 4, 5, 6, 8, 9, 10, 11, 12, 13)
CONTROLS = ([("START", f"TStartMode{i}Toggle", f"StartMode{i}ToggleVMT", "mode", i, "common") for i in range(3)]
            + [("START", f"TStartScenario{i}Toggle", f"StartScenario{i}ToggleVMT", "scenario", i, "scenario")
               for i in SCENARIOS]
            + [("HIGHSCOR", f"THighScoreCategory{i}Toggle", f"ScoreCategory{i}VMT", "highscore", i, "common")
               for i in (*SCENARIOS, 0)])
CASES = (("TExtendedToggleCallbacks.Draw", 0x2446, 179, 16),
         ("TExtendedToggleCallbacks.OnStateChange", 0x24F9, 24, None),
         ("TScenarioToggleCallbacks.Draw", 0x2511, 179, 5),
         ("TScenarioToggleCallbacks.OnStateChange", 0x25C4, 24, None))


@functools.cache
def _fixture():
    import decompile
    import gen_forms
    from proj_lock import locked
    from rebrew.compiler.delphi16 import compile_ne
    from rebrew.config import load_config

    (ROOT / ".scratch").mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(dir=ROOT / ".scratch") as temporary:
        work = Path(temporary)
        with locked(ROOT, quiet=True):
            for path in (ROOT / "src/main").iterdir():
                if path.is_file() and path.suffix.upper() in {".PAS", ".DPR", ".INC", ".RES"}:
                    shutil.copyfile(path, work / path.name)
            forms = gen_forms.load_forms(target="english")
            config = load_config(root=ROOT, target="english")
        assert config.compiler_profile == "delphi-1.0" and "-DENGLISH" in config.cflags.split()
        (work / "HOLIDAYE.RES").write_bytes(gen_forms.resource(forms, REFERENCE.read_bytes()))
        flags = [*config.cflags.split(), "-$D+", "-$L+", "-GS", "-GD"]
        actual = compile_ne(work / "HOLIDAY.DPR", workdir=work / "compiler", timeout=config.compile_timeout,
                            extra_args=flags, map_file=True)
        image, mapping = decompile.Image(actual.exe_path), actual.map_path.read_text()
        sources = {unit: (work / (unit + ".PAS")).read_text(encoding="latin1")
                   for unit in ("DATEN", "UIBASE", "START", "HIGHSCOR", "GFX", "WAVEFX")}
        expressions = [f"Ofs({unit}.{alias})" for unit, _, alias, _, _, _ in CONTROLS]
        expressions += ["SizeOf(DATEN.TExtendedToggleCallbacks)", "SizeOf(DATEN.TScenarioToggleCallbacks)",
                        "SizeOf(UIBASE.TExtendedBitmapToggle)"]
        expressions += [f"SizeOf({unit}.{name})" for unit, name, _, _, _, _ in CONTROLS]
        expressions += ["SizeOf(UIBASE.TControlVMT6)", "SizeOf(Pointer)", "SizeOf(Word)"]
        assignments = "\n".join(f" ScenarioCaptured[{i}]:={expr};" for i, expr in enumerate(expressions))
        program = (work / "HOLIDAY.DPR").read_text()
        start = program.rindex("\nbegin\n")
        capture = ("\nvar ScenarioCaptured:array[0..61]of Word;\n"
                   "procedure CaptureScenarioLayout;\nbegin\n" + assignments + "\nend;\n")
        (work / "HOLIDAY.DPR").write_text(program[:start] + capture + "\nbegin\n CaptureScenarioLayout;\n"
                                           + program[start + len("\nbegin\n"):])
        auxiliary = compile_ne(work / "HOLIDAY.DPR", workdir=work / "auxiliary", timeout=config.compile_timeout,
                               extra_args=flags, map_file=True)
        return image, mapping, sources, decompile.Image(auxiliary.exe_path), auxiliary.map_path.read_text()


@unittest.skipUnless(
    REFERENCE.is_file() and (ROOT / "src/main/DATAVAL.PAS").is_file() and shutil.which("docker"),
    "local English reference, generated game data and Docker required",
)
class EnglishScenarioCallbacksTest(unittest.TestCase):
    def test_complete_callbacks_typed_tables_and_natural_program_reachability(self):
        import decompile
        from test_english_highscores import _data_targets

        image, mapping, sources, auxiliary, auxiliary_map = _fixture()
        native = decompile.Image(REFERENCE)
        metadata = load_metadata(ROOT)
        scopes = [(int(s, 16), int(o, 16), int(z, 16), unit.upper())
                  for s, o, z, unit in re.findall(
                      r"^\s*([0-9A-F]{4}):([0-9A-F]{4})\s+([0-9A-F]+)H\s+(\S+)\s+CODE\s*$",
                      mapping, re.M)]

        def native_binding(unit, name):
            rows = [(1 + (va >> 16), va & 65535) for (module, va), row in metadata.items()
                    if module == "ENGLISH" and row.get("file") == "src/main/" + unit + ".PAS"
                    and row.get("symbol") == name]
            self.assertEqual(len(rows), 1, (unit, name))
            return rows[0]

        def active_source(text):
            defined = {"EXPANDED", "ENGLISH"}
            stack, out = [], []
            for raw_line in text.splitlines(keepends=True):
                stripped = raw_line.strip().upper()
                if stripped.startswith("{$IFDEF ") and stripped.endswith("}"):
                    symbol = stripped[8:-1].strip()
                    stack.append((all(a for a, _ in stack), symbol in defined))
                    out.append("\n")
                elif stripped.startswith("{$IFNDEF ") and stripped.endswith("}"):
                    symbol = stripped[9:-1].strip()
                    stack.append((all(a for a, _ in stack), symbol not in defined))
                    out.append("\n")
                elif stripped == "{$ELSE}" and stack:
                    parent, active = stack[-1]
                    stack[-1] = (parent, not active)
                    out.append("\n")
                elif stripped == "{$ENDIF}" and stack:
                    stack.pop()
                    out.append("\n")
                elif all(parent and active for parent, active in stack):
                    out.append(raw_line)
                else:
                    out.append("\n")
            return "".join(out)

        @functools.cache
        def method(unit, name):
            source = active_source(sources[unit])
            heads = list(re.finditer(r"(?m)^(?:procedure|function|constructor|destructor) "
                                     + re.escape(name) + r"(?!\w)", source))
            self.assertTrue(heads, (unit, name))
            opening = re.search(r"(?m)^[ \t]*begin\b", source[heads[-1].end():])
            self.assertIsNotNone(opening, (unit, name))
            begin = heads[-1].end() + opening.start()
            line = source[:begin].count("\n") + 1
            sections = re.findall(r"Line numbers for " + unit + r"\(" + unit + r"\.PAS\) segment "
                                  + unit + r"\s*\n(.*?)(?=\nLine numbers for |\Z)", mapping, re.S | re.I)
            points = {(int(seg, 16), int(at, 16)) for section in sections
                      for ln, seg, at in re.findall(r"(\d+) ([0-9A-F]{4}):([0-9A-F]{4})", section)
                      if int(ln) == line}
            self.assertEqual(len(points), 1, (unit, name, line))
            return next(iter(points))

        captures = [(int(s, 16), int(o, 16)) for s, o, name in re.findall(
            r"^\s*([0-9A-F]{4}):([0-9A-F]{4})\s+(\S+)\s*$", auxiliary_map, re.M)
            if name == "CaptureScenarioLayout"]
        self.assertEqual(len(captures), 1)
        owner, entry = captures[0]
        function = next(f for f in decompile.discover(auxiliary.segments[owner - 1]) if f.offset == entry)
        values = [i.operands[-1].imm for i in decompile.procedure_body(auxiliary.segments[owner - 1], function)
                  if i.mnemonic == "mov" and i.operands[-1].type == X86_OP_IMM]
        self.assertEqual(len(values), 62)
        self.assertEqual(values[28:59], [282] * 31)
        self.assertEqual(values[59:], [32, 4, 2])
        nd, np = _data_targets(native)
        ad, ap = _data_targets(image)
        xd, _ = _data_targets(auxiliary)
        self.assertEqual((len(nd), len(ad), len(xd)), (19474, 19474, 19474))
        self.assertEqual(image.native.segment_records[image.data_segment().index].min_allocation, 32690)
        nc, ac = internal_far_calls(native.native), internal_far_calls(image.native)
        family_targets = {(3, start): ("scenario" if "Scenario" in name else "common", name.split(".")[1])
                          for name, start, _, _ in CASES}
        native_sites = {site: target for site, target in np.items() if target in family_targets}
        self.assertEqual(len(native_sites), 56)
        base = {1: "TBitmapControl.Enable", 2: "TBitmapControl.Disable", 4: "TBitmapControl.RestoreBackground"}
        consumed, actual_targets = set(), set()
        for (unit, name, alias, role, choice, family), offset in zip(CONTROLS, values[:28], strict=True):
            with self.subTest(control=alias):
                self.assertEqual(int.from_bytes(nd[offset:offset + 2], "little"), 282)
                self.assertEqual(int.from_bytes(nd[offset + 2:offset + 4], "little"), (-282) & 65535)
                self.assertEqual(int.from_bytes(nd[offset + 4:offset + 8], "little"), 0)
                self.assertEqual(nd[offset:offset + 8], ad[offset:offset + 8])
                self.assertEqual(nd[offset:offset + 8], xd[offset:offset + 8])
                prefix = "TScenarioToggleCallbacks" if family == "scenario" else "TExtendedToggleCallbacks"
                for slot in range(6):
                    at = offset + 8 + slot * 4
                    if slot == 0:
                        target = method(unit, name + ".Activate")
                    elif slot in base:
                        target = method("UIBASE", base[slot])
                        self.assertEqual(np[at], native_binding("UIBASE", base[slot]))
                    else:
                        suffix = "Draw" if slot == 3 else "OnStateChange"
                        target = method("DATEN", prefix + "." + suffix)
                        expected = (3, {("common", "Draw"): 0x2446, ("common", "OnStateChange"): 0x24F9,
                                        ("scenario", "Draw"): 0x2511, ("scenario", "OnStateChange"): 0x25C4}[family, suffix])
                        self.assertEqual(np[at], expected)
                        consumed.add(at)
                        actual_targets.add(target)
                    self.assertEqual(ap[at], target, (alias, slot))
                native_activation = np[offset + 8]
                if role == "highscore":
                    self.assertEqual(native_activation, native_binding("HIGHSCOR", name + ".Activate"))
                else:
                    self.assertEqual(native_activation[0], 12)
                    instructions = list(decompile.engine().disasm(native.segments[11].data[
                        native_activation[1]:native_activation[1] + 25], native_activation[1]))
                    address = 0x8A if role == "mode" else 0x6E
                    stores = [(index, ins) for index, ins in enumerate(instructions) if ins.mnemonic == "mov"
                              and ins.operands[0].type == 3 and not ins.operands[0].mem.base
                              and ins.operands[0].mem.disp == address]
                    self.assertTrue(stores)
                    index, store = stores[0]
                    if choice == 0:
                        self.assertEqual((instructions[index - 1].mnemonic, instructions[index - 1].op_str), ("xor", "ax, ax"))
                        self.assertEqual(store.op_str, "word ptr [0x8a], ax")
                    else:
                        self.assertEqual((store.operands[-1].type, store.operands[-1].imm), (X86_OP_IMM, choice))
        self.assertEqual(consumed, set(native_sites))
        self.assertEqual(Counter(row[-1] for row in CONTROLS), {"common": 16, "scenario": 12})
        self.assertEqual({site for site, target in ap.items() if target in actual_targets}, consumed)
        self.assertFalse(any(target in family_targets for target in nc.values()))
        self.assertFalse(any(target in actual_targets for target in ac.values()))
        providers = {(26, 0x5D6): ("UIBASE", "TBitmapToggle.Draw"),
                     (26, 0x725): ("UIBASE", "TBitmapToggle.OnStateChange"),
                     (7, 0x353B): ("GFX", "DrawBitmapText"), (9, 0x3D8B): ("WAVEFX", "PlaySoundEffect")}
        targets = {identity: method(unit, name) for identity, (unit, name) in providers.items()}
        for identity, (unit, _) in providers.items():
            seg, entry = targets[identity]
            self.assertEqual([owner for s, at, size, owner in scopes if seg == s and at <= entry < at + size], [unit])
        entries, total, call_count = [], 0, 0
        for name, start, size, inset in CASES:
            seg, entry = method("DATEN", name)
            entries.append((seg, entry))
            function = next(f for f in decompile.discover(image.segments[seg - 1]) if f.offset == entry)
            self.assertEqual(function.size, size, name)
            old, new = native.segments[2].data[start:start + size], image.segments[seg - 1].data[entry:entry + size]
            ni, ai = list(decompile.engine().disasm(old, 0)), list(decompile.engine().disasm(new, 0))
            self.assertEqual([(i.address, i.size, i.mnemonic) for i in ni], [(i.address, i.size, i.mnemonic) for i in ai])
            self.assertEqual(sum(i.size for i in ai), size)
            self.assertEqual(ai[-1].bytes, ni[-1].bytes)
            self.assertEqual(ai[-1].mnemonic, "retf")
            excluded = set()
            for x in ni:
                if x.mnemonic == "lcall":
                    self.assertEqual(ac[seg, entry + x.address], targets[nc[3, start + x.address]])
                    excluded.update(range(x.address + 1, x.address + 5))
                    call_count += 1
            self.assertEqual(bytes(v for i, v in enumerate(old) if i not in excluded),
                             bytes(v for i, v in enumerate(new) if i not in excluded), name)
            if inset is not None:
                self.assertEqual(int.from_bytes(new[50:52], "little"), inset)
                self.assertEqual(int.from_bytes(new[125:127], "little"), inset)
            total += size
        self.assertEqual((total, call_count), (406, 10))
        self.assertTrue(all(seg == entries[0][0] for seg, _ in entries))
        self.assertEqual([at - entries[0][1] for _, at in entries], [0, 179, 203, 382])
        # Both callback types are fieldless siblings of the existing owning type.
        clean = re.sub(r"\{.*?\}|\(\*.*?\*\)", "", sources["DATEN"], flags=re.S)
        for typename in ("TExtendedToggleCallbacks", "TScenarioToggleCallbacks"):
            body, = re.findall(typename + r"\s*=\s*object\(UIBASE\.TExtendedBitmapToggle\)(.*?)\bend;", clean, re.S)
            declarations = [line.strip() for line in body.splitlines() if line.strip()]
            self.assertEqual(declarations, ["procedure Draw(Image: Pointer); virtual;", "procedure OnStateChange; virtual;"])


if __name__ == "__main__":
    unittest.main()
