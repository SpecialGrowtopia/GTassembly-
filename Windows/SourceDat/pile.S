#include "core.inc"
#include "drop.inc"

.equ SNAP, 6140
.equ DYNAMO, 6142
.equ PILES_SHOWN, 60

FN pile_tile
cvttss2si ecx, [rsi + DROP_x]
shr ecx, 5
cvttss2si edx, [rsi + DROP_y]
shr edx, 5
call drop_inside
GO tile_index
END

FN pile_open
call pile_tile
mov edi, eax
cmp word ptr [r14 + rbx * 8 + PLACE_tiles], DYNAMO
jne 1f
xor edx, edx
div dword ptr [r14 + PLACE_wide]
mov ecx, eax
mov eax, ebx
xor edx, edx
div dword ptr [r14 + PLACE_wide]
cmp eax, ecx
jne 2f
mov ecx, edi
sub ecx, ebx
mov edx, ecx
neg edx
test word ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], TILE_FLIPPED
cmovnz ecx, edx
dec ecx
cmp ecx, 3
jb 3f
2: stc
RET
1: cmp eax, ebx
jne 2b
3: mov esi, TO_BREAK
GO tile_can
END

FN pile_page, rbp, r12, r13
lea rbp, [r14 + PLACE_drops]
mov r12d, [r14 + PLACE_drop_count]
xor r13d, r13d
1: sub r12d, 1
jb 3f
mov rsi, rbp
call pile_open
jc 2f
movzx ecx, word ptr [rbp]
movzx edx, byte ptr [rbp + DROP_count]
mov eax, ecx
ITEM_NAME rax
SHOW dlg_pile, num [rbp+DROP_uid], num rcx, str rax, num rdx
inc r13d
cmp r13d, PILES_SHOWN
je 3f
2: add rbp, DROP_SIZE
jmp 1b
3: test r13d, r13d
jnz 4f
SHOW dlg_pile_none
4: SHOW dlg_pile_end
RET
END

FN use_snap
call tile_page
call pile_page
call page_send
stc
RET
END

FN on_extract, rbx, rbp
mov ebx, edi
KEY button
jc 9f
mov rsi, rax
call number_read
jc 9f
lea rbp, [r14 + PLACE_drops]
mov ecx, [r14 + PLACE_drop_count]
1: sub ecx, 1
jb 9f
cmp [rbp + DROP_uid], eax
je 2f
add rbp, DROP_SIZE
jmp 1b
2: mov rsi, rbp
call pile_open
jc 9f
cmp word ptr [r14 + rbx * 8 + PLACE_tiles], DYNAMO
je 3f
mov esi, SNAP
call bag_count
jc 9f
3: mov rsi, rbp
call drop_grab
jc 8f
FX drawn
cmp word ptr [r14 + rbx * 8 + PLACE_tiles], DYNAMO
je 9f
mov edi, SNAP
or esi, -1
GO bag_change
8: BUBBLE goods_full
9: RET
END

FN pile_find, rbx, rbp, r12, r13
mov ebx, edi
mov ebp, esi
mov r13d, edx
lea r12, [r14 + PLACE_drops]
mov ecx, [r14 + PLACE_drop_count]
1: sub ecx, 1
jb 4f
cmp [r12], bp
jne 2f
movzx eax, byte ptr [r12 + DROP_count]
cmp eax, r13d
jb 2f
push rcx
mov rsi, r12
call pile_tile
pop rcx
cmp eax, ebx
je 3f
2: add r12, DROP_SIZE
jmp 1b
3: mov rsi, r12
4: RET
END

FN drop_spend, rbx
mov ebx, edx
call pile_find
jc 4f
sub [rsi + DROP_count], bl
jnz 5f
mov rbx, rsi
mov edi, [rsi + DROP_uid]
xor esi, esi
call drop_left
mov rsi, rbx
call drop_cut
clc
4: RET
5: mov eax, -3
call drop_tell
TOUCH r14
clc
RET
END
