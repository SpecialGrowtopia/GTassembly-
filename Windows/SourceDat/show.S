#include "core.inc"
#include "tables/table.inc"

.equ TICKET, 15602
.equ BOOTH, 15600
.equ CAST, 5
.equ OUTFIT, 4
.equ SOON, 10
.equ STAGED, 20
.equ OFFSTAGE, 5
.equ SHOW_ENDS, 2 + CAST * 2

ROOM show_votes, 20

CONST
#include "tables/shows.inc"

FN show_theme
mov eax, [r14 + LIVE_show_theme]
shl eax, 5
AT rcx, themes
add rax, rcx
RET
END

FN show_wait
add eax, [rip + now_s]
mov [r14 + LIVE_show_end], eax
RET
END

FN show_booth
mov rdi, r14
mov ecx, [r14 + PLACE_count]
1: cmp word ptr [rdi + PLACE_tiles], BOOTH
je 2f
add rdi, 8
dec ecx
jnz 1b
stc
2: mov eax, [r14 + PLACE_count]
sub eax, ecx
RET
END

FN show_ready
mov rcx, [r15 + PLAYER_account]
xor eax, eax
mov edx, SLOTS_WORN
1: cmp word ptr [rcx + rdx * 2 + ACCOUNT_profile + PROFILE_clothes - 2], 1
sbb eax, -1
dec edx
jnz 1b
cmp eax, OUTFIT
jb 2f
mov esi, TICKET
call bag_count
2: RET
END

FN bouncer_poke, rbx, rbp
cmp dword ptr [r15 + PLAYER_show], 0
AT rsi, show_waiting
jne 8f
cmp dword ptr [r14 + LIVE_show_step], 0
AT rsi, show_running
jne 8f
call show_ready
jc 6f
call show_booth
AT rsi, show_closed
jc 8f
call show_theme
mov rbp, rax
mov eax, [r14 + LIVE_show_theme]
inc eax
cmp [r15 + PLAYER_show_told], eax
mov [r15 + PLAYER_show_told], eax
jne 7f
mov [r14 + LIVE_show_spot], ebx
xor ecx, ecx
xor ebx, ebx
mov edx, [r15 + PLAYER_index]
inc edx
1: mov eax, [r14 + rcx * 4 + LIVE_show_cast]
test eax, eax
jnz 2f
xchg edx, eax
mov [r14 + rcx * 4 + LIVE_show_cast], eax
test eax, eax
jz 3f
lea eax, [rcx + 1]
mov [r15 + PLAYER_show], eax
2: inc ebx
3: inc ecx
cmp ecx, CAST
jb 1b
TELL_WORLD show_joined, str [r15 + PLAYER_name], num rbx, str rbp
cmp ebx, CAST
jne 9f
mov dword ptr [r14 + LIVE_show_step], 1
mov eax, SOON
call show_wait
TELL_WORLD show_soon, num SOON
jmp 9f
6: call show_theme
mov rbp, rax
BUBBLE show_rules, str rbp
call tile_mine
cmc
RET
7: BUBBLE show_rules, str rbp
jmp 9f
8: BUBBLE
9: clc
RET
END

FN booth_poke, rbx
mov ecx, [r14 + LIVE_show_step]
sub ecx, 2
jb 9f
shr ecx, 1
mov ebx, [r14 + rcx * 4 + LIVE_show_cast]
test ebx, ebx
jz 9f
cmp dword ptr [r15 + PLAYER_show], 0
AT rsi, show_no_vote
jne 8f
inc ecx
mov [r15 + PLAYER_show_vote], ecx
push r15
lea ecx, [rbx - 1]
call player_at
mov rbx, [r15 + PLAYER_name]
pop r15
BUBBLE show_voted, str rbx
clc
RET
8: BUBBLE
clc
RET
9: stc
RET
END

FN show_leave
xor eax, eax
mov [r15 + PLAYER_show_vote], eax
mov [r15 + PLAYER_show_told], eax
xchg eax, [r15 + PLAYER_show]
test eax, eax
jz 1f
and dword ptr [r14 + rax * 4 + LIVE_show_cast - 4], 0
cmp dword ptr [r14 + LIVE_show_step], 1
jne 1f
and dword ptr [r14 + LIVE_show_step], 0
TELL_WORLD show_short
1: RET
END

FN show_cast, rbx, rbp
mov rbp, rdi
xor ebx, ebx
push r14
push r15
1: mov ecx, [r14 + rbx * 4 + LIVE_show_cast]
dec ecx
js 2f
call player_at
call rbp
2: inc ebx
cmp ebx, CAST
jb 1b
pop r15
pop r14
RET
END

FN show_check
mov esi, TICKET
call bag_count
jnc 1f
GO show_leave
1: RET
END

FN show_pay
mov edi, TICKET
or esi, -1
GO bag_change
END

FN show_second, rbx, rbp
mov ebx, [r14 + LIVE_show_step]
test ebx, ebx
jz 9f
mov eax, [rip + now_s]
cmp eax, [r14 + LIVE_show_end]
jb 9f
cmp ebx, 1
jne 1f
AT rdi, show_check
call show_cast
cmp dword ptr [r14 + LIVE_show_step], 1
jne 9f
AT rdi, show_pay
call show_cast
1: inc ebx
cmp ebx, SHOW_ENDS
jae 5f
lea ecx, [rbx - 2]
shr ecx, 1
mov ecx, [r14 + rcx * 4 + LIVE_show_cast]
dec ecx
js 1b
mov [r14 + LIVE_show_step], ebx
push r15
push r15
call player_at
test bl, 1
jnz 3f
call show_booth
mov edi, eax
call place_at
call show_theme
TELL_WORLD show_stage, str [r15 + PLAYER_name], str rax
mov eax, STAGED
jmp 4f
3: mov edi, [r14 + LIVE_show_spot]
call place_at
mov eax, OFFSTAGE
4: call show_wait
pop r15
pop r15
9: RET
5: GO show_over
END

FN show_over, rbx, rbp, r12, r13
AT rbp, show_votes
xor eax, eax
mov [rbp], rax
mov [rbp + 8], rax
mov [rbp + 16], eax
EACH qword ptr [r14 + LIVE_present]
xor eax, eax
mov [r15 + PLAYER_show_told], eax
xchg eax, [r15 + PLAYER_show_vote]
test eax, eax
jz 1f
inc dword ptr [rbp + rax * 4 - 4]
1: ENDEACH
xor ebx, ebx
xor r12d, r12d
xor r13d, r13d
2: cmp dword ptr [r14 + rbx * 4 + LIVE_show_cast], 0
je 4f
mov eax, [rbp + rbx * 4]
cmp eax, r12d
jb 4f
je 3f
mov r12d, eax
xor r13d, r13d
3: inc r13d
4: inc ebx
cmp ebx, CAST
jb 2b
xor ebx, ebx
push r15
push r15
5: xor ecx, ecx
xchg ecx, [r14 + rbx * 4 + LIVE_show_cast]
dec ecx
js 7f
call player_at
and dword ptr [r15 + PLAYER_show], 0
cmp [rbp + rbx * 4], r12d
jne 7f
mov edi, TICKET
mov esi, 1
cmp r13d, esi
jne 6f
test r12d, r12d
jz 6f
call pull
push rdi
push rsi
ITEM_NAME rdi
TELL_WORLD show_won, str [r15 + PLAYER_name], num r12, str rdi
pop rsi
pop rdi
jmp 8f
6: push rdi
push rsi
TELL show_tied
pop rsi
pop rdi
8: call bag_give
7: inc ebx
cmp ebx, CAST
jb 5b
pop r15
pop r15
and dword ptr [r14 + LIVE_show_step], 0
mov edi, themes_rows - 1
call dice
cmp eax, [r14 + LIVE_show_theme]
sbb eax, -1
mov [r14 + LIVE_show_theme], eax
call show_theme
TELL_WORLD show_next, str rax
RET
END
