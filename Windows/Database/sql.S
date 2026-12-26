#include "core.inc"

CONST
.set QUERY_TEXTS, 1
query_texts:
#include "sql.inc"

lost_errors:
.short 1053, 1152, 1154, 1155, 1156, 1158, 1159, 1160, 1161, 1184, 1243, 1927
later_errors:
.short 1205, 1213, 1020, 1021, 1026, 1030, 1114, 1037, 1041, 1206
.short 1040, 1203, 1226, 1290, 1836, 1317, 1969
.short 1036, 1054, 1142, 1143, 1146, 1194, 1195, 1932
errors_end:

.balign 4
options:
.long 0, DB_dial
.long 11, DB_patience
.long 12, DB_patience
.long 0x103, session_setup - options
.long 0x107, charset - options
.long 0x115, disabled - options
.long 0x126, disabled - options
options_end:
session_setup: .asciz "SET SESSION sql_mode='STRICT_TRANS_TABLES,NO_ENGINE_SUBSTITUTION', innodb_lock_wait_timeout=10"
charset: .asciz "utf8mb4"
create_database: .ascii "CREATE DATABASE IF NOT EXISTS "
create_database_end:
disabled: .long 0

FN buf_room, rbx, rbp
mov rbx, rdi
mov ebp, esi
add rbp, [rbx + BUF_used]
mov rax, [rbx + BUF_data]
cmp rbp, [rbx + BUF_room]
jbe 1f
mov rdi, rax
lea rsi, [rbp + rbp + 1024]
C realloc
test rax, rax
stc
jz 2f
mov [rbx + BUF_data], rax
lea rcx, [rbp + rbp + 1024]
mov [rbx + BUF_room], rcx
1: add rax, [rbx + BUF_used]
clc
2: RET
END

FN buf_put, rbx, rbp, r12
mov rbx, rdi
mov r12, rsi
mov ebp, edx
mov esi, edx
call buf_room
jc 1f
mov rdi, rax
mov rsi, r12
mov ecx, ebp
add [rbx + BUF_used], rcx
rep movsb
1: RET
END

FN buf_free, rbx
mov rbx, rdi
mov rdi, [rbx + BUF_data]
C free
xor eax, eax
mov [rbx + BUF_data], rax
mov [rbx + BUF_used], rax
mov [rbx + BUF_room], rax
RET
END

FN sql_close, rbx, rbp
mov rbx, rdi
mov ebp, QUERIES
1: xor edi, edi
xchg rdi, [rbx + DB_statements + rbp * 8 - 8]
test rdi, rdi
jz 2f
C mysql_stmt_close
2: dec ebp
jnz 1b
xor edi, edi
xchg rdi, [rbx + DB_handle]
test rdi, rdi
jz 3f
C mysql_close
3: RET
END

FN sql_failed, rbx, rbp
mov rbx, rdi
mov rdi, [rbx + DB_handle]
C mysql_errno
mov ecx, 1041
test eax, eax
cmovz eax, ecx
mov ebp, eax
mov [rbx + DB_error], eax
mov rdi, [rbx + DB_handle]
C mysql_error
mov rsi, rax
lea rdi, [rbx + DB_message]
mov ecx, 256
1: lodsb
stosb
test al, al
loopnz 1b
mov byte ptr [rdi], 0
cmp ebp, 1062
mov eax, SQL_NEVER
je 6f
lea rax, [rbx + DB_message]
LOG warn, store_trouble, str rax, num rbp
lea eax, [rbp - 2000]
cmp eax, 100
jb 5f
AT rdx, lost_errors
2: cmp bp, [rdx]
je 3f
add rdx, 2
AT rcx, errors_end
cmp rdx, rcx
jb 2b
mov ebp, SQL_NEVER
jmp 4f
3: AT rcx, later_errors
mov ebp, SQL_LATER
cmp rdx, rcx
jae 4f
5: mov ebp, SQL_LOST
mov rdi, rbx
call sql_close
4: mov eax, [rbx + DB_wait]
add eax, eax
mov ecx, 1000
cmp eax, ecx
cmovb eax, ecx
mov ecx, 8000
cmp eax, ecx
cmova eax, ecx
mov [rbx + DB_wait], eax
call time_ms
mov ecx, [rbx + DB_wait]
add rax, rcx
mov [rbx + DB_retry_at], rax
mov eax, ebp
6: stc
RET
END

FN sql_open, rbx, rbp, r12
mov rbx, rdi
xor edi, edi
C mysql_init
mov [rbx + DB_handle], rax
mov r12, rax
test rax, rax
mov eax, SQL_LATER
stc
jz 6f
AT rbp, options
1: movzx esi, byte ptr [rbp]
mov edx, [rbp + 4]
AT rax, options
cmp byte ptr [rbp + 1], 0
cmove rax, rbx
add rdx, rax
mov rdi, r12
C mysql_options
add rbp, 8
AT rax, options_end
cmp rbp, rax
jb 1b
mov rdi, r12
mov rsi, [rip + settings + SET_database_host]
mov rdx, [rip + settings + SET_database_user]
mov rcx, [rip + settings + SET_database_password]
xor r8d, r8d
mov r9d, [rip + settings + SET_database_port]
push 0
push 0
C mysql_real_connect
add rsp, 16
test rax, rax
jz 4f
2: mov rdi, r12
mov rsi, [rip + settings + SET_database_name]
C mysql_select_db
test eax, eax
jnz 3f
mov [rbx + DB_wait], eax
RET
3: mov rdi, r12
C mysql_errno
cmp eax, 1049
jne 4f
lea rdi, [rbx + DB_message]
AT rsi, create_database
mov ecx, create_database_end - create_database
rep movsb
mov rsi, [rip + settings + SET_database_name]
5: lodsb
stosb
test al, al
jnz 5b
lea rsi, [rbx + DB_message]
lea rdx, [rdi - 1]
sub rdx, rsi
mov rdi, r12
C mysql_real_query
test eax, eax
jz 2b
4: mov rdi, rbx
call sql_failed
mov ebp, eax
mov rdi, rbx
call sql_close
mov eax, ebp
stc
6: RET
END

FN sql_ready
cmp qword ptr [rdi + DB_handle], 0
jne 1f
push rdi
call time_ms
pop rdi
cmp rax, [rdi + DB_retry_at]
jae sql_open
mov eax, SQL_LOST
stc
1: RET
END

FN sql_clear
lea rdi, [rbx + DB_binds]
mov ecx, (DB_message - DB_binds) / 8
xor eax, eax
rep stosq
lea rdi, [rbx + DB_binds]
RET
END

FN sql_run, rbx, rbp, r12, r13, r14
mov rbx, rdi
mov r12, rdx
mov r13, rcx
mov [rbx + DB_query], rsi
AT rdi, query_texts
lea ecx, [rsi + rsi * 2]
xor eax, eax
jmp 2f
1: scasb
jne 1b
dec ecx
2: test ecx, ecx
jnz 1b
mov rsi, rdi
call sql_clear
3: lodsb
test al, al
jz 5f
mov [rdi + BIND_buffer], r12
mov dword ptr [rdi + BIND_type], SQL_INTEGER
cmp al, 'i'
mov eax, 4
je 4f
mov dword ptr [rdi + BIND_type], SQL_BLOB
lea rax, [rdi + BIND_buffer_length]
mov [rdi + BIND_length], rax
mov eax, [r12]
mov [rdi + BIND_buffer_length], eax
add qword ptr [rdi + BIND_buffer], 4
4: lea r12, [r12 + rax + 4]
add rdi, BIND_SIZE
jmp 3b
5: mov r12, rsi
mov rcx, [rbx + DB_query]
mov r14, [rbx + DB_statements + rcx * 8]
test r14, r14
jnz 8f
mov rdi, [rbx + DB_handle]
C mysql_stmt_init
mov rcx, [rbx + DB_query]
mov [rbx + DB_statements + rcx * 8], rax
mov r14, rax
test rax, rax
jz sql_run_failed
mov rdi, r12
xor eax, eax
6: scasb
jne 6b
mov rsi, rdi
7: scasb
jne 7b
lea rdx, [rdi - 1]
sub rdx, rsi
mov rdi, r14
C mysql_stmt_prepare
test eax, eax
jnz sql_run_failed
8: mov rdi, r14
lea rsi, [rbx + DB_binds]
C mysql_stmt_bind_param
test al, al
jnz sql_run_failed
mov rdi, r14
C mysql_stmt_execute
test eax, eax
jnz sql_run_failed
mov [rbx + DB_rows], eax
cmp [r12], al
jne 9f
mov rdi, r14
C mysql_stmt_affected_rows
mov [rbx + DB_affected], rax
mov rdi, r14
C mysql_stmt_insert_id
mov [rbx + DB_insert_id], rax
clc
RET
9: mov rsi, r12
call sql_clear
lea rdx, [rbx + DB_cells]
1: lodsb
test al, al
jz 3f
mov [rdi + BIND_buffer], rdx
mov dword ptr [rdi + BIND_type], SQL_INTEGER
cmp al, 'i'
je 2f
mov dword ptr [rdi + BIND_type], SQL_BLOB
mov [rdi + BIND_length], rdx
2: add rdx, 8
add rdi, BIND_SIZE
jmp 1b
3: mov rdi, r14
lea rsi, [rbx + DB_binds]
C mysql_stmt_bind_result
test al, al
jnz sql_run_failed
4: mov rdi, r14
C mysql_stmt_fetch
cmp eax, 100
je 7f
cmp eax, 1
je sql_run_failed
inc dword ptr [rbx + DB_rows]
xor ebp, ebp
5: mov al, [r12 + rbp]
test al, al
jz 4b
lea rsi, [rbx + DB_cells + rbp * 8]
mov rdi, r13
mov edx, 8
cmp al, 'i'
je 6f
mov edx, 4
call buf_put
jc sql_run_failed
mov rdi, r13
mov esi, [rbx + DB_cells + rbp * 8]
test esi, esi
jz 8f
call buf_room
jc sql_run_failed
mov ecx, [rbx + DB_cells + rbp * 8]
add [r13 + BUF_used], rcx
lea rsi, [rbx + DB_binds]
mov [rsi + BIND_buffer], rax
mov [rsi + BIND_buffer_length], ecx
mov dword ptr [rsi + BIND_type], SQL_BLOB
lea rax, [rbx + DB_affected]
mov [rsi + BIND_length], rax
mov rdi, r14
mov edx, ebp
xor ecx, ecx
C mysql_stmt_fetch_column
test eax, eax
jnz sql_run_failed
jmp 8f
6: call buf_put
jc sql_run_failed
8: inc ebp
jmp 5b
7: mov rdi, r14
C mysql_stmt_free_result
clc
RET
sql_run_failed:
mov rdi, rbx
call sql_failed
mov ebp, eax
mov rcx, [rbx + DB_query]
xor edi, edi
xchg rdi, [rbx + DB_statements + rcx * 8]
test rdi, rdi
jz 1f
C mysql_stmt_close
1: mov eax, ebp
stc
RET
END

FN sql_ask, rbx, rbp, r12, r13, r14
mov rbx, rdi
mov ebp, esi
mov r12, rdx
mov r13, rcx
push qword ptr [rbx + DB_handle]
call time_ms
mov r14, rax
mov rdi, rbx
call sql_ready
jc 2f
push qword ptr [r13 + BUF_used]
call 3f
pop rcx
jnc 2f
cmp eax, SQL_LOST
jne 1f
mov [r13 + BUF_used], rcx
call time_ms
sub rax, r14
cmp rax, 500
mov eax, SQL_LOST
ja 1f
cmp qword ptr [rsp], 0
je 1f
mov rdi, rbx
call sql_open
jc 2f
call 3f
jmp 2f
1: stc
2: lea rsp, [rsp + 8]
RET
3: mov rdi, rbx
mov esi, ebp
mov rdx, r12
mov rcx, r13
jmp sql_run
END
