#include "core.inc"

.equ BUFF_SLOTS, 8
.equ BUFF_SIZE, 12
.equ WORDS_SIZE, 12
.equ BUFF_LOOKS, STATUS_HORNS | STATUS_HALO | STATUS_FROZEN | STATUS_ZOMBIE
.equ VIRUS, 764
.equ ANTIDOTE, 782
.equ GAZPACHO, 6908
.equ LONG_BUFF, 300
.equ KEEPS, 1
.equ AT_OTHER, 2
.equ words_text_size, 256

.macro BUFF id, seconds, status=0, other=0
.short \id, \other
.long \seconds, \status
.endm

.macro WORDS id, text, gesture=0, flags=0
.short \id, \flags
LINK \text
.ifc \gesture,0
.long 0
.else
LINK \gesture
.endif
.endm

CONST
.balign 4
buffs:
#include "tables/buffs.inc"
buffs_end:
words:
#include "tables/words.inc"
words_end:
gesture_love: .asciz "/love"
gesture_dance: .asciz "/dance"

ROOM words_text, words_text_size

FN buff_row
AT rax, buffs
AT rcx, buffs_end
1: cmp [rax], di
je 2f
add rax, BUFF_SIZE
cmp rax, rcx
jb 1b
stc
2: RET
END

FN buff_has
mov rax, [r15 + PLAYER_account]
add rax, STAT_buffs
mov ecx, BUFF_SLOTS
1: cmp [rax], edi
je 2f
add rax, 8
dec ecx
jnz 1b
stc
2: RET
END

FN buff_looks, rbx
mov rbx, [r15 + PLAYER_account]
add rbx, STAT_buffs
xor edx, edx
mov esi, BUFF_SLOTS
1: mov edi, [rbx]
test edi, edi
jz 2f
call buff_row
jc 2f
or edx, [rax + 8]
2: add rbx, 8
dec esi
jnz 1b
and dword ptr [r15 + PLAYER_status], ~(BUFF_LOOKS)
or [r15 + PLAYER_status], edx
RET
END

FN buff_show
xor edi, edi
call look_count
test r14, r14
jz 1f
GO look_send
1: RET
END

FN buff_give, rbx, rbp
mov ebx, edi
call buff_row
jc 9f
mov ebp, [rax + 4]
cmp ebx, VIRUS
jne 1f
mov edi, ANTIDOTE
call buff_has
jc 1f
BUBBLE buff_immune
9: RET
1: cmp ebx, ANTIDOTE
jne 2f
mov edi, VIRUS
call buff_has
jc 2f
and qword ptr [rax], 0
2: cmp ebp, LONG_BUFF
jb 3f
mov edi, GAZPACHO
call buff_has
jc 3f
imul eax, ebp, 13
xor edx, edx
mov ecx, 10
div ecx
mov ebp, eax
3: mov edi, ebx
call buff_has
jnc 6f
mov rcx, [r15 + PLAYER_account]
add rcx, STAT_buffs
mov rax, rcx
mov edx, BUFF_SLOTS - 1
4: add rcx, 8
mov esi, [rcx + 4]
cmp esi, [rax + 4]
cmovb rax, rcx
dec edx
jnz 4b
6: mov [rax], ebx
mov ecx, [rip + now_s]
add ecx, ebp
mov [rax + 4], ecx
mov rcx, [r15 + PLAYER_account]
TOUCH rcx
AT rsi, buff_seconds
cmp ebp, 60
jbe 7f
mov eax, ebp
xor edx, edx
mov ecx, 60
div ecx
mov ebp, eax
AT rsi, buff_minutes
7: ITEM_NAME rbx
TELL , str rbx, num rbp
GO buff_show
END

FN buff_ends
mov ecx, [rbx]
and qword ptr [rbx], 0
push rcx
push rcx
ITEM_NAME rcx
TELL buff_over, str rcx
pop rdi
pop rdi
call pull
jc 1f
GO bag_give
1: RET
END

FN buffs_tick, rbx, rbp, r12
EACH qword ptr [rip + online]
mov rbx, [r15 + PLAYER_account]
add rbx, STAT_buffs
mov ebp, BUFF_SLOTS
xor r12d, r12d
1: cmp dword ptr [rbx], 0
je 2f
mov eax, [rbx + 4]
cmp eax, [rip + now_s]
ja 2f
inc r12d
call buff_ends
2: add rbx, 8
dec ebp
jnz 1b
test r12d, r12d
jz 3f
mov rcx, [r15 + PLAYER_account]
TOUCH rcx
call buff_show
3: ENDEACH
RET
END

FN buffs_page, rbx, rbp
mov rbx, [r15 + PLAYER_account]
add rbx, STAT_buffs
mov ebp, BUFF_SLOTS
1: mov ecx, [rbx]
test ecx, ecx
jz 2f
mov eax, [rbx + 4]
sub eax, [rip + now_s]
jbe 2f
add eax, 59
xor edx, edx
mov edi, 60
div edi
ITEM_NAME rcx
SHOW dlg_self_buff, str rcx, num rax
2: add rbx, 8
dec ebp
jnz 1b
RET
END

FN who_at
mov edi, ebx
call other_at
jnc 2f
call stand_tile
cmp eax, ebx
mov rax, r15
je 1f
BUBBLE buff_nobody
stc
1: RET
2: GO guard_check
END

FN use_buff
cmp r12d, 764
jne 3f
test dword ptr [r14 + LIVE_jams], JAM_ZOMBIE
jz 3f
BUBBLE zombie_off
stc
RET
3: mov edi, r12d
call buff_row
cmp word ptr [rax + 2], 1
mov rax, r15
jne 1f
call who_at
jc 2f
1: push r15
mov r15, rax
mov edi, r12d
call buff_give
pop r15
clc
2: RET
END

FN use_kill
call who_at
jc 1f
push r15
mov r15, rax
call on_respawn
pop r15
clc
1: RET
END

FN use_words, rbp
AT rbp, words - WORDS_SIZE
1: add rbp, WORDS_SIZE
cmp [rbp], r12w
jne 1b
test byte ptr [rbp + 2], AT_OTHER
mov rax, r15
jz 2f
call who_at
jc 4f
2: push r15
mov r15, rax
lea rcx, [rbp + 4]
FOLLOW rcx
mov rdi, rax
call words_pick
mov ecx, [r15 + PLAYER_netid]
SAY seen, bubble, big rcx, str rax, big 0
cmp dword ptr [rbp + 8], 0
je 3f
lea rcx, [rbp + 8]
FOLLOW rcx
mov ecx, [r15 + PLAYER_netid]
SAY seen, gesture, big rcx, str rax
3: pop r15
bt word ptr [rbp + 2], 0
4: RET
END

FN words_pick, rbx
mov rbx, rdi
mov rsi, rdi
mov edi, 1
1: lodsb
cmp al, 10
sete cl
movzx ecx, cl
add edi, ecx
test al, al
jnz 1b
call dice
mov rsi, rbx
2: test eax, eax
jz 3f
cmp byte ptr [rsi], 10
sete cl
movzx ecx, cl
sub eax, ecx
inc rsi
jmp 2b
3: AT rdi, words_text
4: lodsb
cmp al, 10
jne 5f
xor eax, eax
5: stosb
test al, al
jnz 4b
AT rax, words_text
RET
END
