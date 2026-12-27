"""Check the English MIDI partition and its complete stock SDK providers.

These compile-only checks keep caller operand bindings and complete SDK
provider equality separate. They do not launch the game.
"""
from pathlib import Path
import functools
import re
import shutil
import tempfile
import unittest

from rebrew.formats.ne_analysis import NeImage

ROOT = Path(__file__).resolve().parent.parent
REFERENCE = ROOT / "original/holiday_en.exe"
FUNCTIONS = (("SetMidiOutputVolume", 0x3B21, 142), ("UpdateMidiPlayback", 0x3BAF, 352),
             ("ResetMidiPlaylist", 0x3D0F, 54), ("CloseMidiPlayer", 0x3D45, 60),
             ("StartMusicPlayback", 0x3D81, 117), ("StopMusicPlayback", 0x3DF6, 49),
             ("WriteMidiStateHook", 0x3E27, 7), ("ReadMidiStateHook", 0x3E2E, 7))


@functools.cache
def _fixture():
    import decompile
    import gen_forms
    from export_original import strip_features
    from optimize_executable import optimize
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
        assert config.compiler_profile == "delphi-1.0"
        assert "-DENGLISH" in config.cflags.split()
        (work / "HOLIDAYE.RES").write_bytes(gen_forms.resource(forms, REFERENCE.read_bytes()))
        result = compile_ne(work / "HOLIDAY.DPR", workdir=work / "compiler", timeout=config.compile_timeout,
                            extra_args=[*config.cflags.split(), "-GS", "-GD"], map_file=True)
        packaged = work / "PACK.EXE"
        optimize(result.exe_path, packaged, ROOT / "toolchain/W8LOSS.EXE", work / "optimizer")
        return (decompile.Image(result.exe_path), NeImage(packaged), result.map_path.read_text(),
                *(strip_features((work / unit).read_text()) for unit in ("MIDIPLAY.PAS", "BAUMENU.PAS")))


@unittest.skipUnless(
    REFERENCE.is_file() and (ROOT / "src/main/DATAVAL.PAS").is_file()
    and (ROOT / "toolchain/W8LOSS.EXE").is_file() and shutil.which("docker"),
    "local English reference, generated game data, pinned W8LOSS and Docker required",
)
class EnglishMidiTest(unittest.TestCase):
    def test_actual_program_partition_bodies_storage_and_complete_sdk_providers(self):
        import decompile
        from test_native_recovery import _far_ordinal_import_sites

        raw, packaged, mapping, source, main_source = _fixture()
        native = decompile.Image(REFERENCE)
        scopes = [(int(s, 16) - 1, int(o, 16), int(z, 16), unit.upper())
                  for s, o, z, unit in re.findall(
                      r"^\s*([\dA-Fa-f]{4}):([\dA-Fa-f]{4})\s+([\dA-Fa-f]+)H"
                      r"\s+(\S+)\s+CODE\s*$", mapping, re.M)]
        midi_scopes = [(seg, start, size) for seg, start, size, unit in scopes if unit == "MIDIPLAY"]
        self.assertEqual(len(midi_scopes), 1)
        owner, first, extent = midi_scopes[0]
        self.assertEqual(extent, 788)
        publics = [(int(seg, 16) - 1, int(at, 16), name) for seg, at, name in re.findall(
            r"^\s*([\dA-Fa-f]{4}):([\dA-Fa-f]{4})\s+(\S+)\s*$", mapping, re.M)]
        entries = {}
        for seg, at, name in publics:
            if seg == owner and first <= at < first + extent:
                entries.setdefault(name, set()).add(at)
        self.assertEqual(set(entries), {name for name, _, _ in FUNCTIONS})
        # Equal complete packaged payloads and relocation records establish the
        # stock providers independently of the MIDI caller operands under test.
        for provider, native_owner in (("MPLAYER", 26), ("SYSTEM", 34)):
            provider_scopes = [(seg, start, size) for seg, start, size, unit in scopes if unit == provider]
            self.assertEqual(len(provider_scopes), 1)
            self.assertEqual(provider_scopes[0][0], native_owner)
            self.assertEqual(packaged.seg_bytes(native_owner), native.native.seg_bytes(native_owner))
            self.assertEqual(packaged.fixup_records(native_owner), native.native.fixup_records(native_owner))
        calls, native_calls = decompile.internal_call_address_targets(raw), decompile.internal_call_address_targets(native)
        imports, native_imports = _far_ordinal_import_sites(raw), _far_ordinal_import_sites(native)
        byte_count, edge_count, ordinal_count = 0, 0, 0
        for name, start, size in FUNCTIONS:
            self.assertEqual(len(entries[name]), 1, name)
            entry = next(iter(entries[name]))
            self.assertEqual(entry - first, start - 0x3B21, name)
            old = native.segments[2].at(start, size)
            new = raw.segments[owner].at(entry, size)
            ni, ai = list(decompile.engine().disasm(old, 0)), list(decompile.engine().disasm(new, 0))
            self.assertEqual([(i.address, i.size, i.mnemonic) for i in ni],
                             [(i.address, i.size, i.mnemonic) for i in ai], name)
            self.assertEqual(sum(i.size for i in ai), size)
            self.assertEqual(ai[-1].mnemonic, "retf")
            self.assertEqual(ai[-1].bytes, ni[-1].bytes)
            excluded = set()
            for old_ins, _new_ins in zip(ni, ai, strict=True):
                at = old_ins.address
                if old_ins.mnemonic != "lcall":
                    continue
                self.assertEqual(len(old_ins.operands), 2)
                target = native_calls.get((2, start + at))
                if target is not None:
                    self.assertIn(target[0], (26, 34))
                    self.assertEqual(calls[owner, entry + at], target)
                else:
                    self.assertEqual(native_imports[2, start + at + 1], ("MMSYSTEM", 212))
                    self.assertEqual(imports[owner, entry + at + 1], ("MMSYSTEM", 212))
                    ordinal_count += 1
                excluded.update(range(at + 1, at + 5))
                edge_count += 1
            # DS addresses, fields, constants, branches, frames and every return
            # stay literal; only individually resolved far operands are omitted.
            self.assertEqual(bytes(v for at, v in enumerate(old) if at not in excluded),
                             bytes(v for at, v in enumerate(new) if at not in excluded), name)
            byte_count += size
        self.assertEqual((byte_count, edge_count, ordinal_count), (788, 25, 2))
        for name, expected in (("MidiVolumePercent", 0x6554), ("EndingMusicStateView", 0x7716),
                               ("BackgroundFormPtr", 0x667A), ("MusicOptionBytes", 0x5A),
                               ("MusicDirectoryStorage", 0x501E), ("Data3000", 0x3190)):
            self.assertEqual([(seg, at) for seg, at, symbol in publics if symbol == name], [(35, expected)], name)
        native_data, actual_data = native.data_segment(), raw.data_segment()
        self.assertEqual((len(actual_data.data), raw.native.segment_records[actual_data.index].min_allocation),
                         (len(native_data.data), native.native.segment_records[native_data.index].min_allocation))
        # The new unit owns code only. Its interface and implementation prefix
        # introduce no storage or additional helper bodies.
        clean = re.sub(r"\{.*?\}|\(\*.*?\*\)", "", source, flags=re.S)
        interface, implementation = clean.split("implementation", 1)
        first_body = re.search(r"(?m)^procedure\s+", implementation)
        self.assertIsNotNone(first_body)
        self.assertNotRegex(interface, r"(?m)^\s*(?:var|const|type)\b")
        prefix = implementation[:first_body.start()]
        self.assertNotRegex(prefix, r"(?m)^\s*type\b")
        # Allow zero-storage absolute aliases and compile-time constants in the prefix.
        var_match = re.search(r"(?m)^\s*var\b(.*)", prefix, flags=re.S)
        if var_match:
            for line in var_match.group(1).splitlines():
                if line.strip():
                    self.assertIn(" absolute ", line)
        definitions = re.findall(r"(?m)^procedure\s+(\w+)", implementation)
        self.assertEqual(definitions, [name for name, _, _ in FUNCTIONS])
        self.assertTrue(all(unit != "BAUMENU" or not any(
            seg == owner and start <= at < start + size and name in entries
            for owner, at, name in publics) for seg, start, size, unit in scopes))
        # German implementations remain in their original conditional owner.
        main_blocks = re.findall(r"(?ms)^\{\$IFNDEF ENGLISH\}\n(.*?)^\{\$ENDIF\}", main_source)
        bodies = [block for block in main_blocks if re.search(r"(?m)^begin\s*$", block)]
        self.assertEqual(len(bodies), 1)
        self.assertEqual(re.findall(r"(?m)^procedure\s+(\w+)", bodies[0]), definitions)


if __name__ == "__main__":
    unittest.main()
