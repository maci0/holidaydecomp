"""Single asmopt.py rules on short instruction lists: what each rewrites, and what it leaves alone."""

import re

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
    "record_elements": ("les bx,dword ptr [bp-8]; mov al,byte ptr es:[bx]; push ax; call far ptr F; cbw; imul ax,ax,44; les bx,dword ptr [bp-4]; "
                        "add bx,ax; push es; les si,dword ptr [bp-8]; mov al,byte ptr es:[si+20]; mov ah,0; shl ax,2; add bx,ax; pop es; "
                        "push word ptr es:[bx+84]; ret ",
                        "les bx,dword ptr [bp-8]; mov al,byte ptr es:[bx+20]; mov ah,0; shl ax,2; push ax; les bx,dword ptr [bp-8]; "
                        "mov al,byte ptr es:[bx]; push ax; call far ptr F; cbw; imul ax,ax,44; les bx,dword ptr [bp-4]; add bx,ax; pop ax; add bx,ax; "
                        "push word ptr es:[bx+84]; ret "),
    "table_elements": ("@1@1:; mov al,byte ptr DGROUP:K; cbw; imul ax,ax,40; mov dx,word ptr DGROUP:I; shl dx,2; add ax,dx; mov bx,ax; "
                       "mov word ptr DGROUP:T[bx+2],0; ret ",
                       "@1@1:; mov ax,word ptr DGROUP:I; shl ax,2; mov dx,ax; mov al,byte ptr DGROUP:K; cbw; imul bx,ax,40; add bx,dx; "
                       "mov word ptr DGROUP:T[bx+2],0; ret "),
    "swapped_long": ("mov dx,word ptr [bp+4]; mov ax,word ptr [bp+6]; sub dx,word ptr DGROUP:B; sbb ax,word ptr DGROUP:B+2; push ax; push dx; "
                     "call far ptr LONG_PRODUCT; ret ",
                     "mov ax,word ptr [bp+4]; mov dx,word ptr [bp+6]; sub ax,word ptr DGROUP:B; sbb dx,word ptr DGROUP:B+2; push dx; push ax; "
                     "call far ptr LONG_PRODUCT; ret "),
    "far_factors": ("les bx,dword ptr [bp-8]; mov cx,word ptr es:[bx+14]; mov bx,word ptr es:[bx+12]; les si,dword ptr DGROUP:R; "
                    "mov dx,word ptr es:[si+32]; mov ax,word ptr es:[si+30]; call far ptr F_LXMUL@",
                    "les bx,dword ptr [bp-8]; mov ax,word ptr es:[bx+12]; mov dx,word ptr es:[bx+14]; les bx,dword ptr DGROUP:R; "
                    "mov cx,word ptr es:[bx+30]; mov bx,word ptr es:[bx+32]; call far ptr F_LXMUL@"),
    "left_before_pointer": ("les di,dword ptr DGROUP:R; mov ax,word ptr DGROUP:T; mov dx,word ptr DGROUP:T+2; mov cx,word ptr es:[di+26]; "
                            "mov bx,word ptr es:[di+28]; call far ptr F_LDIV@",
                            "mov ax,word ptr DGROUP:T; mov dx,word ptr DGROUP:T+2; les di,dword ptr DGROUP:R; mov cx,word ptr es:[di+26]; "
                            "mov bx,word ptr es:[di+28]; call far ptr F_LDIV@"),
    "held_divisor": ("push word ptr es:[di+6]; les di,dword ptr [bp-4]; imul ax,word ptr es:[di+16],100; pop cx; cwd; idiv cx; "
                     "mov word ptr DGROUP:G,ax; les di,dword ptr [bp-4]; mov dx,word ptr es:[di+5]; ret ",
                     "mov cx,word ptr es:[di+6]; les di,dword ptr [bp-4]; imul ax,word ptr es:[di+16],100; cwd; idiv cx; "
                     "mov word ptr DGROUP:G,ax; mov dx,word ptr es:[di+5]; ret "),
    "global_compared_first": ("les di,dword ptr DGROUP:R; mov ax,word ptr es:[di+26]; mov dx,word ptr es:[di+28]; cmp dx,word ptr DGROUP:G+2; "
                              "jl short @1@1; jg short @1@2; cmp ax,word ptr DGROUP:G; ja short @1@2; @1@1:; ret ",
                              "mov ax,word ptr DGROUP:G; mov dx,word ptr DGROUP:G+2; les di,dword ptr DGROUP:R; cmp dx,word ptr es:[di+28]; "
                              "jg short @1@1; jl short @1@2; cmp ax,word ptr es:[di+26]; jb short @1@2; @1@1:; ret "),
    "unspilled_with": ("les di,dword ptr DGROUP:R; mov word ptr [bp-4],di; mov word ptr [bp-2],es; push word ptr DGROUP:R+2; ret ",
                       "les di,dword ptr DGROUP:R; push word ptr DGROUP:R+2; ret "),
    "pretested_loops": ("mov ax,word ptr DGROUP:H; mov dx,word ptr DGROUP:H+2; jmp short @1@4; @1@2:; call far ptr F; les bx,dword ptr DGROUP:P; "
                        "mov ax,word ptr es:[bx]; mov dx,word ptr es:[bx+2]; @1@4:; mov word ptr DGROUP:P,ax; mov word ptr DGROUP:P+2,dx; "
                        "mov ax,word ptr DGROUP:P; or ax,word ptr DGROUP:P+2; jne short @1@2; ret ",
                        "mov ax,word ptr DGROUP:H; mov dx,word ptr DGROUP:H+2; mov word ptr DGROUP:P,ax; mov word ptr DGROUP:P+2,dx; @1@4:; "
                        "mov ax,word ptr DGROUP:P; or ax,word ptr DGROUP:P+2; je @1@4o; call far ptr F; les bx,dword ptr DGROUP:P; "
                        "mov ax,word ptr es:[bx]; mov dx,word ptr es:[bx+2]; mov word ptr DGROUP:P,ax; mov word ptr DGROUP:P+2,dx; jmp @1@4; "
                        "@1@4o:; ret "),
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


def test_a_jump_over_a_nested_switch_keeps_reaching_its_arms_end() -> None:
    body = code("jmp word ptr cs:T[bx]; @1@1:; je @1@2; jmp @1@7; @1@2:; jmp word ptr cs:U[bx]; @1@3:; mov ax,1; jmp @1@6; @1@4:; mov ax,2; "
                "@1@6:; mov cx,1; @1@7:; jmp @1@9; @1@8:; mov ax,3; @1@9:; ret ")
    tables = ["T\tlabel\tword", "\tdw\t@1@1", "\tdw\t@1@8", "U\tlabel\tword", "\tdw\t@1@3", "\tdw\t@1@4"]
    at = body.index("@1@7:")
    assert not asmopt.passes_arm(body + tables, 3, at)
    assert asmopt.passes_arm(body + tables, 3, len(body))
    assert asmopt.passes_arm(body + tables, body.index("@1@3:"), at)
    for rule in (asmopt.switch_tail_copies, asmopt.switch_dispatch):
        assert "\tjmp\t@1@7" in rule(body + tables)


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
    case = code("sub ax,2; cmp ax,78; ja @1@9; mov bx,ax; shl bx,1; jmp word ptr cs:T[bx]; @1@9:; ret ")
    assert asmopt.subtract_order(case) == case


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


def test_a_computed_row_index_is_multiplied_into_the_index_register() -> None:
    lines = code("sub ax,40; mov di,ax; imul di,di,18; mov ax,word ptr DGROUP:T[di]; ret ")
    assert asmopt.idioms(lines) == code("sub ax,40; imul di,ax,18; mov ax,word ptr DGROUP:T[di]; ret ")


def test_a_pointer_is_loaded_again_after_the_jumps_of_an_or() -> None:
    lines = code("les di,dword ptr [bp+6]; cmp word ptr es:[di+36],0; je short @1@9; mov al,byte ptr [bp+10]; "
                 "cmp byte ptr es:[di+388],al; je short @1@20; @1@9:; les di,dword ptr [bp+6]; mov byte ptr es:[di+388],1; @1@20:; ret ")
    assert asmopt.reload_pass(lines) == lines


def test_an_object_constructor_takes_its_vmt_offset_in_di() -> None:
    lines = code("push 9; call far ptr OBJECTINIT; or al,al; je short @1@9; push 9; call far ptr OBJECTDONE; @1@9:; ret ")
    assert asmopt.object_lifetime(lines) == code(
        "mov di,9; call far ptr OBJECTINIT; je short @1@9; mov di,9; call far ptr OBJECTDONE; @1@9:; ret ")


def test_a_far_call_inside_the_segment_may_compute_a_long_operand(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(asmopt, "CALLEE_PUSHES", {"F": ["l"]})
    lines = code("push dx; push ax; push word ptr [bp-2]; push cs; call near ptr F; push dx; push ax; call far ptr LONG_DIFFERENCE; ret ")
    assert asmopt.long_right_first(lines) == code(
        "push dx; push ax; push word ptr [bp-2]; push cs; call near ptr F; pop cx; pop bx; sub ax,cx; db 1Bh,0D3h; ret ")


def test_the_parameters_of_a_routine_that_returns_a_pointer_are_known() -> None:
    source = asmopt.canonical("void *New(uint8_t *Text, int Size, void *Self)\n{\n}\n")
    assert asmopt.pointer_slots(source)["NEW"] == {6, 12}


def test_names_longer_than_borlands_significant_length_are_cut() -> None:
    long = "TOPTIONSTRACK6SELECTIONTOGGLE__ACTIVATE"
    assert asmopt.significant_names([f"{long}\tproc\tfar", f"   ;\t{long}"]) == [f"{long[:32]}\tproc\tfar", f"   ;\t{long}"]


def test_two_zero_words_side_by_side_are_two_fields() -> None:
    store = "\tmov\tword ptr es:[di+{}],{}"
    assert asmopt.field_zero([store.format(4, 0), store.format(6, 0), "\tret\t"]) == [
        "\txor\tax,ax", store.format(4, "ax"), "\txor\tax,ax", store.format(6, "ax"), "\tret\t"]
    longint = [store.format(4, 5), store.format(6, 0), "\tret\t"]
    assert asmopt.field_zero(longint) == longint


def test_long_field_difference_moves_to_ax_dx() -> None:
    borland = ["\tmov\tdx,word ptr es:[di+44]", "\tmov\tax,word ptr es:[di+46]", "\tsub\tdx,word ptr es:[di+52]",
               "\tsbb\tax,word ptr es:[di+54]", "\tmov\tword ptr es:[di+44],dx", "\tmov\tword ptr es:[di+46],ax", "\tret\t"]
    swap = {"ax": "dx", "dx": "ax"}
    assert asmopt.long_field_names(borland) == [re.sub(r"\b(ax|dx)\b", lambda m: swap[m[1]], x) for x in borland]
    local = [x.replace("es:[di+", "[bp-") for x in borland]
    assert asmopt.long_field_names(local) == local


def test_a_word_subtracted_from_ax_stays_in_bx() -> None:
    lines = ["\tles\tbx,dword ptr [bp+6]", "\tpush\tword ptr es:[bx+4]", "\tmov\tbx,ax", "\tmov\tax,word ptr X", "\tsub\tax,bx", "\tret\t"]
    out = asmopt.rename_bx(lines)
    assert out[0] == "\tles\tdi,dword ptr [bp+6]" and out[2] == "\tmov\tbx,ax" and out[4] == "\tsub\tax,bx"


def test_long_store_of_a_difference_waits_in_cx_bx() -> None:
    lines = ["\tsub\tax,cx", "\tsbb\tdx,bx", "\tpush\tdx", "\tpush\tax", "\tles\tdi,dword ptr T", "\tadd\tdi,dx", "\tpop\tax", "\tpop\tdx",
             "\tmov\tword ptr es:[di],ax", "\tmov\tword ptr es:[di+2],dx", "\tret\t"]
    assert asmopt.long_value_first(lines) == [*lines[:2], "\tmov\tcx,ax", "\tmov\tbx,dx", *lines[4:6],
                                              "\tmov\tword ptr es:[di],cx", "\tmov\tword ptr es:[di+2],bx", "\tret\t"]


def test_division_leaves_the_pointer_in_es_di() -> None:
    lines = ["\tles\tdi,dword ptr [bp+6]", "\tcwd\t", "\tidiv\tword ptr es:[di+19]", "\tpush\tax"]
    assert asmopt._es_di_holds(lines, 4, 6)
    assert not asmopt._es_di_holds([*lines, "\tcall\tfar ptr F"], 5, 6)


def test_a_far_return_address_is_no_argument(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(asmopt, "CALLEE_PUSHES", {"F": ["P", "p", "W"]})
    monkeypatch.setattr(asmopt, "REF_CALLEES", {"F": {2}})
    lines = ["\tpush\tword ptr [bp+8]", "\tpush\tword ptr [bp+6]", "\tpush\tax", "\tpush\tcs", "\tcall\tnear ptr F"]
    assert asmopt._named_value(lines, 2)


def test_an_object_passed_by_value_is_two_words(monkeypatch: pytest.MonkeyPatch) -> None:
    pushes = asmopt.callee_pushes("extern void far * far pascal MAKE(TObject Owner, unsigned char Alloc, void far *Vmt);")
    assert pushes == {"MAKE": ["L", "l", "w", "P", "p"]}
    monkeypatch.setattr(asmopt, "CALLEE_PUSHES", pushes)
    monkeypatch.setattr(asmopt, "REF_CALLEES", {"MAKE": set()})
    lines = code("push word ptr [bp+8]; push word ptr [bp+6]; push ax; push seg V; push offset V; call far ptr MAKE; ret ")
    assert asmopt._named_value(lines, 2)
    monkeypatch.setattr(asmopt, "REF_CALLEES", {})
    assert not asmopt._named_value(lines, 2)


def test_a_virtual_call_on_an_array_element_loads_it_once(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(asmopt, "FAR_ARRAYS", {"T"})
    lines = code("push word ptr DGROUP:T+6; push word ptr DGROUP:T+4; les di,dword ptr DGROUP:T+4; les di,dword ptr es:[di]; "
                 "call dword ptr es:[di+48]; ret ")
    assert asmopt.far_args(lines) == code("les di,dword ptr DGROUP:T+4; push es; push di; les di,dword ptr es:[di]; call dword ptr es:[di+48]; ret ")


def test_a_label_before_the_first_switch_is_no_arm() -> None:
    body = code("jmp @1@8; @1@1:; mov al,1; jne @1@2; jmp @1@8; @1@2:; jmp word ptr cs:T[bx]; @1@3:; mov al,2; @1@8:; mov cx,1; jmp @1@9; @1@9:; ret ")
    assert asmopt.switch_tail_copies(body) == body


def test_a_second_field_address_reloads_the_record(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(asmopt, "POINTERS", {6})
    field = "mov ax,word ptr [bp+6]; add ax,{}; push word ptr [bp+8]; push ax; "
    call = "mov di,word ptr es:[di+1696]; call dword ptr [di+16]; ret "
    out = asmopt.far_args(code("les di,dword ptr [bp+6]; " + field.format(535) + field.format(1687) + call))
    assert out == code("les di,dword ptr [bp+6]; db 81h,0C7h,23,2; push es; push di; les di,dword ptr [bp+6]; db 81h,0C7h,151,6; push es; "
                       "push di; mov di,word ptr es:[di+9]; call dword ptr [di+16]; ret ")
    out = asmopt.far_args(code("les di,dword ptr [bp+6]; push ds; push offset DGROUP:B; " + field.format(1687) + call))
    assert out[1:6] == code("mov di,offset DGROUP:B; push ds; push di; les di,dword ptr [bp+6]; db 81h,0C7h,151,6")


def test_a_with_temporary_is_passed_as_a_pointer() -> None:
    stored = "mov word ptr [bp-4],di; mov word ptr [bp-2],es; "
    push = "push word ptr [bp-2]; push word ptr [bp-4]; call far ptr F; "
    out = asmopt.far_args(code(stored + push + push + "ret "))
    assert out == code(stored + "push es; push di; call far ptr F; les di,dword ptr [bp-4]; push es; push di; call far ptr F; ret ")
    words = code(push + "ret ")
    assert asmopt.far_args(words) == words


def test_a_signed_byte_selector_is_reduced_in_al() -> None:
    lines = code("mov al,byte ptr [bp+10]; cbw ; sub ax,16; mov bx,ax; cmp bx,4; ja @1@9; shl bx,1; jmp word ptr cs:@1@C1[bx]; ret ")
    assert asmopt.switch_dispatch(lines)[:5] == [*code("mov al,byte ptr [bp+10]; sub al,16; cmp al,4; ja @1@9"), "\tcbw\t"]


def test_the_arm_after_an_empty_one_reloads_its_pointer() -> None:
    test = "les bx,dword ptr [bp+6]; mov al,byte ptr es:[bx+392]; "
    arm = "cmp al,1; jne @1@9; les bx,dword ptr [bp+6]; mov byte ptr es:[bx],0; @1@9:; ret "
    lines = code(test + "or al,al; je @1@9; " + arm)
    assert asmopt.reload_pass(lines) == lines
    assert len(asmopt.reload_pass(code(test + arm))) == len(code(test + arm)) - 1  # a first arm keeps it


def test_a_table_row_is_formed_from_the_held_record() -> None:
    lines = code("mov ax,word ptr es:[di+23]; mov dx,word ptr [bp-2]; shl dx,8; add ax,dx; sub ax,256; push word ptr es:[di+25]; push ax; "
                 "call far ptr F; ret ")
    assert asmopt.indexed_field_arg(lines)[:4] == code("mov ax,word ptr [bp-2]; shl ax,8; les di,dword ptr es:[di+23]; add di,ax")


def test_a_nested_string_call_is_not_the_arms_own(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(asmopt, "STRING_CALLEES", {"FORMAT"})
    assert asmopt._own_calls(code("call far ptr FORMAT; lea ax,word ptr [bp-258]; push ax; call far ptr DRAW")) == [3]
    assert asmopt._own_calls(code("call far ptr FORMAT; inc ax; push ax; call far ptr DRAW")) == [0, 3]


def test_a_near_call_with_a_pushed_selector_counts_its_arguments(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(asmopt, "CALLEE_PUSHES", {"F": ["P", "p"]})
    lines = code("les di,dword ptr [bp+6]; push word ptr es:[di+499]; push word ptr es:[di+497]; push cs; call near ptr F; ret ")
    assert asmopt.far_field_args(lines) == code("les di,dword ptr [bp+6]; les di,dword ptr es:[di+497]; push es; push di; push cs; "
                                                "call near ptr F; ret ")


def test_near_element_arg_forms_row_addresses_in_di():
    assert asmopt.near_element_arg(code(
        "mov ax,word ptr [bp-2]; shl ax,8; add ax,offset DGROUP:NAMES; push ds; push ax; call far ptr F; ret ")) == code(
        "mov di,word ptr [bp-2]; shl di,8; add di,offset DGROUP:NAMES; push ds; push di; call far ptr F; ret ")
    assert asmopt.near_element_arg(code(
        "mov ax,word ptr [bp-2]; inc ax; shl ax,8; add ax,offset DGROUP:NAMES; push ds; push ax; call far ptr F; ret ")) == code(
        "mov ax,word ptr [bp-2]; inc ax; mov di,ax; shl di,8; add di,offset DGROUP:NAMES; push ds; push di; call far ptr F; ret ")
    assert asmopt.near_element_arg(code(
        "imul ax,word ptr [bp-2],13; lea dx,word ptr [bp-924]; add ax,dx; push ss; push ax; call far ptr F; ret ")) == code(
        "imul di,word ptr [bp-2],13; lea di,word ptr [bp+di-924]; push ss; push di; call far ptr F; ret ")


def test_stacked_field_value_keeps_a_call_result_in_bx_cx_for_a_far_table():
    tail = "les di,dword ptr DGROUP:T; add di,ax; pop ax; pop dx; mov word ptr es:[di],ax; mov word ptr es:[di+2],dx; mov ax,0; mov dx,0; ret "
    held = asmopt.stacked_field_value(code("call far ptr F; push dx; push ax; mov ax,word ptr [bp-2]; shl ax,2; " + tail))
    assert held[1:3] == code("mov cx,ax; mov bx,dx") and not any("pop" in x for x in held)
    stacked = code("sbb dx,0; push dx; push ax; mov ax,word ptr [bp-2]; shl ax,2; " + tail)
    assert asmopt.stacked_field_value(stacked) == stacked


def test_string_compare_answers_in_the_zero_flag():
    assert asmopt.object_lifetime(code("call far ptr PSTRDIFFER; or al,al; je short @1")) == code(
        "call far ptr PSTRDIFFER; je short @1")


def test_long_field_names_covers_a_difference_of_globals():
    assert asmopt.long_field_names(code(
        "mov dx,word ptr DGROUP:B; mov ax,word ptr DGROUP:B+2; sub dx,word ptr DGROUP:A; sbb ax,word ptr DGROUP:A+2; "
        "mov word ptr DGROUP:C,dx; mov word ptr DGROUP:C+2,ax; mov ax,0; mov dx,0; ret ")) == code(
        "mov ax,word ptr DGROUP:B; mov dx,word ptr DGROUP:B+2; sub ax,word ptr DGROUP:A; sbb dx,word ptr DGROUP:A+2; "
        "mov word ptr DGROUP:C,ax; mov word ptr DGROUP:C+2,dx; mov ax,0; mov dx,0; ret ")


def test_arm_ends_marker_leaves_no_instruction():
    out = asmopt.rewrite_proc(code("mov word ptr [bp-2],1; call far ptr F; mov cx,28712; leave; ret "), set(), set())
    assert any("far ptr F" in x for x in out) and not any("cx" in x for x in out)


def test_arm_ends_past_source_line_4095_is_a_negative_constant():
    assert asmopt.arm_ends(code("mov cx,-32553; leave; ret ")) == code("leave; ret ")
    assert asmopt.arm_ends(code("jne short @1@50; mov cx,-32553; jmp short Done; @1@50:; ret "))[0] == code("jne OVER32983_4")[0]


def test_arm_ends_before_a_goto_keeps_the_jump_over_it():
    out = asmopt.arm_ends(code("jne short @1@50; mov cx,28712; jmp short Done; @1@50:; call far ptr F "))
    assert out == code("jne OVER28712_4; jmp short Done; OVER28712_4:; @1@50:; call far ptr F ")
    assert asmopt.jump_to_next(asmopt.collapse_branches(out))[:2] == code("jne OVER28712_4; jmp Done ")


def test_two_empty_arms_get_labels_of_their_own():
    arm = "jne short @1@{0}; mov cx,2871{0}; jmp short Done; @1@{0}:; "
    out = asmopt.arm_ends(code(arm.format(1) + arm.format(2) + "Done:; ret "))
    labels = [x for x in out if x.startswith("OVER")]
    assert len(labels) == 2 == len(set(labels))


def test_long_low_word_masks_both_halves():
    out = asmopt.long_low_word(code("push word ptr [bp+8]; push word ptr [bp+6]; call far ptr LONG_LOW_WORD "))
    assert out == code("mov ax,word ptr [bp+6]; mov dx,word ptr [bp+8]; and ax,0FFFFh; db 81h,0E2h,0,0 ")


def test_a_loop_from_zero_clears_ax():
    entry = "mov word ptr [bp-2],{}; mov ax,word ptr [bp-2]; cmp ax,word ptr [bp-4]; jg short @1; inc cx; @1:; ret "
    assert asmopt.for_entry(code(entry.format(0)))[:4] == code("xor ax,ax; cmp ax,word ptr [bp-4]; jg short @1; mov word ptr [bp-2],ax")
    assert asmopt.for_entry(code(entry.format(2)))[0] == "\tmov\tax,2"


def test_a_one_label_switch_leaves_for_the_next_statement():
    lines = code("mov al,byte ptr [bp-1]; mov ah,0; or ax,ax; je short @1@1; jmp @1@2; @1@1:; call far ptr F; @1@2:; "
                 "mov byte ptr [bp-2],0; ret ")
    assert asmopt.uncross(lines) == lines


def test_a_field_of_the_enclosing_frame_is_passed_through_ss(monkeypatch):
    monkeypatch.setattr(asmopt, "CALLEE_PUSHES", {"F": ["P", "p"]}, raising=False)
    monkeypatch.setattr(asmopt, "REF_CALLEES", {}, raising=False)
    push = "mov di,word ptr [bp+4]; push word ptr ss:[di+8]; push word ptr ss:[di+6]; call far ptr F; ret "
    assert asmopt.far_field_args(code(push)) == code(
        "mov di,word ptr [bp+4]; les di,dword ptr ss:[di+6]; push es; push di; call far ptr F; ret ")


def test_a_first_field_is_read_through_the_held_pointer():
    held = "push si; les bx,dword ptr [bp+6]; push es; les si,dword ptr [bp+{}]; mov ax,word ptr [bp+14]; sub ax,word ptr es:[si]; pop es; " \
           "mov word ptr es:[bx+59],ax; pop si; ret "
    assert asmopt.first_field(code(held.format(6))) == code(
        "les bx,dword ptr [bp+6]; mov ax,word ptr [bp+14]; sub ax,word ptr es:[bx]; mov word ptr es:[bx+59],ax; ret ")
    assert asmopt.first_field(code(held.format(10))) == code(held.format(10))  # another record


def test_a_long_difference_tested_for_zero_is_formed_in_dx_ax():
    lines = "mov ax,word ptr es:[di+42]; mov dx,word ptr es:[di+40]; sub dx,word ptr es:[di+36]; sbb ax,word ptr es:[di+38]; or dx,ax; je @1; {}@1:; ret "
    assert asmopt.long_test(code(lines.format(""))) == code(
        "mov ax,word ptr es:[di+40]; mov dx,word ptr es:[di+42]; sub ax,word ptr es:[di+36]; sbb dx,word ptr es:[di+38]; "
        "db 09h,0D0h; je @1; @1:; ret ")
    used = code(lines.format("mov cx,dx; "))
    assert asmopt.long_test(used) == used


def test_three_times_a_value_is_shifted_through_si():
    assert asmopt.scale_by_six(code("imul ax,word ptr es:[di+6],3; ret ")) == code(
        "mov ax,word ptr es:[di+6]; mov si,ax; shl ax,1; db 01h,0F0h; ret ")


def test_the_two_values_of_a_condition_share_their_store():
    lines = code("cmp ax,dx; jne short @1@1; mov al,0; jmp short @1@2; @1@1:; mov al,1; @1@2:; les bx,dword ptr [bp+6]; "
                 "mov byte ptr es:[bx+61],al; @1@3:; ret ")
    assert asmopt.uncross(lines) == lines


def test_a_frame_long_compared_with_a_field_loads_the_pointer_between():
    out = asmopt.long_right_first(code(
        "les bx,dword ptr [bp+6]; push word ptr es:[bx+46]; push word ptr es:[bx+44]; push word ptr [bp-8]; push word ptr [bp-10]; "
        "call far ptr LONG_EQUAL; or al,al; je short @1; mov cl,0; @1:; ret "))
    assert out[:7] == code("mov ax,word ptr [bp-10]; mov dx,word ptr [bp-8]; les bx,dword ptr [bp+6]; cmp dx,word ptr es:[bx+46]; "
                           "jne @1; cmp ax,word ptr es:[bx+44]; jne @1")


def test_a_byte_field_after_its_records_string_reloads_the_pointer(monkeypatch):
    monkeypatch.setattr(asmopt, "POINTERS", {6})
    monkeypatch.setattr(asmopt, "CALLEE_PUSHES", {"SYSDELETE": ["P", "p", "w", "w"]}, raising=False)
    out = asmopt.far_args(code(
        "les di,dword ptr [bp+6]; cmp byte ptr es:[di+273],0; mov ax,word ptr [bp+6]; add ax,17; push word ptr [bp+8]; push ax; "
        "mov al,byte ptr es:[di+273]; mov ah,0; push ax; push 1; call far ptr SYSDELETE; ret "))
    assert out[2:7] == code("db 81h,0C7h,17,0; push es; push di; les di,dword ptr [bp+6]; mov al,byte ptr es:[di+273]")


def test_enclosing_local_forms_the_offset_in_di():
    body = code("push ss; mov ax,word ptr [bp+4]; sub ax,256; push ax; ret ")
    assert asmopt.enclosing_local(body) == code("mov di,word ptr [bp+4]; add di,65280; push ss; push di; ret ")
    parameter = code("push ds; mov ax,word ptr [bp+4]; sub ax,256; push ax; ret ")
    assert asmopt.enclosing_local(parameter) == parameter


def test_enclosing_self_is_loaded_once_while_es_bx_holds_it():
    load, read = "mov bx,word ptr [bp+4]; les bx,dword ptr ss:[bx+6]; ", "mov al,byte ptr es:[bx+492]; mov ah,0; shl ax,8; "
    body = code(f"{load}{read}{load}les bx,dword ptr es:[bx+506]; ret ")
    assert asmopt.enclosing_self_reload(body) == code(f"{load}{read}les bx,dword ptr es:[bx+506]; ret ")
    for clobber in ("les bx,dword ptr [bp-4]; ", "call far ptr F; ", "@1@2:; "):
        body = code(f"{load}{clobber}{load}ret ")
        assert asmopt.enclosing_self_reload(body) == body


def test_row_pointer_element_forms_the_row_offset_first():
    body = code("mov bx,word ptr [bp-2]; shl bx,2; mov ax,word ptr DGROUP:T[bx]; mov dx,word ptr [bp-4]; shl dx,8; add ax,dx; "
                "push word ptr DGROUP:T[bx+2]; push ax; ret ")
    assert asmopt.row_pointer_element(body) == code(
        "mov ax,word ptr [bp-4]; shl ax,8; mov bx,word ptr [bp-2]; shl bx,2; les bx,dword ptr DGROUP:T[bx]; add bx,ax; push es; push bx; ret ")


def test_a_byte_kept_in_si_goes_to_bl():
    body = code("push si; call far ptr F; mov si,ax; mov ax,word ptr [bp-2]; les bx,dword ptr [bp-6]; add bx,ax; mov byte ptr es:[bx],`\x10; "
                "pop si; ret ")
    assert asmopt.value_in_si(body) == code(
        "call far ptr F; mov bl,al; mov ax,word ptr [bp-2]; les di,dword ptr [bp-6]; add di,ax; mov byte ptr es:[di],bl; ret ")


@pytest.mark.parametrize(("offset", "printed"), [(2134, "2134"), (0x8066, "-32666")])
def test_code_literal_takes_offsets_borland_prints_signed(offset, printed):
    body = code(f"xor ax,ax; or ax,{printed}; push cs; push ax; call far ptr F; ret ")
    assert asmopt.code_literal(body) == code(f"mov di,{offset}; push cs; push di; call far ptr F; ret ")


QUEUE = "dword ptr DGROUP:QUEUE"


def test_a_row_copied_to_another_row_travels_in_bx_cx_also_for_other_row_sizes():
    out = asmopt.element_copy(code(
        f"push si; imul ax,ax,284; les bx,{QUEUE}; add bx,ax; mov ax,word ptr es:[bx+2]; mov dx,word ptr es:[bx]; mov bx,word ptr [bp-4]; "
        f"imul bx,bx,284; les si,{QUEUE}; add si,bx; mov word ptr es:[si+2],ax; mov word ptr es:[si],dx; pop si; ret "))
    assert out == code(
        f"imul ax,ax,284; les di,{QUEUE}; add di,ax; mov cx,word ptr es:[di]; mov bx,word ptr es:[di+2]; mov ax,word ptr [bp-4]; "
        f"imul ax,ax,284; les di,{QUEUE}; add di,ax; mov word ptr es:[di],cx; mov word ptr es:[di+2],bx; ret ")


def test_a_word_copied_between_rows_waits_in_dx():
    copy = f"mov {{}},word ptr es:[di+4]; imul {{}},word ptr [bp-4],284; les di,{QUEUE}; add di,{{}}; mov word ptr es:[di+4],{{}}; "
    assert asmopt.word_element_copy(code(copy.format("ax", "dx", "dx", "ax") + "ret ")) == code(copy.format("dx", "ax", "ax", "dx") + "ret ")
    used = code(copy.format("ax", "dx", "dx", "ax") + "push ax; ret ")
    assert asmopt.word_element_copy(used) == used


def test_the_low_word_of_a_long_sum_moves_to_dx_before_the_row():
    out = asmopt.word_element_copy(code(
        f"adc dx,bx; imul dx,word ptr DGROUP:N,284; les di,{QUEUE}; add di,dx; mov word ptr es:[di+16],ax; ret "))
    assert out == code(
        f"adc dx,bx; mov dx,ax; imul ax,word ptr DGROUP:N,284; les di,{QUEUE}; add di,ax; mov word ptr es:[di+16],dx; ret ")


def test_a_row_picked_by_a_remainder_is_passed_from_di():
    row = "idiv cx; imul dx,dx,145; add dx,offset DGROUP:PATHS; push ds; push dx; "
    assert asmopt.remainder_row(code("cwd; " + row + "call far ptr F; ret ")) == code(
        "cwd; idiv cx; xchg dx,ax; imul di,ax,145; add di,offset DGROUP:PATHS; push ds; push di; call far ptr F; ret ")
    kept = code("cwd; " + row + "push ax; ret ")
    assert asmopt.remainder_row(kept) == kept


@pytest.mark.parametrize(("use", "moved"), [("add word ptr [bp-2],bx", False), ("add di,bx", False), ("mov al,byte ptr DGROUP:T[bx]", True)])
def test_only_an_address_is_scaled_in_bx(use, moved):
    out = asmopt.index_order(code(f"shl ax,5; mov bx,ax; {use}; mov ax,0; ret "))
    assert (out[0] == "\tmov\tbx,ax") == moved


def test_a_jump_table_ends_the_life_of_every_register_but_its_index():
    lines = code("jmp word ptr cs:@1@C9[di]; @1@4:; mov cx,1; mov dx,2; ret ")
    assert asmopt.dead(lines, 0, {"cx", "dx"}) and not asmopt.dead(lines, 0, {"di"})
    assert not asmopt.dead(code("jmp word ptr cs:@1@C9[di]; @1@4:; push cx; ret "), 0, {"cx"})


def test_a_long_argument_has_its_low_word_in_ax():
    text = "mov {0},word ptr [bp-2]; mov {1},word ptr [bp-4]; add {1},word ptr [bp+6]; adc {0},word ptr [bp+8]; push {0}; push {1}; call far ptr F; ret "
    assert asmopt.long_argument_names(code(text.format("ax", "dx"))) == code(text.format("dx", "ax"))


def test_a_long_function_result_is_tested_with_delphis_or():
    assert asmopt.long_test(code("call far ptr F; or ax,dx; jne L; ret ")) == code("call far ptr F; db 09h,0D0h; jne L; ret ")
    pointer = code("mov ax,word ptr [bp-4]; or ax,dx; jne L; ret ")
    assert asmopt.long_test(pointer) == pointer


def test_the_right_operand_of_two_inline_abs_waits_in_bx_cx(monkeypatch):
    monkeypatch.setattr(asmopt, "CALLEE_PUSHES", {"LONG_ABS": ["word", "word"]})
    out = asmopt.long_abs(asmopt.long_right_first(code(
        "push word ptr [bp-2]; push word ptr [bp-4]; call far ptr LONG_ABS; push dx; push ax; push word ptr [bp-6]; push word ptr [bp-8]; "
        "call far ptr LONG_ABS; push dx; push ax; call far ptr LONG_SUM; ret ")))
    assert "\tpop\tcx" not in out
    first = out.index("\tmov\tcx,ax")
    assert out[first + 1:first + 4] == code("mov bx,dx; mov ax,word ptr [bp-8]; mov dx,word ptr [bp-6]") and out[-3:] == code("add ax,cx; adc dx,bx; ret ")


LONG_LOOP = ("call far ptr F; mov word ptr [bp-6],dx; mov word ptr [bp-8],ax; mov ax,word ptr [bp-6]; mov dx,word ptr [bp-8]; "
             "cmp ax,word ptr [bp-2]; jg short @1@9; jne short @1@3; cmp dx,word ptr [bp-4]; ja short @1@9; @1@3:; call far ptr G; "
             "mov ax,word ptr [bp-6]; mov dx,word ptr [bp-8]; cmp ax,word ptr [bp-2]; jne short @1@5; cmp dx,word ptr [bp-4]; je short @1@9; "
             "@1@5:; add word ptr [bp-8],1; adc word ptr [bp-6],0; jmp {}; @1@9:; ret ")


def test_a_for_loop_on_a_long_stores_its_start_after_the_test_and_steps_at_its_head():
    assert asmopt.long_loops(code(LONG_LOOP.format("@1@3"))) == code(
        "call far ptr F; cmp dx,word ptr [bp-2]; jg @1@9; jl @1@3@for; cmp ax,word ptr [bp-4]; ja @1@9; @1@3@for:; mov word ptr [bp-8],ax; "
        "mov word ptr [bp-6],dx; jmp @1@3t; @1@3n:; add word ptr [bp-8],1; adc word ptr [bp-6],0; @1@3t:; call far ptr G; "
        "mov ax,word ptr [bp-8]; mov dx,word ptr [bp-6]; cmp dx,word ptr [bp-2]; jne @1@3n; cmp ax,word ptr [bp-4]; jne @1@3n; @1@9:; ret ")
    other = code(LONG_LOOP.format("@1@7"))
    assert asmopt.long_loops(other) == other


def test_the_test_of_a_long_for_loop_keeps_its_jump_order():
    lines = code("cmp dx,word ptr [bp-2]; jg @1@9; jl {0}; cmp ax,word ptr [bp-4]; ja @1@9; {0}:; mov word ptr [bp-8],ax; ret ".format("@1@3@for"))
    assert asmopt.long_compare_order(lines) == lines
    assert asmopt.long_compare_order([x.replace("@for", "") for x in lines])[1] == "\tjl\t@1@3"


def test_a_long_condition_keeps_its_jump_order():
    lines = code("cmp dx,0; jg @1@9; jl @compare@1; cmp ax,2; jae @1@9; @compare@1:; mov ax,word ptr [bp-8]; ret ")
    assert asmopt.long_compare_order(lines) == lines


def test_a_character_of_a_string_in_a_table_of_pointers_is_indexed_last():
    column = f"mov ax,word ptr [bp+4]; imul ax,ax,284; les {{0}},{QUEUE}; add {{0}},ax; mov ax,word ptr es:[{{0}}+16]; "
    out = asmopt.pointer_table_character(code(
        column.format("bx") + "mov bx,3; cwd ; idiv bx; shl dx,2; mov bx,dx; les bx,dword ptr DGROUP:TABLES[bx]; "
        + column.format("si").replace("ax,ax,284; ", "ax,ax,284; push es; ")
        + "mov cx,3; cwd ; idiv cx; shl ax,8; add bx,ax; add bx,word ptr [bp-258]; pop es; mov al,byte ptr es:[bx]; ret "))
    assert [" ".join(x.split()) for x in out] == [" ".join(x.split()) for x in code(
        "push word ptr [bp-258]; " + column.format("bx") + "cwd ; mov cx,3; idiv cx; shl ax,8; mov si,ax; " + column.format("bx")
        + "cwd ; mov cx,3; idiv cx; xchg dx,ax; mov bx,ax; shl bx,2; les bx,dword ptr DGROUP:TABLES[bx]; add bx,si; pop ax; add bx,ax; "
          "mov al,byte ptr es:[bx]; ret ")]


def test_a_with_pointer_beyond_the_frame_is_not_stored():
    lines = code("enter 10,0; les di,dword ptr [bp+4]; mov word ptr [bp-8],di; mov word ptr [bp-6],es; mov word ptr [bp-10],1; "
                 "mov word ptr es:[di],2; leave; ret ")
    assert asmopt.unstored_with(lines, 6) == code("enter 6,0; les di,dword ptr [bp+4]; mov word ptr [bp-6],1; mov word ptr es:[di],2; leave; ret ")
    assert asmopt.unstored_with(lines, 10) == lines
    with pytest.raises(ValueError, match="FRAME 2 is below"):
        asmopt.unstored_with(lines, 2)


def test_a_word_variable_is_widened_in_dx_before_it_is_stored_as_a_long():
    assert asmopt.widened_store(code("mov ax,word ptr [bp-2]; mov word ptr [bp-4],0; mov word ptr [bp-6],ax; ret ")) == code(
        "mov ax,word ptr [bp-2]; xor dx,dx; mov word ptr [bp-6],ax; mov word ptr [bp-4],dx; ret ")


def test_a_with_pointer_set_in_two_places_stays_in_es_di():
    load = "les di,dword ptr DGROUP:{}; mov word ptr [bp-4],di; mov word ptr [bp-2],es; "
    assert asmopt.with_reload(code(load.format("P") + "les di,dword ptr [bp-4]; call far ptr F; " + load.format("Q") + "les di,dword ptr [bp-4]; ret ")) == code(
        load.format("P") + "call far ptr F; " + load.format("Q") + "ret ")
    other = code(load.format("P") + "mov word ptr [bp-4],ax; les di,dword ptr [bp-4]; ret ")
    assert asmopt.with_reload(other) == other


def test_a_remainder_plus_a_constant_is_formed_in_ax():
    assert asmopt.remainder_operand(code("idiv cx; add dx,2; mov ax,dx; cwd ; idiv bx; ret "))[:3] == code("idiv cx; xchg dx,ax; add ax,2")
    assert asmopt.remainder_operand(code("idiv cx; add dx,2; mov word ptr [bp-2],dx; ret ")) == code(
        "idiv cx; xchg dx,ax; add ax,2; mov word ptr [bp-2],ax; ret ")


def test_an_empty_switch_arm_stays_a_jump_to_the_end():
    lines = code("jmp word ptr cs:@1@C9[bx]; @1@4:; jmp @1@8; @1@5:; call far ptr F; jmp @1@8; @1@8:; call far ptr G; jmp @1@7; @1@7:; ret ")
    assert asmopt.switch_arm_copies(lines) == lines


def test_equal_counts_stored_in_two_words_keep_their_order():
    lines = code("mov word ptr [bp-12],1; mov word ptr [bp-14],1; ret ")
    assert asmopt.long_order(lines) == lines
    zero = code("mov word ptr [bp-12],0; mov word ptr [bp-14],0; ret ")
    assert asmopt.long_order(zero) == [zero[1], zero[0], zero[2]]


def test_a_pushed_argument_belongs_to_the_call_that_pops_it(monkeypatch):
    monkeypatch.setattr(asmopt, "CALLEE_PUSHES", {"INNER": ["w"], "OUTER": ["L", "l", "w"]})
    pushes = "push word ptr [bp-2]; push cs; call near ptr INNER; push ax; call far ptr OUTER; ret "
    assert asmopt._pushed_kinds(code(pushes), 0) == ["L", "l"]
    assert asmopt._pushed_kinds(code(pushes.replace("OUTER", "UNKNOWN")), 0) == []


def test_a_right_operand_held_in_dx_ends_the_hold_on_a_global_pointer():
    lines = code(f"les di,{HEAD}; mov ax,word ptr es:[di+5]; mov dx,ax; mov ax,word ptr es:[di+3]; ret ")
    assert asmopt.global_les_reload(lines) == [*lines[:3], lines[0], *lines[3:]]


def test_a_widened_word_is_the_right_operand_of_a_long_sum():
    out = asmopt.long_right_first(code("push 0; push ax; push word ptr [bp-2]; push word ptr [bp-4]; call far ptr LONG_SUM; ret "))
    assert out == code("xor dx,dx; add ax,word ptr [bp-4]; adc dx,word ptr [bp-2]; ret ")


def test_an_outer_frame_pointer_stays_in_di_and_is_followed_from_the_start():
    outer = "mov di,word ptr [bp+4]; mov di,word ptr ss:[di+4]; "
    read = "mov ax,word ptr ss:[di-2]; "
    assert asmopt.enclosing_frame_kept(code(outer + read + "cmp ax,1; je @1@9; " + outer + read)) == code(outer + read + "cmp ax,1; je @1@9; " + read)
    called = code(outer + read + "call far ptr F; " + outer + read)
    assert asmopt.enclosing_frame_kept(called) == called
    one = "mov di,word ptr [bp+4]; mov al,byte ptr ss:[di-2]; "
    assert asmopt.enclosing_frame_kept(code(one + "mov di,word ptr ss:[di+4]; " + read)) == code(one + outer + read)


INNER = "mov di,word ptr [bp+4]; "  # the enclosing frame


def test_a_nested_routine_passes_its_enclosing_frame_from_di(monkeypatch):
    monkeypatch.setattr(asmopt, "ENCLOSED_CALLEES", {"INNER"})
    call = "call near ptr {}; ret "
    assert asmopt.enclosing_frame_passed(code("push word ptr [bp+4]; " + call.format("INNER"))) == code(INNER + "push di; " + call.format("INNER"))
    held = INNER + "mov ax,word ptr ss:[di+6]; push ax; "
    assert asmopt.enclosing_frame_passed(code(held + "push word ptr [bp+4]; " + call.format("INNER"))) == code(held + "push di; " + call.format("INNER"))
    other = code("push word ptr [bp+4]; " + call.format("OTHER"))
    assert asmopt.enclosing_frame_passed(other) == other


def test_an_enclosing_frame_is_loaded_after_the_left_operand():
    add = "add ax,word ptr ss:[di+6]; ret "
    assert asmopt.enclosing_operand_last(code(INNER + "mov ax,word ptr [bp+8]; " + add)) == code("mov ax,word ptr [bp+8]; " + INNER + add)
    outer = INNER + "mov di,word ptr ss:[di+4]; "
    assert asmopt.enclosing_operand_last(code(outer + "mov ax,word ptr [bp+8]; " + add)) == code("mov ax,word ptr [bp+8]; " + outer + add)


def test_a_long_behind_an_enclosing_pointer_is_added_to_through_one_load():
    pointer = INNER + "les di,dword ptr ss:[di+6]; "
    lines = code(pointer + "mov dx,word ptr es:[di]; mov ax,word ptr es:[di+2]; add dx,word ptr DGROUP:C; adc ax,word ptr DGROUP:C+2; "
                 + pointer + "mov word ptr es:[di],dx; mov word ptr es:[di+2],ax; ret ")
    assert asmopt.enclosing_long_add(lines) == code(
        pointer + "mov ax,word ptr es:[di]; mov dx,word ptr es:[di+2]; add ax,word ptr DGROUP:C; adc dx,word ptr DGROUP:C+2; "
        "mov word ptr es:[di],ax; mov word ptr es:[di+2],dx; ret ")


def test_a_long_in_an_enclosing_frame_is_added_with_its_low_word_in_ax():
    load, store = "mov di,word ptr [bp+4]; ", "word ptr ss:[di-28]"
    high = "word ptr ss:[di-26]"
    want = code(f"{load}mov ax,{store}; mov dx,{high}; add ax,word ptr DGROUP:C; adc dx,word ptr DGROUP:C+2; mov {store},ax; mov {high},dx; ret ")
    for again in ("", load):
        assert asmopt.enclosing_long_add(code(
            f"{load}mov dx,{store}; mov ax,{high}; add dx,word ptr DGROUP:C; adc ax,word ptr DGROUP:C+2; {again}mov {store},dx; mov {high},ax; ret ")) == want


def test_a_frame_word_is_compared_with_one_behind_an_enclosing_pointer():
    pointer = INNER + "les di,dword ptr ss:[di-12]; "
    assert asmopt.enclosing_compare_order(code(pointer + "mov ax,word ptr es:[di]; cmp ax,word ptr [bp-4]; jb @1@9; ret ")) == code(
        "mov ax,word ptr [bp-4]; " + pointer + "cmp ax,word ptr es:[di]; ja @1@9; ret ")


def test_a_byte_result_is_held_in_dl_while_its_element_is_addressed():
    store = "les di,dword ptr [bp-8]; add di,word ptr [bp-4]; mov byte ptr es:[di+5],"
    assert asmopt.byte_index(code("call near ptr F; " + store + "al; ret ")) == code(
        "call near ptr F; mov dl,al; mov ax,word ptr [bp-4]; les di,dword ptr [bp-8]; add di,ax; mov byte ptr es:[di+5],dl; ret ")
    kept = code("call near ptr F; " + store + "al; cmp al,1; je @1@2; ret ")  # AL is read again
    assert asmopt.byte_index(kept) == kept


ELEMENT = "mov di,word ptr [bp-4]; shl di,2; lea ax,word ptr [bp-20]; add di,ax; "


def test_a_long_element_of_a_frame_array_is_compared_in_place():
    assert asmopt.frame_array_index(code(ELEMENT + "cmp word ptr ss:[di+2],0; jl @1@2; jg @1@1; cmp word ptr ss:[di],0; jbe @1@2; @1@1:; @1@2:; ret ")) == code(
        "mov di,word ptr [bp-4]; shl di,2; cmp word ptr [bp+di-18],0; jl @1@2; jg @1@1; cmp word ptr [bp+di-20],0; jbe @1@2; @1@1:; @1@2:; ret ")


def test_a_value_is_loaded_before_the_index_of_its_frame_element():
    index = "mov di,word ptr [bp-4]; shl di,1; "
    address = index + "lea cx,word ptr [bp-20]; add di,cx; mov ax,word ptr [bp-6]; "
    for borland, delphi in (("mov word ptr ss:[di],ax", "mov word ptr [bp+di-20],ax"), ("add ax,word ptr ss:[di]", "add ax,word ptr [bp+di-20]")):
        assert asmopt.frame_array_index(code(address + borland + "; ret ")) == code(f"mov ax,word ptr [bp-6]; {index}{delphi}; ret ")


def test_a_count_and_a_zero_stored_in_two_words_keep_their_order():
    lines = code("mov word ptr [bp-12],1; mov word ptr [bp-14],0; ret ")
    assert asmopt.long_order(lines) == lines


def test_a_dividend_that_takes_bx_moves_the_divisors_address_behind_it():
    dividend = "les bx,dword ptr [bp-8]; mov ax,word ptr es:[bx+26]; mov dx,word ptr es:[bx+28]; push dx; push ax; "
    divisor = "les bx,dword ptr [bp-12]; push word ptr es:[bx+4]; push word ptr es:[bx+2]; "
    assert asmopt.long_div_args(code(divisor + dividend + "call far ptr F_LDIV@; ret ")) == code(
        dividend.removesuffix("push dx; push ax; ")
        + "les bx,dword ptr [bp-12]; mov cx,word ptr es:[bx+2]; mov bx,word ptr es:[bx+4]; call far ptr F_LDIV@; ret ")


def test_a_popped_compare_turns_its_jump():
    for borland, delphi in (("jb", "ja"), ("jae", "jbe"), ("ja", "jb"), ("jbe", "jae"), ("je", "je")):
        assert asmopt.popped_compare(code(f"pop dx; cmp dl,al; {borland} @1@2; ret ")) == code(f"pop dx; cmp al,dl; {delphi} @1@2; ret ")


def test_a_byte_below_zero_is_compared_in_memory():
    assert asmopt.byte_below_zero(code("mov al,byte ptr [bp-1]; mov ah,0; or ax,ax; jb @1@2; ret ")) == code("cmp byte ptr [bp-1],0; jb @1@2; ret ")
    signed = code("mov al,byte ptr [bp-1]; mov ah,0; or ax,ax; jl @1@2; ret ")
    assert asmopt.byte_below_zero(signed) == signed


def test_a_frame_row_is_addressed_in_di_with_its_segment_pushed_first_or_last():
    index = "mov al,byte ptr [bp-137]; cbw ; "
    delphi = code(index + "imul di,ax,44; lea di,word ptr [bp+di-136]; push ss; push di; call far ptr F; ret ")
    row = "imul ax,ax,44; lea dx,word ptr [bp-136]; add ax,dx; "
    assert asmopt.near_element_arg(code("push ss; " + index + row + "push ax; call far ptr F; ret ")) == delphi
    assert asmopt.near_element_arg(code(index + row + "push ss; push ax; call far ptr F; ret ")) == delphi


def test_a_row_behind_a_with_pointer_is_addressed_in_di(monkeypatch):
    monkeypatch.setattr(asmopt, "POINTERS", {-8})
    monkeypatch.setattr(asmopt, "CALLEE_PUSHES", {"F": ["P", "p"]})
    lines = "imul ax,ax,44; mov dx,word ptr [bp-8]; add dx,ax; add dx,78; push word ptr [bp-6]; push dx; call far ptr F; ret "
    assert asmopt.far_args(code(lines)) == code(
        "imul ax,ax,44; les di,dword ptr [bp-8]; add di,ax; db 81h,0C7h,78,0; push es; push di; call far ptr F; ret ")


def test_a_sum_into_a_frame_array_indexed_by_a_byte_field_waits_in_bx_cx():
    node = "les di,dword ptr [bp-8]; "
    borland = ("push dx; push ax; " + node + "mov al,byte ptr es:[di+20]; mov ah,0; shl ax,2; lea dx,word ptr [bp-60]; add ax,dx; mov di,ax; "
               "push word ptr ss:[di+2]; push word ptr ss:[di]; call far ptr LONG_SUM; " + node + "mov di,byte ptr es:[di+20]; shl di,2; "
               "lea cx,word ptr [bp-60]; add di,cx; mov word ptr ss:[di],ax; mov word ptr ss:[di+2],dx; ret ")
    index = "mov cx,ax; mov bx,dx; " + node + "mov al,byte ptr es:[di+20]; xor ah,ah; mov di,ax; shl di,2; "
    assert asmopt.byte_indexed_sum(code(borland)) == code(
        index + "mov ax,word ptr [bp+di-60]; mov dx,word ptr [bp+di-58]; add ax,cx; adc dx,bx; "
        + index + "mov word ptr [bp+di-60],cx; mov word ptr [bp+di-58],bx; ret ")
    assert asmopt.byte_indexed_sum_marked(code("mov bl,byte ptr es:[bx+20]; mov bh,0; ret ")) == code("mov bx,byte ptr es:[bx+20]; ret ")


def test_a_register_multiply_pops_no_arguments(monkeypatch):
    monkeypatch.setattr(asmopt, "CALLEE_PUSHES", {"OUTER": ["L", "l", "w"]})
    assert asmopt._pushed_kinds(code("call far ptr N_LXMUL@; push ax; call far ptr OUTER; ret "), 0) == ["L", "l"]


def test_a_remainder_of_a_call_pops_its_divisor():
    assert asmopt.word_right_first(code("push ax; call far ptr F; push ax; call far ptr INT_REMAINDER; or ax,ax; ret ")) == code(
        "push ax; call far ptr F; pop cx; cwd ; idiv cx; xchg dx,ax; or ax,ax; ret ")


def test_nil_for_a_routine_of_the_same_unit_is_pushed_from_ax(monkeypatch):
    monkeypatch.setattr(asmopt, "CALLEE_PUSHES", {"F": ["P", "p"], "G": ["L", "l"]})
    assert asmopt.far_args(code("push 0; push 0; push cs; call near ptr F; ret ")) == code(
        "xor ax,ax; push ax; push ax; push cs; call near ptr F; ret ")
    zero = code("push 0; push 0; push cs; call near ptr G; ret ")
    assert asmopt.far_args(zero) == zero


def test_a_case_from_one_is_dispatched_from_ax():
    dispatch = "mov {0},word ptr [bp-2]; {1}; cmp {0},1; ja @1@9; {2}shl bx,1; jmp word ptr cs:@1@C1[bx]; {3}@1@9:; ret "
    arm = "call far ptr F; "
    assert asmopt.switch_dispatch(code(dispatch.format("bx", "dec bx", "", arm))) == code(dispatch.format("ax", "sub ax,1", "mov bx,ax; ", arm))
    empty = code(dispatch.format("bx", "dec bx", "", "jmp @1@9; "))  # zero_arm_switch restores the empty 0 arm
    assert asmopt.switch_dispatch(empty) == empty


def test_a_negated_long_compare_keeps_the_jump_order_of_the_compare(monkeypatch: pytest.MonkeyPatch) -> None:
    lines = code("cmp dx,word ptr DGROUP:C+2; jl @1@9; jg @1@3; cmp ax,word ptr DGROUP:C; jb @1@9; @1@3: ; mov ax,1; ret ")
    turned = asmopt.long_compare_order(lines)
    assert turned[1:3] == lines[2:0:-1]
    monkeypatch.setattr(asmopt, "NEGATED_COMPARE", True)
    assert asmopt.long_compare_order(lines) == lines


def test_a_jump_before_a_switch_keeps_reaching_the_next_jump():
    lines = code("jmp @1@5; @1@4: ; mov ax,1; jmp @1@4; @1@5: ; jmp @1@9; @1@6: ; mov bx,word ptr DGROUP:K; cmp bx,2; ja @1@9; shl bx,1; "
                 "jmp word ptr cs:@1@C[bx]; @1@7: ; mov ax,2; @1@9: ; ret ")
    lines.insert(-2, "\tdw\t@1@7")
    assert asmopt.switch_dispatch(lines)[0] == "\tjmp\t@1@5"


PART = """Place\tproc\tfar
   ;\tstatic void Place(uint16_t ActorIndex)
\tpush\tbp
\tmov\tbp,sp
\tcmp\tword ptr [bp+6],3
\tjne\tshort @2@50
\tcall\tfar ptr G
@2@50:
\tpop\tbp
\tret\t2
Place\tendp""".split("\n")
CALLER = "F\tproc\tfar;push\tword ptr [bp+8];push\tcs;call\tnear ptr Place;push\tword ptr [bp+6];push\tcs;call\tnear ptr Place;F\tendp"


def _caller(text: str = CALLER) -> list[str]:
    return [x if "proc" in x or "endp" in x else "\t" + x for x in text.split(";")]


def test_a_static_routine_replaces_its_calls_on_the_callers_frame():
    out = asmopt.inline_parts([*PART, *_caller(), "PLACE\tequ\tPlace"], {"Place"})
    assert [x for x in out if not x.lstrip().startswith(";")] == [
        "F\tproc\tfar", *code("cmp word ptr [bp+8],3; jne short @2@10050; call far ptr G; @2@10050:"),
        *code("cmp word ptr [bp+6],3; jne short @2@20050; call far ptr G; @2@20050:"), "F\tendp"]


@pytest.mark.parametrize("change", [("mov\tbp,sp", "mov\tbp,ax"), ("cmp\tword ptr [bp+6],3", "mov\tdi,3")])
def test_a_static_routine_with_another_entry_or_saved_registers_is_refused(change):
    with pytest.raises(SystemExit, match="saved registers"):
        asmopt.inline_parts([*(x.replace(*change) for x in PART), *_caller()], {"Place"})


def test_a_static_routine_takes_words_of_its_callers_frame():
    out = asmopt.inline_parts([*PART, *_caller(CALLER.replace("[bp+8]", "[bp-2]"))], {"Place"})
    assert "\tcmp\tword ptr [bp-2],3" in out
    with pytest.raises(SystemExit, match="neither in the caller's frame nor a constant"):
        asmopt.inline_parts([*PART, *_caller(CALLER.replace("word ptr [bp+8]", "ax"))], {"Place"})


def test_a_static_routine_stores_a_constant_argument_directly():
    part = [x.replace("cmp\tword ptr [bp+6],3", "mov\tax,word ptr [bp+6]\n\tmov\tword ptr DGROUP:Q,ax") for x in PART]
    out = asmopt.inline_parts("\n".join(part).split("\n") + _caller(CALLER.replace("word ptr [bp+8]", "-13")), {"Place"})
    assert "\tmov\tword ptr DGROUP:Q,-13" in out and "\tmov\tax,-13" not in out


def test_a_static_routine_stores_a_constant_long_directly():
    halves = "mov\tax,word ptr [bp+8]\n\tmov\tdx,word ptr [bp+6]\n\tmov\tword ptr es:[bx+28],ax\n\tmov\tword ptr es:[bx+26],dx"
    part = "\n".join(PART).replace("cmp\tword ptr [bp+6],3", halves).replace("ret\t2", "ret\t4").split("\n")
    call = "F\tproc\tfar;push\t0;push\t12;push\tcs;call\tnear ptr Place;F\tendp"
    out = asmopt.inline_parts(part + _caller(call), {"Place"})
    assert code("mov word ptr es:[bx+28],0; mov word ptr es:[bx+26],12") == [x for x in out if "\tmov\t" in x]


def test_part_value_keeps_a_value_in_bx():
    text = "mov si,word ptr es:[di+38]; mov ax,word ptr es:[di+2]; sub ax,si; ret "
    assert asmopt.part_value(code(text)) == code(text.replace("si", "bx"))
    saved = code("push si; " + text)
    assert asmopt.part_value(saved) == saved


def test_word_equal_compares_with_the_stacked_word():
    text = "call far ptr F; push ax; call far ptr WORD_EQUAL; or ax,ax; {} short @1@50; "
    for jump, turned in (("je", "jne"), ("jne", "je")):
        assert asmopt.word_right_first(code(text.format(jump))) == code(f"call far ptr F; pop dx; cmp ax,dx; {turned} short @1@50; ")
    with pytest.raises(ValueError, match="not a condition"):
        asmopt.word_right_first(code(text.format("mov")))


def test_a_widened_table_word_reaches_a_far_field_in_bx_cx():
    out = asmopt.stacked_field_value(code("mov ax,word ptr DGROUP:T[di]; cwd ; push dx; push ax; les di,dword ptr DGROUP:Q; add di,ax; "
                                          "pop ax; pop dx; mov word ptr es:[di+26],ax; mov word ptr es:[di+28],dx; ret "))
    assert out == code("mov ax,word ptr DGROUP:T[di]; cwd ; mov cx,ax; mov bx,dx; les di,dword ptr DGROUP:Q; add di,ax; "
                       "mov word ptr es:[di+26],cx; mov word ptr es:[di+28],bx; ret ")


@pytest.mark.parametrize("jump", ["jg short @1@1", "jle short @1@2"])
def test_a_range_label_from_zero_compares_with_zero(jump):
    out = asmopt.idioms(code(f"or ax,ax; jl short @1@1; cmp ax,24; {jump}; @1@1:; ret "))
    assert out[0] == "\tcmp\tax,0"


def test_switch_tail_copies_takes_no_label_behind_an_emptied_arm_for_a_case():
    lines = code("jmp word ptr cs:@1@C7[bx]; @1@50:; call far ptr F; jne OVER28712_4; jmp short @1@90; OVER28712_4:; "
                 "@1@60:; mov ax,1; @1@90:; call far ptr G; jmp @1@99; @1@99:; ret ")
    assert asmopt.switch_tail_copies(lines) == lines


def test_a_stored_value_is_read_again_to_be_scaled():
    assert asmopt.idioms(code("mov ax,word ptr [bp+18]; mov word ptr DGROUP:G,ax; imul ax,ax,40; ret ")) == code(
        "mov ax,word ptr [bp+18]; mov word ptr DGROUP:G,ax; imul ax,word ptr [bp+18],40; ret ")


def test_word_right_first_reads_a_left_operand_in_memory():
    out = asmopt.word_right_first(code("push ax; push word ptr es:[bx+2]; call far ptr WORD_SUM; ret "))
    assert out == code("push ax; mov ax,word ptr es:[bx+2]; pop dx; add ax,dx; ret ")


def test_int_quotient_divides_by_the_stacked_word():
    out = asmopt.word_right_first(code("push ax; push ax; call far ptr INT_QUOTIENT; ret "))
    assert out == code("push ax; pop cx; cwd ; idiv cx; ret ")


def test_word_sum_keeps_a_constant_right_operand_even_of_zero():
    out = asmopt.word_right_first(code("push 0; mov al,byte ptr DGROUP:K; mov ah,0; sub ax,10; push ax; call far ptr WORD_SUM; ret "))
    assert out == code("mov al,byte ptr DGROUP:K; mov ah,0; sub ax,10; add ax,0; ret ")


def test_global_les_reload_after_an_argument_computed_from_a_field():
    lines = code("les di,dword ptr DGROUP:P; add ax,word ptr es:[di+650]; push ax; push word ptr es:[di+652]; ret ")
    assert asmopt.global_les_reload(lines) == [*lines[:3], lines[0], *lines[3:]]


def test_part_value_holds_a_byte_in_bl():
    body = code("mov al,byte ptr es:[di+23]; xor ah,ah; mov si,ax; mov ax,word ptr es:[di+2]; mov cx,ax; add di,cx; ") + ["\tmov\tbyte ptr es:[di],`\x10"]
    assert asmopt.part_value(body) == code(
        "mov bl,byte ptr es:[di+23]; mov ax,word ptr es:[di+2]; mov cx,ax; add di,cx; mov byte ptr es:[di],bl")


@pytest.mark.parametrize("text", [
    "mov dx,word ptr DGROUP:P; mov ax,word ptr DGROUP:P+2; add dx,43; mov word ptr [bp-4],dx; mov word ptr [bp-2],ax; ret ",  # a pointer
    "les bx,dword ptr ss:[bx+6]; mov dx,word ptr es:[bx]; mov ax,word ptr es:[bx+2]; add dx,word ptr DGROUP:C; adc ax,word ptr DGROUP:C+2; "
    "les bx,dword ptr ss:[bx+6]; mov word ptr es:[bx],dx; mov word ptr es:[bx+2],ax; ret ",
])
def test_swapped_long_leaves_pointers_and_enclosing_variables(text):
    assert asmopt.swapped_long(code(text)) == code(text)


def test_with_copy_takes_a_part_of_a_record_in_a_part_only():
    body = code("mov dx,word ptr DGROUP:P; mov ax,word ptr DGROUP:P+2; add dx,238; mov word ptr [bp-4],dx; mov word ptr [bp-2],ax")
    assert asmopt.with_copy(body) == body
    assert asmopt.with_copy(body, part=True) == code("les bx,dword ptr DGROUP:P; add bx,238; mov word ptr [bp-4],bx; mov word ptr [bp-2],es")


def test_a_static_routine_with_locals_is_rewritten_apart_and_spliced():
    part = [x for x in PART if x != "\tmov\tbp,sp"]
    part[part.index("\tpush\tbp")] = "\tenter\t4,0"
    part[part.index("\tpop\tbp")] = "\tleave\t"
    part[part.index("\tcmp\tword ptr [bp+6],3")] = "\tcmp\tword ptr [bp-2],3"
    out = [x for x in asmopt.inline_parts([*part, *_caller()], {"Place"}) if not x.lstrip().startswith(";")]
    assert out[:2] == ["PART1_Place\tproc\tfar", "\tenter\t4,0"]
    assert out[-4:] == ["F\tproc\tfar", "\tcall\tfar ptr PART1_Place", "\tcall\tfar ptr PART2_Place", "F\tendp"]
    spliced = asmopt.splice_parts(out)
    assert not any("PART" in x or "enter" in x or "leave" in x for x in spliced)
    assert spliced.count("\tcmp\tword ptr [bp-2],3") == 2


def test_pretested_loops_sends_an_arm_to_the_end_of_a_while():
    test = "mov ax,word ptr DGROUP:P; or ax,word ptr DGROUP:P+2; "
    lines = code(f"jmp short @1@4; @1@2:; or cx,cx; jne @1@3; mov word ptr DGROUP:P,cx; jmp short @1@4; @1@3:; call far ptr F; @1@4:; {test}"
                 "je @@7; jmp @1@2; @@7:; ret ")
    assert asmopt.pretested_loops(lines) == code(
        f"@1@4:; {test}je @1@4o; or cx,cx; jne @1@3; mov word ptr DGROUP:P,cx; jmp short @1@4e; @1@3:; call far ptr F; @1@4e:; jmp @1@4; @1@4o:; ret ")


def test_pretested_loops_moves_a_whole_condition():
    out = asmopt.pretested_loops(code("jmp short @1@4; @1@2:; inc word ptr [bp-2]; @1@4:; mov ax,word ptr [bp-2]; cmp ax,word ptr [bp+4]; "
                                      "jge short @1@9; cmp byte ptr [bp-3],0; je short @1@2; @1@9:; ret "))
    assert out == code("@1@4:; mov ax,word ptr [bp-2]; cmp ax,word ptr [bp+4]; jge short @1@9; cmp byte ptr [bp-3],0; jne @1@4o; "
                       "inc word ptr [bp-2]; jmp @1@4; @1@4o:; @1@9:; ret ")


def test_reload_pass_loads_a_pointer_that_steps_along_a_list_again():
    lines = code("les di,dword ptr [bp-4]; mov ax,word ptr es:[di+4]; or ax,word ptr es:[di+6]; je @1@9; les di,dword ptr [bp-4]; "
                 "mov ax,word ptr es:[di+6]; mov dx,word ptr es:[di+4]; mov word ptr [bp-2],ax; mov word ptr [bp-4],dx; @1@9:; ret ")
    assert asmopt.reload_pass(lines) == lines


METHOD_STORE = ("mov ax,word ptr DGROUP:A; add ax,149; push word ptr DGROUP:A+2; push ax; push seg M; push offset M; "
                "push word ptr [bp+8]; push word ptr [bp+6]; call far ptr METHOD_STORE; ret ")


def test_method_store_keeps_self_on_the_stack():
    assert asmopt.method_store(code(METHOD_STORE)) == code(
        "les bx,dword ptr [bp+6]; push es; push bx; mov ax,offset M; mov dx,seg M; les bx,dword ptr DGROUP:A; mov word ptr es:[bx+149],ax; "
        "mov word ptr es:[bx+151],dx; pop word ptr es:[bx+153]; pop word ptr es:[bx+155]; ret ")


def test_method_store_refuses_another_destination():
    with pytest.raises(ValueError, match="METHOD_STORE"):
        asmopt.method_store(code(METHOD_STORE.replace("A+2", "B+2")))


def test_long_negated_keeps_the_high_word():
    call = "push 0; push ax; call far ptr LONG_NEGATED; mov word ptr [bp-4],ax; ret "
    assert asmopt.long_negated(code(call)) == code("xor dx,dx; not dx; neg ax; sbb dx,-1; mov word ptr [bp-4],ax; ret ")
    with pytest.raises(ValueError, match="LONG_NEGATED"):
        asmopt.long_negated(code(call.replace("push 0", "push dx")))


def test_rotate_loops_allows_a_repeat_at_the_start_of_the_body():
    out = asmopt.rotate_loops(code("mov word ptr [bp-2],ax; @1@1:; cmp word ptr [bp-4],3; jne @1@1; mov ax,word ptr [bp-2]; cmp ax,word ptr [bp-6]; "
                                   "je @1@9; inc word ptr [bp-2]; jmp @1@1; @1@9:; ret "))
    assert out == code("mov word ptr [bp-2],ax; jmp short @1@1; @1@1r:; inc word ptr [bp-2]; @1@1:; cmp word ptr [bp-4],3; jne @1@1; "
                       "mov ax,word ptr [bp-2]; cmp ax,word ptr [bp-6]; jne short @1@1r; @1@9:; ret ")


def test_pushed_double_is_stored_through_the_stack_pointer():
    assert asmopt.pushed_double(code("sub sp,8; fstp qword ptr [bp-528]; fwait ")) == code("sub sp,8; db 89h,0E3h; fstp qword ptr ss:[bx]; fwait ")
    local = code("mov ax,1; fstp qword ptr [bp-28]; fwait ")
    assert asmopt.pushed_double(local) == local


def test_double_temporary_moves_below_the_locals():
    lines = code("enter 34,0; mov word ptr [bp-4],ax; mov word ptr [bp-2],dx; fild dword ptr [bp-4]; fstp qword ptr [bp-32]; "
                 "mov ax,word ptr [bp+16]; mov word ptr [bp-4],ax; fild word ptr [bp-4]; inc word ptr [bp-6]; ret ")
    assert asmopt.double_temporary(lines, 32) == code(
        "enter 32,0; mov word ptr [bp-32],ax; mov word ptr [bp-30],dx; fild dword ptr [bp-32]; fstp qword ptr [bp-28]; "
        "fild word ptr [bp+16]; inc word ptr [bp-2]; ret ")
    used = [*lines[:-1], "\tinc\tword ptr [bp-4]"]
    assert asmopt.double_temporary(used, 32) == used


def test_double_division_calls_the_system_routine():
    assert asmopt.double_division(code("fild dword ptr [bp-4]; fdivr qword ptr [bp-32]; ret ")) == code(
        "fild dword ptr [bp-4]; fld qword ptr [bp-32]; call far ptr SYSDOUBLEDIVIDE; ret ")


def test_system_reals_take_registers():
    out = asmopt.system_reals(code(
        "push word ptr [bp+8]; push word ptr [bp+6]; call far ptr SYSLONGTOREAL; cwd ; push dx; push ax; call far ptr SYSLONGTOREAL; "
        "fstp tbyte ptr [bp-34]; fwait ; fld tbyte ptr [bp-34]; fdivr ; sub sp,8; fstp qword ptr [bp-62]; fwait ; call far ptr SYSSIN; ret "))
    assert out == code("mov ax,word ptr [bp+6]; mov dx,word ptr [bp+8]; call far ptr SYSLONGTOREAL; cwd ; call far ptr SYSLONGTOREAL; "
                       "fstp tbyte ptr [bp-34]; fld tbyte ptr [bp-34]; call far ptr SYSDOUBLEDIVIDE; call far ptr SYSSIN; ret ")
    with pytest.raises(ValueError, match="SYSSIN"):
        asmopt.system_reals(code("push ax; push ax; push ax; call far ptr SYSSIN; ret "))


def test_an_integer_in_memory_is_loaded_without_a_temporary():
    assert asmopt.double_memory_operands(code(
        "mov ax,word ptr es:[bx+2]; mov dx,word ptr es:[bx]; mov word ptr [bp-4],dx; mov word ptr [bp-2],ax; fild dword ptr [bp-4]; ret ")) == code(
        "fild dword ptr es:[bx]; ret ")
    assert asmopt.double_memory_operands(code("mov ax,word ptr es:[bx+890]; mov word ptr [bp-4],ax; fild word ptr [bp-4]; ret ")) == code(
        "fild word ptr es:[bx+890]; ret ")
    other = code("mov ax,word ptr [bp-8]; mov dx,word ptr [bp-12]; mov word ptr [bp-4],dx; mov word ptr [bp-2],ax; fild dword ptr [bp-4]; ret ")
    assert asmopt.double_memory_operands(other) == other


def test_a_double_in_memory_divides_through_system_and_the_temporary_goes():
    assert asmopt.double_statements(code(
        "enter 36,0; fild dword ptr [bp-24]; fstp qword ptr [bp-32]; fwait ; fld qword ptr [bp-32]; fdiv qword ptr [bp-16]; ret "), 32) == code(
        "enter 32,0; fild dword ptr [bp-20]; fstp qword ptr [bp-28]; fwait ; fld qword ptr [bp-28]; fld qword ptr [bp-12]; "
        "call far ptr SYSDIVIDEBYDOUBLE; ret ")


def test_the_column_of_a_double_table_element_is_saved_before_its_row():
    row = ("push 0; push 120; mov ax,word ptr [bp-8]; push ax; push ax; call far ptr F_LMOD@; shl ax,5; les bx,dword ptr [bp-60]; add bx,ax; {}"
           "add bx,ax; fild dword ptr es:[bx-4]; fmul qword ptr [bp-12]; ret ")
    column = "mov ax,word ptr [bp-52]; shl ax,2; "
    assert asmopt.double_table_element(code(row.format(column))) == code(column + "push ax; " + row.format("pop ax; "))
    row = "fld qword ptr [bp-18]; call far ptr F_FTOL@; imul ax,ax,202; les bx,dword ptr DGROUP:TERRAINPOLYGONMASK; add bx,ax; {}add bx,ax; ret "
    column = "mov ax,word ptr [bp-2]; shl ax,1; "
    assert asmopt.double_table_element(code(row.format(column))) == code(column + "push ax; " + row.format("pop ax; "))


def test_a_long_for_loop_counts_down_to_a_constant():
    assert asmopt.long_loops(code(
        "mov ah,0; mov word ptr [bp-6],0; mov word ptr [bp-8],ax; cmp word ptr [bp-6],0; jl short @1@9; jne short @1@3; cmp word ptr [bp-8],1; "
        "jb short @1@9; @1@3:; call far ptr G; cmp word ptr [bp-6],0; jne short @1@5; cmp word ptr [bp-8],1; jne short @1@5; jmp short @1@9; "
        "@1@5:; sub word ptr [bp-8],1; sbb word ptr [bp-6],0; jmp @1@3; @1@9:; ret ")) == code(
        "mov ah,0; xor dx,dx; cmp dx,0; jl @1@9; jg @1@3@for; cmp ax,1; jb @1@9; @1@3@for:; mov word ptr [bp-8],ax; mov word ptr [bp-6],dx; "
        "jmp @1@3t; @1@3n:; sub word ptr [bp-8],1; sbb word ptr [bp-6],0; @1@3t:; call far ptr G; cmp word ptr [bp-6],0; jne @1@3n; "
        "cmp word ptr [bp-8],1; jne @1@3n; @1@9:; ret ")


def test_a_divided_sum_of_two_long_variables_stays_in_place():
    assert asmopt.long_div_args(code(
        "push 0; push 2; mov ax,word ptr es:[bx+2]; mov dx,word ptr es:[bx]; les bx,dword ptr [bp-60]; add dx,word ptr es:[bx+4]; "
        "adc ax,word ptr es:[bx+6]; push ax; push dx; call far ptr F_LDIV@; ret ")) == code(
        "mov ax,word ptr es:[bx]; mov dx,word ptr es:[bx+2]; les bx,dword ptr [bp-60]; add ax,word ptr es:[bx+4]; "
        "adc dx,word ptr es:[bx+6]; mov cx,2; xor bx,bx; call far ptr F_LDIV@; ret ")


def test_a_while_loop_that_earlier_code_jumps_to_keeps_its_label_at_the_top():
    assert asmopt.pretested_loops(code(
        "je short @1@3; call far ptr F; jmp short @1@3; @1@2:; call far ptr G; @1@3:; cmp word ptr [bp-4],0; je short @1@2; ret ")) == code(
        "je short @1@3; call far ptr F; @1@3:; cmp word ptr [bp-4],0; jne\t@1@3o; call far ptr G; jmp\t@1@3; @1@3o:; ret ")


def test_a_while_condition_may_contain_its_own_labels():
    assert asmopt.pretested_loops(code(
        "jmp @1@3; @1@2:; call far ptr G; @1@3:; cmp word ptr [bp-6],0; jg short @1@5; jne short @1@4; cmp word ptr [bp-8],10; ja short @1@5; "
        "@1@4:; cmp byte ptr [bp-2],0; jne @@1; jmp @1@2; @@1:; @1@5:; ret ")) == code(
        "@1@3:; cmp word ptr [bp-6],0; jg short @1@5; jne short @1@4; cmp word ptr [bp-8],10; ja short @1@5; "
        "@1@4:; cmp byte ptr [bp-2],0; jne\t@1@3o; call far ptr G; jmp\t@1@3; @1@3o:; @1@5:; ret ")


def test_a_while_condition_may_enter_the_body_early():
    assert asmopt.pretested_loops(code(
        "jmp short @1@3; @1@2:; call far ptr G; @1@3:; cmp dx,word ptr [bp-2]; jg short @1@2; jl short @1@5; cmp ax,word ptr [bp-4]; "
        "jae short @1@2; @1@5:; ret ")) == code(
        "@1@3:; cmp dx,word ptr [bp-2]; jg short @1@2; jl short @1@5; cmp ax,word ptr [bp-4]; jb\t@1@3o; @1@2:; call far ptr G; jmp\t@1@3; "
        "@1@3o:; @1@5:; ret ")


def test_a_step_shared_by_both_ends_of_a_loop_is_repeated():
    assert asmopt.pretested_loops(code(
        "jmp short @1@3; @1@2:; call far ptr G; @1@3:; dec word ptr [bp-4]; cmp word ptr [bp-4],9; jg short @1@2; ret ")) == code(
        "dec word ptr [bp-4]; @1@3:; cmp word ptr [bp-4],9; jle\t@1@3o; call far ptr G; dec word ptr [bp-4]; jmp\t@1@3; @1@3o:; ret ")
