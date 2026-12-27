#include "core.inc"
#include "feats.inc"
#include "drop.inc"
#include "tables/table.inc"

.equ KEEP, 0xFFFF
.equ WIDE, 100
.equ HIGH, 60
.equ GROUND, 54
.equ RULE_TREK, 16
.equ SHAWL, 9072
.equ TOTEM, 2994
.equ TREASURE, 4368
.equ FENRIR, 4364
.equ WELL, 9020
.equ TOMB, 9022
.equ WELL_FULL, 8000
.equ SOUL_STEP, 16000
.equ LOST_EGG, 5994
.equ BASKET, 5998
.equ SAND, 12252
.equ CLAM, 12260
.equ PEARLS, 12250
.equ TICKET, 12266
.equ TRAINING, 13596
.equ CLAIM, 8776
.equ HORNS, 9036
.equ GEMS, 112
.equ EASTER, 32
.equ EGGS_OUT, 30
.equ TOMB_PULL, 29000
.equ RESCUE_PULL, 29003
.equ HALLS_PULL, 29004
.equ CLASH_PULL, 29010

STRUCT TREK
F item, 2
F worlds, 2
F lasts, 2
F sky, 1
F season, 1
F name
F make
F hello
ENDS

.macro TREK item, worlds, lasts, sky, season, name, make, hello
.short \item, \worlds, \lasts
.byte \sky, \season
LINK \name
LINK \make
LINK \hello
.endm

.macro CLIMB platform, hazard, floor, mark, marks, step, level
.short \platform, \hazard, \floor, \mark, \marks, \step, \level
.endm

CONST
#include "tables/treks.inc"

ROOM trek_pick, 4

FN use_trek, rbx, rbp, r12
AT rbx, treks
xor ebp, ebp
1: cmp [rbx + TREK_item], r12w
je 2f
add rbx, TREK_SIZE
inc ebp
jmp 1b
2: movzx eax, byte ptr [rbx + TREK_season]
test eax, eax
jz 3f
cmp eax, [rip + holiday]
je 3f
BUBBLE trek_season
stc
RET
3: movzx edi, word ptr [rbx + TREK_worlds]
call dice
mov [rip + trek_pick], eax
call shelf_blank
lea rcx, [rbx + TREK_name]
FOLLOW rcx
AT rdi, shelf_key + 4
xor ecx, ecx
4: mov dl, [rax + rcx]
test dl, dl
jz 5f
mov [rdi + rcx], dl
inc ecx
jmp 4b
5: cmp word ptr [rbx + TREK_worlds], 1
je 6f
mov dl, [rip + trek_pick]
add dl, '1'
mov [rdi + rcx], dl
inc ecx
6: mov [rip + shelf_key], ecx
lea rcx, [rbx + TREK_make]
FOLLOW rcx
mov rdx, rax
lea edi, [rbp + RULE_TREK]
movzx esi, word ptr [rbx + TREK_lasts]
call rule_world
jnc 7f
RET
7: mov cl, [rbx + TREK_sky]
mov [rax + PLACE_head + WORLDHEAD_weather], cl
push rax
push rax
mov edi, r12d
or esi, -1
call bag_change
pop rdi
pop rax
mov byte ptr [r15 + PLAYER_goal + WORLD_NAME + 1], 0
call world_enter
movzx eax, word ptr [rbx + TREK_lasts]
add eax, [rip + now_s]
mov [r15 + PLAYER_trek_ends], eax
inc ebp
mov [r15 + PLAYER_trek], ebp
xor eax, eax
mov [r15 + PLAYER_trek_got], eax
mov [r15 + PLAYER_trek_load], eax
mov [r15 + PLAYER_souls], eax
mov [r15 + PLAYER_wells], rax
mov [r15 + PLAYER_wells + 4], rax
cmp r12d, 2992
jne 8f
mov edi, SHAWL
call wearing
jc 8f
add dword ptr [r15 + PLAYER_trek_ends], 60
8: lea rcx, [rbx + TREK_hello]
FOLLOW rcx
mov rsi, rax
TELL
mov edi, r12d
call hear_item
stc
RET
END

FN trek_tick, rbx
EACH qword ptr [rip + online]
mov ebx, [r15 + PLAYER_trek]
test ebx, ebx
jz 5f
test r14, r14
jz 1f
lea eax, [rbx + RULE_TREK - 1]
cmp [r14 + LIVE_rule], eax
je 2f
1: and dword ptr [r15 + PLAYER_trek], 0
jmp 5f
2: mov ebx, [r15 + PLAYER_trek_ends]
sub ebx, [rip + now_s]
jle 3f
cmp ebx, 60
je 4f
cmp ebx, 30
je 4f
cmp ebx, 10
jne 5f
4: BUBBLE trek_left, num rbx
jmp 5f
3: cmp dword ptr [r15 + PLAYER_trek_ends], 1
je 6f
call egg_prize
TELL trek_over
6: call on_quit_to_exit
5: ENDEACH
RET
END

FN egg_prize, rbx
mov eax, [r14 + LIVE_rule]
cmp eax, RULE_TREK + TREK_EGG
jne 9f
mov ebx, [r15 + PLAYER_trek_got]
shr ebx, 2
cmp ebx, 4
mov eax, 4
cmova ebx, eax
1: mov edi, RESCUE_PULL
call trek_give
dec ebx
jns 1b
9: RET
END

FN trek_give
call pull
GO prize_give
END

FN prize_give, rbx, rbp
mov ebx, edi
mov ebp, esi
cmp edi, GEMS
jne 1f
and dword ptr [rip + rows_used], 0
call row_put
call rows_trade
RET
1: call bag_give
ITEM_NAME rbx
TELL trek_prize, num rbp, str rbx
RET
END

FN trek_touch
mov edi, ebx
GO trek_tread
END

FN trek_tread, rbx, rbp
mov ebx, edi
cmp dword ptr [r15 + PLAYER_trek], 0
je 9f
cmp dword ptr [r15 + PLAYER_trek_ends], 1
je 9f
movzx ebp, word ptr [r14 + rbx * 8 + PLACE_tiles]
cmp ebp, LOST_EGG
je egg_take
cmp ebp, BASKET
je egg_keep
cmp ebp, TOTEM
je wolf_won
cmp ebp, TREASURE
je halls_got
lea eax, [rbp - CLAIM]
cmp eax, 18
jb clash_won
9: RET
egg_take:
cmp dword ptr [r15 + PLAYER_trek_load], 0
jne 9b
mov dword ptr [r15 + PLAYER_trek_load], 1
mov word ptr [r14 + rbx * 8 + PLACE_tiles], 0
mov edi, ebx
call tile_send
BUBBLE egg_got
RET
egg_keep:
cmp dword ptr [r15 + PLAYER_trek_load], 0
je 9b
and dword ptr [r15 + PLAYER_trek_load], 0
inc dword ptr [r15 + PLAYER_trek_got]
mov eax, [r15 + PLAYER_trek_got]
BUBBLE egg_safe, num rax
call egg_back
RET
wolf_won:
lea rsi, [r14 + PLACE_name]
movzx ebx, byte ptr [rsi + 10]
sub ebx, '1'
mov rcx, [r15 + PLAYER_account]
bts dword ptr [rcx + STAT_wolves], ebx
TOUCH rcx
mov eax, [r15 + PLAYER_trek_ends]
sub eax, [rip + now_s]
jbe 1f
FEAT F_WOLF, eax
1: mov edi, TOTEM
call trek_give
inc ebx
FEAT F_RUN, 1, ebx
mov rcx, [r15 + PLAYER_account]
cmp dword ptr [rcx + STAT_wolves], 0x7F
jne 1f
and dword ptr [rcx + STAT_wolves], 0
mov edi, FENRIR
mov esi, 1
call prize_give
TELL wolf_all
1: call trek_leave
RET
halls_got:
movzx eax, word ptr [r14 + rbx * 2 + PLACE_values]
bts [r15 + PLAYER_trek_got], eax
jc 9b
AT rcx, halls
movzx edi, word ptr [rcx + rax * 4]
movzx esi, word ptr [rcx + rax * 4 + 2]
test esi, esi
jz 2f
call prize_give
jmp 3f
2: call trek_give
3: cmp dword ptr [r15 + PLAYER_trek_got], 15
jne 9b
FEAT F_RUN, 1, 8
TELL halls_all
RET
clash_won:
shr eax, 1
mov ebx, eax
mov edi, 1000
call dice
AT rcx, clash_odds
lea rcx, [rcx + rbx * 4]
movzx edx, word ptr [rcx]
movzx esi, word ptr [rcx + 2]
xor edi, edi
cmp eax, edx
setb dil
cmp eax, esi
adc edi, 0
mov ecx, [r15 + PLAYER_trek]
sub ecx, TREK_CLASH + 1
lea ecx, [rcx + rcx * 2]
lea edi, [rdi + rcx + CLASH_PULL]
call trek_give
call trek_leave
RET
END

FN trek_leave
mov dword ptr [r15 + PLAYER_trek_ends], 1
RET
END

FN egg_back, rbx
mov ebx, 1
call walk_spot
jc 9f
mov word ptr [r14 + rax * 8 + PLACE_tiles], LOST_EGG
mov edi, eax
call tile_send
9: RET
END

FN egg_drop
and dword ptr [r15 + PLAYER_trek_load], 0
BUBBLE egg_lost
GO egg_back
END

FN sand_broken
cmp r12d, CLAM
je 1f
cmp r12d, SAND
jne 8f
mov edi, 14
call dice
test eax, eax
jnz 9f
mov word ptr [rbp], CLAM
mov edi, ebx
call tile_send
jmp 9f
1: mov edi, 6
call dice
mov edi, 10
xor ecx, ecx
test eax, eax
jnz 2f
mov edi, 91
mov ecx, 9
2: push rcx
push rcx
call dice
pop rcx
pop rcx
lea esi, [rax + rcx + 1]
cmp dword ptr [r15 + PLAYER_trek], TREK_BEACH + 2
jne 3f
cmp esi, 10
mov eax, 10
cmova esi, eax
3: mov edi, PEARLS
call prize_give
9: stc
RET
8: clc
RET
END

FN well_page
movzx edi, word ptr [r14 + rbx * 2 + PLACE_values]
movzx eax, word ptr [r15 + PLAYER_wells + rdi * 2]
mov ecx, [r15 + PLAYER_souls]
SHOW dlg_well, num rax, num rcx
RET
END

FN on_well, rbx, rbp, r12, r13
cmp word ptr [r14 + rdi * 8 + PLACE_tiles], WELL
jne 9f
cmp dword ptr [r15 + PLAYER_trek], 0
je 9f
movzx r13d, word ptr [r14 + rdi * 2 + PLACE_values]
KEYNUM feed
jc 9f
mov ebx, eax
mov edi, eax
AT rax, item_tradable
AT rdx, item_cannot_leave
call item_allowed
jc 9f
mov esi, ebx
call bag_count
jc 9f
mov r12d, eax
mov eax, ebx
ITEM_AT rax
movzx ebp, word ptr [rax + ITEM_rarity]
lea ecx, [rbp - 10]
cmp ecx, 190
ja 7f
mov eax, WELL_FULL
movzx ecx, word ptr [r15 + PLAYER_wells + r13 * 2]
sub eax, ecx
xor edx, edx
div ebp
cmp eax, r12d
cmova eax, r12d
test eax, eax
jz 8f
mov r12d, eax
mov edi, ebx
mov esi, eax
neg esi
call bag_change
imul ebp, r12d
add [r15 + PLAYER_wells + r13 * 2], bp
add [r15 + PLAYER_souls], ebp
ITEM_NAME rbx
mov ecx, [r15 + PLAYER_souls]
TELL well_fed, num r12, str rbx, num rbp, num rcx
RET
7: BUBBLE well_picky
RET
8: BUBBLE well_full
9: RET
END

FN tomb_page
mov eax, [r15 + PLAYER_souls]
push rax
push rax
SHOW dlg_tomb, num rax
pop rax
pop rax
cmp eax, SOUL_STEP
jb 1f
SHOW dlg_tomb_claim
1: SHOW dlg_tomb_end
RET
END

FN on_tomb, rbx
cmp word ptr [r14 + rdi * 8 + PLACE_tiles], TOMB
jne 9f
KEY button
jc 9f
mov eax, [r15 + PLAYER_souls]
xor edx, edx
mov ecx, SOUL_STEP
div ecx
test eax, eax
jz 9f
mov ecx, 3
cmp eax, ecx
cmova eax, ecx
lea edi, [rax + TOMB_PULL - 1]
and dword ptr [r15 + PLAYER_souls], 0
call trek_give
mov edi, HORNS
call wearing
jc 1f
mov edi, 250
call xp_give
1: call trek_leave
9: RET
END

FN bare_make
mov r14, rdi
add rdi, PLACE_tiles
mov ecx, [r14 + PLACE_count]
xor eax, eax
rep stosq
mov rdi, r14
mov esi, WIDE
mov edx, HIGH
call place_size
xor ecx, ecx
mov edx, GROUND
mov r8d, WIDE
mov r9d, HIGH - GROUND
mov esi, BEDROCK
mov edi, KEEP
GO box
END

FN start_make
mov ecx, 5
mov edx, GROUND - 2
mov esi, MAIN_DOOR
call dot
mov word ptr [r14 + ((GROUND - 1) * WIDE + 5) * 8 + PLACE_tiles], BEDROCK
RET
END

FN climb_make, rbx, rbp, r12, r13, r14, r15
mov r13, rsi
call bare_make
xor ecx, ecx
mov edx, GROUND - 1
mov r8d, WIDE
mov r9d, 1
movzx esi, word ptr [r13 + 4]
mov edi, KEEP
call box
mov ecx, 2
mov edx, GROUND - 1
mov r8d, 7
mov r9d, 1
movzx esi, word ptr [r13]
mov edi, KEEP
call box
call start_make
mov ebx, 10
mov ebp, GROUND - 3
mov r12d, 1
xor r15d, r15d
movzx eax, word ptr [r13 + 12]
push rax
push rax
1: inc r15d
mov ecx, ebx
mov edx, ebp
mov r8d, 2
mov r9d, 1
movzx esi, word ptr [r13]
mov edi, KEEP
call box
mov eax, r15d
xor edx, edx
movzx ecx, word ptr [r13 + 10]
div ecx
test edx, edx
jnz 2f
movzx ecx, word ptr [r13 + 8]
cmp eax, ecx
ja 2f
push rax
push rax
mov ecx, ebx
lea edx, [rbp - 1]
movzx esi, word ptr [r13 + 6]
cmp esi, CLAIM
jne 3f
lea esi, [rsi + rax * 2 - 2]
3: call dot
mov ecx, ebx
lea edx, [rbp - 1]
call cell
pop rcx
pop rcx
dec ecx
mov [r14 + rax * 2 + PLACE_values], cx
movzx eax, word ptr [r13 + 8]
dec eax
cmp ecx, eax
je 9f
2: test r15d, 1
jz 4f
lea ecx, [rbx + 2]
lea eax, [rbx - 1]
test r12d, r12d
cmovs ecx, eax
mov edx, ebp
movzx esi, word ptr [r13 + 2]
call dot
4: lea ebx, [rbx + r12 * 4]
lea eax, [rbx - 4]
cmp eax, WIDE - 10
jb 6f
neg r12d
lea ebx, [rbx + r12 * 8]
jmp 7f
6: dec dword ptr [rsp]
jnz 5f
7: sub ebp, 2
movzx eax, word ptr [r13 + 12]
mov [rsp], eax
5: cmp ebp, 5
ja 1b
9: pop rax
pop rax
RET
END

FN wolf_make
mov eax, [rip + trek_pick]
imul eax, eax, 14
AT rsi, climb_wolf
add rsi, rax
GO climb_make
END

FN halls_make
AT rsi, climb_halls
GO climb_make
END

FN clash_make
AT rsi, climb_clash
GO climb_make
END

FN floor_make, rbx, rbp, r12, r13
mov r13, rsi
call bare_make
xor ecx, ecx
xor edx, edx
mov r8d, WIDE
mov r9d, GROUND
mov esi, KEEP
movzx edi, word ptr [r13 + 6]
call box
xor ecx, ecx
mov edx, GROUND - 1
mov r8d, WIDE
mov r9d, 1
movzx esi, word ptr [r13]
mov edi, KEEP
call box
mov ebp, GROUND - 8
1: xor ecx, ecx
mov edx, ebp
mov r8d, WIDE
mov r9d, 1
movzx esi, word ptr [r13]
mov edi, KEEP
call box
mov r12d, 3
2: mov edi, 28
call dice
imul ecx, r12d, 32
lea ebx, [rax + rcx - 29]
xor r8d, r8d
3: push r8
push r8
mov ecx, ebx
lea edx, [rbp + r8]
mov r8d, 3
mov r9d, 1
movzx esi, word ptr [r13 + 2]
mov edi, KEEP
call box
pop r8
pop r8
add r8d, 2
cmp r8d, 6
jb 3b
dec r12d
jnz 2b
sub ebp, 7
cmp ebp, 8
ja 1b
call start_make
mov ebp, 40
4: mov ebx, 2
call walk_spot
jc 5f
movzx ecx, word ptr [r13 + 4]
mov [r14 + rax * 8 + PLACE_tiles], cx
5: dec ebp
jnz 4b
RET
END

FN walk_spot, rbp, r12
mov r12d, 200
1: mov edi, 7
call dice
imul ebp, eax, 7
add ebp, 10
mov edi, WIDE - 14
call dice
imul ecx, ebp, WIDE
lea eax, [rax + rcx + 12]
cmp word ptr [r14 + rax * 8 + PLACE_tiles], 0
jne 2f
movzx ecx, word ptr [r14 + rax * 8 + PLACE_tiles + WIDE * 8]
jrcxz 2f
ITEM_AT rcx
cmp byte ptr [rcx + ITEM_solid], 1
jne 2f
clc
RET
2: dec r12d
jnz 1b
stc
RET
END

FN mark_make, rbx, rbp
mov ebp, edi
xor ebx, ebx
dec esi
push rsi
push rsi
1: call walk_spot
jc 2f
mov [r14 + rax * 8 + PLACE_tiles], bp
mov [r14 + rax * 2 + PLACE_values], bx
2: cmp ebx, [rsp]
lea ebx, [rbx + 1]
jb 1b
pop rsi
pop rsi
RET
END

FN tomb_make, r14
AT rsi, floor_tomb
mov r14, rdi
call floor_make
mov edi, WELL
mov esi, 6
call mark_make
mov edi, TOMB
mov esi, 1
call mark_make
RET
END

FN rescue_make, r14
AT rsi, floor_rescue
mov r14, rdi
call floor_make
mov edi, LOST_EGG
mov esi, EGGS_OUT
call mark_make
mov edi, BASKET
mov esi, 4
call mark_make
RET
END

FN bouncer_make, rbx, r14
call bare_make
xor ecx, ecx
mov edx, GROUND - 1
mov r8d, WIDE
mov r9d, 1
mov esi, 442
mov edi, KEEP
call box
call start_make
AT rbx, shore
1: movzx esi, word ptr [rbx]
movzx ecx, word ptr [rbx + 2]
mov edx, GROUND - 2
call dot
add rbx, 4
cmp word ptr [rbx], 0
jne 1b
RET
END

FN bouncer_hit, r12
mov r12d, TICKET
mov esi, r12d
call bag_count
jnc 1f
mov r12d, TRAINING
mov esi, r12d
call bag_count
jnc 1f
BUBBLE bouncer_no
jmp 2f
1: call use_trek
2: clc
RET
END

FN beach_make, r14
call bare_make
mov ecx, 0
mov edx, 24
mov r8d, WIDE
mov r9d, GROUND - 24
mov esi, SAND
mov edi, KEEP
call box
mov word ptr [r14 + (22 * WIDE + 50) * 8 + PLACE_tiles], MAIN_DOOR
mov word ptr [r14 + (23 * WIDE + 50) * 8 + PLACE_tiles], BEDROCK
RET
END
