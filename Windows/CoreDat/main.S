#include "core.inc"

.equ ROUND_WARN, 50000
.equ ROUND_BUCKETS, 120
.equ WAIT_QUIET, 1000
.equ FAULTS_MOST, 100
.equ FAULTS_SPAN, 60000
.equ FAULT_REST, 1000
.equ LOG_CLOSE_WAIT, 3000

.macro PHASE up, down
LINK \up
.ifc \down,0
.long 0
.else
LINK \down
.endif
.endm

.macro TIMER every, handler
.set timer_count, timer_count + 1
.long \every
LINK \handler
.endm

CONST
.balign 4
phases:
#include "tables/phases.inc"
phases_end:
.set timer_count, 0
timers:
#include "tables/timers.inc"

FN main, rbx, rbp, r12, r13
mov edi, ecx
mov rsi, rdx
cmp edi, 2
jne 1f
mov rbx, [rsi + 8]
mov rdi, rbx
C chdir
test eax, eax
jz 1f
mov rdi, rbx
C perror
mov edi, 1
C _exit
1: mov edi, 077
C umask
AT rdi, log_worker
call worker_start
AT rdi, game_inbox + INBOX_bell
call bell_new
call clock_tick
xor ebp, ebp
AT r12, stop_dirty
AT rbx, phases
2: AT rax, phases_end
cmp rbx, rax
jae 3f
FOLLOW rbx
call rax
jc 4f
add rbx, 8
jmp 2b
3: call game_loop
LOG info, stop_begin
jmp 5f
4: inc ebp
AT r12, start_failed
5: mov r13, rbx
AT rbx, phases
jmp 7f
6: add rbx, 4
cmp dword ptr [rbx], 0
je 2f
FOLLOW rbx
call rax
adc ebp, 0
2: add rbx, 4
7: cmp rbx, r13
jb 6b
test ebp, ebp
jnz 8f
LOG info, stop_clean
jmp 9f
8: mov rsi, r12
LOG error
9: AT rdi, log_worker
mov esi, LOG_CLOSE_WAIT
call worker_stop
cmp dword ptr [rip + faults], FAULTS_MOST
jb 1f
call server_again
1: xor edi, edi
test ebp, ebp
setnz dil
C _exit
END

FN game_loop, rbx, r12, r13, r14, r15
1: cmp dword ptr [rip + stopping], 0
jne 9f
call clock_tick
mov rbx, rax
call network_poll
call jobs_finish
xor r14d, r14d
xor r15d, r15d
call timers_run
mov r12d, eax
mov rdi, [rip + host]
C enet_host_flush
call clock_us
sub rax, rbx
mov edi, eax
call measure
call network_wait
mov esi, eax
cmp esi, r12d
cmova esi, r12d
AT rdi, game_inbox + INBOX_bell
call bell_wait
jmp 1b
9: RET
END

FN clock_tick, rbx
call clock_unix
xor edx, edx
mov ecx, 1000
div rcx
mov [rip + now_s], rax
call clock_us
mov rbx, rax
mov [rip + now_us], rax
xor edx, edx
mov ecx, 1000
div rcx
mov [rip + now_ms], rax
mov rax, rbx
RET
END

FN time_ms
call clock_us
xor edx, edx
mov ecx, 1000
div rcx
RET
END

FN timers_run, rbx, rbp, r12, r13
AT rbx, timers
AT rbp, timer_due
mov r12d, timer_count
mov r13d, WAIT_QUIET
1: mov rdi, [rip + now_ms]
mov rcx, [rbp]
sub rcx, rdi
jg 3f
mov ecx, [rbx]
lea rax, [rdi + rcx]
mov [rbp], rax
test ecx, ecx
cmovz ecx, r13d
lea rdx, [rbx + 4]
push rcx
FOLLOW rdx
call guarded
pop rcx
jnc 2f
add qword ptr [rbp], FAULT_REST
2: xor r14d, r14d
xor r15d, r15d
3: cmp ecx, r13d
cmovb r13d, ecx
add rbx, 8
add rbp, 8
dec r12d
jnz 1b
mov eax, r13d
RET
END

FN guarded, rbx, rbp, r12, r13, r14, r15
push qword ptr [rip + fault_frame]
mov [rip + fault_frame], rsp
call rax
clc
fault_leave:
pop qword ptr [rip + fault_frame]
RET
fault_resume:
mov rax, [rsp]
mov [rip + fault_frame], rax
mov r15, [rsp + 8]
mov r14, [rsp + 16]
test r15, r15
jz 1f
AT rax, crash_rescue
call guarded
1: stc
jmp fault_leave
END

FN fault_check, rbx
AT rax, code_begin
sub rdi, rax
AT rcx, code_end
sub rcx, rax
cmp rcx, rdi
jb 9f
cmp qword ptr [rip + fault_frame], 1
jb 9f
mov rax, [rip + now_ms]
sub rax, [rip + faults_since]
cmp rax, FAULTS_SPAN
jb 3f
add [rip + faults_since], rax
and dword ptr [rip + faults], 0
3: inc dword ptr [rip + faults]
cmp dword ptr [rip + faults], FAULTS_MOST
ja 2f
mov [rip + fault_at], edi
jb 4f
LOG error, fault_many
or dword ptr [rip + stopping], 1
jmp 2f
4: mov rax, [rip + fault_frame]
mov rbx, [rax + 8]
test rbx, rbx
jz 1f
LOG error, fault_player, num [rbx+PLAYER_index], big rdi
jmp 2f
1: LOG error, fault_other, big rdi
2: mov rax, [rip + fault_frame]
AT rdx, fault_resume
clc
9: RET
END

FN stop_asked
cmp edi, 1
jne 2f
add [rip + stop_count], edi
cmp dword ptr [rip + stop_count], 3
jae 1f
2: cmp edi, [rip + stopping]
cmovb edi, [rip + stopping]
mov [rip + stopping], edi
AT rdi, game_inbox + INBOX_bell
GO bell_ring
1: mov edi, 130
C _exit
END

FN cpu_open, rbx
xor eax, eax
cpuid
cmp eax, 1
jb 1f
mov eax, 1
xor ecx, ecx
cpuid
and ecx, 0x982201
cmp ecx, 0x982201
jne 1f
mov eax, 0x80000001
cpuid
test cl, 1
jz 1f
clc
RET
1: LOG error, cpu_too_old
stc
RET
END

FN measure
AT rdx, rounds
cmp edi, [rip + round_longest]
jbe 1f
mov [rip + round_longest], edi
1: inc dword ptr [rip + round_count]
lea eax, [rdi + 4]
bsr ecx, eax
sub ecx, 2
shr eax, cl
lea eax, [rax + rcx * 4 - 4]
inc dword ptr [rdx + rax * 4]
cmp edi, ROUND_WARN
jb 2f
mov eax, edi
xor edx, edx
mov ecx, 1000
div ecx
LOG warn, round_slow, num rax
2: RET
END

FN percentile
mov eax, [rip + round_count]
mul edi
mov edi, 100
div edi
mov edi, eax
AT rdx, rounds
or ecx, -1
xor esi, esi
1: inc ecx
add esi, [rdx + rcx * 4]
cmp ecx, ROUND_BUCKETS - 1
jae 2f
cmp esi, edi
jbe 1b
2: mov eax, ecx
and eax, 3
add eax, 5
shr ecx, 2
shl eax, cl
sub eax, 4
RET
END

FN report_check, rbx, rbp, r12, r13
mov eax, [rip + settings + SET_report_seconds]
test eax, eax
jz 9f
inc dword ptr [rip + report_age]
cmp [rip + report_age], eax
jb 9f
and dword ptr [rip + report_age], 0
mov edi, 50
call percentile
mov ebx, eax
mov edi, 95
call percentile
mov ebp, eax
mov edi, 99
call percentile
mov r12d, eax
call memory_used
popcnt rcx, [rip + online]
LOG info, report_line, num rcx, num rax, num rdx, num [rip+round_count], num rbx, num rbp, num r12, num [rip+round_longest]
AT rdi, rounds
mov ecx, ROUND_BUCKETS + 2
xor eax, eax
rep stosd
9: RET
END

.globl stopping, now_us, now_ms, now_s
ZERO
.balign 8
now_us: .quad 0
now_ms: .quad 0
now_s: .quad 0
faults_since: .quad 0
fault_frame: .quad 0
timer_due: .zero timer_count * 8
stopping: .long 0
stop_count: .long 0
faults: .long 0
report_age: .long 0
rounds: .zero ROUND_BUCKETS * 4
round_count: .long 0
round_longest: .long 0
