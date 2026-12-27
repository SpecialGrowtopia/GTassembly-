#include "core.inc"
#include "tables/table.inc"

.equ RULE_MAW, 3
.equ HALLOWEEN, 8
.equ FLAME, 3102
.equ KINGS, 10328
.equ SIGIL_REST, 120
.equ RULE_PARK, 2

.macro PARK name, rule, sky, make
LINK \name
LINK \make
.short \rule, \sky
.endm

CONST
.balign 4
#include "tables/parks.inc"
#include "tables/maw.inc"

FN park_find, rbx, rbp
AT rbx, parks
mov ebp, parks_count
lea rdi, [rdi + PLACE_name]
1: push rdi
mov rcx, rbx
FOLLOW rcx
mov rsi, rax
call text_same
pop rdi
je 2f
add rbx, 12
dec ebp
jnz 1b
stc
RET
2: mov rax, rbx
clc
RET
END

FN rule_open
mov rdi, r14
call park_find
jc 1f
movzx eax, word ptr [rax + 8]
mov [r14 + LIVE_rule], eax
GO war_open
1: RET
END

FN park_make, rbx
mov rbx, rdi
call park_find
jc 1f
movzx ecx, word ptr [rax + 10]
mov [rbx + PLACE_head + WORLDHEAD_weather], cl
lea rcx, [rax + 4]
FOLLOW rcx
mov rdi, rbx
call rax
1: RET
END

FN maw_make
AT rsi, climb_maw
GO climb_make
END

FN maw_tile
mov ecx, [r14 + PLACE_wide]
imul ecx, [r14 + PLACE_high]
xor eax, eax
1: cmp word ptr [r14 + rax * 8 + PLACE_tiles], FLAME
je 2f
inc eax
cmp eax, ecx
jb 1b
stc
2: RET
END

FN maw_eat, rbx, rbp, r12
mov ebx, edi
mov ebp, esi
cmp dword ptr [r14 + LIVE_rule], RULE_MAW
jne 8f
call maw_tile
jc 8f
mov r12d, eax
call stand_tile
mov edi, r12d
mov esi, 4
call tile_near
jc 8f
cmp dword ptr [rip + holiday], HALLOWEEN
je 1f
BUBBLE maw_sleeps
8: clc
RET
1: mov edi, ebx
mov esi, ebp
neg esi
call bag_change
jc 9f
HEAR seen, gulp
cmp ebx, KINGS
je 5f
mov edi, ebx
call maw_swap
jc 2f
mov edi, eax
mov esi, ebp
call prize_give
jmp 9f
2: mov edi, ebx
mov esi, ebp
call maw_luck
mov edi, eax
mov esi, 1
call prize_give
9: stc
RET
5: mov edi, offering_rows
call dice
AT rcx, offering
lea rcx, [rcx + rax * 4]
movzx ebx, word ptr [rcx]
movzx r12d, word ptr [rcx + 2]
mov edi, ebx
mov esi, 1
call prize_give
test r12d, r12d
jz 6f
ITEM_NAME rbx
lea rcx, [r15 + PLAYER_name]
HERALD maw_honors, str rcx, str rbx
6: dec ebp
jnz 5b
jmp 9b
END

FN maw_swap, rbx, rbp, r12, r13
mov ebx, edi
AT rbp, maw_swaps
mov r13d, maw_swaps_rows
xor r12d, r12d
xor ecx, ecx
1: cmp [rbp], bx
jne 2f
inc r12d
push rcx
push rcx
mov edi, r12d
call dice
pop rcx
pop rcx
test eax, eax
jnz 2f
movzx ecx, word ptr [rbp + 2]
2: add rbp, 4
dec r13d
jnz 1b
mov eax, ecx
cmp ecx, 1
RET
END

FN maw_luck, rbx, rbp, r12
mov ebp, esi
ITEM_AT rdi
movzx ecx, word ptr [rdi + ITEM_rarity]
mov eax, 1
cmp ecx, 999
cmovae ecx, eax
AT rdx, maw_gifts
xor ebx, ebx
1: cmp [rdx + rbx * 4], cx
ja 2f
inc ebx
cmp ebx, maw_gifts_rows
jb 1b
2: cmp ebx, 1
adc ebx, 0
mov eax, ebp
xor edx, edx
mov ecx, 50
div ecx
lea ebp, [rax + 1]
xor r12d, r12d
3: mov edi, ebx
call dice
cmp r12d, eax
cmovb r12d, eax
dec ebp
jnz 3b
AT rdx, maw_gifts
movzx eax, word ptr [rdx + r12 * 4 + 2]
RET
END

FN maw_jump
cmp dword ptr [r14 + LIVE_rule], RULE_MAW
jne 1f
cmp dword ptr [rip + holiday], HALLOWEEN
jne 1f
call maw_tile
jc 1f
mov edi, eax
call place_at
clc
RET
1: BUBBLE sigil_fizzles
stc
RET
END

FN use_sigil
GO maw_jump
END

FN use_elder
mov eax, [rip + now_s]
cmp eax, [r15 + PLAYER_sigil]
jae 1f
BUBBLE sigil_rests
stc
RET
1: call maw_jump
jc 2f
mov eax, [rip + now_s]
add eax, SIGIL_REST
mov [r15 + PLAYER_sigil], eax
2: stc
RET
END
