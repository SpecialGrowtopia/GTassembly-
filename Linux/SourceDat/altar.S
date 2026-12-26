#include "core.inc"
#include "tables/table.inc"

.equ ALTAR, 5086
.equ SOUL, 5202
.equ GIFT, 5
.equ RISE_SIZE, 14

.macro RISE from, to, soul, item, count, last, last_count
.short \from, \to, \soul, \item, \count, \last, \last_count
.endm

CONST
.balign 2
#include "tables/altar.inc"

FN gift_now
call today
xor edx, edx
mov ecx, altar_gifts_count
div ecx
AT rcx, altar_gifts
movzx eax, word ptr [rcx + rdx * 2]
RET
END

FN altar_page, rbx, rbp, r12
call gift_now
ITEM_NAME rax
SHOW dlg_altar, big GIFT, str rax
AT rbx, rises
xor ebp, ebp
xor r12d, r12d
1: inc ebp
movzx esi, word ptr [rbx]
call bag_count
jc 2f
inc r12d
movzx eax, word ptr [rbx]
ITEM_NAME rax
movzx ecx, word ptr [rbx + 4]
movzx edx, word ptr [rbx + 8]
movzx esi, word ptr [rbx + 6]
ITEM_NAME rsi
SHOW dlg_altar_row, num rbp, str rax, num rcx, num rdx, str rsi
movzx edx, word ptr [rbx + 12]
movzx esi, word ptr [rbx + 10]
ITEM_NAME rsi
SHOW dlg_altar_last, num rdx, str rsi
2: add rbx, RISE_SIZE
cmp ebp, rises_count
jb 1b
test r12d, r12d
jnz 3f
SHOW dlg_altar_none
3: SHOW dlg_altar_end
RET
END

FN on_altar, rbx
cmp word ptr [r14 + rdi * 8 + PLACE_tiles], ALTAR
jne 9f
KEYNUM button
jc 9f
dec eax
cmp eax, rises_count
jae 9f
imul eax, eax, RISE_SIZE
AT rbx, rises
add rbx, rax
movzx edi, word ptr [rbx]
or esi, -1
call row_put
mov edi, SOUL
.irp at, 4, 8, 12
movzx esi, word ptr [rbx + \at]
neg esi
.if \at != 4
movzx edi, word ptr [rbx + \at - 2]
.endif
call row_put
.endr
call gift_now
mov edi, eax
mov esi, -GIFT
call row_put
movzx edi, word ptr [rbx + 2]
mov esi, 1
call row_put
GO rows_trade
9: RET
END
