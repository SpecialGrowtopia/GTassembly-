#include "core.inc"
#include "sql.inc"

.equ KEEP_EVERY, 25000
.equ KEEP_REST, 3
.equ KEEP_REST_MOST, 5000
.equ KEEP_TRIES, 5
.equ KEEP_HURRY, 2000
.equ NO_MEMORY, 12
.equ KEEP_AGAIN, 1000

.equ RECORD_REFUSED, 0x80000000

INBOX keep_inbox, 4
WORKER keep_worker, keep_inbox, keep_open, 0, keep_close

CONST
schema: .incbin "Database/schema.sql"
.byte 0

ROOM keep_db, DB_SIZE
ROOM keep_row, BUF_SIZE, 8
ROOM keep_buffers, BUF_SIZE*2, 8
ROOM keep_life, 16
ROOM keep_number, 8, 8
ROOM keep_sent, 8, 8
ROOM keep_saved, 8, 8
ROOM keep_buffer, 8, 8
ROOM keep_record, 8, 8
ROOM keep_list, 8, 8
ROOM keep_since, 8, 8
ROOM keep_resting, 8, 8
ROOM keep_took, 8, 8
ROOM keep_state, 4, 4
ROOM keep_due, 4, 4
ROOM keep_broken, 4, 4

FN keep_touch
mov byte ptr [rdi + KEEP_changed], 1
push qword ptr [rip + keep_list]
pop qword ptr [rdi + KEEP_next]
mov [rip + keep_list], rdi
RET
END

FN keep_now
mov byte ptr [rip + keep_due], 1
RET
END

FN keep_settled
cmp byte ptr [rdi + KEEP_changed], 1
stc
je 1f
mov rax, [rip + keep_saved]
cmp rax, [rdi + KEEP_batch]
1: RET
END

FN record_begin, rbx, rbp
mov rbx, rdi
mov ebp, esi
mov rdi, [rip + keep_buffer]
lea esi, [rdx + RECORD_SIZE]
call buf_room
jc 1f
mov [rip + keep_record], rax
mov [rax + RECORD_query], ebp
mov [rax + RECORD_owner], rbx
add rax, RECORD_SIZE
1: RET
END

FN record_end
mov rax, [rip + keep_record]
mov rcx, rdi
sub rcx, rax
mov [rax + RECORD_size], ecx
mov rax, [rip + keep_buffer]
sub rdi, [rax + BUF_data]
mov [rax + BUF_used], rdi
RET
END

FN keep_label
lea rax, [rdi + KEEP_key + 4]
cmp dword ptr [rdi + KEEP_key], 0
jne 1f
lea rax, [rdi + ACCOUNT_name]
1: RET
END

FN keep_pack
call [rdi + KEEP_pack]
sbb eax, eax
RET
END

FN keep_cut, rbx, rbp, r12, r13
mov r12, [rip + keep_number]
mov rax, r12
sub rax, [rip + keep_saved]
cmp rax, 2
cmc
jc 5f
inc r12
mov eax, r12d
call keep_buffer_of
mov [rip + keep_buffer], rdi
and qword ptr [rdi + BUF_used], 0
mov esi, BATCH_SIZE
call buf_room
jc 6f
mov rdi, [rip + keep_buffer]
mov qword ptr [rdi + BUF_used], BATCH_SIZE
AT rbx, keep_list
1: mov rbx, [rbx]
test rbx, rbx
jz 3f
mov rdi, [rip + keep_buffer]
mov r13, [rdi + BUF_used]
mov rdi, rbx
AT rax, keep_pack
call guarded
jc 2f
test eax, eax
jnz 6f
mov [rbx + KEEP_batch], r12
jmp 1b
2: mov rdi, [rip + keep_buffer]
mov [rdi + BUF_used], r13
and qword ptr [rbx + KEEP_batch], 0
mov rdi, rbx
call keep_label
LOG error, store_unpacked, str rax
jmp 1b
3: AT rdx, keep_list
7: mov rax, [rdx]
test rax, rax
jz 4f
cmp [rax + KEEP_batch], r12
je 8f
cmp dword ptr [rip + stopping], 0
jne 9f
mov rdx, rax
jmp 7b
9: inc dword ptr [rip + keep_broken]
8: mov byte ptr [rax + KEEP_changed], 0
mov rax, [rax]
mov [rdx], rax
jmp 7b
4: mov [rip + keep_since], rax
mov [rip + keep_due], eax
mov rax, [rip + keep_buffer]
mov rcx, [rax + BUF_used]
cmp rcx, BATCH_SIZE + 1
jb 5f
mov rax, [rax + BUF_data]
mov [rax + BATCH_number], r12
mov [rax + BATCH_size], rcx
mov [rip + keep_number], r12
5: RET
6: mov edi, NO_MEMORY
C strerror
LOG error, store_trouble, str rax, num NO_MEMORY
call time_ms
add rax, KEEP_AGAIN
mov [rip + keep_resting], rax
stc
RET
END

FN keep_buffer_of
and eax, 1
lea eax, [rax + rax * 2]
AT rdi, keep_buffers
lea rdi, [rdi + rax * 8]
RET
END

FN keep_tick
mov rdx, [rip + keep_list]
test rdx, rdx
jz 1f
mov rax, [rip + keep_since]
test rax, rax
cmovz rax, rdi
mov [rip + keep_since], rax
1: cmp dword ptr [rip + keep_state], KEEP_IDLE
jne 4f
cmp rdi, [rip + keep_resting]
jb 4f
mov rcx, [rip + keep_number]
cmp rcx, [rip + keep_saved]
jne 3f
test rdx, rdx
jz 4f
sub rdi, rax
cmp rdi, KEEP_EVERY
jae 2f
cmp byte ptr [rip + keep_due], 0
je 4f
2: call keep_cut
jc 4f
3: GO keep_send
4: RET
END

FN keep_send, rbx
xor edi, edi
call job_new
jc 1f
mov rbx, rax
mov eax, [rip + keep_saved]
inc eax
call keep_buffer_of
mov [rip + keep_sent], rdi
mov dword ptr [rip + keep_state], KEEP_FLYING
AT rax, keep_write
mov [rbx + JOB_work], rax
AT rax, keep_land
mov [rbx + JOB_done], rax
mov rdi, rbx
AT rsi, keep_inbox
call job_post
1: RET
END

FN keep_land, rbx, rbp
cmp dword ptr [rip + keep_state], KEEP_LANDED
jne 5f
inc qword ptr [rip + keep_saved]
mov rdx, [rip + keep_sent]
mov rbx, [rdx + BUF_data]
mov rbp, [rbx + BATCH_size]
add rbp, rbx
add rbx, BATCH_SIZE
1: cmp rbx, rbp
jae 3f
test dword ptr [rbx + RECORD_query], RECORD_REFUSED
jz 2f
mov rdi, [rbx + RECORD_owner]
TOUCH rdi
call keep_label
LOG error, store_refused, at keep_db+DB_message, num [rip+keep_db+DB_error], str rax
2: mov eax, [rbx + RECORD_size]
add rbx, rax
jmp 1b
3: mov rdi, [rip + keep_sent]
cmp qword ptr [rdi + BUF_room], 0x400000
jb 4f
call buf_free
4: mov dword ptr [rip + keep_state], KEEP_IDLE
call time_ms
imul rcx, [rip + keep_took], KEEP_REST
mov edx, KEEP_REST_MOST
cmp rcx, rdx
cmova rcx, rdx
add rax, rcx
mov [rip + keep_resting], rax
5: RET
END

FN keep_write, rbx, rbp
mov rax, [rip + keep_sent]
mov rbp, [rax + BUF_data]
1: call time_ms
mov rbx, rax
AT rdi, keep_db
mov rsi, rbp
AT rdx, keep_life
call batch_apply
jnc 2f
cmp eax, SQL_REPLACED
je 4f
mov edi, [rip + keep_db + DB_wait]
call sleep_ms
jmp 1b
2: and dword ptr [rip + keep_db + DB_wait], 0
call time_ms
sub rax, rbx
mov [rip + keep_took], rax
mov ecx, KEEP_LANDED
3: mov [rip + keep_state], ecx
clc
RET
4: LOG error, store_replaced
mov ecx, KEEP_LOST
jmp 3b
END

FN batch_apply, rbx, rbp, r12, r13, r14
mov rbx, rdi
mov r12, rsi
mov r14, rdx
call sql_ready
jc 9f
mov rdi, [rbx + DB_handle]
xor esi, esi
C mysql_autocommit
test al, al
jnz 6f
AT r13, keep_row
and qword ptr [r13 + BUF_used], 0
mov rdi, rbx
mov esi, SQL_life_lock
mov rcx, r13
call sql_run
jc 7f
mov rsi, [r13 + BUF_data]
movdqu xmm0, [rsi + 4]
movdqu xmm1, [r14]
pcmpeqb xmm0, xmm1
pmovmskb eax, xmm0
cmp eax, 0xffff
jne 5f
mov rax, [rsi + 20]
mov rcx, [r12 + BATCH_number]
cmp rax, rcx
je 8f
inc rax
cmp rax, rcx
jne 5f
mov r13, [r12 + BATCH_size]
add r13, r12
lea rbp, [r12 + BATCH_body]
1: cmp rbp, r13
jae 3f
mov rdi, rbx
mov esi, [rbp + RECORD_query]
test esi, esi
js 10f
lea rdx, [rbp + RECORD_body]
call sql_run
jnc 2f
cmp eax, SQL_NEVER
jne 7f
or dword ptr [rbp + RECORD_query], RECORD_REFUSED
10: inc dword ptr [rbx + DB_refused]
2: mov eax, [rbp + RECORD_size]
add rbp, rax
jmp 1b
3: mov rdi, rbx
mov esi, SQL_life_step
lea rdx, [r12 + BATCH_number]
call sql_run
jc 7f
mov rdi, [rbx + DB_handle]
C mysql_commit
test al, al
jz 9f
6: mov rdi, rbx
call sql_failed
jmp 7f
5: mov eax, SQL_REPLACED
7: mov ebp, eax
mov rdi, [rbx + DB_handle]
test rdi, rdi
jz 4f
C mysql_rollback
4: mov eax, ebp
stc
9: RET
8: mov rdi, [rbx + DB_handle]
C mysql_rollback
clc
RET
END

FN keep_finish, rbx, rbp
mov ebx, edi
call time_ms
add rbx, rax
xor ebp, ebp
and dword ptr [rip + keep_db + DB_refused], 0
1: call keep_land
mov eax, [rip + keep_state]
cmp eax, KEEP_LOST
stc
je 9f
cmp eax, KEEP_FLYING
je 2f
cmp dword ptr [rip + keep_db + DB_refused], 0
jne 5f
and qword ptr [rip + keep_resting], 0
call keep_now
call time_ms
mov rdi, rax
call keep_tick
cmp qword ptr [rip + keep_list], 0
jne 2f
mov rax, [rip + keep_number]
cmp rax, [rip + keep_saved]
je 8f
2: call time_ms
cmp rax, rbx
jae 5f
test ebp, ebp
jnz 4f
cmp dword ptr [rip + stopping], 2
jb 4f
lea rbx, [rax + KEEP_HURRY]
call keep_spool
4: mov edi, 2
call sleep_ms
jmp 1b
5: cmp ebp, 1
jne 6f
cmp qword ptr [rip + keep_list], 0
je 7f
6: call keep_spool
7: stc
RET
8: test ebp, ebp
jz 3f
call spool_forget
3: xor eax, eax
sub eax, [rip + keep_broken]
9: RET
END

FN keep_spool
call keep_cut
call spool_write
mov ebp, 1
adc ebp, 0
cmp ebp, 1
jne 1f
cmp qword ptr [rip + keep_list], 0
jne 2f
LOG error, spool_written, at spool_name
1: RET
2: LOG error, spool_partial, at spool_name
RET
END

FN keep_open, rbx, rbp
AT rbx, keep_db
mov dword ptr [rbx + DB_dial], 5
mov dword ptr [rbx + DB_patience], 30
mov ebp, KEEP_TRIES
1: mov rdi, rbx
call sql_open
jnc 2f
cmp eax, SQL_NEVER
je 8f
cmp dword ptr [rip + stopping], 0
jne 8f
mov edi, 1000
call sleep_ms
dec ebp
jnz 1b
jmp 8f
2: AT rbp, schema
3: mov rsi, rbp
4: mov al, [rbp]
inc rbp
cmp al, ';'
je 5f
test al, al
jnz 4b
jmp 6f
5: lea rdx, [rbp - 1]
sub rdx, rsi
mov rdi, [rbx + DB_handle]
C mysql_real_query
test eax, eax
jz 3b
7: mov rdi, rbx
call sql_failed
8: stc
RET
6: mov rdi, rbx
call spool_replay
jc 8b
mov rdi, [rbx + DB_handle]
mov esi, 1
C mysql_autocommit
test al, al
jnz 7b
AT rbp, keep_row
and qword ptr [rbp + BUF_used], 0
mov rdi, rbx
mov esi, SQL_life_lock
mov rcx, rbp
call sql_run
jc 8b
mov rsi, [rbp + BUF_data]
cmp qword ptr [rsi + 28], LAYOUT
ja 9f
mov eax, [rip + item_count]
mov rcx, [rsi + 36]
cmp rcx, rax
ja 10f
mov [rsi + 28], rax
mov qword ptr [rsi + 20], LAYOUT
AT rdi, keep_life
mov esi, 16
C RAND_bytes
cmp eax, 1
jb 8b
mov rdx, [rbp + BUF_data]
movdqu xmm0, [rip + keep_life]
movdqu [rdx + 4], xmm0
mov rdi, rbx
mov esi, SQL_life_take
call sql_run
jc 8b
LOG info, store_ready, str [rip+settings+SET_database_name]
clc
RET
9: LOG error, store_newer, str [rip+settings+SET_database_name]
stc
RET
10: LOG error, store_items, str [rip+settings+SET_database_name], big rcx, num rax
stc
RET
END

FN keep_close
AT rdi, keep_db
call sql_close
RET
END
