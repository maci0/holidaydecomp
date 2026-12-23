"""Single asmopt.py rules on short instruction lists: what each rewrites, and what it leaves alone."""

import asmopt
import pytest


def code(text: str) -> list[str]:
    """`mov ax,1; @1@2:; ret` -> asmopt lines"""
    return [x if x.endswith(":") else "\t" + "\t".join(x.split(" ", 1)) for x in map(str.strip, text.split(";")) if x]


@pytest.fixture(autouse=True)
def _procedure(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(asmopt, "RESULT", set(), raising=False)  # a procedure: every register is dead at `ret`
    monkeypatch.setattr(asmopt, "POINTERS", set(), raising=False)
    monkeypatch.setattr(asmopt, "FAR_GLOBALS", {"Q"})


HEAD = "dword ptr DGROUP:HEAD"
WITH = "dword ptr [bp-8]"

REWRITES = {
    "long_add_fields": ("les di,dword ptr [bp-8]; mov dx,word ptr es:[di+26]; mov ax,word ptr es:[di+28]; les di,dword ptr [bp-4]; "
                        "add dx,word ptr es:[di+26]; adc ax,word ptr es:[di+28]; les di,dword ptr [bp-8]; mov word ptr es:[di+26],dx; "
                        "mov word ptr es:[di+28],ax; ret ",
                        "les di,dword ptr [bp-8]; mov ax,word ptr es:[di+26]; mov dx,word ptr es:[di+28]; les di,dword ptr [bp-4]; "
                        "add ax,word ptr es:[di+26]; adc dx,word ptr es:[di+28]; les di,dword ptr [bp-8]; mov word ptr es:[di+26],ax; "
                        "mov word ptr es:[di+28],dx; ret "),
    "field_index_first": ("les di,dword ptr [bp+6]; les di,dword ptr es:[di+388]; imul ax,word ptr [bp-2],160; add di,ax; ret ",
                          "imul ax,word ptr [bp-2],160; les di,dword ptr [bp+6]; les di,dword ptr es:[di+388]; add di,ax; ret "),
    "element_copy": (f"push si; mov al,byte ptr [bp-1]; mov ah,0; shl ax,2; les bx,{HEAD}; add bx,ax; mov ax,word ptr es:[bx-6]; "
                     "mov dx,word ptr es:[bx-8]; mov bl,byte ptr [bp-1]; mov bh,0; shl bx,2; les si,dword ptr DGROUP:T; add si,bx; "
                     f"mov word ptr es:[si-6],ax; mov word ptr es:[si-8],dx; les bx,{HEAD}; mov byte ptr es:[bx],0; pop si; ret ",
                     f"mov al,byte ptr [bp-1]; mov ah,0; shl ax,2; les di,{HEAD}; add di,ax; mov cx,word ptr es:[di-8]; mov bx,word ptr es:[di-6]; "
                     "mov al,byte ptr [bp-1]; xor ah,ah; shl ax,2; les di,dword ptr DGROUP:T; add di,ax; mov word ptr es:[di-8],cx; "
                     f"mov word ptr es:[di-6],bx; les di,{HEAD}; mov byte ptr es:[di],0; ret "),
    "scale_by_six": ("imul ax,word ptr [bp-2],6; ret ", "mov ax,word ptr [bp-2]; shl ax,1; mov si,ax; shl ax,1; db 01h,0F0h; ret "),
    "result_pointer": ("call far ptr F; mov di,ax; mov es,dx; ret ", "call far ptr F; db 89h,0C7h; mov es,dx; ret "),
    "widened_store": ("add ax,3; mov word ptr [bp-2],0; mov word ptr [bp-4],ax; ret ",
                      "add ax,3; xor dx,dx; mov word ptr [bp-4],ax; mov word ptr [bp-2],dx; ret "),
    "long_compare_pair": ("mov dx,word ptr [bp-8]; mov ax,word ptr [bp-6]; cmp ax,word ptr [bp-2]; jl @1@1; jg @1@2; cmp dx,word ptr [bp-4]; "
                          "jbe @1@1; @1@2:; mov cl,1; @1@1:; ret ",
                          "mov ax,word ptr [bp-8]; mov dx,word ptr [bp-6]; cmp dx,word ptr [bp-2]; jl @1@1; jg @1@2; cmp ax,word ptr [bp-4]; "
                          "jbe @1@1; @1@2:; mov cl,1; @1@1:; ret "),
    "long_add_element": ("mov di,word ptr [bp-2]; shl di,2; mov dx,word ptr [bp-8]; mov ax,word ptr [bp-6]; add dx,word ptr [bp+di-40]; "
                         "adc ax,word ptr [bp+di-38]; mov word ptr [bp-8],dx; mov word ptr [bp-6],ax; ret ",
                         "mov ax,word ptr [bp-8]; mov dx,word ptr [bp-6]; mov di,word ptr [bp-2]; shl di,2; add ax,word ptr [bp+di-40]; "
                         "adc dx,word ptr [bp+di-38]; mov word ptr [bp-8],ax; mov word ptr [bp-6],dx; ret "),
    "stacked_long_store": ("push ax; push dx; mov bx,word ptr [bp-2]; pop ax; mov word ptr [bx+2],ax; pop ax; mov word ptr [bx],ax; ret ",
                           "push dx; push ax; mov bx,word ptr [bp-2]; pop ax; pop dx; mov word ptr [bx],ax; mov word ptr [bx+2],dx; ret "),
    "frame_array_index": ("lea ax,word ptr [bp-40]; mov di,word ptr [bp-2]; shl di,2; add di,ax; mov dx,word ptr [bp-8]; mov ax,word ptr [bp-6]; "
                          "add dx,word ptr ss:[di]; adc ax,word ptr ss:[di+2]; ret ",
                          "mov di,word ptr [bp-2]; shl di,2; mov dx,word ptr [bp-8]; mov ax,word ptr [bp-6]; "
                          "add dx,word ptr [bp+di-40]; adc ax,word ptr [bp+di-38]; ret "),
    "unsigned_product": ("mov ah,0; imul word ptr es:[di+204]; mov ah,0; imul dx; mov dl,1; ret ",
                         "mov ah,0; mul word ptr es:[di+204]; mov ah,0; mul dx; mov dl,1; ret "),
    "code_literal": ("mov ax,cs; xor dx,dx; or dx,512; or ax,0; push ax; push dx; ret ", "mov di,512; push cs; push di; ret "),
    "long_negate": ("neg dx; neg ax; sbb dx,0", "not dx; neg ax; sbb dx,-1"),
    "byte_index": ("les di,dword ptr [bp+6]; add di,word ptr [bp-2]; mov al,byte ptr es:[di]; ret 4",
                   "mov ax,word ptr [bp-2]; les di,dword ptr [bp+6]; add di,ax; mov al,byte ptr es:[di]; ret 4"),
    "pair_copy_names": ("mov dx,word ptr DGROUP:A; mov ax,word ptr DGROUP:A+2; mov word ptr DGROUP:B,dx; mov word ptr DGROUP:B+2,ax; ret ",
                        "mov ax,word ptr DGROUP:A; mov dx,word ptr DGROUP:A+2; mov word ptr DGROUP:B,ax; mov word ptr DGROUP:B+2,dx; ret "),
    "global_les_reload": (f"les di,{HEAD}; cmp ax,word ptr es:[di+5]; jne @1@9; push word ptr es:[di+3]; push word ptr es:[di+5]",
                          f"les di,{HEAD}; cmp ax,word ptr es:[di+5]; jne @1@9; les di,{HEAD}; push word ptr es:[di+3]; "
                          f"les di,{HEAD}; push word ptr es:[di+5]"),
    "label_les_reload": (f"les di,{WITH}; cmp word ptr es:[di+20],0; jg @1@5; jl @1@9; cmp word ptr es:[di+18],320; jbe @1@9; @1@5:; "
                         "mov ax,word ptr es:[di+16]",
                         f"les di,{WITH}; cmp word ptr es:[di+20],0; jg @1@5; jl @1@9; cmp word ptr es:[di+18],320; jbe @1@9; @1@5:; "
                         f"les di,{WITH}; mov ax,word ptr es:[di+16]"),
    "long_sum_order": (f"les di,{WITH}; mov dx,word ptr DGROUP:T; mov ax,word ptr DGROUP:T+2; add dx,word ptr es:[di+12]; "
                       "adc ax,word ptr es:[di+14]; mov word ptr DGROUP:T,dx; mov word ptr DGROUP:T+2,ax; ret ",
                       f"mov ax,word ptr DGROUP:T; mov dx,word ptr DGROUP:T+2; les di,{WITH}; add ax,word ptr es:[di+12]; "
                       "adc dx,word ptr es:[di+14]; mov word ptr DGROUP:T,ax; mov word ptr DGROUP:T+2,dx; ret "),
    "element_long_store": ("mov di,word ptr [bp-2]; shl di,2; mov ax,word ptr DGROUP:F; mov dx,word ptr DGROUP:F+2; "
                           "mov word ptr DGROUP:A[di],ax; mov word ptr DGROUP:A[di+2],dx",
                           "mov ax,word ptr DGROUP:F; mov dx,word ptr DGROUP:F+2; mov di,word ptr [bp-2]; shl di,2; "
                           "mov word ptr DGROUP:A[di],ax; mov word ptr DGROUP:A[di+2],dx"),
    "add_unsigned_low": ("sub ax,11073; adc dx,1", "add ax,54463; adc dx,1"),
    "long_copy_names": (f"mov dx,word ptr es:[di+73]; mov ax,word ptr es:[di+75]; push ax; mov al,byte ptr [bp-1]; cbw ; shl ax,2; les di,{WITH}; "
                        "add di,ax; pop ax; mov word ptr es:[di+73],dx; mov word ptr es:[di+75],ax; ret ",
                        f"mov cx,word ptr es:[di+73]; mov bx,word ptr es:[di+75]; mov al,byte ptr [bp-1]; cbw ; shl ax,2; les di,{WITH}; "
                        "add di,ax; mov word ptr es:[di+73],cx; mov word ptr es:[di+75],bx; ret "),
    "bool_or_value": ("jne @1@4; @1@3:; mov ax,1; jmp @1@5; @1@4:; xor ax,ax; @1@5:; mov byte ptr [bp-1],al",
                      "je @1@3; @1@4:; mov al,0; jmp @1@5; @1@3:; mov al,1; @1@5:; mov byte ptr [bp-1],al"),
    "word_right_first": ("push ax; push word ptr [bp+8]; call far ptr G; push ax; call far ptr WORD_DIFFERENCE",
                         "push ax; push word ptr [bp+8]; call far ptr G; pop dx; sub ax,dx"),
    "indexed_far_arg": ("mov dx,word ptr DGROUP:Q; add dx,ax; sub dx,24; push word ptr DGROUP:Q+2; push dx; ret ",
                        "les di,dword ptr DGROUP:Q; add di,ax; db 81h,0C7h,232,255; push es; push di; ret "),
    "with_temporary": (f"mov ax,word ptr DGROUP:T[bx]; mov dx,word ptr DGROUP:T[bx+2]; mov word ptr [bp-8],ax; mov word ptr [bp-6],dx; les bx,{WITH}; ret ",
                       f"les bx,dword ptr DGROUP:T[bx]; mov word ptr [bp-8],bx; mov word ptr [bp-6],es; les bx,{WITH}; ret "),
}


@pytest.mark.parametrize("name", REWRITES)
def test_rewrite(name: str) -> None:
    before, after = REWRITES[name]
    assert getattr(asmopt, name)(code(before)) == code(after)


UNCHANGED = {
    # the halves of one LongInt come from one load
    "global_les_reload": f"les di,{HEAD}; push word ptr es:[di+5]; push word ptr es:[di+3]",
    # Delphi keeps ES:DI across the label a Boolean conversion leaves
    "label_les_reload": f"les di,{WITH}; cmp byte ptr es:[di],0; jne @1@5; inc ax; @1@5:; mov al,byte ptr es:[di+1]",
    "bool_or_value": "jne @1@4; mov ax,1; jmp @1@5; @1@4:; xor ax,ax; @1@5:; mov byte ptr [bp-1],al; ret ",
    "byte_index": "les di,dword ptr [bp+6]; add di,word ptr [bp-2]; mov byte ptr es:[di],al",
    "add_unsigned_low": "sub ax,11073; sbb dx,1",
}


@pytest.mark.parametrize("name", UNCHANGED)
def test_left_alone(name: str) -> None:
    lines = code(UNCHANGED[name])
    assert getattr(asmopt, name)(lines) == lines


def test_with_pointer_copied_to_the_frame_is_not_loaded_from_its_global_again() -> None:
    lines = code(f"les di,{HEAD}; mov word ptr [bp-8],di; mov word ptr [bp-6],es; cmp byte ptr es:[di],109; jne @1@9; mov dx,word ptr es:[di+5]")
    assert asmopt.global_les_reload(lines) == lines


def labels(lines: list[str]) -> list[str]:
    """Generated label names replaced by L."""
    return [x.replace("\t", " ").strip() for x in (asmopt.re.sub(r"@(unthread|exit|uncross|compare|arms|true|abs)@\d+", "L", y) for y in lines)]


def test_nested_chain_at_the_end_of_a_case_arm_reaches_the_arms_own_jump() -> None:
    arm = "@1@2:; cmp ax,0; jne @1@3; call far ptr G; jmp @1@9; @1@3:; cmp ax,1; jne @1@9; call far ptr H; jmp @1@9; jmp @1@9; @1@4:"
    assert labels(asmopt.unthread_arm(code(arm))) == [
        "@1@2:", "cmp ax,0", "jne @1@3", "call far ptr G", "jmp L", "@1@3:", "cmp ax,1", "jne L", "call far ptr H", "L:", "jmp @1@9", "@1@4:"]


def test_results_two_loads_become_one_at_the_end() -> None:
    body = code("mov word ptr [bp-2],30; @1@1:; mov ax,word ptr [bp-2]; jmp @1@8; @1@2:; mov word ptr [bp-2],36; jmp @1@1; @1@8:; leave ")
    assert labels(asmopt.single_exit(body)) == ["mov word ptr [bp-2],30", "@1@1:", "jmp L", "@1@2:", "mov word ptr [bp-2],36", "L:",
                                                "mov ax,word ptr [bp-2]", "@1@8:", "leave"]


def test_long_remainder_comes_back_in_bx_cx() -> None:
    lines = code("push 0; push 12; mov ax,word ptr [bp-4]; mov dx,word ptr [bp-2]; push dx; push ax; call far ptr F_LMOD@; mov word ptr [bp-8],ax")
    assert asmopt.long_div_args(lines) == [*code("mov ax,word ptr [bp-4]; mov dx,word ptr [bp-2]; mov cx,12; xor bx,bx; call far ptr F_LDIV@"),
                                           *asmopt.LONG_REMAINDER, *code("mov word ptr [bp-8],ax")]


def test_value_string_parameters_share_one_ds_save() -> None:
    def copy(local: int, arg: int) -> str:
        return f"lea ax,word ptr [bp-{local}]; push ax; les di,dword ptr [bp+{arg}]; push es; push di; call far ptr STRPARAM;"
    out = asmopt.string_param(code(copy(256, 10) + copy(512, 6)))
    assert out.count("\tcld") == out.count("\tmov\tds,bx") == 1
    assert out[-1] == "\tmov\tds,bx" and out.count("\trep\tmovsb") == 2


def test_nested_case_that_ends_a_then_part_reaches_the_then_parts_own_jump() -> None:
    arm = ("cmp bx,1; ja @1@9; shl bx,1; jmp word ptr cs:@1@T[bx]; @1@2:; call far ptr G; jmp @1@9; @1@3:; call far ptr H; "
           "jmp @1@9; jmp @1@9; @1@4:; call far ptr I; @1@9:; jmp @1@4")
    assert labels(asmopt.unthread_arm(code(arm))) == [
        "cmp bx,1", "ja L", "shl bx,1", "jmp word ptr cs:@1@T[bx]", "@1@2:", "call far ptr G", "jmp L", "@1@3:", "call far ptr H", "L:",
        "jmp @1@9", "@1@4:", "call far ptr I", "@1@9:", "jmp @1@4"]


FORMED_IN_ES_DI = {
    "call": ("with_field_pointer",
             f"call far ptr F; mov word ptr [bp-8],ax; mov word ptr [bp-6],dx; les di,{WITH}; mov al,byte ptr es:[di+7]; ret ",
             "call far ptr F; db 89h,0C7h; mov es,dx; mov word ptr [bp-8],di; mov word ptr [bp-6],es; mov al,byte ptr es:[di+7]; ret "),
    "field": ("with_field_pointer",
              "mov ax,word ptr es:[di+4]; mov dx,word ptr es:[di+6]; add ax,300; mov word ptr [bp-8],ax; mov word ptr [bp-6],dx; "
              f"les di,{WITH}; ret ",
              "les di,dword ptr es:[di+4]; db 81h,0C7h,44,1; mov word ptr [bp-8],di; mov word ptr [bp-6],es; ret "),
    "element": ("with_field_pointer",
                "mov di,word ptr DGROUP:Q; mov dx,word ptr DGROUP:Q+2; add di,ax; sub di,24; mov word ptr [bp-8],di; "
                f"mov word ptr [bp-6],dx; les di,{WITH}; ret ",
                "les di,dword ptr DGROUP:Q; add di,ax; db 81h,0C7h,232,255; mov word ptr [bp-8],di; mov word ptr [bp-6],es; ret "),
    "row by multiplication": ("remainder_row", "mov cx,120; mov ax,word ptr [bp-2]; xor dx,dx; div cx; imul dx,dx,508; mov di,dx; ret ",
                              "mov ax,word ptr [bp-2]; xor dx,dx; mov cx,120; div cx; xchg dx,ax; imul di,ax,508; ret "),
    "row by shift": ("remainder_row", f"div cx; shl dx,2; les di,{HEAD}; add di,dx; ret ",
                     f"div cx; xchg dx,ax; shl ax,2; les di,{HEAD}; add di,ax; ret "),
    "frame array": ("frame_array_index", "lea ax,word ptr [bp-20]; add di,ax; mov byte ptr ss:[di],0; ret ", "mov byte ptr [bp+di-20],0; ret "),
    "element argument": ("indexed_field_arg",
                         "les di,dword ptr [bp+6]; mov ax,word ptr es:[di+40]; mov dx,word ptr [bp-2]; shl dx,3; add ax,dx; sub ax,8; "
                         "push word ptr es:[di+42]; push ax; ret ",
                         "mov ax,word ptr [bp-2]; shl ax,3; les di,dword ptr [bp+6]; les di,dword ptr es:[di+40]; add di,ax; "
                         "db 81h,0C7h,248,255; push es; push di; ret "),
    "value in SI": ("value_in_si", f"push si; mov ax,word ptr [bp-2]; mov si,ax; les bx,{HEAD}; mov al,byte ptr es:[bx+si+4]; pop si; ret ",
                    f"mov ax,word ptr [bp-2]; mov bx,ax; les di,{HEAD}; add di,bx; mov al,byte ptr es:[di+4]; ret "),
    "byte divisor": ("long_div_args",
                     "mov al,byte ptr [bp-1]; mov ah,0; cwd ; push dx; push ax; push word ptr DGROUP:V+2; push word ptr DGROUP:V; "
                     "call far ptr F_LDIV@; ret ",
                     "mov al,byte ptr [bp-1]; mov ah,0; xor dx,dx; mov cx,ax; mov bx,dx; mov ax,word ptr DGROUP:V; "
                     "mov dx,word ptr DGROUP:V+2; call far ptr F_LDIV@; ret "),
}


@pytest.mark.parametrize("form", FORMED_IN_ES_DI)
def test_address_and_operand_registers(form: str, monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(asmopt, "WITH_CALL", True)
    rule, before, after = FORMED_IN_ES_DI[form]
    assert getattr(asmopt, rule)(code(before)) == code(after)


def test_call_result_stays_in_dx_ax_without_the_with_call_tag() -> None:
    lines = code(FORMED_IN_ES_DI["call"][1])
    assert asmopt.with_field_pointer(lines) == lines


def test_merged_switch_arms_each_get_their_last_statement() -> None:
    body = code("jmp word ptr cs:T[bx]; @1@1:; mov al,1; jmp @1@8; @1@2:; mov al,2; @1@8:; mov byte ptr [bp-1],al; jmp @1@9; @1@9:; ret ")
    assert asmopt.switch_tail_copies(body) == code(
        "jmp word ptr cs:T[bx]; @1@1:; mov al,1; mov byte ptr [bp-1],al; jmp @1@9; @1@2:; mov al,2; mov byte ptr [bp-1],al; jmp @1@9; "
        "@1@9:; ret ")


def test_long_conditions_compare_the_high_words_first() -> None:
    call = "push dx; push ax; push word ptr [bp-2]; push word ptr [bp-4]; call far ptr {}; or al,al; {} @1@1; mov cl,1; @1@1:; ret "
    head = ["mov cx,ax", "mov bx,dx", "mov ax,word ptr [bp-4]", "mov dx,word ptr [bp-2]", "cmp dx,bx"]
    tail = ["mov cl,1", "@1@1:", "ret"]
    for name, jump, branches in (("LONG_GREATER", "je", ["jg L", "jl @1@1", "cmp ax,cx", "jbe @1@1", "L:"]),
                                 ("LONG_AT_LEAST", "je", ["jg L", "jl @1@1", "cmp ax,cx", "jb @1@1", "L:"]),
                                 ("LONG_GREATER", "jne", ["jg @1@1", "jl L", "cmp ax,cx", "ja @1@1", "L:"])):
        assert labels(asmopt.long_right_first(code(call.format(name, jump)))) == head + branches + tail
    with pytest.raises(ValueError, match="not a condition"):
        asmopt.long_right_first(code("push dx; push ax; push 0; push 1; call far ptr LONG_GREATER; mov cl,al; ret "))


def test_store_shared_by_two_arms_is_copied_into_the_jumping_one() -> None:
    byte = code("mov al,byte ptr [bp-3]; jmp @1@2; @1@1:; call far ptr G; @1@2:; mov byte ptr [bp-4],al; cmp ax,1; jne @1@3; @1@3:; ret ")
    assert labels(asmopt.uncross(byte))[:3] == ["mov al,byte ptr [bp-3]", "mov byte ptr [bp-4],al", "jmp L"]
    cell = code("les bx,dword ptr DGROUP:A; jmp @1@2; @1@1:; les bx,dword ptr DGROUP:B; @1@2:; add bx,ax; mov byte ptr es:[bx],0; jmp @1@3; "
                "@1@4:; mov cl,1; @1@3:; ret ")
    assert labels(asmopt.uncross(cell))[:4] == ["les bx,dword ptr DGROUP:A", "add bx,ax", "mov byte ptr es:[bx],0", "jmp L"]
    flag = code("mov al,0; jmp @1@2; @1@1:; mov al,1; @1@2:; mov byte ptr [bp-1],al; ret ")
    assert asmopt.uncross(flag) == flag  # a Boolean's two values share their store


def test_a_long_product_keeps_the_computed_factor_in_dx_ax() -> None:
    lines = code("mov ax,word ptr [bp-2]; cwd ; push dx; push ax; les di,dword ptr [bp-8]; push word ptr es:[di+20]; "
                 "push word ptr es:[di+18]; call far ptr LONG_PRODUCT; ret ")
    assert asmopt.long_right_first(lines) == code(
        "mov ax,word ptr [bp-2]; cwd ; les di,dword ptr [bp-8]; mov cx,word ptr es:[di+18]; mov bx,word ptr es:[di+20]; "
        "call far ptr F_LXMUL@; ret ")


def test_a_long_increment_stays_in_memory() -> None:
    lines = code("les di,dword ptr [bp+6]; add word ptr es:[di],1; adc word ptr es:[di+2],0; ret ")
    assert asmopt.field_add(lines) == lines
    word = code("les di,dword ptr [bp+6]; add word ptr es:[di],1; ret ")
    assert asmopt.field_add(word) == code("les di,dword ptr [bp+6]; mov ax,word ptr es:[di]; add ax,1; mov word ptr es:[di],ax; ret ")


def test_long_less_and_equal_jump_as_delphi_does() -> None:
    call = "push dx; push ax; push 0; push ax; call far ptr {}; or al,al; {} @1@1; mov cl,1; @1@1:; ret "
    head = ["mov cx,ax", "mov bx,dx", "xor dx,dx", "cmp dx,bx"]
    for name, jump, branches in (("LONG_LESS", "je", ["jl L", "jg @1@1", "cmp ax,cx", "jae @1@1"]),
                                 ("LONG_AT_MOST", "je", ["jl L", "jg @1@1", "cmp ax,cx", "ja @1@1"]),
                                 ("LONG_EQUAL", "je", ["jne @1@1", "cmp ax,cx", "jne @1@1"]),
                                 ("LONG_EQUAL", "jne", ["jne L", "cmp ax,cx", "je @1@1"])):
        assert labels(asmopt.long_right_first(code(call.format(name, jump)))) == [*head, *branches, "L:", "mov cl,1", "@1@1:", "ret"]


def test_computed_long_waits_in_bx_cx_for_its_address() -> None:
    lines = code(f"adc dx,bx; push ax; mov ax,word ptr [bp-2]; shl ax,2; mov cx,ax; les di,{HEAD}; add di,cx; "
                 "mov word ptr es:[di+2],dx; pop ax; mov word ptr es:[di],ax; ret ")
    assert asmopt.long_value_first(lines) == code(
        f"adc dx,bx; mov cx,ax; mov bx,dx; mov ax,word ptr [bp-2]; shl ax,2; mov dx,ax; les di,{HEAD}; add di,dx; "
        "mov word ptr es:[di],cx; mov word ptr es:[di+2],bx; ret ")


def test_arm_calls_cut_a_shared_tail_before_the_loops_next_statements(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(asmopt, "ARM_CALLS", True)
    lines = code("push 1; jmp @1@2; @1@1:; push 0; @1@2:; push 7; call far ptr G; inc word ptr [bp-2]; jmp @1@0; @1@3:; ret ")
    assert labels(asmopt.uncross(lines)) == ["push 1", "push 7", "call far ptr G", "jmp L", "@1@1:", "push 0", "push 7", "call far ptr G", "L:",
                                             "inc word ptr [bp-2]", "jmp @1@0", "@1@3:", "ret"]


def test_a_with_temporary_is_copied_through_es() -> None:
    copy = code("mov ax,word ptr [bp-2]; mov dx,word ptr [bp-4]; mov word ptr [bp-6],ax; mov word ptr [bp-8],dx")
    assert asmopt.with_copy(copy) == code("les bx,dword ptr [bp-4]; mov word ptr [bp-8],bx; mov word ptr [bp-6],es")
    other = code("mov ax,word ptr [bp-2]; mov dx,word ptr [bp-4]; mov word ptr [bp-6],ax; mov word ptr [bp-10],dx")
    assert asmopt.with_copy(other) == other  # two words, not a pointer


def test_only_a_with_pointer_stays_in_es_di_over_a_long_difference() -> None:
    body = ("push dx; push ax; les di,dword ptr [bp-8]; push word ptr es:[di+2]; push word ptr es:[di]; call far ptr LONG_DIFFERENCE; "
            "les di,dword ptr [bp-8]; mov word ptr es:[di],ax; mov word ptr es:[di+2],dx; ret ")
    loads = [sum("les" in x for x in asmopt.long_right_first(code(setup + body)))
             for setup in ("mov word ptr [bp-8],di; mov word ptr [bp-6],es; ", "mov cx,1; ")]
    assert loads == [1, 2]


def test_a_remainder_compared_with_zero_is_tested_in_ax() -> None:
    lines = code("cwd ; idiv cx; or dx,dx; jne @1@1; @1@1:; ret ")
    assert asmopt.remainder_operand(lines) == code("cwd ; idiv cx; xchg dx,ax; or ax,ax; jne @1@1; @1@1:; ret ")


def test_a_word_product_is_unsigned_only_where_its_high_word_is_unused() -> None:
    low = code("imul word ptr [bp-2]; cwd ; ret ")
    assert asmopt.unsigned_product(low) == code("mul word ptr [bp-2]; cwd ; ret ")
    both = code("imul word ptr [bp-2]; push dx; push ax; ret ")
    assert asmopt.unsigned_product(both) == both


def test_every_byte_index_is_loaded_first() -> None:
    lines = code("les di,dword ptr [bp+6]; add di,word ptr [bp-2]; inc byte ptr es:[di]; " * 3 + "ret ")
    assert asmopt.byte_index(lines) == code("mov ax,word ptr [bp-2]; les di,dword ptr [bp+6]; add di,ax; inc byte ptr es:[di]; " * 3 + "ret ")


def test_store_from_an_address_just_formed_is_copied_into_the_jumping_arm() -> None:
    lines = code("add bx,cx; jmp @1@2; @1@1:; add bx,dx; @1@2:; mov ax,word ptr es:[bx-6]; mov word ptr DGROUP:K,ax; ret ")
    assert labels(asmopt.uncross(lines))[:4] == ["add bx,cx", "mov ax,word ptr es:[bx-6]", "mov word ptr DGROUP:K,ax", "jmp L"]


def test_long_store_keeps_the_value_on_the_stack_and_forms_the_address_in_es_bx() -> None:
    lines = code("push dx; push ax; mov ax,word ptr [bp-6]; add ax,dx; add ax,si; add ax,-4; push word ptr [bp-4]; push ax; "
                 "call far ptr LONG_STORE; ret ")
    assert asmopt.long_store(lines) == code(
        "push dx; push ax; les bx,dword ptr [bp-6]; add bx,dx; add bx,si; pop ax; pop dx; mov word ptr es:[bx-4],ax; "
        "mov word ptr es:[bx-2],dx; ret ")
    pinned = code("push word ptr [bp-2]; push word ptr [bp-4]; mov cx,ax; imul ax,ax,9; mov dx,word ptr DGROUP:Q; add dx,ax; add dx,cx; "
                  "push word ptr DGROUP:Q+2; push dx; call far ptr LONG_STORE; ret ")
    assert asmopt.long_store(pinned) == code(
        "push word ptr [bp-2]; push word ptr [bp-4]; mov dx,ax; imul ax,ax,9; les bx,dword ptr DGROUP:Q; add bx,ax; add bx,dx; "
        "pop ax; pop dx; mov word ptr es:[bx+0],ax; mov word ptr es:[bx+2],dx; ret ")
    widened = code("mov ah,0; push 0; push ax; mov ax,word ptr [bp-6]; push word ptr [bp-4]; push ax; call far ptr LONG_STORE; ret ")
    assert asmopt.long_store(widened)[:4] == code("mov ah,0; xor dx,dx; push dx; push ax")
    with pytest.raises(ValueError, match="far pointer in memory"):
        asmopt.long_store(code("push dx; push ax; push ds; push ax; call far ptr LONG_STORE; ret "))


def test_a_stored_long_from_memory_travels_in_bx_cx() -> None:
    lines = code("push word ptr [bp-2]; push word ptr [bp-4]; mov ax,word ptr [bp-6]; les di,dword ptr DGROUP:Q; add di,ax; pop ax; pop dx; "
                 "mov word ptr es:[di+4],ax; mov word ptr es:[di+6],dx; ret ")
    assert asmopt.stacked_field_value(lines) == code(
        "mov cx,word ptr [bp-4]; mov bx,word ptr [bp-2]; mov ax,word ptr [bp-6]; les di,dword ptr DGROUP:Q; add di,ax; "
        "mov word ptr es:[di+4],cx; mov word ptr es:[di+6],bx; ret ")
    busy = code("push word ptr [bp-2]; push word ptr [bp-4]; mov cx,120; pop ax; pop dx; mov word ptr es:[di+4],ax; mov word ptr es:[di+6],dx; ret ")
    assert asmopt.stacked_field_value(busy) == busy


def test_word_sum_adds_the_word_on_the_stack() -> None:
    assert asmopt.word_right_first(code("push ax; mov ax,1; push ax; call far ptr WORD_SUM")) == code("push ax; mov ax,1; pop dx; add ax,dx")


def test_equal_arms_are_both_compiled() -> None:
    lines = ["\tjne\tshort @1@8", "\tjmp\tshort @1@8", "@1@8:", "   ;\t        X = 1; /* } */", "   ;\t    } else {", "\tmov\tcx,1",
             "   ;\t    }", "\tmov\tdx,2"]
    assert labels([x for x in asmopt.equal_arms(lines) if ";" not in x]) == [
        "jne short @1@8", "mov cx,1", "jmp L", "@1@8:", "mov cx,1", "L:", "mov dx,2"]
    unclosed = lines[:-2]
    assert asmopt.equal_arms(unclosed) == unclosed


def test_an_arm_jumping_to_an_equal_arm_gets_its_body() -> None:
    body = code("jmp word ptr cs:T[bx]; @1@1:; call far ptr F; jmp @1@3; @1@2:; jmp @1@9; @1@3:; mov cx,1; jmp @1@9; @1@9:; ret ")
    assert asmopt.switch_tail_copies(body) == code(
        "jmp word ptr cs:T[bx]; @1@1:; call far ptr F; mov cx,1; jmp @1@9; @1@2:; jmp @1@9; @1@3:; mov cx,1; jmp @1@9; @1@9:; ret ")
    tested = code("jmp word ptr cs:T[bx]; @1@1:; call far ptr F; jmp @1@3; @1@2:; je @1@3; jmp @1@9; @1@3:; mov cx,1; jmp @1@9; @1@9:; ret ")
    assert asmopt.switch_tail_copies(tested) == tested


def test_a_long_and_constant_spells_out_the_high_zero() -> None:
    assert asmopt.long_and_constant(code("and ax,1; and dx,0; mov cx,ax; and dx,0")) == code("and ax,1; db 81h,0E2h,0,0; mov cx,ax; and dx,0")


def test_a_register_is_dead_through_an_exchange() -> None:
    lines = code("xchg dx,ax; mov dx,1; mov word ptr [bp-2],ax; ret ")
    assert asmopt.dead(lines, 0, {"ax", "cx"})
    assert not asmopt.dead(lines, 0, {"dx"})


def test_a_stepped_outer_index_moves_to_ax() -> None:
    lines = code("imul ax,ax,67; mov dx,word ptr [bp-8]; inc dx; imul dx,dx,469; mov di,word ptr DGROUP:Q; add di,dx; add di,ax; add di,46; "
                 "push word ptr DGROUP:Q+2; push di; ret ")
    assert asmopt.far_table_2d(lines) == code(
        "imul ax,ax,67; mov dx,ax; mov ax,word ptr [bp-8]; inc ax; imul ax,ax,469; les di,dword ptr DGROUP:Q; add di,ax; add di,dx; "
        "db 81h,0C7h,46,0; push es; push di; ret ")


def test_a_false_label_shared_by_two_tests_keeps_its_own_store() -> None:
    lines = code("je @1@4; cmp cl,0; je @1@4; mov ax,1; jmp @1@5; @1@4:; xor ax,ax; @1@5:; mov byte ptr [bp-2],al; ret ")
    assert asmopt.boolean_increment(lines) == lines  # `inc ax` would lose the first test's label
    assert labels(asmopt.bool_or_value(lines)) == [
        "je @1@4", "cmp cl,0", "jne L", "@1@4:", "mov al,0", "jmp @1@5", "L:", "mov al,1", "@1@5:", "mov byte ptr [bp-2],al", "ret"]


def test_a_long_high_word_is_compared_with_zero() -> None:
    assert asmopt.long_compare_order(code("or dx,dx; jl @1@1; ret ")) == code("cmp dx,0; jl @1@1; ret ")
    equal = code("or dx,dx; jne @1@1; ret ")
    assert asmopt.long_compare_order(equal) == equal


def test_a_step_of_two_is_two_steps_of_one() -> None:
    assert asmopt.subtract_order(code("add ax,-2; mov bx,ax; ret ")) == code("dec ax; dec ax; mov bx,ax; ret ")
    assert asmopt.subtract_order(code("sub cx,2; mov bx,cx; ret ")) == code("dec cx; dec cx; mov bx,cx; ret ")
    borrow = code("sub ax,2; sbb dx,0; ret ")
    assert asmopt.subtract_order(borrow) == borrow


def test_only_the_string_result_itself_stays_on_the_stack(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(asmopt, "STRING_CALLEES", {"PSTRCAT"})
    push = "lea di,word ptr [bp-512]; push ss; push di; "
    dest = "lea di,word ptr [bp-256]; push ss; push di; push 255; ret "
    assert asmopt.string_result_reuse(code(f"call far ptr PSTRCAT; {push}{dest}")) == code(f"call far ptr PSTRCAT; {dest}")


def test_a_byte_selector_from_one_is_reduced_in_al() -> None:
    lines = code("mov al,byte ptr [bp+4]; xor ah,ah; dec ax; mov bx,ax; cmp bx,41; ja @1@9; shl bx,1; jmp word ptr cs:@1@C1[bx]; ret ")
    assert asmopt.switch_dispatch(lines)[:5] == code("mov al,byte ptr [bp+4]; sub al,1; cmp al,41; ja @1@9; xor ah,ah")


def test_a_long_stored_in_a_near_table_travels_in_bx_cx() -> None:
    index = "mov al,byte ptr [bp+6]; xor ah,ah; "
    lines = code(f"mov dx,word ptr DGROUP:A; mov ax,word ptr DGROUP:A+2; add dx,word ptr [bp+8]; adc ax,word ptr [bp+10]; push ax; push dx; {index}"
                 "add ax,offset DGROUP:T-4; push ds; push ax; call far ptr LONG_STORE; ret ")
    stored = asmopt.long_store(lines)
    assert stored[-6:] == code("mov bx,ax; pop ax; pop dx; mov word ptr DGROUP:T[bx-4],ax; mov word ptr DGROUP:T[bx-2],dx; ret ")
    in_di = [x.replace("[bx", "[di").replace("\tbx,ax", "\tdi,ax") for x in stored]
    assert asmopt.stacked_field_value(in_di) == code(
        f"mov ax,word ptr DGROUP:A; mov dx,word ptr DGROUP:A+2; add ax,word ptr [bp+8]; adc dx,word ptr [bp+10]; mov cx,ax; mov bx,dx; {index}"
        "mov di,ax; mov word ptr DGROUP:T[di-4],cx; mov word ptr DGROUP:T[di-2],bx; ret ")


def test_the_halves_of_a_long_constant_in_a_table_stay_immediate() -> None:
    lines = code("mov word ptr DGROUP:T[di-2],32768; mov word ptr DGROUP:T[di-4],0; ret ")
    assert "\txor\tax,ax" not in asmopt.zero_word_store(lines)
    assert "\txor\tax,ax" in asmopt.zero_word_store(code("mov word ptr DGROUP:T[di-4],0; ret "))


def test_abs_of_a_longint_is_computed_in_place() -> None:
    lines = code("mov dx,word ptr [bp+10]; mov ax,word ptr [bp+12]; sub dx,word ptr [bp+6]; sbb ax,word ptr [bp+8]; "
                 "push ax; push dx; call far ptr LONG_ABS; ret ")
    assert labels(asmopt.long_abs(lines)) == [
        "mov ax,word ptr [bp+10]", "mov dx,word ptr [bp+12]", "sub ax,word ptr [bp+6]", "sbb dx,word ptr [bp+8]",
        "or dx,dx", "jns L", "not dx", "neg ax", "sbb dx,-1", "L:", "ret"]


def test_a_small_set_mask_is_rotated() -> None:
    assert asmopt.set_mask(code("mov al,1; shl al,cl; test byte ptr [bp+22],al; ret "))[1] == "\trol\tal,cl"
    shifted = code("mov al,3; shl al,cl; ret ")
    assert asmopt.set_mask(shifted) == shifted


def test_typecast_fields_pushed_in_turn_follow_the_pointers_again(monkeypatch: pytest.MonkeyPatch) -> None:
    lines = code("les di,dword ptr [bp+6]; les di,dword ptr es:[di+392]; push word ptr es:[di+34]; push word ptr es:[di+36]; ret ")
    assert asmopt.typecast_reload(lines) == lines
    monkeypatch.setattr(asmopt, "TYPECASTS", True)
    assert asmopt.typecast_reload(lines) == lines[:3] + lines[:2] + lines[3:]


def test_a_byte_result_passed_as_a_longint_clears_dx() -> None:
    lines = code("call far ptr GETMINCELLHEIGHT; mov ah,0; push 0; push ax; call far ptr G; ret ")
    assert asmopt.zero_extended_arg(lines)[2:5] == ["\txor\tdx,dx", "\tpush\tdx", "\tpush\tax"]


def test_readinteger_leaves_its_file_for_readend(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(asmopt, "FILE_STAYS", {"READINTEGER"})
    file = "lea di,word ptr [bp-256]; push ss; push di; "
    store = "mov word ptr [bp-2],ax; "
    lines = code(f"{file}call far ptr READINTEGER; {store}{file}call far ptr READEND; ret ")
    assert asmopt.string_result_reuse(lines) == code(f"{file}call far ptr READINTEGER; {store}call far ptr READEND; ret ")
    with pytest.raises(ValueError, match="ReadEnd does not follow"):
        asmopt.string_result_reuse(code(f"{file}call far ptr READINTEGER; {store}push ax; push bx; push cx; call far ptr F; ret "))


def test_a_long_field_sum_stored_in_the_object_still_held() -> None:
    held = "les di,dword ptr [bp-4]; {} dx,word ptr es:[di+26]; {} ax,word ptr es:[di+28]; mov word ptr es:[di+30],dx; mov word ptr es:[di+32],ax; ret "
    lines = code("mov dx,word ptr es:[di+26]; mov ax,word ptr es:[di+28]; " + held.format("add", "adc"))
    assert asmopt.long_add_fields(lines) == code(
        "mov ax,word ptr es:[di+26]; mov dx,word ptr es:[di+28]; les di,dword ptr [bp-4]; add ax,word ptr es:[di+26]; "
        "adc dx,word ptr es:[di+28]; mov word ptr es:[di+30],ax; mov word ptr es:[di+32],dx; ret ")


def test_a_field_pointer_before_its_own_object(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(asmopt, "CALLEE_PUSHES", {"F": ["P", "p", "P", "p"]})
    monkeypatch.setattr(asmopt, "REF_CALLEES", {})
    lines = code("les di,dword ptr [bp+6]; push word ptr es:[di+14]; push word ptr es:[di+12]; push es; push di; call far ptr F; ret ")
    assert asmopt.far_field_args(lines) == code(
        "les di,dword ptr [bp+6]; les di,dword ptr es:[di+12]; push es; push di; les di,dword ptr [bp+6]; push es; push di; call far ptr F; ret ")


def test_a_byte_selector_is_compared_in_al() -> None:
    lines = code("mov al,byte ptr [bp+6]; mov ah,0; mov bx,ax; cmp bx,7; ja @1@9; shl bx,1; jmp word ptr cs:@1@C1[bx]; ret ")
    assert asmopt.switch_dispatch(lines)[:7] == code(
        "mov al,byte ptr [bp+6]; cmp al,7; ja @1@9; xor ah,ah; mov bx,ax; shl bx,1; jmp word ptr cs:@1@C1[bx]")


def test_an_indexed_field_table_scales_the_index_first() -> None:
    held = "les bx,dword ptr [bp+6]; "
    tail = "shl dx,8; add ax,dx; add ax,-256; pop es; pop bx; push word ptr es:[bx+684]; push ax; call far ptr F; ret "
    lines = code(f"{held}mov ax,word ptr es:[bx+682]; push bx; push es; {held}mov dx,word ptr es:[bx+686]; {tail}")
    assert asmopt.spilled_element(lines) == code(
        f"{held}mov ax,word ptr es:[bx+686]; shl ax,8; les bx,dword ptr es:[bx+682]; add bx,ax; add bx,65280; push es; push bx; call far ptr F; ret ")
    other = code(f"les bx,dword ptr [bp+10]; mov ax,word ptr es:[bx+682]; push bx; push es; {held}mov dx,word ptr es:[bx+686]; {tail}")
    assert asmopt.spilled_element(other) == other


def test_a_frame_string_takes_the_index_register_before_an_object_field() -> None:
    field = "mov ax,word ptr [bp+6]; add ax,386; push word ptr [bp+8]; push ax; call far ptr F; ret "
    assert asmopt.local_reference(code("push ss; lea ax,word ptr [bp-256]; push ax; " + field)) == code(
        "lea bx,word ptr [bp-256]; push ss; push bx; " + field)
    plain = code("push ss; lea ax,word ptr [bp-256]; push ax; push 255; call far ptr F; ret ; ret ; ret ")
    assert asmopt.local_reference(plain) == plain


def test_a_method_on_an_object_inside_a_held_parameter() -> None:
    lines = code("mov ax,word ptr [bp+6]; add ax,658; push word ptr [bp+8]; push ax; mov di,word ptr es:[di+667]; call dword ptr [di+20]; ret ")
    assert asmopt.embedded_param_call(lines) == code(
        "add di,658; push es; push di; mov di,word ptr es:[di+9]; call dword ptr [di+20]; ret ")


def test_a_case_range_from_zero_compares_with_zero() -> None:
    lines = code("or ax,ax; jl short @1@9; cmp ax,2; jg short @1@9; ret ; @1@9:; ret ")
    assert asmopt.idioms(lines)[0] == "\tcmp\tax,0"
    sign = code("or ax,ax; jl short @1@9; ret ; @1@9:; ret ")
    assert asmopt.idioms(sign) == sign


def test_a_long_element_under_a_word_index_travels_in_bx_cx() -> None:
    lines = code("push si; mov ax,word ptr [bp-2]; shl ax,4; les bx,dword ptr DGROUP:T; add bx,ax; mov ax,word ptr es:[bx+10]; "
                 "mov dx,word ptr es:[bx+8]; mov bx,word ptr [bp-2]; shl bx,4; les si,dword ptr DGROUP:T; add si,bx; "
                 "mov word ptr es:[si+14],ax; mov word ptr es:[si+12],dx; pop si; ret ")
    assert asmopt.element_copy(lines) == code(
        "mov ax,word ptr [bp-2]; shl ax,4; les di,dword ptr DGROUP:T; add di,ax; mov cx,word ptr es:[di+8]; mov bx,word ptr es:[di+10]; "
        "mov ax,word ptr [bp-2]; shl ax,4; les di,dword ptr DGROUP:T; add di,ax; mov word ptr es:[di+12],cx; mov word ptr es:[di+14],bx; ret ")


def test_a_long_result_stored_in_a_table_waits_in_bx_cx() -> None:
    lines = code("call far ptr F; push ax; mov ax,word ptr [bp-3]; shl ax,2; mov cx,ax; les di,dword ptr DGROUP:T; add di,cx; "
                 "mov word ptr es:[di+2],dx; pop ax; mov word ptr es:[di],ax; ret ")
    assert asmopt.long_value_first(lines) == code(
        "call far ptr F; mov cx,ax; mov bx,dx; mov ax,word ptr [bp-3]; shl ax,2; mov dx,ax; les di,dword ptr DGROUP:T; add di,dx; "
        "mov word ptr es:[di],cx; mov word ptr es:[di+2],bx; ret ")
