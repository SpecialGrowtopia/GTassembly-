#include "core.inc"
#include "tables/table.inc"

.equ STORE_MOST, 0x10000
.equ TABS_MOST, 6
.equ GOODS_MOST, 256
.equ CONTENTS_MOST, 1024
.equ PARTS_MOST, 8
.equ PICKS_MOST, 40
.equ LOTS_MOST, 0x8000
.equ FIELDS, 7
.equ NOT_DRAWN, 0xC0
.equ LOT_WORD, 5

.equ GOOD_SOLD, 0
.equ GOOD_BANNER, 1
.equ GOOD_AGAIN, 2

STRUCT TAB
F key, 8
F name, 8
F tip, 8
F head, 8
F column, 8
ENDS

STRUCT GOOD
F key, 8
F name, 8
F about, 8
F sheet, 8
F parts, 8
F part_count
F price
F limit
F picks
F tab, 1
F kind, 1
F column, 1
F row, 1
F spare
ENDS
.equ GOOD_SHIFT, 6

STRUCT PART
F lots, 8
F lot_count
F item
F count
F spare
ENDS

CONST
#include "tables/money.inc"
#include "tables/backpack.inc"
store_path: .asciz "Graphic-Cache/store.txt"

ROOM store_tabs, TABS_MOST*TAB_SIZE
ROOM store_goods, GOODS_MOST*GOOD_SIZE
ROOM store_parts, CONTENTS_MOST*PART_SIZE
ROOM store_lots, LOTS_MOST*2
ROOM store_rows, (PARTS_MOST+PICKS_MOST+1)*8
ROOM fields, (FIELDS+1)*8
ROOM tab_count, 4, 4
ROOM good_count, 4, 4
ROOM content_count, 4, 4
ROOM lot_count, 4, 4
ROOM row_count, 4, 4

FN store_read, rbx, rbp, r12, r13, r14
AT rdi, store_path
call file_load
jc 8f
cmp edx, STORE_MOST
ja 8f
mov rbx, rax
mov eax, [rbx]
and eax, 0xffffff
cmp eax, 0xbfbbef
jne 1f
add rbx, 3
1: xor r13d, r13d
2: inc r13d
xor ebp, ebp
3: mov r12, rbx
4: cmp byte ptr [r12], 32
jne 4f
inc r12
jmp 4b
4: mov rbx, r12
mov rdi, r12
5: movzx r14d, byte ptr [rbx]
inc rbx
cmp r14d, '|'
je 6f
cmp r14d, 10
je 6f
test r14d, r14d
jz 6f
cmp r14d, 32
jbe 5b
mov rdi, rbx
jmp 5b
6: mov byte ptr [rdi], 0
AT rax, fields
mov [rax + rbp * 8], r12
inc ebp
cmp r14d, '|'
jne 7f
cmp ebp, FIELDS + 1
jb 3b
dec ebp
jmp 3b
7: call store_line
jnc 7f
LOG warn, goods_bad, at store_path, num r13, str [rip+fields]
7: test r14d, r14d
jnz 2b
call store_again
LOG info, goods_ready, at store_path, num [rip+tab_count], num [rip+good_count]
jmp 9f
8: LOG warn, file_missing, at store_path
9: clc
RET
END

FN store_again, rbx, rbp
AT rbx, store_goods
mov ebp, [rip + good_count]
1: dec ebp
js 3f
cmp byte ptr [rbx + GOOD_kind], GOOD_AGAIN
jne 2f
mov rsi, [rbx + GOOD_name]
call good_find
mov [rbx + GOOD_parts], rax
jnc 2f
LOG warn, goods_lost, at store_path, str [rbx+GOOD_name]
2: add rbx, GOOD_SIZE
jmp 1b
3: RET
END

FN digits
xor eax, eax
movzx ecx, byte ptr [rsi]
sub ecx, '0'
cmp ecx, 10
cmc
jc 2f
1: cmp eax, 0xCCCCCCB
cmc
jc 2f
lea eax, [rax + rax * 4]
lea eax, [rcx + rax * 2]
inc rsi
movzx ecx, byte ptr [rsi]
sub ecx, '0'
cmp ecx, 10
jb 1b
clc
2: RET
END

FN tab_find
AT rdx, store_tabs
xor ecx, ecx
1: cmp ecx, [rip + tab_count]
jae 5f
mov rdi, [rdx + TAB_key]
mov r8, rsi
2: mov al, [rdi]
test al, al
jz 3f
cmp al, [r8]
jne 4f
inc rdi
inc r8
jmp 2b
3: mov edi, ecx
cmp byte ptr [r8], 0
je 6f
cmp dword ptr [r8], '_' | 'm' << 8 | 'e' << 16 | 'n' << 24
jne 4f
cmp word ptr [r8 + 4], 'u'
je 6f
4: add rdx, TAB_SIZE
inc ecx
jmp 1b
5: xor edi, edi
stc
6: RET
END

FN good_find
AT rdx, store_goods
mov ecx, [rip + good_count]
mov r8, rsi
1: dec ecx
js 3f
cmp byte ptr [rdx + GOOD_kind], GOOD_SOLD
jne 2f
mov rdi, [rdx + GOOD_key]
mov rsi, r8
call text_same
je 4f
2: add rdx, GOOD_SIZE
jmp 1b
3: xor eax, eax
stc
RET
4: mov rax, rdx
RET
END

FN store_line, rbx, rbp, r12, r13
AT r12, fields
mov rsi, [r12]
mov al, [rsi]
cmp al, '['
je tab_line
cmp al, '#'
je 9f
test al, al
jz 9f
mov ebx, [rip + good_count]
cmp ebx, GOODS_MOST
jae 8f
shl ebx, GOOD_SHIFT
AT rcx, store_goods
add rbx, rcx
mov ecx, [rip + tab_count]
sub ecx, 1
jb 8f
mov [rbx + GOOD_tab], cl
cmp ebp, FIELDS
je good_line
cmp ebp, 1
jne 8f
cmp al, '='
jne 2f
1: inc rsi
cmp byte ptr [rsi], 32
je 1b
mov [rbx + GOOD_name], rsi
mov byte ptr [rbx + GOOD_kind], GOOD_AGAIN
jmp 3f
2: cmp dword ptr [rsi + 3], 'n' | 'e' << 8 | 'r' << 16 | ' ' << 24
jne 8f
add rsi, 7
call digits
jc 8f
mov [rbx + GOOD_column], al
mov byte ptr [rbx + GOOD_kind], GOOD_BANNER
3: inc dword ptr [rip + good_count]
9: clc
RET
8: stc
RET
tab_line:
cmp ebp, 3
jne 8b
mov eax, [rip + tab_count]
cmp eax, TABS_MOST
jae 8b
imul ebx, eax, TAB_SIZE
AT rcx, store_tabs
add rbx, rcx
inc rsi
mov [rbx + TAB_key], rsi
1: mov al, [rsi]
test al, al
jz 8b
inc rsi
cmp al, 32
jne 1b
mov byte ptr [rsi - 1], 0
call digits
jc 8b
mov [rbx + TAB_column], eax
cmp byte ptr [rsi], ']'
jne 8b
2: inc rsi
cmp byte ptr [rsi], 32
je 2b
mov [rbx + TAB_name], rsi
mov rax, [r12 + 8]
mov [rbx + TAB_tip], rax
mov rsi, [r12 + 16]
mov [rbx + TAB_head], rsi
mov rdi, rsi
3: lodsb
cmp al, '%'
jne 5f
mov cl, [rsi]
cmp cl, 'g'
je 4f
cmp cl, 't'
jne 5f
4: setne al
inc al
inc rsi
5: stosb
test al, al
jnz 3b
inc dword ptr [rip + tab_count]
clc
RET
good_line:
mov [rbx + GOOD_key], rsi
call good_find
jnc 8b
mov rax, [r12 + 8]
mov [rbx + GOOD_name], rax
mov rax, [r12 + 48]
mov [rbx + GOOD_about], rax
mov rsi, [r12 + 16]
call digits
jnc 1f
cmp dword ptr [rsi], 'b' | 'a' << 8 | 'g' << 16
jne 8b
xor eax, eax
jmp 2f
1: test eax, eax
jz 8b
cmp byte ptr [rsi], 't'
jne 2f
cmp eax, STACK_MAX
ja 8b
neg eax
2: mov [rbx + GOOD_price], eax
mov rsi, [r12 + 24]
call digits
cmp eax, STACK_MAX
ja 8b
mov [rbx + GOOD_limit], eax
mov rsi, [r12 + 40]
mov [rbx + GOOD_sheet], rsi
cmp word ptr [rsi], '1' | ':' << 8
jne 3f
AT rax, nothing
mov [rbx + GOOD_sheet], rax
3: mov al, [rsi]
test al, al
jz 8b
inc rsi
cmp al, ':'
jne 3b
mov byte ptr [rsi - 1], 0
call digits
jc 8b
mov [rbx + GOOD_column], al
cmp byte ptr [rsi], ','
jne 8b
inc rsi
call digits
jc 8b
mov [rbx + GOOD_row], al
xor ebp, ebp
mov [rbx + GOOD_picks], ebp
mov [rbx + GOOD_kind], bpl
mov eax, [rip + content_count]
imul r13d, eax, PART_SIZE
AT rcx, store_parts
add r13, rcx
mov [rbx + GOOD_parts], r13
cmp [rbx + GOOD_price], ebp
je 7f
mov rsi, [r12 + 32]
4: cmp byte ptr [rsi], 32
jne 5f
inc rsi
jmp 4b
5: cmp byte ptr [rsi], 0
je 6f
mov eax, [rip + content_count]
add eax, ebp
cmp eax, CONTENTS_MOST
jae 8b
cmp ebp, PARTS_MOST
jae 8b
call part_read
jc 8b
inc ebp
add r13, PART_SIZE
jmp 4b
6: test ebp, ebp
jz 8b
7: mov [rbx + GOOD_part_count], ebp
add [rip + content_count], ebp
inc dword ptr [rip + good_count]
clc
RET
END

FN part_read, r12
xor r12d, r12d
mov [r13 + PART_item], r12d
mov edx, IS_SEED
cmp byte ptr [rsi], 's'
je 1f
mov edx, IS_CLOTHES
cmp byte ptr [rsi], 'w'
je 1f
call digits
jc 9f
mov [r13 + PART_item], eax
cmp eax, [rip + item_count]
jae 8f
cmp eax, GEM_ITEM
je 8f
ITEM_AT rax
cmp byte ptr [rax + ITEM_kind], 2
jb 9f
jmp 3f
1: mov r12d, PICKS_MOST
add rsi, LOT_WORD
call digits
jc 9f
mov r8d, eax
cmp byte ptr [rsi], '-'
jne 8f
inc rsi
call digits
jc 9f
call lots_draw
jc 9f
3: mov eax, 1
cmp byte ptr [rsi], '*'
jne 4f
inc rsi
call digits
jc 9f
4: mov [r13 + PART_count], eax
add [rbx + GOOD_picks], eax
dec eax
cmp eax, [rbx + GOOD_limit]
jae 8f
test r12d, r12d
jz 9f
cmp r12d, [rbx + GOOD_picks]
9: RET
8: stc
RET
END

FN lots_draw, rbx
mov ecx, [rip + lot_count]
AT r10, store_lots
lea r10, [r10 + rcx * 2]
mov [r13 + PART_lots], r10
mov r11, [rip + items]
xor edi, edi
xor ebx, ebx
1: cmp [r11 + ITEM_kind], dl
jne 2f
movzx r9d, word ptr [r11 + ITEM_rarity]
cmp r9d, r8d
jb 2f
cmp eax, r9d
jb 2f
test byte ptr [r11 + ITEM_class], NOT_DRAWN
jnz 2f
cmp ecx, LOTS_MOST
jae 3f
mov [r10 + rbx * 2], di
inc ebx
inc ecx
2: add r11, ITEM_SIZE
inc edi
cmp edi, [rip + item_count]
jb 1b
mov [r13 + PART_lot_count], ebx
mov [rip + lot_count], ecx
cmp ebx, 1
RET
3: stc
RET
END

FN bag_price
mov rax, [r15 + PLAYER_account]
mov eax, [rax + ACCOUNT_purse + PURSE_slots]
cmp eax, BAG_LIMIT
cmc
jc 1f
sub eax, BAG_START
xor edx, edx
mov ecx, BAG_STEP
div ecx
inc eax
imul ecx, eax, BAG_PRICE_SQUARE
add ecx, BAG_PRICE_LINEAR
imul eax, ecx
add eax, BAG_PRICE_BASE
clc
1: RET
END

FN good_show, rbx
mov rbx, rdi
test rdi, rdi
jz 9f
mov eax, [rbx + GOOD_price]
test eax, eax
jnz 1f
call bag_price
jc 9f
1: movzx ecx, byte ptr [rbx + GOOD_column]
movzx edx, byte ptr [rbx + GOOD_row]
SHOW store_item, str [rbx+GOOD_key], str [rbx+GOOD_name], str [rbx+GOOD_sheet], str [rbx+GOOD_about], num rcx, num rdx, num rax
9: RET
END

FN store_show, rbx, rbp, r12, r13
mov r12d, edi
mov r13, rsi
cmp edi, [rip + tab_count]
jb 1f
GO store_later
1: mov esi, TOKEN_ITEM
call bag_count
mov ecx, eax
imul eax, r12d, TAB_SIZE
AT rsi, store_tabs
mov rsi, [rsi + rax + TAB_head]
mov rax, [r15 + PLAYER_account]
LINE , big [rax+ACCOUNT_purse+PURSE_gems], num rcx
call page_begin
SHOW store_page, at line_text
AT rbx, store_tabs
xor ebp, ebp
2: xor eax, eax
cmp ebp, r12d
sete al
SHOW store_tab, str [rbx+TAB_key], str [rbx+TAB_name], str [rbx+TAB_tip], num rax, num [rbx+TAB_column]
add rbx, TAB_SIZE
inc ebp
cmp ebp, [rip + tab_count]
jb 2b
AT rbx, store_goods
mov ebp, [rip + good_count]
3: dec ebp
js 6f
cmp [rbx + GOOD_tab], r12b
jne 5f
mov rdi, rbx
cmp byte ptr [rbx + GOOD_kind], GOOD_BANNER
jb 4f
mov rdi, [rbx + GOOD_parts]
ja 4f
movzx eax, byte ptr [rbx + GOOD_column]
SHOW store_banner, num rax
jmp 5f
4: call good_show
5: add rbx, GOOD_SIZE
jmp 3b
6: test r13, r13
jz 7f
SHOW store_select, str r13
7: SAY me, store, at page
RET
END

FN store_later
SAY me, store_result, at system_not_ready
RET
END

FN on_store
xor edi, edi
xor esi, esi
GO store_show
END

FN on_store_page, rbx
KEY selection
jc 1f
mov rsi, rax
call good_find
jc 1f
mov rax, [rax + GOOD_key]
1: mov rbx, rax
KEY item
mov rsi, rax
mov edi, 0
jc 2f
call tab_find
2: mov rsi, rbx
GO store_show
END

FN on_buy, rbx
KEY item
jc 9f
mov rbx, rax
mov rsi, rax
call tab_find
jc 1f
xor esi, esi
GO store_show
1: mov rsi, rbx
call good_find
jc 2f
mov rdi, rax
cmp dword ptr [rax + GOOD_price], 0
je 3f
GO good_buy
2: GO store_later
3: GO bag_grow
9: RET
END

FN row_add
AT rdx, store_rows
mov ecx, [rip + row_count]
1: sub ecx, 1
jb 2f
cmp [rdx + rcx * 8], edi
jne 1b
add [rdx + rcx * 8 + 4], esi
RET
2: mov ecx, [rip + row_count]
inc dword ptr [rip + row_count]
mov [rdx + rcx * 8], edi
mov [rdx + rcx * 8 + 4], esi
RET
END

FN bag_grow, rbx
call bag_price
jnc 1f
GO store_later
1: mov ebx, eax
and dword ptr [rip + row_count], 0
mov edi, GEM_ITEM
mov esi, eax
neg esi
call row_add
mov edi, CHANGE_SLOTS
mov esi, BAG_STEP
call row_add
call rows_plan
jc 2f
call bag_take
call bag_send
mov rcx, [r15 + PLAYER_account]
LINE store_bought_backpack, num rbx, big [rcx+ACCOUNT_purse+PURSE_gems], num [rcx+ACCOUNT_purse+PURSE_slots]
GO store_done
2: LINE store_short_gems, big rcx
GO store_say
END

FN rows_plan
AT rsi, store_rows
mov edx, [rip + row_count]
GO bag_plan
END

FN store_say
SAY me, store_result, at line_text
RET
END

FN store_done
call store_say
HEAR me, cash_register
call gems_send
GO keep_now
END

FN lots_left, rbx
mov rsi, [rbp + PART_lots]
mov ecx, [rbp + PART_lot_count]
AT rdi, page
AT r8, out
mov r9d, [r12 + GOOD_limit]
sub r9d, [r12 + GOOD_picks]
xor eax, eax
xor edx, edx
1: movzx r10d, word ptr [rsi]
add rsi, 2
movzx r11d, byte ptr [r8 + r10]
cmp r11d, r9d
jg 2f
mov [rdi + rax * 2], r10w
inc eax
cmp r11d, 1
adc edx, 0
2: dec ecx
jnz 1b
RET
END

FN good_buy, rbx, rbp, r12, r13
mov r12, rdi
AT rdi, out
mov ecx, [rip + item_count]
xor eax, eax
rep stosb
call my_purse
AT rdx, out
mov ecx, [rdi + PURSE_used]
1: sub ecx, 1
jb 2f
movzx eax, word ptr [rdi + rcx * 4 + PURSE_items]
mov r8b, [rdi + rcx * 4 + PURSE_items + 2]
mov [rdx + rax], r8b
jmp 1b
2: and dword ptr [rip + row_count], 0
mov edi, GEM_ITEM
mov esi, [r12 + GOOD_price]
neg esi
js 3f
mov edi, TOKEN_ITEM
neg esi
3: call row_add
call rows_plan
jnc 5f
cmp dword ptr [r12 + GOOD_price], 0
AT rsi, store_short_tokens
jl 4f
AT rsi, store_short_gems
4: LINE , big rcx
GO store_say
5: mov rbp, [r12 + GOOD_parts]
mov r13d, [r12 + GOOD_part_count]
xor ebx, ebx
6: mov edi, [rbp + PART_item]
test edi, edi
jz 7f
mov esi, [rbp + PART_count]
AT rdx, out
movzx eax, byte ptr [rdx + rdi]
cmp eax, 1
adc ebx, 0
add eax, esi
cmp eax, [r12 + GOOD_limit]
ja 11f
call row_add
jmp 8f
7: call lots_left
test eax, eax
jz 12f
mov ecx, [rbp + PART_count]
cmp edx, ecx
cmova edx, ecx
add ebx, edx
8: add rbp, PART_SIZE
dec r13d
jnz 6b
call my_purse
mov eax, [rdi + PURSE_slots]
sub eax, [rdi + PURSE_used]
cmp ebx, eax
jg 13f
mov rbp, [r12 + GOOD_parts]
mov ebx, [r12 + GOOD_part_count]
9: cmp dword ptr [rbp + PART_item], 0
jne 10f
call lots_left
push rax
mov r13d, [rbp + PART_count]
14: mov edi, [rsp]
call dice
AT rcx, page
movzx edi, word ptr [rcx + rax * 2]
mov esi, 1
call row_add
dec r13d
jnz 14b
pop rax
10: add rbp, PART_SIZE
dec ebx
jnz 9b
call rows_plan
jc 12f
call bag_take
mov rsi, [r12 + GOOD_name]
call buzz_sale
AT rsi, store_rows
mov edx, [rip + row_count]
call changes_tell
AT rsi, store_rows
mov edx, [rip + row_count]
call changes_list
mov rbx, rax
mov rcx, [r15 + PLAYER_account]
mov rcx, [rcx + ACCOUNT_purse + PURSE_gems]
mov edx, [r12 + GOOD_price]
AT rsi, store_bought_gems
test edx, edx
jns 15f
push rdx
mov esi, TOKEN_ITEM
call bag_count
mov ecx, eax
pop rdx
neg edx
AT rsi, store_bought_tokens
15: LINE , str [r12+GOOD_name], num rdx, big rcx, str rbx
GO store_done
11: ITEM_NAME rdi
LINE store_stack_full, str rdi
GO store_say
12: GO store_later
13: LINE store_slots_needed, num rbx
GO store_say
END
