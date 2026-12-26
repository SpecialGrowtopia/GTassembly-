#include "core.inc"
#include "sql.inc"
#include "login.inc"

.equ STORE_CLOSE_WAIT, 8000
.equ WORKER_CLOSE_WAIT, 3000

CONST
.balign 4
store_workers:
LINK keep_worker
LINK data_worker
LINK hash_worker
store_workers_end:

FN store_open, rbx
call guess_open
jc 2f
call seal_open
jc 2f
AT rbx, store_workers
1: FOLLOW rbx
mov rdi, rax
call worker_start
jc 2f
add rbx, 4
AT rax, store_workers_end
cmp rbx, rax
jne 1b
clc
2: RET
END

FN store_close, rbx, rbp
mov edi, STORE_CLOSE_WAIT
call keep_finish
sbb ebp, ebp
AT rbx, store_workers
1: FOLLOW rbx
mov rdi, rax
mov esi, WORKER_CLOSE_WAIT
call worker_stop
add rbx, 4
AT rax, store_workers_end
cmp rbx, rax
jne 1b
neg ebp
RET
END

FN keep_timer
cmp dword ptr [rip + keep_state], KEEP_LOST
je 1f
mov rdi, [rip + now_ms]
GO keep_tick
1: cmp dword ptr [rip + stopping], 0
jne 2f
mov edi, 1
GO stop_asked
2: RET
END
