#include "core.inc"
#include "button.inc"

.equ BRUSH, 3494
.equ FLAN, 6916
.equ COLORS, 3478
.equ VARNISH, 3492
.equ EASEL, 0x4C
.equ TITLE, 60
.equ FACE, 4
.equ HAIR, 7
.equ MOODS, 6

ROOM art_title, TITLE+4

CONST
.balign 4
moods:
LINK mood_1
LINK mood_2
LINK mood_3
LINK mood_4
LINK mood_5
LINK mood_6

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

FN skin_pack
mov edx, eax
shr edx, 16
and edx, 0xF000
mov r8d, eax
shr r8d, 12
and r8d, 0x0F00
shr eax, 8
and eax, 0x00F0
or eax, edx
or eax, r8d
RET
END

FN skin_unpack
mov edx, SKIN_DEFAULT
and eax, 0xFFF0
jz 1f
mov edx, eax
mov ecx, eax
and edx, 0xF000
shl edx, 16
and ecx, 0x0F00
shl ecx, 12
or edx, ecx
and eax, 0x00F0
shl eax, 8
or edx, eax
mov eax, edx
shr eax, 4
or edx, eax
or edx, 255
1: mov eax, edx
RET
END

FN art_page, rbp, r12, r13
call art_note
mov rbp, rax
jnc 1f
call art_kind
AT rsi, dlg_art_easel
AT rcx, dlg_art_portrait
cmovne rsi, rcx
SHOW
RET
1: movzx ecx, word ptr [rbp + NOTE_size]
sub ecx, NOTE_SIZE + 8
mov eax, TITLE
cmp ecx, eax
cmova ecx, eax
lea rsi, [rbp + NOTE_SIZE + 8]
AT rdi, art_title
rep movsb
mov [rdi], cl
call art_kind
jne 2f
movzx eax, word ptr [rbp + NOTE_SIZE]
ITEM_NAME rax
SHOW dlg_art_thing, str rax, at art_title
jmp 5f
2: SHOW dlg_art_face, at art_title
movzx r12d, word ptr [rbp + NOTE_SIZE + 6]
and r12d, 15
xor r13d, r13d
3: AT rcx, moods
lea rcx, [rcx + r13 * 4]
FOLLOW rcx
xor ecx, ecx
cmp r12d, r13d
sete cl
SHOW dlg_art_mood, num r13, str rax, num rcx
inc r13d
cmp r13d, MOODS
jb 3b
5: SHOW dlg_art_end
RET
END

FN art_touch, rbp, r12, r13
mov rbp, [rbp + NOTE_SIZE]
mov edi, 'f'
call ticks
jc 2f
mov rcx, rbp
shr rcx, 48
and ecx, 15
btr eax, ecx
bsf edx, eax
jz 2f
cmp edx, MOODS
jae 2f
sub edx, ecx
movsxd rdx, edx
shl rdx, 48
add rbp, rdx
2: KEY text
jc 8f
KEYTEXT text, TITLE
test ecx, ecx
jz 8f
mov r12, rax
mov r13d, ecx
mov edi, ebx
mov esi, NOTE_ART
lea edx, [rcx + 8]
call note_put
jc 9f
mov [rax], rbp
lea rdi, [rax + 8]
mov rsi, r12
mov ecx, r13d
rep movsb
clc
9: RET
8: call art_note
jc 9b
mov [rax + NOTE_SIZE], rbp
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
jc 11f
cmp byte ptr [rax], 'w'
jne 11f
mov edi, VARNISH
mov esi, -4
call bag_change
jc 8f
mov rdi, rbp
call note_cut
jmp 7f
11: call art_touch
jc 9f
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
mov eax, [r13 + ACCOUNT_profile + PROFILE_skin]
call skin_pack
mov ebp, eax
shl rbp, 16
mov bp, [rcx + HAIR * 2]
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
movzx eax, word ptr [rbp + NOTE_SIZE + 6]
and eax, 15
inc eax
stosd
xor eax, eax
stosd
stosd
movzx eax, word ptr [rbp + NOTE_SIZE + 6]
call skin_unpack
stosd
mov eax, [rbp + NOTE_SIZE]
stosd
mov ax, [rbp + NOTE_SIZE + 4]
stosw
RET
1: add rdi, 24
RET
END
