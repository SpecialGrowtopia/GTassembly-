#include "core.inc"
#include "sql.inc"

.equ SPOOL_HEAD, 24
.equ SPOOL_SEAL, 32

.globl spool_name
CONST
spool_magic: .ascii "GTKEEP01"
spool_name: .asciz "Database/unsaved.bin"

ROOM spool, BUF_SIZE, 8
ROOM spool_seal, SPOOL_SEAL, 8

FN spool_write, rbx, rbp
AT rbx, spool
and qword ptr [rbx + BUF_used], 0
mov rdi, rbx
AT rsi, spool_magic
mov edx, 8
call buf_put
jc 3f
mov rdi, rbx
AT rsi, keep_life
mov edx, 16
call buf_put
jc 3f
mov rbp, [rip + keep_saved]
1: inc rbp
cmp rbp, [rip + keep_number]
ja 2f
mov eax, ebp
call keep_buffer_of
mov rsi, [rdi + BUF_data]
mov rdx, [rsi + BATCH_size]
mov rdi, rbx
call buf_put
jnc 1b
3: LOG error, spool_failed, at spool_name
stc
RET
2: mov rdi, [rbx + BUF_data]
mov rsi, [rbx + BUF_used]
AT rdx, spool_seal
C SHA256
mov rdi, rbx
AT rsi, spool_seal
mov edx, SPOOL_SEAL
call buf_put
jc 3b
AT rdi, spool_name
mov rsi, [rbx + BUF_data]
mov rdx, [rbx + BUF_used]
call file_save
jc 3b
RET
END

FN spool_forget
AT rdi, spool_name
C remove
RET
END

FN spool_replay, rbx, rbp, r12, r13
mov r12, rdi
AT rdi, spool_name
call file_load
jc 5f
mov rbx, rax
lea r13, [rdx - SPOOL_SEAL]
cmp rdx, SPOOL_HEAD + SPOOL_SEAL
jb 3f
mov rax, [rip + spool_magic]
cmp [rbx], rax
jne 3f
mov rdi, rbx
mov rsi, r13
AT rdx, spool_seal
C SHA256
AT rdi, spool_seal
lea rsi, [rbx + r13]
mov ecx, SPOOL_SEAL / 8
repe cmpsq
jne 3f
add r13, rbx
lea rbp, [rbx + SPOOL_HEAD]
1: cmp rbp, r13
jae 2f
mov rdi, r12
mov rsi, rbp
lea rdx, [rbx + 8]
call batch_apply
jc 4f
add rbp, [rbp + BATCH_size]
jmp 1b
2: xor eax, eax
xchg eax, [r12 + DB_refused]
test eax, eax
jnz 9f
call spool_forget
LOG info, spool_stored, at spool_name
jmp 6f
9: LOG error, store_refused, at keep_db+DB_message, num [r12+DB_error], at spool_name
AT rdi, spool_name
call file_aside
LOG error, spool_refused, at spool_name
jmp 6f
4: cmp eax, SQL_REPLACED
stc
jne 7f
3: AT rdi, spool_name
call file_aside
LOG error, spool_odd, at spool_name
6: clc
7: pushfq
mov rdi, rbx
C free
popfq
RET
5: AT rdi, spool_name
xor esi, esi
C access
neg eax
cmc
jnc 8f
LOG error, spool_unread, at spool_name
stc
8: RET
END
