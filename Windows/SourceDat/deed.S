#include "core.inc"
#include "sql.inc"
#include "login.inc"
#include "deed.inc"

.equ GIVE_MOST, 2000000000
.equ GEMS_MOST, 1 << 53
.equ HOURS_MOST, 876000
.equ HOUR, 3600
.equ DAY, 86400

ROOM span_text, 32

FN span
AT rdi, span_text
mov rax, FOREVER
AT rsi, span_forever
cmp rcx, rax
jae 1f
sub rcx, [rip + now_s]
mov eax, 0
cmovs rcx, rax
mov r9d, HOUR
mov r10d, 60
AT rsi, span_hours
cmp rcx, DAY
jb 2f
mov r9d, DAY
mov r10d, HOUR
AT rsi, span_days
2: lea rax, [rcx + r10 - 1]
xor edx, edx
div r9
mov ecx, eax
mov eax, edx
xor edx, edx
div r10d
1: lea r8, [rdi + 31]
FILL , num rcx, num rax
AT rax, span_text
RET
END

FN ban_line
mov rcx, [rdi + ACCOUNT_banned_until]
add rdi, ACCOUNT_ban_reason
AT rax, ban_no_reason
cmp byte ptr [rdi], 0
cmovne rax, rdi
push rax
call span
pop rcx
LINE ban_told, str rax, str rcx
RET
END

FN ban_check
mov rax, [rip + now_s]
cmp rax, [rdi + ACCOUNT_banned_until]
jnc 1f
call ban_line
mov rsi, rax
stc
1: RET
END

FN nuke_check, rbx
mov rbx, rdi
mov rax, [rip + now_s]
cmp rax, [rbx + PLACE_head + WORLDHEAD_nuked_until]
jnc 1f
mov edi, CAN_NUKE
call can
jnc 1f
mov rcx, [rbx + PLACE_head + WORLDHEAD_nuked_until]
call span
lea rcx, [rbx + PLACE_name]
LINE nuke_told, str rcx, str rax
mov rsi, rax
stc
1: RET
END

FN deed_until
mov eax, [r12 + DEEDROW_act]
test eax, eax
jz 3f
push rax
call can
pop rax
mov rcx, [rbp + DEED_number]
jnc 1f
test rcx, rcx
cmovz rcx, rax
cmp rcx, BAN_SHORT_HOURS
AT rsi, deed_too_long
ja 4f
1: cmp rcx, HOURS_MOST
AT rsi, deed_hours
ja 4f
mov rax, FOREVER
test rcx, rcx
jz 3f
imul rax, rcx, HOUR
add rax, [rip + now_s]
3: clc
RET
4: TELL , num BAN_SHORT_HOURS
stc
RET
END

FN deed_wrong
lea rcx, [r12 + DEEDROW_help]
FOLLOW rcx
SAY me, console, str rax, big 0
stc
RET
END

FN deed_gems
mov dword ptr [rbp + DEED_item], GEM_ITEM
GO deed_goods
END

FN deed_goods, r13, r14
mov edi, [rbp + DEED_item]
mov rcx, [rbp + DEED_number]
cmp rcx, GIVE_MOST
ja 8f
lea eax, [rdi - 2]
mov edx, [rip + item_count]
sub edx, 2
cmp eax, edx
jae 8f
AT rax, item_keep
AT rdx, find_refused
call item_allowed
jc 9f
mov esi, [rbp + DEED_item]
lea rdi, [rbx + ACCOUNT_purse]
mov rax, [rdi + PURSE_gems]
mov r13, GEMS_MOST
cmp esi, GEM_ITEM
je 1f
call purse_count
mov r13d, STACK_MAX
1: mov r14, rax
mov rcx, [rbp + DEED_number]
mov edx, [r12 + DEEDROW_act]
test edx, edx
jz 3f
jns 2f
neg rcx
2: add rcx, rax
xor eax, eax
test rcx, rcx
cmovs rcx, rax
3: cmp rcx, r13
cmova rcx, r13
mov r13, rcx
sub rcx, r14
mov [rbp + DEED_number], rcx
jz 7f
mov esi, [rbp + DEED_item]
lea rdi, [rbx + ACCOUNT_purse]
cmp esi, GEM_ITEM
jne 4f
mov [rdi + PURSE_gems], r13
TOUCH rbx
jmp 5f
4: push rcx
push rsi
mov [rsp + 4], ecx
mov rsi, rsp
mov edx, 1
AT rcx, purse_first
call purse_try
pop rcx
pop rcx
jc 6f
lea rdi, [rbx + ACCOUNT_purse]
AT rsi, purse_first
call purse_take
5: EACH qword ptr [rbx + KEEP_present]
mov edi, [rbp + DEED_item]
mov esi, [rbp + DEED_number]
cmp edi, GEM_ITEM
cmove esi, edi
call bag_tell
ENDEACH
mov rdi, rbx
call profile_check
call keep_now
mov eax, [rbp + DEED_item]
ITEM_NAME rax
lea rdx, [rbx + ACCOUNT_name]
AT rsi, goods_given
mov rcx, [rbp + DEED_number]
test rcx, rcx
jns 10f
neg rcx
AT rsi, goods_taken
10: TELL , str rdx, big rcx, str rax, big r13
clc
RET
6: lea rdx, [rbx + ACCOUNT_name]
TELL goods_crowded, str rdx
stc
RET
7: mov eax, [rbp + DEED_item]
ITEM_NAME rax
lea rdx, [rbx + ACCOUNT_name]
TELL goods_same, str rdx, big r13, str rax
stc
RET
8: call deed_wrong
9: RET
END

FN deed_mark
mov byte ptr [rbx + ACCOUNT_marked], 1
GO deed_keep
END

FN deed_keep
TOUCH rbx
GO keep_now
END

FN deed_line
cmp dword ptr [r12 + DEEDROW_act], 0
cmove rsi, rdi
push rsi
call span
mov rdx, rax
mov rdi, rbx
call keep_label
pop rsi
mov rcx, [r15 + PLAYER_account]
add rcx, ACCOUNT_name
LINE , str rax, str rcx, str rdx
RET
END

FN deed_ban
mov edi, CAN_BAN_LONG
call deed_until
jc 1f
mov [rbx + ACCOUNT_banned_until], rax
lea rsi, [rbp + DEED_text]
lea rdi, [rbx + ACCOUNT_ban_reason]
lea r8, [rdi + BAN_REASON - 1]
call fill
call deed_mark
EACH qword ptr [rbx + KEEP_present]
mov rdi, rbx
call ban_line
mov rsi, rax
call login_deny
ENDEACH
mov rcx, [rbx + ACCOUNT_banned_until]
AT rsi, staff_banned
AT rdi, staff_unbanned
call deed_line
call staff_hear
clc
1: RET
END

FN deed_mute
mov edi, CAN_MUTE_LONG
call deed_until
jc 1f
mov [rbx + ACCOUNT_profile + PROFILE_muted_until], rax
call deed_keep
EACH qword ptr [rbx + KEEP_present]
call taped_check
mov rcx, [rbx + ACCOUNT_profile + PROFILE_muted_until]
AT rsi, mute_told
AT rdi, unmute_told
call deed_line
SAY me, console, str rax, big 0
HEAR me, already_used
ENDEACH
mov rcx, [rbx + ACCOUNT_profile + PROFILE_muted_until]
AT rsi, staff_muted
AT rdi, staff_unmuted
call deed_line
SAY me, console, str rax, big 0
clc
1: RET
END

FN deed_nuke
mov edi, CAN_NUKE
call deed_until
jc 1f
mov [rbx + PLACE_head + WORLDHEAD_nuked_until], rax
call deed_keep
EACH qword ptr [rbx + KEEP_present]
mov rdi, rbx
call nuke_check
jnc 2f
SAY me, console, str rsi, big 0
HEAR me, bigboom
call on_quit_to_exit
2: ENDEACH
mov rcx, [rbx + PLACE_head + WORLDHEAD_nuked_until]
AT rsi, staff_nuked
AT rdi, staff_unnuked
call deed_line
call staff_hear
clc
1: RET
END

FN player_of
bsf rcx, [rdi + KEEP_present]
jz 1f
imul eax, ecx, PLAYER_SIZE
AT rcx, players
add rax, rcx
mov rcx, [rax + PLAYER_world]
1: RET
END

FN deed_kick
mov rdi, rbx
call player_of
lea rax, [rbx + ACCOUNT_name]
jz 1f
test rcx, rcx
jz 1f
EACH qword ptr [rbx + KEEP_present]
TELL kick_told
call on_quit_to_exit
ENDEACH
lea rax, [rbx + ACCOUNT_name]
TELL kick_done, str rax
clc
RET
1: TELL kick_absent, str rax
stc
RET
END

FN deed_role
mov edi, [rbp + DEED_number]
mov rcx, [r15 + PLAYER_account]
cmp dil, [rcx + ACCOUNT_role]
jae 1f
mov [rbx + ACCOUNT_role], dil
call deed_mark
EACH qword ptr [rbx + KEEP_present]
mov eax, [rbp + DEED_number]
call role_name
TELL role_told, str rax
call name_send
ENDEACH
mov eax, [rbp + DEED_number]
call role_name
lea rdx, [rbx + ACCOUNT_name]
TELL role_done, str rdx, str rax
clc
RET
1: TELL role_high
stc
RET
END

FN deed_alias
lea rdi, [rbp + DEED_text]
C strlen
cmp eax, NAME_SHOWN
AT rsi, alias_long
jae 8f
lea rdi, [rbp + DEED_text]
AT rsi, alias_letters
mov ecx, [r12 + DEEDROW_act]
2: mov al, [rdi]
inc rdi
cmp al, '|'
je 8f
cmp ax, 32 << 8 | 32
je 8f
mov ah, al
cmp al, '`'
jne 3f
test ecx, ecx
jz 8f
3: test al, al
jnz 2b
1: imul ecx, ecx, NAME_SHOWN
lea rdi, [rbx + rcx + ACCOUNT_profile + PROFILE_fakename]
lea rsi, [rbp + DEED_text]
mov ecx, NAME_SHOWN
rep movsb
call deed_keep
EACH qword ptr [rbx + KEEP_present]
call name_fit
call name_send
ENDEACH
mov eax, [r12 + DEEDROW_act]
AT rsi, alias_done
AT rcx, title_done
test eax, eax
cmovnz rsi, rcx
AT rdx, alias_none
lea rcx, [rbp + DEED_text]
cmp byte ptr [rcx], 0
cmove rcx, rdx
lea rax, [rbx + ACCOUNT_name]
TELL , str rax, str rcx
clc
RET
8: TELL
stc
RET
END

FN deed_level
mov rax, [rbp + DEED_number]
lea rcx, [rax - 1]
cmp rcx, LEVEL_MAX
jae 1f
mov [rbx + ACCOUNT_level], ax
and dword ptr [rbx + ACCOUNT_xp], 0
call deed_keep
EACH qword ptr [rbx + KEEP_present]
TELL level_told, num [rbp+DEED_number]
test r14, r14
jz 2f
call country_send
call rewards_give
2: ENDEACH
lea rax, [rbx + ACCOUNT_name]
TELL level_done, str rax, num [rbp+DEED_number]
clc
RET
1: GO deed_wrong
END

FN deed_wear
mov edi, [rbp + DEED_item]
mov rsi, rbx
call clothes_turn
mov [rbp + DEED_number], rax
AT rsi, wear_none
jc 1f
call keep_now
EACH qword ptr [rbx + KEEP_present]
mov edi, [rbp + DEED_number]
mov esi, [rbp + DEED_item]
call clothes_told
ENDEACH
AT rsi, wear_on
AT rcx, wear_off
cmp dword ptr [rbp + DEED_number], 0
cmove rsi, rcx
clc
1: pushfq
mov eax, [rbp + DEED_item]
ITEM_NAME rax
lea rdx, [rbx + ACCOUNT_name]
TELL , str rdx, str rax
popfq
RET
END

FN deed_panel
mov eax, [rbp + DEED_number]
mov [rbp + DEED_view], eax
stc
RET
END

FN deed_name
lea rdi, [rbp + DEED_text]
mov esi, [rbp + DEED_uid]
mov edx, [rbp + DEED_view]
AT rcx, deed_named
call name_ask
jc 1f
or dword ptr [rbp + DEED_view], -1
RET
1: SAY me, console, str rsi, big 0
stc
RET
END

FN name_ask, rbx, rbp, r12, r13
mov rbx, rdi
mov ebp, edx
mov r12d, esi
push rcx
C strlen
mov r13d, eax
mov rdi, rbx
mov esi, eax
call name_check
pop rdx
mov rsi, rax
jc 9f
mov edi, 4 * 4 + 2 * DEED_NAME_MOST
mov esi, SQL_account_rename + 1
call ask_new
jc 7f
push rax
mov [rax + JOB_note], rbp
lea rdi, [rax + ASK_args]
mov eax, r13d
stosd
mov rsi, rbx
mov ecx, eax
rep movsb
stosd
mov rsi, rbx
mov ecx, eax
call key_fold
mov eax, r12d
stosq
pop rdi
call ask_send
jnc 9f
7: AT rsi, login_storage_down
stc
9: RET
END

FN deed_named, rbx, rbp, r12
mov rbp, rdi
mov r12d, [rbp + ASK_args]
mov byte ptr [rbp + r12 + ASK_args + 4], 0
xor ebx, ebx
AT rsi, login_storage_down
mov eax, [rbp + JOB_status]
test eax, eax
jz 1f
cmp eax, SQL_NEVER
jne 5f
lea rcx, [rbp + ASK_args + 4]
LINE name_taken, str rcx
mov rsi, rax
jmp 5f
1: mov edi, [rbp + r12 * 2 + ASK_args + 8]
call account_near
jc 4f
mov rbx, rax
mov [rbx + ACCOUNT_name_size], r12b
lea rsi, [rbp + ASK_args + 4]
lea rdi, [rbx + ACCOUNT_name]
lea ecx, [r12 + 1]
rep movsb
EACH qword ptr [rbx + KEEP_present]
call name_fit
call name_send
lea rax, [rbx + ACCOUNT_name]
TELL name_told, str rax
ENDEACH
4: test r15, r15
jz 9f
lea rax, [rbp + ASK_args + 4]
TELL name_done, str rax
jmp 6f
5: test r15, r15
jz 9f
SAY me, console, str rsi, big 0
6: test rbx, rbx
jz 9f
mov rdi, rbp
call ask_free
mov rdi, rbx
mov esi, [rbp + JOB_note]
test esi, esi
js 8f
GO panel_show
9: mov rdi, rbp
GO ask_free
8: RET
END
