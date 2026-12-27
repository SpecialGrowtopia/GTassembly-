#include "core.inc"
#include "play.inc"

.equ SLOTS, 5
.equ RELICS, 7
.equ SHOW_ITEM, 0
.equ SHOW_TORCH, 1
.equ SHOW_GONG, 2
.equ SHOW_LIVES, 3
.equ SHOW_ROBBER, 4
.equ SHOW_DOOR, 5

FN trial_show
push rdi
push rsi
push rdx
mov eax, 0x23
call out_begin
pop rdx
pop rsi
pop rax
mov [rdi + HEAD_more], al
mov [rdi + HEAD_netid], edx
mov rax, [r15 + PLAYER_place_x]
mov [rdi + HEAD_x], rax
cmp esi, -1
je 1f
call head_tile
GO post_me
1: mov [rdi + HEAD_tile_x], esi
mov [rdi + HEAD_tile_y], esi
GO post_me
2: RET
END

FN lives_show
mov esi, [r15 + PLAYER_quest_lives]
mov edi, SHOW_LIVES
GO trial_set
END

FN trial_set
push rdi
push rsi
mov eax, 0x23
call out_begin
pop rsi
pop rax
mov [rdi + HEAD_more], al
mov [rdi + HEAD_tile_x], esi
mov rax, [r15 + PLAYER_place_x]
mov [rdi + HEAD_x], rax
GO post_me
1: RET
END

FN relics_show, rbx, rbp, r12, r13
mov r12d, edi
mov r13d, esi
xor ebx, ebx
1: bt r12d, ebx
jnc 4f
lea ebp, [rbx + 1]
xor ecx, ecx
bt dword ptr [r15 + PLAYER_quest_has], ebx
cmovc ecx, ebp
mov eax, ebp
xor eax, ecx
xor edx, edx
2: cmp [r15 + rdx + PLAYER_quest_slots], al
je 3f
inc edx
cmp edx, SLOTS
jb 2b
jmp 4f
3: mov [r15 + rdx + PLAYER_quest_slots], cl
cmp ecx, 1
sbb esi, esi
or esi, r13d
xor edi, edi
call trial_show
4: inc ebx
cmp ebx, RELICS
jb 1b
test r12d, RELIC_LIT
jz 5f
xor esi, esi
test dword ptr [r15 + PLAYER_quest_has], RELIC_LIT
setnz sil
mov edi, SHOW_TORCH
call trial_set
5: test r12d, RELIC_PLACED
jz 6f
xor esi, esi
test dword ptr [r15 + PLAYER_quest_has], RELIC_PLACED
setnz sil
mov edi, SHOW_GONG
call trial_set
6: test r12d, RELIC_PAID
jz 7f
test dword ptr [r15 + PLAYER_quest_has], RELIC_PAID
setnz bl
movzx ebx, bl
lea esi, [rbx - 1]
or esi, r13d
mov edi, SHOW_ROBBER
xor edx, edx
call trial_show
mov esi, ebx
mov edi, SHOW_DOOR
call trial_set
7: RET
END
