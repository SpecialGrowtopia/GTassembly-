#include "core.inc"
#include "button.inc"
#include "tables/table.inc"

CONST
#include "tables/sales.inc"

.equ LOCKER, 3682
.equ LOCKER_SHOP, 11
.equ LOCKER_STAY, 86400

ROOM sale_rows, 24

FN sales_page
SHOW dlg_sales
RET
END

FN sale_at
AT rdx, sales
lea rcx, [rax + rax * 2]
lea rbx, [rdx + rcx * 2]
movzx edx, word ptr [rbx]
AT rcx, shops
lea rbp, [rcx + rdx * 4]
RET
END

FN sale_show, rbx, rbp
push rax
push rax
call sale_at
pop rax
pop rax
movzx ecx, word ptr [rbx + 2]
mov r8d, ecx
ITEM_NAME r8
movzx edx, word ptr [rbx + 4]
movzx r9d, word ptr [rbp]
ITEM_NAME r9
SHOW, num rax, str r8, num rdx, str r9, num rcx
RET
END

FN locker_page, rbp
mov eax, [rip + now_s]
sub eax, [r14 + rbx * 4 + PLACE_stamps]
cmp eax, LOCKER_STAY
jae 2f
SHOW dlg_locker
mov ebp, LOCKER_SHOP
1: mov edi, ebp
call shop_rows
inc ebp
cmp ebp, shops_rows
jb 1b
SHOW dlg_shop_end
RET
2: SHOW dlg_locker_gone
lea rbp, [r14 + rbx * 8 + PLACE_tiles]
call tile_gone
GO keep_now
END

FN shop_page
push rax
push rax
SHOW dlg_shop
pop rdi
pop rdi
movzx edi, dil
call shop_rows
SHOW dlg_shop_end
RET
END

FN shop_rows, rbx, r12
mov r12d, edi
xor ebx, ebx
1: mov eax, ebx
AT rcx, sales
lea rdx, [rax + rax * 2]
cmp [rcx + rdx * 2], r12w
jne 2f
AT rsi, dlg_shop_row
call sale_show
2: inc ebx
cmp ebx, sales_rows
jb 1b
RET
END

FN sale_buy, rbx, rbp
call sale_at
movzx edi, word ptr [rbx]
call sale_near
jnc 3f
RET
3: movzx esi, word ptr [rbp]
call bag_count
mov ecx, 0
cmovc eax, ecx
movzx ecx, word ptr [rbx + 4]
xor edx, edx
cmp word ptr [rbp + 2], dx
je 1f
sub ecx, eax
jbe 1f
lea eax, [rcx + 99]
mov ecx, 100
div ecx
mov edx, eax
1: AT rsi, sale_rows
movzx eax, word ptr [rbx + 2]
mov [rsi], eax
mov dword ptr [rsi + 4], 1
movzx eax, word ptr [rbp]
mov [rsi + 8], eax
imul eax, edx, 100
movzx ecx, word ptr [rbx + 4]
sub eax, ecx
mov [rsi + 12], eax
movzx eax, word ptr [rbp + 2]
mov [rsi + 16], eax
neg edx
mov [rsi + 20], edx
cmp edx, 1
mov edx, 3
sbb edx, 0
call bag_plan
jc 8f
call bag_take
AT rsi, sale_rows
mov edx, 3
call changes_tell
call gems_send
movzx eax, word ptr [rbx + 2]
ITEM_NAME rax
TELL sale_done, str rax
GO keep_now
8: BUBBLE sale_short
RET
END

FN on_sale, rbx, rbp, r12
mov r12d, edi
movzx ebx, byte ptr [rax]
lea rsi, [rax + 1]
call number_read
jc 9f
cmp ebx, 'c'
jne 1f
cmp eax, LOCKER_SHOP
jae 9f
push rax
push rax
mov ebx, r12d
call page_begin
pop rax
pop rax
call shop_page
GO page_send
1: cmp eax, sales_rows
jae 9f
cmp ebx, 'y'
jne 2f
GO sale_buy
2: cmp ebx, 'b'
jne 9f
mov ebx, r12d
push rax
push rax
call page_begin
pop rax
pop rax
AT rsi, dlg_sale_sure
call sale_show
GO page_send
9: RET
END

FN on_voucher
KEY button
jc 9f
cmp byte ptr [rax], 'b'
jne 9f
lea rsi, [rax + 1]
call number_read
jc 9f
cmp eax, sales_rows
jae 9f
AT rcx, sales
lea rdx, [rax + rax * 2]
cmp word ptr [rcx + rdx * 2], 15
jne 9f
GO sale_buy
9: RET
END
