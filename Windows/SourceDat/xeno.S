#include "core.inc"
#include "button.inc"
#include "tables/table.inc"

.equ POWERS, 9
.equ ONE_ONLY, 1 << 8
.equ TEN_ONLY, 10 << 8
.equ NEEDS_OWNER, 2

.macro POWER bits, name
LINK \name
.long MOD_\bits
.endm

CONST
#include "tables/limits.inc"
.balign 4
powers:
POWER JUMP, xeno_1
POWER HIGH, xeno_2
POWER COOL, xeno_3
POWER PUSH, xeno_4
POWER HAND, xeno_5
POWER FAST, xeno_6
POWER BUILD, xeno_7
POWER SWIM, xeno_8
POWER HARD, xeno_9

FN xeno_page, rbp, r12, r13
xor r12d, r12d
cmp [r14 + rbx * 2 + PLACE_values], r12w
cmovne r12d, [r14 + rbx * 4 + PLACE_stamps]
xor ebp, ebp
AT r13, powers
1: mov rdx, r13
FOLLOW rdx
AT rcx, xeno_plain
test r12d, 1
jz 2f
AT rcx, xeno_given
2: test r12d, 2
jz 3f
AT rcx, xeno_taken
3: SHOW dlg_xeno_row, num rbp, str rax, str rcx
shr r12d, 2
add r13, 8
inc ebp
cmp ebp, POWERS
jb 1b
AT rax, xeno_allowed
test r12d, 1
jz 4f
AT rax, xeno_blocked
4: SHOW dlg_xeno_end, str rax
RET
END

FN on_xeno, rbx
mov ebx, edi
call tile_mine
jc 9f
KEY button
jc 9f
xor ecx, ecx
cmp [r14 + rbx * 2 + PLACE_values], cx
jne 4f
mov [r14 + rbx * 4 + PLACE_stamps], ecx
mov word ptr [r14 + rbx * 2 + PLACE_values], 1
4: mov ecx, POWERS * 2
cmp byte ptr [rax], 'u'
je 2f
lea rsi, [rax + 1]
call number_read
jc 9f
cmp eax, POWERS
jae 9f
lea ecx, [rax * 2]
mov eax, [r14 + rbx * 4 + PLACE_stamps]
shr eax, cl
and eax, 3
lea eax, [rax * 2]
mov edx, 0x2D
xchg ecx, eax
shr edx, cl
xchg ecx, eax
mov eax, edx
and eax, 3
shl eax, cl
jmp 3f
2: mov eax, 1 << (POWERS * 2)
3: xor [r14 + rbx * 4 + PLACE_stamps], eax
call jams_count
call mods_all
TOUCH r14
call keep_now
mov edi, ebx
GO tile_wrench
9: RET
END

FN mods_all
EACH qword ptr [r14 + LIVE_present]
xor edi, edi
call look_count
call look_send
ENDEACH
RET
END

FN xeno_count, rax, rcx, rdx, rsi
sub rsi, r14
lea rcx, [rsi - PLACE_tiles]
shr ecx, 2
cmp word ptr [r14 + rcx + PLACE_values], 0
je 9f
mov eax, [r14 + rcx * 2 + PLACE_stamps]
AT rsi, powers
mov ecx, POWERS
1: mov edx, [rsi + 4]
test al, 1
jz 2f
or [r14 + LIVE_give], edx
2: test al, 2
jz 3f
or [r14 + LIVE_deny], edx
3: shr eax, 2
add rsi, 8
dec ecx
jnz 1b
mov [r14 + LIVE_dry], eax
9: RET
END

FN place_limits
mov edi, r12d
AT rdx, limits
mov ecx, limits_rows
call pair_find
cmc
jnc 9f
test al, NEEDS_OWNER
jz 1f
cmp dword ptr [r14 + PLACE_owner], 1
jnc 1f
BUBBLE owner_only
stc
RET
1: shr eax, 8
jz 9f
mov edx, eax
mov ecx, [r14 + PLACE_count]
lea rsi, [r14 + PLACE_tiles]
2: cmp [rsi], r12w
je 3f
4: add rsi, 8
dec ecx
jnz 2b
9: clc
RET
3: dec edx
jnz 4b
BUBBLE one_only, num rax
stc
RET
END

FN dry_check
cmp dword ptr [r14 + LIVE_dry], 0
je 1f
mov edi, r12d
AT rdx, dries
mov ecx, dries_rows
call pair_find
cmc
jnc 1f
BUBBLE xeno_dry
stc
1: RET
END
