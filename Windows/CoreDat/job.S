#include "core.inc"

.equ HURRY_WAIT, 300

INBOX game_inbox, 0x7fffffff

FN job_new, rbx
mov ebx, edi
add edi, JOB_data
call mem_blank
jc 1f
AT rcx, game_inbox
mov [rax + JOB_home], rcx
mov [rax + JOB_player], r15
test r15, r15
jz 2f
mov ecx, [r15 + PLAYER_serial]
mov [rax + JOB_serial], ecx
2: mov ecx, [rip + now_ms]
mov [rax + JOB_born], ecx
mov [rax + JOB_size], ebx
clc
1: RET
END

FN job_free
GO mem_free
END

FN job_post
mov eax, 1
lock xadd [rsi + INBOX_count], eax
cmp eax, [rsi + INBOX_limit]
jae 2f
mov rax, [rsi + INBOX_head]
1: mov [rdi + JOB_next], rax
lock cmpxchg [rsi + INBOX_head], rdi
jne 1b
test rax, rax
jnz 3f
lea rdi, [rsi + INBOX_bell]
call bell_ring
3: clc
RET
2: lock dec dword ptr [rsi + INBOX_count]
stc
RET
END

FN job_take
xor eax, eax
xchg rax, [rdi + INBOX_head]
xor ecx, ecx
1: test rax, rax
jz 2f
mov rdx, [rax + JOB_next]
mov [rax + JOB_next], rcx
mov rcx, rax
mov rax, rdx
jmp 1b
2: mov rax, rcx
RET
END

CALLBACK worker_main
FN worker_main, rbx, rbp, r12
mov rbx, rdi
mov rax, [rbx + WORKER_open]
test rax, rax
jz 1f
call rax
sbb eax, eax
mov [rbx + WORKER_failed], eax
1: lea rdi, [rbx + WORKER_bell]
call bell_ring
cmp dword ptr [rbx + WORKER_failed], 0
jne 9f
2: mov rdi, [rbx + WORKER_inbox]
call job_take
mov rbp, rax
test rbp, rbp
jz 5f
3: mov r12, rbp
mov rbp, [r12 + JOB_next]
mov rdi, [rbx + WORKER_inbox]
lock dec dword ptr [rdi + INBOX_count]
mov rdi, r12
call [r12 + JOB_work]
jc 4f
mov rdi, r12
mov rsi, [r12 + JOB_home]
call job_post
4: test rbp, rbp
jnz 3b
jmp 2b
5: cmp dword ptr [rbx + WORKER_stopping], 0
jne 7f
or esi, -1
mov rax, [rbx + WORKER_idle]
test rax, rax
jz 6f
call rax
mov esi, eax
6: mov rdi, [rbx + WORKER_inbox]
add rdi, INBOX_bell
call bell_wait
jmp 2b
7: mov rax, [rbx + WORKER_close]
test rax, rax
jz 8f
call rax
8: lea rdi, [rbx + WORKER_bell]
call bell_ring
9: xor eax, eax
RET
END

FN worker_start, rbx
mov rbx, rdi
lea rdi, [rbx + WORKER_bell]
call bell_new
jc 1f
mov rdi, [rbx + WORKER_inbox]
add rdi, INBOX_bell
call bell_new
jc 1f
AT rdi, cb_worker_main
mov rsi, rbx
call thread_start
jc 1f
2: lea rdi, [rbx + WORKER_bell]
or esi, -1
call bell_wait
jc 2b
cmp dword ptr [rbx + WORKER_failed], 1
cmc
1: RET
END

FN worker_stop, rbx, rbp
mov rbx, rdi
mov ebp, esi
mov dword ptr [rbx + WORKER_stopping], 1
cmp dword ptr [rip + stopping], 2
jb 1f
mov eax, HURRY_WAIT
cmp ebp, eax
cmova ebp, eax
1: mov rdi, [rbx + WORKER_inbox]
add rdi, INBOX_bell
call bell_ring
lea rdi, [rbx + WORKER_bell]
mov esi, ebp
GO bell_wait
END

FN jobs_finish, rbx, rbp
AT rdi, game_inbox
call job_take
mov rbx, rax
1: test rbx, rbx
jz 5f
mov rbp, rbx
mov rbx, [rbx + JOB_next]
mov rdi, rbp
AT rsi, game_inbox
cmp [rbp + JOB_home], rsi
je 2f
call [rbp + JOB_work]
jc 1b
mov rdi, rbp
mov rsi, [rbp + JOB_home]
call job_post
jmp 1b
2: xor r14d, r14d
mov r15, [rbp + JOB_player]
test r15, r15
jz 3f
mov eax, [rbp + JOB_serial]
cmp eax, [r15 + PLAYER_serial]
mov eax, 0
cmovne r15, rax
jne 3f
mov r14, [r15 + PLAYER_world]
3: mov rax, [rbp + JOB_done]
test rax, rax
jz 4f
call guarded
4: mov rdi, rbp
call mem_free
jmp 1b
5: RET
END
