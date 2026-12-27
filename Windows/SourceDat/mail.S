#include "core.inc"
#include "button.inc"

.equ IS_MAILBOX, 0x21
.equ IS_BOARD, 0x22
.equ IS_DONATION, 0x2F
.equ LETTER, 100
.equ LETTERS, 20
.equ CLOSED, 1
.equ NAMELESS, 2
.equ ICONLESS, 4
.equ GIFTS_EACH, 3
.equ RARITY_LEAST, 2

ROOM letter_text, LETTER+4
ROOM letter_name, 36

FN ago
mov ecx, [rip + now_s]
xor edx, edx
sub ecx, eax
cmovs ecx, edx
mov eax, ecx
xor edx, edx
mov r8d, 60
div r8d
AT rcx, ago_minutes
cmp eax, r8d
jb 1f
xor edx, edx
div r8d
AT rcx, ago_hours
cmp eax, 24
jb 1f
xor edx, edx
mov r8d, 24
div r8d
AT rcx, ago_days
1: RET
END

FN letter_next
1: movzx ecx, word ptr [rax + NOTE_size]
add rax, rcx
letter_here:
cmp rax, rdx
jae 2f
cmp [rax + NOTE_tile], bx
jne 2f
cmp byte ptr [rax + NOTE_kind], NOTE_LETTER
jne 1b
clc
RET
2: stc
RET
END

FN letters
mov edi, ebx
call note_seek
xor r8d, r8d
call letter_here
jc 2f
1: inc r8d
call letter_next
jnc 1b
2: mov eax, r8d
RET
END

FN letter_at
mov r8d, eax
mov edi, ebx
call note_seek
call letter_here
1: jc 2f
sub r8d, 1
jb 3f
call letter_next
jmp 1b
3: clc
2: RET
END

FN mail_kind
movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
ITEM_AT rax
movzx r13d, byte ptr [rax + ITEM_kind]
mov edi, ebx
xor esi, esi
call tile_can
sbb r12d, r12d
inc r12d
RET
END

FN letter_load, rbx
mov rbx, rax
movzx ecx, word ptr [rbx + LETTERNOTE_length]
AT rdi, letter_text
lea rsi, [rbx + LETTERNOTE_text]
rep movsb
mov [rdi], cl
movzx ecx, word ptr [rbx + LETTERNOTE_length]
add ecx, LETTERNOTE_SIZE
mov rax, rbx
AT rdi, letter_name
call note_name
mov eax, [rbx + LETTERNOTE_at]
GO ago
END

FN mail_page, rbp, r12, r13
call mail_kind
cmp r13d, IS_DONATION
jne 1f
call gift_page
RET
1: xor ebp, ebp
cmp r13d, IS_BOARD
je 2f
test r12d, r12d
jnz 2f
call letters
mov ebp, eax
test eax, eax
jz 4f
SHOW dlg_mail_count, num rax
jmp 5f
2: mov eax, ebp
call letter_at
jc 4f
call letter_load
AT rdi, letter_name
AT rsi, dlg_mail_row_cut
test r12d, r12d
jnz 3f
AT rsi, dlg_mail_row
movzx r8d, word ptr [r14 + rbx * 2 + PLACE_values]
AT r9, mail_someone
test r8d, NAMELESS
cmovnz rdi, r9
AT r9, dlg_mail_row_bare
test r8d, ICONLESS
cmovnz rsi, r9
3: SHOW , str rdi, num rax, str rcx, at letter_text, num rbp
inc ebp
jmp 2b
4: test ebp, ebp
jnz 5f
AT rax, mail_box
AT rcx, mail_board
cmp r13d, IS_BOARD
cmove rax, rcx
SHOW dlg_mail_none, str rax
5: AT rax, mail_ask
AT rcx, mail_send
cmp r13d, IS_BOARD
jne 6f
AT rax, board_ask
AT rcx, board_add
test r12d, r12d
jnz 6f
test byte ptr [r14 + rbx * 2 + PLACE_values], CLOSED
jnz 7f
6: SHOW dlg_mail_write, str rax, str rcx
test r12d, r12d
jz 7f
test ebp, ebp
jz 8f
AT rax, mail_clear
AT rcx, board_clear
cmp r13d, IS_BOARD
cmove rax, rcx
SHOW dlg_mail_clear, str rax
8: cmp r13d, IS_BOARD
jne 7f
movzx edx, word ptr [r14 + rbx * 2 + PLACE_values]
mov eax, edx
not eax
and eax, CLOSED
mov ecx, edx
shr ecx, 1
and ecx, 1
shr edx, 2
and edx, 1
SHOW dlg_board_set, num rax, num rcx, num rdx
RET
7: SHOW dlg_mail_end
RET
END

FN gift_page, rbp, r13
call letters
mov ebp, eax
AT rcx, mail_present
test eax, eax
jnz 1f
SHOW dlg_mail_none, str rcx
jmp 5f
1: test r12d, r12d
jnz 2f
SHOW dlg_gift_seen, num rax
jmp 5f
2: xor ebp, ebp
3: mov eax, ebp
call letter_at
jc 4f
mov r13, rax
call letter_load
movzx edx, word ptr [r13 + LETTERNOTE_item]
movzx r8d, word ptr [r13 + LETTERNOTE_count]
mov r9d, edx
ITEM_NAME r9
SHOW dlg_gift_row, num r8, str r9, at letter_name, num rdx
inc ebp
cmp word ptr [r13 + LETTERNOTE_length], 0
je 3b
SHOW dlg_gift_note, at letter_text
jmp 3b
4: SHOW dlg_gift_take
5: call gifts_mine
AT rsi, dlg_gift_pick
AT rcx, dlg_gift_enough
cmp eax, GIFTS_EACH
cmovae rsi, rcx
SHOW
RET
END

FN gifts_mine
mov edi, ebx
call note_seek
xor r8d, r8d
mov r9, [r15 + PLAYER_account]
mov r9d, [r9 + ACCOUNT_id]
call letter_here
1: jc 3f
cmp [rax + LETTERNOTE_uid], r9d
jne 2f
inc r8d
2: call letter_next
jmp 1b
3: mov eax, r8d
RET
END

FN gift_ask
call tile_page
movzx eax, bp
mov ecx, eax
ITEM_NAME rax
SHOW dlg_gift_give, str rax, num rcx
GO page_send
END

FN gifts_take, rbp
1: xor eax, eax
call letter_at
jc 9f
mov rbp, rax
movzx edi, word ptr [rbp + LETTERNOTE_item]
movzx esi, word ptr [rbp + LETTERNOTE_count]
call bag_change
jc 8f
mov rax, rbp
call letter_load
movzx eax, word ptr [rbp + LETTERNOTE_item]
movzx ecx, word ptr [rbp + LETTERNOTE_count]
ITEM_NAME rax
TELL_WORLD gift_got, str [r15+PLAYER_name], num rcx, str rax, at letter_name
mov rdi, rbp
call note_cut
jmp 1b
8: BUBBLE goods_full
RET
9: HEAR me, getpoint
RET
END

FN board_set, r13
KEYNUM checkbox_public
jc 1f
xor r13d, r13d
CHECK checkbox_public, CLOSED
xor r13d, CLOSED
CHECK checkbox_names, NAMELESS
CHECK checkbox_icons, ICONLESS
mov [r14 + rbx * 2 + PLACE_values], r13w
TOUCH r14
GO keep_now
1: RET
END

FN on_mail, rbx, rbp, r12, r13
mov ebx, edi
call mail_kind
test r12d, r12d
jz 1f
cmp r13d, IS_BOARD
jne 1f
call board_set
1: KEY button
jc 5f
movzx ecx, byte ptr [rax]
cmp ecx, 's'
je 5f
test r12d, r12d
jz 9f
cmp ecx, 'r'
je 3f
cmp ecx, 'e'
je 2f
cmp ecx, 'x'
jne 9f
lea rsi, [rax + 1]
call number_read
jc 9f
call letter_at
jc 9f
mov rbp, rax
movzx edi, word ptr [rbp + LETTERNOTE_item]
movzx esi, word ptr [rbp + LETTERNOTE_count]
test edi, edi
jz 4f
call bag_change
jc 7f
4: mov rdi, rbp
call note_cut
jmp 8f
2: cmp r13d, IS_DONATION
je 9f
mov edi, ebx
call note_clear
jmp 8f
3: cmp r13d, IS_DONATION
jne 9f
call gifts_take
8: TOUCH r14
call keep_now
mov edi, ebx
GO tile_wrench
5: xor ebp, ebp
cmp r13d, IS_DONATION
jne 6f
KEYNUM item
jc 9f
cmp eax, [rip + item_count]
jae 9f
mov ebp, eax
ITEM_AT rax
cmp word ptr [rax + ITEM_rarity], RARITY_LEAST
jb 10f
call gifts_mine
cmp eax, GIFTS_EACH
jae 16f
KEYNUM count
jnc 17f
mov edi, ebp
xor eax, eax
call box_takes
jc 9f
call gift_ask
RET
17: lea ecx, [rax - 1]
cmp ecx, STACK_MAX
jae 9f
shl eax, 16
or ebp, eax
movzx edi, bp
xor eax, eax
call box_takes
jc 9f
movzx esi, bp
call bag_count
jc 9f
mov ecx, ebp
shr ecx, 16
cmp eax, ecx
jb 9f
6: KEYTEXT text, LETTER
mov r13, rax
mov r12d, ecx
or ecx, ebp
jz 9f
test ebp, ebp
jnz 11f
movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
ITEM_AT rax
cmp byte ptr [rax + ITEM_kind], IS_BOARD
jne 11f
test byte ptr [r14 + rbx * 2 + PLACE_values], CLOSED
jz 12f
call tile_mine
jc 9f
12: call letters
cmp eax, LETTERS
jb 13f
xor eax, eax
call letter_at
mov rdi, rax
call note_cut
jmp 13f
11: call letters
cmp eax, LETTERS
jae 14f
13: mov dil, RATE_chat
call rate_take
jc 9f
mov edi, ebx
mov esi, NOTE_LETTER
lea edx, [r12 + LETTERNOTE_SIZE - NOTE_SIZE]
call note_mine
jc 9f
push rax
mov ecx, [rip + now_s]
mov [rax + LETTERNOTE_at - NOTE_SIZE], ecx
mov [rax + LETTERNOTE_item - NOTE_SIZE], ebp
mov [rax + LETTERNOTE_length - NOTE_SIZE], r12w
lea rdi, [rax + LETTERNOTE_text - NOTE_SIZE]
mov rsi, r13
mov ecx, r12d
rep movsb
movzx edi, bp
shr ebp, 16
jz 15f
mov esi, ebp
neg esi
call bag_change
jnc 15f
pop rdi
sub rdi, NOTE_SIZE
GO note_cut
15: pop rcx
TOUCH r14
movzx eax, word ptr [rcx + LETTERNOTE_item - NOTE_SIZE]
test eax, eax
jz 18f
ITEM_NAME rax
TELL_WORLD gift_given, str [r15+PLAYER_name], num rbp, str rax
GO keep_now
18: BUBBLE mail_sent
GO keep_now
7: BUBBLE goods_full
9: RET
10: BUBBLE gift_cheap, num RARITY_LEAST
RET
16: BUBBLE gift_enough, num GIFTS_EACH
RET
14: BUBBLE mail_full
RET
END

FN mail_hit, r12, r13
call mail_kind
call letters
AT rcx, mail_letters
AT rdx, mail_gifts
cmp r13d, IS_DONATION
cmove rcx, rdx
BUBBLE mail_many, num rax, str rcx
xor eax, eax
RET
END
