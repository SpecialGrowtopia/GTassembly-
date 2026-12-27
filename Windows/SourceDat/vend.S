#include "core.inc"
#include "button.inc"

.equ VEND_MOST, 5000
.equ PRICE_TOP, 1000000
.equ VENDER, 2978
.equ DIGI, 9268
.equ HUB, 9270
.equ RAISE_GEMS, 4000
.equ MARKET_CALM, 1 << 20

ROOM vend_rows, 64
ROOM vend_text, 64
ROOM vend_total, 4, 4
ROOM market, 0x40000

FN pay_plan, rbx, rbp, r12, r13
mov ebx, edi
mov rbp, rsi
mov eax, WORLD_LOCK
mov [rbp], rax
mov eax, DIAMOND_LOCK
mov [rbp + 8], rax
mov eax, BLUE_LOCK
mov [rbp + 16], rax
mov esi, WORLD_LOCK
call bag_count
mov r12d, eax
mov esi, DIAMOND_LOCK
call bag_count
mov r13d, eax
sub [rbp + 4], ebx
sub ebx, r12d
jle 3f
lea eax, [rbx + 99]
xor edx, edx
mov ecx, 100
div ecx
cmp eax, r13d
ja 1f
sub [rbp + 12], eax
imul eax, eax, 100
add [rbp + 4], eax
jmp 3f
1: imul eax, r13d, 100
sub ebx, eax
lea eax, [rbx + 9999]
xor edx, edx
mov ecx, 10000
div ecx
push rax
mov esi, BLUE_LOCK
call bag_count
pop rcx
cmp eax, ecx
jb 4f
sub [rbp + 20], ecx
imul eax, ecx, 10000
sub eax, ebx
xor edx, edx
mov ecx, 100
div ecx
sub edx, r12d
mov [rbp + 4], edx
sub eax, r13d
mov [rbp + 12], eax
3: clc
4: RET
END

FN locks_total, rbx
mov esi, WORLD_LOCK
call bag_count
mov ebx, eax
mov esi, DIAMOND_LOCK
call bag_count
imul eax, eax, 100
add ebx, eax
mov esi, BLUE_LOCK
call bag_count
imul eax, eax, 10000
add eax, ebx
RET
END

FN vend_note
mov edi, ebx
mov esi, NOTE_VEND
GO note_get
END

FN vending_page, rbp
mov edi, ebx
xor esi, esi
call tile_can
jc 5f
call vend_note
jc 4f
mov rbp, rax
mov eax, [rbp + VENDNOTE_price]
xor r8d, r8d
test eax, eax
jns 1f
neg eax
inc r8d
1: movzx ecx, word ptr [rbp + VENDNOTE_item]
mov edx, ecx
ITEM_NAME rdx
mov r9d, r8d
xor r9d, 1
SHOW dlg_vend_stock, str rdx, num [rbp+VENDNOTE_stock], num rcx, num rax, num r8, num r9
cmp dword ptr [rbp + VENDNOTE_earned], 0
je 2f
SHOW dlg_vend_earned, num [rbp+VENDNOTE_earned]
2: cmp word ptr [r14 + rbx * 8 + PLACE_tiles], VENDER
jne 3f
SHOW dlg_vend_raise
3: SHOW dlg_vend_end
RET
4: SHOW dlg_vend_empty
RET
5: GO vend_shop
END

FN vend_shop, rbp
call vend_note
jc 9f
mov rbp, rax
cmp dword ptr [rbp + VENDNOTE_stock], 0
je 9f
cmp dword ptr [rbp + VENDNOTE_price], 0
je 9f
movzx ecx, word ptr [rbp + VENDNOTE_item]
mov edx, ecx
ITEM_NAME rdx
SHOW dlg_vend_goods, str rdx, num [rbp+VENDNOTE_stock], num rcx, num rbx, num [rbp+VENDNOTE_price]
AT rsi, dlg_vend_each
mov eax, [rbp + VENDNOTE_price]
test eax, eax
jns 1f
neg eax
AT rsi, dlg_vend_pack
1: SHOW , num rax
cmp word ptr [r14 + rbx * 8 + PLACE_tiles], DIGI
jne 2f
movzx eax, word ptr [rbp + VENDNOTE_item]
AT rcx, market
lea rcx, [rcx + rax * 8]
mov edi, [rcx + 4]
test edi, edi
jz 2f
mov eax, [rcx]
mov r9d, 1
cmp eax, edi
jae 3f
mov ecx, eax
lea eax, [rdi + rax - 1]
xor edx, edx
div ecx
mov r9d, eax
mov eax, 1
jmp 4f
3: xor edx, edx
div edi
4: SHOW dlg_vend_average, num rax, num r9
2: call locks_total
mov ecx, [rbp + VENDNOTE_price]
neg ecx
mov edx, 1
cmovs ecx, edx
SHOW dlg_vend_buy, num rax, num rcx
RET
9: SHOW dlg_vend_closed
RET
END

FN hub_page, rbp, r12, r13
SHOW dlg_hub
xor r13d, r13d
mov eax, ebx
xor edx, edx
div dword ptr [r14 + PLACE_wide]
push rdx
mov ebp, ebx
sub ebp, edx
mov r12d, 1
mov eax, [r14 + PLACE_wide]
add eax, ebp
call hub_line
pop rbp
mov r12d, [r14 + PLACE_wide]
mov eax, [r14 + PLACE_count]
call hub_line
test r13d, r13d
jnz 1f
SHOW dlg_hub_none
1: SHOW dlg_hub_end
RET
END

FN hub_line, rax
1: cmp ebp, [rsp]
jae 5f
cmp word ptr [r14 + rbp * 8 + PLACE_tiles], DIGI
jne 4f
mov edi, ebp
mov esi, NOTE_VEND
call note_get
jc 4f
cmp dword ptr [rax + VENDNOTE_stock], 0
je 4f
mov ecx, [rax + VENDNOTE_price]
AT rsi, vend_each
test ecx, ecx
jz 4f
jns 2f
neg ecx
AT rsi, vend_pack
2: push rax
AT rdi, vend_text
lea r8, [rdi + 63]
FILL , num rcx
pop rax
movzx ecx, word ptr [rax + VENDNOTE_item]
ITEM_NAME rcx
SHOW dlg_hub_row, num rbp, str rcx, num [rax+VENDNOTE_stock], at vend_text
inc r13d
4: add ebp, r12d
jmp 1b
5: RET
END

FN hub_sees
cmp ebp, [r14 + PLACE_count]
jae 2f
cmp word ptr [r14 + rbp * 8 + PLACE_tiles], DIGI
jne 2f
mov ecx, [r14 + PLACE_wide]
mov eax, ebx
xor edx, edx
div ecx
mov r8d, eax
mov r9d, edx
mov eax, ebp
xor edx, edx
div ecx
cmp eax, r8d
je 1f
cmp edx, r9d
je 1f
2: stc
1: RET
END

FN on_vending, rbx, rbp, r12, r13
mov ebx, edi
mov r12d, edi
movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
cmp eax, HUB
jne 2f
KEY button
jc 1f
cmp byte ptr [rax], 'v'
jne 1f
lea rsi, [rax + 1]
call number_read
jc 9f
mov ebp, eax
call hub_sees
jc 9f
call tile_page
mov ebx, ebp
call vend_shop
GO page_send
1: KEYNUM vend
jc 9f
mov ebp, eax
call hub_sees
jc 9f
mov ebx, ebp
jmp 3f
2: ITEM_AT rax
cmp byte ptr [rax + ITEM_kind], IS_VENDING
jne 9f
xor esi, esi
call tile_can
jc 3f
mov edi, ebx
GO vend_owner
3: KEYNUM count
jc 9f
mov r13d, eax
lea ecx, [rax - 1]
cmp ecx, STACK_MAX
jae 9f
call vend_note
jc 4f
mov rbp, rax
KEYNUM item
jc 9f
cmp ax, [rbp + VENDNOTE_item]
jne 4f
KEYNUM price
jc 9f
cmp eax, [rbp + VENDNOTE_price]
je 5f
4: BUBBLE vend_changed
9: RET
5: mov ecx, [rbp + VENDNOTE_stock]
cmp ecx, r13d
jae 6f
BUBBLE vend_stock, num rcx
RET
6: mov ecx, eax
imul eax, r13d
neg ecx
js 7f
jz 9b
mov eax, r13d
xor edx, edx
div ecx
test edx, edx
jz 7f
BUBBLE vend_packs, num rcx
RET
7: mov [rip + vend_total], eax
KEYNUM agree
jc 8f
cmp eax, [rip + vend_total]
jne 8f
mov edi, eax
AT rsi, vend_rows
call pay_plan
jnc 1f
BUBBLE vend_poor, num [rip+vend_total]
RET
1: AT rsi, vend_rows
movzx eax, word ptr [rbp + VENDNOTE_item]
mov [rsi + 24], eax
mov [rsi + 28], r13d
mov edx, 4
call bag_plan
jnc 2f
BUBBLE vend_no_room
RET
2: call bag_take
AT rsi, vend_rows
mov edx, 4
call changes_tell
mov eax, [rip + vend_total]
add [rbp + VENDNOTE_earned], eax
sub [rbp + VENDNOTE_stock], r13d
TOUCH r14
movzx ecx, word ptr [rbp + VENDNOTE_item]
AT rdx, market
lea rdx, [rdx + rcx * 8]
add [rdx], eax
add [rdx + 4], r13d
test dword ptr [rdx + 4], MARKET_CALM
jz 3f
shr dword ptr [rdx], 1
shr dword ptr [rdx + 4], 1
3: push rax
push rcx
mov edi, ecx
mov esi, r13d
AT rdx, haul_bought
mov ecx, eax
call haul
pop rcx
pop rax
ITEM_NAME rcx
TELL_WORLD vend_sold, str [r15+PLAYER_name], num r13, str rcx, num rax
mov edi, ebx
call tile_send
GO keep_now
8: mov ebx, r12d
call tile_page
mov ecx, [rip + vend_total]
movzx edx, word ptr [rbp + VENDNOTE_item]
mov eax, edx
ITEM_NAME rax
movzx r8d, word ptr [rbp + NOTE_tile]
SHOW dlg_vend_sure, num r13, str rax, num rcx, num r8, num rdx, num [rbp+VENDNOTE_price]
GO page_send
END

FN vend_owner, rbx, rbp, r12, r13
mov ebx, edi
call vend_note
mov ecx, 0
cmovc rax, rcx
mov rbp, rax
KEYNUM stock
jc 2f
test rbp, rbp
jnz 1f
mov r12d, eax
cmp eax, [rip + item_count]
jae 9f
mov edi, eax
AT rax, item_tradable
AT rdx, item_cannot_leave
call item_allowed
jc 9f
cmp word ptr [r14 + PLACE_head + WORLDHEAD_lock_tile], 0
jne 3f
BUBBLE vend_world_only
RET
1: BUBBLE vend_only_one
9: RET
3: mov esi, r12d
call bag_count
jc 9b
mov edi, ebx
mov esi, NOTE_VEND
mov edx, VENDNOTE_SIZE - NOTE_SIZE
call note_put
jc 9b
lea rbp, [rax - NOTE_SIZE]
movd xmm0, r12d
movdqu [rax], xmm0
jmp vend_fill
2: test rbp, rbp
jz 9b
KEY button
jc 4f
mov al, [rax]
cmp al, 'f'
je vend_fill
cmp al, 'p'
je vend_pull
cmp al, 'e'
je vend_collect
cmp al, 'r'
je vend_raise
4: CLAMP price, 0, PRICE_TOP
jc 9b
mov r12d, eax
xor r13d, r13d
CHECK pack, 1
CHECK each, 2
lea eax, [r13 - 1]
cmp eax, 2
jb 1f
mov eax, [rbp + VENDNOTE_price]
shr eax, 31
1: xor eax, 1
mov r13d, eax
neg r13d
xor r12d, r13d
sub r12d, r13d
mov [rbp + VENDNOTE_price], r12d
TOUCH r14
mov edi, ebx
GO tile_send
vend_fill:
movzx r12d, word ptr [rbp + VENDNOTE_item]
mov esi, r12d
call bag_count
mov r13d, VEND_MOST
sub r13d, [rbp + VENDNOTE_stock]
cmp r13d, eax
cmova r13d, eax
test r13d, r13d
jz 5f
mov edi, r12d
mov esi, r13d
neg esi
call bag_change
jc 5f
add [rbp + VENDNOTE_stock], r13d
jmp vend_done
5: BUBBLE vend_full
RET
vend_pull:
movzx r12d, word ptr [rbp + VENDNOTE_item]
mov esi, r12d
call bag_count
mov r13d, STACK_MAX
sub r13d, eax
cmp r13d, [rbp + VENDNOTE_stock]
cmova r13d, [rbp + VENDNOTE_stock]
test r13d, r13d
jz 6f
mov edi, r12d
mov esi, r13d
call bag_change
jc 7f
sub [rbp + VENDNOTE_stock], r13d
6: mov eax, [rbp + VENDNOTE_stock]
or eax, [rbp + VENDNOTE_earned]
jnz vend_done
mov rdi, rbp
call note_cut
vend_done:
TOUCH r14
mov edi, ebx
call tile_send
call keep_now
mov edi, ebx
GO tile_wrench
7: BUBBLE vend_no_room
RET
vend_collect:
mov r12d, [rbp + VENDNOTE_earned]
test r12d, r12d
jz 6b
call my_purse
mov rsi, r12
neg rsi
AT rdx, vend_rows
call vault_plan
jnz 1f
AT rsi, vend_rows
mov edx, 3
call bag_plan
jc 1f
call bag_take
AT rsi, vend_rows
mov edx, 3
call changes_tell
BUBBLE vend_collected, num r12
jmp 2f
1: AT rsi, vend_rows
mov dword ptr [rsi], CHANGE_VAULT
mov [rsi + 4], r12d
mov edx, 1
call bag_plan
jc 7b
call bag_take
BUBBLE vend_banked, num r12
2: and dword ptr [rbp + VENDNOTE_earned], 0
jmp 6b
vend_raise:
cmp word ptr [r14 + rbx * 8 + PLACE_tiles], VENDER
jne vend_done
mov edi, GEM_ITEM
mov esi, -RAISE_GEMS
call bag_change
jc 3f
mov word ptr [r14 + rbx * 8 + PLACE_tiles], DIGI
jmp vend_done
3: BUBBLE vend_poor_gems, num RAISE_GEMS
RET
END
