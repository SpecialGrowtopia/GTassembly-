#include "core.inc"
#include "feats.inc"
#include "tables/table.inc"

.equ WHEEL_DELAY, 2000
.equ GEM_PILES, 10
.equ NOT_DRAWN, 0xC0
.equ PRIZE_ROW, 10
.equ CALENDAR_DAYS, 25
.equ SHEEP, 3888
.equ EASTER_CRATE, 8426
.equ SHEARS, 3914
.equ ESSENCE, 10660

CONST
#include "tables/loot.inc"
#include "tables/skies.inc"
.balign 8
wheel_red:
.set red, 0
.irp n, 1,3,5,7,9,12,14,16,18,19,21,23,25,27,30,32,34,36
.set red, red | 1 << \n
.endr
.quad red

ROOM prize_rows, 512

FN pair_find
1: cmp [rdx], di
je 2f
add rdx, 4
dec ecx
jnz 1b
stc
RET
2: movzx eax, word ptr [rdx + 2]
RET
END

FN pull
AT rdx, pulls
mov ecx, pulls_rows
call pair_find
jc 1f
mov edi, eax
xor esi, esi
call loot_pick
clc
1: RET
END

FN prize_find
AT rax, prizes
mov ecx, prizes_rows
1: cmp [rax], di
je 2f
add rax, PRIZE_ROW
dec ecx
jnz 1b
stc
2: RET
END

FN chest_find
movzx eax, byte ptr [r13 + ITEM_kind]
cmp eax, IS_MACHINE
je 1f
cmp eax, IS_SEED
je 1f
GO prize_find
1: stc
RET
END

FN loot_row
imul eax, edi, LOOT_ROW
AT rcx, loot
add rax, rcx
RET
END

FN loot_pick, rbx, rbp
mov ebp, esi
call loot_row
mov rbx, rax
1: movzx edi, word ptr [rbx]
call dice
test eax, eax
jz 2f
add rbx, LOOT_ROW
jmp 1b
2: mov rdi, rbx
mov esi, ebp
GO loot_open
END

FN loot_open, rbx, rbp
mov rbx, rdi
mov ebp, esi
or bp, [rbx + 8]
movzx edi, word ptr [rbx + 4]
movzx esi, word ptr [rbx + 6]
movzx edx, word ptr [rbx + 2]
test edx, edx
jnz 1f
mov esi, ebp
GO loot_pick
1: sub edx, LOOT_RANK
jae 2f
sub esi, edi
lea edi, [rsi + 1]
call dice
movzx esi, word ptr [rbx + 4]
add esi, eax
movzx edi, word ptr [rbx + 2]
mov edx, ebp
RET
2: call rank_pick
mov edi, eax
mov esi, 1
mov edx, ebp
RET
END

FN rank_pick, rbx, rbp
xor ebx, ebx
or ebp, -1
1: xor eax, eax
mov rcx, [rip + items]
2: cmp [rcx + ITEM_kind], dl
jne 3f
movzx r8d, word ptr [rcx + ITEM_rarity]
cmp r8d, edi
jb 3f
cmp esi, r8d
jb 3f
test byte ptr [rcx + ITEM_class], NOT_DRAWN
jnz 3f
inc ebx
cmp ebx, ebp
je 4f
3: add rcx, ITEM_SIZE
inc eax
cmp eax, [rip + item_count]
jb 2b
push rdi
push rsi
push rdx
mov edi, ebx
call dice
lea ebp, [rax + 1]
xor ebx, ebx
pop rdx
pop rsi
pop rdi
jmp 1b
4: RET
END

FN prize_draw, rbx, rbp, r12, r13
movzx ebx, word ptr [rdi + 2]
movzx ebp, word ptr [rdi + 4]
AT r12, prize_rows + 16
xor r13d, r13d
test ebp, ebp
jnz 2f
mov edi, ebx
call loot_row
mov rbx, rax
1: mov rdi, rbx
xor esi, esi
call loot_open
call 4f
add rbx, LOOT_ROW
cmp word ptr [rbx - LOOT_ROW], 1
jne 1b
jmp 3f
2: mov edi, ebx
xor esi, esi
call loot_pick
call 4f
dec ebp
jnz 2b
3: mov rax, r12
AT rcx, prize_rows + 16
sub rax, rcx
shr eax, 3
mov edx, r13d
RET
4: test esi, esi
jz 5f
mov [r12], edi
mov [r12 + 4], esi
add r12, 8
test edx, edx
cmovnz r13d, edi
5: BACK
END

FN prize_room, rbx
movzx ebx, word ptr [rdi + 4]
movzx edi, word ptr [rdi + 2]
call loot_row
test ebx, ebx
jnz 1f
movzx ebx, word ptr [rax]
1: lea edi, [rbx + 1]
cmp word ptr [rax + 2], GEM_ITEM
jne 2f
add edi, GEM_PILES
2: call drops_room
jnc 3f
BUBBLE tile_ground_full
stc
3: RET
END

FN chest_ready, rbx, rbp
cmp word ptr [rdi], EASTER_CRATE
jne 1f
mov rbp, rdi
mov edi, ebx
call tile_lock
mov edi, eax
call lock_rank
mov rdi, rbp
cmp eax, RANK_ACCESS
jae 1f
BUBBLE tile_owned_by_other
stc
RET
1: GO prize_room
END

FN prize_drop, rbx, rbp, r12
mov ebx, edi
mov ebp, esi
AT r12, prize_rows + 16
1: sub ebp, 1
jb 3f
mov edi, [r12]
mov esi, [r12 + 4]
mov edx, ebx
add r12, 8
cmp edi, GEM_ITEM
je 2f
call drop_tile
jmp 1b
2: mov edi, esi
mov esi, ebx
call gems_tile
jmp 1b
3: RET
END

FN rare_tell
test edi, edi
jz 1f
mov ecx, edi
ITEM_NAME rcx
LINE tile_rare_prize, str [r15+PLAYER_name], str rcx
SAY all, console, str rax, big 0
HEAR seen, double_chance
1: RET
END

FN machine_take, rbx, rbp, r12
mov ebx, edi
mov rbp, rsi
mov rdi, rsi
call prize_room
cmc
jnc 9f
lea r12, [r14 + rbx * 8 + PLACE_tiles]
and dword ptr [r14 + rbx * 4 + LIVE_hits], 0
mov rdi, rbp
movzx eax, word ptr [rbp + 6]
test eax, eax
jz 4f
movzx edx, word ptr [r12]
ITEM_AT rdx
mov ecx, [r14 + rbx * 4 + PLACE_stamps]
add ecx, [rdx + ITEM_grow]
inc word ptr [r14 + rbx * 2 + PLACE_values]
cmp ax, [r14 + rbx * 2 + PLACE_values]
ja 2f
cmp eax, CALENDAR_DAYS
jne 1f
AT rdi, prize_last
1: mov ax, [rbp + 8]
mov [r12], ax
and word ptr [r14 + rbx * 2 + PLACE_values], 0
2: mov [r14 + rbx * 4 + PLACE_stamps], ecx
5: TOUCH r14
call prize_draw
push rdx
cmp word ptr [r12], SHEEP
jne 3f
push rax
call hand_item
cmp eax, SHEARS
pop rax
jne 3f
shl dword ptr [rip + prize_rows + 20], 1
3: mov esi, eax
mov edi, ebx
call prize_drop
mov edi, ebx
call tile_send
pop rdi
call rare_tell
FEAT F_PROVIDER
FX harvest
mov edi, 1
call xp_give
clc
9: RET
4: push r12
movzx r12d, word ptr [r12]
mov edi, BOON_MACHINE
call stamp_new
pop r12
mov rdi, rbp
jmp 5b
END

FN prize_open, rbx, rbp, r12
mov rbx, rdi
mov ebp, esi
cmp word ptr [rbx + 2], (loot_chest - loot) / LOOT_ROW
jne 1f
mov edi, ESSENCE
call buff_has
mov rdi, rbx
jc 1f
AT rdi, prize_lucky
1: call prize_draw
mov r12d, edx
mov edi, ebp
mov esi, eax
call prize_drop
mov edi, r12d
call rare_tell
AT r12, bonuses - 8
2: add r12, 8
AT rax, bonuses_end
cmp r12, rax
jae 3f
mov ax, [r12]
cmp ax, [rbx + 2]
jne 2b
movzx ecx, word ptr [r12 + 6]
mov rbx, [r15 + PLAYER_account]
TOUCH rbx
inc dword ptr [rbx + rcx]
mov eax, [rbx + rcx]
xor edx, edx
movzx ecx, word ptr [r12 + 2]
div ecx
test edx, edx
jnz 3f
movzx edi, word ptr [r12 + 4]
mov esi, 1
mov edx, ebp
call drop_tile
3: RET
END

FN tree_give, rbx, rbp, r12
mov ebx, edi
mov ebp, esi
mov r12d, edx
call root_grow
mov edi, ebx
call prize_find
jc 1f
mov rdi, rax
mov esi, ebp
GO prize_open
1: mov edi, ebx
mov esi, ebp
mov edx, r12d
GO tree_drop
END

FN fire_prize, rbx
mov ebx, eax
xor edx, edx
mov ecx, FIRE_BONUS_EVERY
div ecx
test edx, edx
jnz 1f
mov edi, FIRE_BONUS_ITEM
mov esi, 1
call bag_give
mov ecx, FIRE_BONUS_ITEM
ITEM_NAME rcx
HERALD tile_fire_reward, num rbx, str rcx
1: RET
END

.macro HIT item, handler
.long \item
LINK \handler
.endm

CONST
.balign 4
hits:
#include "tables/hits.inc"
.long 0

FN tile_react
xor eax, eax
cmp [rbp], ax
je 9f
mov al, [r13 + ITEM_kind]
AT rcx, kinds
test byte ptr [rcx + rax], KIND_SWITCH
jz 1f
mov edi, r12d
call relic_is
jnc 8f
xor word ptr [rbp + TILE_flags], TILE_ON
TOUCH r14
cmp word ptr [r13 + ITEM_mods], 0
je 8f
call jam_flip
jmp 8f
1: call sky_kind
jne 2f
call sky_hit
jmp 8f
2: AT rcx, hits
3: cmp [rcx], r12d
je 4f
add rcx, 8
cmp dword ptr [rcx], 0
jne 3b
call flip_hit
8: xor eax, eax
9: RET
4: add rcx, 4
FOLLOW rcx
GO rax
END

FN dice_hit
mov edi, 6
GO dice
END

FN hand_hit
mov edi, 3
GO dice
END

FN board_hit
call on_top
xor eax, eax
RET
END

FN wheel_spin, rbx
mov dil, RATE_chat
call rate_take
jc 1f
mov edi, 37
call dice
mov ebx, eax
AT rsi, tile_roulette_green
test eax, eax
jz 2f
AT rsi, tile_roulette_black
AT rcx, tile_roulette_red
bt [rip + wheel_red], rax
cmovc rsi, rcx
2: LINE , str [r15+PLAYER_name], num rbx
mov ecx, [r15 + PLAYER_netid]
SAY seen, bubble_later, big WHEEL_DELAY, big rcx, str rax, big 0
SAY world, console_later, big WHEEL_DELAY, at line_text, big 0
1: xor eax, eax
RET
END

FN slot_spin, rbx
mov dil, RATE_chat
call rate_take
jc 1f
mov edi, 10
call dice
AT rsi, tile_slot_lost
AT rbx, sound_slot_lost
test eax, eax
jnz 2f
AT rsi, tile_slot_won
AT rbx, sound_slot_won
2: LINE , str [r15+PLAYER_name]
mov ecx, [r15 + PLAYER_netid]
SAY seen, bubble_later, big WHEEL_DELAY, big rcx, str rax, big 0
CALL_WITH send_text_world, raw_sound_late, str rbx, num WHEEL_DELAY
1: xor eax, eax
RET
END

FN sky_find
AT rdx, skies
mov ecx, skies_rows
GO pair_find
END

FN sky_set
mov [r14 + PLACE_head + WORLDHEAD_weather], dil
movzx edi, dil
SAY world, weather, big rdi
TOUCH r14
RET
END

FN sky_hit, r12
test ebx, ebx
jz 9f
mov edi, ebx
call sky_turn
jc 9f
mov r12d, eax
movzx edi, word ptr [r14 + PLACE_head + WORLDHEAD_weather_tile]
xor word ptr [rbp + TILE_flags], TILE_ON
test word ptr [rbp + TILE_flags], TILE_ON
jz 2f
mov [r14 + PLACE_head + WORLDHEAD_weather_tile], bx
test edi, edi
jz 1f
and word ptr [r14 + rdi * 8 + PLACE_tiles + TILE_flags], ~TILE_ON
call tile_send
1: mov edi, r12d
call sky_set
jmp 3f
2: call sky_clear
3: mov edi, ebx
call tile_send
GO sky_renew
9: RET
END

FN sky_clear
and word ptr [r14 + PLACE_head + WORLDHEAD_weather_tile], 0
call blast_sky
GO sky_set
END

FN sky_broken
test word ptr [rbp + TILE_flags], TILE_ON
jz 1f
cmp bx, [r14 + PLACE_head + WORLDHEAD_weather_tile]
jne 1f
GO sky_clear
1: RET
END
