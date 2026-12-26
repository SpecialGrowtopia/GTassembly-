#include "core.inc"
#include "button.inc"

.equ BRUSH, 3494
.equ FLAN, 6916
.equ COLORS, 3478
.equ VARNISH, 3492
.equ EASEL, 0x4C
.equ INFINITY_CROWN, 12958
.equ TITLE, 60
.equ FACE, 4
.equ HAIR, 7

FN art_note
mov edi, ebx
mov esi, NOTE_ART
GO note_get
END

FN art_kind
movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
ITEM_AT rax
cmp byte ptr [rax + ITEM_kind], EASEL
RET
END

FN art_page
call art_note
jc 1f
SHOW dlg_art_wipe
jmp 3f
1: call art_kind
jne 2f
SHOW dlg_art_easel
jmp 3f
2: SHOW dlg_art_portrait
3: SHOW dlg_art_end
RET
END

FN on_art, rbx, rbp, r12, r13
mov ebx, edi
call tile_mine
jc 9f
call art_note
jc 1f
mov rbp, rax
KEY button
jc 9f
cmp byte ptr [rax], 'w'
jne 9f
mov edi, VARNISH
mov esi, -4
call bag_change
jc 8f
mov rdi, rbp
call note_cut
jmp 7f
1: call art_kind
jne 2f
KEYNUM item
jc 9f
cmp eax, [rip + item_count]
jae 9f
mov ebp, eax
mov esi, eax
call bag_count
jc 9f
cmp ebp, FLAN
je 9f
mov edi, BRUSH
call wearing
jc 10f
mov r13, [r15 + PLAYER_account]
jmp 3f
2: KEYNUM guest
jc 9f
mov edi, eax
call player_here
jc 9f
mov r13, [rax + PLAYER_account]
lea rcx, [r13 + ACCOUNT_profile + PROFILE_clothes]
movzx ebp, word ptr [rcx + HAIR * 2]
shl rbp, 16
mov bp, [rcx]
shl rbp, 16
mov bp, [rcx + FACE * 2]
3: xor r12d, r12d
4: lea edi, [r12 * 2 + COLORS]
mov esi, -2
call row_put
inc r12d
cmp r12d, (VARNISH - COLORS) / 2
jb 4b
call rows_trade
jc 9f
KEYTEXT text, TITLE
mov r12, rax
test ecx, ecx
jnz 5f
lea r12, [r13 + ACCOUNT_name]
movzx ecx, byte ptr [r13 + ACCOUNT_name_size]
5: push rcx
mov edi, ebx
mov esi, NOTE_ART
lea edx, [rcx + 8]
call note_add
pop rcx
jc 9f
mov [rax], rbp
lea rdi, [rax + 8]
mov rsi, r12
rep movsb
7: mov edi, ebx
call tile_saved
GO keep_now
8: BUBBLE art_varnish
9: RET
10: BUBBLE art_brush
RET
END

FN art_text
movzx ecx, word ptr [rbp + NOTE_size]
sub ecx, NOTE_SIZE + 8
mov eax, ecx
stosw
lea rsi, [rbp + NOTE_SIZE + 8]
rep movsb
RET
END

FN easel_extra
test rbp, rbp
jz 1f
movzx eax, word ptr [rbp + NOTE_SIZE]
stosd
GO art_text
1: add rdi, 6
RET
END

FN portrait_extra
test rbp, rbp
jz 1f
call art_text
xor eax, eax
mov ecx, 16
rep stosb
mov rcx, [rbp + NOTE_SIZE]
mov [rdi], rcx
add rdi, 6
stosd
cmp word ptr [rbp + NOTE_SIZE + 2], INFINITY_CROWN
jne 2f
stosw
2: RET
1: add rdi, 28
RET
END
