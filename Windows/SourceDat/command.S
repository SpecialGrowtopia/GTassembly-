#include "core.inc"

ROOM date_text, 128

FN quota_check
call quota_take
jnc 1f
TELL system_wait, num rax
stc
1: RET
END

FN command_number, rbx, rbp
mov rbx, rdi
mov ebp, edx
call number_read
jc 1f
cmp rbp, rax
jae 2f
1: RAW raw_line, str rbx
stc
2: RET
END

FN on_gesture, rbx
mov rbx, rdi
mov eax, [rdi]
mov [r15 + PLAYER_gesture], eax
mov rax, [rip + now_ms]
mov [r15 + PLAYER_gesture_at], rax
mov ecx, [r15 + PLAYER_netid]
SAY seen, gesture, big rcx, str rbx
mov rdi, rbx
call dance_lead
mov rdi, rbx
GO board_hear
END

FN on_news
GO news_show
END

FN date_line, rbx, rbp
mov rbx, rsi
sub rsp, 32
mov rdi, rsp
call local_time
lea rdi, [rsp + 16]
mov ebp, 8
1: movzx eax, word ptr [rsp + rbp]
mov ecx, 2
call digits_put
mov al, ':'
stosb
add ebp, 2
cmp ebp, 14
jb 1b
mov byte ptr [rdi - 1], 0
movzx ecx, word ptr [rsp + 2]
AT rax, month_1
2: dec ecx
jz 4f
3: inc rax
cmp byte ptr [rax - 1], 0
jne 3b
jmp 2b
4: movzx ecx, word ptr [rsp + 6]
movzx edx, word ptr [rsp]
lea r9, [rsp + 16]
AT rdi, date_text
lea r8, [rdi + 127]
mov rsi, rbx
FILL , str rax, num rcx, num rdx, str r9
add rsp, 32
AT rax, date_text
RET
END

FN on_time
AT rsi, time_now
call date_line
RAW raw_line, str rax
RET
END

FN on_who, rbx, r12
xor r12d, r12d
AT rbx, page
mov rdx, r15
EACH qword ptr [r14 + LIVE_present]
push rdx
mov rdi, rdx
call seen_by
jc 3f
inc r12d
mov rdi, rbx
lea r8, [rbx + 100]
AT rax, page
cmp rbx, rax
je 1f
FILL list_separator
1: AT rsi, list_name
FILL , str [r15+PLAYER_name]
mov rbx, rdi
pop rdx
cmp rdx, r15
je 2f
push rdx
mov ecx, [r15 + PLAYER_netid]
SAY_TO rdx, name_bubble, big rcx, str [r15+PLAYER_name], big 1
3: pop rdx
2: ENDEACH
LINE who_list, num r12, at page
RAW raw_line, str rax
RET
END

FN on_me
cmp byte ptr [rsi], 0
je 1f
mov rdx, rsi
AT rdi, chat_me_bubble
AT rsi, chat_me_console
xor ecx, ecx
GO say_near
1: RAW raw_line, at usage_me
RET
END

FN on_warp, rbx
mov rbx, rsi
AT rcx, usage_warp
cmp byte ptr [rsi], 0
je 1f
AT rdi, page
call world_name
AT rcx, world_name_invalid
jc 1f
mov edi, QUOTA_travel
call quota_check
jc 2f
SAY me, freeze_warp, big 1
LINE warp_leaving, at page
RAW raw_line, str rax
mov rsi, rbx
xor edi, edi
GO world_go
1: RAW raw_line, str rcx
2: RET
END

FN on_weather
AT rdi, usage_weather
mov edx, 999
call command_number
jc 1f
SAY me, weather, big rax
1: RET
END
