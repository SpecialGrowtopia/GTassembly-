#include "core.inc"

.equ AGREED, 1
.equ CONFIRMED, 3
.equ TRADE_WORDS, 6

CONST
sound_changed: .asciz "audio/tile_removed.wav"
cancel_word: .asciz "cancel"

FN trade_each, rbx
mov rbx, rdi
call rbx
mov r15, [r15 + PLAYER_trade]
call rbx
mov r15, [r15 + PLAYER_trade]
RET
END

FN trade_tell, rbx
call page_begin
xor ebx, ebx
1: mov eax, [r15 + rbx * 8 + PLAYER_offer]
mov ecx, [r15 + rbx * 8 + PLAYER_offer + 4]
test ecx, ecx
jz 2f
SHOW trade_slot, num rax, num rcx
2: inc ebx
cmp ebx, TRADE_SLOTS
jb 1b
mov eax, [r15 + PLAYER_agreed]
and eax, AGREED
SHOW trade_state, num rax, num rbp
LINE trade_offer_title, str [r15+PLAYER_name]
mov rcx, [r15 + PLAYER_trade]
mov ecx, [rcx + PLAYER_index]
mov edx, [r15 + PLAYER_index]
xor ebx, ebx
bts rbx, rcx
bts rbx, rdx
mov ecx, [r15 + PLAYER_netid]
SAY_SET rbx, trade_status, big rcx, at nothing, str rax, at page
RET
END

FN trade_greet
mov r15, [r15 + PLAYER_trade]
call name_look
mov ecx, [r15 + PLAYER_netid]
mov r15, [r15 + PLAYER_trade]
SAY me, trade_start, str rax, big rcx
RET
END

FN trade_warn
SAY me, overlay, at trade_offer_changed
RAW raw_sound, at sound_changed
RET
END

FN trade_change, rbp
mov rax, [r15 + PLAYER_trade]
and dword ptr [rax + PLAYER_agreed], 0
and dword ptr [r15 + PLAYER_agreed], 0
mov ebp, 1
AT rdi, trade_tell
call trade_each
AT rdi, trade_warn
GO trade_each
END

FN trade_ask, rbx, rbp
mov rbx, rdi
cmp rdi, r15
jne 1f
TELL trade_with_self
RET
1: xor ebp, ebp
mov rax, [r15 + PLAYER_trade]
test rax, rax
jz 3f
cmp rax, rdi
jne 2f
AT rdi, trade_tell
call trade_each
RET
2: TELL trade_you_are_busy
RET
3: cmp [rdi + PLAYER_trade], rbp
je 4f
TELL trade_they_are_busy, str [rbx+PLAYER_name]
RET
4: call ignore_check
jnc 5f
TELL trade_refused, str [rbx+PLAYER_name]
RET
5: mov edi, QUOTA_trade
call quota_check
jc 6f
mov [r15 + PLAYER_trade], rbx
mov [rbx + PLAYER_trade], r15
AT rdi, trade_greet
GO trade_each
6: RET
END

FN on_trade_start
KEYNUM netid
jc 2f
mov edi, eax
call player_here
jc 1f
mov rdi, rax
GO trade_ask
1: TELL player_not_here
2: RET
END

FN on_trade_add
cmp qword ptr [r15 + PLAYER_trade], 0
je 1f
AT rdi, dlg_offer
AT rsi, item_tradable
AT rdx, item_cannot_leave
GO item_show
1: RET
END

FN offer_slot
lea rax, [r15 + PLAYER_offer + TRADE_SLOTS * 8]
xor edx, edx
mov ecx, TRADE_SLOTS
1: sub rax, 8
cmp dword ptr [rax + 4], 0
cmove rdx, rax
je 2f
cmp [rax], edi
je 3f
2: dec ecx
jnz 1b
mov rax, rdx
cmp rax, 1
3: RET
END

FN on_trade_item, rbx, rbp
cmp qword ptr [r15 + PLAYER_trade], 0
je 9f
call item_owned
jc 9f
mov ebx, eax
mov ebp, ecx
mov edi, eax
AT rax, item_tradable
AT rdx, item_cannot_leave
call item_allowed
jc 9f
KEYNUM count
jc 9f
lea ecx, [rax - 1]
cmp ecx, ebp
jae 9f
mov ebp, eax
mov edi, ebx
call offer_slot
jc 9f
mov [rax], ebx
mov [rax + 4], ebp
GO trade_change
9: RET
END

FN on_trade_remove
KEYNUM itemID
jc 1f
mov edi, eax
call offer_slot
jc 1f
cmp dword ptr [rax + 4], 0
je 1f
and qword ptr [rax], 0
GO trade_change
1: RET
END

FN offer_check, rbx
mov ebx, TRADE_SLOTS
1: mov esi, [r15 + rbx * 8 + PLAYER_offer - 8]
cmp dword ptr [r15 + rbx * 8 + PLAYER_offer - 4], 0
je 2f
call bag_count
cmp eax, [r15 + rbx * 8 + PLAYER_offer - 4]
jb 3f
2: dec ebx
jnz 1b
3: RET
END

FN on_trade_accept, rbx, rbp
xor ebp, ebp
mov rbx, [r15 + PLAYER_trade]
test rbx, rbx
jz 9f
KEY status
jc 1f
KEYNUM status
jc 3f
test eax, eax
jz 3f
1: call offer_check
jc 4f
cmp [r15 + PLAYER_agreed], ebp
jne 2f
mov dword ptr [r15 + PLAYER_agreed], AGREED
AT rdi, trade_tell
call trade_each
cmp [rbx + PLAYER_agreed], ebp
je 9f
AT rdi, trade_page
GO trade_each
2: cmp [rbx + PLAYER_agreed], ebp
je 9f
GO trade_page
3: mov [r15 + PLAYER_agreed], ebp
and dword ptr [rbx + PLAYER_agreed], AGREED
AT rdi, trade_tell
call trade_each
9: RET
4: AT rsi, trade_item_gone
xor edx, edx
GO trade_close
END

FN trade_page, rbx
mov rbx, [r15 + PLAYER_trade]
call page_begin
SHOW dlg_trade, str [rbx+PLAYER_name]
mov rdi, r15
call offer_rows
SHOW dlg_trade_get
mov rdi, rbx
call offer_rows
SHOW dlg_trade_end
GO page_send
END

FN offer_rows, rbx, rbp, r12
lea rbx, [rdi + PLAYER_offer]
mov ebp, TRADE_SLOTS
xor r12d, r12d
1: mov ecx, [rbx]
mov eax, [rbx + 4]
or r12d, eax
test eax, eax
jz 2f
mov edx, ecx
ITEM_NAME rdx
SHOW dlg_trade_item, str rdx, num rax, num rcx
2: add rbx, 8
dec ebp
jnz 1b
test r12d, r12d
jnz 3f
SHOW dlg_trade_none
3: RET
END

FN on_trade_confirm, rbx
mov rbx, [r15 + PLAYER_trade]
test rbx, rbx
jz 9f
mov eax, [rbx + PLAYER_agreed]
test [r15 + PLAYER_agreed], eax
jz 9f
KEY button
jc 1f
mov rsi, rax
AT rdi, cancel_word
call text_same
jne 1f
GO trade_stop
1: mov dword ptr [r15 + PLAYER_agreed], CONFIRMED
cmp dword ptr [rbx + PLAYER_agreed], CONFIRMED
je 2f
TELL trade_wait_for_other, str [rbx+PLAYER_name]
9: RET
2: sub rsp, TRADE_SLOTS * 16
mov rdi, rsp
lea rsi, [r15 + PLAYER_offer]
mov ecx, TRADE_SLOTS
rep movsq
lea rsi, [rbx + PLAYER_offer]
mov ecx, TRADE_SLOTS
rep movsq
call my_purse
mov rsi, [rbx + PLAYER_account]
add rsi, ACCOUNT_purse
mov rdx, rsp
call purse_swap
lea rsp, [rsp + TRADE_SLOTS * 16]
mov edx, 0
jc 3f
call keep_now
call buzz_swap
AT rdi, trade_take
call trade_each
call key_hand
AT rsi, trade_done
xor edx, edx
GO trade_close
3: AT rsi, trade_no_room
AT rcx, trade_item_gone
cmp eax, PURSE_SHORT
cmove rsi, rcx
GO trade_close
END

FN trade_take, rbx
call bag_send
mov ebx, TRADE_SLOTS
1: cmp dword ptr [r15 + rbx * 8 + PLAYER_offer - 4], 0
je 2f
mov edi, [r15 + rbx * 8 + PLAYER_offer - 8]
call clothes_check
2: dec ebx
jnz 1b
RAW raw_sound, at sound_secret
RET
END

FN on_trade_cancel
GO trade_stop
END

FN trade_stop
cmp qword ptr [r15 + PLAYER_trade], 0
je 1f
AT rsi, trade_cancelled
mov rdx, [r15 + PLAYER_name]
GO trade_close
1: RET
END

FN trade_close, rbp, r12
mov rbp, rsi
mov r12, rdx
AT rdi, trade_shut
call trade_each
mov rdi, [r15 + PLAYER_trade]
call trade_clear
mov rdi, r15
call trade_clear
RET
END

FN trade_shut
SAY me, trade_end
mov rax, [r15 + PLAYER_trade]
mov rax, [rax + PLAYER_name]
test r12, r12
cmovnz rax, r12
mov rsi, rbp
TELL , str rax
RET
END

FN trade_clear
add rdi, PLAYER_trade
mov ecx, TRADE_WORDS
xor eax, eax
rep stosq
RET
END
