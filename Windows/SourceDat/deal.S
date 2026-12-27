#include "core.inc"
#include "button.inc"

.equ BID_STEP_LAST, 60
.equ HOUR, 3600
.equ PRICE_TOP, 1000000
.equ DEED_COOL, 60 * 86400
.equ BIRTH, 1280
.equ MOVE_PAPER, 2580

CONST
key_word: .asciz "worldkey"

ROOM deal_rows, 64
ROOM deal_name, 32

FN owe, rbx, rbp, r12, r13
mov ebx, edi
mov ebp, esi
mov r12d, edx
test edx, edx
jz 9f
call account_near
jc 3f
mov r13, rax
AT rsi, deal_rows
mov [rsi], ebp
mov [rsi + 4], r12d
mov edx, 1
lea rdi, [r13 + ACCOUNT_purse]
AT rcx, purse_first
call purse_try
jc 3f
lea rdi, [r13 + ACCOUNT_purse]
AT rsi, purse_first
call purse_take
TOUCH r13
EACH qword ptr [r13 + KEEP_present]
cmp ebp, CHANGE_VAULT
je 1f
mov edi, ebp
mov esi, r12d
call bag_tell
mov ecx, ebp
ITEM_NAME rcx
TELL owe_item, num r12, str rcx
jmp 2f
1: TELL owe_bank, num r12
2: ENDEACH
9: RET
3: cmp ebp, CHANGE_VAULT
jne 4f
mov eax, r12d
xor edx, edx
mov ecx, 100
div ecx
mov r13d, eax
mov esi, WORLD_LOCK
call owe_note
mov eax, r13d
xor edx, edx
mov ecx, 100
div ecx
mov r13d, eax
mov esi, DIAMOND_LOCK
call owe_note
mov edx, r13d
mov esi, BLUE_LOCK
call owe_note
RET
4: mov esi, ebp
mov edx, r12d
call owe_note
RET
END

FN owe_note, rbp, r12
mov ebp, esi
mov r12d, edx
test edx, edx
jz 1f
xor edi, edi
mov esi, NOTE_OWED
mov edx, OWEDNOTE_SIZE - NOTE_SIZE
call note_add
jc 1f
mov [rax], bp
mov [rax + 2], r12w
mov [rax + 4], ebx
TOUCH r14
1: RET
END

FN bid_note
mov edi, ebx
mov esi, NOTE_BID
GO note_get
END

FN my_id
mov rax, [r15 + PLAYER_account]
mov eax, [rax + ACCOUNT_id]
RET
END

FN bid_page, rbp
call bid_note
jc 3f
mov rbp, rax
movzx ecx, word ptr [rbp + BIDNOTE_item]
mov edx, ecx
ITEM_NAME rdx
mov eax, [rbp + BIDNOTE_until]
sub eax, [rip + now_s]
add eax, 59
mov r8d, ecx
xor r9d, r9d
push rdx
xor edx, edx
mov ecx, 60
div ecx
pop rdx
movzx r9d, word ptr [rbp + BIDNOTE_count]
SHOW dlg_bid, str rdx, num r9, num r8, num [rbp+BIDNOTE_price], num rax
cmp dword ptr [rbp + BIDNOTE_bidder], 0
je 1f
lea rax, [rbp + BIDNOTE_name]
SHOW dlg_bid_top, str rax
1: call my_id
cmp eax, [rbp + BIDNOTE_seller]
je 2f
SHOW dlg_bid_more
2: SHOW dlg_bid_end
RET
3: mov edi, ebx
xor esi, esi
call tile_can
jc 2b
SHOW dlg_bid_new
RET
END

FN on_bid, rbx, rbp, r12, r13
mov ebx, edi
movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
ITEM_AT rax
test word ptr [rax + ITEM_mods], JAM_BID
jz 9f
call bid_note
mov rbp, rax
jc 2f
KEY button
jc 9f
cmp byte ptr [rax], 'b'
jne 9f
lea rsi, [rax + 1]
call number_read
jc 9f
mov r12d, eax
cmp eax, 1
je 1f
cmp eax, 10
je 1f
cmp eax, 100
jne 9f
1: call my_id
cmp eax, [rbp + BIDNOTE_seller]
je 9f
KEYNUM price
jc 9f
cmp eax, [rbp + BIDNOTE_price]
je 3f
BUBBLE vend_changed
9: RET
3: add r12d, eax
cmp dword ptr [rbp + BIDNOTE_bidder], 1
sbb r12d, 0
cmp r12d, PRICE_TOP * 2
ja 9b
mov eax, [rbp + BIDNOTE_until]
cmp [rip + now_s], eax
jae 9b
mov edi, r12d
call locks_pay
jnc 4f
BUBBLE vend_poor, num r12
RET
4: mov edi, [rbp + BIDNOTE_bidder]
mov edx, [rbp + BIDNOTE_price]
call my_id
mov [rbp + BIDNOTE_bidder], eax
mov [rbp + BIDNOTE_price], r12d
mov eax, [rip + now_s]
add eax, BID_STEP_LAST
cmp [rbp + BIDNOTE_until], eax
cmova eax, [rbp + BIDNOTE_until]
mov [rbp + BIDNOTE_until], eax
push rdi
lea rdi, [rbp + BIDNOTE_name]
mov rsi, [r15 + PLAYER_account]
movzx ecx, byte ptr [rsi + ACCOUNT_name_size]
add rsi, ACCOUNT_name
mov eax, 31
cmp ecx, eax
cmova ecx, eax
rep movsb
mov [rdi], cl
pop rdi
TOUCH r14
movzx ecx, word ptr [rbp + BIDNOTE_item]
push rdi
push rdx
ITEM_NAME rcx
TELL_WORLD bid_told, str [r15+PLAYER_name], num r12, str rcx
pop rdx
pop rdi
test edi, edi
jz 5f
mov esi, CHANGE_VAULT
call owe
5: call keep_now
mov edi, ebx
GO tile_wrench
2: mov edi, ebx
xor esi, esi
call tile_can
jc 9b
KEYNUM put
jc 6f
cmp eax, [rip + item_count]
jae 9b
mov r12d, eax
mov edi, eax
AT rax, item_tradable
AT rdx, item_cannot_leave
call item_allowed
jc 9b
mov esi, r12d
call bag_count
jc 9b
mov r13d, eax
call tile_page
mov eax, r12d
ITEM_NAME rax
SHOW dlg_bid_set, str rax, num r12, num r13
GO page_send
6: KEY button
jc 9b
cmp byte ptr [rax], 'h'
jne 9b
lea rsi, [rax + 1]
call number_read
jc 9b
cmp eax, 1
je 7f
cmp eax, 3
je 7f
cmp eax, 12
jne 9b
7: imul ebp, eax, HOUR
KEYNUM item
jc 9b
cmp eax, [rip + item_count]
jae 9b
mov r12d, eax
mov edi, eax
call item_tradable
jc 9b
KEYNUM count
jc 9b
lea ecx, [rax - 1]
cmp ecx, STACK_MAX
jae 9b
mov r13d, eax
CLAMP price, 1, PRICE_TOP
jc 9b
push rax
mov edi, r12d
mov esi, r13d
neg esi
call bag_change
pop rax
jc 9b
push rax
mov edi, ebx
mov esi, NOTE_BID
mov edx, BIDNOTE_SIZE - NOTE_SIZE
call note_put
pop rcx
jc 8f
mov [rax + BIDNOTE_item - NOTE_SIZE], r12w
mov [rax + BIDNOTE_count - NOTE_SIZE], r13w
mov [rax + BIDNOTE_price - NOTE_SIZE], ecx
add ebp, [rip + now_s]
mov [rax + BIDNOTE_until - NOTE_SIZE], ebp
xor ecx, ecx
mov [rax + BIDNOTE_bidder - NOTE_SIZE], ecx
mov [rax + BIDNOTE_name - NOTE_SIZE], ecx
mov rcx, rax
call my_id
mov [rcx + BIDNOTE_seller - NOTE_SIZE], eax
TOUCH r14
call keep_now
mov ecx, r12d
ITEM_NAME rcx
TELL_WORLD bid_opened, str [r15+PLAYER_name], num r13, str rcx
RET
8: mov edi, r12d
mov esi, r13d
GO bag_change
END

FN locks_pay, rbx
mov ebx, edi
call my_purse
mov eax, ebx
AT rsi, deal_rows
mov dword ptr [rsi], CHANGE_VAULT
neg eax
mov [rsi + 4], eax
mov edx, 1
cmp [rdi + PURSE_vault], rbx
jae 1f
mov edi, ebx
call pay_plan
jc 2f
AT rsi, deal_rows
mov edx, 3
1: push rdx
push rdx
call bag_plan
pop rdx
pop rdx
jc 2f
push rdx
push rdx
call bag_take
pop rdx
pop rdx
AT rsi, deal_rows
call changes_tell
clc
2: RET
END

FN bids_end, rbx, rbp, r12, r13
1: mov rbp, [r14 + PLACE_notes + BUF_data]
mov rdx, [r14 + PLACE_notes + BUF_used]
add rdx, rbp
2: cmp rbp, rdx
jae 9f
cmp byte ptr [rbp + NOTE_kind], NOTE_BID
jne 3f
mov eax, [rbp + BIDNOTE_until]
cmp [rip + now_s], eax
jae 4f
3: movzx eax, word ptr [rbp + NOTE_size]
add rbp, rax
jmp 2b
4: movzx ebx, word ptr [rbp + NOTE_tile]
movdqu xmm0, [rbp]
movdqu xmm1, [rbp + 16]
AT rax, deal_rows + 32
movdqu [rax], xmm0
movdqu [rax + 16], xmm1
movzx r12d, word ptr [rbp + BIDNOTE_item]
mov eax, r12d
ITEM_NAME rax
lea rcx, [rbp + BIDNOTE_name]
mov edx, [rbp + BIDNOTE_price]
cmp dword ptr [rbp + BIDNOTE_bidder], 0
jne 5f
TELL_WORLD bid_unsold, str rax
jmp 6f
5: TELL_WORLD bid_sold, str rcx, str rax, num rdx
6: mov rdi, rbp
call note_cut
lea rbp, [r14 + rbx * 8 + PLACE_tiles]
movzx r13d, word ptr [rbp]
ITEM_AT r13
call tile_gone
call jams_count
AT rbp, deal_rows + 32
mov edi, [rbp + BIDNOTE_bidder]
test edi, edi
jz 7f
mov edi, [rbp + BIDNOTE_seller]
mov esi, CHANGE_VAULT
mov edx, [rbp + BIDNOTE_price]
call owe
mov edi, [rbp + BIDNOTE_bidder]
jmp 8f
7: mov edi, [rbp + BIDNOTE_seller]
8: mov esi, r12d
movzx edx, word ptr [rbp + BIDNOTE_count]
call owe
call keep_now
jmp 1b
9: RET
END

FN key_give
call my_id
cmp eax, [r14 + PLACE_owner]
jne 1f
mov esi, WORLD_KEY
call bag_count
jnc 1f
mov edi, WORLD_KEY
mov esi, 1
call bag_change
jc 2f
BUBBLE key_given
1: RET
2: BUBBLE vend_no_room
RET
END

FN key_drop
mov esi, WORLD_KEY
call bag_count
jc 1f
mov edi, WORLD_KEY
mov esi, eax
neg esi
call bag_change
1: RET
END

FN key_offered
mov edi, WORLD_KEY
call offer_slot
jc 1f
cmp dword ptr [rax + 4], 1
jb 1f
call my_id
cmp eax, [r14 + PLACE_owner]
je 1f
stc
1: RET
END

FN key_hand, rbx, r15
mov rbx, [r15 + PLAYER_trade]
call key_offered
mov rax, r15
mov r15, rbx
jnc 1f
mov rbx, rax
call key_offered
mov r15, rbx
jc 2f
1: call world_hand
2: RET
END

FN world_hand, rbx
call key_drop
mov edi, [r14 + PLACE_owner]
call account_near
jc 1f
mov rdi, rax
call land_drop
1: movzx ebx, word ptr [r14 + PLACE_head + WORLDHEAD_lock_tile]
call my_id
mov esi, eax
mov edi, ebx
call note_person
jc 2f
mov rdi, rax
call note_cut
2: mov edi, ebx
mov esi, NOTE_LOCK
call note_get
jc 3f
mov rdi, rax
call note_cut
3: mov edi, ebx
mov esi, NOTE_LOCK
mov edx, LOCKNOTE_SIZE - NOTE_SIZE
call note_mine
call my_id
mov [r14 + PLACE_owner], eax
mov rax, [rip + now_s]
mov [r14 + PLACE_owned_at], rax
call land_add
TOUCH r14
mov edi, ebx
call tile_send
EACH qword ptr [r14 + LIVE_present]
call name_send
ENDEACH
lea rax, [r14 + PLACE_name]
TELL_WORLD key_passed, str [r15+PLAYER_name], str rax
GO keep_now
END

FN notes_move, rbx, rbp, r12
mov ebx, edi
mov ebp, esi
sub rsp, NOTE_LARGE
1: mov edi, ebx
call note_seek
cmp rax, rdx
jae 2f
cmp [rax + NOTE_tile], bx
jne 2f
movzx r12d, word ptr [rax + NOTE_size]
mov rsi, rax
mov rdi, rsp
mov ecx, NOTE_LARGE
cmp ecx, r12d
cmova ecx, r12d
rep movsb
mov rdi, rax
call note_cut
cmp r12d, NOTE_LARGE
ja 1b
movzx esi, byte ptr [rsp + NOTE_kind]
mov edi, ebp
lea edx, [r12 - NOTE_SIZE]
call note_add
jc 1b
mov rdi, rax
lea rsi, [rsp + NOTE_SIZE]
lea ecx, [r12 - NOTE_SIZE]
rep movsb
jmp 1b
2: add rsp, NOTE_LARGE
RET
END

FN lock_mine
call my_id
cmp eax, [r14 + PLACE_owner]
stc
jne 1f
cmp word ptr [r14 + PLACE_head + WORLDHEAD_lock_tile], 1
1: RET
END

FN use_lock_mover, r12
call lock_mine
jc 7f
mov ax, [rbp]
or ax, [rbp + TILE_lock]
jnz 8f
test ebx, ebx
jz 8f
movzx r12d, word ptr [r14 + PLACE_head + WORLDHEAD_lock_tile]
mov edi, r12d
call offers_drop
mov edi, r12d
mov esi, ebx
call notes_move
lea rcx, [r14 + r12 * 8 + PLACE_tiles]
xor eax, eax
xchg ax, [rcx]
mov [rbp], ax
mov ax, [rcx + TILE_flags]
and word ptr [rcx + TILE_flags], TILE_STAYS
and eax, TILE_PUBLIC
or [rbp + TILE_flags], ax
mov [r14 + PLACE_head + WORLDHEAD_lock_tile], bx
xor eax, eax
mov [r14 + r12 * 4 + LIVE_hits], eax
mov [r14 + rbx * 4 + LIVE_hits], eax
TOUCH r14
mov edi, r12d
call tile_send
call keep_now
clc
RET
7: GO trust_refuse
8: stc
RET
END

FN use_birth
call page_begin
SHOW dlg_birth
call page_send
stc
RET
END

FN on_birth, rbx
mov rbx, [r15 + PLAYER_account]
mov eax, [rip + now_s]
sub eax, [rbx + STAT_renamed]
mov ecx, DEED_COOL
sub ecx, eax
jbe 1f
lea eax, [rcx + 86399]
xor edx, edx
mov ecx, 86400
div ecx
BUBBLE birth_wait, num rax
9: RET
1: KEY name
jc 9b
mov rdi, rax
push rax
push rax
mov edi, BIRTH
or esi, -1
call bag_change
pop rdi
pop rax
jc 9b
call my_id
mov esi, eax
or edx, -1
AT rcx, birth_named
call name_ask
jc 2f
mov eax, [rip + now_s]
mov [rbx + STAT_renamed], eax
TOUCH rbx
RET
2: SAY me, console, str rsi, big 0
GO birth_back
END

FN birth_back
mov rax, [r15 + PLAYER_account]
and dword ptr [rax + STAT_renamed], 0
mov edi, BIRTH
mov esi, 1
GO bag_give
END

FN birth_named
cmp dword ptr [rdi + JOB_status], 0
je 1f
test r15, r15
jz 1f
push rdi
push rdi
call birth_back
pop rdi
pop rax
1: GO deed_named
END

FN use_address
call lock_mine
jc 1f
call page_begin
SHOW dlg_address
call page_send
stc
RET
1: GO trust_refuse
END

FN on_address
call lock_mine
jc 9f
KEY name
jc 9f
mov rsi, rax
lea rdi, [r15 + PLAYER_goal]
call world_name
jc 1f
mov byte ptr [r15 + PLAYER_goal + WORLD_NAME + 1], 0
mov dword ptr [r15 + PLAYER_blast], MOVE_PAPER
lea rsi, [r15 + PLAYER_goal]
GO place_want
1: TELL world_name_invalid
9: RET
END

FN worlds_swap, rbx, rbp
test r14, r14
jz 9f
test rbx, rbx
jz 8f
cmp rbx, r14
je 8f
test esi, esi
jnz 8f
mov rax, [rip + now_s]
cmp [rbx + PLACE_head + WORLDHEAD_nuked_until], rax
jg 8f
call lock_mine
jc 8f
push r14
mov r14, rbx
call lock_mine
pop r14
jc 8f
mov edi, MOVE_PAPER
or esi, -1
call bag_change
jc 9f
lea rsi, [r14 + PLACE_owned_at]
lea rdi, [rbx + PLACE_owned_at]
mov ecx, (PLACE_SIZE - PLACE_owned_at) / 8
1: mov rax, [rsi]
mov rdx, [rdi]
mov [rdi], rax
mov [rsi], rdx
add rsi, 8
add rdi, 8
dec ecx
jnz 1b
TOUCH rbx
TOUCH r14
mov rbp, [r14 + LIVE_present]
or rbp, [rbx + LIVE_present]
push r14
call address_fresh
mov r14, rbx
call address_fresh
pop r14
EACH rbp
mov rdi, r14
call world_enter
ENDEACH
TELL address_done
GO keep_now
8: TELL address_bad
9: RET
END

FN address_fresh
lea rdi, [r14 + LIVE_hits]
mov ecx, [r14 + PLACE_count]
xor eax, eax
rep stosd
GO jams_count
END
