#include "core.inc"
#include "button.inc"

.equ SONG_MOST, 15
.equ LOUDEST, 100

CONST
song_marks: .asciz "BDEFGLPSTV"

FN song_page
mov edi, ebx
mov esi, NOTE_SONG
call note_get
AT rcx, nothing
mov edx, LOUDEST
jc 1f
mov edx, [rax + NOTE_SIZE]
lea rcx, [rax + NOTE_SIZE + 4]
1: SHOW dlg_song, str rcx, num rdx
RET
END

FN song_good
1: mov al, [rdi]
inc rdi
cmp al, ' '
je 1b
test al, al
jz 5f
AT rdx, song_marks
2: cmp byte ptr [rdx], 0
je 6f
cmp [rdx], al
lea rdx, [rdx + 1]
jne 2b
mov al, [rdi]
or al, 0x20
sub al, 'a'
cmp al, 7
jae 6f
mov al, [rdi + 1]
add rdi, 2
cmp al, '#'
je 1b
cmp al, 'b'
je 1b
cmp al, '-'
je 1b
6: stc
RET
5: clc
RET
END

FN on_song, rbx, rbp, r12, r13
mov ebx, edi
call tile_mine
jc 9f
CLAMP volume, 0, LOUDEST
mov ebp, eax
KEYTEXT text, SONG_MOST
mov r12, rax
mov r13d, ecx
mov byte ptr [rax + rcx], 0
mov rdi, rax
call song_good
jc 8f
mov edi, ebx
mov esi, NOTE_SONG
lea edx, [r13 + 5]
call note_put
jc 9f
mov [rax], ebp
lea rdi, [rax + 4]
mov rsi, r12
lea ecx, [r13 + 1]
rep movsb
mov edi, ebx
call tile_saved
GO keep_now
8: BUBBLE song_wrong
9: RET
END

FN song_extra
test rbp, rbp
jz 1f
movzx ecx, word ptr [rbp + NOTE_size]
sub ecx, NOTE_SIZE + 5
mov eax, ecx
stosw
lea rsi, [rbp + NOTE_SIZE + 4]
rep movsb
mov eax, [rbp + NOTE_SIZE]
stosd
RET
1: add rdi, 6
RET
END
