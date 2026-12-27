#include "core.inc"
#include "sql.inc"
#include "button.inc"

.equ GUILD_COST, 200000
.equ GUILD_NAME, 18
.equ GUILD_NOTE, 120
.equ GUILD_HOURS, 12 * 3600
.equ LEADER, 3
.equ OFFICER, 2

.equ SEE_NONE, 0
.equ SEE_PAGE, 1
.equ SEE_MEMBER, 2
.equ ACTED, 256

.equ MINE, SQL_guild_mine + 1
.equ PAGE_OF, MINE | (SQL_guild_list + 1) << 8

ROOM guild_words, 136

CONST
.balign 4
grades:
LINK grade_member
LINK grade_elder
LINK grade_officer
LINK grade_leader

FN guild_ask, rbx, rbp, r12
mov rbx, rsi
mov rbp, rdx
mov r12, rcx
mov esi, edi
mov edi, 24
AT rdx, guild_land
call ask_new
jc 1f
mov [rax + JOB_note], rbx
mov rdi, rax
call my_id
mov [rdi + ASK_args], rax
mov [rdi + ASK_args + 8], rbp
mov [rdi + ASK_args + 16], r12
call ask_send
jnc 2f
1: test ebx, ebx
jz 2f
TELL login_storage_down
stc
2: RET
END

FN guild_tell, rbx, rbp, r12, r13
mov ebx, edi
mov rbp, rsi
mov r12, rdx
mov rdi, rdx
C strlen
mov r13d, eax
mov edi, 5 * 8 + 2 * GUILD_NOTE
mov esi, ebx
AT rdx, guild_land
call ask_new
jc 1f
mov [rax + JOB_note], rbp
mov rbx, rax
lea rdi, [rax + ASK_args]
call my_id
stosq
mov eax, r13d
stosd
mov ecx, eax
mov rsi, r12
rep movsb
stosd
mov rsi, r12
mov ecx, eax
jecxz 2f
call key_fold
2: mov eax, [rip + now_s]
stosq
call my_id
stosq
mov rdi, rbx
call ask_send
jnc 3f
1: TELL login_storage_down
stc
3: RET
END

FN guild_load
mov edi, MINE
xor esi, esi
GO guild_ask
END

FN guild_open
mov edi, PAGE_OF
mov esi, SEE_PAGE
GO guild_ask
END

FN guild_act
lea edi, [rsi + PAGE_OF * 256]
mov esi, ACTED | SEE_PAGE
GO guild_ask
END

FN guild_read
or ecx, -1
1: inc ecx
cmp byte ptr [rbx + rcx + ASK_queries], MINE
jne 1b
lea rdi, [r15 + PLAYER_guild]
mov edx, [rbx + rcx * 4 + ASK_rows]
lea rcx, [rcx + rcx * 2]
mov rsi, [rbx + rcx * 8 + ASK_answers + BUF_data]
lea rbp, [rbx + rcx * 8 + ASK_answers + BUF_SIZE]
test edx, edx
jnz 2f
xor eax, eax
mov ecx, 8
rep stosd
RET
2: mov ecx, 8
3: lodsq
stosd
dec ecx
jnz 3b
lodsd
mov ecx, eax
rep movsb
mov [rdi], cl
lodsd
mov ecx, eax
AT rdi, guild_words
rep movsb
mov [rdi], cl
RET
END

FN guild_land, rbx, rbp, r12, r13
mov rbx, rdi
test r15, r15
jz 9f
mov r12d, [r15 + PLAYER_guild]
cmp dword ptr [rbx + JOB_status], 0
jne 6f
call guild_read
call mods_count
test dword ptr [rbx + JOB_note], ACTED
jz 1f
mov edi, r12d
call guild_fresh
1: call guild_seen
cmp dword ptr [r15 + PLAYER_guild], 0
jne 2f
call guild_back
cmp byte ptr [rbx + ASK_queries], SQL_guild_join + 1
jne 2f
TELL guild_full
jmp 9f
2: movzx eax, byte ptr [rbx + JOB_note]
sub eax, SEE_PAGE
jb 9f
jne 3f
call guild_page
jmp 9f
3: call member_page
jmp 9f
6: call guild_back
AT rsi, login_storage_down
AT rax, guild_refused
cmp dword ptr [rbx + JOB_status], SQL_NEVER
cmove rsi, rax
cmp dword ptr [rbx + JOB_note], 0
je 9f
SAY me, console, str rsi, big 0
9: mov rdi, rbx
GO ask_free
END

FN guild_seen, r14
cmp byte ptr [rbx + ASK_queries], SQL_guild_add + 1
jne 1f
cmp dword ptr [r15 + PLAYER_guild], 0
je 1f
mov edi, 5814
mov esi, 1
call bag_give
1: mov r14, [r15 + PLAYER_world]
test r14, r14
jz 9f
mov rdi, [r14 + LIVE_present]
call emblem_show
GO emblem_fresh
9: RET
END

FN guild_back
movzx edi, word ptr [rbx + JOB_note + 2]
mov esi, [rbx + JOB_note + 4]
test edi, edi
jz 1f
GO bag_change
1: RET
END

FN guild_fresh, rbx, rbp
mov ebx, edi
mov rbp, r15
test edi, edi
jz 2f
EACH qword ptr [rip + online]
cmp r15, rbp
je 1f
cmp [r15 + PLAYER_guild], ebx
jne 1f
call guild_load
1: ENDEACH
2: RET
END

FN guild_page, r12, r13
call page_begin
cmp dword ptr [r15 + PLAYER_guild], 0
jne 1f
SHOW dlg_guild_none, num GUILD_COST
GO page_send
1: imul eax, [r15 + PLAYER_guild_level], 5
lea rcx, [r15 + PLAYER_guild_name]
SHOW dlg_guild, str rcx, num [r15+PLAYER_guild_level], num [r15+PLAYER_guild_xp], num [r15+PLAYER_guild_members], num rax, at guild_words
mov r12, [rbp + BUF_data]
mov r13d, [r15 + PLAYER_guild_members]
2: sub r13d, 1
jb 4f
mov rax, [rbp + BUF_data]
add rax, [rbp + BUF_used]
cmp r12, rax
jae 4f
call member_row
SHOW dlg_guild_row, num rdi, str r8, str rcx, num rdx
jmp 2b
4: cmp dword ptr [r15 + PLAYER_guild_grade], OFFICER
jb 5f
SHOW dlg_guild_note, at guild_words
5: cmp dword ptr [r15 + PLAYER_guild_grade], LEADER
je 6f
SHOW dlg_guild_end
GO page_send
6: SHOW dlg_guild_mascot
7: SHOW dlg_guild_end_lead
GO page_send
END

FN member_row
mov rdi, [r12]
mov ecx, [r12 + 8]
AT rax, grades
lea rcx, [rax + rcx * 4]
FOLLOW rcx
mov rcx, rax
mov edx, [r12 + 16]
mov eax, [r12 + 24]
lea r8, [r12 + 28]
lea r12, [r8 + rax]
AT rsi, member_name
xchg rsi, r8
mov r9, r8
1: test eax, eax
jz 2f
mov r10b, [rsi]
mov [r9], r10b
inc rsi
inc r9
dec eax
jmp 1b
2: mov [r9], al
RET
END

ROOM member_name, 80

FN member_page, r12
cmp dword ptr [rbp + BUF_used], 0
je 9f
call page_begin
mov r12, [rbp + BUF_data]
call member_row
SHOW dlg_member, str r8, str rcx, num rdx, num rdi
mov r12, [rbp + BUF_data]
mov eax, [r12 + 8]
mov ecx, [r15 + PLAYER_guild_grade]
cmp ecx, OFFICER
jb 1f
cmp ecx, eax
jbe 1f
SHOW dlg_member_kick
cmp dword ptr [r15 + PLAYER_guild_grade], LEADER
jne 1f
SHOW dlg_member_lead
1: SHOW dlg_member_end
GO page_send
9: RET
END

FN on_guild, rbx
KEY button
jc 5f
movzx ecx, byte ptr [rax]
cmp ecx, 'm'
jne 1f
lea rsi, [rax + 1]
call number_read
jc 9f
mov rdx, rax
mov edi, MINE | (SQL_guild_who + 1) << 8
mov esi, SEE_MEMBER
GO guild_ask
1: mov esi, SQL_guild_leave + 1
cmp ecx, 'l'
je 2f
mov esi, SQL_guild_end + 1
cmp ecx, 'd'
je 2f
cmp ecx, 's'
jne 5f
call page_begin
lea rcx, [r15 + PLAYER_guild_name]
SHOW dlg_guild_sure, str rcx
GO page_send
2: GO guild_act
5: KEYNUM mascot
jc 6f
GO mascot_set
6: KEY notice
jc 9f
mov rdi, rax
mov esi, GUILD_NOTE
call text_clean
mov rdx, rax
AT rcx, nothing
cmovz rdx, rcx
mov edi, SQL_guild_note + 1 | PAGE_OF << 8
mov esi, ACTED | SEE_PAGE
GO guild_tell
9: RET
END

FN on_member, rbx, rbp
KEYNUM who
jc 9f
mov ebx, eax
KEY button
jc 9f
movzx ebp, byte ptr [rax]
mov edx, ebx
mov esi, SQL_guild_kick + 1
cmp ebp, 'k'
je 1f
mov esi, SQL_guild_hand + 1
cmp ebp, 'h'
je 1f
mov esi, SQL_guild_grade + 1
lea ecx, [rbp - '0']
cmp ecx, OFFICER
ja 9f
1: GO guild_act
9: RET
END

FN name_ok, rbx
mov rbx, rdi
C strlen
mov esi, eax
mov rdi, rbx
call name_check
jnc 1f
SAY me, console, str rax, big 0
stc
1: RET
END

FN on_guild_make, rbx
cmp dword ptr [r15 + PLAYER_guild], 0
jne 9f
KEY name
jc 9f
mov rbx, rax
mov rdi, rax
call name_ok
jc 9f
mov edi, GEM_ITEM
mov esi, -GUILD_COST
call bag_change
jc 8f
mov edi, SQL_guild_add + 1 | (SQL_guild_lead + 1) << 8 | PAGE_OF << 16
mov rsi, GUILD_COST << 32 | GEM_ITEM << 16 | SEE_PAGE
mov rdx, rbx
GO guild_tell
8: TELL guild_poor, num GUILD_COST
9: RET
END

FN use_guild_name
call guild_lead_only
jc 9f
call page_begin
lea rcx, [r15 + PLAYER_guild_name]
SHOW dlg_guild_name, str rcx
call page_send
stc
9: RET
END

FN on_guild_name, rbx
call guild_lead_only
jc 9f
KEY name
jc 9f
mov rbx, rax
mov rdi, rax
call name_ok
jc 9f
mov edi, 7190
or esi, -1
call bag_change
jc 9f
mov edi, SQL_guild_name + 1 | PAGE_OF << 8
mov rsi, 1 << 32 | 7190 << 16 | ACTED | SEE_PAGE
mov rdx, rbx
GO guild_tell
9: RET
END

FN guild_lead_only
cmp dword ptr [r15 + PLAYER_guild_grade], LEADER
jae 1f
BUBBLE guild_leader_only
stc
RET
1: clc
RET
END

FN guild_brew
mov ecx, [rip + now_s]
cmp ecx, [r15 + PLAYER_guild_until]
jae 1f
cmp edi, [r15 + PLAYER_guild_buff]
je 2f
1: stc
2: RET
END

FN use_guild_potion
call guild_lead_only
jc 9f
mov edi, SQL_guild_buff + 1 | MINE << 8
movzx edx, r12w
mov esi, edx
shl esi, 16
or esi, ACTED
bts rsi, 32
mov ecx, [rip + now_s]
add ecx, GUILD_HOURS
call guild_ask
9: RET
END

FN guild_call, rbx, r15
mov rbx, rdi
cmp dword ptr [r15 + PLAYER_guild_grade], OFFICER
jb 9f
cmp dword ptr [rbx + PLAYER_guild], 0
jne 8f
mov edi, QUOTA_request
call quota_check
jc 9f
mov rdi, rbx
call ignore_check
jc 9f
call my_id
mov [rbx + PLAYER_guild_by], eax
BUBBLE guild_asked, str [rbx+PLAYER_name]
xchg r15, rbx
call page_begin
lea rcx, [rbx + PLAYER_guild_name]
SHOW dlg_guild_ask, str [rbx+PLAYER_name], str rcx
call page_send
RET
8: BUBBLE guild_has, str [rbx+PLAYER_name]
9: RET
END

FN on_guild_join
xor edx, edx
xchg edx, [r15 + PLAYER_guild_by]
test edx, edx
jz 9f
mov esi, SQL_guild_join + 1
GO guild_act
9: RET
END

FN on_guild_say, rbx, rbp
mov rbx, rsi
cmp byte ptr [rsi], 0
je 8f
cmp dword ptr [r15 + PLAYER_guild], 0
je 7f
mov edi, QUOTA_message
call quota_check
jc 9f
mov rdi, rbx
call voice_tape
mov ebp, [r15 + PLAYER_guild]
lea rcx, [r15 + PLAYER_guild_name]
LINE guild_said, str rcx, str [r15+PLAYER_name], str rbx
mov rbx, rax
EACH qword ptr [rip + online]
cmp [r15 + PLAYER_guild], ebp
jne 1f
SAY me, console, str rbx, big 0
1: ENDEACH
9: RET
7: TELL guild_none
RET
8: RAW raw_line, at usage_guild
RET
END
