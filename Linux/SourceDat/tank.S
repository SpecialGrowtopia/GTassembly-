#include "core.inc"
#include "tables/table.inc"

.equ IS_POOL, 0x3F
.equ IS_MOUNT, 0x57
.equ IS_TRAINER, 0x6D
.equ CRAB_MOUNT, 6328
.equ POOL_MOST, 10
.equ GLOW, 0x10
.equ FISH_ROW, 6

STRUCT CATCH
F item, 2
F size, 1
F spare, 1
ENDS

STRUCT POOL
F glow, 1
F count, 1
F spare, 2
F fish, POOL_MOST * CATCH_SIZE
ENDS

FN pool_mine
mov edi, ebx
call tile_lock
mov edi, eax
call lock_rank
cmp eax, RANK_OWNER
RET
END

FN pool_note
mov edi, ebx
mov esi, IS_POOL
call note_get
lea rax, [rax + NOTE_SIZE]
RET
END

FN pool_busy
movzx eax, byte ptr [r13 + ITEM_kind]
cmp eax, IS_TRAINER
je 1f
cmp eax, IS_POOL
clc
jne 9f
call pool_mine
AT rsi, pool_owner
jc 8f
1: movzx esi, byte ptr [r13 + ITEM_kind]
mov edi, ebx
call note_get
cmc
jnc 9f
AT rsi, port_holds
8: BUBBLE
stc
9: RET
END

FN catch_row, rbx, rbp
mov rbx, rdi
mov ebp, esi
movzx edi, word ptr [rbx + CATCH_item]
call fish_of
movzx edx, byte ptr [rbx + CATCH_size]
AT rcx, nothing
cmp dx, [rax + 4]
jb 1f
AT rcx, fish_perfect
je 1f
AT rcx, fish_massive
1: movzx eax, word ptr [rbx + CATCH_item]
mov r8d, eax
ITEM_NAME r8
SHOW dlg_catch, num rax, str rcx, str r8, num rdx
test ebp, ebp
jz 2f
AT rcx, port_take
SHOW dlg_button, num rbp, str rcx
2: RET
END

FN fish_offers, rbx, rbp, r12
mov rbx, rdi
mov rbp, rsi
mov r12d, edx
1: movzx edi, word ptr [rbx]
movzx esi, word ptr [rbx + 4]
and esi, r12d
call port_offer
add rbx, FISH_ROW
cmp rbx, rbp
jb 1b
RET
END

FN pool_page, rbp, r12, r13
call pool_mine
cmc
sbb r13d, r13d
call pool_note
mov r12, rax
mov ebp, 0
jc 2f
1: lea rdi, [r12 + rbp * 4 + POOL_fish]
inc ebp
mov esi, ebp
and esi, r13d
call catch_row
cmp bpl, [r12 + POOL_count]
jb 1b
movzx eax, byte ptr [r12 + POOL_glow]
shr eax, 4
2: cmovc eax, ebp
test r13d, r13d
jz 3f
SHOW dlg_pool, num rax
cmp ebp, POOL_MOST
jae 3f
AT rdi, fishes
AT rsi, catches
xor edx, edx
call fish_offers
3: SHOW dlg_pool_end
RET
END

FN on_pool, rbx, rbp, r12, r13
mov ebx, edi
call pool_mine
jc 9f
xor ebp, ebp
call pool_note
cmovnc rbp, rax
xor r12d, r12d
KEYNUM button
jc 4f
mov r12d, eax
cmp eax, POOL_MOST
ja 2f
test rbp, rbp
jz 9f
sub eax, 1
jb 9f
cmp al, [rbp + POOL_count]
jae 9f
lea r13, [rbp + rax * 4 + POOL_fish]
movzx edi, word ptr [r13 + CATCH_item]
movzx esi, byte ptr [r13 + CATCH_size]
call row_put
call rows_trade
jc 9f
movzx eax, byte ptr [rbp + POOL_count]
dec eax
mov [rbp + POOL_count], al
mov ecx, [rbp + rax * 4 + POOL_fish]
mov [r13], ecx
jnz 4f
mov edi, ebx
call note_clear
jmp 5f
2: cmp eax, [rip + item_count]
jae 9f
mov edi, eax
call fish_of
jc 9f
mov esi, r12d
call bag_count
jc 9f
mov r13d, eax
test rbp, rbp
jnz 3f
mov edi, ebx
mov esi, IS_POOL
mov edx, POOL_SIZE
call note_put
jc 9f
mov rbp, rax
and dword ptr [rbp], 0
3: movzx eax, byte ptr [rbp + POOL_count]
cmp eax, POOL_MOST
jae 9f
inc byte ptr [rbp + POOL_count]
mov ecx, r13d
shl ecx, 16
or ecx, r12d
mov [rbp + rax * 4 + POOL_fish], ecx
mov edi, r12d
mov esi, r13d
neg esi
call bag_change
4: test rbp, rbp
jz 9f
KEYNUM glow
jc 5f
shl eax, 4
and eax, GLOW
mov [rbp + POOL_glow], al
5: mov edi, ebx
call tile_saved
test r12d, r12d
jz 9f
call tile_page
call pool_page
GO page_send
9: RET
END

FN pool_extra
lea r8, [rdi + 5]
test rbp, rbp
jz 2f
lea rsi, [rbp + NOTE_SIZE]
mov al, [rsi + POOL_glow]
stosb
movzx ecx, byte ptr [rsi + POOL_count]
lea eax, [rcx * 2]
stosd
1: movzx eax, word ptr [rsi + POOL_fish + CATCH_item]
stosd
movzx eax, byte ptr [rsi + POOL_fish + CATCH_size]
stosd
add rsi, CATCH_SIZE
dec ecx
jnz 1b
mov r8, rdi
2: mov rdi, r8
RET
END

FN mount_note
mov edi, ebx
mov esi, IS_MOUNT
GO note_get
END

FN mount_range
AT rdi, fishes
AT rsi, crabs
cmp word ptr [r14 + rbx * 8 + PLACE_tiles], CRAB_MOUNT
jne 1f
mov rdi, rsi
AT rsi, catches
1: RET
END

FN mount_page
call mount_note
jc 1f
lea rdi, [rax + NOTE_SIZE]
xor esi, esi
call catch_row
jmp 2f
1: SHOW dlg_mount
call tile_mine
jc 2f
call mount_range
or edx, -1
call fish_offers
2: SHOW dlg_mount_end
RET
END

FN on_mount, rbx, rbp, r12
mov ebx, edi
KEYNUM button
jc 9f
mov ebp, eax
cmp eax, [rip + item_count]
jae 9f
call tile_mine
jc 9f
call mount_note
jnc 9f
mov edi, ebp
call fish_of
jc 9f
call mount_range
cmp rax, rdi
jb 9f
cmp rax, rsi
jae 9f
movzx r12d, word ptr [rax + 4]
mov esi, ebp
call bag_count
jc 9f
cmp eax, r12d
jb 9f
mov r12d, eax
mov edi, ebx
mov esi, IS_MOUNT
mov edx, CATCH_SIZE
call note_put
jc 9f
mov [rax], ebp
mov [rax + CATCH_size], r12b
mov edi, ebp
mov esi, r12d
neg esi
call bag_change
mov edi, ebx
call tile_saved
9: RET
END

FN mount_extra
lea rax, [rdi + 7]
test rbp, rbp
jz 1f
movzx ecx, word ptr [rbp + NOTE_SIZE + CATCH_item]
mov [rdi + 2], ecx
mov cl, [rbp + NOTE_SIZE + CATCH_size]
mov [rdi + 6], cl
1: mov rdi, rax
RET
END
