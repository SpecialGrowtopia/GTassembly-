#include "core.inc"
#include "button.inc"

.equ IS_MAILBOX, 0x21
.equ IS_BOARD, 0x22
.equ IS_DONATION, 0x2F
.equ LETTER, 100
.equ LETTERS, 20
.equ CLOSED, 1
.equ NAMELESS, 2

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

FN mail_page, rbp, r12, r13
call mail_kind
cmp r13d, IS_MAILBOX
jne 1f
test r12d, r12d
jnz 1f
call letters
SHOW dlg_mail_count, num rax
jmp 6f
1: xor ebp, ebp
2: mov eax, ebp
call letter_at
jc 5f
push rax
movzx ecx, word ptr [rax + LETTERNOTE_length]
AT rdi, letter_text
lea rsi, [rax + LETTERNOTE_text]
rep movsb
mov [rdi], cl
movzx ecx, word ptr [rax + LETTERNOTE_length]
add ecx, LETTERNOTE_SIZE
AT rdi, letter_name
call note_name
mov rdi, rax
test r12d, r12d
jnz 3f
AT rcx, mail_someone
test byte ptr [r14 + rbx * 2 + PLACE_values], NAMELESS
cmovnz rdi, rcx
3: mov rax, [rsp]
push rdi
mov eax, [rax + LETTERNOTE_at]
call ago
pop rdi
SHOW dlg_mail_row, str rdi, at letter_text, num rax, str rcx
pop rax
movzx ecx, word ptr [rax + LETTERNOTE_item]
movzx edx, word ptr [rax + LETTERNOTE_count]
test ecx, ecx
jz 4f
mov eax, ecx
ITEM_NAME rax
SHOW dlg_gift_row, num rdx, str rax, num rcx
4: test r12d, r12d
jz 7f
SHOW dlg_mail_cut, num rbp
7: inc ebp
jmp 2b
5: test ebp, ebp
jnz 6f
SHOW dlg_mail_none
6: test r12d, r12d
jz 9f
cmp r13d, IS_DONATION
je 10f
SHOW dlg_mail_clear
cmp r13d, IS_BOARD
jne 11f
AT rax, mail_close
AT rcx, mail_open
test byte ptr [r14 + rbx * 2 + PLACE_values], CLOSED
cmovnz rax, rcx
AT rdx, mail_hide
AT rcx, mail_show
test byte ptr [r14 + rbx * 2 + PLACE_values], NAMELESS
cmovnz rdx, rcx
SHOW dlg_board_set, str rax, str rdx
jmp 11f
9: cmp r13d, IS_DONATION
je 10f
cmp r13d, IS_BOARD
jne 11f
test byte ptr [r14 + rbx * 2 + PLACE_values], CLOSED
jnz 12f
11: SHOW dlg_mail_write
12: SHOW dlg_mail_end
RET
10: SHOW dlg_gift_put
RET
END

FN on_mail, rbx, rbp, r12, r13
mov ebx, edi
call mail_kind
KEY button
jc 5f
test r12d, r12d
jz 9f
movzx ecx, byte ptr [rax]
cmp ecx, 'p'
je 3f
cmp ecx, 'h'
je 4f
cmp ecx, 'z'
je 2f
lea rsi, [rax + 1]
call number_read
jc 9f
call letter_at
jc 9f
mov rbp, rax
movzx edi, word ptr [rbp + LETTERNOTE_item]
movzx esi, word ptr [rbp + LETTERNOTE_count]
test edi, edi
jz 1f
call bag_change
jc 7f
1: mov rdi, rbp
call note_cut
jmp 8f
2: cmp r13d, IS_DONATION
je 9f
mov edi, ebx
call note_clear
jmp 8f
3: xor byte ptr [r14 + rbx * 2 + PLACE_values], CLOSED
jmp 8f
4: xor byte ptr [r14 + rbx * 2 + PLACE_values], NAMELESS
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
cmp word ptr [rax + ITEM_rarity], 2
jb 10f
KEYNUM count
jc 9f
lea ecx, [rax - 1]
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
15: pop rax
BUBBLE mail_sent
TOUCH r14
GO keep_now
7: BUBBLE goods_full
9: RET
10: BUBBLE box_refused
RET
14: BUBBLE mail_full
RET
END

FN mail_hit
call letters
BUBBLE mail_many, num rax
xor eax, eax
RET
END
