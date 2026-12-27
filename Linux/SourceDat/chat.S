#include "core.inc"

.equ CHAT_MOST, 255
.equ TALKS_SPAN, 5000
.equ PREFIX_LEAST, 5

FN text_clean
mov rax, rdi
mov r8, rdi
mov r9, rdi
lea r10, [rdi + rsi]
3: movzx edx, byte ptr [rdi]
inc rdi
test edx, edx
jz 5f
cmp edx, 32
jb 3b
cmp edx, '`'
jne 4f
movzx ecx, byte ptr [rdi]
sub ecx, '!'
cmp ecx, '~' - '!'
ja 3b
lea rcx, [r8 + 1]
cmp rcx, r10
jae 5f
mov [r8], dl
mov r8, rcx
mov dl, [rdi]
inc rdi
4: cmp dl, 32
jne 6f
cmp r8, rax
je 3b
6: cmp r8, r10
jae 5f
mov [r8], dl
inc r8
cmp dl, 32
cmovne r9, r8
jmp 3b
5: mov byte ptr [r9], 0
mov ecx, r9d
sub ecx, eax
RET
END

FN text_whole
mov ecx, [rip + piece_count]
AT rdx, pieces
movzx ecx, word ptr [rdx + rcx * 2 - 2]
AT rdx, heard_text
add rcx, rdx
mov rdi, rax
1: cmp rdi, rcx
jae 2f
cmp byte ptr [rdi], 0
lea rdi, [rdi + 1]
jne 1b
mov byte ptr [rdi - 1], 1
jmp 1b
2: RET
END

FN on_chat, rbx
KEY text
jc 9f
call text_whole
cmp byte ptr [rax], 13
je 9f
mov rdi, rax
mov esi, CHAT_MOST
call text_clean
jz 9f
mov rbx, rax
lea rdi, [r15 + PLAYER_talks]
lea rsi, [rdi + 8]
mov ecx, TALKS - 1
rep movsq
mov rax, [rip + now_ms]
stosq
sub rax, [rdi - TALKS * 8]
cmp rax, TALKS_SPAN
jae 1f
TELL chat_spam
9: RET
1: cmp byte ptr [rbx], '/'
jne 2f
RAW raw_line, str rbx
lea rsi, [rbx + 1]
GO on_command
2: mov rdi, rbx
call ill_talk
AT rdi, chat_bubble
AT rsi, chat_console
mov rdx, rbx
mov ecx, [r15 + PLAYER_netid]
GO say_near
END

FN say_near, rbx, rbp, r12, r13
mov r13d, ecx
mov rbx, rdi
mov rbp, rsi
mov r12, rdx
mov rdi, rdx
call voice_tape
mov rsi, rbx
LINE , str [r15+PLAYER_name], str r12
call hearers
mov rbx, rax
mov ecx, [r15 + PLAYER_netid]
SAY_SET rbx, bubble, big rcx, at line_text, big 0
mov rsi, rbp
LINE , str [r15+PLAYER_name], str r12
SAY_SET rbx, console, str rax, big r13
RET
END

FN hearers, rbx, rbp
mov rbx, [r14 + LIVE_present]
mov rbp, rbx
1: bsf rcx, rbp
jz 2f
btr rbp, rcx
imul edi, ecx, PLAYER_SIZE
AT rax, players
add rdi, rax
push rcx
call ignore_check
pop rcx
jnc 1b
btr rbx, rcx
jmp 1b
2: mov rax, rbx
RET
END

FN voice_tape, rbx
mov rbx, rdi
test dword ptr [r15 + PLAYER_status], STATUS_TAPED
jnz 1f
test dword ptr [r15 + PLAYER_mods], MOD_MUTE
jz 3f
1: cmp byte ptr [rbx], 32
je 2f
jb 3f
mov edi, 2
call dice
imul eax, eax, 'f' - 'm'
add eax, 'm'
mov [rbx], al
2: inc rbx
jmp 1b
3: RET
END

FN text_starts
1: mov al, [rsi]
test al, al
jz 2f
mov cl, [rdi]
test cl, cl
jz 3f
inc rsi
inc rdi
xor al, cl
test al, 0xDF
jz 1b
3: stc
RET
2: cmp byte ptr [rdi], 0
RET
END

FN player_seek, rbx, rbp
mov rbp, [rip + online]
mov r8, rsi
mov r11d, edi
xor r9d, r9d
xor r10d, r10d
1: bsf rcx, rbp
jz 3f
btr rbp, rcx
imul ebx, ecx, PLAYER_SIZE
AT rax, players
add rbx, rax
mov rdi, [rbx + PLAYER_name]
mov rsi, r8
call text_starts
jc 1b
mov rax, rbx
je 2f
sub rsi, r8
cmp esi, r11d
jb 1b
mov r9, rbx
inc r10d
jmp 1b
3: mov rax, r9
cmp r10d, 1
2: RET
END

FN player_named, rbx
mov rbx, rsi
mov edi, PREFIX_LEAST
call player_seek
je 3f
ja 1f
TELL message_offline, str rbx
jmp 2f
1: LINE msg_name_unclear, str rbx
RAW raw_line, str rax
2: stc
3: RET
END

FN word_cut
mov rax, rsi
1: mov cl, [rax]
test cl, cl
jz 3f
inc rax
cmp cl, 32
jne 1b
mov byte ptr [rax - 1], 0
2: cmp byte ptr [rax], 32
jne 3f
inc rax
jmp 2b
3: RET
END

FN on_msg, rbx
cmp byte ptr [rsi], 0
je 1f
call word_cut
mov rbx, rax
call player_named
jc 2f
mov rcx, [rax + PLAYER_account]
mov rdx, [rax + PLAYER_name]
mov edi, [rcx + ACCOUNT_id]
mov rsi, rbx
cmp byte ptr [rbx], 0
jne 3f
LINE msg_is_online, str rdx
RAW raw_line, str rax
2: RET
3: GO message_send
1: RAW raw_line, at usage_msg
RET
END

FN on_message_dialog, rbx
KEYNUM user
jc 1f
mov ebx, eax
KEY text
jc 1f
mov rdi, rax
mov esi, 120
call text_clean
jz 1f
mov rsi, rax
mov edi, ebx
GO message_send
1: RET
END

FN message_send, rbx, rbp
mov rbp, rsi
mov rcx, [r15 + PLAYER_account]
cmp [rcx + ACCOUNT_id], edi
jne 1f
TELL message_self
RET
1: call player_find
jnc 2f
TELL player_not_here
RET
2: mov rbx, rax
mov edi, QUOTA_message
call quota_check
jc 9f
mov rcx, [rbx + PLAYER_account]
mov esi, [rcx + ACCOUNT_id]
mov rdi, [r15 + PLAYER_account]
call ignores
jnc 3f
TELL message_you_ignore, str [rbx+PLAYER_name]
RET
3: mov rdi, rbx
call ignore_check
jnc 4f
TELL message_refused, str [rbx+PLAYER_name]
RET
4: mov rdi, rbp
call voice_tape
TELL message_to, str [rbx+PLAYER_name], str rbp
LINE message_from, str [r15+PLAYER_name], str rbp
SAY_TO rbx, console, str rax, big 0
HEAR_TO rbx, msg
9: RET
END
