#include "core.inc"
#include "button.inc"

.equ PUFFS, 256
.equ PUFFS_EACH, 32
.equ PUFF_LIFE, 99
.equ PUFF_AGAIN, 400
.equ LAUNCH_NEAR, 2
.equ VENT_LIFE, 30
.equ HOLD_LIFE, 20
.equ LAMP_AGE, 5
.equ SHOW_VALVE, 1
.equ SHOW_VENT, 3
.equ SHOW_SPENT, 15
.equ TURNED, TILE_ON | TILE_FLIPPED
.equ STOMPER, 3270
.equ REVOLVER, 3496
.equ LAUNCHER, 3498
.equ ORGAN_NAME, 20
.equ ENGINE_HOT, 500

.equ RULE_FLOW, 0
.equ RULE_ORGAN, 1
.equ RULE_VENT, 2
.equ RULE_CRANK, 3
.equ RULE_CROSS, 4
.equ RULE_FUNNEL, 5
.equ RULE_VALVE, 6
.equ RULE_RANDOM, 7
.equ RULE_HOLD, 8
.equ RULE_DOOR, 9
.equ RULE_SPIKES, 10
.equ RULE_LAMP, 11
.equ RULE_PAD, 12
.equ RULE_SPIRITS, 13

.macro STEAM item, ports, rule
.short \item
.byte \ports, RULE_\rule
.endm
.macro ORGAN name, notes
1: .asciz "\name"
.zero ORGAN_NAME - 1 - (. - 1b)
.byte \notes
.endm

STRUCT PUFF
F world, 8
F tile
F left, 2
F way, 1
F hot, 1
F who
ENDS

CONST
.balign 2
steams:
#include "tables/steam.inc"
steam_ways: .byte 18, 0, 19, 16
steam_shows: .byte 4, 24, 23, 14
organs:
#include "tables/organ.inc"
.equ ORGANS, (. - organs) / ORGAN_NAME

ROOM puffs, PUFF_SIZE*PUFFS
ZERO
.balign 4
puffs_top: .zero 4

FN steam_row
movzx edi, word ptr [r14 + rdi * 8 + PLACE_tiles]
AT rax, steams
1: cmp [rax], di
je 2f
add rax, 4
cmp word ptr [rax], 0
jne 1b
stc
2: RET
END

FN steam_next, rbx, rbp
mov ebp, esi
call tile_step
jc 9f
mov ebx, eax
mov edi, eax
call steam_row
jc 9f
mov rcx, rax
movzx edx, byte ptr [rcx + 2]
test word ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], TURNED
jz 3f
shr edx, 4
3: mov eax, ebx
bt edx, ebp
cmc
9: RET
END

FN steam_show
push rdi
push rsi
mov eax, 0x20
call out_begin
pop rsi
pop rcx
mov [rdi + HEAD_more], cl
call head_tile
GO post_world
END

FN steam_way
AT rax, steam_ways
movzx edi, byte ptr [rax + rsi]
mov esi, ebx
GO steam_show
END

FN steam_out, rbx, r12
mov ebx, edi
mov r12d, esi
call steam_way
mov edi, ebx
mov esi, r12d
xor edx, edx
GO steam_go
END

FN puff_new
AT rax, puffs
xor ecx, ecx
xor edx, edx
xor esi, esi
1: cmp ecx, [rip + puffs_top]
je 4f
mov r8, [rax + PUFF_world]
test r8, r8
cmovz rsi, rax
cmp r8, r14
jne 2f
inc edx
2: add rax, PUFF_SIZE
inc ecx
jmp 1b
4: cmp edx, PUFFS_EACH
jae 8f
test rsi, rsi
jnz 5f
cmp ecx, PUFFS
jae 8f
inc dword ptr [rip + puffs_top]
mov rsi, rax
5: mov rax, rsi
mov [rax + PUFF_world], r14
mov [rax + PUFF_tile], edi
mov dword ptr [rax + PUFF_left], PUFF_LIFE
mov ecx, [r15 + PLAYER_index]
mov [rax + PUFF_who], ecx
clc
RET
8: stc
RET
END

FN steam_go, rbx, rbp, r12, r13
mov r12d, esi
mov r13, rdx
call steam_next
jc 9f
mov ebx, eax
lea rbp, [r14 + rbx * 8 + PLACE_tiles]
movzx ecx, byte ptr [rcx + 3]
cmp ecx, RULE_SPIRITS
je 12f
cmp ecx, RULE_DOOR
jae 5f
push rcx
mov edi, ebx
test r13, r13
jnz 1f
call puff_new
jc 8f
mov r13, rax
1: mov [r13 + PUFF_tile], ebx
mov [r13 + PUFF_way], r12b
mov esi, r12d
call steam_way
pop rcx
cmp ecx, RULE_ORGAN
je 3f
cmp ecx, RULE_VENT
clc
jne 9f
mov edi, SHOW_VENT
mov esi, ebx
call steam_show
mov edi, ebx
call puff_new
jc 4f
mov dword ptr [rax + PUFF_left], VENT_LIFE + (1 << 24)
4: clc
RET
3: call organ_play
clc
RET
5: test r13, r13
jz 6f
and qword ptr [r13 + PUFF_world], 0
6: xor word ptr [rbp + TILE_flags], TILE_ON
cmp ecx, RULE_SPIKES
jbe 7f
or word ptr [rbp + TILE_flags], TILE_ON
cmp ecx, RULE_LAMP
jne 7f
or dword ptr [r14 + LIVE_jams], JAM_LAMP
mov eax, [rip + now_s]
sub eax, LAMP_AGE
mov [r14 + rbx * 4 + PLACE_stamps], eax
7: TOUCH r14
AT rax, steam_shows
movzx edi, byte ptr [rax + rcx - RULE_DOOR]
bt word ptr [rbp + TILE_flags], 6
cmc
adc edi, 0
mov esi, ebx
call steam_show
clc
RET
8: pop rcx
stc
9: RET
12: test r13, r13
jz 13f
and qword ptr [r13 + PUFF_world], 0
13: mov esi, r12d
call steam_way
mov edi, ebx
call spirits_steam
clc
RET
END

FN steam_move, rbx, rbp, r12, r13
mov r13, rdi
mov ebx, [r13 + PUFF_tile]
dec word ptr [r13 + PUFF_left]
jz 9f
cmp byte ptr [r13 + PUFF_hot], 0
je 1f
mov edi, ebx
GO vent_burn
1: movzx r12d, byte ptr [r13 + PUFF_way]
lea rbp, [r14 + rbx * 8 + PLACE_tiles]
mov edi, ebx
call steam_row
jc 9f
movzx ecx, byte ptr [rax + 3]
movzx edx, byte ptr [rax + 2]
movzx eax, word ptr [rbp + TILE_flags]
and eax, TURNED
jz 2f
shr edx, 4
2: cmp ecx, RULE_CRANK
je 7f
jb 6f
cmp ecx, RULE_FUNNEL
jb 3f
je 4f
cmp ecx, RULE_RANDOM
je 5f
ja 8f
test r12d, 1
jnz 6f
xor word ptr [rbp + TILE_flags], TILE_FLIPPED
cmp eax, 1
sbb r12d, r12d
and r12d, -2
add r12d, 3
TOUCH r14
bt word ptr [rbp + TILE_flags], 5
mov edi, SHOW_VALVE
adc edi, 0
mov esi, ebx
call steam_show
jmp 7f
3: xor r12d, 3
test eax, eax
jz 7f
xor r12d, 2
jmp 7f
4: not edx
bsf r12d, edx
xor r12d, 2
jmp 7f
5: xor r12d, 2
mov ebp, r12d
mov edi, 4
call dice
mov r12d, eax
.rept 4
cmp r12d, ebp
je 1f
call 10f
jnc 11f
1: inc r12d
and r12d, 3
.endr
jmp 9f
6: call 10f
jnc 11f
inc r12d
and r12d, 3
call 10f
jnc 11f
xor r12d, 2
7: call 10f
jnc 11f
9: and qword ptr [r13 + PUFF_world], 0
11: RET
8: and qword ptr [r13 + PUFF_world], 0
mov edi, ebx
mov esi, r12d
GO steam_hold
10: mov edi, ebx
mov esi, r12d
mov rdx, r13
jmp steam_go
END

FN steam_hold, rbx, rbp, r12, r13
mov ebx, edi
mov r12d, esi
xor r12d, 2
xor ebp, ebp
xor r13d, r13d
1: cmp r13d, r12d
je 2f
mov edi, ebx
mov esi, r13d
call steam_next
cmc
adc ebp, 0
2: inc r13d
cmp r13d, 4
jb 1b
mov eax, [rip + now_s]
mov ecx, eax
xchg eax, [r14 + rbx * 4 + PLACE_stamps]
sub ecx, eax
movzx eax, word ptr [r14 + rbx * 2 + PLACE_values]
cmp ecx, HOLD_LIFE + 1
sbb ecx, ecx
and eax, ecx
inc eax
cmp eax, ebp
jb 5f
test ebp, ebp
jz 6f
xor r13d, r13d
3: cmp r13d, r12d
je 4f
mov edi, ebx
mov esi, r13d
xor edx, edx
call steam_go
4: inc r13d
cmp r13d, 4
jb 3b
xor eax, eax
5: mov [r14 + rbx * 2 + PLACE_values], ax
6: RET
END

FN vent_burn, rbx
mov ebx, edi
EACH qword ptr [r14 + LIVE_present]
test dword ptr [r15 + PLAYER_mods], MOD_SAFE
jnz 1f
call body_tile
cmp eax, ebx
jne 1f
mov edi, HEALTH_MOST
call player_hurt
1: ENDEACH
RET
END

FN steam_tick, rbx, rbp, r14, r15
AT rbx, puffs
xor ebp, ebp
1: cmp ebp, [rip + puffs_top]
je 9f
mov rax, [rbx + PUFF_world]
test rax, rax
jz 3f
mov rdx, [rax + LIVE_present]
bsf rcx, rdx
jz 2f
mov eax, [rbx + PUFF_who]
bt rdx, rax
cmovc ecx, eax
call player_at
mov rdi, rbx
cmp r14, [rbx + PUFF_world]
jne 2f
call steam_move
jmp 3f
2: and qword ptr [rbx + PUFF_world], 0
3: add rbx, PUFF_SIZE
inc ebp
jmp 1b
9: test ebp, ebp
jz 5f
cmp qword ptr [rbx + PUFF_world - PUFF_SIZE], 0
jne 5f
dec dword ptr [rip + puffs_top]
5: RET
END

FN steam_tread
call body_tile
mov edi, eax
xchg eax, [r15 + PLAYER_trod]
cmp eax, edi
je 9f
push rax
push rdi
call curtain_tread
pop rdi
pop rax
mov ecx, [r14 + PLACE_wide]
xor edx, edx
div ecx
mov esi, eax
mov eax, edi
xor edx, edx
div ecx
cmp esi, eax
ja 9f
movzx edx, word ptr [r14 + rdi * 8 + PLACE_tiles]
mov esi, 0
je 1f
mov esi, 2
cmp edx, STOMPER
je 2f
add edi, ecx
cmp edi, [r14 + PLACE_count]
jae 9f
cmp word ptr [r14 + rdi * 8 + PLACE_tiles], LAUNCHER
jne 9f
GO launch_spend
1: cmp edx, REVOLVER
jne 9f
2: xor edx, edx
GO steam_step
9: RET
END

FN launch_spend
btr word ptr [r14 + rdi * 8 + PLACE_tiles + TILE_flags], 6
jnc 9f
TOUCH r14
mov esi, edi
mov edi, SHOW_SPENT
GO steam_show
9: RET
END

FN launch_touch, rbx
cmp word ptr [r14 + rdi * 8 + PLACE_tiles], LAUNCHER
jne 9f
mov ebx, edi
call body_tile
mov edi, ebx
mov esi, LAUNCH_NEAR
call tile_near
jc 9f
mov edi, ebx
GO launch_spend
9: RET
END

FN steam_step
mov eax, [rip + now_ms]
mov r8d, eax
sub r8d, [r15 + PLAYER_puff_at]
lea ecx, [rdx + rdi * 2]
mov r9d, [r15 + PLAYER_puff_tile]
cmp r8d, PUFF_AGAIN
jae 1f
or edx, r9d
xor r9d, ecx
cmp r9d, 1
ja 1f
test edx, 1
jnz 9f
1: mov [r15 + PLAYER_puff_at], eax
mov [r15 + PLAYER_puff_tile], ecx
GO steam_out
9: RET
END

FN steam_touch
movzx eax, word ptr [r14 + rdi * 8 + PLACE_tiles]
mov esi, 2
cmp eax, STOMPER
je 1f
xor esi, esi
cmp eax, REVOLVER
je 1f
stc
RET
1: mov edx, 1
call steam_step
clc
RET
END

FN engine_run
mov eax, [r14 + rdi * 4 + PLACE_stamps]
sub eax, [rip + now_s]
cmp eax, ENGINE_HOT
jl 9f
test word ptr [r14 + rdi * 8 + PLACE_tiles + TILE_flags], TILE_FLIPPED
setnz cl
movzx esi, cl
lea esi, [rsi * 2 + 1]
GO steam_out
9: RET
END

FN engine_extra
mov eax, [r14 + rbx * 4 + PLACE_stamps]
xor ecx, ecx
sub eax, [rip + now_s]
cmovs eax, ecx
stosd
RET
END

FN crank_hit
xor word ptr [rbp + TILE_flags], TILE_ON
TOUCH r14
xor eax, eax
RET
END

FN crank_free
test word ptr [rbp + TILE_flags], TILE_PUBLIC
stc
jz 9f
mov edi, ebx
mov esi, TO_BREAK
call tile_can
cmc
jc 9f
call crank_hit
mov edi, ebx
call tile_send
clc
9: RET
END

FN crank_page
call tile_mine
jc 9f
xor word ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], TILE_PUBLIC
TOUCH r14
test word ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], TILE_PUBLIC
jz 1f
BUBBLE crank_open
RET
1: BUBBLE crank_shut
9: RET
END

FN organ_play
movzx edx, word ptr [r14 + rbx * 2 + PLACE_values]
movzx ecx, dh
movzx edx, dl
imul ecx, ecx, ORGAN_NAME
AT rax, organs
add rcx, rax
LINE organ_file, str rcx, num rdx
mov ecx, [r15 + PLAYER_netid]
SAY world, play_at, big rcx, at line_text
RET
END

FN organ_extra
movzx eax, word ptr [r14 + rbx * 2 + PLACE_values]
mov [rdi], ah
movzx eax, al
mov [rdi + 1], eax
add rdi, 5
RET
END

FN organ_page
movzx eax, word ptr [r14 + rbx * 2 + PLACE_values]
movzx ecx, ah
movzx eax, al
inc ecx
inc eax
SHOW dlg_organ, num rcx, num rax
RET
END

FN on_organ, rbx, rbp
mov ebx, edi
call tile_mine
jc 9f
KEYNUM sound
jc 9f
lea ebp, [rax - 1]
cmp ebp, ORGANS
jae 9f
KEYNUM note
jc 9f
dec eax
imul ecx, ebp, ORGAN_NAME
AT rdx, organs
movzx ecx, byte ptr [rdx + rcx + ORGAN_NAME - 1]
cmp eax, ecx
jae 8f
shl ebp, 8
or eax, ebp
mov [r14 + rbx * 2 + PLACE_values], ax
call organ_play
mov edi, ebx
GO tile_saved
8: BUBBLE organ_notes, num rcx
9: RET
END
