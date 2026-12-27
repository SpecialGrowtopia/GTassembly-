#include "core.inc"
#include "feats.inc"
#include "tables/table.inc"

.equ WINTER, 33
.equ RULE_GROWCH, 4
.equ BOUNCER, 12258
.equ TREE, 3200
.equ STUMP, 3202
.equ DECOR, 3204
.equ AXE, 3206
.equ FRAGMENT, 3208
.equ GIFT, 1360
.equ EGGNOG, 7466
.equ PIE, 7464
.equ GOBLIN, 4260
.equ SEAL, 9186
.equ KEEPER, 7482
.equ LOCKE, 2398
.equ LOCKER, 3682
.equ TREE_RIPE, 14400
.equ STUMP_LASTS, 600
.equ STUMP_REST, 60
.equ SPENT, 0x8000
.equ FULL, 100
.equ SKY_GROWCH, 12
.equ SKY_HAPPY, 13
.equ HAPPY_LASTS, 600
.equ HEART_STEP, 20
.equ HEART_MOST, 10
.equ HEART, PLACE_head + WORLDHEAD_spare
.equ POINTS, PLACE_head + WORLDHEAD_spare + 2
.equ WISH_MOST, 300
.equ GOBLIN_EVERY, 1800
.equ GOBLIN_WAITS, 30
.equ LOCKE_STAYS, 600
.equ GROUND, 54
.equ WIDE, 100

CONST
#include "tables/winters.inc"

ROOM goblin_next, 4
ROOM locke_ends, 4

FN growch_make, rbx, r14
AT rsi, climb_growch
mov rbx, rdi
call climb_make
mov r14, rbx
mov ebx, 20
1: mov ecx, ebx
mov edx, GROUND - 2
mov esi, TREE
call dot
add ebx, 8
cmp ebx, WIDE
jb 1b
RET
END

FN event_hit
cmp dword ptr [r14 + LIVE_rule], 8
jne 5f
GO dungeon_hit
5: cmp r12d, BOUNCER
jne 1f
GO bouncer_hit
1: cmp r12d, TREE
jne 2f
GO giving_hit
2: cmp r12d, 4858
jne 4f
GO station_hit
4: cmp r12d, LOCKE
jne 3f
cmp dword ptr [r14 + LIVE_locke], 0
jne 3f
GO locke_gone
3: GO fair_hit
END

FN giving_hit, r13
cmp dword ptr [r14 + LIVE_rule], RULE_GROWCH
jne 2f
call hand_item
cmp eax, AXE
je 1f
BUBBLE tree_axe
clc
RET
1: mov word ptr [rbp], STUMP
call tree_reset
mov edi, AXE
or esi, -1
call bag_change
mov edi, TREE
mov esi, 1
call prize_give
mov edi, 4
call dice
lea esi, [rax + 1]
mov edi, FRAGMENT
call prize_give
xor edi, edi
call wish_task
clc
RET
2: call tree_ripe
jc 9f
mov edi, ebx
xor esi, esi
call tile_can
jc 9f
movzx r13d, word ptr [r14 + rbx * 2 + PLACE_values]
and r13d, 0x7F
call tree_reset
cmp dword ptr [rip + holiday], WINTER
je 3f
mov word ptr [r14 + rbx * 2 + PLACE_values], SPENT
3: mov edi, r13d
call tree_prize
mov edi, eax
mov esi, 1
call prize_give
mov edi, 1
call xp_give
clc
RET
9: stc
RET
END

FN tree_reset
mov eax, [rip + now_s]
mov [r14 + rbx * 4 + PLACE_stamps], eax
mov word ptr [r14 + rbx * 2 + PLACE_values], 0
TOUCH r14
mov edi, ebx
GO tile_send
END

FN tree_ripe
mov eax, [rip + now_s]
sub eax, [r14 + rbx * 4 + PLACE_stamps]
cmp eax, TREE_RIPE
jb 1f
cmp dword ptr [rip + holiday], WINTER
je 2f
cmp word ptr [r14 + rbx * 2 + PLACE_values], SPENT
cmc
RET
1: stc
RET
2: clc
RET
END

FN tree_prize, rbx, rbp, r12, r13
AT rbx, tree_gifts
xor ebp, ebp
mov r12d, edi
1: cmp r12w, [rbx]
jb 2f
cmp r12w, [rbx + 2]
ja 2f
inc ebp
mov edi, ebp
call dice
test eax, eax
jnz 2f
movzx r13d, word ptr [rbx + 4]
2: add rbx, 6
AT rcx, tree_gifts + 6 * tree_gifts_rows
cmp rbx, rcx
jb 1b
mov eax, r13d
RET
END

FN giving_extra
mov eax, [rip + now_s]
sub eax, [r14 + rbx * 4 + PLACE_stamps]
mov [rdi + 2], eax
movzx ecx, word ptr [r14 + rbx * 2 + PLACE_values]
and ecx, 0x7F
mov [rdi + 1], cl
push rdi
call tree_ripe
pop rdi
setc [rdi]
add rdi, 6
RET
END

FN use_decor
cmp word ptr [r14 + rbx * 8 + PLACE_tiles], TREE
jne 8f
cmp dword ptr [r14 + LIVE_rule], RULE_GROWCH
je 8f
call tree_ripe
jnc 7f
movzx eax, word ptr [r14 + rbx * 2 + PLACE_values]
cmp eax, FULL
jae 6f
inc word ptr [r14 + rbx * 2 + PLACE_values]
cmp eax, FULL - 1
je 1f
mov edi, EGGNOG
call buff_has
jc 1f
mov edi, 4
call dice
cmp eax, 1
adc word ptr [r14 + rbx * 2 + PLACE_values], 0
1: mov edi, 1
call wish_task
movzx eax, word ptr [r14 + rbx * 2 + PLACE_values]
BUBBLE tree_dressed, num rax
clc
RET
6: BUBBLE tree_full
stc
RET
7: BUBBLE tree_waiting
stc
RET
8: BUBBLE tree_only
stc
RET
END

FN use_present
cmp dword ptr [r14 + LIVE_rule], RULE_GROWCH
jne 1f
cmp word ptr [r14 + rbx * 8 + PLACE_tiles], STUMP
je 3f
mov edi, ebx
call other_at
jnc 1f
call stand_tile
cmp eax, ebx
jne 2f
1: mov edi, 2
call wish_task
GO use_gift
2: GO growch_give
3: mov eax, [rip + now_s]
cmp eax, [r14 + LIVE_mood_rest]
jb 4f
add eax, STUMP_REST
mov [r14 + LIVE_mood_rest], eax
or edi, -1
call stumps_grow
BUBBLE stumps_back
stc
RET
4: BUBBLE stumps_wait
stc
RET
END

FN stumps_grow, rbx, rbp
mov ebp, edi
xor ebx, ebx
1: cmp word ptr [r14 + rbx * 8 + PLACE_tiles], STUMP
jne 2f
mov eax, [rip + now_s]
sub eax, [r14 + rbx * 4 + PLACE_stamps]
or eax, ebp
cmp eax, STUMP_LASTS
jb 2f
mov word ptr [r14 + rbx * 8 + PLACE_tiles], TREE
call tree_reset
2: inc ebx
cmp ebx, [r14 + PLACE_count]
jb 1b
RET
END

FN growch_give, rbx
cmp dword ptr [rip + holiday], WINTER
jne 8f
cmp byte ptr [r14 + PLACE_head + WORLDHEAD_weather], SKY_HAPPY
je 7f
mov edi, PIE
call buff_has
mov eax, 1
adc eax, 0
xor eax, 3
add [r14 + POINTS], eax
TOUCH r14
movzx ebx, word ptr [r14 + HEART]
imul ecx, ebx, HEART_STEP
add ecx, HEART_STEP
mov eax, [r14 + POINTS]
cmp eax, ecx
jae 1f
BUBBLE growch_grumbles, num rax, num rcx
clc
RET
1: and dword ptr [r14 + POINTS], 0
inc ebx
cmp ebx, HEART_MOST
mov eax, HEART_MOST
cmova ebx, eax
mov [r14 + HEART], bx
mov eax, [rip + now_s]
add eax, HAPPY_LASTS
mov [r14 + LIVE_mood], eax
mov edi, SKY_HAPPY
call sky_set
HERALD growch_grows, num rbx
clc
RET
7: BUBBLE growch_happy
stc
RET
8: BUBBLE growch_asleep
stc
RET
END

FN winter_tick
AT rdi, winter_world
call worlds_each
call goblin_tick
GO locke_tick
END

FN winter_world
mov eax, [r14 + LIVE_locke]
test eax, eax
jz 1f
mov ecx, [rip + now_s]
cmp ecx, [rip + locke_ends]
jb 1f
push rbx
lea ebx, [rax - 1]
call locke_gone
pop rbx
1: cmp dword ptr [r14 + LIVE_rule], RULE_GROWCH
jne 9f
cmp byte ptr [r14 + PLACE_head + WORLDHEAD_weather], SKY_HAPPY
jne 2f
mov eax, [rip + now_s]
cmp eax, [r14 + LIVE_mood]
jb 2f
mov edi, SKY_GROWCH
call sky_set
2: cmp dword ptr [rip + holiday], WINTER
je 3f
and word ptr [r14 + HEART], 0
3: xor edi, edi
GO stumps_grow
9: RET
END

FN locke_gone
and dword ptr [r14 + LIVE_locke], 0
mov word ptr [r14 + rbx * 8 + PLACE_tiles], 0
TOUCH r14
mov edi, ebx
call tile_send
clc
RET
END

FN locke_day
sub rsp, 24
mov rdi, rsp
call local_time
movzx eax, byte ptr [rsp + 2]
movzx ecx, word ptr [rsp]
movzx r8d, byte ptr [rsp + 6]
add rsp, 24
imul ecx, ecx, 12
add eax, ecx
dec r8d
xor esi, esi
cmp r8d, 14
jb 1f
sub r8d, 14
mov esi, 1
1: lea eax, [rsi + rax * 2]
imul eax, eax, 0x9E3779B1
shr eax, 16
xor edx, edx
mov ecx, 14
div ecx
cmp edx, r8d
RET
END

FN locke_tick, rbx, rbp
mov eax, [rip + now_s]
cmp eax, [rip + locke_ends]
jb 9f
call locke_day
jne 9f
call player_random
jc 9f
push r14
push r15
mov r15, rax
mov r14, [r15 + PLAYER_world]
cmp dword ptr [r14 + LIVE_rule], 0
jne 8f
call spot_free
jc 8f
mov ebx, eax
mov word ptr [r14 + rbx * 8 + PLACE_tiles], LOCKE
inc eax
mov [r14 + LIVE_locke], eax
mov eax, [rip + now_s]
add eax, LOCKE_STAYS
mov [rip + locke_ends], eax
mov edi, ebx
call tile_send
cmp dword ptr [r14 + LIVE_jams], 0
jne 1f
lea rcx, [r14 + PLACE_name]
HERALD locke_here, str rcx
jmp 8f
1: TELL_WORLD locke_quiet
8: pop r15
pop r14
9: RET
END

FN player_random, rbx, rbp
xor ebx, ebx
xor ebp, ebp
EACH qword ptr [rip + online]
test r14, r14
jz 1f
inc ebp
mov edi, ebp
call dice
test eax, eax
cmovz rbx, r15
1: ENDEACH
mov rax, rbx
cmp rbx, 1
RET
END

FN spot_free, rbx
mov ebx, 60
1: call stand_tile
sub eax, 6
push rax
push rax
mov edi, 13
call dice
pop rcx
pop rcx
add eax, ecx
cmp eax, [r14 + PLACE_count]
jae 2f
cmp dword ptr [r14 + rax * 8 + PLACE_tiles], 0
je 3f
2: dec ebx
jnz 1b
stc
RET
3: clc
RET
END

FN locke_page
cmp dword ptr [r14 + LIVE_locke], 0
jne 1f
call locke_gone
1: SHOW dlg_locke
mov edi, 7
2: push rdi
push rdi
call shop_rows
pop rdi
pop rdi
inc edi
cmp edi, 11
jb 2b
SHOW dlg_shop_end
RET
END

FN keeper_page
SHOW dlg_keeper
mov edi, 6
call shop_rows
SHOW dlg_shop_end
RET
END

FN sale_near, rbx, rbp, r12, r13
cmp edi, 15
je 9f
cmp edi, 6
cmc
jnc 9f
mov eax, LOCKE
mov ebx, KEEPER
cmovne ebx, eax
mov eax, LOCKER
cmp edi, 10
cmova ebx, eax
call stand_tile
lea r12d, [rcx - 4]
lea ebp, [rdx - 4]
mov r13d, 81
1: mov ecx, r12d
mov edx, ebp
call cell
jc 2f
cmp [rdi], bx
je 8f
2: inc r12d
mov eax, r13d
dec eax
xor edx, edx
mov ecx, 9
div ecx
test edx, edx
jnz 3f
sub r12d, 9
inc ebp
3: dec r13d
jnz 1b
BUBBLE sale_far
stc
9: RET
8: cmp ebx, LOCKER
clc
jne 9b
sub rdi, r14
sub rdi, PLACE_tiles
shr edi, 3
xor esi, esi
GO tile_can
END

FN season_year
sub rsp, 24
mov rdi, rsp
call local_time
movzx eax, word ptr [rsp]
cmp byte ptr [rsp + 2], 7
sbb eax, 0
add rsp, 24
RET
END

FN season_open, rbx
mov rbx, [r15 + PLAYER_account]
call season_year
cmp [rbx + STAT_season], eax
je 1f
mov [rbx + STAT_season], eax
and dword ptr [rbx + STAT_seals], 0
and dword ptr [rbx + STAT_wishes], 0
1: TOUCH rbx
mov rax, rbx
RET
END

FN wish_task, rbx
mov ebx, edi
cmp dword ptr [rip + holiday], WINTER
jne 9f
call season_open
call today
mov rdx, [r15 + PLAYER_account]
cmp [rdx + STAT_wish_day], eax
je 1f
mov [rdx + STAT_wish_day], eax
xor eax, eax
mov [rdx + STAT_wish_done], eax
mov [rdx + STAT_wish_done + 4], eax
mov [rdx + STAT_wish_done + 8], eax
1: inc dword ptr [rdx + rbx * 4 + STAT_wish_done]
AT rcx, wish_needs
movzx eax, byte ptr [rcx + rbx]
cmp [rdx + rbx * 4 + STAT_wish_done], eax
jne 9f
mov edi, 10
GO wish_add
9: RET
END

FN wish_add, rbx, rbp, r12
mov ebp, edi
xor r12d, r12d
call season_open
mov rbx, rax
1: mov eax, [rbx + STAT_wishes]
inc eax
xor edx, edx
mov ecx, 50
div ecx
imul ecx, eax, 50
add ecx, edx
cmp ecx, WISH_MOST
jb 2f
xor ecx, ecx
2: mov [rbx + STAT_wishes], ecx
test edx, edx
jnz 3f
add r12d, 20
test eax, 1
jnz 3f
add r12d, 10
3: dec ebp
jnz 1b
mov ecx, [rbx + STAT_wishes]
TELL wish_now, num rcx
test r12d, r12d
jz 9f
mov edi, r12d
GO seal_add
9: RET
END

FN seal_add, rbx, rbp, r12
mov ebp, edi
call season_open
mov ebx, [rax + STAT_seals]
add ebp, ebx
mov [rax + STAT_seals], ebp
TELL seal_now, num rbp
AT r12, seal_gifts
1: movzx eax, word ptr [r12]
cmp ebx, eax
jae 2f
cmp ebp, eax
jb 2f
movzx edi, word ptr [r12 + 2]
movzx esi, word ptr [r12 + 4]
call prize_give
2: add r12, 6
AT rcx, seal_gifts + 6 * seal_gifts_rows
cmp r12, rcx
jb 1b
RET
END

FN use_seal, rbx
mov esi, r12d
call bag_count
mov ebx, eax
mov edi, r12d
mov esi, eax
neg esi
call bag_change
mov edi, ebx
call seal_add
mov edi, r12d
call hear_item
stc
RET
END

FN use_wand
mov edi, WISH_MOST
call wish_add
clc
RET
END

FN winter_feat, rbx
cmp dword ptr [rip + holiday], WINTER
jne 9f
mov ebx, 1
cmp edi, F_VILLAIN
je 1f
cmp edi, F_FISH
je 1f
cmp edi, F_GEIGER
je 1f
mov ebx, 20
cmp edi, F_RUN
je 1f
cmp edi, F_SURGERY
jne 9f
mov edi, 4
call dice
lea ebx, [rax + 1]
1: mov edi, DECOR
mov esi, ebx
GO bag_give
9: RET
END

FN goblin_tick, rbx
mov eax, [rip + now_s]
cmp eax, [rip + goblin_next]
jb 1f
add eax, GOBLIN_EVERY
mov [rip + goblin_next], eax
cmp dword ptr [rip + holiday], WINTER
jne 1f
call player_random
jc 1f
push r14
push r15
mov r15, rax
mov r14, [r15 + PLAYER_world]
mov eax, [rip + now_s]
add eax, GOBLIN_WAITS
mov [r15 + PLAYER_goblin_asked], eax
xor ebx, ebx
call page_begin
SHOW dlg_goblin
call page_send
pop r15
pop r14
1: EACH qword ptr [rip + online]
mov eax, [r15 + PLAYER_goblin]
test eax, eax
jz 3f
cmp eax, [rip + now_s]
jbe 2f
test r14, r14
jz 3f
mov edi, goblin_toys_rows
call dice
AT rcx, goblin_toys
movzx ebx, word ptr [rcx + rax * 2]
call feet
mov edi, ebx
mov esi, 1
call drop_put
jmp 3f
2: call goblin_stop
3: ENDEACH
RET
END

FN goblin_stop
and dword ptr [r15 + PLAYER_goblin], 0
mov edi, GOBLIN
or esi, -1
call bag_change
TELL goblin_over
RET
END

FN on_goblin
KEY button
jc 9f
cmp byte ptr [rax], 'y'
jne 9f
mov eax, [rip + now_s]
cmp eax, [r15 + PLAYER_goblin_asked]
ja 9f
and dword ptr [r15 + PLAYER_goblin_asked], 0
add eax, GOBLIN_WAITS
mov edi, GOBLIN
mov esi, 1
push rax
push rax
call bag_change
pop rax
pop rax
jc 9f
mov [r15 + PLAYER_goblin], eax
mov edi, GOBLIN
call clothes_use
TELL goblin_go
9: RET
END
