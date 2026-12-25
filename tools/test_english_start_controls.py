"""Compare complete English start controls using the shared actual-source build."""
from pathlib import Path
import shutil
import unittest

from rebrew.formats.ne_analysis import internal_far_calls
from rebrew.metadata.functions import load_metadata

ROOT = Path(__file__).resolve().parent.parent
REFERENCE = ROOT / "original/holiday_en.exe"
SCENARIOS = (1, 2, 3, 4, 5, 6, 8, 9, 10, 11, 12, 13)


@unittest.skipUnless(REFERENCE.is_file() and shutil.which("docker"),
                     "local English reference and Docker required")
class EnglishStartControlsTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        import decompile
        from test_english_start import _fixture

        cls.image, cls.symbols, cls.scopes = _fixture()
        cls.reference = decompile.Image(REFERENCE)
        cls.calls = internal_far_calls(cls.image.native)
        cls.native_calls = internal_far_calls(cls.reference.native)
        cls.metadata = load_metadata(ROOT)

    def unique(self, name):
        candidates = self.symbols.get(name, set())
        if not candidates and "." in name:
            candidates = self.symbols.get(name.split(".", 1)[1], set())
        self.assertEqual(len(candidates), 1, name)
        return next(iter(candidates))

    def procedure(self, name):
        import decompile

        segment, entry = self.unique(name)
        procedure = next(f for f in decompile.discover(self.image.segments[segment - 1])
                         if f.offset == entry)
        return segment, entry, procedure

    def captured(self, name):
        import decompile
        from capstone.x86 import X86_OP_IMM

        segment, _, procedure = self.procedure(name)
        return [i.operands[-1].imm for i in
                decompile.procedure_body(self.image.segments[segment - 1], procedure)
                if i.mnemonic == "mov" and len(i.operands) == 2
                and i.operands[-1].type == X86_OP_IMM]

    def provider_calls(self, name):
        segment, entry, procedure = self.procedure(name)
        return [target for (owner, site), target in sorted(self.calls.items())
                if owner == segment and entry <= site < entry + procedure.size]

    def parent_providers(self, probe, identities, unit):
        import decompile

        wrappers = self.provider_calls(probe)
        self.assertEqual(len(wrappers), len(identities), probe)
        providers = {}
        for identity, (segment, entry) in zip(identities, wrappers, strict=True):
            # The independent typed inherited-call wrapper has one direct edge.
            # No virtual dispatch or anonymous empty view establishes a provider.
            instructions = []
            for instruction in decompile.engine().disasm(
                    self.image.segments[segment - 1].data[entry:entry + 64], entry):
                instructions.append(instruction)
                if instruction.mnemonic == "retf":
                    break
            self.assertEqual(instructions[-1].mnemonic, "retf", probe)
            calls = [self.calls[segment, instruction.address] for instruction in instructions
                     if instruction.mnemonic == "lcall"]
            self.assertEqual(len(calls), 1, probe)
            target = calls[0]
            self.assertEqual([name for owner, first, length, name in self.scopes
                              if owner == target[0] and first <= target[1] < first + length], [unit])
            providers[identity] = target
        return providers

    def providers(self):
        providers = {}
        probes = (("ProbeTextRead", ((35, 0x15CD), (35, 0x164C), (35, 0x625),
                   (35, 0x6AC), (35, 0xA31), (35, 0x8EF), (35, 0x70B))),
                  ("ProbeStartConstructors", ((26, 0x2A2), (26, 0x559), (26, 0x72C),
                   (26, 0x83B), (26, 0x9EB), (26, 0x1930))),
                  ("ProbeApplicationTerminate", ((32, 0x6F58),)),
                  ("ProbeClearSelection", ((26, 0x6FE),)),
                  ("ProbeStringCopy", ((35, 0x15E7),)),
                  ("ProbeStartUIRuntime", ((30, 0x535A), (35, 0x20C4),
                   (29, 0xE60), (30, 0x1B39), (31, 0x179D), (31, 0x177B),
                   (31, 0x17BF), (31, 0x17E1), (31, 0x22C6), (32, 0x56E1))),
                  ("ProbeStartIntToStr", ((34, 0x764), (35, 0x15E7))))
        for name, identities in probes:
            targets = self.provider_calls(name)
            self.assertEqual(len(targets), len(identities), name)
            for identity, target in zip(identities, targets, strict=True):
                unit = {26: "UIBASE", 29: "EXTCTRLS", 30: "GRAPHICS", 31: "CONTROLS",
                        32: "FORMS", 34: "SYSUTILS", 35: "SYSTEM"}[identity[0]]
                self.assertEqual([owner_name for owner, first, length, owner_name in self.scopes
                                  if owner == target[0] and first <= target[1] < first + length], [unit])
                self.assertEqual(providers.setdefault(identity, target), target)
        providers.update(self.parent_providers("ProbeControlParents",
                         ((26, 0xBA), (26, 0xE4), (26, 0x11D)), "UIBASE"))
        providers.update(self.parent_providers("ProbeCallbackParents",
                         ((3, 0x2511), (3, 0x25C4)), "DATEN"))
        return providers

    def data_bindings(self):
        values = self.captured("CaptureControlBindings")
        self.assertEqual(len(values), 22)
        slots = {0x6E: values[12], 0x68EE: values[13], 0x76F2: values[15],
                 0x5720: values[16], 0x5722: values[17]}
        pointers = {0x512A: values[18], 0x5404: values[19], 0x68F2: values[20],
                    0x69F2: values[21]}
        pointers.update({0x6AF2 + 256 * index: values[14] + 256 * index
                         for index in range(12)})
        return values, slots, pointers

    def target(self, native, providers):
        if native in providers:
            return providers[native]
        explicit = {(12, 0x2C38): "START.TStartform.LoadStartWindowText",
                    (8, 0x35BD): "GAMELOAD.ReleaseGameResources",
                    (3, 0x2511): "DATEN.TScenarioToggleCallbacks.Draw",
                    (3, 0x25C4): "DATEN.TScenarioToggleCallbacks.OnStateChange"}
        if native in explicit:
            return self.unique(explicit[native])
        row = self.metadata.get(("ENGLISH", (native[0] - 1) * 65536 + native[1]))
        self.assertIsNotNone(row, f"unidentified native provider {native}")
        self.assertEqual(Path(row["file"]).stem, "UIBASE")
        return self.unique("UIBASE." + row["symbol"])

    def assert_body(self, name, start, size, count, cleanup, providers, slots, pointers,
                    *, actual_target=None, vmts=None, allocated_tail=False):
        import decompile
        from capstone.x86 import X86_OP_MEM
        from test_native_recovery import _internal_selector_sites

        if actual_target is None and name == "START.TStartScenarioModeButton.Activate":
            from test_english_start import ALL_START_VMTS
            from test_english_highscores import _data_targets
            vmts_by_name = dict(zip(ALL_START_VMTS, self.captured("CaptureAllStartVMTs"), strict=True))
            _, targets = _data_targets(self.image)
            segment, entry = targets[vmts_by_name["StartScenarioModeButtonVMT"] + 8]
        elif actual_target is None:
            segment, entry = self.unique(name)
        else:
            segment, entry = actual_target
        stored = size - int(allocated_tail)
        native = self.reference.segments[11].data[start:start + stored]
        if allocated_tail:
            record = self.reference.native.segment_records[11]
            self.assertEqual((record.length, record.min_allocation), (0x566F, 0x5670))
            self.assertEqual(native[-2:], bytes.fromhex("ca0e"))
            native += b"\0"
        actual = self.image.segments[segment - 1].data[entry:entry + size]
        before, after = [list(decompile.engine().disasm(data, 0)) for data in (native, actual)]
        self.assertEqual((len(after), sum(i.size for i in after)), (count, size), name)
        self.assertEqual(actual[:4], native[:4], name)
        self.assertEqual(actual[-4:], bytes((0xC9, 0xCA, cleanup, 0)), name)
        excluded = set()
        selectors = _internal_selector_sites(self.reference, 11)
        actual_selectors = _internal_selector_sites(self.image, segment - 1)
        for index, (old, new) in enumerate(zip(before, after, strict=True)):
            self.assertEqual((old.address, old.size), (new.address, new.size), name)
            at = old.address
            # Only direct absolute data operands are relocated. ES receiver and
            # indexed fields, including every peer receiver, stay literal.
            for operand in old.operands:
                if operand.type != X86_OP_MEM or operand.mem.base or operand.mem.index:
                    continue
                # An ES:[constant] operand is a receiver field, not DGROUP.
                if old.reg_name(operand.mem.segment) in ("es", "cs", "ss"):
                    continue
                self.assertIn(operand.mem.disp, slots, (name, old.op_str))
                position = at + old.disp_offset
                self.assertEqual(int.from_bytes(actual[position:position + 2], "little"),
                                 slots[operand.mem.disp])
                excluded.update(range(position, position + 2))
            if old.mnemonic == "lcall" and len(old.operands) == 2:
                identity = self.native_calls[12, start + at]
                self.assertEqual(self.calls[segment, entry + at], self.target(identity, providers))
                excluded.update(range(at + 1, at + 5))
            if old.mnemonic == "mov" and start + at + old.imm_offset in selectors:
                self.assertEqual(old.reg_name(old.operands[0].reg), "dx")
                self.assertEqual(selectors[start + at + old.imm_offset], 29)
                graphics = providers[30, 0x535A][0] - 1
                self.assertEqual(actual_selectors[entry + at + new.imm_offset], graphics)
                previous, rebuilt_previous = before[index - 1], after[index - 1]
                self.assertEqual((previous.mnemonic, previous.reg_name(previous.operands[0].reg)),
                                 ("mov", "ax"))
                for image, owner, instruction in ((self.reference, 29, previous),
                                                   (self.image, graphics, rebuilt_previous)):
                    code = image.segments[owner].data
                    vmt = instruction.operands[-1].imm
                    class_name = int.from_bytes(code[vmt - 24:vmt - 22], "little")
                    self.assertEqual(code[class_name:class_name + 8], b"\x07TBitmap")
                excluded.update(range(at + old.imm_offset, at + old.imm_offset + 2))
                excluded.update(range(previous.address + previous.imm_offset,
                                      previous.address + previous.imm_offset + 2))
            if old.mnemonic == "mov" and old.op_str.startswith("ax, 0x") and vmts:
                value = old.operands[-1].imm
                if value in vmts:
                    self.assertEqual(new.operands[-1].imm, vmts[value])
                    excluded.update(range(at + old.imm_offset, at + old.imm_offset + 2))
            if old.mnemonic == "mov" and old.op_str.startswith("di, 0x"):
                value, rebuilt_value = old.operands[-1].imm, new.operands[-1].imm
                if value in pointers:
                    self.assertEqual(rebuilt_value, pointers[value])
                else:
                    self.assertEqual(before[index + 1].op_str, "cs", (name, old.op_str))
                    code = self.reference.segments[11].data
                    literal = code[value:value + 1 + code[value]]
                    self.assertEqual(self.image.segments[segment - 1].data[
                        rebuilt_value:rebuilt_value + len(literal)], literal)
                excluded.update(range(at + old.imm_offset, at + old.imm_offset + 2))
            if old.mnemonic == "jmp" and old.op_str.startswith("word ptr cs:[bx +"):
                self.assertEqual(start, 0x378F)
                self.assertEqual((old.disp, new.disp), (start - 6, entry - 6))
                for index in range(3):
                    old_target = int.from_bytes(self.reference.segments[11].data[
                        old.disp + 2 * index:old.disp + 2 * index + 2], "little")
                    new_target = int.from_bytes(self.image.segments[segment - 1].data[
                        new.disp + 2 * index:new.disp + 2 * index + 2], "little")
                    self.assertEqual(old_target - start, new_target - entry)
                    self.assertTrue(0 <= new_target - entry < size)
                excluded.update(range(at + old.disp_offset, at + old.disp_offset + 2))
        self.assertEqual(bytes(byte for index, byte in enumerate(native) if index not in excluded),
                         bytes(byte for index, byte in enumerate(actual) if index not in excluded), name)
        return before, after

    def test_real_form_retains_native_instance_size_and_published_image(self):
        from native_test_data import form_layout

        expected = (0x3C59, {"Bild": 0x17C})
        self.assertEqual(form_layout(self.reference, "TStartform"), expected)
        self.assertEqual(form_layout(self.image, "TStartform"), expected)

    def test_twelve_callbacks_preserve_peer_order_descriptions_and_typed_vmts(self):
        from test_english_highscores import _data_targets
        from test_native_recovery import _table_targets

        values, slots, pointers = self.data_bindings()
        providers = self.providers()
        data, targets = _data_targets(self.image)
        inherited = ((26, 0xBA), (26, 0xE4), (3, 0x2511), (26, 0x11D), (3, 0x25C4))
        offsets = tuple(0x2CB6 + 282 * index for index in range(12))
        for index, (scenario, vmt) in enumerate(zip(SCENARIOS, values[:12], strict=True)):
            with self.subTest(scenario=scenario):
                start = 0x1613 + index * 367
                native_targets = _table_targets(self.reference, 0x1DA2 + index * 32, 6)
                self.assertEqual(native_targets[0], (11, start))
                self.assertEqual(data[vmt:vmt + 8], bytes.fromhex("1a01e6fe00000000"))
                callback = targets[vmt + 8]
                for slot, identity in enumerate(inherited, 1):
                    self.assertEqual(native_targets[slot], (identity[0] - 1, identity[1]))
                    self.assertEqual(targets[vmt + 8 + 4 * slot], self.target(identity, providers))
                before, _ = self.assert_body(f"TStartScenario{scenario}Toggle.Activate", start,
                    367, 112, 4, providers, slots, pointers, actual_target=callback)
                clears = [instruction.operands[-1].imm for instruction in before
                          if instruction.mnemonic == "add" and instruction.op_str.startswith("di, 0x")
                          and instruction.operands[-1].imm in offsets]
                self.assertEqual(clears, [offset for peer, offset in enumerate(offsets) if peer != index])
                self.assertEqual(sum(self.native_calls.get((12, start + instruction.address)) ==
                                     (26, 0x6FE) for instruction in before), 11)
                self.assertEqual(before[1].operands[-1].imm, scenario)

    def test_complete_release_show_and_mode_bodies_preserve_all_fields_and_dispatch(self):
        _, slots, pointers = self.data_bindings()
        providers = self.providers()
        for name, start, size, count in (("TStartform.ReleaseStartWindowBitmaps", 0x4CE9, 442, 149),
                                         ("TStartform.ShowStartWindow", 0x2798, 1161, 367),
                                         ("TStartScenarioModeButton.Activate", 0x2CF, 2844, 931)):
            with self.subTest(procedure=name):
                self.assert_body("START." + name, start, size, count, 4,
                                 providers, slots, pointers)

    def test_complete_initializer_preserves_constructor_arguments_and_defaults(self):
        import gen_data
        from test_english_start import ALL_START_VMTS

        _, slots, pointers = self.data_bindings()
        providers = self.providers()
        values = self.captured("CaptureInitBindings")
        self.assertEqual(len(values), 10)
        slots.update(zip((0x8C, 0x92, 0x90, 0x8E, 0x1478, 0x8A), values[:6], strict=True))
        pointers.update({0x56DC: values[6], 0x56E0: values[7], 0xA02: values[9]})
        captured = self.captured("CaptureAllStartVMTs")
        self.assertEqual(len(captured), len(ALL_START_VMTS))
        actual_vmts = dict(zip(ALL_START_VMTS, captured, strict=True))
        vmts = {offset + 16: actual_vmts[name]
                for offset, (name, _, _) in gen_data.CONTROL_VMTS.items() if name in actual_vmts}
        vmts.update({0x1E62 + 32 * index: actual_vmts[f"StartScenario{scenario}ToggleVMT"]
                     for index, scenario in enumerate(range(8, 14))})
        self.assertEqual(len(vmts), len(actual_vmts))
        self.assert_body("START.TStartform.InitializeStartWindow", 0x378F, 5466, 2199, 4,
                         providers, slots, pointers, vmts=vmts)

    def test_complete_mouse_handlers_preserve_typed_receivers_and_call_providers(self):
        import decompile

        _, slots, pointers = self.data_bindings()
        providers = self.providers()
        methods = dict((name, (segment.index + 1, offset)) for segment in self.image.segments
                       for name, offset in decompile.published_methods(segment, "TStartform"))
        for name, start, size, count, cleanup in (("BildMouseDown", 0x4EA3, 1296, 425, 16),
                                                 ("BildMouseMove", 0x53B3, 204, 68, 14),
                                                 ("BildMouseUp", 0x547F, 390, 130, 16)):
            with self.subTest(method=name):
                self.assertIn(name, methods)
                self.assert_body("TStartform." + name, start, size, count, cleanup,
                                 providers, slots, pointers, actual_target=methods[name])

    def test_complete_key_handler_preserves_its_allocated_zero_tail(self):
        import decompile

        _, slots, pointers = self.data_bindings()
        values = self.captured("CaptureInitBindings")
        self.assertEqual(len(values), 10)
        slots.update({0x7CF6: values[8], 0x7CF8: values[8] + 2})
        methods = [(segment.index + 1, offset) for segment in self.image.segments
                   for name, offset in decompile.published_methods(segment, "TStartform")
                   if name == "FormKeyDown"]
        self.assertEqual(len(methods), 1)
        self.assert_body("TStartform.FormKeyDown", 0x5605, 107, 38, 14,
                         self.providers(), slots, pointers, actual_target=methods[0],
                         allocated_tail=True)
