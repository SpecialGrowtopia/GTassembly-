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

ROOM altar_short, 4

FN gift_now
call today
xor edx, edx
mov ecx, altar_gifts_count
div ecx
AT rcx, altar_gifts
movzx eax, word ptr [rcx + rdx * 2]
RET
END

FN altar_need, rbx, rbp
mov ebx, edi
mov ebp, esi
mov esi, edi
call bag_count
cmc
sbb ecx, ecx
and eax, ecx
AT rdx, altar_has
cmp eax, ebp
jae 1f
AT rdx, altar_lacks
inc dword ptr [rip + altar_short]
1: mov rcx, rbx
ITEM_NAME rcx
SHOW dlg_altar_need, str rcx, num rbx, str rdx, num rax, num rbp
RET
END

FN altar_page, rbx, rbp, r12
SHOW dlg_altar
AT rbx, rises
xor ebp, ebp
xor r12d, r12d
1: inc ebp
movzx esi, word ptr [rbx]
call bag_count
jc 2f
inc r12d
movzx ecx, word ptr [rbx]
mov eax, ecx
ITEM_NAME rax
movzx esi, word ptr [rbx + 2]
mov edx, esi
ITEM_NAME rdx
SHOW dlg_altar_row, str rax, num rcx, str rdx, num rsi
and dword ptr [rip + altar_short], 0
mov edi, SOUL
movzx esi, word ptr [rbx + 4]
call altar_need
movzx edi, word ptr [rbx + 6]
movzx esi, word ptr [rbx + 8]
call altar_need
movzx edi, word ptr [rbx + 10]
movzx esi, word ptr [rbx + 12]
call altar_need
call gift_now
mov edi, eax
mov esi, GIFT
call altar_need
AT rsi, dlg_altar_short
cmp dword ptr [rip + altar_short], 0
jne 4f
AT rsi, dlg_altar_go
4: SHOW , num rbp
2: add rbx, RISE_SIZE
cmp ebp, rises_count
jb 1b
test r12d, r12d
jnz 3f
SHOW dlg_altar_none
3: SHOW dlg_altar_end
RET
END

FN on_altar, rbx, rbp
mov ebp, edi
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
call rows_trade
jc 9f
FX raised, ebp
movzx eax, word ptr [rbx + 2]
ITEM_NAME rax
HERALD altar_raised, str [r15+PLAYER_name], str rax
mov edi, ebp
GO tile_wrench
9: RET
END
