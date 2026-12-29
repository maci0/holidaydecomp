"""Verify the complete object dispatcher, CS tables and canonical logical operands."""

import re
import shutil
import tomllib
import unittest
from pathlib import Path

import decompile
from native_test_data import flat_data_references
from rebrew.compiler.delphi16 import compile_ne
from rebrew.metadata.functions import load_metadata

ROOT = Path(__file__).resolve().parent.parent
ORIGINAL = ROOT / "original/holiday.exe"
TIMEOUT = tomllib.loads((ROOT / "rebrew-project.toml").read_text())["compiler"]["timeout"]


@unittest.skipUnless(ORIGINAL.is_file() and shutil.which("docker"), "native image and Docker required")
class ObjektDispatchTest(unittest.TestCase):
    def test_complete_dispatch_and_operand_bindings(self):
        source = flat_data_references((ROOT / "src/main/OBJEKT.PAS").read_text())
        start = source.index("procedure AdvanceActorSlotState(", source.index("\nimplementation\n"))
        body = source[start:source.index("\nend;", start) + 5]
        work = ROOT / ".scratch/objekt-dispatch-test"
        work.mkdir(parents=True, exist_ok=True)
        near_headers = [next(line for line in source.splitlines() if line.startswith(prefix))
                        for prefix in ("function ResolveAdjacentHarborHeading(", "function IsActorDirectionBlocked(", "function IsActorDirectionTerrainBlocked(",
                                       "function CanActorStepToClearTile(", "procedure ChooseActorDetourOrRemove(", "function AdjustOctantDirectionOnce(")]
        near_bodies = [header + ("begin Result:=False;end;" if header.endswith(": Boolean;")
                                 else "begin Result:=0;end;" if header.startswith("function") else "begin end;")
                       for header in near_headers]
        far_headers = [next(line for line in source.splitlines() if line.startswith("procedure " + name + "("))
                       for name in ("ChooseRandomActorTargetOrRemove", "UpdateActorNegativeYOffsets", "UpdateActorNegativeXOffsets", "UpdateActorTwoStepNegativeYOffsets", "UpdateActorTwoStepNegativeXOffsets")]
        animation = (ROOT / "src/main/ANIM.PAS").read_text()
        animation_symbols = load_metadata(ROOT)
        far_headers += [next(line for line in animation.splitlines()
                             if line.startswith(prefix + " " + animation_symbols["MAIN", 0x110000 + offset]["symbol"] + "("))
                        for prefix, offset in (("function", 0x000C), ("procedure", 0x2DF2),
                                               ("procedure", 0x6CBA), ("procedure", 0x6EE7), ("procedure", 0x75DE))]
        far_headers += ["function ReadBoundedTerrainBaseKind(TileX,TileY:Integer):Integer;", "function ReadBoundedTerrainSlopeKind(TileX,TileY:Integer):Integer;",
                        "function ReadBoundedActorTileState(LayerIndex,TileY,TileX:Word):Word;"]
        far_bodies = [header + ("begin Result:=False;end;" if header.endswith(": Boolean;")
                                else "begin Result:=0;end;" if header.startswith("function") else "begin end;")
                      for header in far_headers]
        objekt_src = (ROOT / "src/main/OBJEKT.PAS").read_text()
        limits_decl = next(line for line in objekt_src.splitlines() if "ActorDirectionStepLimits:" in line)
        rot_start = objekt_src.index("  ActorProbeRotationSteps: array[0..3, 0..1] of SmallInt = (")
        rot_decl = objekt_src[rot_start:objekt_src.index(");", rot_start) + 2]
        (work / "BMATCHU.PAS").write_text(
            "unit BMATCHU;{$F+}interface\nconst\n" + limits_decl + "\n" + rot_decl + "\n" + body.splitlines()[0] + "\nprocedure KeepBindings;\nimplementation\n"
            "uses MAP,DataVal,WAVEFX,ANIM;\n"
            "const NoRouteDirection = 255;\n" + "\n".join(far_bodies) + "\n{$F-}\n" + "\n".join(near_bodies)
            + "\n{$F+}\n" + body + "\nprocedure KeepBindings;var R:Word;begin\n"
            + 'ChooseRandomActorTargetOrRemove(0,0,0);UpdateActorNegativeYOffsets(0);UpdateActorNegativeXOffsets(0)\n'
            '  ;UpdateActorTwoStepNegativeYOffsets(0);UpdateActorTwoStepNegativeXOffsets(0);\n'
            'IsPackedPositionVisible(0);RemoveActorSlot(0);UpdateHarborActorSpriteOffsets(0);UpdateSurfChampionshipSpriteOffsets(0)\n'
            '  ;UpdateHelicopterSpritesAndOffsets(0);\n'
            'ReadBoundedTerrainBaseKind(0,0);ReadBoundedTerrainSlopeKind(0,0);ReadBoundedActorTileState(0,0,0);\n'
            'ResolveAdjacentHarborHeading(0);\n'
            'IsActorDirectionBlocked(0,0);IsActorDirectionTerrainBlocked(0,0);CanActorStepToClearTile(0,0)\n'
            '  ;ChooseActorDetourOrRemove(0);AdjustOctantDirectionOnce(0);\n'
            'WAVEFX.PlaySoundEffect(0);R:=Random(5);end;\n'
            'end.\n')
        maps = (ROOT / "src/main/MAP.PAS").read_text()
        start = maps.index("  TActorTilePosition = packed record")
        slot_type = maps[start:maps.index("\n  TActorStates =", start)]
        names = ("Slots", "SpawnedWhaleCount", "SpawnedSharkCount", "PrimaryActorTileStateMap", "CompactActorFrameTablePtr", "ActorRouteMask", "ActorCoordinateFrameTablePtr")
        variables = ["Slots:PActorStates;" if name == "Slots" else next(line for line in maps.splitlines() if line.startswith("  " + name + ":"))
                     for name in names]
        sound_consts = "\n".join(line for line in maps.splitlines()
                                 if re.match(r"  (?:Sound\w+|EmptyActorTileState) = \d+;", line))
        uibase = (ROOT / "src/main/UIBASE.PAS").read_text()
        anim_frame_types = uibase[uibase.index("  TAnimationSpriteMetrics ="):uibase.index("\nconst\n  SabotageEventSlotCount")]
        (work / "MAP.PAS").write_text("unit MAP;interface\nconst\n" + sound_consts + "\ntype TTileByteGrid=array[0..0,0..250]of Byte;PTileByteGrid=^TTileByteGrid;\n" + anim_frame_types + "\n" + slot_type
                                      + "\nTActorStates=array[0..0]of TActorRuntimeStateView;PActorStates=^TActorStates;PLongIntValue=^LongInt;\nvar\n"
                                      + "\n".join(variables) + "\nimplementation\nend.\n")
        anim_types = re.search(r"(?ms)^  TAnimationDirectionDelta = .*?^  TAnimationFrameRange = [^\n]+$", animation)[0]
        anim_consts_start = animation.index("  QuadSpawnOffsets: array[0..3, 104..107]")
        anim_consts = animation[anim_consts_start:animation.index("\nprocedure ClearMissHolidayActorSpawned;", anim_consts_start)]
        (work / "ANIM.PAS").write_text("unit ANIM;interface\nuses MAP;\ntype\n" + anim_types.replace("UIBASE.", "MAP.")
                                       + "\nimplementation\nend.\n")
        (work / "DATAVAL.PAS").write_text("unit DataVal;interface\nuses ANIM;\nconst\n"
                                          "  ActorProcessingOptions: packed record ActorUpdatesEnabled, AnimationsEnabled: Byte; end =\n"
                                          "    (ActorUpdatesEnabled: 1; AnimationsEnabled: 1);\n"
                                          "  MapFacing: ShortInt = 0;\n" + anim_consts
                                          + "\nimplementation\nend.\n")
        wavefx = (ROOT / "src/main/WAVEFX.PAS").read_text()
        declaration = next(line for line in wavefx.splitlines() if line.startswith("procedure PlaySoundEffect("))
        (work / "WAVEFX.PAS").write_text("unit WAVEFX;{$F+}interface\n" + declaration
                                        + "\nimplementation\n" + declaration + "begin end;\nend.\n")
        arguments = ["MAP." + name for name in names]
        arguments += ["DataVal.ActorProcessingOptions", "DataVal.MapFacing",
                      "DataVal.FacingSpriteBases", "DataVal.CoordinateFrameRanges", "DataVal.MotionDeltas",
                      "DataVal.DirectionToMotion", "DataVal.TennisSpriteCycleOffsets",
                      "BMATCHU.ActorDirectionStepLimits", "BMATCHU.ActorProbeRotationSteps"]
        program = work / "PROBE.DPR"
        program.write_text("program PROBE;uses BMATCHU,MAP,DataVal;\nprocedure Inspect(var "
                           + ",".join("A" + str(i) for i in range(len(arguments))) + ");far;begin end;\nbegin Inspect(\n"
                           + ",\n".join(arguments) + ");AdvanceActorSlotState(0);KeepBindings;end.\n")
        result = compile_ne(program, workdir=work / "compiler", timeout=TIMEOUT, extra_args=("-$S-",))
        image, original = decompile.Image(result.exe_path), decompile.Image(ORIGINAL)
        segment = image.segments[0]
        starts = [i for i in range(len(segment.data)) if segment.data[i] == 0xC8 and segment.data[i + 4:i + 6] == bytes.fromhex("803e")]
        self.assertEqual(len(starts), 1)
        entry = starts[0]
        native = original.segments[19].data[0x109F:] + b"\0"
        self.assertEqual(len(native), 10557)
        instructions = list(decompile.engine().disasm(native, 0))
        actual_ins = list(decompile.engine().disasm(segment.data[entry:entry + 12000], 0))
        end = next(n for n, i in enumerate(actual_ins) if i.mnemonic == "retf")
        actual_ins = actual_ins[:end + 1]
        self.assertEqual(sum(i.size for i in actual_ins), 10557)
        actual = segment.data[entry:entry + 10557]
        calls = [i for i in instructions if i.mnemonic == "lcall"]
        near_calls = [i for i in instructions if i.mnemonic == "call"]
        switches = [i for i in instructions if i.mnemonic == "jmp" and "cs:" in i.op_str]
        references = [i for i in instructions if i.disp in (0x55, 0x6FD6, 0x6FEE, 0x6FF0, 0x551C, 0x7C,
                                                           0x6FC6, 0x6FCA, 0x6FE2, 0x3BB2, 0x3CD4, 0x3CD6,
                                                           0x3660, 0x3662, 0x3792, 0x3C64, 0x3620, 0x3622,
                                                           0x33C0, 0x33C2, 0x33C4, 0x33C6, 0x33C8, 0x33CA)]
        excluded = {j for i in calls for j in range(i.address + 1, i.address + 5)}
        excluded |= {j for i in near_calls for j in range(i.address + 1, i.address + 3)}
        excluded |= {j for i in references + switches for j in range(i.address + i.disp_offset, i.address + i.disp_offset + i.disp_size)}
        # Include the six-byte native frame; only independently bound operands differ.
        self.assertEqual([(j, a, b) for j, (a, b) in enumerate(zip(actual, native)) if j not in excluded and a != b],
                         [])
        native_ins = list(decompile.engine().disasm(native, 0x109F))
        probe_ins = list(decompile.engine().disasm(actual, entry))
        self.assertEqual([i.size for i in probe_ins], [i.size for i in native_ins])

        def callees(image, index, ins):
            fixups = decompile.internal_call_address_targets(image)
            return [("far", fixups.get((index, i.address))) if i.mnemonic == "lcall" else ("near", i.operands[0].imm)
                    for i in ins if i.mnemonic in ("lcall", "call")]

        native_calls, probe_calls = callees(original, 19, native_ins), callees(image, 0, probe_ins)
        self.assertEqual(len(native_calls), 99)
        # Probe stubs are emitted in source order: the far headers, then the near ones.
        far_names = [(19, 0x3B3), (19, 0x745), (19, 0xA14), (19, 0xCE3), (19, 0xE6D), (17, 0xC), (17, 0x2DF2),
                     (17, 0x6CBA), (17, 0x6EE7), (17, 0x75DE), (0, 0x3E0D), (0, 0x3E8D), (0, 0x3D54)]
        near_names = [0x2, 0x217, 0x2C3, 0x357, 0x4F9, 0x497]
        probe_far = sorted({t for k, t in probe_calls if k == "far" and t[0] == 0 and t[1] < entry})
        probe_near = sorted({t for k, t in probe_calls if k == "near"})
        expected = {("far", n): ("far", p) for n, p in zip(far_names, probe_far, strict=True)}
        expected |= {("near", n): ("near", p) for n, p in zip(near_names, probe_near, strict=True)}
        # SOUND 30B6 lies after the probe unit; System's Random is in the RTL segment.
        for name, inside in (((20, 0x30B6), lambda t: t[0] == 0 and t[1] > entry), ((33, 0x1D8C), lambda t: t[0] != 0)):
            targets = {p for n, p in zip(native_calls, probe_calls) if n == ("far", name)}
            self.assertEqual(len(targets), 1)
            self.assertTrue(inside(next(iter(targets))[1]))
            expected[("far", name)] = next(iter(targets))
        self.assertEqual([(n, p) for n, p in zip(native_calls, probe_calls) if expected.get(n) != p], [])

        # 79 state entries at 1001 and a five-entry W1E table at FF7, both relative to the entry.
        def table(ins):
            return [i.disp for i in ins if i.mnemonic == "jmp" and "cs:" in i.op_str]

        def words(data, start, base):
            return [int.from_bytes(data[start + 2 * k:start + 2 * k + 2], "little") - base for k in range(84)]

        self.assertEqual(table(native_ins), [0x1001, 0xFF7])
        self.assertEqual(words(original.segments[19].data, 0xFF7, 0x109F),
                         words(segment.data, table(probe_ins)[1], entry))

        # The probe main passes the bound globals to Inspect in argument order.
        bases = [i.operands[1].imm for i in decompile.engine().disasm(segment.data[:entry], 0)
                 if i.mnemonic == "mov" and i.op_str.startswith("di, 0x")][:16]
        native_bases = [0x6FD6, 0x6FEE, 0x6FF0, 0x551C, 0x6FC6, 0x6FCA, 0x6FE2, 0x54, 0x7C,
                        0x33C0, 0x3620, 0x3660, 0x3792, 0x3BB2, 0x3C64, 0x3CD4]
        sizes = [4, 2, 2, 4, 4, 2, 2, 2, 2, 48, 64, 64, 16, 124, 16, 16]
        operands = 0
        for a, b in zip(native_ins[1:], probe_ins[1:]):
            if a.bytes == b.bytes or a.mnemonic in ("lcall", "call") or "cs:" in a.op_str:
                continue
            owner = [k for k, base in enumerate(native_bases) if base <= a.disp < base + sizes[k]]
            self.assertEqual(len(owner), 1, a.op_str)
            self.assertEqual(b.disp - bases[owner[0]], a.disp - native_bases[owner[0]], a.op_str)
            operands += 1
        self.assertEqual(operands, 590)
