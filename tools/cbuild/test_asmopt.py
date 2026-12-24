"""asmopt.py rules and their safety checks. Run: uv run pytest experiments/c-match"""

import re
import subprocess
import sys
import uuid
from pathlib import Path

ROOT = next(p for p in Path(__file__).resolve().parents if (p / "rebrew-project.toml").is_file())
SCRIPT = Path(__file__).with_name("asmopt.py")


def run(body: str, c_source: str) -> list[str]:
    """Wrap body in a proc named F, run asmopt.py, return the rewritten body lines."""
    work = ROOT / ".scratch" / f"test-asmopt-{uuid.uuid4().hex}"
    work.mkdir(parents=True)
    (work / "in.asm").write_text("F\tproc\tfar\n" + body.strip("\n") + "\nF\tendp\n")
    (work / "src.c").write_text(c_source)
    subprocess.run([sys.executable, str(SCRIPT), str(work / "in.asm"), str(work / "out.asm"), str(work / "src.c")],
                   check=True)
    lines = (work / "out.asm").read_text().splitlines()[1:-1]
    for path in work.iterdir():
        path.unlink()
    work.rmdir()
    return [line.strip().replace("\t", " ") for line in lines]


VOID = "void far pascal F(void);\n"
BYTE = "Byte far pascal F(void);\n"
WORD = "Word far pascal F(void);\n"


def test_reload_dropped_when_unchanged() -> None:
    out = run("\tles\tbx,dword ptr [bp+6]\n\tmov\tal,byte ptr es:[bx]\n\tles\tbx,dword ptr [bp+6]\n"
              "\tmov\tah,byte ptr es:[bx+1]\n\tret\t4", WORD)
    assert out.count("les di,dword ptr [bp+6]") == 1


def test_reload_kept_after_register_write() -> None:
    out = run("\tles\tbx,dword ptr [bp+6]\n\tmov\tbx,ax\n\tles\tbx,dword ptr [bp+6]\n\tmov\tal,byte ptr es:[bx]\n"
              "\tret\t4", BYTE)
    assert out.count("les di,dword ptr [bp+6]") == 2


def test_reload_kept_across_label() -> None:
    code = ("\tles\tbx,dword ptr [bp+6]\n@1@2:\n\tles\tbx,dword ptr [bp+6]\n\tmov\tal,byte ptr es:[bx]\n"
            "%s\tret\t4")
    assert run(code % "\tcmp\tal,3\n\tje\t@1@2\n", BYTE).count("les di,dword ptr [bp+6]") == 2
    assert run(code % "", BYTE).count("les di,dword ptr [bp+6]") == 1  # no jump reaches the label


def test_index_order_needs_ax_dead() -> None:
    dead_ax = run("\tshl\tax,2\n\tmov\tbx,ax\n\tmov\tax,word ptr [bx]\n\tret", WORD)
    assert dead_ax[:2] == ["mov di,ax", "shl di,2"]
    # Writing AL leaves AH live: the later read of AH must block the rewrite.
    live_ah = run("\tshl\tax,2\n\tmov\tbx,ax\n\tmov\tal,byte ptr [bx]\n\tadd\tah,1\n\tret", VOID)
    assert live_ah[:2] == ["shl ax,2", "mov di,ax"]


def test_long_copy_swaps_registers_only_when_dead() -> None:
    body = ("\tmov\tax,word ptr [bp-2]\n\tmov\tdx,word ptr [bp-4]\n\tmov\tword ptr DGROUP:_H+2,ax\n"
            "\tmov\tword ptr DGROUP:_H,dx\n\tret")
    assert run(body, VOID)[:2] == ["mov ax,word ptr [bp-4]", "mov dx,word ptr [bp-2]"]
    # A LongInt result keeps AX and DX live at ret: only the plain pair swap may apply, never the register swap.
    long_result = run(body, "long far pascal F(void);\n")
    assert "mov ax,word ptr [bp-2]" in long_result


def test_divide_remainder_through_xchg_only_for_byte_result() -> None:
    body = "\tmov\tcx,4\n\tcwd\t\n\tidiv\tcx\n\tmov\tbyte ptr [bp-1],dl\n\tmov\tal,byte ptr [bp-1]\n\tret\t2"
    byte = run(body, BYTE)
    assert byte[:4] == ["cwd", "mov cx,4", "idiv cx", "xchg dx,ax"]
    # A Word result keeps AH live; xchg would change it.
    assert "xchg dx,ax" not in run(body, WORD)


def test_parameter_reload_dropped_after_store_through_es() -> None:
    # Delphi keeps a pointer parameter in ES:DI across a store through it (UEMAP2 SetOverviewVerticalThumb).
    out = run("\tles\tbx,dword ptr [bp+6]\n\tmov\tword ptr es:[bx],ax\n\tles\tbx,dword ptr [bp+6]\n"
              "\tmov\tal,byte ptr es:[bx]\n\tret\t4", BYTE)
    assert out.count("les di,dword ptr [bp+6]") == 1


def test_global_reload_kept_after_store_through_es() -> None:
    out = run("\tles\tbx,dword ptr DGROUP:G\n\tmov\tword ptr es:[bx],ax\n\tles\tbx,dword ptr DGROUP:G\n"
              "\tmov\tal,byte ptr es:[bx]\n\tret\t4", BYTE)
    assert out.count("les di,dword ptr DGROUP:G") == 2


def test_reload_dropped_after_parent_local_store() -> None:
    out = run("\tmov\tbx,word ptr [bp+4]\n\tmov\tbyte ptr ss:[bx-4],al\n\tmov\tbx,word ptr [bp+4]\n"
              "\tmov\tbyte ptr ss:[bx-3],al\n\tret\t6", VOID)
    assert out.count("mov di,word ptr [bp+4]") == 1


def test_far_pointer_forwarded_through_es_di_only_for_pointer_parameters() -> None:
    body = "\tpush\tword ptr [bp+8]\n\tpush\tword ptr [bp+6]\n\tcall\tfar ptr G\n\tret\t4"
    pointer = run(body, "void far pascal F(Byte far *P);\n")
    assert pointer[:3] == ["les di,dword ptr [bp+6]", "push es", "push di"]
    # A LongInt argument is pushed the same way; loading it with les would be wrong.
    assert run(body, "void far pascal F(long Amount);\n")[:2] == ["push word ptr [bp+8]", "push word ptr [bp+6]"]


def test_mov_ah_zero_becomes_xor_only_when_flags_dead_across_jumps() -> None:
    dead = run("\tmov\tah,0\n\tmov\tword ptr [bp-2],ax\n\tjmp\tshort @1@9\n@1@9:\n\tcmp\tax,1\n\tret", WORD)
    assert dead[0] == "xor ah,ah"
    # The jump target reads CF: `mov` must stay, `xor` would clear it.
    live = run("\tmov\tah,0\n\tjmp\tshort @1@9\n@1@9:\n\tadc\tax,0\n\tret", WORD)
    assert live[0] == "mov ah,0"


def test_long_compare_jne_after_jg_becomes_jl() -> None:
    body = ("\tcmp\tword ptr [bp+8],0\n\tjg\tshort @1@1\n\tjne\tshort @1@2\n\tcmp\tword ptr [bp+6],0\n"
            "\tjbe\tshort @1@2\n@1@1:\n\tmov\tax,1\n@1@2:\n\tret\t")
    assert run(body, WORD)[1:3] == ["jg short @1@1", "jl short @1@2"]


def test_long_compare_jne_after_jl_becomes_jg() -> None:
    body = ("\tcmp\tword ptr [bp+8],0\n\tjl\tshort @1@1\n\tjne\tshort @1@2\n\tcmp\tword ptr [bp+6],0\n"
            "\tjae\tshort @1@2\n@1@1:\n\tmov\tax,1\n@1@2:\n\tret\t")
    assert run(body, WORD)[1:3] == ["jl short @1@1", "jg short @1@2"]


def test_merged_result_store_is_copied_into_each_arm() -> None:
    body = ("\tenter\t4,0\n\tcmp\tword ptr [bp+4],7\n\tjle\tshort @1@1\n\tmov\tax,word ptr [bp+4]\n\tsub\tax,8\n"
            "\tjmp\tshort @1@2\n@1@1:\n\tmov\tax,word ptr [bp+4]\n@1@2:\n\tmov\tword ptr [bp-2],ax\n"
            "\tmov\tax,word ptr [bp-2]\n\tleave\t\n\tret\t2")
    out = run(body, WORD)
    assert out[out.index("sub ax,8") + 1] == "mov word ptr [bp-2],ax"
    assert sum(x == "mov word ptr [bp-2],ax" for x in out) == 2


def test_long_pair_renamed_to_ax_low() -> None:
    body = ("\tenter\t4,0\n\tmov\tdx,word ptr [bp+10]\n\tmov\tax,word ptr [bp+12]\n\tcmp\tax,word ptr [bp+8]\n"
            "\tjg\tshort @1@1\n\tmov\tword ptr [bp-4],dx\n\tmov\tword ptr [bp-2],ax\n@1@1:\n"
            "\tmov\tax,word ptr [bp-4]\n\tmov\tdx,word ptr [bp-2]\n\tleave\t\n\tretf\t8")
    out = run(body, WORD)
    assert out[1:4] == ["mov ax,word ptr [bp+10]", "mov dx,word ptr [bp+12]", "cmp dx,word ptr [bp+8]"]
    assert out[-4:-2] == ["mov ax,word ptr [bp-4]", "mov dx,word ptr [bp-2]"]


def test_imul_folds_across_an_independent_load() -> None:
    out = run("\tmov\tax,word ptr [bp+6]\n\tmov\tdx,word ptr [bp+8]\n\timul\tax,ax,251\n\tret\t4", WORD)
    assert out[:2] == ["mov dx,word ptr [bp+8]", "imul ax,word ptr [bp+6],251"]


def test_long_compare_tests_less_first() -> None:
    out = run("\tcmp\tdx,word ptr [bp+8]\n\tjg\tshort @1@2\n\tjl\tshort @1@3\n@1@2:\n@1@3:\n\tret\t4", WORD)
    assert out[1:3] == ["jl short @1@3", "jg short @1@2"]


def test_switch_reshaped_to_delphi_case() -> None:
    work = ROOT / ".scratch" / f"test-asmopt-{uuid.uuid4().hex}"
    work.mkdir(parents=True)
    (work / "in.asm").write_text(
        "F\tproc\tfar\n\tmov\tbx,word ptr DGROUP:MODE\n\tsub\tbx,6\n\tcmp\tbx,2\n\tja\tshort @1@9\n\tshl\tbx,1\n"
        "\tjmp\tword ptr cs:@1@C1[bx]\n@1@2:\n\tcall\tnear ptr A\n@1@3:\n\tjmp\tshort @1@9\n"
        "\tjmp\tshort @1@9\n@1@4:\n\tcall\tnear ptr B\n\tjmp\tshort @1@3\n@1@9:\n\tret\t\nF\tendp\n"
        "@1@C1\tlabel\tword\n\tdw\t@1@2\n\tdw\t@1@9\n\tdw\t@1@4\n")
    (work / "src.c").write_text(VOID)
    subprocess.run([sys.executable, str(SCRIPT), str(work / "in.asm"), str(work / "out.asm"), str(work / "src.c")],
                   check=True)
    out = [x.strip().replace("\t", " ") for x in (work / "out.asm").read_text().splitlines()]
    for path in work.iterdir():
        path.unlink()
    work.rmdir()
    # Table first, the empty arm's entry on its own jmp, index through AX, arms jump straight to the end.
    assert out[:4] == ["@1@C1 label word", "dw @1@2", "dw @1@2@empty", "dw @1@4"]
    assert out[5:11] == ["mov ax,word ptr DGROUP:MODE", "sub ax,6", "cmp ax,2", "ja short @1@9", "mov bx,ax", "shl bx,1"]
    assert "@1@2@empty:" in out and out.count("jmp @1@9") == 3


def test_empty_case_zero_gets_its_table_entry_back() -> None:
    work = ROOT / ".scratch" / f"test-asmopt-{uuid.uuid4().hex}"
    work.mkdir(parents=True)
    (work / "in.asm").write_text(
        "F\tproc\tfar\n\tles\tbx,dword ptr [bp+6]\n\tmov\tbx,word ptr es:[bx+12]\n\tdec\tbx\n\tcmp\tbx,1\n"
        "\tja\tshort @1@9\n\tshl\tbx,1\n\tjmp\tword ptr cs:@1@C1[bx]\n\tjmp\t@1@9\n@1@2:\n\tcall\tnear ptr A\n"
        "\tjmp\t@1@9\n@1@4:\n\tcall\tnear ptr B\n@1@9:\n\tret\t\nF\tendp\n"
        "@1@C1\tlabel\tword\n\tdw\t@1@2\n\tdw\t@1@4\n")
    (work / "src.c").write_text(VOID)
    subprocess.run([sys.executable, str(SCRIPT), str(work / "in.asm"), str(work / "out.asm"), str(work / "src.c")],
                   check=True)
    out = [x.strip().replace("\t", " ") for x in (work / "out.asm").read_text().splitlines()]
    for path in work.iterdir():
        path.unlink()
    work.rmdir()
    assert out[:4] == ["@1@C1 label word", "dw @1@C1@zero", "dw @1@2", "dw @1@4"]
    assert out[5:13] == ["les di,dword ptr [bp+6]", "mov ax,word ptr es:[di+12]", "cmp ax,2", "ja short @1@9",
                         "mov bx,ax", "shl bx,1", "jmp word ptr cs:@1@C1[bx]", "@1@C1@zero:"]


def test_code_segment_literal_pushed_through_di() -> None:
    body = "\txor\tax,ax\n\tor\tax,7654\n\tpush\tcs\n\tpush\tax\n\tcall\tfar ptr G\n\tret\t"
    assert run(body, VOID)[:3] == ["mov di,7654", "push cs", "push di"]
    lit = "\txor\tax,ax\n\tor\tax,7654\n\tpush\tcs\n\tpush\tax\n\tcall\tfar ptr G\n"
    assert run(lit * 8, VOID).count("push di") == 8  # each rewrite shortens the body by one line


def test_class_reference_pushed_through_dx_ax() -> None:
    body = ("\tmov\tdi,offset _T_VMT\n\tmov\tax,seg _T_VMT\n\tpush\tax\n\tpush\tdi\n\tcall\tfar ptr G\n"
            "\tmov\tword ptr DGROUP:P,ax\n\tret\t")
    assert run(body, VOID)[:4] == ["mov ax,offset _T_VMT", "mov dx,seg _T_VMT", "push dx", "push ax"]


WITH_LOCAL = "/* FRAME 8 */\nvoid far pascal F(void)\n{ struct { Word Pad[2]; Byte far *With; } L;\n"


def test_with_local_filled_from_es_di_and_pushed_from_it() -> None:
    body = ("\tles\tdi,dword ptr [bp+6]\n\tmov\tax,word ptr es:[di+380]\n\tmov\tdx,word ptr es:[di+382]\n"
            "\tmov\tword ptr [bp-4],ax\n\tmov\tword ptr [bp-2],dx\n\tpush\t16\n\tpush\tword ptr [bp-2]\n"
            "\tpush\tword ptr [bp-4]\n\tcall\tfar ptr G\n\tpush\tword ptr [bp-2]\n\tpush\tword ptr [bp-4]\n"
            "\tcall\tfar ptr G\n\tret\t")
    assert run(body, WITH_LOCAL) == [
        "les di,dword ptr [bp+6]", "les di,dword ptr es:[di+380]", "mov word ptr [bp-4],di",
        "mov word ptr [bp-2],es", "push 16", "push es", "push di", "call far ptr G",
        "les di,dword ptr [bp-4]", "push es", "push di", "call far ptr G", "ret"]


def test_with_local_filled_from_element_drops_reload() -> None:
    body = ("\tmov\tax,word ptr es:[di]\n\tmov\tdx,word ptr es:[di+2]\n\tmov\tword ptr [bp-4],ax\n"
            "\tmov\tword ptr [bp-2],dx\n\tles\tdi,dword ptr [bp-4]\n\tpush\tword ptr es:[di+20]\n\tret\t")
    assert run(body, WITH_LOCAL)[:4] == ["les di,dword ptr es:[di]", "mov word ptr [bp-4],di",
                                         "mov word ptr [bp-2],es", "push word ptr es:[di+20]"]


def test_word_case_chain_compares_with_zero() -> None:
    body = "\tmov\tax,word ptr DGROUP:M\n\tor\tax,ax\n\tje\tshort @1@1\n\tcmp\tax,1\n\tjne\tshort @1@2\n@1@1:\n@1@2:\n\tret\t"
    assert run(body, VOID)[1] == "cmp ax,0"


def test_byte_plus_one_widens_to_integer() -> None:
    body = "\tmov\tal,byte ptr DGROUP:A\n\tinc\tal\n\tmov\tbyte ptr DGROUP:B,al\n\tret\t"
    assert run(body, VOID)[:4] == ["mov al,byte ptr DGROUP:A", "xor ah,ah", "inc ax", "mov byte ptr DGROUP:B,al"]


def test_zero_extended_byte_passed_as_longint_through_dx() -> None:
    src = VOID + "extern void far pascal G(long Value);\n"
    body = "\tmov\tal,byte ptr DGROUP:A\n\tmov\tah,0\n\tpush\t0\n\tpush\tax\n\tcall\tfar ptr G\n\tret\t"
    assert run(body, src)[2:5] == ["xor dx,dx", "push dx", "push ax"]
    words = VOID + "extern void far pascal G(int High, int Low);\n"  # two Words keep Borland's `push 0`
    assert "push 0" in run(body, words)


def test_embedded_address_argument_when_es_is_reloaded_before_use() -> None:
    src = VOID + "extern void far * near pascal FORM;\n"
    body = ("\tmov\tax,word ptr DGROUP:FORM\n\tadd\tax,13408\n\tpush\tword ptr DGROUP:FORM+2\n\tpush\tax\n"
            "\tles\tbx,dword ptr DGROUP:FORM\n\tpush\tword ptr es:[bx+380]\n\tcall\tfar ptr G\n\tret\t")
    assert run(body, src)[:4] == ["les di,dword ptr DGROUP:FORM", "db 81h,0C7h,96,52", "push es", "push di"]


def test_word_locals_are_not_far_pointer_slots() -> None:
    body = "\tpush\tword ptr [bp-6]\n\tpush\tword ptr [bp-8]\n\tcall\tfar ptr G\n\tret\t"
    assert run(body, WITH_LOCAL)[:2] == ["push word ptr [bp-6]", "push word ptr [bp-8]"]


def test_virtual_call_on_field_loads_self_once() -> None:
    body = ("\tpush\tword ptr es:[di+386]\n\tpush\tword ptr es:[di+384]\n\tles\tdi,dword ptr es:[di+384]\n"
            "\tles\tdi,dword ptr es:[di]\n\tcall\tdword ptr es:[di+48]\n\tret\t")
    assert run(body, VOID)[:4] == ["les di,dword ptr es:[di+384]", "push es", "push di", "les di,dword ptr es:[di]"]


def test_embedded_object_virtual_call_forms_self_in_es_di() -> None:
    body = ("\tles\tdi,dword ptr DGROUP:FORM\n\tmov\tax,word ptr DGROUP:FORM\n\tadd\tax,695\n"
            "\tpush\tword ptr DGROUP:FORM+2\n\tpush\tax\n\tmov\tdi,word ptr es:[di+704]\n\tcall\tdword ptr [di+12]\n\tret\t")
    assert run(body, VOID)[1:6] == ["les di,dword ptr DGROUP:FORM", "add di,695", "push es", "push di",
                                    "mov di,word ptr es:[di+9]"]


def test_local_far_address_formed_in_di_only_when_di_dead() -> None:
    body = "\tpush\tss\n\tlea\tax,word ptr [bp-4]\n\tpush\tax\n\tcall\tfar ptr G\n\tret\t"
    assert run(body, VOID)[:3] == ["lea di,word ptr [bp-4]", "push ss", "push di"]
    # DI carries a pointer read before the call: it must not be clobbered.
    live = run("\tmov\tdi,si\n" + body.replace("\tcall", "\tpush\tword ptr [di]\n\tcall"), VOID)
    assert live[1:4] == ["push ss", "lea ax,word ptr [bp-4]", "push ax"]


def test_cross_jumped_tail_copied_back_but_real_join_kept() -> None:
    body = ("\tor\tal,al\n\tjne\tshort @1@2\n\tpush\t1\n\tjmp\tshort @1@3\n@1@2:\n\tcmp\tal,1\n\tjne\tshort @1@4\n"
            "\tpush\t2\n@1@3:\n\tcall\tfar ptr G\n@1@4:\n\tret\t")
    out = run(body, VOID)
    # Arm one gets its own call and jumps to the end; the `or` before a compare chain becomes `cmp al, 0`.
    assert out[:5] == ["cmp al,0", "jne short @1@2", "push 1", "call far ptr G", "jmp @1@4"]
    # A jump into the Result store and exit is a join Delphi shares as well.
    join = run("\tje\tshort @1@2\n\tmov\tal,0\n\tjmp\tshort @1@3\n@1@2:\n\tmov\tal,1\n@1@3:\n\tmov\tbyte ptr [bp-1],al\n"
               "\tleave\t\n\tret\t", BYTE)
    assert "jmp @1@3" in join


def test_long_negate_keeps_low_word_in_ax() -> None:
    out = run("\tmov\tdx,word ptr [bp-4]\n\tmov\tax,word ptr [bp-2]\n\tneg\tax\n\tneg\tdx\n\tsbb\tax,0\n\tpush\tax\n"
              "\tpush\tdx\n\tcall\tfar ptr G\n\tret\t", VOID)
    assert out[:7] == ["mov ax,word ptr [bp-4]", "mov dx,word ptr [bp-2]", "not dx", "neg ax", "sbb dx,-1",
                       "push dx", "push ax"]


def test_far_pointer_global_pushed_through_es_di_only_when_declared_far() -> None:
    body = "\tpush\tword ptr DGROUP:P+2\n\tpush\tword ptr DGROUP:P\n\tcall\tfar ptr G\n\tret\t"
    assert run(body, "extern Byte far * near pascal P;\n" + VOID)[:3] == ["les di,dword ptr DGROUP:P", "push es", "push di"]
    assert run(body, "extern long near pascal P;\n" + VOID)[:2] == ["push word ptr DGROUP:P+2", "push word ptr DGROUP:P"]
    value = "extern Byte far * near pascal P;\nextern void far pascal G(TObject P, Word Size);\n" + VOID
    assert run(body, value)[:2] == ["push word ptr DGROUP:P+2", "push word ptr DGROUP:P"]


def test_far_pointer_field_argument_loaded_with_les_only_for_pointer_parameters() -> None:
    body = "\tpush\tword ptr es:[di+382]\n\tpush\tword ptr es:[di+380]\n\tcall\tfar ptr G\n\tret\t"
    pointer = run(body, "extern void far pascal G(void far *P);\n" + VOID)
    assert pointer[:3] == ["les di,dword ptr es:[di+380]", "push es", "push di"]
    # A LongInt field is pushed the same way and must stay two word pushes.
    assert run(body, "extern void far pascal G(long Amount);\n" + VOID)[:2] == [
        "push word ptr es:[di+382]", "push word ptr es:[di+380]"]


def test_far_call_to_procedure_in_same_file_stays_a_relocated_far_call() -> None:
    work = ROOT / ".scratch" / f"test-asmopt-{uuid.uuid4().hex}"
    work.mkdir(parents=True)
    (work / "in.asm").write_text("G\tproc\tfar\n\tret\t\nG\tendp\nF\tproc\tfar\n\tpush\tcs\n\tcall\tnear ptr G\n"
                                 "\tcall\tfar ptr H\n\tret\t\nF\tendp\n")
    (work / "src.c").write_text(VOID)
    subprocess.run([sys.executable, str(SCRIPT), str(work / "in.asm"), str(work / "out.asm"), str(work / "src.c")],
                   check=True)
    out = [x.strip().replace("\t", " ") for x in (work / "out.asm").read_text().splitlines()]
    for path in work.iterdir():
        path.unlink()
    work.rmdir()
    assert out[4:7] == ["db 9Ah", "dd G", "call far ptr H"]


def test_stored_value_loaded_before_far_pointer() -> None:
    # UEMAP2 SetOverviewVerticalThumb: Delphi reads the value parameter before `les`.
    out = run("\tles\tbx,dword ptr [bp+6]\n\tmov\tax,word ptr [bp+10]\n\tmov\tword ptr es:[bx+452],ax\n\tret\t6", VOID)
    assert out[:2] == ["mov ax,word ptr [bp+10]", "les di,dword ptr [bp+6]"]


def test_nil_store_loads_address_first() -> None:
    # SCHLUSS ResetFirstRegionChildReferences: `Head := nil` is `les; xor ax, ax; mov; mov`.
    out = run("\txor\tax,ax\n\tles\tbx,dword ptr [bp+6]\n\tmov\tword ptr es:[bx],ax\n"
              "\tmov\tword ptr es:[bx+2],ax\n\tret\t4", "void far pascal F(void far * far *Head);\n")
    assert out[:2] == ["les di,dword ptr [bp+6]", "xor ax,ax"]


def test_pointer_parameter_pushed_from_es_di_it_still_holds() -> None:
    # UIBASE TBitmapToggle.ClearSelection passes Self from ES:DI, loaded for the field test.
    out = run("\tles\tbx,dword ptr [bp+6]\n\tcmp\tbyte ptr es:[bx+271],0\n\tpush\tword ptr [bp+8]\n"
              "\tpush\tword ptr [bp+6]\n\tcall\tfar ptr G\n\tret\t4", "void far pascal F(Byte far *Self);\n")
    assert out[2:4] == ["push es", "push di"]


def test_far_global_plus_offset_pushed_through_les() -> None:
    # LADEN TLoaderLoadButton.Activate passes @TLadenForm(LoadGameFormPtr).MapList.
    out = run("\tmov\tax,word ptr DGROUP:G\n\tadd\tax,384\n\tpush\tword ptr DGROUP:G+2\n\tpush\tax\n"
              "\tcall\tfar ptr H\n\tret\t4", "extern Byte far * near pascal G;\nvoid far pascal F(void);\n")
    assert out[:4] == ["les di,dword ptr DGROUP:G", "db 81h,0C7h,128,1", "push es", "push di"]


def test_frame_comment_builds_enter_for_frameless_proc() -> None:
    # SCHIRM IslandInfoButtonHook: an empty body with an unused LongInt local is `enter 4, 0; leave`.
    out = run("\tpush\tbp\n\tmov\tbp,sp\n\tpop\tbp\n\tret\t4", "/* FRAME 4 */\nvoid far pascal F(void far *W) { }\n")
    assert out == ["enter 4,0", "leave", "ret 4"]


def test_boolean_compare_sets_al_then_increments() -> None:
    # UIBASE TBitmapList.CanScrollBackward: `B := FirstVisibleIndex > 1`.
    out = run("\tcmp\tword ptr [bp+6],1\n\tjle\tshort @1@1\n\tmov\tax,1\n\tjmp\tshort @1@2\n@1@1:\n\txor\tax,ax\n"
              "@1@2:\n\tmov\tbyte ptr [bp-1],al\n\tmov\tal,byte ptr [bp-1]\n\tret\t2", BYTE)
    assert out[1:4] == ["mov al,0", "jle @1@2", "inc ax"]


def test_pointer_load_sinks_below_arithmetic() -> None:
    # UEMAP2 ProjectOverviewPixelY: `(CellX + CellY) - Window.MapScrollPixelY` loads Window last.
    out = run("\tles\tbx,dword ptr [bp+6]\n\tmov\tax,word ptr [bp+12]\n\tadd\tax,word ptr [bp+10]\n"
              "\tsub\tax,word ptr es:[bx+434]\n\tret\t8", WORD)
    assert out[:3] == ["mov ax,word ptr [bp+12]", "add ax,word ptr [bp+10]", "les di,dword ptr [bp+6]"]


def test_embedded_object_address_advances_held_di() -> None:
    # SCHIRM CloseBildMouseDown passes @Self.MainCloseButton (Self+753) and calls its virtual method.
    body = ("\tles\tbx,dword ptr [bp+6]\n\tpush\tword ptr es:[bx+418]\n\tpush\tword ptr es:[bx+416]\n"
            "\tmov\tax,word ptr [bp+6]\n\tadd\tax,753\n\tpush\tword ptr [bp+8]\n\tpush\tax\n"
            "\tmov\tbx,word ptr es:[bx+762]\n\tcall\tdword ptr [bx+28]\n\tret\t4")
    out = run(body, "void far pascal F(Byte far *Self);\n")
    assert out[3:7] == ["db 81h,0C7h,241,2", "push es", "push di", "mov di,word ptr es:[di+9]"]


def test_procedure_value_pushed_through_di_and_ax() -> None:
    # UEMAP2 DrawOverviewOwnershipRelief passes GetOwnershipReliefAtlasX as a procedure value.
    out = run("\tpush\tseg G\n\tpush\toffset G\n\tcall\tfar ptr H\n\tret\t4", VOID)
    assert out[:4] == ["mov di,offset G", "mov ax,seg G", "push ax", "push di"]


def test_second_pointer_loaded_then_held_pointer_reloaded() -> None:
    # UIBASE TBitmapControl.Disable: `RestoreBackground(C, Back)` on Self while ES:DI holds Self.
    body = ("\tles\tbx,dword ptr [bp+6]\n\tcmp\tbyte ptr es:[bx+8],0\n\tpush\tword ptr [bp+12]\n\tpush\tword ptr [bp+10]\n"
            "\tpush\tword ptr [bp+8]\n\tpush\tword ptr [bp+6]\n\tles\tbx,dword ptr [bp+6]\n\tmov\tbx,word ptr es:[bx+9]\n"
            "\tcall\tdword ptr [bx+24]\n\tret\t8")
    out = run(body, "void far pascal F(void far *Back, Byte far *Self);\n")
    assert out[2:9] == ["les di,dword ptr [bp+10]", "push es", "push di", "les di,dword ptr [bp+6]", "push es",
                        "push di", "mov di,word ptr es:[di+9]"]


def test_push_keeps_register_value_known() -> None:
    # UIBASE SelectBitmapToggle: pushing ES:DI does not change it, so the next `les` of Self is dropped.
    body = ("\tpush\tword ptr [bp+8]\n\tpush\tword ptr [bp+6]\n\tles\tbx,dword ptr [bp+6]\n\tmov\tbx,word ptr es:[bx+9]\n"
            "\tcall\tdword ptr [bx+8]\n\tret\t4")
    out = run(body, "void far pascal F(Byte far *Self);\n")
    assert out.count("les di,dword ptr [bp+6]") == 1


def test_returned_far_pointer_forwarded_through_es_di() -> None:
    # GELDMENU GetFinanceItemImageDC: `TImage(SelectFinanceItemImage(...)).Canvas.Handle`.
    out = run("\tcall\tfar ptr G\n\tpush\tdx\n\tpush\tax\n\tcall\tfar ptr H\n\tret\t4",
              "extern void far * far pascal G(void);\nvoid far pascal F(void);\n")
    assert out[1:5] == ["db 89h,0C7h", "mov es,dx", "push es", "push di"]


def test_with_temporary_filled_from_es_di() -> None:
    # KOMPASS TCompassSouthToggle.Activate: `with TKompassform(CompassFormPtr) do` and `@ModeButtons[1]`.
    body = ("\tmov\tax,word ptr DGROUP:G\n\tmov\tdx,word ptr DGROUP:G+2\n\tmov\tword ptr [bp-4],ax\n"
            "\tmov\tword ptr [bp-2],dx\n\tles\tbx,dword ptr [bp-4]\n\tpush\tword ptr es:[bx+382]\n"
            "\tpush\tword ptr es:[bx+380]\n\tmov\tax,word ptr [bp-4]\n\tadd\tax,700\n\tpush\tword ptr [bp-2]\n"
            "\tpush\tax\n\tcall\tfar ptr H\n\tles\tbx,dword ptr [bp-4]\n\tpush\tword ptr es:[bx+382]\n\tcall\tfar ptr H\n\tret\t4")
    out = run(body, "extern Byte far * near pascal G;\nvoid far pascal F(void);\n")
    assert out[:8] == ["les di,dword ptr DGROUP:G", "mov word ptr [bp-4],di", "mov word ptr [bp-2],es",
                       "push word ptr es:[di+382]", "push word ptr es:[di+380]", "db 81h,0C7h,188,2", "push es",
                       "push di"]


def test_with_field_temporary_and_local_pointer_push() -> None:
    # DATMENU TFileListUpButton.Activate: `with TDateimenue(...).FileListState do` and passing it on.
    body = ("\tmov\tax,word ptr DGROUP:G+2\n\tmov\tdx,word ptr DGROUP:G\n\tadd\tdx,659\n\tmov\tword ptr [bp-2],ax\n"
            "\tmov\tword ptr [bp-4],dx\n\tpush\tword ptr [bp-2]\n\tpush\tword ptr [bp-4]\n\tcall\tfar ptr H\n"
            "\tpush\tword ptr [bp-2]\n\tpush\tword ptr [bp-4]\n\tles\tbx,dword ptr [bp-4]\n"
            "\tmov\tbx,word ptr es:[bx+9]\n\tcall\tdword ptr [bx+20]\n\tret\t4")
    out = run(body, "extern Byte far * near pascal G;\nvoid far pascal F(void);\n")
    assert out[:6] == ["les di,dword ptr DGROUP:G", "add di,659", "mov word ptr [bp-4],di", "mov word ptr [bp-2],es",
                       "push es", "push di"]
    assert out[7:10] == ["les di,dword ptr [bp-4]", "push es", "push di"]


def test_string_param_call_becomes_delphi_copy_prologue() -> None:
    body = ("\tlea\tax,word ptr [bp-256]\n\tpush\tax\n\tles\tdi,dword ptr [bp+6]\n\tpush\tes\n\tpush\tdi\n"
            "\tcall\tfar ptr STRPARAM\n\tret\t")
    out = run(body, VOID)
    assert out[:6] == ["mov bx,ss", "mov es,bx", "mov bx,ds", "cld", "lea di,word ptr [bp-256]", "lds si,dword ptr [bp+6]"]
    assert "call far ptr STRPARAM" not in out
    assert run(body.replace("STRPARAM", "G"), VOID)[5] == "call far ptr G"


def test_merged_call_tail_before_epilogue_copied_back() -> None:
    body = ("\tcmp\tax,1\n\tjne\tshort @1@2\n\tpush\t11\n\tjmp\tshort @1@3\n@1@2:\n\tpush\t10\n@1@3:\n"
            "\tpush\t4\n\tcall\tfar ptr G\n\tleave\t\n\tret\t")
    out = run(body, VOID)
    assert out[3:6] == ["push 4", "call far ptr G", "jmp @uncross@0"]
    assert out[-3:] == ["@uncross@0:", "leave", "ret"]


def test_indexed_difference_loads_subtrahend_into_dx() -> None:
    index = "\tmov\tal,byte ptr [bp+14]\n\tcbw\t\n\tmov\tdi,ax\n\tshl\tdi,3\n"
    body = (index + "\tmov\tax,word ptr DGROUP:T+4[di]\n\tpush\tax\n" + index + "\tpop\tax\n"
            "\tsub\tax,word ptr DGROUP:T[di]\n\tpush\tax\n\tcall\tfar ptr G\n\tret\t")
    out = run(body, VOID)
    assert out[4] == "mov dx,word ptr DGROUP:T[di]"
    assert out[9:11] == ["mov ax,word ptr DGROUP:T+4[di]", "sub ax,dx"]


def test_add_two_becomes_double_increment_unless_flags_read() -> None:
    assert run("\tadd\tax,2\n\tpush\tax\n\tret\t", VOID)[:2] == ["inc ax", "inc ax"]
    assert run("\tadd\tax,2\n\tjc\tshort @1@1\n@1@1:\n\tret\t", VOID)[0] == "add ax,2"


def test_index_scaled_in_register_when_next_index_is_sign_extended() -> None:
    body = ("\tshl\tax,3\n\tmov\tbx,ax\n\tpush\tword ptr DGROUP:T[bx]\n\tmov\tal,byte ptr [bp+4]\n\tcbw\t\n"
            "\tmov\tbx,ax\n\tpush\tword ptr DGROUP:T[bx]\n\tcall\tfar ptr G\n\tret\t")
    assert run(body, VOID)[:2] == ["mov di,ax", "shl di,3"]
    assert run(body.replace("\tcbw\t\n", "\tcwd\t\n"), VOID)[:2] == ["shl ax,3", "mov di,ax"]


def test_far_pointer_array_element_pushed_through_les() -> None:
    body = "\tpush\tword ptr DGROUP:A[di+2]\n\tpush\tword ptr DGROUP:A[di]\n\tcall\tfar ptr G\n\tret\t"
    assert run(body, "extern void far * near pascal A[];\n" + VOID)[:3] == ["les di,dword ptr DGROUP:A[di]", "push es", "push di"]
    assert run(body, "extern long near pascal A[];\n" + VOID)[0] == "push word ptr DGROUP:A[di+2]"


def test_byte_stored_through_recomputed_index_held_in_dl() -> None:
    body = ("\tmov\tal,byte ptr es:[di+42]\n\tpush\tax\n\tmov\tal,byte ptr [bp-1]\n\tcbw\t\n\tmov\tdi,ax\n\tpop\tax\n"
            "\tmov\tbyte ptr DGROUP:S[di],al\n\tret\t")
    assert run(body, VOID)[:5] == ["mov dl,byte ptr es:[di+42]", "mov al,byte ptr [bp-1]", "cbw", "mov di,ax",
                                   "mov byte ptr DGROUP:S[di],dl"]


def test_negative_add_and_halving_take_delphi_forms() -> None:
    body = "\tadd\tax,-12\n\tcwd\t\n\tsub\tax,dx\n\tsar\tax,1\n\tpush\tax\n\tcall\tfar ptr G\n\tret\t"
    assert run(body, VOID)[:4] == ["sub ax,12", "cwd", "mov cx,2", "idiv cx"]
    assert run(body.replace("\tpush\tax\n", "\tpush\tax\n\tpush\tcx\n"), VOID)[2:4] == ["sub ax,dx", "sar ax,1"]


def test_pointer_reload_dropped_across_divide() -> None:
    body = ("\tles\tdi,dword ptr [bp+6]\n\tmov\tax,word ptr es:[di+6]\n\tcwd\t\n\tidiv\tcx\n"
            "\tles\tdi,dword ptr [bp+6]\n\tadd\tax,word ptr es:[di]\n\tret\t")
    assert run(body, VOID).count("les di,dword ptr [bp+6]") == 1


def test_long_zero_store_goes_through_ax_only_when_ax_dead() -> None:
    body = "\tmov\tword ptr es:[bx+75],0\n\tmov\tword ptr es:[bx+73],0\n\tret\t"
    assert run(body, VOID)[:3] == ["xor ax,ax", "mov word ptr es:[di+73],ax", "mov word ptr es:[di+75],ax"]
    assert "xor ax,ax" not in run(body.replace("\tret\t", "\tpush\tax\n\tret\t"), VOID)


def test_far_table_entry_with_bias_indexed_in_di() -> None:
    body = ("\tmov\tdx,word ptr DGROUP:T\n\tadd\tdx,ax\n\tsub\tdx,256\n\tpush\tword ptr DGROUP:T+2\n\tpush\tdx\n"
            "\tcall\tfar ptr G\n\tret\t")
    assert run(body, "extern Byte far * near pascal T;\n" + VOID)[:5] == [
        "les di,dword ptr DGROUP:T", "add di,ax", "db 81h,0C7h,0,255", "push es", "push di"]
    assert run(body, "extern long near pascal T;\n" + VOID)[0] == "mov dx,word ptr DGROUP:T"


def test_zero_pair_before_call_is_nil_only_for_a_pointer_parameter() -> None:
    body = "\tpush\t0\n\tpush\t0\n\tcall\tfar ptr G\n\tret\t"
    assert run(body, "void far pascal G(void far *P);\n" + VOID)[:3] == ["xor ax,ax", "push ax", "push ax"]
    assert run(body, "void far pascal G(long V);\n" + VOID)[:2] == ["push 0", "push 0"]


def test_with_target_computed_once_across_pushes() -> None:
    addr = "\tmov\tax,word ptr DGROUP:I\n\tshl\tax,2\n\tles\tdi,dword ptr DGROUP:T\n\tadd\tdi,ax\n\tles\tdi,dword ptr es:[di]\n"
    body = addr + "\tpush\tword ptr es:[di+3]\n" + addr + "\tpush\tword ptr es:[di+5]\n\tcall\tfar ptr G\n\tret\t"
    out = run(body, VOID)
    assert out.count("les di,dword ptr es:[di]") == 1 and out[5:7] == ["push word ptr es:[di+3]", "push word ptr es:[di+5]"]
    split = body.replace("\tpush\tword ptr es:[di+3]\n", "\tpush\tword ptr es:[di+3]\n\tinc\tword ptr DGROUP:I\n")
    assert run(split, VOID).count("les di,dword ptr es:[di]") == 2


def test_byte_loads_from_adjacent_slots_keep_their_order() -> None:
    body = "\tmov\tdl,byte ptr [bp+8]\n\tmov\tal,byte ptr [bp+6]\n\tmov\tah,0\n\tmov\tbyte ptr DGROUP:T,dl\n\tret\t"
    assert run(body, VOID)[:2] == ["mov dl,byte ptr [bp+8]", "mov al,byte ptr [bp+6]"]


def test_string_function_returns_without_its_result_pointer() -> None:
    src = "/* STRING RESULT */\nvoid far pascal F(Byte far *Result, Byte far *Arg);\n"
    assert run("\tret\t8", src)[-1] == "ret 4"
    assert run("\tret\t8", "void far pascal F(Byte far *Result, Byte far *Arg);\n")[-1] == "ret 8"


def test_string_result_left_on_stack_is_passed_on() -> None:
    body = ("\tcall\tfar ptr S\n\tlea\tdi,word ptr [bp-256]\n\tpush\tss\n\tpush\tdi\n\tpush\t255\n"
            "\tcall\tfar ptr G\n\tret\t")
    src = "/* STRING RESULT */ extern void far pascal S(Byte far *Result, long V);\n" + VOID
    assert run(body, src)[:3] == ["call far ptr S", "push 255", "call far ptr G"]
    assert run(body, "extern void far pascal S(Byte far *Result, long V);\n" + VOID)[1] == "lea di,word ptr [bp-256]"


def test_word_widened_to_long_argument_through_dx_ax() -> None:
    body = "\tpush\t0\n\tpush\tword ptr es:[di+6]\n\tcall\tfar ptr G\n\tret\t"
    assert run(body, "void far pascal G(long V);\n" + VOID)[:4] == [
        "mov ax,word ptr es:[di+6]", "xor dx,dx", "push dx", "push ax"]
    assert run(body, "void far pascal G(Word A, Word B);\n" + VOID)[0] == "push 0"


def test_uncrossed_tail_label_dropped_so_far_global_add_matches() -> None:
    body = ("\tcmp\tal,6\n\tjne\tshort @1@2\n\tmov\tax,word ptr DGROUP:G\n\tadd\tax,768\n\tjmp\tshort @1@3\n"
            "@1@2:\n\tmov\tax,word ptr DGROUP:G\n\tadd\tax,1024\n@1@3:\n\tpush\tword ptr DGROUP:G+2\n\tpush\tax\n"
            "\tcall\tfar ptr H\n@1@4:\n\tpop\tbp\n\tret\t")
    out = run(body, "extern Byte far * near pascal G;\nvoid far pascal H(Byte far *P);\n")
    assert "@1@3:" not in out
    assert out.count("les di,dword ptr DGROUP:G") == 2


def test_load_through_reloaded_pointer_kept() -> None:
    body = ("\tles\tbx,dword ptr [bp+8]\n\tmov\tax,word ptr es:[bx]\n\tmov\tword ptr [bp-2],ax\n"
            "\tles\tbx,dword ptr [bp+4]\n\tmov\tax,word ptr es:[bx]\n\tpush\tax\n\tret\t")
    assert run(body, VOID).count("mov ax,word ptr es:[di]") == 2


def test_long_copy_through_pointer_holds_low_word_in_ax() -> None:
    body = ("\tles\tbx,dword ptr [bp+4]\n\tmov\tdx,word ptr es:[bx]\n\tmov\tax,word ptr es:[bx+2]\n"
            "\tles\tbx,dword ptr [bp+8]\n\tmov\tword ptr es:[bx],dx\n\tmov\tword ptr es:[bx+2],ax\n\tret\t")
    out = run(body, VOID)
    assert out[1:3] == ["mov ax,word ptr es:[di]", "mov dx,word ptr es:[di+2]"]
    assert out[4:6] == ["mov word ptr es:[di],ax", "mov word ptr es:[di+2],dx"]


def test_constant_divisor_moved_to_cx() -> None:
    body = "\tmov\tdi,32\n\tcwd\t\n\tidiv\tdi\n\tinc\tax\n\tret\t"
    assert run(body, VOID)[:3] == ["cwd", "mov cx,32", "idiv cx"]


def test_scaled_row_term_moves_before_imul_into_di() -> None:
    body = ("\tmov\tdi,word ptr [bp-12]\n\timul\tdi,di,244\n\tmov\tax,word ptr [bp-14]\n\tshl\tax,2\n"
            "\tadd\tdi,ax\n\tmov\tword ptr DGROUP:_G[di],dx\n\tret\t")
    assert run(body, WORD)[:4] == ["mov ax,word ptr [bp-14]", "shl ax,2", "imul di,word ptr [bp-12],244",
                                   "add di,ax"]


def test_three_operand_imul_does_not_keep_divisor_live() -> None:
    body = "\tmov\tdi,32\n\tcwd\t\n\tidiv\tdi\n\timul\tax,word ptr [bp+6],9\n\tmov\tdi,32\n\tret\t"
    assert run(body, VOID)[:3] == ["cwd", "mov cx,32", "idiv cx"]


def test_byte_argument_push_does_not_keep_ah_live() -> None:
    body = ("\tmov\tax,word ptr [bp+12]\n\tadd\tax,4\n\tpush\tword ptr [bp+14]\n\tpush\tax\n"
            "\tmov\tal,byte ptr [bp+10]\n\tpush\tax\n\tcall\tfar ptr G\n\tret\t")
    out = run(body, "Byte far pascal F(Byte far *Q, Byte I, Word far *P);\nByte far pascal G(Byte far *B, Byte I);\n")
    assert out[:4] == ["les di,dword ptr [bp+12]", "db 81h,0C7h,4,0", "push es", "push di"]


def test_pointer_advanced_by_db_add_is_not_reused() -> None:
    body = ("\tles\tdi,dword ptr [bp+6]\n\tcmp\tbyte ptr es:[di+531],0\n\tmov\tax,word ptr [bp+6]\n\tadd\tax,388\n"
            "\tpush\tword ptr [bp+8]\n\tpush\tax\n\tpush\t7\n\tmov\tax,word ptr [bp+6]\n\tadd\tax,518\n"
            "\tpush\tword ptr [bp+8]\n\tpush\tax\n\tcall\tfar ptr G\n\tret\t")
    out = run(body, "void far pascal F(Byte far *W);\nvoid far pascal G(Byte far *A, Byte S, Byte far *B);\n")
    assert out[5:8] == ["push 7", "les di,dword ptr [bp+6]", "db 81h,0C7h,6,2"]


def test_with_temporary_copied_through_es_di() -> None:
    body = ("\tmov\tax,word ptr [bp-4]\n\tmov\tdx,word ptr [bp-2]\n\tmov\tword ptr [bp-8],ax\n\tmov\tword ptr [bp-6],dx\n"
            "\tles\tdi,dword ptr [bp-8]\n\tmov\tax,word ptr [bp+6]\n\tmov\tdx,word ptr [bp+8]\n"
            "\tmov\tword ptr es:[di],ax\n\tmov\tword ptr es:[di+2],dx\n\tret\t")
    assert run(body, VOID)[:3] == ["les di,dword ptr [bp-4]", "mov word ptr [bp-8],di", "mov word ptr [bp-6],es"]


def test_shared_tail_with_several_calls_kept_as_join() -> None:
    body = ("\tcmp\tax,1\n\tjne\tshort @1@2\n\tpush\t11\n\tjmp\tshort @1@3\n@1@2:\n\tpush\t10\n@1@3:\n"
            "\tcall\tfar ptr G\n\tpush\t4\n\tcall\tfar ptr G\n\tleave\t\n\tret\t")
    out = run(body, VOID)
    assert out.count("call far ptr G") == 2


def test_nested_if_exit_goes_through_outer_arm_jump() -> None:
    body = ("\tcmp\tax,1\n\tje\tshort @1@9\n\tcmp\tbx,2\n\tjne\tshort @1@5\n\tmov\tcx,54\n\tjmp\tshort @1@10\n"
            "@1@5:\n\tmov\tcx,48\n\tjmp\tshort @1@10\n@1@9:\n\tmov\tcx,48\n@1@10:\n\tret\t")
    out = run(body, VOID)
    assert out[5] == "jmp @unthread@0"
    assert out[7:9] == ["mov cx,48", "@unthread@0:"]


def test_byte_store_beside_word_store_not_reordered() -> None:
    body = "\tles\tbx,dword ptr [bp-4]\n\tmov\tword ptr es:[bx+41],ax\n\tmov\tbyte ptr es:[bx+39],1\n\tret\t"
    assert run(body, VOID)[1:3] == ["mov word ptr es:[di+41],ax", "mov byte ptr es:[di+39],1"]


def test_with_temporary_from_indexed_global() -> None:
    body = ("\tmov\tbx,word ptr DGROUP:G\n\tmov\tdx,word ptr DGROUP:G+2\n\tadd\tbx,ax\n\tmov\tword ptr [bp-4],bx\n"
            "\tmov\tword ptr [bp-2],dx\n\tles\tbx,dword ptr [bp-4]\n\tmov\tbyte ptr es:[bx+39],1\n\tret\t")
    out = run(body, "extern Byte far * near pascal G;\nvoid far pascal F(void);\n")
    assert out[:4] == ["les di,dword ptr DGROUP:G", "add di,ax", "mov word ptr [bp-4],di", "mov word ptr [bp-2],es"]


def test_boolean_join_keeps_es_di() -> None:
    body = ("\tles\tbx,dword ptr [bp+6]\n\tcmp\tbyte ptr es:[bx+271],0\n\tmov\tal,0\n\tjne\tshort @1@2\n\tinc\tax\n@1@2:\n"
            "\tles\tbx,dword ptr [bp+6]\n\tmov\tbyte ptr es:[bx+271],al\n\tpush\tword ptr [bp+8]\n\tpush\tword ptr [bp+6]\n"
            "\tmov\tbx,word ptr es:[bx+9]\n\tcall\tdword ptr [bx+28]\n\tret\t")
    out = run(body, "void far pascal F(Byte far *T);\n")
    assert out.count("les di,dword ptr [bp+6]") == 1
    assert out[7:9] == ["push es", "push di"]


def test_statement_join_not_uncrossed() -> None:
    body = ("\tcmp\tax,1\n\tjne\tshort @1@2\n\tcall\tfar ptr G\n\tjmp\tshort @1@3\n@1@2:\n\tcall\tfar ptr H\n@1@3:\n"
            "   ;\t\n   ;\t    *Key = 255;\n   ;\t\n\tmov\tword ptr [bp-2],255\n@1@4:\n\tleave\t\n\tret\t")
    out = run(body, VOID)
    assert out.count("mov word ptr [bp-2],255") == 1


def test_saved_long_loaded_before_les_chain() -> None:
    body = ("\tles\tbx,dword ptr DGROUP:B\n\tles\tbx,dword ptr es:[bx+388]\n\tmov\tax,word ptr [bp-4]\n"
            "\tmov\tdx,word ptr [bp-2]\n\tmov\tword ptr es:[bx+12],ax\n\tmov\tword ptr es:[bx+14],dx\n\tret\t")
    out = run(body, VOID)
    assert out[:4] == ["mov ax,word ptr [bp-4]", "mov dx,word ptr [bp-2]", "les di,dword ptr DGROUP:B",
                       "les di,dword ptr es:[di+388]"]


def test_zeroing_xor_ends_register_lifetime() -> None:
    body = ("\tmov\tax,word ptr es:[bx+14]\n\tmov\tdx,word ptr es:[bx+12]\n\tmov\tword ptr [bp-2],ax\n"
            "\tmov\tword ptr [bp-4],dx\n\txor\tax,ax\n\txor\tdx,dx\n\tpush\tdx\n\tpush\tax\n\tcall\tfar ptr G\n\tret\t")
    assert run(body, VOID)[:4] == ["mov ax,word ptr es:[di+12]", "mov dx,word ptr es:[di+14]",
                                   "mov word ptr [bp-4],ax", "mov word ptr [bp-2],dx"]


def test_left_operand_loaded_before_les() -> None:
    body = ("\tles\tbx,dword ptr DGROUP:F\n\tmov\tax,word ptr DGROUP:W\n\tsub\tax,word ptr es:[bx+30]\n"
            "\tmov\tword ptr DGROUP:W,ax\n\tret\t")
    assert run(body, VOID)[:3] == ["mov ax,word ptr DGROUP:W", "les di,dword ptr DGROUP:F", "sub ax,word ptr es:[di+30]"]


def test_les_kept_across_three_operand_imul() -> None:
    body = ("\tles\tbx,dword ptr [bp+6]\n\tmov\tal,byte ptr es:[bx+531]\n\tcbw\t\n\timul\tax,ax,176\n"
            "\tles\tbx,dword ptr [bp+6]\n\tles\tbx,dword ptr es:[bx+526]\n\tadd\tbx,ax\n\tpush\tword ptr es:[bx+4]\n\tret\t")
    assert run(body, "void far pascal F(Byte far *W);\n").count("les di,dword ptr [bp+6]") == 1


def test_inner_conditional_exit_and_duplicate_jmp_unthreaded() -> None:
    body = ("\tcmp\tax,16\n\tjne\tshort @1@2\n\tcmp\tbyte ptr [bp+16],0\n\tjne\tshort @1@9\n\tcall\tfar ptr G\n"
            "\tjmp\tshort @1@9\n\tjmp\tshort @1@9\n@1@2:\n\tcall\tfar ptr H\n@1@9:\n\tret\t")
    out = run(body, VOID)
    assert out[3:7] == ["jne @unthread@0", "call far ptr G", "@unthread@0:", "jmp @1@9"]


def test_far_array_constant_index_loaded_with_les() -> None:
    body = ("\tpush\tword ptr DGROUP:A+2\n\tpush\tword ptr DGROUP:A\n\tcall\tfar ptr G\n"
            "\tpush\tword ptr DGROUP:A+6\n\tpush\tword ptr DGROUP:A+4\n\tcall\tfar ptr G\n\tret\t")
    out = run(body, "extern void far * near pascal A[9];\nvoid far pascal G(void far *P);\nvoid far pascal F(void);\n")
    assert out[0] == "les di,dword ptr DGROUP:A" and out[4] == "les di,dword ptr DGROUP:A+4"


def test_indexed_far_arg_loaded_with_les_only_when_dx_dead() -> None:
    body = ("\tles\tbx,dword ptr [bp+6]\n\tmov\tdx,word ptr es:[bx+642]\n\tadd\tdx,ax\n"
            "\tpush\tword ptr es:[bx+644]\n\tpush\tdx\n{tail}\tcall\tfar ptr G\n\tret\t4")
    out = run(body.format(tail=""), VOID)
    assert "les di,dword ptr es:[di+642]" in out and "add di,ax" in out
    live = run(body.format(tail="\tpush\tdx\n"), VOID)
    assert "add dx,ax" in live


def test_indexed_far_arg_with_constant_offset_in_ax() -> None:
    out = run("\tles\tbx,dword ptr [bp+6]\n\tmov\tax,word ptr es:[bx+497]\n\tadd\tax,2304\n"
              "\tpush\tword ptr es:[bx+499]\n\tpush\tax\n\tcall\tfar ptr G\n\tret\t4", VOID)
    assert "les di,dword ptr es:[di+497]" in out and "add di,2304" in out


def test_indexed_far_arg_with_two_indexes_computes_the_inner_one_first() -> None:
    body = ("\tmov\tal,byte ptr [bp-1]\n\tcbw\t\n\tshl\tax,9\n\tles\tbx,dword ptr [bp+6]\n"
            "\tmov\tdx,word ptr es:[bx+401]\n\tadd\tdx,ax\n\tmov\tal,byte ptr [bp-4]\n\tcbw\t\n\tshl\tax,8\n\tadd\tdx,ax\n"
            "\tpush\tword ptr es:[bx+403]\n\tpush\tdx\n{tail}\tcall\tfar ptr G\n\tret\t4")
    out = [" ".join(x.split()) for x in run(body.format(tail=""), VOID)]
    assert out[:13] == ["mov al,byte ptr [bp-4]", "cbw", "shl ax,8", "mov dx,ax", "mov al,byte ptr [bp-1]", "cbw", "shl ax,9",
                        "les di,dword ptr [bp+6]", "les di,dword ptr es:[di+401]", "add di,ax", "add di,dx", "push es", "push di"]
    assert "add dx,ax" in run(body.format(tail="\tpush\tdx\n"), VOID)


def test_constant_minus_long_loads_constant_in_ax() -> None:
    body = ("\tles\tbx,dword ptr [bp+6]\n\txor\tax,ax\n\tmov\tdx,100\n\tsub\tdx,word ptr es:[bx+44]\n"
            "\tsbb\tax,word ptr es:[bx+46]\n\tmov\tword ptr DGROUP:_G+2,ax\n\tmov\tword ptr DGROUP:_G,dx\n{tail}\tret\t4")
    out = run(body.format(tail=""), VOID)
    assert out[:3] == ["mov ax,100", "xor dx,dx", "les di,dword ptr [bp+6]"]
    assert "mov word ptr DGROUP:_G,ax" in out
    live = run(body.format(tail="\tmov\tbx,dx\n"), VOID)
    assert "mov dx,100" in live


def test_times_six_drops_si_save_only_when_si_is_scratch() -> None:
    body = ("\tpush\tsi\n\tmov\tax,word ptr DGROUP:_N\n\tshl\tax,1\n\tmov\tsi,ax\n\tshl\tax,1\n\tadd\tax,si\n"
            "\tmov\tbx,ax\n\tmov\tword ptr [bx],dx\n{tail}\tpop\tsi\n\tret")
    out = run(body.format(tail=""), VOID)
    assert "push si" not in out and "db 01h,0F0h" in out
    kept = run(body.format(tail="\tmov\tcx,si\n"), VOID)
    assert "push si" in kept and "add ax,si" in kept


def test_abs_uses_delphi_encoding() -> None:
    out = run("\tmov\tax,word ptr [bp+6]\n\tcwd\n\txor\tax,dx\n\tsub\tax,dx\n\tret\t2", WORD)
    assert out[1:4] == ["cwd", "db 31h,0D0h", "db 29h,0D0h"]


def test_unspilled_with_keeps_pointer_in_es_di() -> None:
    body = ("\tles\tdi,dword ptr DGROUP:_T\n\tadd\tdi,ax\n\tmov\tword ptr [bp-6],di\n\tmov\tword ptr [bp-4],es\n"
            "\tles\tdi,dword ptr [bp-6]\n\tmov\tax,word ptr es:[di]\n\tcmp\tax,1\n\tjg\tshort @1@9\n{mid}\tles\tdi,dword ptr [bp-6]\n"
            "\tmov\tax,word ptr es:[di+2]\n@1@9:\n\tret")
    out = run(body.format(mid=""), WORD)
    assert not any("[bp-6]" in x or "[bp-4]" in x for x in out), out
    kept = run(body.format(mid="\tcall\tfar ptr G\n"), WORD)
    assert "mov word ptr [bp-6],di" in kept


def test_empty_compare_arm_ends_chain_with_jne() -> None:
    out = run("\tcmp\tal,6\n\tje\tshort @1@5\n\tcmp\tal,9\n\tje\tshort @1@5\n\tjmp\t@1@3\n\tjmp\t@1@5\n@1@3:\n"
              "\tmov\tbyte ptr [bx],0\n@1@5:\n\tret", VOID)
    assert out[1].startswith("je short @emptyarm@") and out[3] == "jne short @1@3"
    assert out[4] == out[1].split()[-1] + ":" and out[5] == "jmp @1@5"


def test_far_pointer_local_passed_with_les_only_for_ref_args() -> None:
    out = run("\tpush\tword ptr [bp-258]\n\tpush\tword ptr [bp-260]\n\tpush\t255\n\tcall\tfar ptr G\n\tret",
              "/* REF ARGS */ extern void far pascal G(Byte far *P, Byte N);\nvoid far pascal F(void);\n")
    plain = run("\tpush\tword ptr [bp-258]\n\tpush\tword ptr [bp-260]\n\tpush\t255\n\tcall\tfar ptr G\n\tret",
                "extern void far pascal G(void far *P, Byte N);\nvoid far pascal F(void);\n")
    assert plain[0] == "push word ptr [bp-258]"  # a Pointer value goes as two words
    assert out[:3] == ["les di,dword ptr [bp-260]", "push es", "push di"]
    longs = run("\tpush\tword ptr [bp-258]\n\tpush\tword ptr [bp-260]\n\tcall\tfar ptr G\n\tret",
                "void far pascal G(long V);\nvoid far pascal F(void);\n")
    assert longs[0] == "push word ptr [bp-258]"


def test_global_value_loaded_before_frame_pointer_les() -> None:
    out = run("\tles\tbx,dword ptr [bp-4]\n\tmov\tax,word ptr DGROUP:_H\n\tmov\tdx,word ptr DGROUP:_H+2\n"
              "\tmov\tword ptr es:[bx+256],ax\n\tmov\tword ptr es:[bx+258],dx\n\tret", VOID)
    assert out[:3] == ["mov ax,word ptr DGROUP:_H", "mov dx,word ptr DGROUP:_H+2", "les di,dword ptr [bp-4]"]


def test_indexed_long_store_through_cx_bx() -> None:
    body = ("\tmov\tal,byte ptr [bp+4]\n\txor\tah,ah\n\tshl\tax,2\n\tles\tdi,dword ptr DGROUP:_P\n\tadd\tdi,ax\n"
            "\tmov\tax,word ptr [bp-6]\n\tmov\tdx,word ptr [bp-4]\n\tmov\tword ptr es:[di-8],ax\n"
            "\tmov\tword ptr es:[di-6],dx\n{tail}\tret\t2")
    out = run(body.format(tail=""), VOID)
    assert out[:2] == ["mov cx,word ptr [bp-6]", "mov bx,word ptr [bp-4]"] and "mov word ptr es:[di-8],cx" in out
    live = run(body.format(tail="\tpush\tdx\n"), VOID)
    assert live[0] == "mov al,byte ptr [bp+4]"


def test_near_element_arg_built_in_di() -> None:
    body = ("\timul\tax,word ptr DGROUP:_I,13\n\tadd\tax,offset DGROUP:_A\n\tpush\tds\n\tpush\tax\n{tail}"
            "\tcall\tfar ptr G\n\tret")
    out = run(body.format(tail=""), VOID)
    assert out[:4] == ["imul di,word ptr DGROUP:_I,13", "add di,offset DGROUP:_A", "push ds", "push di"]
    live = run(body.format(tail="\tpush\tax\n"), VOID)
    assert live[0].startswith("imul ax")


def test_indexed_far_arg_after_global_les() -> None:
    out = run("\tles\tbx,dword ptr DGROUP:_F\n\tmov\tax,word ptr es:[bx+392]\n\tadd\tax,459\n"
              "\tpush\tword ptr es:[bx+394]\n\tpush\tax\n\tcall\tfar ptr G\n\tret", VOID)
    assert "les di,dword ptr es:[di+392]" in out and "add di,459" in out


def test_local_embedded_address_reloads_es_di_for_a_later_use() -> None:
    body = ("\tles\tdi,dword ptr [bp-4]\n\tmov\tax,word ptr [bp-4]\n\tadd\tax,13408\n\tpush\tword ptr [bp-2]\n\tpush\tax\n"
            "\tpush\tword ptr es:[di+5]\n\tcall\tfar ptr G\n\tret\t")
    out = run(body, WITH_LOCAL)
    # The add consumes DI, so a later ES:DI use needs the local reloaded.
    assert out[:6] == ["les di,dword ptr [bp-4]", "db 81h,0C7h,96,52", "push es", "push di",
                       "les di,dword ptr [bp-4]", "push word ptr es:[di+5]"]


def test_di_unsaved_marker_drops_the_save_pair() -> None:
    body = "\tpush\tbp\n\tmov\tbp,sp\n\tpush\tdi\n\tmov\tdi,ax\n\tpop\tdi\n\tpop\tbp\n\tret\t6"
    assert run(body, "/* DI UNSAVED */\n" + VOID)[2:4] == ["mov di,ax", "pop bp"]
    assert run(body, VOID)[2] == "push di"


def test_merged_tail_to_epilogue_is_split_at_the_arm_store() -> None:
    body = ("\tenter\t4,0\n\tcmp\tbyte ptr [bp+6],0\n\tje\tshort @1@2\n\tmov\tax,1\n\tjmp\tshort @1@3\n@1@2:\n\tmov\tax,2\n"
            "@1@3:\n\tpush\tax\n\tcall\tfar ptr G\n\tmov\tword ptr [bp-4],ax\n\tpush\tword ptr [bp-4]\n\tcall\tfar ptr H\n"
            "\tleave\t\n\tret\t2")
    out = run(body, VOID)
    # Each arm keeps its own `x := G(...)`; the shared H call stays a join after the store.
    assert out[4:8] == ["push ax", "call far ptr G", "mov word ptr [bp-4],ax", "jmp @uncross@0"]
    assert out[-6:-2] == ["mov word ptr [bp-4],ax", "@uncross@0:", "push word ptr [bp-4]", "call far ptr H"]


def test_arm_calls_marker_cuts_shared_tail_after_each_arm_call() -> None:
    body = ("\tcmp\tax,1\n\tjne\tshort @1@2\n\tpush\t11\n\tjmp\tshort @1@3\n@1@2:\n\tpush\t10\n@1@3:\n"
            "\tcall\tfar ptr G\n\tpush\t4\n\tcall\tfar ptr G\n\tleave\t\n\tret\t")
    # Without the marker this is `G(c ? 11 : 10); G(4)` (see the join test above); with it each arm is `G(n)`.
    out = run(body, "/* ARM CALLS */\n" + VOID)
    assert out[:6] == ["cmp ax,1", "jne short @1@2", "push 11", "call far ptr G", "jmp @uncross@0", "@1@2:"]
    assert out.count("call far ptr G") == 3
    test = body.replace("\tpush\t4\n\tcall\tfar ptr G\n", "\tcmp\tbx,2\n\tjne\tshort @1@4\n\tpush\t4\n\tcall\tfar ptr G\n@1@4:\n")
    assert run(test, "/* ARM CALLS */\n" + VOID).count("call far ptr G") == 3


def test_adjacent_word_fields_from_register_and_constant_keep_their_order() -> None:
    body = "\txor\tax,ax\n\tles\tdi,dword ptr [bp+6]\n\tmov\tword ptr es:[di+415],ax\n\tmov\tword ptr es:[di+413],3\n\tret\t"
    out = run(body, VOID)
    assert out[2:4] == ["mov word ptr es:[di+415],ax", "mov word ptr es:[di+413],3"]


def test_arm_calls_cut_stops_at_the_arms_own_call_before_the_next_test() -> None:
    body = ("\tcmp\tax,1\n\tjne\tshort @1@2\n\tpush\t11\n\tjmp\tshort @1@3\n@1@2:\n\tpush\t10\n@1@3:\n"
            "\tcall\tfar ptr G\n\tcall\tfar ptr H\n\tcmp\tax,2\n\tjne\tshort @1@4\n\tpush\t4\n\tcall\tfar ptr G\n@1@4:\n\tret\t")
    out = run(body, "/* ARM CALLS */\n" + VOID)
    # H belongs to the next statement (`if H = 2`), so only G is copied into the first arm
    assert out[2:5] == ["push 11", "call far ptr G", "jmp @uncross@0"]
    assert out.count("call far ptr H") == 1


def test_pointer_local_is_not_reloaded_right_after_its_store() -> None:
    body = ("\tadd\tdi,ax\n\tmov\tword ptr [bp-6],di\n\tmov\tword ptr [bp-4],es\n\tles\tdi,dword ptr [bp-6]\n"
            "\tcmp\tbyte ptr es:[di+4],0\n\tret\t")
    assert run(body, VOID)[:4] == ["add di,ax", "mov word ptr [bp-6],di", "mov word ptr [bp-4],es", "cmp byte ptr es:[di+4],0"]


def test_local_filled_through_es_di_restores_the_pointer_a_later_use_needs() -> None:
    body = ("\tles\tdi,dword ptr [bp+6]\n\tmov\tax,word ptr es:[di+440]\n\tmov\tdx,word ptr es:[di+442]\n"
            "\tmov\tword ptr [bp-4],ax\n\tmov\tword ptr [bp-2],dx\n\tpush\tword ptr es:[di+382]\n\tcall\tfar ptr G\n\tret\t")
    out = run(body, WITH_LOCAL)
    # the fill overwrites ES:DI with the local, so the field read gets `les di, [bp+6]` back
    assert out[:6] == ["les di,dword ptr [bp+6]", "les di,dword ptr es:[di+440]", "mov word ptr [bp-4],di",
                       "mov word ptr [bp-2],es", "les di,dword ptr [bp+6]", "push word ptr es:[di+382]"]


def test_far_global_plus_index_formed_in_es_di() -> None:
    src = VOID + "extern Byte far * near pascal T;\n"
    pushed = "\tmov\tdx,word ptr DGROUP:T\n\tadd\tdx,ax\n\tpush\tword ptr DGROUP:T+2\n\tpush\tdx\n\tcall\tfar ptr G\n\tret\t"
    assert run(pushed, src)[:4] == ["les di,dword ptr DGROUP:T", "add di,ax", "push es", "push di"]
    stored = ("\tmov\tdi,word ptr DGROUP:T\n\tmov\tdx,word ptr DGROUP:T+2\n\tadd\tdi,ax\n"
              "\tmov\tword ptr [bp-4],di\n\tmov\tword ptr [bp-2],dx\n\tret\t")
    assert run(stored, src)[:4] == ["les di,dword ptr DGROUP:T", "add di,ax", "mov word ptr [bp-4],di", "mov word ptr [bp-2],es"]


def test_word_store_into_a_dword_frame_slot_forces_its_reload() -> None:
    body = ("\tles\tbx,dword ptr [bp-8]\n\tmov\tbyte ptr es:[bx+37],0\n\tmov\tword ptr [bp-8],dx\n"
            "\tles\tbx,dword ptr [bp-8]\n\tmov\tbyte ptr es:[bx+37],2\n\tret\t")
    out = run(body, VOID)
    assert sum(x.startswith("les ") and "[bp-8]" in x for x in out) == 2  # the slot changed between the loads


def test_unread_with_local_formed_in_es_di_and_not_stored() -> None:
    src = "extern Byte far * near pascal T;\n" + WITH_LOCAL
    body = ("\tmov\tdx,word ptr DGROUP:T\n\tmov\tax,word ptr DGROUP:T+2\n\tadd\tdx,43\n\tmov\tword ptr [bp-4],dx\n"
            "\tmov\tword ptr [bp-2],ax\n\tles\tdi,dword ptr [bp-4]\n\tmov\tbyte ptr es:[di+37],2\n\tret\t")
    assert run(body, src)[:3] == ["les di,dword ptr DGROUP:T", "db 81h,0C7h,43,0", "mov byte ptr es:[di+37],2"]


def test_wide_sub_marker_restores_the_32_bit_subtraction() -> None:
    body = ("\tpush\tax\n\tcall\tfar ptr L\n\tles\tdi,dword ptr [bp+6]\n\tmov\tdx,word ptr es:[di+411]\n"
            "\tsub\tdx,ax\n\tpush\tdx\n\tleave\t\n\tret\t")
    out = run(body, "/* WIDE SUB */\n" + VOID)
    assert out[2:9] == ["mov cx,ax", "mov bx,dx", "les di,dword ptr [bp+6]", "mov ax,word ptr es:[di+411]",
                        "cwd", "sub ax,cx", "db 1Bh,0D3h"]
    assert "sub dx,ax" in run(body, VOID)


def test_row_index_is_multiplied_straight_into_the_index_register() -> None:
    body = "\tmov\tal,byte ptr [bp+6]\n\tcbw\t\n\timul\tax,ax,20\n\tmov\tbx,ax\n\tpush\tword ptr DGROUP:T[bx+4]\n\tleave\t\n\tret\t2"
    out = run(body, VOID)
    assert "imul di,ax,20" in out and "mov di,ax" not in out


def test_string_result_argument_is_pushed_once_as_a_far_address() -> None:
    src = "/* STRING RESULT */ extern void far pascal S(Byte far *R, long V);\n" + VOID
    body = ("\tpush\t1\n\tpush\tss\n\tpush\tss\n\tlea\tax,word ptr [bp-260]\n\tpush\tax\n\tpush\t0\n\tpush\t5\n"
            "\tcall\tfar ptr S\n\tlea\tax,word ptr [bp-260]\n\tpush\tax\n\tcall\tfar ptr G\n\tleave\t\n\tret\t")
    assert run(body, src)[:8] == ["push 1", "lea di,word ptr [bp-260]", "push ss", "push di", "push 0", "push 5",
                                  "call far ptr S", "call far ptr G"]


def test_far_table_row_and_column_keep_delphis_register_roles() -> None:
    body = ("\tmov\tal,byte ptr DGROUP:C\n\tcbw\t\n\timul\tax,ax,67\n\timul\tdx,word ptr [bp-4],469\n"
            "\tmov\tbx,word ptr DGROUP:T\n\tadd\tbx,dx\n\tadd\tbx,ax\n\tadd\tbx,21\n\tpush\tword ptr DGROUP:T+2\n"
            "\tpush\tbx\n\tcall\tfar ptr G\n\tleave\t\n\tret\t")
    assert run(body, VOID)[2:10] == ["imul ax,ax,67", "mov dx,ax", "imul ax,word ptr [bp-4],469",
                                     "les di,dword ptr DGROUP:T", "add di,ax", "add di,dx", "db 81h,0C7h,21,0",
                                     "push es"]


def test_arm_calls_copies_a_tail_reached_by_a_backward_jump() -> None:
    body = ("\tcmp\tax,1\n\tjne\tshort @1@2\n\tpush\t1\n@1@1:\n\tcall\tfar ptr G\n\tpush\t8\n\tcall\tfar ptr H\n"
            "\tjmp\tshort @1@9\n@1@2:\n\tcmp\tax,5\n\tjne\tshort @1@9\n\tpush\t4\n\tjmp\tshort @1@1\n@1@9:\n\tleave\t\n\tret\t")
    out = run(body, "/* ARM CALLS */\n" + VOID)
    assert out.count("call far ptr G") == 2 and "jmp short @1@1" not in out
    assert run(body, VOID).count("call far ptr G") == 1


def test_arm_calls_marker_may_precede_the_frame_marker() -> None:
    body = ("\tcmp\tax,1\n\tjne\tshort @1@2\n\tpush\t1\n@1@1:\n\tcall\tfar ptr G\n\tpush\t8\n\tcall\tfar ptr H\n"
            "\tjmp\tshort @1@9\n@1@2:\n\tcmp\tax,5\n\tjne\tshort @1@9\n\tpush\t4\n\tjmp\tshort @1@1\n@1@9:\n\tleave\t\n\tret\t")
    assert run(body, "/* ARM CALLS */\n/* FRAME 2 */\n" + VOID).count("call far ptr G") == 2


def test_one_label_byte_switch_compares_al() -> None:
    body = ("\tles\tdi,dword ptr [bp+6]\n\tmov\tal,byte ptr es:[di+392]\n\tmov\tah,0\n\tor\tax,ax\n"
            "\tje\tshort @1\n\tjmp\t@2\n@1:\n\tpush\t1\n\tcall\tfar ptr G\n@2:\n\tleave\t\n\tret\t")
    out = run(body, VOID)
    assert out[1:4] == ["mov al,byte ptr es:[di+392]", "cmp al,0", "jne @2"]


def test_case_arm_keeps_es_di_from_its_compare() -> None:
    body = ("\tles\tdi,dword ptr [bp+6]\n\tmov\tal,byte ptr es:[di+392]\n\tcmp\tal,0\n"
            "\tje\tshort @1\n\tjmp\t@2\n@1:\n\tles\tdi,dword ptr [bp+6]\n\tpush\tes\n\tpush\tdi\n"
            "\tcall\tfar ptr G\n@2:\n\tleave\t\n\tret\t")
    out = run(body, VOID)
    assert out.count("les di,dword ptr [bp+6]") == 1


def test_if_body_after_a_memory_compare_still_reloads_es_di() -> None:
    body = ("\tles\tdi,dword ptr [bp+6]\n\tcmp\tbyte ptr es:[di+392],0\n"
            "\tje\tshort @1\n\tjmp\t@2\n@1:\n\tles\tdi,dword ptr [bp+6]\n\tpush\tes\n\tpush\tdi\n"
            "\tcall\tfar ptr G\n@2:\n\tleave\t\n\tret\t")
    assert run(body, VOID).count("les di,dword ptr [bp+6]") == 2


def test_chained_string_concatenation_keeps_one_temp_address() -> None:
    src = ("/* STRING RESULT */ extern void far pascal S(Byte far *R, long V);\n"
           "/* STRING RESULT */ extern void far pascal C(Byte far *R, Byte far *T);\n" + VOID)
    body = ("\tpush\t1\n\tpush\tss\n\tpush\tss\n\tlea\tax,word ptr [bp-256]\n\tpush\tax\n\tpush\t0\n\tpush\t5\n"
            "\tcall\tfar ptr S\n\tpush\tss\n\tlea\tax,word ptr [bp-256]\n\tpush\tax\n\tpush\tcs\n\tpush\t8\n"
            "\tcall\tfar ptr C\n\tlea\tax,word ptr [bp-256]\n\tpush\tax\n\tcall\tfar ptr G\n\tleave\t\n\tret\t")
    assert run(body, src)[:11] == ["push 1", "lea di,word ptr [bp-256]", "push ss", "push di", "push 0", "push 5",
                                   "call far ptr S", "push cs", "push 8", "call far ptr C", "call far ptr G"]


def test_bx_register_argument_is_not_renamed() -> None:
    body = ("\tmov\tbx,word ptr [bp+6]\n\tpush\tword ptr es:[bx+4]\n\tmov\tcx,20\n\txor\tbx,bx\n"
            "\tcall\tfar ptr D\n\tleave\t\n\tret\t2")
    out = run(body, VOID)
    assert out[:4] == ["mov di,word ptr [bp+6]", "push word ptr es:[di+4]", "mov cx,20", "xor bx,bx"]


def test_canonical_spells_out_what_ml_p_leave_implicit():
    from asmopt import canonical
    source = ("/* REF ARGS */ extern void Store(uint8_t *Source, uint16_t Count);\n"
              "extern void **NEAR FormPtr;\n"
              "extern uint8_t NEAR Flags[4];\n"
              "extern uint8_t FAR CDECL TForm1_VMT[];\n"
              "typedef void (*TProc)(void *Self);\n"
              "int8_t NEAR Opposite(uint8_t Direction)\n"
              "{ return Direction * 2; }  /* uint8_t *x stays */\n")
    out = canonical(source)
    assert "/* REF ARGS */ extern void far pascal Store(Byte far *Source, Word Count);" in out
    assert re.search(r"extern void far \* far \*\s*near pascal FormPtr;", out)
    assert "extern Byte near pascal Flags[4];" in out
    assert "extern Byte far cdecl TForm1_VMT[];" in out
    assert "typedef void (far pascal *TProc)(void far *Self);" in out
    assert "ShortInt near pascal Opposite(Byte Direction)" in out
    assert "/* uint8_t *x stays */" in out
    assert canonical(out) == out


def test_canonical_knows_struct_typedefs_and_tags():
    from asmopt import canonical
    source = ("typedef struct TMenu {\n    int Width;\n    void *Image;\n} TMenu;\n"
              "extern struct TMenu *NEAR MenuPtr;\n"
              "void Draw(TMenu *Menu);\n"
              "{ struct { int A; } L; L.A = L.A * 2; }\n")
    out = canonical(source)
    assert "void far pascal Draw(TMenu far *Menu);" in out
    assert re.search(r"extern struct TMenu far \*\s*near pascal MenuPtr;", out)
    assert "L.A * 2" in out  # a frame struct variable is not a type
    assert canonical(out) == out


def test_for_loop_rotated_to_delphi_layout() -> None:
    body = """
\tmov\tword ptr [bp-2],ax
@1@58:
\tpush\tword ptr [bp-2]
\tcall\tfar ptr G
\tcmp\tword ptr [bp-2],2
\tje\tshort @1@114
\tinc\tword ptr [bp-2]
\tjmp\tshort @1@58
@1@114:
\tret
"""
    assert run(body, VOID + "void far pascal G(Word);\n") == [
        "mov word ptr [bp-2],ax", "jmp @1@58", "@1@58r:", "inc word ptr [bp-2]", "@1@58:",
        "push word ptr [bp-2]", "call far ptr G", "cmp word ptr [bp-2],2", "jne short @1@58r", "@1@114:", "ret"]


def test_loop_not_rotated_when_step_writes_another_operand() -> None:
    body = """
@1@58:
\tcmp\tword ptr [bp-2],0
\tje\tshort @1@114
\tinc\tword ptr [bp-4]
\tjmp\tshort @1@58
@1@114:
\tret
"""
    assert "jne short @1@58r" not in run(body, VOID)


def test_nested_for_loops_both_rotated() -> None:
    body = """
@1@58:
\tmov\tword ptr [bp-4],0
@1@86:
\tpush\tword ptr [bp-4]
\tcall\tfar ptr G
\tcmp\tword ptr [bp-4],10
\tje\tshort @1@142
\tinc\tword ptr [bp-4]
\tjmp\tshort @1@86
@1@142:
\tcmp\tword ptr [bp-2],60
\tje\tshort @1@198
\tinc\tword ptr [bp-2]
\tjmp\tshort @1@58
@1@198:
\tret
"""
    out = run(body, VOID + "void far pascal G(Word);\n")
    assert "jne short @1@58r" in out and "jne short @1@86r" in out


def test_word_zero_store_goes_through_ax() -> None:
    assert run("\tmov\tword ptr [bp-2],0\n\tret\n", VOID) == ["xor ax,ax", "mov word ptr [bp-2],ax", "ret"]


def test_word_zero_store_kept_when_ax_live() -> None:
    assert "mov word ptr [bp-2],0" in run("\tmov\tword ptr [bp-2],0\n\tpush\tax\n\tret\n", VOID)


def test_map_column_index_loaded_into_dx_first() -> None:
    body = ("\tmov\tax,word ptr [bp+8]\n\timul\tax,ax,251\n\tles\tbx,dword ptr DGROUP:M\n\tadd\tbx,ax\n"
            "\tadd\tbx,word ptr [bp+6]\n\tmov\tal,byte ptr es:[bx]\n\tret\n")
    assert run(body, BYTE)[0] == "mov dx,word ptr [bp+6]"
    assert "add di,dx" in run(body, BYTE) or "add bx,dx" in run(body, BYTE)


def test_global_word_zero_goes_through_ax_but_long_halves_stay() -> None:
    assert run("\tmov\tword ptr DGROUP:G,0\n\tret\n", VOID)[:2] == ["xor ax,ax", "mov word ptr DGROUP:G,ax"]
    # Borland stores a LongInt constant high half first; 80000000h is one, a small count above a zero is two Words
    body = "\tmov\tword ptr DGROUP:G+2,{}\n\tmov\tword ptr DGROUP:G,0\n\tret\n"
    assert "xor ax,ax" not in run(body.format(-32768), VOID)
    assert run(body.format(3), VOID)[:3] == ["mov word ptr DGROUP:G+2,3", "xor ax,ax", "mov word ptr DGROUP:G,ax"]


def test_adjacent_zero_stores_to_two_words_each_go_through_ax() -> None:
    body = "\tmov\tword ptr DGROUP:A,0\n\tmov\tword ptr DGROUP:B,0\n\tret\n"
    assert run(body, VOID)[:4] == ["xor ax,ax", "mov word ptr DGROUP:A,ax", "xor ax,ax", "mov word ptr DGROUP:B,ax"]


def test_case_chain_loads_byte_once() -> None:
    body = """
\tcmp\tbyte ptr [bp+10],8
\tjne\tshort @1@86
\tpush\tword ptr [bp+6]
\tcall\tfar ptr G
\tjmp\tshort @1@200
@1@86:
\tcmp\tbyte ptr [bp+10],10
\tjne\tshort @1@200
\tpush\tword ptr [bp+6]
\tcall\tfar ptr G
@1@200:
\tret
"""
    out = run(body, VOID + "void far pascal G(Word);\n")
    assert out[:2] == ["mov al,byte ptr [bp+10]", "cmp al,8"] and "cmp al,10" in out


def test_single_compare_left_in_memory() -> None:
    body = "\tcmp\tbyte ptr [bp+10],8\n\tjne\tshort @1@86\n\tpush\tax\n@1@86:\n\tret\n"
    assert run(body, VOID)[0] == "cmp byte ptr [bp+10],8"


def test_for_entry_tests_start_in_ax() -> None:
    body = "\tmov\tword ptr [bp-4],47\n\tmov\tax,word ptr [bp-4]\n\tcmp\tax,word ptr [bp-6]\n\tjg\tshort @1@9\n@1@9:\n\tret\n"
    assert run(body, VOID)[:4] == ["mov ax,47", "cmp ax,word ptr [bp-6]", "jg short @1@9", "mov word ptr [bp-4],ax"]


def test_for_entry_leaves_long_branch() -> None:
    body = "\tmov\tword ptr [bp-4],47\n\tmov\tax,word ptr [bp-4]\n\tcmp\tax,word ptr [bp-6]\n\tjle\tshort @1@9\n\tjmp\t@1@20\n@1@9:\n\tret\n@1@20:\n\tret\n"
    assert run(body, VOID)[0] == "mov word ptr [bp-4],47"


def test_field_add_goes_through_ax() -> None:
    body = "\tles\tdi,dword ptr [bp+6]\n\tadd\tword ptr es:[di+4],2\n\tret\n"
    out = run(body, VOID)  # a later pass turns `add ax,2` into Delphi's `inc ax; inc ax`
    assert out[1] == "mov ax,word ptr es:[di+4]" and out[-2] == "mov word ptr es:[di+4],ax"


def test_switch_on_a_result_in_ax_and_arm_copies() -> None:
    body = ("\tcall\tfar ptr G\n\tmov\tbx,ax\n\tcmp\tbx,2\n\tja\tshort @1@9\n\tshl\tbx,1\n"
            "\tjmp\tword ptr cs:@1@C1[bx]\n@1@2:\n\tjmp\tshort @1@9\n@1@3:\n\tmov\tword ptr [bp-2],15\n"
            "\tjmp\tshort @1@10\n@1@9:\n\tmov\tword ptr [bp-2],0\n@1@10:\n\tmov\tax,word ptr [bp-2]\n\tret\n")
    out = run(body, VOID + "void far pascal G(void);\n")
    assert out[1:5] == ["cmp ax,2", "ja short @1@9", "mov bx,ax", "shl bx,1"]
    # case 0 had Borland's stub into the default; Delphi compiles its own copy of the arm
    at = out.index("@1@2:")
    assert out[at + 1:at + 4] == ["xor ax,ax", "mov word ptr [bp-2],ax", "jmp @1@10"]


def test_switch_leaves_an_inner_ifs_jump_to_its_arms_end() -> None:
    body = ("\tmov\tbx,word ptr DGROUP:M\n\tcmp\tbx,1\n\tja\tshort @1@9\n\tshl\tbx,1\n\tjmp\tword ptr cs:@1@C1[bx]\n"
            "@1@2:\n\tcmp\tax,3\n\tjne\tshort @1@3\n\tcall\tnear ptr A\n\tjmp\tshort @1@4\n@1@3:\n\tcall\tnear ptr B\n"
            "@1@4:\n\tjmp\tshort @1@9\n@1@5:\n\tcall\tnear ptr A\n@1@9:\n\tret\t\n@1@C1\tlabel\tword\n\tdw\t@1@2\n\tdw\t@1@5\n")
    out = run(body, VOID)
    assert out[out.index("call near ptr A") + 1] == "jmp @1@4"


def test_or_chain_keeps_memory_compares_before_an_else_if() -> None:
    body = ("\tcmp\tbyte ptr [bp+10],0\n\tje\tshort @1@2\n\tcmp\tbyte ptr [bp+10],1\n\tje\t@@3\n\tjmp\t@1@4\n@@3:\n@1@2:\n"
            "\tcall\tfar ptr G\n\tjmp\tshort @1@9\n@1@4:\n\tcmp\tbyte ptr [bp+10],2\n\tjne\tshort @1@9\n\tcall\tfar ptr G\n@1@9:\n\tret\t\n")
    out = run(body, VOID + "void far pascal G(void);\n")
    assert [x for x in out if x.startswith("cmp")] == [f"cmp byte ptr [bp+10],{n}" for n in (0, 1, 2)]


LONG_OPERATORS = "extern long far pascal LONG_SUM(long R, long L);\nextern long far pascal LONG_DIFFERENCE(long R, long L);\n" + VOID


def test_long_right_operand_in_memory_is_read_after_the_left() -> None:
    body = ("\tpush\tword ptr [bp-6]\n\tpush\tword ptr [bp-8]\n\tpush\tword ptr [bp-2]\n\tpush\tword ptr [bp-4]\n"
            "\tcall\tfar ptr LONG_SUM\n\tmov\tword ptr [bp-10],dx\n\tmov\tword ptr [bp-12],ax\n\tret\t\n")
    out = run(body, LONG_OPERATORS)
    assert out[:4] == ["mov ax,word ptr [bp-4]", "mov dx,word ptr [bp-2]", "add ax,word ptr [bp-8]", "adc dx,word ptr [bp-6]"]


def test_long_right_operand_behind_a_pointer_is_held_in_bx_cx() -> None:
    body = ("\tles\tbx,dword ptr [bp+6]\n\tpush\tword ptr es:[bx+2]\n\tpush\tword ptr es:[bx]\n\tpush\tword ptr [bp-2]\n"
            "\tpush\tword ptr [bp-4]\n\tcall\tfar ptr LONG_DIFFERENCE\n\tmov\tword ptr [bp-10],dx\n\tmov\tword ptr [bp-12],ax\n\tret\t\n")
    out = run(body, LONG_OPERATORS)
    assert not any("LONG_DIFFERENCE" in x for x in out)
    assert "sub ax,cx" in out and "db 1Bh,0D3h" in out  # sbb dx,bx in Delphi's encoding


def test_value_record_parameters_share_one_ds_save() -> None:
    def copy(local: int, arg: int) -> str:
        return (f"\tlea\tax,word ptr [bp-{local}]\n\tpush\tax\n\tpush\tword ptr [bp+{arg + 2}]\n\tpush\tword ptr [bp+{arg}]\n"
                "\tpush\t204\n\tcall\tfar ptr RECORDPARAM\n")
    out = run(copy(204, 10) + copy(408, 6) + "\tret\t8\n",
              "extern void far pascal RecordParam(void near *Copy, void far *Arg, Word Size);\n"
              "void far pascal F(void far *Left, void far *Right);\n")
    assert out[:-1] == ["mov bx,ss", "mov es,bx", "mov bx,ds", "cld",
                        "lea di,word ptr [bp-204]", "lds si,dword ptr [bp+10]", "mov cx,204", "rep movsb",
                        "lea di,word ptr [bp-408]", "lds si,dword ptr [bp+6]", "mov cx,204", "rep movsb", "mov ds,bx"]


def test_frame_long_array_sum_is_indexed_through_di() -> None:
    def address(base: int) -> str:
        return ("\tmov\tal,byte ptr [bp-1]\n\tmov\tah,0\n\tshl\tax,2\n"
                f"\tlea\tdx,word ptr [bp-{base}]\n\tadd\tax,dx\n\tmov\tbx,ax\n")
    pushes = "\tpush\tword ptr ss:[bx+2]\n\tpush\tword ptr ss:[bx]\n"
    body = (address(80) + pushes + address(40) + pushes + "\tcall\tfar ptr LONG_SUM\n"
            "\tmov\tbl,byte ptr [bp-1]\n\tmov\tbh,0\n\tshl\tbx,2\n\tlea\tcx,word ptr [bp-40]\n\tadd\tbx,cx\n"
            "\tmov\tword ptr ss:[bx+2],dx\n\tmov\tword ptr ss:[bx],ax\n\tret\t\n")
    index = ["mov al,byte ptr [bp-1]", "xor ah,ah", "mov di,ax", "shl di,2"]
    assert run(body, LONG_OPERATORS)[:-1] == [
        *index, "mov cx,word ptr [bp+di-80]", "mov bx,word ptr [bp+di-78]",
        *index, "mov ax,word ptr [bp+di-40]", "mov dx,word ptr [bp+di-38]",
        "add ax,cx", "adc dx,bx", "mov cx,ax", "mov bx,dx",
        *index, "mov word ptr [bp+di-40],cx", "mov word ptr [bp+di-38],bx"]


def test_virtual_call_on_an_object_embedded_in_a_parameter_keeps_es_di() -> None:
    body = ("\tles\tdi,dword ptr [bp+6]\n\tadd\tdi,444\n\tpush\tes\n\tpush\tdi\n\tles\tdi,dword ptr [bp+6]\n"
            "\tmov\tdi,word ptr es:[di+453]\n\tcall\tdword ptr [di+8]\n\tret\t\n")
    assert run(body, VOID)[4] == "mov di,word ptr es:[di+9]"
    other = body.replace("di+453", "di+460")  # not that object's VMT field
    assert "mov di,word ptr es:[di+460]" in run(other, VOID)


def test_pushed_remainder_moves_through_ax() -> None:
    out = run("\tcwd\t\n\tidiv\tword ptr [bp-4]\n\tpush\tdx\n\tcall\tfar ptr G\n\tret\t\n", VOID + "void far pascal G(Word);\n")
    assert out[2:4] == ["xchg dx,ax", "push ax"]


def test_byte_table_row_is_moved_to_the_index_register_before_the_column() -> None:
    body = ("\tmov\tal,byte ptr [bp-1]\n\tcbw\t\n\tmov\tdx,ax\n\tmov\tal,byte ptr [bp-2]\n\tcbw\t\n\tshl\tax,2\n\tadd\tax,dx\n"
            "\tmov\tbx,ax\n\tmov\tal,byte ptr DGROUP:T[bx]\n\tmov\tbyte ptr [bp-3],al\n\tret\t\n")
    out = run(body, VOID)
    at = out.index("add di,dx")
    assert out[at - 2:at] == ["mov di,ax", "shl di,2"]


def test_dead_follows_a_long_routine_and_both_branches() -> None:
    sys.path.insert(0, str(SCRIPT.parent))
    import asmopt
    asmopt.RESULT = set()
    filler = ["\tmov\tword ptr [bp-2],cx"] * 500
    tail = ["\tmov\tbx,ax", "\tret\t"]
    assert asmopt.dead(["\tjne\tshort @1@2", *filler, "@1@2:", "\tmov\tax,1", *tail], 0, {"ax"})
    assert not asmopt.dead(["\tjne\tshort @1@2", "\tmov\tax,1", *filler, "@1@2:", *tail], 0, {"ax"})


def test_several_jump_tables_keep_the_source_order() -> None:
    sys.path.insert(0, str(SCRIPT.parent))
    import asmopt
    lines = ["F\tproc\tfar", *(f"\tjmp\tword ptr cs:@1@C{n}[bx]" for n in (1, 2, 3)), "F\tendp"]
    for n in (3, 2, 1):  # as Borland lists them
        lines += [f"@1@C{n}\tlabel\tword", f"\tdw\t@1@{n}"]
    out = asmopt.table_first(lines)
    assert out[:7] == ["@1@C1\tlabel\tword", "\tdw\t@1@1", "@1@C2\tlabel\tword", "\tdw\t@1@2", "@1@C3\tlabel\tword", "\tdw\t@1@3", "F\tproc\tfar"]


def test_a_nested_jump_table_comes_before_the_outer_one() -> None:
    sys.path.insert(0, str(SCRIPT.parent))
    import asmopt
    lines = ["F\tproc\tfar", "\tja\t@1@9", "\tjmp\tword ptr cs:@1@C1[bx]", "\tja\t@1@8", "\tjmp\tword ptr cs:@1@C2[bx]", "@1@8:",
             "@1@9:", "\tja\t@1@10", "\tjmp\tword ptr cs:@1@C3[bx]", "@1@10:", "F\tendp"]
    for n in (3, 2, 1):
        lines += [f"@1@C{n}\tlabel\tword", f"\tdw\t@1@{n}"]
    assert [x for x in asmopt.table_first(lines) if x.endswith("\tword")] == [f"@1@C{n}\tlabel\tword" for n in (2, 1, 3)]


def test_for_loop_without_optimization_rotates_like_delphi() -> None:
    # -O- writes the exit as `jne K; jmp O; K:`
    out = run("\tenter\t2,0\n\tmov\tword ptr [bp-2],3\n@1@58:\n\tcall\tfar ptr G\n\tcmp\tword ptr [bp-2],6\n"
              "\tjne\tshort @1@114\n\tjmp\tshort @1@142\n@1@114:\n\tinc\tword ptr [bp-2]\n\tjmp\tshort @1@58\n@1@142:\n"
              "\tleave\t\n\tret\t", VOID)
    step = out.index("inc word ptr [bp-2]")
    assert out[step - 2].startswith("jmp ") and out[step + 2] == "call far ptr G"
    assert out[step + 3] == "cmp word ptr [bp-2],6" and out[step + 4].startswith("jne ")


def test_bounded_for_loop_entered_by_a_jump_over_the_exit_rotates_too() -> None:
    out = run("\tenter\t4,0\n\tmov\tax,word ptr [bp+6]\n\tmov\tword ptr [bp-4],ax\n\tmov\tword ptr [bp-2],0\n"
              "\tmov\tax,word ptr [bp-2]\n\tcmp\tax,word ptr [bp-4]\n\tjle\tshort @1@86\n\tjmp\t@1@310\n@1@86:\n"
              "\tcall\tfar ptr G\n\tmov\tax,word ptr [bp-2]\n\tcmp\tax,word ptr [bp-4]\n\tjne\tshort @1@254\n"
              "\tjmp\tshort @1@310\n@1@254:\n\tinc\tword ptr [bp-2]\n\tjmp\tshort @1@86\n@1@310:\n\tleave\t\n\tret\t2", VOID)
    # tested in AX before the counter is stored, then straight into the body past the step
    test = out.index("cmp ax,word ptr [bp-4]")
    assert out[test - 1] == "xor ax,ax" and out[test + 1].startswith("jg ") and out[test + 2] == "mov word ptr [bp-2],ax"
    assert out[test + 3].startswith("jmp ") and "inc word ptr [bp-2]" in out[test + 4:test + 7]


def test_failed_terms_of_a_condition_leave_directly() -> None:
    out = run("\tcmp\tword ptr [bp+6],1\n\tjl\tshort @1@50\n\tcmp\tword ptr [bp+8],1\n\tjge\tshort @1@60\n@1@50:\n"
              "\tjmp\t@1@90\n@1@60:\n\tcall\tfar ptr G\n@1@90:\n\tret\t4", VOID)
    assert [x for x in out if x.startswith("jl ")] == ["jl @1@90"] * 2


def test_long_argument_pushes_are_counted_up_to_the_call() -> None:
    # the same pushes after the call must not shift G's argument positions: X:Y stays two pushes
    long_push = "\tpush\t0\n\tpush\t0\n\tpush\tword ptr [bp+6]\n\tpush\tword ptr [bp+4]\n\tpush\t0\n\tcall\tfar ptr G\n"
    source = "extern void far pascal G(long A, long B, unsigned char C);\n" + VOID
    out = run(long_push + "\tpush\tword ptr [bp+4]\n\tcall\tfar ptr H\n\tret\t4", source)
    assert "xor dx,dx" not in out


def test_with_temporary_is_not_loaded_again_after_a_conditional_jump() -> None:
    body = ("\tenter\t6,0\n\tles\tdi,dword ptr DGROUP:P\n\tmov\tword ptr [bp-6],di\n\tmov\tword ptr [bp-4],es\n"
            "\tcmp\tword ptr es:[di+2],0\n\tje\tshort @1@50\n\tles\tdi,dword ptr [bp-6]\n\tmov\tword ptr es:[di+4],1\n"
            "{call}\tles\tdi,dword ptr [bp-6]\n\tmov\tword ptr es:[di+6],1\n@1@50:\n\tleave\t\n\tret\t")
    assert "les di,dword ptr [bp-6]" not in run(body.format(call=""), VOID)
    assert run(body.format(call="\tcall\tfar ptr G\n"), VOID).count("les di,dword ptr [bp-6]") == 1  # the call clobbers DI


def test_set_membership_is_tested_in_place() -> None:
    sys.path.insert(0, str(SCRIPT.parent))
    import asmopt
    test = ["\tmov\tal,byte ptr DGROUP:S[bx]", "\tand\tal,al", "\tor\tal,al"]
    assert asmopt.set_test([*test, "\tjne\tshort @1@2"]) == ["\ttest\tbyte ptr DGROUP:S[bx],al", "\tjne\tshort @1@2"]
    assert asmopt.set_test(test[:2]) == test[:2]  # the value is used, not tested


def test_long_quotient_pseudo_routine_declares_its_helper() -> None:
    source = "extern long far pascal LONG_QUOTIENT(long Right, long Left);\n" + VOID
    out = run("\tpush\t0\n\tpush\t2\n\tpush\tword ptr [bp+6]\n\tpush\tword ptr [bp+4]\n\tcall\tfar ptr LONG_QUOTIENT\n"
              "\tmov\tword ptr DGROUP:T,ax\n\tmov\tword ptr DGROUP:T+2,dx\n\tret\t4", source)
    assert out[0] == "F proc far"  # run drops the first line: the extrn is in front


def test_boolean_is_stored_in_every_arm() -> None:
    sys.path.insert(0, str(SCRIPT.parent))
    import asmopt
    arm = ["\tcmp\tax,{0}", "\tmov\tal,0", "\tjne\tshort @1@{0}", "\tinc\tax", "@1@{0}:"]
    first, last = ([x.format(n) for x in arm] for n in (5, 6))
    tail = ["@1@9:", "\tmov\tbyte ptr [bp-2],al", "\tjmp\t@1@30"]
    out = asmopt.bool_store([*first, "\tjmp\t@1@9", *last, *tail])
    assert out == [*first, *tail[1:], *last, *tail]
    other = [*first, "\tjmp\t@1@9", "\tcall\tfar ptr G", *tail]  # the shared store takes a call's result
    assert asmopt.bool_store(other) == other


def test_if_chain_tag_keeps_the_compares_in_memory() -> None:
    body = ("\tcmp\tbyte ptr [bp-2],0\n\tjne\tshort @1@50\n\tcall\tfar ptr G\n\tjmp\tshort @1@90\n@1@50:\n"
            "\tcmp\tbyte ptr [bp-2],5\n\tjne\tshort @1@90\n\tcall\tfar ptr H\n@1@90:\n\tret\t")
    assert "cmp al,5" in run(body, VOID)
    assert "cmp byte ptr [bp-2],5" in run(body, "/* IF CHAIN */\n" + VOID.replace(";", "\n{}"))
