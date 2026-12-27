#include "core.inc"

.equ LOG_QUEUE, 512
.equ LOG_ROOM, 2048
.equ LOG_STAMP, 16
.equ LOG_MOST, 32 << 20

INBOX log_inbox, LOG_QUEUE
WORKER log_worker, log_inbox, log_open, log_idle, 0

FN log_debug
xor eax, eax
GO log_put
END
FN log_info
mov eax, 1
GO log_put
END
FN log_warn
mov eax, 2
GO log_put
END
FN log_error
mov eax, 3
GO log_put
END

FN log_put, rbx, rbp, r12, r13
cmp eax, [rip + settings + SET_log_level]
jb 2f
mov ebx, eax
mov rbp, rsi
mov r12d, edx
mov r13, rcx
cmp eax, 2
jae 1f
cmp dword ptr [rip + log_inbox + INBOX_count], LOG_QUEUE * 3 / 4
jae 3f
1: mov edi, JOB_data + LOG_STAMP + LOG_ROOM
C malloc
test rax, rax
jz 3f
mov [rax + JOB_status], ebx
mov rbx, rax
AT rax, log_write
mov [rbx + JOB_work], rax
lea rdi, [rbx + JOB_data]
call local_time
lea rdi, [rbx + JOB_data + LOG_STAMP]
lea r8, [rdi + LOG_ROOM - 1]
mov rsi, rbp
mov edx, r12d
mov rcx, r13
call fill
mov rdi, rbx
AT rsi, log_inbox
call job_post
jnc 2f
mov rdi, rbx
C free
3: lock inc dword ptr [rip + log_lost]
2: RET
END

FN log_open
AT rdi, log_name
mov esi, O_APPEND_LOG
mov edx, 0x180
C open
mov [rip + log_file], eax
mov edi, eax
xor esi, esi
mov edx, 2
C lseek
cdqe
mov [rip + log_bytes], rax
clc
RET
END

FN log_idle
xor ecx, ecx
xchg ecx, [rip + log_lost]
test ecx, ecx
jz 1f
LOG warn, log_dropped, num rcx
1: or eax, -1
RET
END

.macro STAMP field, width, after
movzx eax, word ptr [rsi + \field]
mov ecx, \width
push rsi
call digits_put
pop rsi
mov al, \after
stosb
.endm

FN log_stamp
AT rdi, log_line
STAMP 0, 4, '-'
STAMP 2, 2, '-'
STAMP 6, 2, ' '
STAMP 8, 2, ':'
STAMP 10, 2, ':'
STAMP 12, 2, '.'
STAMP 14, 3, ' '
RET
END

FN log_write, rbx, rbp
mov rbx, rdi
lea rsi, [rbx + JOB_data]
call log_stamp
mov eax, [rbx + JOB_status]
AT rcx, log_levels
mov rax, [rcx + rax * 8]
stosq
lea rsi, [rbx + JOB_data + LOG_STAMP]
AT r8, hex
1: lodsb
test al, al
jz 3f
cmp al, 127
je 2f
cmp al, 32
jb 2f
stosb
jmp 1b
2: movzx eax, al
mov ecx, eax
shr ecx, 4
and eax, 15
mov word ptr [rdi], 'x' << 8 | '\\'
mov cl, [r8 + rcx]
mov [rdi + 2], cl
mov al, [r8 + rax]
mov [rdi + 3], al
add rdi, 4
jmp 1b
3: mov al, 10
stosb
AT rsi, log_line
mov rbp, rdi
sub rbp, rsi
mov edi, 1
mov rdx, rbp
C write
mov edi, [rip + log_file]
test edi, edi
js 4f
AT rsi, log_line
mov rdx, rbp
C write
add [rip + log_bytes], rbp
cmp qword ptr [rip + log_bytes], LOG_MOST
jl 4f
call log_turn
4: mov rdi, rbx
C free
stc
RET
END

FN log_turn
mov edi, [rip + log_file]
C close
AT rdi, log_older
C remove
AT rdi, log_name
AT rsi, log_older
C rename
GO log_open
END

FN log_crash, rbx, rbp
mov rbx, rdi
AT rax, code_begin
sub rbx, rax
mov ebp, 50
1: cmp dword ptr [rip + log_inbox + INBOX_count], 0
je 2f
mov edi, 10
call sleep_ms
dec ebp
jnz 1b
2: mov edi, 50
call sleep_ms
AT rdi, log_crashed
call local_time
AT rsi, log_crashed
call log_stamp
lea r8, [rdi + 200]
FILL fault_fatal, big rbx
AT rbx, log_line
mov rbp, rdi
sub rbp, rbx
mov edi, 1
mov rsi, rbx
mov rdx, rbp
C write
mov edi, [rip + log_file]
mov rsi, rbx
mov rdx, rbp
C write
RET
END

CONST
log_name: .asciz "server.log"
log_older: .asciz "server.old.log"
hex: .ascii "0123456789abcdef"
.balign 8
log_levels: .ascii "DEBUG   INFO    WARN    ERROR   "

ZERO
.balign 16
log_line: .zero 64 + LOG_ROOM * 4
log_crashed: .zero LOG_STAMP
log_file: .long 0
.balign 8
log_bytes: .quad 0
log_lost: .long 0
