#include "core.inc"
#include "button.inc"
#include "drop.inc"
#include "tables/table.inc"

.equ PEARLS, 12250
.equ BARTENDER, 12256
.equ CLAVE, 4322
.equ CLAVE_LEAST, 20
.equ LADDER, 4222
.equ TOURNEY, 4212
.equ BOOTH, 1902
.equ BOOTH_LOCK, 3000
.equ SAVINGS, 3140
.equ GIFT_ROW, 12
.equ GIFT_DRAWS, 8
.equ BLARNEY, 1508
.equ PEBBLE, 1510
.equ GOLD_HAT, 10750
.equ GOLD_SUIT, 10752
.equ GOLD_IN, 4
.equ WOLF_TOTEM, 2994
.equ ICY_HEART, 3210
.equ ICY_PICKUP, 3212
.equ PARTY_BOX, 2306
.equ PARTY_DROPS, 5
.equ VALENTINE, 1
.equ CARD, 5664
.equ CARD_DUST, 5662
.equ CARD_EVERY, 10000
.equ INFLATER, 4830

CONST
#include "tables/fairs.inc"
.if rungs_rows - RUNGS
.error "fair.S"
.endif

FN clave_page, rbx, rbp
AT rbx, tools
mov ebp, tools_rows
1: movzx esi, word ptr [rbx]
call bag_count
jc 2f
cmp eax, CLAVE_LEAST
jb 2f
movzx eax, word ptr [rbx]
mov ecx, eax
ITEM_NAME rcx
SHOW dlg_button, num rax, str rcx
2: add rbx, 2
dec ebp
jnz 1b
SHOW dlg_clave
RET
END

FN on_clave, rbx, rbp, r12, r13
cmp word ptr [r14 + rdi * 8 + PLACE_tiles], CLAVE
jne 9f
KEYNUM button
jc 9f
mov ebp, eax
AT rbx, tools
mov r12d, tools_rows
xor r13d, r13d
mov edi, ebp
mov esi, -CLAVE_LEAST
call row_put
1: movzx edi, word ptr [rbx]
add rbx, 2
cmp edi, ebp
je 2f
mov esi, 1
call row_put
jmp 3f
2: inc r13d
3: dec r12d
jnz 1b
test r13d, r13d
jnz 4f
and dword ptr [rip + rows_used], 0
RET
4: GO rows_trade
9: RET
END

FN ladder_page
mov rax, [r15 + PLAYER_account]
mov eax, [rax + STAT_ladder]
test eax, eax
jz 1f
AT rcx, rungs
movzx edx, word ptr [rcx + rax * 4 - 4]
movzx ecx, word ptr [rcx + rax * 4 - 2]
ITEM_NAME rdx
SHOW dlg_ladder_prize, num rax, num rcx, str rdx
1: SHOW dlg_ladder
RET
END

FN on_ladder, rbx, rbp
mov ebx, edi
cmp word ptr [r14 + rbx * 8 + PLACE_tiles], LADDER
jne 9f
KEYNUM button
jc 9f
mov rbp, [r15 + PLAYER_account]
mov ecx, [rbp + STAT_ladder]
dec eax
jz 2f
dec eax
jnz 9f
test ecx, ecx
jz 9f
AT rax, rungs
movzx edi, word ptr [rax + rcx * 4 - 4]
movzx esi, word ptr [rax + rcx * 4 - 2]
call row_put
call rows_trade
jc 9f
1: and dword ptr [rbp + STAT_ladder], 0
TOUCH rbp
9: RET
2: cmp ecx, rungs_rows
jae 9b
mov edi, TOURNEY
or esi, -1
call bag_change
jc 4f
cmp dword ptr [rbp + STAT_ladder], 0
je 3f
mov edi, 3
call dice
test eax, eax
jnz 3f
BUBBLE ladder_fell
jmp 1b
3: inc dword ptr [rbp + STAT_ladder]
TOUCH rbp
call tile_page
call ladder_page
GO page_send
4: AT rsi, goods_short
BUBBLE
RET
END

FN stall_page, rbx, rbp, r12
movzx r12d, word ptr [r14 + rbx * 8 + PLACE_tiles]
AT rbx, stalls
xor ebp, ebp
1: inc ebp
cmp [rbx], r12w
jne 2f
movzx eax, word ptr [rbx + 2]
ITEM_NAME rax
movzx ecx, word ptr [rbx + 6]
ITEM_NAME rcx
movzx edx, word ptr [rbx + 8]
SHOW dlg_stall_row, num rbp, str rax, num rdx, str rcx
2: add rbx, 10
cmp ebp, stalls_rows
jb 1b
cmp r12d, BARTENDER
jne 3f
mov rax, [r15 + PLAYER_account]
mov eax, [rax + STAT_pearls]
SHOW dlg_stall_pearls, num rax
3: SHOW dlg_stall_end
RET
END

FN on_stall, rbx, rbp
mov ebx, edi
KEYNUM button
jc 9f
dec eax
cmp eax, stalls_rows
jae 9f
imul eax, eax, 10
AT rbp, stalls
add rbp, rax
movzx eax, word ptr [rbp]
cmp [r14 + rbx * 8 + PLACE_tiles], ax
jne 9f
movzx ebx, word ptr [rbp + 8]
movzx edi, word ptr [rbp + 6]
cmp edi, PEARLS
jne 1f
mov rax, [r15 + PLAYER_account]
cmp [rax + STAT_pearls], ebx
jae 2f
BUBBLE stall_pearls
9: RET
1: mov esi, ebx
neg esi
xor ebx, ebx
call row_put
2: movzx edi, word ptr [rbp + 2]
movzx esi, word ptr [rbp + 4]
call row_put
call rows_trade
jc 9b
mov rax, [r15 + PLAYER_account]
sub [rax + STAT_pearls], ebx
TOUCH rax
RET
END

FN feed_pearls, rbp
cmp r12d, PEARLS
stc
jne 9f
mov esi, r12d
call bag_count
jc 9f
mov ebp, eax
mov edi, r12d
mov esi, eax
neg esi
call bag_change
jc 8f
mov rcx, [r15 + PLAYER_account]
add [rcx + STAT_pearls], ebp
TOUCH rcx
mov eax, [rcx + STAT_pearls]
BUBBLE pearls_kept, num rax
8: clc
9: RET
END

FN gift_worth, rbp
movzx ebp, word ptr [r14 + rbx * 8 + PLACE_tiles]
mov ecx, BOOTH_LOCK
cmp edi, WORLD_LOCK
jne 1f
cmp ebp, BOOTH
je 2f
1: call item_tradable
jc 9f
mov eax, edi
ITEM_AT rax
movzx ecx, word ptr [rax + ITEM_rarity]
lea eax, [rcx - 1]
cmp eax, 998
cmc
jc 9f
2: mov eax, ecx
cmp ebp, BOOTH
clc
jne 9f
mov edi, SAVINGS
push rax
push rax
call wearing
pop rax
pop rax
cmc
jnc 9f
imul eax, eax, 10
xor edx, edx
mov ecx, 9
div ecx
clc
9: RET
END

FN offer_take, rbp, r12
movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
AT rcx, offers
mov edx, offers_rows
1: cmp [rcx], ax
jne 2f
cmp [rcx + 2], r12w
je 3f
2: add rcx, 6
dec edx
jnz 1b
stc
RET
3: mov ebp, eax
movzx esi, word ptr [rcx + 4]
neg esi
mov edi, r12d
call row_put
mov edi, ebp
call pull
call row_put
call rows_trade
clc
RET
END

FN feed_gift, rbp, r12
call offer_take
jnc 9f
cmp word ptr [rbp], 12598
stc
je 9f
mov edi, r12d
call gift_worth
jc 8f
mov ebp, eax
call tile_page
mov esi, r12d
call bag_count
mov ecx, r12d
ITEM_NAME rcx
SHOW dlg_gift, str rcx, num rbp, num rax, num r12
call page_send
clc
9: RET
8: AT rsi, gift_worthless
GO feed_no
END

FN on_gift, rbx, rbp, r12, r13
mov ebx, edi
KEYNUM item
jc 9f
mov r12d, eax
mov esi, eax
call bag_count
jc 9f
mov r13d, eax
KEYNUM count
jc 9f
lea ecx, [rax - 1]
cmp ecx, r13d
jae 9f
mov r13d, eax
movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
AT rbp, gifts
mov ecx, gifts_rows
1: cmp [rbp], ax
je 2f
add rbp, GIFT_ROW
dec ecx
jnz 1b
9: RET
2: mov edi, r12d
call gift_worth
jc 9b
mov edi, r12d
mov esi, r13d
neg esi
imul r13d, eax
call row_put
3: call gift_row
add rbp, GIFT_ROW
AT rax, offers
cmp rbp, rax
je 4f
movzx eax, word ptr [rbp]
cmp ax, [rbp - GIFT_ROW]
je 3b
4: sub rbp, GIFT_ROW
call rows_trade
jc 9b
movzx ecx, word ptr [rbp + 2]
mov rdx, [r15 + PLAYER_account]
add [rdx + rcx * 4 + STAT_given], r13d
TOUCH rdx
mov eax, [rdx + rcx * 4 + STAT_given]
BUBBLE gift_thanks, num rax
cmp word ptr [r14 + rbx * 8 + PLACE_tiles], INFLATER
je 5f
FX gift
RET
5: FX inflated
RET
END

FN gift_row, rbx, r12
movzx ecx, word ptr [rbp + 2]
mov rax, [r15 + PLAYER_account]
mov r8d, [rax + rcx * 4 + STAT_given]
movzx ecx, word ptr [rbp + 4]
imul ecx, ecx, 100
lea eax, [r8 + r13]
xor edx, edx
div ecx
mov ebx, eax
mov eax, r8d
xor edx, edx
div ecx
sub ebx, eax
jle 9f
cmp word ptr [rbp + 10], 0
je 1f
test eax, eax
jnz 9f
mov ebx, 1
1: movzx edi, word ptr [rbp + 6]
mov esi, ebx
test edi, edi
jz 2f
GO row_put
2: mov r12d, GIFT_DRAWS
3: lea eax, [rbx + r12 - 1]
xor edx, edx
div r12d
test eax, eax
jz 4f
sub ebx, eax
push rax
push rax
movzx edi, word ptr [rbp + 8]
call pull
pop rax
pop rax
imul esi, eax
call row_put
4: dec r12d
jnz 3b
9: RET
END

FN gilded
mov edi, GOLD_HAT
call wearing
jc 1f
mov edi, GOLD_SUIT
call wearing
1: RET
END

FN touch_tile, rbx, rbp, r12
movzx ebx, word ptr [r14 + rbx * 8 + PLACE_tiles]
cmp ebx, ICY_PICKUP
jne 1f
mov esi, ICY_HEART
call bag_count
jnc 8f
mov edi, ICY_HEART
mov esi, 1
call row_put
GO rows_trade
1: call today
mov r12d, eax
xor ebp, ebp
cmp ebx, WOLF_TOTEM
sete bpl
mov rax, [r15 + PLAYER_account]
cmp [rax + rbp * 4 + STAT_touched], r12d
je 8f
cmp ebx, BLARNEY
jne 2f
mov edi, PEBBLE
mov esi, 1
call row_put
call gilded
jc 2f
mov edi, GOLD_IN
call dice
test eax, eax
jnz 2f
mov edi, ebx
call pull
call row_put
2: mov edi, ebx
call pull
call row_put
call rows_trade
jc 9f
mov rax, [r15 + PLAYER_account]
mov [rax + rbp * 4 + STAT_touched], r12d
TOUCH rax
FXME luck
cmp ebx, WOLF_TOTEM
jne 9f
GO on_quit_to_exit
8: BUBBLE touch_done
9: RET
END

FN use_party, rbp
call tile_mine
jc 9f
mov ebp, PARTY_DROPS
1: mov edi, PARTY_BOX
call pull
push rdi
push rsi
call open_tile
mov edx, eax
pop rsi
pop rdi
call drop_tile
dec ebp
jnz 1b
HERALD party_box, str [r15 + PLAYER_name]
clc
9: RET
END

FN open_tile, rbp
mov ebp, 32
1: mov edi, [r14 + PLACE_count]
call dice
cmp word ptr [r14 + rax * 8 + PLACE_tiles], 0
je 2f
dec ebp
jnz 1b
mov eax, ebx
2: RET
END

FN near_tile, rbp, r12, r13
mov r13d, 8
1: mov edi, 7
call dice
lea ebp, [rax - 3]
mov edi, 3
call dice
mov r12d, eax
mov eax, ebx
xor edx, edx
div dword ptr [r14 + PLACE_wide]
add edx, ebp
sub eax, r12d
js 2f
cmp edx, [r14 + PLACE_wide]
jae 2f
imul eax, [r14 + PLACE_wide]
add eax, edx
movzx ecx, word ptr [r14 + rax * 8 + PLACE_tiles]
jrcxz 3f
2: dec r13d
jnz 1b
mov eax, ebx
3: RET
END

FN pinata_hit, rbp, r12, r13
test edx, edx
jnz 9f
mov ebp, [r14 + PLACE_drop_count]
1: dec ebp
js 9f
mov r13d, ebp
shl r13d, 4
lea r13, [r14 + r13 + PLACE_drops]
mov rsi, r13
call pile_tile
cmp eax, ebx
jne 1b
movzx r12d, word ptr [r13]
movzx eax, byte ptr [r13 + DROP_count]
push rax
push rax
mov edi, [r13 + DROP_uid]
xor esi, esi
call drop_left
mov rsi, r13
call drop_cut
call near_tile
pop rsi
pop rsi
mov edi, r12d
mov edx, eax
call drop_tile
jmp 1b
9: RET
END

FN use_card, rbx, rbp, r12
cmp dword ptr [rip + holiday], VALENTINE
jne 8f
mov rax, [rip + now_ms]
cmp rax, [r15 + PLAYER_card_at]
jb 8f
add rax, CARD_EVERY
mov [r15 + PLAYER_card_at], rax
xor ebp, ebp
xor r12d, r12d
mov rbx, r15
EACH qword ptr [rip + online]
cmp r15, rbx
je 1f
inc ebp
mov edi, ebp
call dice
test eax, eax
cmovz r12, r15
1: ENDEACH
test r12, r12
jz 8f
mov edi, CARD
call pull
mov edx, esi
mov esi, edi
mov rax, [r12 + PLAYER_account]
mov edi, [rax + ACCOUNT_id]
call owe
BUBBLE card_sent, str [r12 + PLAYER_name]
mov edi, CARD_DUST
mov esi, 1
call bag_give
clc
RET
8: BUBBLE card_not_now
stc
RET
END
