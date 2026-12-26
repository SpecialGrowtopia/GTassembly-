#include "core.inc"
#include "tables/table.inc"

.equ WHEEL, 758
.equ WHEEL_DELAY, 2000
.equ DICE_BLOCK, 456
.equ HAND_BLOCK, 1300
.equ GEM_PILES, 10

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

FN machine_find
AT rdx, loot_machines
mov ecx, loot_machines_rows
GO pair_find
END

FN prize_find
AT rdx, loot_chests
mov ecx, loot_chests_rows
GO pair_find
END

FN loot_row
lea eax, [rdi + rdi * 4]
AT rcx, loot
lea rax, [rcx + rax * 2]
RET
END

FN loot_pick, rbx
call loot_row
mov rbx, rax
1: movzx edi, word ptr [rbx]
call dice
test eax, eax
jz 2f
add rbx, 10
jmp 1b
2: movzx edi, word ptr [rbx + 6]
sub di, [rbx + 4]
inc edi
call dice
movzx esi, word ptr [rbx + 4]
add esi, eax
mov rax, rbx
RET
END

FN machine_take, rbx, rbp
mov ebx, edi
mov ebp, esi
mov edi, esi
call loot_row
mov edi, 1
cmp word ptr [rax + 2], GEM_ITEM
jne 1f
mov edi, GEM_PILES
1: call drops_room
jnc 2f
BUBBLE tile_ground_full
clc
RET
2: mov eax, [rip + now_s]
mov [r14 + rbx * 4 + PLACE_stamps], eax
and dword ptr [r14 + rbx * 4 + LIVE_hits], 0
TOUCH r14
mov edi, ebx
call tile_send
mov edi, ebp
call loot_pick
mov edx, ebx
movzx edi, word ptr [rax + 2]
cmp edi, GEM_ITEM
jne 3f
mov edi, esi
mov esi, ebx
call gems_tile
jmp 4f
3: call drop_tile
4: mov edi, 1
call xp_give
clc
RET
END

FN prize_open, rbx, rbp
mov ebx, esi
call loot_pick
mov rbp, rax
movzx edi, word ptr [rax + 2]
mov edx, ebx
call drop_tile
cmp word ptr [rbp + 8], 0
je 1f
movzx ecx, word ptr [rbp + 2]
ITEM_NAME rcx
LINE tile_rare_prize, str [r15+PLAYER_name], str rcx
SAY all, console, str rax, big 0
1: mov rbp, [r15 + PLAYER_account]
TOUCH rbp
mov eax, [rbp + ACCOUNT_profile + PROFILE_chests]
inc eax
mov [rbp + ACCOUNT_profile + PROFILE_chests], eax
xor edx, edx
mov ecx, CHEST_BONUS_EVERY
div ecx
test edx, edx
jnz 2f
mov edi, CHEST_BONUS_ITEM
mov esi, 1
mov edx, ebx
call drop_tile
2: RET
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

FN tile_react
xor eax, eax
cmp [rbp], ax
je 9f
mov al, [r13 + ITEM_kind]
AT rcx, kinds
test byte ptr [rcx + rax], KIND_SWITCH
jz 1f
xor word ptr [rbp + TILE_flags], TILE_ON
TOUCH r14
jmp 8f
1: cmp eax, IS_WEATHER
jne 2f
call sky_hit
jmp 8f
2: cmp r12d, WHEEL
jne 3f
call wheel_spin
jmp 8f
3: mov edi, 6
cmp r12d, DICE_BLOCK
je 4f
mov edi, 3
cmp r12d, HAND_BLOCK
jne 8f
4: GO dice
8: xor eax, eax
9: RET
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
SAY world, bubble_later, big WHEEL_DELAY, big rcx, str rax, big 0
SAY world, console_later, big WHEEL_DELAY, at line_text, big 0
1: RET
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
mov edi, r12d
call sky_find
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
9: RET
END

FN sky_clear
and word ptr [r14 + PLACE_head + WORLDHEAD_weather_tile], 0
xor edi, edi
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
