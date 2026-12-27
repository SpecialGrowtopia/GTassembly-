#include "core.inc"
#include "button.inc"

.equ BOOTH, 2208
.equ SNOWMAN, 9202
.equ SANDMAN, 13602
.equ WORN, 9
.equ SPEECH, 128
.equ BARE, 1 << 2 | 1 << 3

ROOM speech, SPEECH+4

FN dress_note
mov edi, ebx
mov esi, NOTE_DRESS
GO note_get
END

FN dress_new
mov edi, ebx
mov esi, NOTE_DRESS
mov edx, DRESSNOTE_SIZE - NOTE_SIZE
call note_add
jc 1f
pxor xmm0, xmm0
movdqu [rax], xmm0
and dword ptr [rax + 16], 0
sub rax, NOTE_SIZE
1: RET
END

FN dress_sign_read
AT rdi, speech
mov byte ptr [rdi], 0
movzx ecx, word ptr [rax + NOTE_size]
sub ecx, DRESSNOTE_SIZE
jz 1f
lea rsi, [rax + DRESSNOTE_text]
rep movsb
mov [rdi], cl
1: RET
END

FN dress_page, rbp, r12, r13
xor r13d, r13d
mov byte ptr [rip + speech], 0
call dress_note
jc 3f
mov rbp, rax
call dress_sign_read
xor r12d, r12d
1: movzx ecx, word ptr [rbp + r12 * 2 + DRESSNOTE_worn]
test ecx, ecx
jz 2f
inc r13d
mov edx, ecx
ITEM_NAME rdx
SHOW dlg_dress_row, num r12, num rcx, str rdx
2: inc r12d
cmp r12d, WORN
jb 1b
3: AT rsi, dlg_dress_none
AT rax, dlg_dress_row_end
test r13d, r13d
cmovnz rsi, rax
SHOW
mov edi, ebx
xor esi, esi
call tile_can
jc 6f
test r13d, r13d
jz 4f
SHOW dlg_dress_hint
4: cmp word ptr [r14 + rbx * 8 + PLACE_tiles], BOOTH
je 7f
SHOW dlg_dress, at speech
RET
6: cmp byte ptr [rip + speech], 0
je 7f
SHOW dlg_dress_says, at speech
7: SHOW dlg_dress_end
RET
END

FN booth_mine
mov rax, [r15 + PLAYER_account]
mov eax, [rax + ACCOUNT_id]
cmp eax, [r14 + PLACE_owner]
je 1f
mov edi, ebx
call lock_owner
cmp eax, [r14 + PLACE_owner]
stc
1: RET
END

FN dress_sign, rbp, r12, r13
KEY text
jc 9f
KEYTEXT text, SPEECH
mov r12d, ecx
mov r13, rax
sub rsp, 32
pxor xmm0, xmm0
movdqu [rsp], xmm0
movdqu [rsp + 16], xmm0
call dress_note
jnc 1f
test r12d, r12d
jz 8f
jmp 2f
1: movdqu xmm0, [rax + DRESSNOTE_worn]
mov eax, [rax + DRESSNOTE_worn + 16]
movdqu [rsp], xmm0
mov [rsp + 16], eax
2: mov edi, ebx
mov esi, NOTE_DRESS
lea edx, [r12 + DRESSNOTE_SIZE - NOTE_SIZE]
call note_put
jc 8f
movdqu xmm0, [rsp]
mov edx, [rsp + 16]
movdqu [rax], xmm0
mov [rax + 16], edx
lea rdi, [rax + 20]
mov rsi, r13
mov ecx, r12d
rep movsb
8: lea rsp, [rsp + 32]
9: RET
END

FN on_dress, rbx, rbp, r12, r13
mov ebx, edi
call tile_mine
jc 9f
movzx r13d, word ptr [r14 + rbx * 8 + PLACE_tiles]
cmp r13d, BOOTH
je 3f
call dress_sign
jmp 1f
3: call booth_mine
jc 9f
1: call dress_note
sbb rbp, rbp
not rbp
and rbp, rax
KEY button
jc 2f
cmp byte ptr [rax], 't'
jne 2f
lea rsi, [rax + 1]
call number_read
jc 9f
cmp eax, WORN
jae 9f
test rbp, rbp
jz 9f
lea r12, [rbp + rax * 2 + DRESSNOTE_worn]
movzx edi, word ptr [r12]
test edi, edi
jz 9f
mov esi, 1
call bag_change
jc 7f
and word ptr [r12], 0
jmp 8f
2: cmp r13d, BOOTH
je 9f
KEYNUM cloth
jc 5f
mov r12d, eax
cmp eax, [rip + item_count]
jae 9f
ITEM_AT rax
cmp byte ptr [rax + ITEM_kind], IS_CLOTHES
jne 6f
movzx ecx, byte ptr [rax + ITEM_wear]
cmp ecx, WORN
jae 6f
cmp r13d, SNOWMAN
je 3f
cmp r13d, SANDMAN
jne 4f
3: mov eax, BARE
bt eax, ecx
jc 6f
4: mov r13d, ecx
mov edi, r12d
xor eax, eax
call box_takes
jc 9f
test rbp, rbp
jnz 10f
call dress_new
jc 9f
mov rbp, rax
10: lea r13, [rbp + r13 * 2 + DRESSNOTE_worn]
cmp word ptr [r13], 0
jne 11f
mov edi, r12d
or esi, -1
call bag_change
jc 9f
mov [r13], r12w
jmp 8f
5: mov edi, ebx
call tile_saved
GO keep_now
8: mov edi, ebx
call tile_saved
call keep_now
mov edi, ebx
GO tile_wrench
6: BUBBLE dress_wrong
9: RET
7: BUBBLE goods_full
RET
11: BUBBLE dress_taken
RET
END

FN booth_hit, rbx, rbp, r12, r13
cmp r12d, BOOTH
stc
jne 9f
call stand_tile
cmp eax, ebx
stc
jne 9f
call booth_mine
jc 9f
call dress_note
jnc 1f
call dress_new
jc 9f
1: mov rbp, rax
mov r12, [r15 + PLAYER_account]
add r12, ACCOUNT_profile + PROFILE_clothes
xor r13d, r13d
2: movzx edi, word ptr [r12 + r13 * 2]
test edi, edi
jz 3f
or esi, -1
call row_put
3: movzx edi, word ptr [rbp + r13 * 2 + DRESSNOTE_worn]
test edi, edi
jz 4f
mov esi, 1
call row_put
4: inc r13d
cmp r13d, WORN
jb 2b
cmp dword ptr [rip + rows_used], 0
stc
je 9f
sub rsp, 32
movdqu xmm0, [r12]
mov eax, [r12 + 16]
movdqu [rsp], xmm0
mov [rsp + 16], eax
call rows_trade
jc 7f
xor r13d, r13d
5: movzx eax, word ptr [rbp + r13 * 2 + DRESSNOTE_worn]
mov cx, [rsp + r13 * 2]
mov [rbp + r13 * 2 + DRESSNOTE_worn], cx
mov [r12 + r13 * 2], ax
test eax, eax
jz 6f
mov ecx, [r15 + PLAYER_netid]
SAY me, equipped, big rcx, big rax
6: inc r13d
cmp r13d, WORN
jb 5b
mov rcx, [r15 + PLAYER_account]
TOUCH rcx
xor edi, edi
call look_count
call dress_send
mov edi, ebx
call tile_saved
call keep_now
7: lea rsp, [rsp + 32]
clc
9: RET
END

FN dress_extra
test rbp, rbp
jz 1f
movzx ecx, word ptr [rbp + NOTE_size]
sub ecx, DRESSNOTE_SIZE
mov eax, ecx
stosw
lea rsi, [rbp + DRESSNOTE_text]
rep movsb
xor eax, eax
stosd
stosb
dress_ids:
lea rsi, [rbp + DRESSNOTE_worn]
mov ecx, WORN
rep movsw
RET
1: add rdi, 25
RET
END

FN booth_extra
test rbp, rbp
jnz dress_ids
add rdi, 18
RET
END
