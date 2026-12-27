#include "core.inc"
#include "sql.inc"
#include "button.inc"

.equ BOND_FRIENDS, 3
.equ BOND_ASKED, 2

.equ SHOW_NOTHING, 0
.equ SHOW_SHORT, 1
.equ SHOW_FULL, 2

STRUCT TIE
F uid, 8
F friend, 8
F ignored, 8
F name_size
F name, 0
ENDS

CONST
.balign 4
friend_words:
BUTTON add, bond_named, BOND_REQUEST
BUTTON accept, bond_named, BOND_ACCEPT
BUTTON decline, bond_named, BOND_DECLINE
BUTTON remove, bond_named, BOND_REMOVE
BUTTON list, friends_short
friend_buttons:
BUTTON friend_all, friends_full
BUTTON all_friends, friends_full
BUTTON friends_options, system_later
BUTTON back, on_social
friend_buttons_end:
bond_buttons:
BUTTON accept, bond_start, BOND_ACCEPT, SHOW_SHORT
BUTTON decline, bond_start, BOND_DECLINE, SHOW_SHORT
BUTTON remove, bond_start, BOND_REMOVE, SHOW_FULL
BUTTON unignore, bond_start, BOND_HEAR, SHOW_FULL
bond_buttons_end:
bond_answers:
LINK friend_sent
LINK friend_added
LINK friend_declined
LINK friend_removed
LINK ignore_added
LINK ignore_removed
LINK friend_already
LINK friend_still_waiting
LINK friend_no_request
LINK friend_not_listed
LINK player_unknown
LINK friend_with_self
LINK friend_refused
LINK friend_list_full
LINK friend_waiting_full
LINK ignore_full

ROOM tie_text, 80

FN account_near
push rdi
call shelf_blank
pop rdi
mov [rip + shelf_key + 4], edi
call shelf_find
jc 1f
cmp qword ptr [rax + KEEP_pack], 1
1: RET
END

FN tie_find
mov rax, [rdi + ACCOUNT_bonds + BUF_data]
mov rdx, [rdi + ACCOUNT_bonds + BUF_used]
add rdx, rax
1: cmp rax, rdx
jae 2f
cmp [rax + TIE_uid], esi
je 3f
mov ecx, [rax + TIE_name_size]
lea rax, [rax + rcx + TIE_name]
jmp 1b
2: stc
3: RET
END

FN ignores
call tie_find
cmc
jnc 1f
cmp dword ptr [rax + TIE_ignored], 1
cmc
1: RET
END

FN ignore_check
mov rcx, [r15 + PLAYER_account]
mov esi, [rcx + ACCOUNT_id]
mov rdi, [rdi + PLAYER_account]
GO ignores
END

FN tie_keep, rbx, rbp, r12, r13
mov ebp, esi
mov r12d, edx
mov r13, rcx
push r8
call account_near
jc 2f
mov rbx, rax
mov rdi, rax
mov esi, ebp
call tie_find
jc 1f
mov ecx, [rax + TIE_name_size]
add ecx, TIE_name
lea rsi, [rax + rcx]
mov rdi, rax
sub [rbx + ACCOUNT_bonds + BUF_used], rcx
mov rcx, rdx
sub rcx, rsi
rep movsb
1: test r12d, r12d
jz 2f
lea rdi, [rbx + ACCOUNT_bonds]
mov esi, [rsp]
add esi, TIE_name
call buf_room
jc 2f
mov [rax + TIE_uid], rbp
movzx ecx, r12b
mov [rax + TIE_friend], rcx
shr r12d, 8
mov [rax + TIE_ignored], r12
mov ecx, [rsp]
mov [rax + TIE_name_size], ecx
lea rdi, [rax + TIE_name]
mov rsi, r13
rep movsb
sub rdi, rax
add [rbx + ACCOUNT_bonds + BUF_used], rdi
2: pop r8
RET
END

FN bond_start, rbx, rbp, r12, r13
mov ebx, edi
mov ebp, esi
mov r12, rdx
mov r13d, ecx
mov edi, BOND_SIZE - JOB_data
call job_new
jc 4f
mov rdi, rax
AT rcx, bond_work
mov [rdi + JOB_work], rcx
AT rcx, bond_done
mov [rdi + JOB_done], rcx
mov [rdi + JOB_note], r13
mov rcx, [r15 + PLAYER_account]
mov ecx, [rcx + ACCOUNT_id]
mov [rdi + BOND_me], rcx
mov [rdi + BOND_other], rbp
mov [rdi + BOND_act], ebx
xor ecx, ecx
mov [rdi + BOND_key + 71], cl
test ebp, ebp
jnz 3f
1: mov al, [r12 + rcx]
mov [rdi + rcx + BOND_key], al
test al, al
jz 3f
sub al, 'A'
cmp al, 26
jae 2f
or byte ptr [rdi + rcx + BOND_key], 32
2: inc ecx
cmp ecx, 71
jb 1b
3: mov [rdi + BOND_key_size], ecx
mov byte ptr [rdi + rcx + BOND_key], 0
mov rbx, rdi
AT rsi, data_inbox
call job_post
jnc 5f
mov rdi, rbx
call job_free
4: TELL login_storage_down
5: RET
END

FN bond_done, rbx, rbp, r12
mov rbx, rdi
AT rsi, login_storage_down
cmp dword ptr [rbx + JOB_status], 0
jne 8f
mov ebp, [rbx + BOND_result]
mov eax, [rbx + BOND_name_size]
lea r12, [rbx + BOND_name]
mov byte ptr [r12 + rax], 0
lea rax, [rbx + BOND_key]
cmp ebp, BOND_UNKNOWN
cmove r12, rax
cmp ebp, BOND_NOTHING
jae 1f
mov edi, [rbx + BOND_me]
mov esi, [rbx + BOND_other]
movzx edx, word ptr [rbx + BOND_mine]
mov rcx, r12
mov r8d, [rbx + BOND_name_size]
call tie_keep
mov edi, [rbx + BOND_me]
call account_near
jc 1f
lea rcx, [rax + ACCOUNT_name]
movzx r8d, byte ptr [rax + ACCOUNT_name_size]
mov edi, [rbx + BOND_other]
mov esi, [rbx + BOND_me]
movzx edx, word ptr [rbx + BOND_theirs]
call tie_keep
1: test r15, r15
jz 9f
cmp ebp, BOND_ADDED
ja 3f
mov edi, [rbx + BOND_other]
call player_find
jc 3f
push rax
AT rsi, friend_received
AT rcx, friend_accepted
cmp ebp, BOND_ADDED
cmove rsi, rcx
LINE , str [r15+PLAYER_name]
mov rcx, [rsp]
SAY_TO rcx, console, str rax, big 0
pop rcx
HEAR_TO rcx, friend_beep
3: AT rcx, bond_answers
lea rcx, [rcx + rbp * 4 - 4]
FOLLOW rcx
mov rsi, rax
cmp dword ptr [rbx + BOND_act], BOND_IGNORE
jb 5f
AT rax, ignore_self
cmp ebp, BOND_SELF
cmove rsi, rax
AT rax, ignore_not_listed
cmp ebp, BOND_UNLISTED
cmove rsi, rax
AT rax, ignore_added
cmp ebp, BOND_ALREADY
cmove rsi, rax
5: TELL , str r12
mov edi, [rbx + JOB_note]
dec edi
js 9f
GO friends_show
8: test r15, r15
jz 9f
TELL
9: RET
END

FN bond_named, rbx, rbp
mov rbx, rsi
movzx ebp, dil
AT rcx, usage_friend
cmp byte ptr [rsi], 0
je 2f
cmp ebp, BOND_REQUEST
jne 1f
mov edi, QUOTA_request
call quota_check
jc 3f
1: mov edi, ebp
xor esi, esi
mov rdx, rbx
xor ecx, ecx
GO bond_start
2: RAW raw_line, str rcx
3: RET
END

FN on_friend, rbx, rbp
call word_cut
mov rbp, rax
AT rbx, friend_words
AT r9, friend_buttons
mov r8d, BUTTON_SIZE
call row_find
jc 1f
mov edi, QUOTA_social
call quota_check
jc 2f
movzx edi, byte ptr [rbx + 8]
mov rsi, rbp
add rbx, 4
FOLLOW rbx
GO rax
1: RAW raw_line, at usage_friend
2: RET
END

FN on_ignore
mov edi, BOND_IGNORE
AT rcx, usage_ignore
GO ignore_named
END

FN on_unignore
mov edi, BOND_HEAR
AT rcx, usage_unignore
GO ignore_named
END

FN ignore_named, rbx, rbp
mov rbx, rsi
mov ebp, edi
cmp byte ptr [rsi], 0
je 1f
mov edi, QUOTA_social
call quota_check
jc 2f
mov rdx, rbx
mov edi, ebp
xor esi, esi
xor ecx, ecx
GO bond_start
1: RAW raw_line, str rcx
2: RET
END

FN friend_ask, rbx
mov rcx, [rdi + PLAYER_account]
mov ebx, [rcx + ACCOUNT_id]
mov edi, QUOTA_request
call quota_check
jc 1f
mov edi, BOND_REQUEST
mov esi, ebx
xor ecx, ecx
GO bond_start
1: RET
END

FN ignore_flip, rbx
mov rcx, [rdi + PLAYER_account]
mov ebx, [rcx + ACCOUNT_id]
mov edi, QUOTA_social
call quota_check
jc 1f
mov rdi, [r15 + PLAYER_account]
mov esi, ebx
call ignores
mov edi, BOND_IGNORE
adc edi, 0
mov esi, ebx
xor ecx, ecx
GO bond_start
1: RET
END

FN report_send, rbx
mov rbx, rdi
mov edi, QUOTA_request
call quota_check
jc 1f
lea rdx, [r14 + PLACE_name]
LOG info, player_report, str [r15+PLAYER_name], str [rbx+PLAYER_name], str rdx
lea rdx, [r14 + PLACE_name]
LINE staff_report, str [r15+PLAYER_name], str [rbx+PLAYER_name], str rdx
call staff_hear
TELL player_reported, str [rbx+PLAYER_name]
1: RET
END

FN friends_walk, rbx, rbp, r12, r13
mov r12, rdi
xor r13d, r13d
mov rcx, [r15 + PLAYER_account]
mov rbx, [rcx + ACCOUNT_bonds + BUF_data]
mov rbp, [rcx + ACCOUNT_bonds + BUF_used]
add rbp, rbx
1: cmp rbx, rbp
jae 3f
mov ecx, [rbx + TIE_name_size]
lea rsi, [rbx + TIE_name]
AT rdi, tie_text
mov eax, 79
cmp ecx, eax
cmova ecx, eax
rep movsb
mov [rdi], cl
xor eax, eax
cmp dword ptr [rbx + TIE_friend], BOND_FRIENDS
jne 2f
mov edi, [rbx + TIE_uid]
call player_find
mov ecx, 0
cmovc rax, rcx
2: cmp dword ptr [rbx + TIE_friend], BOND_FRIENDS
call r12
mov ecx, [rbx + TIE_name_size]
lea rbx, [rbx + rcx + TIE_name]
jmp 1b
3: mov eax, r13d
RET
END

FN tie_count
jne 1f
add r13d, 0x10000
test rax, rax
jz 1f
inc r13d
1: RET
END

FN tie_online
jne 1f
test rax, rax
jz 1f
mov rcx, [rax + PLAYER_world]
test rcx, rcx
jz 2f
mov edx, [rcx + LIVE_jams]
add rcx, PLACE_name
AT rax, jam_hidden_name
test dl, JAM_SIGNAL
cmovnz rcx, rax
SHOW dlg_friends_world, at tie_text, str rcx
jmp 3f
2: SHOW dlg_friends_menu, at tie_text
3: GO tie_remove
1: RET
END

FN tie_offline
jne 1f
test rax, rax
jnz 1f
SHOW dlg_friends_offline, at tie_text
GO tie_remove
1: RET
END

FN tie_remove
cmp byte ptr [rip + friends_wide], 0
je 1f
SHOW dlg_friends_remove, num [rbx+TIE_uid], at tie_text
1: RET
END

FN tie_asked
cmp dword ptr [rbx + TIE_friend], BOND_ASKED
jne 2f
test r13d, r13d
jnz 1f
SHOW dlg_friends_requests
1: inc r13d
SHOW dlg_friends_request, at tie_text, num [rbx+TIE_uid]
2: RET
END

FN tie_ignored
cmp dword ptr [rbx + TIE_ignored], 0
je 2f
test r13d, r13d
jnz 1f
SHOW dlg_friends_ignored
1: inc r13d
SHOW dlg_friends_unignore, at tie_text, num [rbx+TIE_uid]
2: RET
END

.macro TIE_TELL name, sound
FN \name
jne 1f
test rax, rax
jz 1f
push rax
SAY_TO rax, console, at line_text, big 0
pop rax
HEAR_TO rax, \sound
1: RET
END
.endm
TIE_TELL tie_notice, friend_logon
TIE_TELL tie_gone, friend_logoff

FN friends_arrive
cmp dword ptr [r15 + PLAYER_greeted], 0
jne 1f
inc dword ptr [r15 + PLAYER_greeted]
LINE friend_logged_on, str [r15+PLAYER_name]
AT rdi, tie_notice
call friends_walk
1: AT rdi, tie_count
call friends_walk
movzx eax, ax
RET
END

FN friends_leave
cmp dword ptr [r15 + PLAYER_greeted], 0
je 1f
mov rax, [r15 + PLAYER_account]
popcnt rax, [rax + KEEP_present]
cmp eax, 1
ja 1f
LINE friend_logged_off, str [r15+PLAYER_name]
AT rdi, tie_gone
GO friends_walk
1: RET
END

FN friends_short
xor edi, edi
GO friends_show
END

FN friends_full
mov edi, 1
GO friends_show
END

FN friends_show
mov [rip + friends_wide], edi
call page_begin
AT rdi, tie_count
call friends_walk
movzx ecx, ax
shr eax, 16
push rcx
SHOW dlg_friends, num rcx, num rax
pop rcx
test ecx, ecx
jnz 1f
SHOW dlg_friends_quiet
1: AT rdi, tie_online
call friends_walk
AT rdi, tie_asked
call friends_walk
cmp byte ptr [rip + friends_wide], 0
jne 2f
SHOW dlg_friends_all
jmp 3f
2: AT rdi, tie_offline
call friends_walk
AT rdi, tie_ignored
call friends_walk
SHOW dlg_friends_refresh
3: SHOW dlg_friends_end
GO page_send
END

FN on_social
call page_begin
SHOW dlg_social
GO page_send
END

FN on_social_button
KEY button
jc 1f
mov al, [rax + 4]
cmp al, 'f'
jne 2f
GO friends_short
2: cmp al, 'g'
jne 3f
GO guild_open
3: GO system_later
1: RET
END

FN on_friends_button, rbx, rbp
KEY button
jc 9f
mov rsi, rax
cmp byte ptr [rax], 0
je 9f
AT rbx, friend_buttons
AT r9, friend_buttons_end
mov r8d, BUTTON_SIZE
call row_find
jnc 3f
mov rbp, rsi
1: mov al, [rbp]
inc rbp
test al, al
jz 9f
cmp al, '_'
jne 1b
mov byte ptr [rbp - 1], 0
AT rbx, bond_buttons
AT r9, bond_buttons_end
call row_find
jc 9f
mov rsi, rbp
call number_read
jc 9f
mov rbp, rax
dec rax
cmp rax, 0x7ffffffe
ja 9f
mov edi, QUOTA_social
call quota_check
jc 9f
movzx edi, byte ptr [rbx + 8]
movzx ecx, byte ptr [rbx + 9]
mov esi, ebp
GO bond_start
3: add rbx, 4
FOLLOW rbx
GO rax
9: RET
END

ZERO
.balign 4
friends_wide: .long 0
FN friend_is
call tie_find
jc 1f
cmp dword ptr [rax + TIE_friend], 3
1: RET
END
