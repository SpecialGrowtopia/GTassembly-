#include "core.inc"
#include "button.inc"
#include "tables/table.inc"

.equ DAY, 86400
.equ SUB_MOST, 390 * DAY
.equ SUB_LUCK, 5
.equ MENTOR_LEVEL, 20
.equ STUDENT_LEVEL, 3
.equ STUDENTS, 50
.equ STUDENT_TICKET, 7788
.equ MENTOR_TICKET, 7798
.equ START_FLAG, 3806
.equ END_FLAG, 3808
.equ IS_RACE, 0x55
.equ RACE_MOST, 1000

.macro PASS item, days, gems, locks
.short \item, \days, \gems, \locks
.set sub_count, sub_count + 1
.endm

CONST
.balign 2
.set sub_count, 0
subs:
#include "tables/subs.inc"
.if . - subs - 8 * SUB_TIERS
.error "quest.S"
.endif
mentor_steps: .byte 1, 5, 10, 20, 30, 0

FN use_sub, rbx
AT rcx, subs
1: cmp [rcx], r12w
je 2f
add rcx, 8
jmp 1b
2: mov rbx, [r15 + PLAYER_account]
movzx eax, word ptr [rcx + 2]
imul eax, eax, DAY
mov edx, [rip + now_s]
cmp [rbx + STAT_sub_until], edx
cmova edx, [rbx + STAT_sub_until]
add edx, eax
mov eax, [rip + now_s]
add eax, SUB_MOST
cmp eax, edx
jb 4f
mov [rbx + STAT_sub_until], edx
AT rax, subs
sub rcx, rax
shr ecx, 3
cmp [rbx + STAT_sub_tier], ecx
jae 3f
mov [rbx + STAT_sub_tier], ecx
3: TOUCH rbx
call sub_daily
clc
RET
4: BUBBLE sub_full
stc
RET
END

FN sub_daily, rbx, rbp
mov rbx, [r15 + PLAYER_account]
mov eax, [rip + now_s]
cmp [rbx + STAT_sub_until], eax
ja 1f
and dword ptr [rbx + STAT_sub_tier], 0
RET
1: call today
cmp [rbx + STAT_sub_day], eax
je 9f
mov [rbx + STAT_sub_day], eax
TOUCH rbx
mov eax, [rbx + STAT_sub_tier]
AT rbp, subs
lea rbp, [rbp + rax * 8]
movzx esi, word ptr [rbp + 4]
mov edi, GEM_ITEM
call bag_change
movzx eax, word ptr [rbp + 4]
TELL sub_gems, num rax
movzx esi, word ptr [rbp + 6]
test esi, esi
jz 9f
mov edi, WORLD_LOCK
call bag_give
9: RET
END

FN sub_luck
mov rax, [r15 + PLAYER_account]
mov ecx, [rip + now_s]
cmp ecx, [rax + STAT_sub_until]
jae 1f
mov edi, SUB_LUCK
call dice
cmp eax, 1
RET
1: clc
RET
END

FN stander, rbp
mov ebp, [r15 + PLAYER_index]
push 0
push 0
EACH qword ptr [r14 + LIVE_present]
cmp ebp, [r15 + PLAYER_index]
je 1f
call stand_tile
cmp eax, ebx
jne 1f
mov [rsp + 24], r15
1: ENDEACH
pop rax
pop rcx
cmp rax, 1
RET
END

FN use_mentor, rbx
call stander
jc 8f
mov rbx, rax
call mentor_fits
jc 9f
mov edi, QUOTA_request
call quota_check
jc 9f
push r15
push r15
mov eax, [r15 + PLAYER_netid]
mov [rbx + PLAYER_teacher], eax
mov rcx, r15
mov r15, rbx
call mentor_ask
pop r15
pop r15
BUBBLE mentor_asked, str [rbx+PLAYER_name]
9: stc
RET
8: BUBBLE wand_nobody
stc
RET
END

FN mentor_ask, rbx
mov rbx, rcx
call page_begin
SHOW dlg_mentor, str [rbx+PLAYER_name]
GO page_send
END

FN mentor_fits
mov rcx, [r15 + PLAYER_account]
mov rdx, [rbx + PLAYER_account]
cmp word ptr [rcx + ACCOUNT_level], MENTOR_LEVEL
jbe 7f
cmp word ptr [rdx + ACCOUNT_level], STUDENT_LEVEL
ja 8f
cmp dword ptr [rdx + STAT_mentor], 0
jne 8f
cmp dword ptr [rcx + STAT_students], STUDENTS
jae 6f
call today
mov rcx, [r15 + PLAYER_account]
cmp [rcx + STAT_student_day], eax
je 6f
clc
RET
6: BUBBLE mentor_full
stc
RET
7: BUBBLE mentor_low, num MENTOR_LEVEL
stc
RET
8: BUBBLE mentor_old
stc
RET
END

FN on_mentor, rbx, r15
xor edi, edi
xchg edi, [r15 + PLAYER_teacher]
call player_here
jc 9f
mov rbx, r15
mov r15, rax
mov esi, 7786
call bag_count
jc 9f
call mentor_fits
jc 9f
call today
mov rcx, [r15 + PLAYER_account]
mov rdx, [rbx + PLAYER_account]
mov [rcx + STAT_student_day], eax
inc dword ptr [rcx + STAT_students]
mov eax, [rcx + ACCOUNT_id]
mov [rdx + STAT_mentor], eax
TOUCH rcx
mov rcx, [rbx + PLAYER_account]
TOUCH rcx
TELL_WORLD mentor_made, str [r15+PLAYER_name], str [rbx+PLAYER_name]
mov edi, 1
GO mentor_step
9: RET
END

FN mentor_step, rbx
mov rcx, [r15 + PLAYER_account]
cmp dword ptr [rcx + STAT_mentor], 0
je 9f
AT rdx, mentor_steps
xor ebx, ebx
1: movzx eax, byte ptr [rdx + rbx]
test eax, eax
jz 9f
cmp eax, edi
je 2f
inc ebx
jmp 1b
2: lea edi, [rbx * 2 + STUDENT_TICKET]
mov esi, 1
call bag_give
mov rcx, [r15 + PLAYER_account]
mov edi, [rcx + STAT_mentor]
lea esi, [rbx * 2 + MENTOR_TICKET]
mov edx, 1
GO owe
9: RET
END

FN race_page, rbp
movzx ebp, word ptr [r14 + rbx * 2 + PLACE_values]
movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
ITEM_AT rax
cmp byte ptr [rax + ITEM_kind], IS_RACE
je 1f
SHOW dlg_race_flag, num rbp
RET
1: call race_note
mov edx, 60
mov ecx, 1
mov r8d, 0
AT r9, nothing
jc 2f
mov edx, [rax + RACENOTE_seconds]
movzx ecx, word ptr [rax + RACENOTE_each]
movzx r8d, word ptr [rax + RACENOTE_stock]
test r8d, r8d
jz 2f
movzx r9d, word ptr [rax + RACENOTE_item]
ITEM_NAME r9
2: SHOW dlg_race, num rbp, num rdx, num rcx, num r8, str r9
RET
END

FN race_note
mov edi, ebx
mov esi, NOTE_RACE
GO note_get
END

FN on_race, rbx, rbp, r12, r13
mov ebx, edi
xor esi, esi
call tile_can
jc 9f
CLAMP id, 0, 999
jc 1f
mov [r14 + rbx * 2 + PLACE_values], ax
TOUCH r14
1: movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
ITEM_AT rax
cmp byte ptr [rax + ITEM_kind], IS_RACE
jne 9f
call race_note
mov rbp, rax
jnc 2f
mov edi, ebx
mov esi, NOTE_RACE
mov edx, RACENOTE_SIZE - NOTE_SIZE
call note_put
jc 9f
lea rbp, [rax - NOTE_SIZE]
xor ecx, ecx
mov [rax], rcx
mov dword ptr [rax + 8], 60
mov word ptr [rbp + RACENOTE_each], 1
2: CLAMP seconds, 5, 600
jc 3f
mov [rbp + RACENOTE_seconds], eax
3: CLAMP each, 1, STACK_MAX
jc 4f
mov [rbp + RACENOTE_each], ax
4: KEY button
jc 5f
cmp byte ptr [rax], 't'
jne 9f
movzx edi, word ptr [rbp + RACENOTE_item]
movzx esi, word ptr [rbp + RACENOTE_stock]
test esi, esi
jz 8f
mov word ptr [rbp + RACENOTE_stock], 0
call bag_give
jmp 8f
5: KEYNUM put
jc 8f
cmp eax, [rip + item_count]
jae 8f
mov r12d, eax
cmp word ptr [rbp + RACENOTE_stock], 0
je 6f
cmp [rbp + RACENOTE_item], ax
jne 8f
6: mov edi, eax
AT rax, item_tradable
AT rdx, item_cannot_leave
call item_allowed
jc 8f
mov esi, r12d
call bag_count
jc 8f
mov r13d, eax
movzx ecx, word ptr [rbp + RACENOTE_stock]
add ecx, eax
cmp ecx, RACE_MOST
ja 8f
mov edi, r12d
mov esi, eax
neg esi
call bag_change
jc 8f
add [rbp + RACENOTE_stock], r13w
mov [rbp + RACENOTE_item], r12w
8: TOUCH r14
call keep_now
mov edi, ebx
GO tile_wrench
9: RET
END

FN race_flag
movzx edx, word ptr [r14 + rbx * 2 + PLACE_values]
xor eax, eax
1: cmp [r14 + rax * 8 + PLACE_tiles], cx
jne 2f
cmp [r14 + rax * 2 + PLACE_values], dx
je 3f
2: inc eax
cmp eax, [r14 + PLACE_count]
jb 1b
stc
3: RET
END

FN race_start, r12, r13, rbp
call race_note
jc 8f
mov r13, rax
movzx ecx, word ptr [r13 + RACENOTE_stock]
cmp cx, [r13 + RACENOTE_each]
jb 8f
call my_id
mov r8d, eax
mov edi, ebx
call race_won
jnc 7f
mov ecx, END_FLAG
call race_flag
jc 6f
mov ebp, eax
mov ecx, START_FLAG
call race_flag
jc 6f
mov r12d, eax
lea eax, [rbx + 1]
mov [r15 + PLAYER_race], eax
mov eax, [r13 + RACENOTE_seconds]
BUBBLE race_go, num rax
mov eax, [r13 + RACENOTE_seconds]
imul rax, rax, 1000
add rax, [rip + now_ms]
mov [r15 + PLAYER_race_end], rax
mov edi, [r13 + RACENOTE_seconds]
mov esi, r12d
mov edx, ebp
call clock_say
mov edi, r12d
call place_at
jmp 9f
6: BUBBLE race_flags
jmp 9f
7: BUBBLE race_once
jmp 9f
8: BUBBLE race_empty
stc
RET
9: clc
RET
END

FN race_won
call note_seek
1: cmp rax, rdx
jae 3f
cmp [rax + NOTE_tile], bx
jne 3f
cmp byte ptr [rax + NOTE_kind], NOTE_WON
jne 2f
cmp [rax + WONNOTE_uid], r8d
je 4f
2: movzx r9d, word ptr [rax + NOTE_size]
add rax, r9
jmp 1b
3: stc
4: RET
END

FN race_touch, rbx, rbp, r12, r13
call body_tile
mov r12d, eax
mov ebx, [r15 + PLAYER_race]
dec ebx
movzx ecx, word ptr [r14 + r12 * 8 + PLACE_tiles]
cmp ecx, END_FLAG
jne 9f
mov cx, [r14 + r12 * 2 + PLACE_values]
cmp cx, [r14 + rbx * 2 + PLACE_values]
jne 9f
mov rax, [rip + now_ms]
cmp rax, [r15 + PLAYER_race_end]
ja 9f
and dword ptr [r15 + PLAYER_race], 0
call clock_off_say
call race_note
jc 9f
mov rbp, rax
movzx r13d, word ptr [rbp + RACENOTE_each]
cmp [rbp + RACENOTE_stock], r13w
jb 9f
movzx r12d, word ptr [rbp + RACENOTE_item]
mov edi, ebx
mov esi, NOTE_WON
mov edx, WONNOTE_SIZE - NOTE_SIZE
call note_add
jc 9f
mov rcx, rax
call my_id
mov [rcx], eax
call race_note
jc 9f
sub [rax + RACENOTE_stock], r13w
TOUCH r14
mov edi, r12d
mov esi, r13d
call bag_give
mov eax, r12d
ITEM_NAME rax
TELL_WORLD race_done, str [r15+PLAYER_name], num r13, str rax
GO keep_now
9: RET
END

FN race_tick
EACH qword ptr [rip + online]
cmp dword ptr [r15 + PLAYER_race], 0
je 1f
mov rax, [rip + now_ms]
cmp rax, [r15 + PLAYER_race_end]
jbe 1f
and dword ptr [r15 + PLAYER_race], 0
call clock_off_say
BUBBLE race_late
mov edi, [r15 + PLAYER_spawn]
call place_at
1: ENDEACH
RET
END
