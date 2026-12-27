#include "core.inc"
#include "tables/table.inc"

CONST
#include "tables/swaps.inc"

FN box_open, rbx, rbp, r12
call prize_find
jc 9f
mov rbx, rax
movzx eax, word ptr [rbx]
ITEM_AT rax
cmp byte ptr [rax + ITEM_kind], IS_TOKEN
je 1f
cmp byte ptr [rax + ITEM_kind], IS_USED
stc
jne 9f
1:
mov rdi, rbx
call prize_draw
mov ebp, eax
mov r12d, edx
AT rsi, prize_rows
movzx eax, word ptr [rbx]
mov [rsi], eax
or dword ptr [rsi + 4], -1
movzx eax, word ptr [rbx + 8]
mov [rsi + 8], eax
movzx eax, word ptr [rbx + 6]
neg eax
mov [rsi + 12], eax
lea edx, [rbp + 2]
call goods_trade
mov eax, 0
jc 8f
FXME open
mov edi, r12d
call rare_tell
mov edi, 1
call xp_give
mov eax, 1
8: clc
9: RET
END

FN goods_trade, rbx
mov ebx, edx
call goods_swap
jc 1f
AT rsi, prize_rows
mov edx, ebx
call changes_list
cmp byte ptr [rax], 0
je 1f
NOTICE box_opened, str rax
clc
1: RET
END

FN goods_swap, rbx, rbp
mov rbx, rsi
mov ebp, edx
call bag_plan
jc 1f
call bag_take
mov rsi, rbx
mov edx, ebp
call changes_tell
call gems_send
clc
RET
1: cmp eax, PURSE_SHORT
AT rsi, goods_short
je 2f
AT rsi, goods_full
2: BUBBLE
stc
RET
END

FN swap_open
AT rsi, swaps
mov edx, swaps_rows
GO swap_from
END

FN swap_row
mov rax, rsi
1: cmp [rax], di
je 2f
add rax, rcx
dec edx
jnz 1b
stc
RET
2: cmp [rax + rcx], di
jne 3f
push rax
push rcx
mov edi, 2
call dice
pop rcx
pop rdx
imul eax, ecx
add rax, rdx
3: clc
RET
END

FN swap_from, rbx, r12
mov ecx, 8
call swap_row
jc 5f
mov rbx, rax
AT rsi, prize_rows
movzx eax, word ptr [rbx]
mov [rsi], eax
movzx eax, word ptr [rbx + 2]
neg eax
mov [rsi + 4], eax
movzx eax, word ptr [rbx + 4]
mov [rsi + 8], eax
movzx eax, word ptr [rbx + 6]
mov [rsi + 12], eax
mov edx, 2
call goods_swap
jnc 3f
cmp eax, PURSE_SHORT
jne 4f
movzx eax, word ptr [rbx + 2]
movzx ecx, word ptr [rbx]
ITEM_NAME rcx
BUBBLE swap_needs, num rax, str rcx
clc
RET
3: movzx r12d, word ptr [rbx]
movzx eax, word ptr [rbx + 2]
movzx ecx, word ptr [rbx]
ITEM_NAME rcx
movzx edx, word ptr [rbx + 6]
movzx ebx, word ptr [rbx + 4]
ITEM_NAME rbx
NOTICE lock_exchanged, num rax, str rcx, num rdx, str rbx
mov edi, r12d
call joy_item
4: clc
5: RET
END

FN goods_use, rbx
mov ebx, edi
call box_open
jnc 1f
mov edi, ebx
GO swap_open
1: RET
END

FN goods_part, rbx
mov ebx, edi
mov esi, edi
call bag_count
jc 9f
mov eax, ebx
ITEM_AT rax
cmp byte ptr [rax + ITEM_kind], IS_PART
stc
jne 9f
mov edi, ebx
call use_find
jnc 9f
mov edi, ebx
call title_find
jnc 9f
mov edi, ebx
GO juice_find
9: RET
END

FN on_info_use, rbx
test r14, r14
jz 9f
KEY button
jc 9f
cmp byte ptr [rax], 'u'
jne 9f
KEYNUM itemID
jc 9f
cmp eax, [rip + item_count]
jae 9f
mov ebx, eax
mov edi, eax
call goods_part
jc 9f
mov edi, ebx
GO goods_tap
9: RET
END

FN goods_tap, rbx, rbp, r12, r13
mov r12d, edi
call use_find
jc 2f
mov r13, r12
ITEM_AT r13
cmp byte ptr [r13 + ITEM_kind], IS_PART
stc
jne 1f
mov esi, r12d
call bag_count
jc 1f
call stand_tile
mov ebx, eax
lea rbp, [r14 + rbx * 8 + PLACE_tiles]
call tile_use
clc
1: RET
2: mov edi, r12d
call title_tap
jnc 1b
mov edi, r12d
call juice_tap
jnc 1b
mov edi, r12d
GO goods_use
END
