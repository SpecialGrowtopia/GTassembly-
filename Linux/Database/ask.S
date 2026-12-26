#include "core.inc"
#include "sql.inc"
#include "login.inc"

.equ KEY_FRESH, 86400000

INBOX data_inbox, 256
WORKER data_worker, data_inbox, data_open, 0, data_close

ROOM data_db, DB_SIZE

FN data_open
mov dword ptr [rip + data_db + DB_dial], 2
mov dword ptr [rip + data_db + DB_patience], 2
clc
RET
END

FN data_close
AT rdi, data_db
GO sql_close
END

FN ask_late
call time_ms
sub eax, [rbx + JOB_born]
mov ecx, ASK_AGE
cmp ecx, eax
mov eax, SQL_LOST
RET
END

FN ask_work, rbx, rbp
mov rbx, rdi
xor ebp, ebp
1: movzx esi, byte ptr [rbx + ASK_queries + rbp]
sub esi, 1
jb 2f
call ask_late
mov [rbx + JOB_status], eax
jc 2f
movzx esi, byte ptr [rbx + ASK_queries + rbp]
dec esi
AT rdi, data_db
lea rdx, [rbx + ASK_args]
lea rcx, [rbp + rbp * 2]
lea rcx, [rbx + rcx * 8 + ASK_answers]
call sql_ask
mov [rbx + JOB_status], eax
jc 2f
and dword ptr [rbx + JOB_status], 0
mov eax, [rip + data_db + DB_rows]
mov [rbx + ASK_rows + rbp * 4], eax
inc ebp
cmp ebp, ASK_MOST
jb 1b
2: clc
RET
END

FN ask_free, rbx, rbp
mov rbx, rdi
mov ebp, ASK_MOST
1: lea rax, [rbp + rbp * 2]
lea rdi, [rbx + rax * 8 + ASK_answers - BUF_SIZE]
call buf_free
dec ebp
jnz 1b
RET
END

FN login_ask
lea rcx, [rbx + LOGIN_row]
GO data_query
END

FN data_query, rbx
mov rbx, rcx
AT rdi, data_db
and qword ptr [rcx + BUF_used], 0
call sql_ask
jc 1f
mov eax, [rip + data_db + DB_rows]
mov rsi, [rbx + BUF_data]
1: RET
END

FN login_name_take
lodsq
mov [rbx + LOGIN_id], rax
lodsd
mov [rbx + LOGIN_name_size], eax
mov ecx, eax
lea rdi, [rbx + LOGIN_name]
cmp ecx, NAME_LIMIT
ja 1f
rep movsb
mov [rdi], cl
1: RET
END

FN login_work, rbx
mov rbx, rdi
call ask_late
jc 8f
cmp dword ptr [rbx + LOGIN_digest_size], 0
je 1f
mov esi, SQL_account_by_key
lea rdx, [rbx + LOGIN_digest_size]
call login_ask
jc 8f
test eax, eax
jz 1f
call login_name_take
sub rsp, 64
call clock_unix
mov rdi, rsp
stosq
lea rsi, [rbx + LOGIN_digest_size]
call login_put
sub rax, KEY_FRESH
stosq
mov esi, SQL_login_key_used
mov rdx, rsp
call login_ask
add rsp, 64
xor eax, eax
jmp 7f
1: mov esi, SQL_account_find
lea rdx, [rbx + LOGIN_key_size]
call login_ask
jc 8f
test eax, eax
jz 2f
call login_name_take
lodsd
mov ecx, eax
cmp eax, SECRET_LIMIT
jb 4f
xor ecx, ecx
jmp 4f
2: and qword ptr [rbx + LOGIN_id], 0
xor ecx, ecx
cmp byte ptr [rbx + LOGIN_signup], 0
jne 5f
3: AT rsi, secret_nobody
mov ecx, SECRET_LIMIT - 6
4: test ecx, ecx
jz 3b
5: mov [rbx + LOGIN_stored_size], ecx
lea rdi, [rbx + LOGIN_stored]
rep movsb
mov [rdi], cl
lea rdi, [rbx + LOGIN_row]
call buf_free
AT rax, secret_work
mov [rbx + JOB_work], rax
mov rdi, rbx
AT rsi, hash_inbox
call job_post
jc 6f
stc
RET
6: mov eax, LOGIN_BUSY
jmp 7f
8: mov eax, LOGIN_DOWN
7: mov rdi, rbx
GO login_home
END

FN login_home, rbx
mov rbx, rdi
mov [rbx + JOB_status], eax
lea rdi, [rbx + LOGIN_row]
call buf_free
lea rdi, [rbx + LOGIN_password]
mov esi, PASSWORD_LIMIT + 4
C OPENSSL_cleanse
clc
RET
END

FN login_finish, rbx, rbp
mov rbx, rdi
mov rbp, rsp
sub rsp, 304
call clock_unix
mov [rsp + 288], rax
cmp qword ptr [rbx + LOGIN_id], 0
jne 2f
mov rdi, rsp
lea rsi, [rbx + LOGIN_name_size]
call login_put
lea rsi, [rbx + LOGIN_key_size]
call login_put
lea rsi, [rbx + LOGIN_fresh_size]
call login_put
mov rax, [rsp + 288]
xor edx, edx
mov ecx, 1000
div rcx
mov [rdi], rax
mov esi, SQL_account_add
mov rdx, rsp
call login_ask
jnc 1f
mov eax, LOGIN_DOWN
cmp dword ptr [rip + data_db + DB_error], 1062
jne 9f
mov eax, LOGIN_TAKEN
jmp 9f
1: mov rax, [rip + data_db + DB_insert_id]
mov [rbx + LOGIN_id], rax
jmp 3f
2: cmp dword ptr [rbx + LOGIN_fresh_size], 0
je 3f
mov rdi, rsp
lea rsi, [rbx + LOGIN_fresh_size]
call login_put
mov rax, [rbx + LOGIN_id]
stosq
lea rsi, [rbx + LOGIN_stored_size]
call login_put
mov esi, SQL_account_rehash
mov rdx, rsp
call login_ask
3: cmp dword ptr [rbx + LOGIN_digest_size], 0
je 4f
mov rdi, rsp
lea rsi, [rbx + LOGIN_digest_size]
call login_put
mov rax, [rbx + LOGIN_id]
stosq
mov rax, [rsp + 288]
stosq
mov esi, SQL_login_key_add
mov rdx, rsp
call login_ask
mov rax, [rbx + LOGIN_id]
mov [rsp], rax
mov [rsp + 8], rax
mov esi, SQL_login_key_trim
mov rdx, rsp
call login_ask
4: xor eax, eax
9: mov rsp, rbp
mov rdi, rbx
GO login_home
END

FN login_put
mov ecx, [rsi]
add ecx, 4
rep movsb
RET
END
