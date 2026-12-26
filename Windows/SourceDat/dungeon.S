#include "core.inc"
#include "feats.inc"
#include "tables/table.inc"
#include "ghost.inc"

.equ RULE_DUNGEON, 8
.equ LASTS, 2400
.equ WIDE, 100
.equ HIGH, 60
.equ KEEP, 0xFFFF
.equ CELL_W, 33
.equ CELL_H, 19
.equ BOSS_CELL, 7
.equ SHOP_CELL, 8
.equ SKY, 52
.equ WALL, 10
.equ CAVE, 15024
.equ PLANK, 14778
.equ SPIKE, 15488
.equ CHEST, 14752
.equ KEEPER, 14734
.equ LOOSE, 15494
.equ PORTAL, 15484
.equ TURRET, 15492
.equ RUNS, 1
.equ FALLEN, 2
.equ DONE, 3
.equ FIGHT, 0
.equ SHOP, 1
.equ OVER, 2
.equ STILL, 0
.equ CHASE, 1
.equ SHOOT, 2
.equ BLOOD, 1
.equ TOXIC, 2
.equ PARTY_MOST, 4
.equ LIVES, 3
.equ HEALTH, 500
.equ ENTRY, 5
.equ LIFE_PRICE, 2
.equ SCROLLS_MOST, 20
.equ SCROLL_EVERY, 2160
.equ SCROLL_PASS, 1080
.equ PASS_LASTS, 604800
.equ BUYS, 3
.equ SHOP_LASTS, 60
.equ FALL_WAITS, 60
.equ DONE_WAITS, 25
.equ SWING_MS, 250
.equ WARD_MS, 20000
.equ AURA_S, 10
.equ AURA_HEAL, 50
.equ SPIKE_HURT, 100
.equ SPECIAL_S, 5
.equ SEE, 300
.equ NEAR, 160
.equ BLAST, 96
.equ SICK, 25
.equ SICK_HURT, 3
.equ CHEST_SOULS, 50
.equ BERSERKER, 15750
.equ RAGE, 250
.equ STAR_POINTS, 5000
.equ STARS, 17
.equ PRIZE_PULL, 29070
.equ WINTER, 33
.equ WINTER_PULL, 29076
.equ PUFF, 97
.equ BLOCKS, 8

.macro FOE name, life, souls, npc, speed, hurt, mode
LINK \name
.short \life, \souls
.byte \npc, \speed, \hurt, \mode
.endm
.equ FOE_life, 4
.equ FOE_souls, 6
.equ FOE_npc, 8
.equ FOE_speed, 9
.equ FOE_hurt, 10
.equ FOE_mode, 11
.equ FOE_SIZE, 12

.macro ARM damage, reach, far, crit, wound, trait
.short \damage, \reach, \far, \crit, \wound, \trait
.endm

.macro POWER item, price, field, amount, most
.short \item, \price, PLAYER_dg_\field - PLAYER_dg, \amount, \most
.endm

CONST
.balign 4
#include "tables/dungeons.inc"

ROOM dungeon_next, 4

FN scroll_now, rbx
mov rcx, [r15 + PLAYER_account]
mov eax, [rip + now_s]
mov ebx, SCROLL_EVERY
mov edx, SCROLL_PASS
cmp [rcx + STAT_dungeon_pass], eax
cmova ebx, edx
cmp dword ptr [rcx + STAT_scroll_at], 0
jne 1f
mov dword ptr [rcx + STAT_scrolls], SCROLLS_MOST
mov [rcx + STAT_scroll_at], eax
1: cmp dword ptr [rcx + STAT_scrolls], SCROLLS_MOST
jb 2f
mov [rcx + STAT_scroll_at], eax
RET
2: sub eax, [rcx + STAT_scroll_at]
xor edx, edx
div ebx
imul ebx, eax
add [rcx + STAT_scroll_at], ebx
add eax, [rcx + STAT_scrolls]
mov edx, SCROLLS_MOST
cmp eax, edx
cmova eax, edx
mov [rcx + STAT_scrolls], eax
RET
END

FN scroll_take, rbx
mov ebx, edi
call scroll_now
sub [rcx + STAT_scrolls], ebx
jns 1f
add [rcx + STAT_scrolls], ebx
BUBBLE dg_poor, num rbx
stc
RET
1: TOUCH rcx
clc
RET
END

FN use_scroll
call scroll_now
inc dword ptr [rcx + STAT_scrolls]
TOUCH rcx
call dungeon_page
clc
RET
END

FN pass_place
mov edi, r12d
or esi, -1
call bag_change
jc 9f
mov rcx, [r15 + PLAYER_account]
mov eax, [rip + now_s]
cmp eax, [rcx + STAT_dungeon_pass]
cmovb eax, [rcx + STAT_dungeon_pass]
add eax, PASS_LASTS
mov [rcx + STAT_dungeon_pass], eax
TOUCH rcx
TELL dg_passed
9: RET
END

FN league
mov rax, [r15 + PLAYER_account]
mov eax, [rax + STAT_dungeon_points]
xor edx, edx
mov ecx, STAR_POINTS
div ecx
mov ecx, STARS
cmp eax, ecx
cmova eax, ecx
xor edx, edx
mov ecx, 3
div ecx
inc edx
RET
END

FN league_name
call league
AT rcx, leagues
lea rcx, [rcx + rax * 4]
FOLLOW rcx
RET
END

FN room_corner
mov eax, edi
xor edx, edx
mov ecx, 3
div ecx
imul ecx, edx, CELL_W
imul edx, eax, CELL_H
RET
END

FN room_door
call room_corner
lea eax, [rdx + CELL_H - 1]
imul eax, eax, WIDE
lea eax, [rax + rcx + 2]
RET
END

FN room_cell
mov eax, [r14 + LIVE_dg_room]
mov ecx, BOSS_CELL
cmp eax, [r14 + LIVE_dg_rooms]
cmovae eax, ecx
RET
END

FN dungeon_make, rbx, rbp, r12, r13, r14
mov r14, rdi
add rdi, PLACE_tiles
mov ecx, [r14 + PLACE_count]
xor eax, eax
rep stosq
mov rdi, r14
mov esi, WIDE
mov edx, HIGH
call place_size
mov byte ptr [r14 + PLACE_head + WORLDHEAD_weather], SKY
xor ecx, ecx
xor edx, edx
mov r8d, WIDE
mov r9d, HIGH
mov esi, WALL
mov edi, CAVE
call box
xor ebx, ebx
1: mov edi, ebx
call room_corner
mov ebp, ecx
mov r12d, edx
inc ecx
inc edx
mov r8d, CELL_W - 1
mov r9d, CELL_H - 1
xor esi, esi
mov edi, KEEP
call box
cmp ebx, SHOP_CELL
je 6f
mov r13d, 14
2: mov edi, 20
call dice
lea ecx, [rbp + rax + 6]
lea edx, [r12 + r13]
push rcx
push rdx
mov r8d, 6
mov r9d, 1
mov esi, PLANK
mov edi, KEEP
call box
mov edi, 8
call dice
pop rdx
pop rcx
lea ecx, [rbp + rax + 1]
mov r8d, 5
mov r9d, 1
mov esi, PLANK
mov edi, KEEP
call box
sub r13d, 4
cmp r13d, 5
ja 2b
test ebx, ebx
jz 5f
cmp ebx, BOSS_CELL
je 7f
mov r13d, 2
3: mov edi, 20
call dice
lea ecx, [rbp + rax + 8]
lea edx, [r12 + CELL_H - 1]
mov esi, SPIKE
call dot
dec r13d
jnz 3b
5: mov edi, 5
call dice
lea ecx, [rbp + rax + 27]
lea edx, [r12 + CELL_H - 1]
mov esi, CHEST
call dot
jmp 7f
6: lea ecx, [rbp + 16]
lea edx, [r12 + CELL_H - 1]
mov esi, KEEPER
call dot
7: inc ebx
cmp ebx, SHOP_CELL
jbe 1b
mov ecx, 2
mov edx, CELL_H - 1
mov esi, MAIN_DOOR
call dot
mov word ptr [r14 + (CELL_H * WIDE + 2) * 8 + PLACE_tiles], BEDROCK
RET
END

FN dungeon_start
lea rdi, [r15 + PLAYER_dg]
mov ecx, (PLAYER_dg_have + HAVES - PLAYER_dg) / 4
xor eax, eax
rep stosd
mov dword ptr [r15 + PLAYER_dg], RUNS
mov dword ptr [r15 + PLAYER_dg_hp], HEALTH
mov dword ptr [r15 + PLAYER_dg_max], HEALTH
mov rcx, [r15 + PLAYER_account]
mov eax, [rip + now_s]
cmp eax, [rcx + STAT_dungeon_pass]
mov eax, LIVES
adc eax, 0
mov [r15 + PLAYER_dg_lives], eax
TELL dg_hello, num rax
RET
END

FN dungeon_new, rbx
cmp dword ptr [r15 + PLAYER_dg], 0
jne 9f
mov edi, ENTRY
call scroll_take
jc 9f
call shelf_blank
AT rdi, shelf_key
mov dword ptr [rdi], 13
movabs rax, 0x5F4E4F45474E5544
mov [rdi + 4], rax
mov eax, [rip + dungeon_next]
inc eax
mov [rip + dungeon_next], eax
mov ecx, 4
mov r8d, 10
1: xor edx, edx
div r8d
add dl, '0'
mov [rdi + rcx + 12], dl
dec ecx
jns 1b
mov edi, RULE_DUNGEON
mov esi, LASTS
AT rdx, dungeon_make
call rule_world
jc 9f
mov rbx, rax
xor eax, eax
mov [rbx + LIVE_dg_room], eax
mov [rbx + LIVE_dg_state], eax
mov dword ptr [rbx + LIVE_dg_party], 1
mov eax, [r15 + PLAYER_index]
mov [rbx + LIVE_dg_lead], eax
mov edi, 6
call dice
add eax, FIRST_BOSS
mov [rbx + LIVE_dg_boss], eax
call league
cmp eax, 2
sbb eax, eax
add eax, 7
mov [rbx + LIVE_dg_rooms], eax
mov rdi, rbx
mov byte ptr [r15 + PLAYER_goal + WORLD_NAME + 1], 0
call world_enter
call dungeon_start
xor edi, edi
GO room_start
9: RET
END

FN dungeon_open
test r14, r14
jz 8f
cmp dword ptr [r14 + LIVE_rule], RULE_DUNGEON
jne 8f
mov eax, [r14 + LIVE_dg_room]
or eax, [r14 + LIVE_dg_state]
jnz 8f
mov eax, [r15 + PLAYER_index]
cmp eax, [r14 + LIVE_dg_lead]
jne 8f
popcnt rax, [r14 + LIVE_present]
cmp eax, PARTY_MOST
cmc
RET
8: stc
RET
END

FN dungeon_join, rbx, rbp
cmp dword ptr [r15 + PLAYER_dg], 0
jne 9f
mov ebx, edi
xor ebp, ebp
EACH qword ptr [rip + online]
cmp [r15 + PLAYER_index], ebx
jne 1f
call dungeon_open
cmovnc rbp, r14
1: ENDEACH
test rbp, rbp
jz 8f
mov edi, ENTRY
call scroll_take
jc 9f
mov rdi, rbp
mov byte ptr [r15 + PLAYER_goal + WORLD_NAME + 1], 0
call world_enter
GO dungeon_start
8: BUBBLE dg_shut
9: RET
END

FN runners_count, rbx
xor ebx, ebx
EACH qword ptr [r14 + LIVE_present]
cmp dword ptr [r15 + PLAYER_dg], RUNS
jne 1f
inc ebx
1: ENDEACH
mov eax, ebx
RET
END

FN runners_move, rbx
mov ebx, edi
EACH qword ptr [r14 + LIVE_present]
cmp dword ptr [r15 + PLAYER_dg], RUNS
jne 1f
mov [r15 + PLAYER_spawn], ebx
mov dword ptr [r15 + PLAYER_dg_buys], 0
mov dword ptr [r15 + PLAYER_dg_ready], 0
mov rax, [rip + now_ms]
add rax, 2000
mov [r15 + PLAYER_ghost_at], rax
mov edi, ebx
call place_at
1: ENDEACH
RET
END

FN room_start, rbx, rbp, r12
mov [r14 + LIVE_dg_room], edi
mov ebx, edi
mov dword ptr [r14 + LIVE_dg_state], FIGHT
call runners_count
mov [r14 + LIVE_dg_party], eax
call room_cell
mov ebp, eax
mov edi, eax
call room_door
mov edi, eax
call runners_move
cmp ebp, BOSS_CELL
je 5f
mov edi, 3
call dice
mov ecx, ebx
shr ecx, 1
lea r12d, [rax + rcx + 3]
add r12d, [r14 + LIVE_dg_party]
lea rax, [rbx + 1]
HERALD dg_room, num rax, num r12
1: lea edi, [rbx + 4]
mov eax, FIRST_BOSS
cmp edi, eax
cmova edi, eax
call dice
mov edi, eax
call foe_new
dec r12d
jnz 1b
RET
5: mov eax, [rip + now_s]
add eax, SPECIAL_S
mov [r14 + LIVE_dg_special], eax
mov ebx, [r14 + LIVE_dg_boss]
cmp ebx, B_BALL
jne 6f
mov ebp, BLOCKS
7: lea edi, [rbp + (2 * CELL_H + 12) * WIDE + CELL_W + 12]
mov esi, LOOSE
call dungeon_put
dec ebp
jnz 7b
mov edi, (2 * CELL_H + 6) * WIDE + CELL_W + 6
mov esi, PORTAL
call dungeon_put
mov edi, (2 * CELL_H + 6) * WIDE + CELL_W + 26
mov esi, TURRET
call dungeon_put
6: mov edi, ebx
call foe_new
imul ecx, ebx, FOE_SIZE
AT rax, foes
add rcx, rax
FOLLOW rcx
HERALD dg_boss_in, str rax
RET
END

FN dungeon_put
mov [r14 + rdi * 8 + PLACE_tiles], si
GO tile_send
END

FN room_spot, rbx
call room_cell
mov edi, eax
call room_corner
imul ebx, edx, WIDE
add ebx, ecx
mov edi, 20
call dice
lea ebx, [rbx + rax + 10]
mov edi, 13
call dice
imul eax, eax, WIDE
lea eax, [rax + rbx + 3 * WIDE]
RET
END

FN foe_row
movzx eax, word ptr [rbx + GHOST_owner]
imul eax, eax, FOE_SIZE
AT rcx, foes
add rcx, rax
RET
END

FN foe_new, rbx, rbp
mov ebp, edi
call room_spot
mov esi, eax
imul edi, ebp, FOE_SIZE
AT rax, foes
movzx edi, byte ptr [rax + rdi + FOE_npc]
call ghost_new
jc 9f
mov rbx, rax
mov [rbx + GHOST_owner], bp
call foe_row
movzx eax, word ptr [rcx + FOE_life]
cmp dword ptr [r14 + LIVE_dg_room], 0
je 1f
imul eax, [r14 + LIVE_dg_party]
1: mov [rbx + GHOST_by], eax
call foe_index
mov byte ptr [r14 + rax + LIVE_dg_sick], 0
add dword ptr [rbx + GHOST_at], 1500
clc
9: RET
END

FN foe_index
lea rax, [r14 + LIVE_ghosts]
neg rax
add rax, rbx
shr eax, 5
RET
END

FN foes_tick, rbx, rbp
lea rbx, [r14 + LIVE_ghosts]
mov ebp, GHOSTS
1: cmp byte ptr [rbx + GHOST_type], 0
je 5f
mov rdi, rbx
cmp byte ptr [rbx + GHOST_leaves], 0
je 2f
mov ecx, [rip + now_ms]
sub ecx, [rbx + GHOST_at]
js 5f
call ghost_end
jmp 5f
2: call foe_index
cmp byte ptr [r14 + rax + LIVE_dg_sick], 0
je 3f
dec byte ptr [r14 + rax + LIVE_dg_sick]
mov esi, SICK_HURT
call foe_harm
cmp byte ptr [rbx + GHOST_leaves], 0
jne 5f
3: mov rdi, rbx
call ghost_step
mov ecx, [rip + now_ms]
sub ecx, [rbx + GHOST_at]
js 4f
call foe_think
4: call foe_touch
5: add rbx, GHOST_SIZE
dec ebp
jnz 1b
RET
END

FN runner_spot
cvttss2si eax, [r15 + PLAYER_place_x]
cvttss2si edx, [r15 + PLAYER_place_y]
RET
END

FN foe_spot
cvttss2si eax, [rbx + GHOST_x]
cvttss2si edx, [rbx + GHOST_y]
RET
END

FN foe_way
call foe_spot
mov ecx, eax
mov r8d, edx
call runner_spot
sub eax, ecx
sub edx, r8d
mov ecx, eax
imul ecx, ecx
mov r8d, edx
imul r8d, r8d
add ecx, r8d
RET
END

FN sight, rbx, rbp, r12, r13
call foe_spot
lea r8d, [rax + 16]
lea r9d, [rdx + 16]
call runner_spot
lea r10d, [rax + 10]
lea r11d, [rdx + 15]
sub r10d, r8d
sub r11d, r9d
mov eax, r10d
cdq
xor eax, edx
sub eax, edx
mov ecx, eax
mov eax, r11d
cdq
xor eax, edx
sub eax, edx
cmp ecx, eax
cmovb ecx, eax
shr ecx, 4
jz 8f
mov ebx, ecx
mov ebp, ecx
1: mov eax, r10d
imul eax, ebp
cdq
idiv ebx
lea r12d, [rax + r8]
sar r12d, 5
mov eax, r11d
imul eax, ebp
cdq
idiv ebx
add eax, r9d
sar eax, 5
imul eax, eax, WIDE
add eax, r12d
cmp eax, [r14 + PLACE_count]
jae 2f
movzx eax, word ptr [r14 + rax * 8 + PLACE_tiles]
ITEM_AT rax
cmp byte ptr [rax + ITEM_solid], 1
je 9f
2: dec ebp
jnz 1b
8: clc
RET
9: stc
RET
END

FN foe_near, rbp, r12
xor r12d, r12d
mov ebp, 0x7FFFFFFF
EACH qword ptr [r14 + LIVE_present]
cmp dword ptr [r15 + PLAYER_dg], RUNS
jne 1f
call foe_way
cmp ecx, ebp
jge 1f
mov ebp, ecx
mov r12, r15
1: ENDEACH
mov rax, r12
mov ecx, ebp
RET
END

FN foe_think, rbp, r12, r13
call foe_row
mov rbp, rcx
mov edi, 600
call dice
add eax, 600
add eax, [rip + now_ms]
mov [rbx + GHOST_at], eax
call foe_near
test rax, rax
jz 9f
mov r12, rax
mov r13d, ecx
cmp byte ptr [rbp + FOE_mode], CHASE
je 3f
cmp r13d, SEE * SEE
ja 2f
xchg r15, r12
call sight
jc 1f
mov eax, [rip + now_ms]
add eax, 2400
mov [rbx + GHOST_at], eax
call stand_tile
mov edi, PUFF
mov esi, eax
xor edx, edx
call particle
movzx edi, byte ptr [rbp + FOE_hurt]
call runner_hurt
mov r15, r12
RET
1: xchg r15, r12
2: cmp byte ptr [rbp + FOE_mode], STILL
je 9f
3: mov rax, [r12 + PLAYER_place_x]
cmp r13d, SEE * SEE * 4
jbe 4f
call room_spot
xor edx, edx
mov ecx, WIDE
div ecx
shl eax, 5
shl edx, 5
movd xmm0, edx
pinsrd xmm0, eax, 1
cvtdq2ps xmm0, xmm0
movq rax, xmm0
4: mov [rbx + GHOST_to_x], rax
movzx eax, byte ptr [rbp + FOE_speed]
cvtsi2ss xmm0, eax
movss [rbx + GHOST_speed], xmm0
mov rdi, rbx
mov esi, NPC_MOVE
call ghost_tell
9: RET
END

FN foe_touch
EACH qword ptr [r14 + LIVE_present]
cmp dword ptr [r15 + PLAYER_dg], RUNS
jne 1f
mov rax, [rip + now_ms]
cmp rax, [r15 + PLAYER_ghost_at]
jb 1f
call foe_way
cmp ecx, 28 * 28
ja 1f
mov rax, [rip + now_ms]
add rax, 1000
mov [r15 + PLAYER_ghost_at], rax
call foe_row
movzx edi, byte ptr [rcx + FOE_hurt]
call runner_hurt
1: ENDEACH
RET
END

FN runner_hurt
cmp dword ptr [r15 + PLAYER_dg_ward], 0
je 1f
mov eax, [rip + now_ms]
mov ecx, eax
sub eax, [r15 + PLAYER_dg_ward_at]
cmp eax, WARD_MS
jb 1f
mov [r15 + PLAYER_dg_ward_at], ecx
NOTICE dg_block
RET
1: sub [r15 + PLAYER_dg_hp], edi
jg runner_told
inc dword ptr [r15 + PLAYER_dg_deaths]
mov eax, [r15 + PLAYER_dg_max]
mov [r15 + PLAYER_dg_hp], eax
mov rax, [rip + now_ms]
add rax, 4000
mov [r15 + PLAYER_ghost_at], rax
dec dword ptr [r15 + PLAYER_dg_lives]
jz 2f
mov eax, [r15 + PLAYER_dg_lives]
NOTICE dg_died, num rax
GO on_respawn
2: mov dword ptr [r15 + PLAYER_dg], FALLEN
mov eax, [rip + now_s]
add eax, FALL_WAITS
mov [r15 + PLAYER_dg_ends], eax
call on_respawn
GO dungeon_page
runner_told: mov eax, [r15 + PLAYER_dg_hp]
mov ecx, [r15 + PLAYER_dg_max]
mov edx, [r15 + PLAYER_dg_lives]
NOTICE dg_life, num rax, num rcx, num rdx
RET
END

FN on_fell
test r14, r14
jz 1f
cmp dword ptr [r14 + LIVE_rule], RULE_DUNGEON
jne 1f
cmp dword ptr [r15 + PLAYER_dg], RUNS
jne 1f
mov edi, SPIKE_HURT
cmp [r15 + PLAYER_dg_hp], edi
jbe 2f
call runner_hurt
1: GO on_respawn
2: GO runner_hurt
END

FN on_fell_spike
test r14, r14
jz 1f
cmp dword ptr [r14 + LIVE_rule], RULE_DUNGEON
je 2f
1: GO on_respawn_spike
2: GO on_fell
END

FN foe_hit, rbx, rbp, r12, r13
cmp dword ptr [r15 + PLAYER_dg], RUNS
jne 9f
mov ebp, edi
mov eax, [r15 + PLAYER_dg_arm]
imul eax, eax, 12
AT r12, arms
add r12, rax
lea rbx, [r14 + LIVE_ghosts]
mov r13d, GHOSTS
push 0
push 0
1: cmp byte ptr [rbx + GHOST_type], 0
je 3f
cmp byte ptr [rbx + GHOST_leaves], 0
jne 3f
call foe_way
movzx r8d, word ptr [r12 + 2]
imul r8d, r8d
cmp ecx, r8d
ja 3f
cmp word ptr [r12 + 4], 0
je 2f
mov r9d, eax
mov r10d, ecx
call runner_spot
add eax, 10
mov ecx, eax
mov eax, ebp
xor edx, edx
mov r8d, WIDE
div r8d
shl edx, 5
add edx, 16
sub edx, ecx
imul edx, r9d
cmp edx, 0
jg 3f
mov ecx, r10d
mov rax, [rsp]
test rax, rax
jz 2f
cmp ecx, [rsp + 8]
jae 3f
2: push rcx
push rcx
call sight
pop rcx
pop rcx
jc 3f
mov [rsp + 8], rcx
mov [rsp], rbx
cmp word ptr [r12 + 4], 0
jne 3f
call swing_ready
jc 3f
call foe_strike
3: add rbx, GHOST_SIZE
dec r13d
jnz 1b
pop rbx
pop rcx
test rbx, rbx
jz 9f
mov eax, [rip + now_ms]
cmp word ptr [r12 + 4], 0
je 4f
call swing_ready
jc 8f
call foe_strike
4: call swing_ready
jc 8f
mov [r15 + PLAYER_dg_swing], eax
8: clc
RET
9: stc
RET
END

FN swing_ready
mov eax, [rip + now_ms]
mov ecx, eax
sub ecx, [r15 + PLAYER_dg_swing]
cmp ecx, SWING_MS
RET
END

FN foe_strike, rbp, r13
movzx ebp, word ptr [r12]
add ebp, [r15 + PLAYER_dg_bonus]
mov edi, 100
call dice
movzx ecx, word ptr [r12 + 6]
add ecx, [r15 + PLAYER_dg_crit]
add ecx, 5
cmp eax, ecx
jae 1f
movzx eax, word ptr [r12 + 8]
add eax, [r15 + PLAYER_dg_wound]
add eax, 150
imul eax, ebp
xor edx, edx
mov ecx, 100
div ecx
mov ebp, eax
1: mov eax, [rbx + GHOST_by]
cmp eax, ebp
cmova eax, ebp
add [r15 + PLAYER_dg_dealt], eax
imul ecx, eax, 2
imul ecx, [r15 + PLAYER_dg_vamp]
cmp word ptr [r12 + 10], BLOOD
jne 2f
sub ecx, eax
sub ecx, eax
2: mov eax, ecx
cdq
mov ecx, 100
idiv ecx
add eax, [r15 + PLAYER_dg_hp]
mov ecx, 1
cmp eax, ecx
cmovl eax, ecx
mov ecx, [r15 + PLAYER_dg_max]
cmp eax, ecx
cmovg eax, ecx
mov [r15 + PLAYER_dg_hp], eax
cmp word ptr [r12 + 10], TOXIC
jne 3f
call foe_index
mov byte ptr [r14 + rax + LIVE_dg_sick], SICK
3: mov esi, ebp
call foe_harm
cmp dword ptr [r15 + PLAYER_dg_boom], 0
je 9f
mov edi, 5
call dice
test eax, eax
jnz 9f
call foe_boom
9: RET
END

FN foe_boom, rbx, r12, r13
shr ebp, 1
mov r13, rbx
call foe_tile
mov edi, PUFF
mov esi, eax
xor edx, edx
call particle
lea rbx, [r14 + LIVE_ghosts]
mov r12d, GHOSTS
1: cmp byte ptr [rbx + GHOST_type], 0
je 2f
cmp byte ptr [rbx + GHOST_leaves], 0
jne 2f
cmp rbx, r13
je 2f
movq xmm2, [rbx + GHOST_x]
movq xmm1, [r13 + GHOST_x]
subps xmm2, xmm1
call way_long
cvttss2si eax, xmm3
cmp eax, BLAST
ja 2f
mov esi, ebp
call foe_harm
2: add rbx, GHOST_SIZE
dec r12d
jnz 1b
RET
END

FN foe_tile
call foe_spot
sar eax, 5
sar edx, 5
imul edx, edx, WIDE
add eax, edx
RET
END

FN foe_harm, rbp, r12
sub [rbx + GHOST_by], esi
jle 2f
mov rdi, rbx
mov esi, NPC_OUCH
call ghost_tell
cmp word ptr [rbx + GHOST_owner], FIRST_BOSS
jb 9f
call foe_row
movzx r12d, word ptr [rcx + FOE_life]
imul r12d, [r14 + LIVE_dg_party]
FOLLOW rcx
mov ecx, [rbx + GHOST_by]
NOTICE dg_foe, str rax, num rcx, num r12
shr r12d, 1
cmp [rbx + GHOST_by], r12d
ja 9f
call loose_fall
9: RET
2: mov rdi, rbx
mov esi, NPC_DIE
call ghost_leave
call foe_row
movzx ebp, word ptr [rcx + FOE_souls]
mov edi, ebp
GO souls_share
END

FN loose_fall, rbp
cmp dword ptr [r14 + LIVE_dg_boss], B_BALL
jne 9f
cmp word ptr [r14 + ((2 * CELL_H + 12) * WIDE + CELL_W + 13) * 8 + PLACE_tiles], LOOSE
jne 9f
mov ebp, BLOCKS
1: lea edi, [rbp + (2 * CELL_H + 12) * WIDE + CELL_W + 12]
xor esi, esi
call dungeon_put
dec ebp
jnz 1b
9: RET
END

FN souls_share, rbx
mov ebx, edi
test ebx, ebx
jz 9f
EACH qword ptr [r14 + LIVE_present]
cmp dword ptr [r15 + PLAYER_dg], RUNS
jne 1f
imul eax, [r15 + PLAYER_dg_reap], 20
add eax, 100
imul eax, ebx
xor edx, edx
mov ecx, 100
div ecx
add [r15 + PLAYER_dg_souls], eax
add [r15 + PLAYER_dg_got], eax
mov eax, [r15 + PLAYER_dg_souls]
NOTICE dg_souls_now, num rax
1: ENDEACH
9: RET
END

FN dungeon_hit
cmp r12d, KEEPER
jne 1f
call shop_show
clc
RET
1: cmp r12d, CHEST
jne 9f
cmp dword ptr [r15 + PLAYER_dg], RUNS
jne 9f
mov word ptr [rbp], 0
mov edi, ebx
call tile_send
mov edi, PUFF
mov esi, ebx
xor edx, edx
call particle
mov edi, CHEST_SOULS
call souls_share
9: clc
RET
END

FN boss_find
lea rbx, [r14 + LIVE_ghosts]
mov ecx, GHOSTS
1: cmp byte ptr [rbx + GHOST_type], 0
je 2f
cmp word ptr [rbx + GHOST_owner], FIRST_BOSS
jae 3f
2: add rbx, GHOST_SIZE
dec ecx
jnz 1b
stc
3: RET
END

FN boss_special, rbx, rbp
call boss_find
jc 9f
cmp byte ptr [rbx + GHOST_leaves], 0
jne 9f
movzx ebp, word ptr [rbx + GHOST_owner]
cmp ebp, B_CHUNK
je 1f
cmp ebp, B_BALL
jne 2f
1: cmp dword ptr [r14 + LIVE_haunts], 7
ja 2f
mov edi, 8
cmp ebp, B_CHUNK
je 3f
mov edi, FIRST_BOSS
call dice
mov edi, eax
3: call foe_new
2: EACH qword ptr [r14 + LIVE_present]
cmp dword ptr [r15 + PLAYER_dg], RUNS
jne 5f
call foe_way
cmp ecx, NEAR * NEAR
ja 4f
cmp ebp, B_DIAMOND
jne 6f
mov edi, 80
call runner_hurt
jmp 5f
6: cmp ebp, B_GOLEM
jne 4f
mov ecx, [r15 + PLAYER_netid]
SAY me, freeze, big rcx, big 2
mov ecx, [r15 + PLAYER_netid]
SAY me, freeze_later, big rcx, big 1500, big 0
jmp 5f
4: cmp ebp, B_BALL
jne 5f
call sight
jc 5f
mov edi, 40
call runner_hurt
5: ENDEACH
9: RET
END

FN dungeon_tick
AT rdi, dungeon_second
call worlds_each
EACH qword ptr [rip + online]
mov eax, [r15 + PLAYER_dg]
test eax, eax
jz 5f
test r14, r14
jz 1f
cmp dword ptr [r14 + LIVE_rule], RULE_DUNGEON
je 2f
1: cmp eax, DONE
je 3f
xor edi, edi
call run_ends
3: mov dword ptr [r15 + PLAYER_dg], 0
jmp 5f
2: cmp eax, RUNS
je 5f
mov ecx, [rip + now_s]
cmp ecx, [r15 + PLAYER_dg_ends]
jb 5f
cmp eax, DONE
je 4f
xor edi, edi
call run_ends
jmp 5f
4: mov dword ptr [r15 + PLAYER_dg], 0
call on_quit_to_exit
5: ENDEACH
RET
END

FN dungeon_second, rbx, rbp
cmp dword ptr [r14 + LIVE_rule], RULE_DUNGEON
jne 9f
call runners_count
test eax, eax
jz 9f
mov eax, [rip + now_s]
cmp eax, [r14 + LIVE_ends]
jb 8f
EACH qword ptr [r14 + LIVE_present]
mov eax, [r15 + PLAYER_dg]
dec eax
cmp eax, FALLEN - 1
ja 1f
xor edi, edi
call run_ends
1: ENDEACH
RET
8: xor ebp, ebp
EACH qword ptr [r14 + LIVE_present]
cmp dword ptr [r15 + PLAYER_dg], RUNS
jne 1f
cmp dword ptr [r15 + PLAYER_dg_ready], 0
sete al
movzx eax, al
or ebp, eax
cmp dword ptr [r15 + PLAYER_dg_aura], 0
je 1f
mov eax, [rip + now_s]
mov ecx, eax
sub eax, [r15 + PLAYER_dg_aura_at]
cmp eax, AURA_S
jb 1f
mov [r15 + PLAYER_dg_aura_at], ecx
call aura_heal
1: ENDEACH
mov eax, [r14 + LIVE_dg_state]
cmp eax, SHOP
ja 9f
je 5f
call room_cell
cmp eax, BOSS_CELL
jne 2f
mov eax, [rip + now_s]
cmp eax, [r14 + LIVE_dg_special]
jb 2f
add eax, SPECIAL_S
mov [r14 + LIVE_dg_special], eax
call boss_special
2: call room_cell
cmp eax, BOSS_CELL
jne 3f
call boss_find
jnc 9f
mov dword ptr [r14 + LIVE_dg_state], OVER
call ghosts_gone
EACH qword ptr [r14 + LIVE_present]
mov eax, [r15 + PLAYER_dg]
dec eax
cmp eax, FALLEN - 1
ja 4f
inc dword ptr [r15 + PLAYER_dg_rooms]
mov edi, 1
call run_ends
4: ENDEACH
RET
3: cmp dword ptr [r14 + LIVE_haunts], 0
jne 9f
EACH qword ptr [r14 + LIVE_present]
cmp dword ptr [r15 + PLAYER_dg], RUNS
jne 6f
inc dword ptr [r15 + PLAYER_dg_rooms]
TELL dg_shop_hello
6: ENDEACH
mov dword ptr [r14 + LIVE_dg_state], SHOP
mov eax, [rip + now_s]
add eax, SHOP_LASTS
mov [r14 + LIVE_dg_until], eax
mov edi, SHOP_CELL
call room_door
mov edi, eax
GO runners_move
5: test ebp, ebp
jz 7f
mov eax, [rip + now_s]
cmp eax, [r14 + LIVE_dg_until]
jb 9f
7: mov edi, [r14 + LIVE_dg_room]
inc edi
GO room_start
9: RET
END

FN ghosts_gone, rbx, rbp
lea rbx, [r14 + LIVE_ghosts]
mov ebp, GHOSTS
1: cmp byte ptr [rbx + GHOST_type], 0
je 2f
mov rdi, rbx
call ghost_end
2: add rbx, GHOST_SIZE
dec ebp
jnz 1b
RET
END

FN aura_heal, rbx
movups xmm0, [r15 + PLAYER_place_x]
movq rbx, xmm0
EACH qword ptr [r14 + LIVE_present]
cmp dword ptr [r15 + PLAYER_dg], RUNS
jne 1f
movq xmm2, rbx
movq xmm1, [r15 + PLAYER_place_x]
subps xmm2, xmm1
call way_long
cvttss2si eax, xmm3
cmp eax, NEAR
ja 1f
mov eax, [r15 + PLAYER_dg_hp]
add eax, AURA_HEAL
mov ecx, [r15 + PLAYER_dg_max]
cmp eax, ecx
cmova eax, ecx
mov [r15 + PLAYER_dg_hp], eax
1: ENDEACH
RET
END

FN run_ends, rbx, rbp, r12
mov ebx, edi
imul ebp, [r15 + PLAYER_dg_rooms], 100
mov eax, [r15 + PLAYER_dg_dealt]
xor edx, edx
mov ecx, 20
div ecx
add ebp, eax
mov eax, [r15 + PLAYER_dg_got]
xor edx, edx
mov ecx, 5
div ecx
add ebp, eax
imul eax, [r15 + PLAYER_dg_deaths], 200
xor ecx, ecx
sub ebp, eax
cmovs ebp, ecx
mov r12d, -500
test ebx, ebx
jz 1f
mov eax, 2500
cmp ebp, eax
cmovb eax, ebp
xor edx, edx
mov ecx, 500
div ecx
imul r12d, eax, 500
1: mov rcx, [r15 + PLAYER_account]
mov eax, [rcx + STAT_dungeon_points]
xor edx, edx
add eax, r12d
cmovs eax, edx
mov [rcx + STAT_dungeon_points], eax
TOUCH rcx
mov dword ptr [r15 + PLAYER_dg], DONE
mov eax, [rip + now_s]
add eax, DONE_WAITS
mov [r15 + PLAYER_dg_ends], eax
test r14, r14
jz 9f
cmp dword ptr [r14 + LIVE_rule], RULE_DUNGEON
jne 9f
call page_begin
AT rax, dg_failed
AT rcx, dg_cleared
test ebx, ebx
cmovnz rax, rcx
SHOW dlg_dg_done, str rax
mov eax, [r15 + PLAYER_dg_rooms]
mov ecx, [r15 + PLAYER_dg_dealt]
mov edx, [r15 + PLAYER_dg_got]
mov r8d, [r15 + PLAYER_dg_deaths]
SHOW dlg_dg_score, num rax, num rcx, num rdx, num r8, num rbp
call league_name
mov rcx, [r15 + PLAYER_account]
mov ecx, [rcx + STAT_dungeon_points]
movsxd r12, r12d
SHOW dlg_dg_rank, str rax, num rdx, num rcx, num r12
call page_send
test ebx, ebx
jz 9f
FEAT F_RUN, 1, 9
mov rcx, [r15 + PLAYER_account]
mov eax, [rip + now_s]
cmp eax, [rcx + STAT_dungeon_pass]
jb 2f
cmp ebp, 500
jb 9f
2: call run_prize
call run_prize
9: RET
END

FN run_prize
call league
lea edi, [rax + 1]
call dice
lea edi, [rax + PRIZE_PULL]
call pull
call prize_give
cmp dword ptr [rip + holiday], WINTER
jne 9f
mov edi, 10
call dice
test eax, eax
jnz 9f
mov edi, WINTER_PULL
call pull
GO prize_give
9: RET
END

FN on_dungeon_word
GO dungeon_page
END

FN dungeon_page, rbx, rbp
call scroll_now
mov ebx, [rcx + STAT_scroll_at]
call page_begin
cmp dword ptr [r15 + PLAYER_dg], RUNS
jb 2f
je 1f
cmp dword ptr [r15 + PLAYER_dg], DONE
je 9f
mov rcx, [r15 + PLAYER_account]
mov eax, [rcx + STAT_scrolls]
SHOW dlg_dg_fallen, num rax
jmp 8f
1: mov eax, [r15 + PLAYER_dg_hp]
mov ecx, [r15 + PLAYER_dg_max]
mov edx, [r15 + PLAYER_dg_lives]
mov r8d, [r15 + PLAYER_dg_souls]
SHOW dlg_dg_run, num rax, num rcx, num rdx, num r8
jmp 8f
2: mov rcx, [r15 + PLAYER_account]
mov edx, SCROLL_EVERY
mov r8d, SCROLL_PASS
mov eax, [rip + now_s]
cmp eax, [rcx + STAT_dungeon_pass]
cmovb edx, r8d
add edx, ebx
sub edx, eax
mov eax, edx
xor edx, edx
mov r8d, 60
div r8d
lea edx, [rax + 1]
mov eax, [rcx + STAT_scrolls]
SHOW dlg_dg, num rax, num rdx
call league_name
mov rcx, [r15 + PLAYER_account]
mov ecx, [rcx + STAT_dungeon_points]
SHOW dlg_dg_league, str rax, num rdx, num rcx
mov rcx, [r15 + PLAYER_account]
mov eax, [rcx + STAT_dungeon_pass]
sub eax, [rip + now_s]
jbe 3f
xor edx, edx
mov ecx, 3600
div ecx
inc eax
SHOW dlg_dg_pass, num rax
3: SHOW dlg_dg_start
mov rbx, [r15 + PLAYER_account]
EACH qword ptr [rip + online]
call dungeon_open
jc 4f
mov rax, [r15 + PLAYER_account]
mov esi, [rax + ACCOUNT_id]
mov rdi, rbx
call friend_is
jc 4f
mov eax, [r15 + PLAYER_index]
SHOW dlg_dg_join, num rax, str [r15 + PLAYER_name]
4: ENDEACH
8: SHOW dlg_dg_end
call page_send
9: RET
END

FN shop_show, rbx, rbp
cmp dword ptr [r14 + LIVE_dg_state], SHOP
jne 9f
cmp dword ptr [r15 + PLAYER_dg], RUNS
jne 9f
call page_begin
mov eax, [r15 + PLAYER_dg_souls]
mov ecx, BUYS
sub ecx, [r15 + PLAYER_dg_buys]
SHOW dlg_dg_shop, num rax, num rcx
xor ebx, ebx
AT rbp, powers
1: movzx eax, word ptr [rbp + 8]
cmp [r15 + rbx + PLAYER_dg_have], al
jae 2f
movzx eax, word ptr [rbp]
mov ecx, eax
ITEM_NAME rcx
movzx edx, word ptr [rbp + 2]
SHOW dlg_dg_power, num rbx, str rcx, num rdx, num rax
2: add rbp, 10
inc ebx
cmp ebx, powers_rows
jb 1b
SHOW dlg_dg_shop_end
GO page_send
9: RET
END

FN power_buy, rbx, rbp
cmp edi, powers_rows
jae 9f
cmp dword ptr [r14 + LIVE_dg_state], SHOP
jne 9f
cmp dword ptr [r15 + PLAYER_dg], RUNS
jne 9f
cmp dword ptr [r15 + PLAYER_dg_buys], BUYS
jae 7f
mov ebx, edi
lea eax, [rdi + rdi * 4]
AT rbp, powers
lea rbp, [rbp + rax * 2]
movzx eax, word ptr [rbp + 8]
cmp [r15 + rbx + PLAYER_dg_have], al
jae 9f
movzx eax, word ptr [rbp + 2]
cmp [r15 + PLAYER_dg_souls], eax
jb 8f
sub [r15 + PLAYER_dg_souls], eax
inc byte ptr [r15 + rbx + PLAYER_dg_have]
inc dword ptr [r15 + PLAYER_dg_buys]
movzx ecx, word ptr [rbp + 4]
movzx eax, word ptr [rbp + 6]
cmp ecx, PLAYER_dg_arm - PLAYER_dg
jne 1f
mov dword ptr [r15 + PLAYER_dg_arm], 0
1: add [r15 + rcx + PLAYER_dg], eax
cmp ecx, PLAYER_dg_max - PLAYER_dg
jne 2f
add [r15 + PLAYER_dg_hp], eax
2: cmp word ptr [rbp], BERSERKER
jne 3f
sub dword ptr [r15 + PLAYER_dg_max], RAGE
3: mov eax, [r15 + PLAYER_dg_max]
cmp [r15 + PLAYER_dg_hp], eax
jbe 4f
mov [r15 + PLAYER_dg_hp], eax
4: GO shop_show
7: BUBBLE dg_enough
RET
8: BUBBLE dg_few_souls
9: RET
END

FN on_dungeon, rbx, rbp
KEY button
jc 9f
movzx ebx, byte ptr [rax]
lea rsi, [rax + 1]
xor ebp, ebp
cmp byte ptr [rsi], 0
je 1f
call number_read
jc 9f
mov ebp, eax
1: cmp ebx, 's'
jne 2f
GO dungeon_new
2: cmp ebx, 'j'
jne 3f
mov edi, ebp
GO dungeon_join
3: cmp dword ptr [r14 + LIVE_rule], RULE_DUNGEON
jne 9f
mov edi, ebp
cmp ebx, 'a'
jne 4f
GO power_buy
4: cmp ebx, 'g'
jne 5f
mov dword ptr [r15 + PLAYER_dg_ready], 1
RET
5: cmp ebx, 'q'
jne 6f
mov eax, [r15 + PLAYER_dg]
cmp eax, DONE
je 7f
test eax, eax
jz 7f
xor edi, edi
GO run_ends
7: mov eax, [rip + now_s]
mov [r15 + PLAYER_dg_ends], eax
RET
6: cmp ebx, 'l'
jne 9f
cmp dword ptr [r15 + PLAYER_dg], FALLEN
jne 9f
mov edi, LIFE_PRICE
call scroll_take
jc 9f
mov dword ptr [r15 + PLAYER_dg], RUNS
mov dword ptr [r15 + PLAYER_dg_lives], 1
call room_cell
mov ecx, SHOP_CELL
cmp dword ptr [r14 + LIVE_dg_state], SHOP
cmove eax, ecx
mov edi, eax
call room_door
mov [r15 + PLAYER_spawn], eax
mov edi, eax
call place_at
TELL dg_back
9: RET
END
