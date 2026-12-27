#include "core.inc"
#include "feats.inc"
.equ WIZARD_SEED, 1791
.equ PLANK_SEED, 53
.equ POPPY_SEED, 189
.equ ORANGE, 172
.equ CLIFFSIDE, 1322
.equ STAFF_SEED, 2867

.equ MYSTERY, 120
.equ MYSTERY_GEMS, 50
.equ IS_RACE, 0x55
.equ IS_TRAINER, 0x4E
.equ IS_CRYSTAL, 0x38
.equ CRANK, 3768
.equ IS_CRIME, 0x39

.equ RAYMAN, 5480
.equ SPADE, 2952
.equ DIRT, 2
.equ CAVE, 14
.equ HEAL_SHIFT, 10

CONST
.balign 2
hoses: .short 3066, 7504, 10288, 14518, 0

FN hand_item
mov rax, [r15 + PLAYER_account]
movzx eax, word ptr [rax + ACCOUNT_profile + PROFILE_clothes + 2 * 5]
RET
END

FN on_tile, rbx, rbp, r12, r13
mov ebx, [rsi + HEAD_tile_y]
imul ebx, [r14 + PLACE_wide]
add ebx, [rsi + HEAD_tile_x]
mov r12d, [rsi + HEAD_id]
cmp r12d, [rip + item_count]
jae 9f
mov edi, ebx
mov esi, MOD_BUILD
cmp r12d, FIST
mov eax, MOD_HAND
cmove esi, eax
call tile_far
jnc 3f
call war_far
jc 9f
3: mov edi, ebx
cmp r12d, FIST
jne 1f
mov [r15 + PLAYER_auto_tile], ebx
mov rax, [rip + now_ms]
add rax, AUTO_EVERY
mov [r15 + PLAYER_auto_at], rax
call punch
RET
1: cmp r12d, WRENCH
jne 2f
call tile_wrench
9: RET
2: mov eax, r12d
call just_chosen
je 9b
mov rdi, [r15 + PLAYER_account]
add rdi, ACCOUNT_purse
mov esi, r12d
call purse_find
jc 9b
mov r13, r12
ITEM_AT r13
lea rbp, [r14 + rbx * 8 + PLACE_tiles]
call tile_feed
jnc 9b
call put_way
test rax, rax
jz 3f
call rax
RET
3: call stand_tile
cmp eax, ebx
jne 4f
mov edi, r12d
call clothes_use
RET
4: BUBBLE tile_wear_on_self
RET
END

FN put_way
movzx ecx, byte ptr [r13 + ITEM_kind]
xor eax, eax
cmp ecx, IS_CLOTHES
je 2f
cmp ecx, IS_ANCES
je 2f
AT rax, tile_use
cmp ecx, IS_USED
je 2f
cmp ecx, IS_PART
je 2f
AT rax, remote_put
cmp ecx, IS_REMOTE
je 2f
AT rax, seed_put
cmp ecx, IS_SEED
je 1f
AT rax, crystal_put
cmp ecx, IS_CRYSTAL
je 1f
AT rax, tile_put
1: clc
RET
2: stc
RET
END

FN punch, rbx, rbp, r12, r13
mov ebx, edi
call zombie_bite
cmp dword ptr [r14 + LIVE_rule], 8
jne 9f
call foe_hit
jnc 8f
jmp 5f
9: call lens_hit
jc 8f
mov edi, ebx
call game_punch
mov edi, ebx
call fish_pull
jnc 8f
call ghost_beam
jc 7f
8: RET
7: call runner_hit
jnc 8b
call cannon_shot
call gag_hit
call zap_hit
jnc 8b
call hand_item
cmp eax, RAYMAN
jne 5f
call stand_tile
mov r8d, ecx
mov r9d, edx
mov eax, ebx
xor edx, edx
div dword ptr [r14 + PLACE_wide]
xor r13d, r13d
cmp eax, r9d
setg r13b
setl cl
movzx ecx, cl
sub r13d, ecx
mov r12d, 1
test dword ptr [r15 + PLAYER_facing], FACING_LEFT
jz 1f
neg r12d
1: cmp eax, r9d
je 2f
cmp edx, r8d
jne 2f
xor r12d, r12d
2: mov ebp, ebx
push 2
3: mov eax, ebp
xor edx, edx
div dword ptr [r14 + PLACE_wide]
add edx, r12d
add eax, r13d
cmp edx, [r14 + PLACE_wide]
jae 4f
cmp eax, [r14 + PLACE_high]
jae 4f
mov ebp, [r14 + PLACE_wide]
imul ebp, eax
add ebp, edx
mov edi, ebp
mov esi, MOD_HAND
call tile_far
jc 4f
movzx eax, word ptr [r14 + rbp * 8 + PLACE_tiles]
ITEM_AT rax
movzx eax, byte ptr [rax + ITEM_kind]
cmp eax, IS_STRONG
je 6f
cmp eax, IS_MAIN_DOOR
je 6f
mov edi, ebp
mov esi, TO_BREAK
call tile_can
jc 6f
mov edi, ebp
call tile_hit
6: dec dword ptr [rsp]
jnz 3b
4: pop rax
5: mov edi, ebx
GO tile_hit
END

FN tile_hit, rbx, rbp, r12, r13
mov ebx, edi
lea rbp, [r14 + rbx * 8 + PLACE_tiles]
test word ptr [rbp + TILE_flags], TILE_FIRE
jz 1f
AT rsi, hoses
call worn_of
jc 1f
call fire_out
RET
1: movzx r12d, word ptr [rbp]
test r12d, r12d
jnz 2f
movzx r12d, word ptr [rbp + TILE_back]
test r12d, r12d
jz 9f
2: mov r13, r12
ITEM_AT r13
movzx eax, byte ptr [r13 + ITEM_kind]
cmp eax, IS_MAIN_DOOR
jne 3f
BUBBLE tile_main_door
RET
3: push rax
call event_hit
pop rax
jnc 9f
cmp eax, IS_STRONG
je 11f
push rax
call rule_break
pop rax
jnc 4f
11: BUBBLE tile_too_strong
RET
4: cmp eax, IS_TRAINER
jne 4f
mov edi, ebx
GO tile_wrench
4: cmp eax, IS_CRYSTAL
jne 4f
call crystal_hit
jnc 9f
mov eax, IS_CRYSTAL
4: cmp eax, IS_BOOTH
jne 4f
call booth_hit
jnc 9f
4: call tile_poke
jnc 9f
movzx eax, byte ptr [r13 + ITEM_kind]
cmp eax, IS_CRIME
jne 4f
call crime_open
RET
4: cmp eax, IS_RACE
jne 4f
call race_start
jnc 9f
movzx eax, byte ptr [r13 + ITEM_kind]
4: cmp r12d, CRANK
jne 4f
call crank_free
jnc 9f
movzx eax, byte ptr [r13 + ITEM_kind]
4: test byte ptr [r13 + ITEM_class], 0x10
jnz 6f
mov edi, ebx
cmp eax, IS_LOCK
je 5f
mov esi, TO_BREAK
call tile_can
jnc 6f
call switch_guest
RET
5: call lock_rank
cmp eax, RANK_OWNER
je 6f
mov edi, ebx
call lock_say
SOUND sound_locked
RET
6: call tile_full
jc 10f
call tile_ripe
jnc 9f
call hits_needed
push rax
call ill_punch
pop rax
sbb ecx, ecx
lea eax, [rax + rcx * 2 + 2]
push rax
call hits_now
pop rcx
cmp al, cl
setb dl
jae 8f
cmp byte ptr [r13 + ITEM_kind], IS_LOCK
je 7f
push rax
push rcx
push rdx
mov edi, PERK_INSTANT
call perk_ready
pop rdx
pop rcx
pop rax
jc 7f
8: push rax
push rdx
call break_check
pop rdx
pop rax
jc 9f
xor ecx, ecx
test dl, dl
jz 7f
push rax
mov edi, PERK_INSTANT
call perk_use
pop rax
xor ecx, ecx
7: push rcx
call tile_react
call tile_crack
mov ecx, [rsp]
call tile_work
pop rcx
test ecx, ecx
jnz 9f
call tile_break
9: RET
10: BUBBLE box_not_empty
RET
END

FN tile_crack
push rax
mov eax, 8
call out_begin
pop rax
mov [rdi + HEAD_more], al
mov dword ptr [rdi + HEAD_id], 6
mov esi, ebx
call head_mine
GO post_world
END

FN lock_say, rbx, rbp
mov ebx, edi
call lock_name
mov rbp, rax
mov edi, ebx
call lock_place_of
push rax
mov edi, ebx
call lock_owner_name
pop rcx
cmp ecx, RANK_PUBLIC
ja 1f
je 2f
BUBBLE lock_of_closed, str rax, str rbp
RET
1: BUBBLE lock_of_with_access, str rax, str rbp
RET
2: BUBBLE lock_of_public, str rax, str rbp
RET
END

FN hits_needed
cmp r12d, 850
je 3f
cmp r12d, 1536
jne 4f
3: mov edi, 7434
call wearing
mov eax, 1
jnc 5f
4: call hand_item
mov ecx, eax
movzx eax, byte ptr [r13 + ITEM_tough]
cmp ecx, SPADE
jne 1f
cmp r12d, DIRT
je 2f
cmp r12d, CAVE
je 2f
1: xor edx, edx
mov ecx, [r15 + PLAYER_mods]
shr ecx, 2
and ecx, 2
add ecx, 6
div ecx
cmp eax, 1
adc eax, 0
5: RET
2: mov edi, 0x61
mov esi, ebx
mov edx, r12d
call particle
mov eax, 1
RET
END

FN hits_now
mov ecx, [r14 + rbx * 4 + LIVE_hits]
mov edx, [rip + now_ms]
xor dl, dl
movzx eax, cl
xor cl, cl
mov esi, edx
sub esi, ecx
mov ecx, [r13 + ITEM_heal]
shl ecx, HEAL_SHIFT
cmp esi, ecx
mov ecx, 0
cmovae eax, ecx
cmp eax, 255
adc eax, 0
mov dl, al
mov [r14 + rbx * 4 + LIVE_hits], edx
RET
END

FN break_check
call prep_busy
jc 1f
test byte ptr [r13 + ITEM_class], 2
jz 2f
mov edi, r12d
mov esi, 1
call bag_fits
jnc 1f
mov edi, r12d
call item_tradable
jc 3f
mov edi, 1
call drops_room
jc 3f
1: RET
2: mov edi, r12d
call chest_find
cmc
jnc 1b
mov rdi, rax
GO chest_ready
3: BUBBLE tile_bag_full
stc
RET
END

FN tile_wipe
cmp word ptr [rbp], 0
jne 1f
mov [rbp + TILE_back], ax
jmp 2f
1: mov [rbp], ax
mov [r14 + rbx * 4 + PLACE_stamps], eax
mov [r14 + rbx * 2 + PLACE_values], ax
2: and word ptr [rbp + TILE_flags], TILE_STAYS
mov [r14 + rbx * 4 + LIVE_hits], eax
TOUCH r14
RET
END

FN tile_gone
xor eax, eax
call tile_wipe
mov esi, ebx
mov edx, FIST
call tile_change
GO tile_rest
END

FN tile_rest
cmp word ptr [rbp + TILE_lock], 0
je 1f
mov edi, ebx
GO tile_send
1: RET
END

FN tile_break
movzx eax, byte ptr [r13 + ITEM_kind]
cmp eax, IS_LOCK
jne 1f
mov edi, ebx
call lock_break
call tile_gone
mov edi, ebx
call tile_send
mov edi, r12d
call item_return
GO keep_now
1: call sky_kind
jne 2f
call sky_broken
2: cmp byte ptr [r13 + ITEM_kind], IS_CRYSTAL
jne 2f
call crystal_spill
2: cmp word ptr [rbp], 0
je 3f
test word ptr [r13 + ITEM_mods], JAM_AUTO
jz 2f
call auto_refund
2: mov edi, ebx
call note_clear
3: call tile_gone
cmp word ptr [r13 + ITEM_mods], 0
je 8f
call jams_count
8: test byte ptr [r13 + ITEM_class], 2
jz 4f
mov edi, r12d
GO item_return
4: mov rcx, [r15 + PLAYER_account]
EARN BLOCKS, rcx, 1
TOUCH rcx
FEAT F_BREAK
call dust_find
call worth
FEAT F_SMASH, eax
call hunt_break
call sand_broken
jc 7f
mov edi, r12d
call chest_find
jc 5f
mov rdi, rax
mov esi, ebx
GO prize_open
5: cmp r12d, MYSTERY
jne 9f
mov edi, MYSTERY_GEMS
call dice
lea edi, [rax + 1]
mov esi, ebx
GO gems_tile
9: test byte ptr [r13 + ITEM_traits], 4
jnz 7f
cmp byte ptr [r13 + ITEM_kind], IS_SEED
je 6f
cmp word ptr [r13 + ITEM_rarity], 999
jae 6f
mov edi, r12d
mov esi, ebx
call drops_give
6: call tile_xp
GO xp_give
7: RET
END

FN worth
movzx eax, word ptr [r13 + ITEM_rarity]
mov ecx, 0
cmp eax, 999
cmovae eax, ecx
RET
END

FN tile_xp
movzx eax, word ptr [r13 + ITEM_rarity]
mov edi, 1
cmp eax, 999
jae 1f
xor edx, edx
mov ecx, 5
div ecx
lea edi, [rax + 1]
1: RET
END

FN tile_ripe
cmp word ptr [rbp], 0
je 8f
movzx eax, byte ptr [r13 + ITEM_kind]
cmp eax, IS_SEED
je 1f
cmp eax, IS_MACHINE
jne 8f
mov edi, r12d
call prize_find
jc 9f
1: mov ecx, [rip + now_s]
sub ecx, [r14 + rbx * 4 + PLACE_stamps]
js 8f
cmp ecx, [r13 + ITEM_grow]
jb 9f
cmp byte ptr [r13 + ITEM_kind], IS_MACHINE
jne 2f
push rax
xor eax, eax
call tile_crack
pop rsi
mov edi, ebx
GO machine_take
2: mov edi, 1
call drops_room
jnc 3f
BUBBLE tile_ground_full
clc
RET
3: cmp r12d, WIZARD_SEED
jne 4f
mov word ptr [rbp], WIZARD_SEED - 1
and word ptr [rbp + TILE_flags], TILE_STAYS
mov edi, ebx
call tile_send
TOUCH r14
clc
RET
4: movzx eax, word ptr [r14 + rbx * 2 + PLACE_values]
push rax
call tree_taken
pop rdi
call crop_more
push rax
push rax
call worth
imul eax, [rsp]
FEAT F_FRUIT, eax
pop rax
pop rax
mov edx, eax
mov edi, r12d
mov esi, ebx
call tree_give
call moon_fruit
call scan_fruit
call tile_xp
call xp_give
clc
RET
8: GO root_take
9: RET
END

FN tile_put
cmp r12d, 15144
jne 12f
GO pass_place
12: call place_check
jc 9f
call rule_place
jc 9f
movzx eax, word ptr [r13 + ITEM_mods]
and eax, JAM_BID
test [r14 + LIVE_jams], eax
jz 10f
BUBBLE bid_one
RET
10: call place_limits
jc 9f
call cam_room
jc 9f
movzx eax, byte ptr [r13 + ITEM_kind]
cmp eax, 1
jbe 9f
cmp eax, IS_GEM
je 9f
cmp eax, IS_MAIN_DOOR
je 9f
AT rcx, kinds
test byte ptr [rcx + rax], KIND_LATER
jnz 8f
cmp eax, IS_STRONG
jne 1f
cmp r12d, DATA_BEDROCK
je 8f
cmp r12d, DATA_HULL
je 8f
mov edi, CAN_LOCKS
call can
jnc 1f
mov rax, [r15 + PLAYER_account]
mov eax, [rax + ACCOUNT_id]
cmp eax, [r14 + PLACE_owner]
jne 9f
1: xor ecx, ecx
cmp byte ptr [r13 + ITEM_kind], IS_BACK
sete cl
cmp word ptr [rbp + rcx * 2], 0
jne 9f
cmp byte ptr [r13 + ITEM_solid], 1
jne 3f
push rcx
call stand_tile
pop rcx
cmp eax, ebx
je 9f
3: cmp byte ptr [r13 + ITEM_kind], IS_LOCK
jne 2f
cmp r12d, 5814
mov edi, ebx
mov esi, r12d
je 10f
GO lock_put
10: GO guild_lock_put
2: cmp r12d, 10656
je 8f
push rcx
mov edi, ebx
xor esi, esi
call tile_check
pop rcx
jc 9f
push rcx
mov edi, r12d
or esi, -1
call bag_move
pop rcx
jc 9f
mov [rbp + rcx * 2], r12w
test ecx, ecx
jnz 5f
mov ax, [rbp + TILE_flags]
and eax, TILE_STAYS
mov ecx, [r15 + PLAYER_facing]
and ecx, FACING_LEFT
lea eax, [rax + rcx * 2]
cmp byte ptr [r13 + ITEM_kind], IS_GATE
jne 4f
or eax, TILE_PUBLIC
4: mov [rbp + TILE_flags], ax
mov eax, [rip + now_s]
mov [r14 + rbx * 4 + PLACE_stamps], eax
cmp byte ptr [r13 + ITEM_kind], IS_MACHINE
jne 5f
mov edi, BOON_MACHINE
call stamp_new
5: cmp word ptr [r13 + ITEM_mods], 0
je 7f
call jams_count
call heart_put
7: cmp byte ptr [r13 + ITEM_kind], 0x4A
jne 11f
mov eax, [r15 + PLAYER_country]
mov [r14 + rbx * 2 + PLACE_values], ax
11: and dword ptr [r14 + rbx * 4 + LIVE_hits], 0
TOUCH r14
call place_risk
mov esi, ebx
mov edx, r12d
call tile_change
movzx eax, r12w
call flag_item
jc 10f
mov edi, ebx
GO emblem_put
10: movzx eax, byte ptr [r13 + ITEM_kind]
cmp word ptr [rbp + TILE_lock], 0
jne 6f
cmp eax, IS_GATE
je 6f
AT rcx, kinds
test byte ptr [rcx + rax], KIND_NUMBER
jz 9f
6: mov edi, ebx
GO tile_send
8: GO system_later
9: RET
END

FN seed_put, r12
movzx eax, word ptr [rbp]
test eax, eax
jz 1f
ITEM_AT rax
cmp byte ptr [rax + ITEM_kind], IS_SEED
jne 9f
1: mov edi, ebx
xor esi, esi
call tile_check
jc 9f
call rule_place
jc 9f
call root_check
jc 9f
movzx edi, word ptr [rbp]
test edi, edi
jnz 2f
cmp r12d, 611
jne 5f
GO egg_lay
5: mov edi, r12d
or esi, -1
call bag_move
jc 9f
mov edi, 2
call dice
inc eax
mov [r14 + rbx * 2 + PLACE_values], ax
mov ecx, TILE_EXTRA | TILE_TREE
call tree_set
mov esi, ebx
mov edx, r12d
call tile_change
mov edi, ebx
GO tile_send
2: test word ptr [rbp + TILE_flags], TILE_MIXED
jz 3f
BUBBLE tile_tree_already_mixed
RET
3: mov esi, r12d
call recipe_find
jnc 4f
call staff_mix
jnc 4f
movzx ecx, word ptr [rbp]
ITEM_NAME rcx
mov rdx, r12
ITEM_NAME rdx
BUBBLE tile_seeds_mismatch, str rcx, str rdx
RET
4: push rax
mov edi, r12d
or esi, -1
call bag_change
pop r12
jc 9f
mov ecx, TILE_EXTRA | TILE_TREE | TILE_MIXED
call tree_set
lea rcx, [r12 - 1]
ITEM_NAME rcx
BUBBLE tile_tree_mixed, str rcx
mov edi, ebx
GO tile_send
9: RET
END

FN staff_mix
movzx eax, word ptr [rbp]
add eax, r12d
cmp eax, PLANK_SEED + POPPY_SEED
jne 9f
cmp r12d, PLANK_SEED
je 1f
cmp r12d, POPPY_SEED
jne 9f
1: mov ecx, [r14 + PLACE_wide]
lea eax, [rbx + rcx]
mov edx, ORANGE
mov edi, 6
2: cmp eax, [r14 + PLACE_count]
jae 9f
cmp dx, [r14 + rax * 8 + PLACE_tiles]
jne 9f
mov edx, CLIFFSIDE
add eax, ecx
dec edi
jnz 2b
mov eax, STAFF_SEED
clc
RET
9: stc
RET
END

FN tree_set
push rcx
push rcx
call worth
FEAT F_PLANT, eax
pop rcx
pop rcx
mov [rbp], r12w
mov ax, [rbp + TILE_flags]
and eax, TILE_STAYS
or eax, ecx
mov [rbp + TILE_flags], ax
mov edi, BOON_GROW
call stamp_new
call sun_feed
and dword ptr [r14 + rbx * 4 + LIVE_hits], 0
TOUCH r14
RET
END

FN recipe_find
mov eax, esi
shl eax, 16
or eax, edi
shl edi, 16
or edi, esi
mov rcx, [rip + items]
xor edx, edx
1: mov esi, [rcx + ITEM_parent_a]
cmp esi, eax
je 2f
cmp esi, edi
je 2f
add rcx, ITEM_SIZE
inc edx
cmp edx, [rip + item_count]
jb 1b
stc
RET
2: mov eax, edx
RET
END

FN fire_out
and word ptr [rbp + TILE_flags], ~TILE_FIRE
TOUCH r14
mov edi, 0x95
mov esi, ebx
xor edx, edx
call particle
mov edi, ebx
call tile_send
mov edi, 1
call xp_give
mov edi, 1
call drops_room
jc 1f
mov rcx, [r15 + PLAYER_account]
inc dword ptr [rcx + ACCOUNT_profile + PROFILE_fires]
TOUCH rcx
mov rcx, [r15 + PLAYER_account]
mov eax, [rcx + ACCOUNT_profile + PROFILE_fires]
GO fire_prize
1: RET
END
