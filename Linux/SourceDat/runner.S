#include "core.inc"
#include "tables/table.inc"

.equ PINATA, 9
.equ TURKEY, 14
.equ RUN_LASTS, 90000
.equ PINATA_LIFE, 40
.equ TURKEY_LIFE, 12
.equ TURKEYS, 6
.equ ROPED, 75
.equ LUCKY_HAT, 1568
.equ SUCKER, 10292
.equ SUCK, 4
.equ DEAD_TURKEY, 7344
.equ ROASTED, 7346
.equ ORGANIC, 10294
.equ FEATHER, 10318
.equ PINATA_PULL, 29030
.equ LUCKY_PULL, 29031

#include "ghost.inc"

CONST
.balign 4
slow: .float 25

FN runner_at
mov r8d, edi
mov r9d, esi
mov eax, ebx
xor edx, edx
div dword ptr [r14 + PLACE_wide]
shl eax, 5
shl edx, 5
sub eax, r9d
sub edx, r9d
mov r10d, eax
mov r11d, edx
add r9d, r9d
lea rax, [r14 + LIVE_ghosts]
mov ecx, GHOSTS
1: movzx edx, word ptr [rax + GHOST_type]
cmp edx, 31
ja 2f
bt r8d, edx
jnc 2f
cmp byte ptr [rax + GHOST_leaves], 0
jne 2f
cvttss2si edx, [rax + GHOST_x]
sub edx, r11d
cmp edx, r9d
ja 2f
cvttss2si edx, [rax + GHOST_y]
sub edx, r10d
cmp edx, r9d
jbe 3f
2: add rax, GHOST_SIZE
dec ecx
jnz 1b
stc
RET
3: clc
RET
END

FN runner_any
lea rax, [r14 + LIVE_ghosts]
mov ecx, GHOSTS
1: cmp [rax + GHOST_type], dil
je 2f
add rax, GHOST_SIZE
dec ecx
jnz 1b
stc
2: RET
END

FN runner_step, rbx
mov rbx, rdi
mov ecx, [rip + now_ms]
sub ecx, [rbx + GHOST_at]
cmp ecx, RUN_LASTS
jb 1f
GO ghost_end
1: call ghost_step
cvttss2si eax, [rbx + GHOST_to_y]
cvttss2si ecx, [rbx + GHOST_to_x]
shr eax, 5
shr ecx, 5
imul eax, [r14 + PLACE_wide]
add eax, ecx
movzx eax, word ptr [r14 + rax * 8 + PLACE_tiles]
ITEM_AT rax
cmp byte ptr [rax + ITEM_solid], 1
jne 2f
mov rdi, rbx
call ghost_roam
2: cmp word ptr [rbx + GHOST_owner], 0
je 9f
dec word ptr [rbx + GHOST_owner]
mov eax, [rip + slow]
cmp [rbx + GHOST_speed], eax
jbe 9f
mov [rbx + GHOST_speed], eax
mov rdi, rbx
mov esi, NPC_MOVE
call ghost_tell
9: RET
END

FN runner_add
push rdi
push rsi
call stand_tile
pop rsi
pop rdi
push rsi
push rsi
mov esi, eax
call ghost_new
pop rsi
pop rsi
jc 1f
mov [rax + GHOST_by], esi
mov word ptr [rax + GHOST_owner], 0
1: RET
END

FN use_pinata
mov edi, PINATA
call runner_any
jc 1f
BUBBLE runner_busy
stc
RET
1: mov edi, PINATA
mov esi, PINATA_LIFE
call runner_add
jc 2f
TELL_WORLD pinata_runs
clc
2: RET
END

FN use_bell, rbx
mov edi, TURKEY
call runner_any
jc 1f
BUBBLE runner_busy
stc
RET
1: mov ebx, TURKEYS
2: mov edi, TURKEY
mov esi, TURKEY_LIFE
call runner_add
dec ebx
jnz 2b
TELL_WORLD turkeys_run
clc
RET
END

FN use_lasso
mov edi, 1 << PINATA
mov esi, 96
call runner_at
jnc 1f
BUBBLE lasso_missed
stc
RET
1: mov word ptr [rax + GHOST_owner], ROPED
BUBBLE lasso_caught
clc
RET
END

FN runner_hit, rbp
cmp dword ptr [r14 + LIVE_haunts], 0
je 9f
mov edi, 1 << PINATA | 1 << TURKEY
mov esi, 48
call runner_at
jc 8f
mov rbp, rax
mov edi, SUCKER
call wearing
mov edx, 1
mov eax, SUCK
cmovc eax, edx
cmp byte ptr [rbp + GHOST_type], TURKEY
cmovne eax, edx
sub [rbp + GHOST_by], eax
jle 1f
mov rdi, rbp
mov esi, NPC_OUCH
call ghost_tell
clc
RET
1: mov rdi, rbp
mov esi, NPC_DIE
call ghost_leave
cmp byte ptr [rbp + GHOST_type], TURKEY
je 2f
TELL_WORLD pinata_done
EACH qword ptr [r14 + LIVE_present]
call pinata_prize
ENDEACH
clc
RET
2: call turkey_prize
clc
RET
9: stc
8: RET
END

FN pinata_prize
mov edi, PINATA_PULL
call trek_give
mov edi, LUCKY_HAT
call wearing
jc 1f
mov edi, 2
call dice
lea edi, [rax + PINATA_PULL]
call trek_give
1: RET
END

FN turkey_prize
mov edi, SUCKER
call wearing
jc 5f
mov edi, 20
call dice
test eax, eax
jnz 1f
mov edi, FEATHER
mov esi, 1
call prize_give
1: mov edi, 10
call dice
test eax, eax
jnz 9f
mov edi, SUCKER
or esi, -1
call bag_change
BUBBLE sucker_burst
mov edi, 4
call dice
test eax, eax
jnz 2f
mov edi, ORGANIC
mov esi, 1
GO prize_give
2: mov edi, 8
call dice
lea esi, [rax + 4]
mov edi, ROASTED
GO prize_give
5: mov edi, DEAD_TURKEY
mov esi, 1
GO prize_give
9: RET
END
