#include "core.inc"
#include "tables/table.inc"
#include "drop.inc"

CONST
#include "tables/drops.inc"
#include "tables/burns.inc"

FN drop_match
lea rax, [r14 + PLACE_drops]
mov ecx, [r14 + PLACE_drop_count]
1: sub ecx, 1
jb 2f
add rax, DROP_SIZE
cmp [rax - DROP_SIZE], bx
jne 1b
cmp byte ptr [rax - DROP_SIZE + DROP_count], STACK_MAX
jae 1b
cvttss2si edx, [rax - DROP_SIZE + DROP_x]
xor edx, r12d
cmp edx, 32
jae 1b
cvttss2si edx, [rax - DROP_SIZE + DROP_y]
xor edx, r13d
cmp edx, 32
jae 1b
sub rax, DROP_SIZE
2: RET
END

FN drop_tell, rbx
mov rbx, rsi
push rax
mov eax, 0x0E
call out_begin
pop rax
mov [rdi + HEAD_netid], eax
mov ecx, [rbx + DROP_uid]
mov edx, [rip + thrower]
dec edx
cmp eax, -1
cmove ecx, edx
mov [rdi + HEAD_uid], ecx
movzx eax, byte ptr [rbx + DROP_count]
cvtsi2ss xmm0, eax
movss [rdi + HEAD_amount], xmm0
movzx eax, word ptr [rbx]
mov [rdi + HEAD_id], eax
mov rax, [rbx + DROP_x]
mov [rdi + HEAD_x], rax
GO post_world
END

FN drop_put, rbx, rbp, r12, r13
mov ebx, edi
mov ebp, esi
mov r12d, edx
mov r13d, ecx
cmp r14, [rip + logs_place]
je 4f
test ebx, ebx
jz 4f
test ebp, ebp
jle 4f
cmp ebx, GEM_ITEM
je 2f
mov eax, ebx
ITEM_AT rax
cmp byte ptr [rax + ITEM_kind], IS_FISH
je 2f
1: call drop_match
jc 2f
movzx ecx, byte ptr [rax + DROP_count]
mov edx, STACK_MAX
sub edx, ecx
cmp edx, ebp
cmova edx, ebp
add [rax + DROP_count], dl
sub ebp, edx
mov rsi, rax
mov eax, -3
call drop_tell
TOUCH r14
test ebp, ebp
jnz 1b
2: test ebp, ebp
jz 4f
mov ecx, [r14 + PLACE_drop_count]
cmp ecx, WORLD_DROPS
jae 4f
inc dword ptr [r14 + PLACE_drop_count]
shl ecx, 4
lea rsi, [r14 + rcx + PLACE_drops]
mov [rsi], bx
cvtsi2ss xmm0, r12d
movss [rsi + DROP_x], xmm0
cvtsi2ss xmm0, r13d
movss [rsi + DROP_y], xmm0
mov eax, STACK_MAX
cmp eax, ebp
cmova eax, ebp
mov [rsi + DROP_count], ax
sub ebp, eax
mov eax, [r14 + PLACE_head + WORLDHEAD_last_drop]
inc eax
mov [r14 + PLACE_head + WORLDHEAD_last_drop], eax
mov [rsi + DROP_uid], eax
or eax, -1
call drop_tell
TOUCH r14
jmp 2b
4: mov eax, ebp
RET
END

FN drops_room
add edi, [r14 + PLACE_drop_count]
mov eax, WORLD_DROPS
cmp eax, edi
RET
END

FN drop_tile, rbx, rbp, r12
mov ebx, edi
mov ebp, esi
mov eax, edx
xor edx, edx
div dword ptr [r14 + PLACE_wide]
shl eax, 5
shl edx, 5
push rax
push rdx
call drop_shift
pop rdx
add edx, eax
push rdx
call drop_shift
pop rdx
pop rcx
add ecx, eax
mov edi, ebx
mov esi, ebp
GO drop_put
END

FN drop_shift
mov edi, 16
GO dice
END

FN gems_tile, rbx, rbp, r12
mov ebx, edi
mov r12d, esi
AT rbp, gem_piles
1: test ebx, ebx
jz 3f
movzx esi, word ptr [rbp]
cmp ebx, esi
jae 2f
add rbp, 2
jmp 1b
2: sub ebx, esi
mov edi, GEM_ITEM
mov edx, r12d
call drop_tile
jmp 1b
3: RET
END

FN drop_gone
mov esi, [r15 + PLAYER_netid]
GO drop_left
END

FN drop_left, rbx, rbp
mov ebx, edi
mov ebp, esi
mov eax, 0x0E
call out_begin
mov [rdi + HEAD_netid], ebp
or dword ptr [rdi + HEAD_uid], -1
mov [rdi + HEAD_id], ebx
GO post_world
END

FN drop_take, rbx
mov rbx, rsi
mov edi, [rsi + DROP_uid]
call drop_gone
mov rsi, rbx
GO drop_cut
END

FN drop_cut, rbx
mov rbx, rsi
mov eax, [r14 + PLACE_drop_count]
dec eax
mov [r14 + PLACE_drop_count], eax
shl eax, 4
movdqu xmm0, [r14 + rax + PLACE_drops]
movdqu [rbx], xmm0
TOUCH r14
RET
END

FN feet, rbx
call drop_shift
mov ebx, eax
call drop_shift
cvttss2si edx, [r15 + PLAYER_place_x]
cvttss2si ecx, [r15 + PLAYER_place_y]
add edx, ebx
add ecx, eax
test r14, r14
jz 1f
mov eax, [r14 + PLACE_wide]
shl eax, 5
dec eax
cmp edx, eax
cmovg edx, eax
mov eax, [r14 + PLACE_high]
shl eax, 5
dec eax
cmp ecx, eax
cmovg ecx, eax
1: RET
END

FN item_return, rbx
mov ebx, edi
call item_tradable
jc 1f
cmp dword ptr [r14 + PLACE_drop_count], WORLD_DROPS
jae 1f
mov edi, ebx
mov esi, 1
call bag_move
mov edi, ebx
mov esi, 1
jc bag_drop
call feet
sub rsp, 16
mov [rsp], bx
cvtsi2ss xmm0, edx
movss [rsp + DROP_x], xmm0
cvtsi2ss xmm0, ecx
movss [rsp + DROP_y], xmm0
mov word ptr [rsp + DROP_count], 1
mov eax, [r14 + PLACE_head + WORLDHEAD_last_drop]
inc eax
mov [r14 + PLACE_head + WORLDHEAD_last_drop], eax
mov [rsp + DROP_uid], eax
mov ebx, eax
mov rsi, rsp
or eax, -1
call drop_tell
add rsp, 16
mov edi, ebx
GO drop_gone
bag_drop:
call feet
mov edi, ebx
mov esi, 1
GO drop_put
1: mov edi, ebx
mov esi, 1
GO bag_change
END

FN chance
mov edi, 8
call dice
cmp eax, ebx
RET
END

FN drop_row
mov eax, edi
ITEM_AT rax
movzx eax, word ptr [rax + ITEM_rarity]
cmp eax, 1
adc eax, 0
AT r12, drops + drops_rows * 12
1: sub r12, 12
cmp ax, [r12]
jb 1b
RET
END

FN drops_give, rbx, rbp, r12, r13
mov ebp, edi
mov r13d, esi
call drop_row
movzx ebx, word ptr [r12 + 2]
call chance
jae 2f
movzx edi, word ptr [r12 + 6]
sub di, [r12 + 4]
inc edi
call dice
movzx edi, word ptr [r12 + 4]
add edi, eax
call gems_more
mov edi, eax
mov esi, r13d
call gems_tile
2: mov edi, ebp
mov esi, r13d
GO seed_give
END

FN seed_give, rbx, rbp, r12, r13
mov ebp, edi
mov r13d, esi
call drop_row
movzx ebx, word ptr [r12 + 8]
call chance
lea edi, [rbp + 1]
jb 3f
movzx ebx, word ptr [r12 + 10]
call chance
mov edi, ebp
jae 4f
3: mov esi, 1
mov edx, r13d
call drop_loot
4: call axe_hit
mov edi, BOON_BLOCK
call boon_roll
jnc 6f
mov edi, ebp
mov esi, 1
mov edx, r13d
call drop_loot
6: RET
END

FN tree_drop, rbx
mov ebx, edi
imul edi, edx, TREE_YIELD_SCALE
dec edi
mov eax, 1
cmp edi, eax
cmovl edi, eax
push rsi
call dice
pop rdx
lea esi, [rax + 1]
lea edi, [rbx - 1]
GO tea_loot
END

FN on_pickup, rbx
mov eax, [rsi + HEAD_id]
lea rbx, [r14 + PLACE_drops]
mov ecx, [r14 + PLACE_drop_count]
1: sub ecx, 1
jb 9f
cmp [rbx + DROP_uid], eax
je 2f
add rbx, DROP_SIZE
jmp 1b
2: mov edi, 7138
call wearing
jnc 9f
cvttss2si ecx, [rbx + DROP_x]
shr ecx, 5
cvttss2si edx, [rbx + DROP_y]
shr edx, 5
call drop_inside
call tile_index
mov edi, eax
call pick_guard
jc 9f
call tile_reach
jc 9f
mov rsi, rbx
GO drop_grab
9: RET
END

FN drop_grab, rbx, rbp, r12, r13
mov rbx, rsi
movdqu xmm0, [rbx]
sub rsp, 16
movdqu [rsp], xmm0
movzx r12d, word ptr [rbx]
movzx r13d, byte ptr [rbx + DROP_count]
mov ebp, r13d
cmp r12d, GEM_ITEM
je 3f
mov rdi, [r15 + PLAYER_account]
add rdi, ACCOUNT_purse
mov esi, r12d
call purse_count
mov ecx, STACK_MAX
sub ecx, eax
cmp ebp, ecx
cmova ebp, ecx
test ebp, ebp
jz 9f
jmp 4f
3: mov edi, ebp
call ill_gems
mov ebp, eax
4: mov edi, r12d
mov esi, ebp
call bag_move
jc 9f
mov rsi, rbx
call drop_take
cmp r12d, GEM_ITEM
jne 5f
mov rax, [r15 + PLAYER_account]
EARN GEMS, rax, rbp
call gems_send
jmp 8f
5: mov esi, r13d
sub esi, ebp
jz 6f
mov edi, r12d
cvttss2si edx, [rsp + DROP_x]
cvttss2si ecx, [rsp + DROP_y]
call drop_put
6: xor edi, edi
mov esi, r12d
mov edx, ebp
call cam_log
mov edi, r12d
mov esi, ebp
AT rdx, haul_taken
xor ecx, ecx
call haul
mov ecx, r12d
ITEM_AT rcx
movzx eax, word ptr [rcx + ITEM_rarity]
ITEM_NAME r12
cmp eax, RARITY_NONE
jae 7f
TELL item_found_rarity, num rbp, str r12, num rax
jmp 8f
7: TELL item_found, num rbp, str r12
8: add rsp, 16
clc
RET
9: add rsp, 16
stc
RET
END

FN pick_guard, rdi
mov ecx, edi
movzx eax, word ptr [r14 + rcx * 8 + PLACE_tiles]
cmp eax, 1422
je 1f
cmp eax, 2488
clc
jne 2f
1: xor esi, esi
call tile_can
2: RET
END

FN drop_inside
mov eax, [r14 + PLACE_wide]
dec eax
cmp ecx, eax
cmova ecx, eax
mov eax, [r14 + PLACE_high]
dec eax
cmp edx, eax
cmova edx, eax
RET
END

FN burn_box, rbx, rbp, r12, r13
mov ebp, ebx
xor r13d, r13d
1: cmp r13d, [r14 + PLACE_drop_count]
jae 9f
mov eax, r13d
shl eax, 4
lea rbx, [r14 + rax + PLACE_drops]
inc r13d
cvttss2si ecx, [rbx + DROP_x]
shr ecx, 5
cvttss2si edx, [rbx + DROP_y]
shr edx, 5
call drop_inside
call tile_index
cmp eax, ebp
jne 1b
movzx edi, word ptr [rbx]
AT rdx, burns
mov ecx, burns_rows
call pair_find
jc 1b
push rax
movzx r12d, byte ptr [rbx + DROP_count]
movzx edi, word ptr [rbx]
push rdi
mov esi, r12d
call bag_move
pop rdi
pop rax
jc 1b
push rax
push rdi
mov rsi, rbx
call drop_take
pop rdi
mov esi, r12d
neg esi
call bag_change
pop rdi
mov esi, r12d
mov edx, ebp
call drop_tile
xor r13d, r13d
jmp 1b
9: RET
END
