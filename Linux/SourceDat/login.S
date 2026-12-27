#include "core.inc"
#include "login.inc"

.equ LOGON_PIECES, 18
.equ NUMBER_MOST, 0x7fffffff

CONST
.balign 4
open_reasons:
LINK login_account_unreadable
LINK login_storage_down
LINK login_busy

ROOM login_uuid, 40
ROOM spoilt_tokens, SPOILT*8
ROOM spoilt_next, 4

FN login_begin, rbx
KEYNUM protocol
jc 9f
test rax, rax
jle 9f
mov dword ptr [r15 + PLAYER_state], ON_WAIT
call device_read
KEY game_version
AT rsi, nothing
cmovnc rsi, rax
call client_choose
call client_set
KEY country
jc 1f
cmp byte ptr [rax + 2], 0
jne 1f
movzx edx, word ptr [rax]
or edx, 0x2020
lea ecx, [rdx - 'a']
cmp cl, 26
jae 1f
mov cl, dh
sub cl, 'a'
cmp cl, 26
jae 1f
mov [r15 + PLAYER_country], edx
1:
KEY ltoken
jc 3f
mov rdi, rax
GO token_login
3: cmp dword ptr [rip + piece_count], LOGON_PIECES
jb 8f
KEYNUM user
jc 4f
lea rcx, [rax - 1]
cmp rcx, NUMBER_MOST
jb 5f
4: GO name_login
5: mov ebx, eax
KEYNUM token
mov ecx, 0
cmovc rax, rcx
cmp rax, NUMBER_MOST
cmova rax, rcx
push rax
KEY UUIDToken
jc 6f
mov rsi, rax
AT rdi, login_uuid
call uuid_read
6: pop rsi
AT rdx, login_uuid
jnc 7f
xor edx, edx
test esi, esi
jz 8f
7: mov edi, ebx
mov ecx, [r15 + PLAYER_address]
call ticket_use
jc 8f
mov edi, ebx
GO account_want
8: GO login_refuse
9: RET
END

FN login_refuse
RAW raw_fail
GO player_drop
END

FN login_deny
RAW raw_line, str rsi
GO login_refuse
END

FN login_cancel, rbp
mov rbp, rsi
mov rdi, rbx
call login_home
mov rdi, rbx
call job_free
mov rsi, rbp
GO login_deny
END

FN token_spoil
mov ecx, [rip + spoilt_next]
inc dword ptr [rip + spoilt_next]
and ecx, SPOILT - 1
mov rdx, [rbx + LOGIN_digest]
AT r8, spoilt_tokens
mov [r8 + rcx * 8], rdx
RET
END

FN token_login, rbx, rbp
mov rbp, rdi
call login_new
jc 9f
mov rbx, rax
mov rdi, rax
mov rsi, rbp
call login_read
AT rsi, login_wrong
jc 8f
cmp byte ptr [rbx + LOGIN_signup], 0
je 1f
lea rdi, [rbx + LOGIN_name]
mov esi, [rbx + LOGIN_name_size]
call name_check
jc 6f
lea rdi, [rbx + LOGIN_password]
mov esi, [rbx + LOGIN_password_size]
call password_check
jc 6f
mov edi, [r15 + PLAYER_address]
call signup_take
jnc 1f
LINE login_signup_limit, num rax
7: mov rsi, rax
8: call login_cancel
RET
6: call token_spoil
jmp 7b
1: call login_check
9: RET
END

FN login_new
mov edi, LOGIN_SIZE - JOB_data
call job_new
jnc 1f
AT rsi, login_busy
call login_deny
stc
RET
1: mov ecx, [r15 + PLAYER_address]
mov [rax + JOB_note], rcx
AT rcx, login_work
mov [rax + JOB_work], rcx
AT rcx, login_done
mov [rax + JOB_done], rcx
RET
END

FN login_check
mov edi, [rbx + JOB_note]
lea rsi, [rbx + LOGIN_key]
mov edx, [rbx + LOGIN_key_size]
call guess_take
jnc 1f
LINE login_wait, num rax
mov rsi, rax
GO login_cancel
1: mov rdi, rbx
AT rsi, data_inbox
call job_post
jnc 2f
mov ecx, LOGIN_BUSY
call login_count
AT rsi, login_busy
GO login_cancel
2: RET
END

FN login_count
mov edi, [rbx + JOB_note]
lea rsi, [rbx + LOGIN_key]
mov edx, [rbx + LOGIN_key_size]
GO guess_end
END

FN name_login, rbx
KEY tankIDName
jc 8f
cmp byte ptr [rax], 0
je 8f
KEY tankIDPass
jc 8f
cmp byte ptr [rax], 0
je 8f
call login_new
jc 9f
mov rbx, rax
inc dword ptr [rax + JOB_note + 4]
KEY tankIDName
lea rdi, [rbx + LOGIN_name_size]
mov ecx, NAME_LIMIT
call login_text
jc 7f
KEY tankIDPass
lea rdi, [rbx + LOGIN_password_size]
mov ecx, PASSWORD_LIMIT
call login_text
jc 7f
mov rdi, rbx
call login_key
call login_check
RET
7: AT rsi, login_wrong
call login_cancel
RET
8: GO login_refuse
9: RET
END

FN login_text
lea rdx, [rdi + 4]
mov r8d, ecx
1: mov cl, [rax]
mov [rdx], cl
test cl, cl
jz 2f
inc rax
inc rdx
dec r8d
jns 1b
stc
RET
2: sub rdx, rdi
sub edx, 4
mov [rdi], edx
RET
END

FN login_done, rbx, rbp
mov rbx, rdi
mov ebp, [rbx + JOB_status]
mov ecx, ebp
call login_count
test r15, r15
jz 9f
test ebp, ebp
jnz 2f
mov edi, [rbx + LOGIN_id]
cmp dword ptr [rbx + JOB_note + 4], ebp
je 1f
GO account_want
1: mov esi, [r15 + PLAYER_address]
call ticket_new
jc 3f
mov rbp, rax
lea rsi, [rax + TICKET_uuid]
AT rdi, login_uuid
call uuid_put
LINE login_goal, str [rip+settings+SET_address], at login_uuid
lea rcx, [rbx + LOGIN_name]
mov edx, [rbx + LOGIN_id]
mov r8d, [rbp + TICKET_token]
SAY me, send_to_server, big [rip+settings+SET_port], big r8, big rdx, str rax, big 1, str rcx
9: RET
2: cmp ebp, LOGIN_BUSY
jae 4f
call token_spoil
AT rsi, login_wrong
cmp ebp, LOGIN_WRONG
je 5f
lea rax, [rbx + LOGIN_name]
LINE login_name_taken, str rax
mov rsi, rax
jmp 5f
4: AT rsi, login_storage_down
cmp ebp, LOGIN_DOWN
je 5f
3: AT rsi, login_busy
5: GO login_deny
END

FN account_ready, rbx, rbp
mov rbx, rdi
cmp dword ptr [r15 + PLAYER_state], ON_WAIT
jne 9f
test rdi, rdi
jnz 1f
sub esi, OPEN_DAMAGED
jb 8f
AT rdx, open_reasons
lea rdx, [rdx + rsi * 4]
FOLLOW rdx
mov rsi, rax
GO login_deny
8: GO login_refuse
1: mov rdi, rbx
call ban_check
jnc 2f
GO login_deny
2: xor ebp, ebp
mov rdx, [rbx + KEEP_present]
mov ecx, [r15 + PLAYER_index]
bts [rbx + KEEP_present], rcx
btr rdx, rcx
xor eax, eax
test rdx, rdx
setnz al
mov [r15 + PLAYER_replaced], eax
EACH rdx
or ebp, [r15 + PLAYER_greeted]
call player_drop
ENDEACH
mov [r15 + PLAYER_greeted], ebp
mov [r15 + PLAYER_account], rbx
call name_fit
mov rdi, rbx
call score_roll
xor edi, edi
call look_count
call worn_mark
call taped_check
call logon_accept
call device_check
GO keep_now
9: RET
END

FN account_leave
xor eax, eax
xchg rax, [r15 + PLAYER_account]
mov ecx, [r15 + PLAYER_index]
btr [rax + KEEP_present], rcx
RET
END
