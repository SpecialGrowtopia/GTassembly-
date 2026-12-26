#include "core.inc"

.equ RAYMAN, 5480
.equ SPADE, 2952
.equ HOSE, 3066
.equ DIRT, 2
.equ CAVE, 14
.equ HEAL_SHIFT, 10

FN hand_item
mov rax, [r15 + PLAYER_account]
movzx eax, word ptr [rax + ACCOUNT_profile + PROFILE_clothes + 2 * 5]
RET
END

FN on_tile, rbx, rbp, r12, r13
imul ebx, [rsi + HEAD_tile_y], WORLD_WIDE
add ebx, [rsi + HEAD_tile_x]
mov r12d, [rsi + HEAD_id]
cmp r12d, [rip + item_count]
jae 9f
mov edi, ebx
call tile_far
jc 9f
mov edi, ebx
cmp r12d, FIST
jne 1f
call punch
RET
1: cmp r12d, WRENCH
jne 2f
call tile_wrench
9: RET
2: mov rdi, [r15 + PLAYER_account]
add rdi, ACCOUNT_purse
mov esi, r12d
call purse_find
jc 9b
mov r13, r12
ITEM_AT r13
lea rbp, [r14 + rbx * 8 + PLACE_tiles]
movzx eax, byte ptr [r13 + ITEM_kind]
cmp eax, IS_CLOTHES
je 3f
cmp eax, IS_ANCES
je 3f
AT rcx, tile_put
AT rdx, tile_use
cmp eax, IS_USED
cmove rcx, rdx
AT rdx, seed_put
cmp eax, IS_SEED
cmove rcx, rdx
call rcx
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

FN punch, rbx, rbp, r12, r13
mov ebx, edi
call hand_item
cmp eax, RAYMAN
jne 5f
call stand_tile
mov r8d, ecx
mov r9d, edx
mov eax, ebx
xor edx, edx
mov ecx, WORLD_WIDE
div ecx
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
mov ecx, WORLD_WIDE
div ecx
add edx, r12d
add eax, r13d
cmp edx, WORLD_WIDE
jae 4f
cmp eax, WORLD_HIGH
jae 4f
imul ebp, eax, WORLD_WIDE
add ebp, edx
mov edi, ebp
call tile_far
jc 4f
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
call hand_item
cmp eax, HOSE
jne 1f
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
3: cmp eax, IS_STRONG
jne 4f
BUBBLE tile_too_strong
RET
4: test byte ptr [r13 + ITEM_class], 0x10
jnz 6f
mov edi, ebx
cmp eax, IS_LOCK
je 5f
mov esi, TO_BREAK
call tile_can
jnc 6f
SOUND sound_locked
RET
5: call lock_rank
cmp eax, RANK_OWNER
je 6f
mov edi, ebx
call lock_say
SOUND sound_locked
RET
6: call tile_ripe
jnc 9f
call hits_needed
push rax
call hits_now
pop rcx
cmp al, cl
jb 7f
call break_check
jc 9f
xor ecx, ecx
7: push rcx
call tile_react
call tile_crack
pop rcx
test ecx, ecx
jnz 9f
call tile_break
9: RET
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
call hand_item
mov ecx, eax
movzx eax, byte ptr [r13 + ITEM_tough]
cmp ecx, SPADE
jne 1f
cmp r12d, DIRT
je 2f
cmp r12d, CAVE
je 2f
1: xor edx, edx
mov ecx, 6
div ecx
cmp eax, 1
adc eax, 0
RET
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
call prize_find
cmc
jnc 1b
mov edi, 2
call drops_room
jnc 1b
BUBBLE tile_ground_full
stc
RET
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
1: cmp eax, IS_WEATHER
jne 2f
call sky_broken
2: cmp word ptr [rbp], 0
je 3f
mov edi, ebx
call note_clear
3: call tile_gone
test byte ptr [r13 + ITEM_class], 2
jz 4f
mov edi, r12d
GO item_return
4: mov edi, r12d
call prize_find
jc 5f
mov edi, eax
mov esi, ebx
GO prize_open
5: test byte ptr [r13 + ITEM_traits], 4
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
call machine_find
jc 9f
1: mov ecx, [rip + now_s]
sub ecx, [r14 + rbx * 4 + PLACE_stamps]
js 8f
cmp ecx, [r13 + ITEM_grow]
jb 9f
cmp byte ptr [r13 + ITEM_kind], IS_MACHINE
jne 2f
mov esi, eax
mov edi, ebx
GO machine_take
2: mov edi, 1
call drops_room
jnc 3f
BUBBLE tile_ground_full
clc
RET
3: movzx eax, word ptr [r14 + rbx * 2 + PLACE_values]
push rax
xor eax, eax
call tile_crack
call tile_gone
pop rdx
mov edi, r12d
mov esi, ebx
call tree_drop
call tile_xp
call xp_give
clc
RET
8: stc
9: RET
END

FN tile_put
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
call is_staff
jne 1f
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
je 8f
mov edi, ebx
mov esi, r12d
GO lock_put
2: push rcx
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
cmp byte ptr [r13 + ITEM_kind], IS_MACHINE
jne 5f
mov eax, [rip + now_s]
mov [r14 + rbx * 4 + PLACE_stamps], eax
5: and dword ptr [r14 + rbx * 4 + LIVE_hits], 0
TOUCH r14
mov esi, ebx
mov edx, r12d
call tile_change
movzx eax, byte ptr [r13 + ITEM_kind]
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

FN seed_put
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
movzx edi, word ptr [rbp]
test edi, edi
jnz 2f
mov edi, r12d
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

FN tree_set
mov [rbp], r12w
mov ax, [rbp + TILE_flags]
and eax, TILE_STAYS
or eax, ecx
mov [rbp + TILE_flags], ax
mov eax, [rip + now_s]
mov [r14 + rbx * 4 + PLACE_stamps], eax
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
