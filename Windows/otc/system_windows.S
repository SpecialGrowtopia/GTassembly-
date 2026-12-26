#include "core.inc"

CODE
ENTRY bridge
push rbp
mov rbp, rsp
sub rsp, 96
and rsp, -16
mov [rsp + 32], r8
mov [rsp + 40], r9
movups xmm0, [rbp + 16]
movups [rsp + 48], xmm0
movups xmm0, [rbp + 32]
movups [rsp + 64], xmm0
movups xmm0, [rbp + 48]
movups [rsp + 80], xmm0
mov r9, rcx
mov r8, rdx
mov rdx, rsi
mov rcx, rdi
call r11
leave
ret

ENTRY callback
push rdi
push rsi
mov rdi, rcx
mov rsi, rdx
mov rdx, r8
mov rcx, r9
call rax
pop rsi
pop rdi
ret

FN bell_new, rbx
mov rbx, rdi
xor edi, edi
xor esi, esi
xor edx, edx
xor ecx, ecx
C CreateEventW
mov [rbx + BELL_handle], rax
cmp rax, 1
RET
END

FN bell_ring
mov rdi, [rdi + BELL_handle]
C SetEvent
RET
END

FN bell_wait
mov rdi, [rdi + BELL_handle]
C WaitForSingleObject
cmp eax, 1
cmc
RET
END

FN bell_watch
mov rax, rdi
mov rdi, rsi
mov rsi, [rax + BELL_handle]
mov edx, 1
C WSAEventSelect
neg eax
RET
END

FN thread_start
mov rcx, rsi
mov rdx, rdi
xor edi, edi
mov esi, 0x80000
mov r8d, 0x10000
xor r9d, r9d
C CreateThread
cmp rax, 1
jb 1f
mov rdi, rax
C CloseHandle
clc
1: RET
END

FN sleep_ms
C Sleep
RET
END

FN clock_us, rbx
AT rbx, clock_rate
cmp qword ptr [rbx], 0
jne 1f
mov rdi, rbx
C QueryPerformanceFrequency
1: push rax
mov rdi, rsp
C QueryPerformanceCounter
pop rax
mov ecx, 1000000
mul rcx
div qword ptr [rbx]
RET
END

FN clock_unix
push rax
mov rdi, rsp
C GetSystemTimePreciseAsFileTime
pop rax
movabs rcx, 116444736000000000
sub rax, rcx
xor edx, edx
mov ecx, 10000
div rcx
RET
END

FN local_time
C GetLocalTime
RET
END

FN memory_used, rbp
mov rbp, rsp
sub rsp, 80
C GetCurrentProcess
mov rdi, rax
mov rsi, rsp
mov edx, 80
mov [rsi], edx
C K32GetProcessMemoryInfo
mov rax, [rsp + 16]
mov rdx, [rsp + 72]
shr rax, 10
shr rdx, 10
mov rsp, rbp
RET
END

FN file_sync
C _commit
RET
END

FN file_swap
mov edx, 9
C MoveFileExA
cmp eax, 1
RET
END

CALLBACK on_console
FN on_console, rbx
mov ebx, edi
xor eax, eax
cmp edi, 2
setae al
inc eax
mov edi, eax
call stop_asked
cmp ebx, 2
jb 2f
1: mov edi, 20
call sleep_ms
jmp 1b
2: mov eax, 1
RET
END

CALLBACK on_exception
FN on_exception, rbx
mov rbx, rdi
mov rax, [rdi]
mov eax, [rax]
AT rdi, fault_codes
mov ecx, 6
repne scasd
jne 2f
C GetCurrentThreadId
cmp eax, [rip + game_thread]
jne 2f
mov rcx, [rbx + 8]
mov rdi, [rcx + 0xF8]
call fault_check
jc 2f
mov rcx, [rbx + 8]
mov [rcx + 0x98], rax
mov [rcx + 0xF8], rdx
or eax, -1
RET
2: xor eax, eax
RET
END

CALLBACK on_crash
FN on_crash
mov rdi, [rdi + 8]
mov rdi, [rdi + 0xF8]
call log_crash
call server_again
mov eax, 1
RET
END

CALLBACK on_unwind
FN on_unwind
mov ecx, [rdi]
shr ecx, 30
cmp ecx, 3
mov eax, 1
jne 1f
mov rdi, [rdx + 0xF8]
call log_crash
call server_again
C GetCurrentProcess
mov rdi, rax
mov esi, 3
C TerminateProcess
1: RET
END

.section .xdata, "dr"
.balign 4
code_unwind: .byte 9, 0, 0, 0
.rva cb_on_unwind
.section .pdata, "dr"
.balign 4
.rva code_begin, code_end, code_unwind

FN server_again, rbp
mov rbp, rsp
call restart_next
jc 1f
C SetEnvironmentVariableA
sub rsp, 1152
xor eax, eax
mov rdi, rsp
mov ecx, 16
rep stosq
mov dword ptr [rsp], 104
xor edi, edi
lea rsi, [rsp + 128]
mov edx, 512
C GetModuleFileNameW
lea rdi, [rsp + 128]
xor esi, esi
xor edx, edx
xor ecx, ecx
xor r8d, r8d
xor r9d, r9d
mov rax, rsp
lea r10, [rsp + 104]
push r10
push rax
push 0
push 0
C CreateProcessW
1: mov rsp, rbp
RET
END

FN memory_trim
C GetCurrentProcess
mov rdi, rax
C K32EmptyWorkingSet
clc
RET
END

CALLBACK session_window
FN session_window
cmp esi, 0x11
je 2f
cmp esi, 0x16
jne 1f
mov edi, 2
test edx, edx
jnz on_console
1: C DefWindowProcA
RET
2: AT rsi, session_reason
C ShutdownBlockReasonCreate
mov eax, 1
RET
END

CALLBACK session_watch
FN session_watch
xor edi, edi
AT rsi, session_class
AT rdx, session_name
xor ecx, ecx
xor r8d, r8d
xor r9d, r9d
.rept 6
push 0
.endr
C CreateWindowExA
mov rdi, rax
mov esi, -4
AT rdx, cb_session_window
C SetWindowLongPtrA
1: mov rdi, rsp
xor esi, esi
xor edx, edx
xor ecx, ecx
C GetMessageA
test eax, eax
jle 2f
mov rdi, rsp
C DispatchMessageA
jmp 1b
2: add rsp, 48
RET
END

CONST
.balign 4
fault_codes: .long 0xC0000005, 0xC0000006, 0xC000001D, 0xC0000094, 0xC0000095, 0xC0000096
session_class: .asciz "STATIC"
session_name: .asciz "GTassembly"
.balign 2
session_reason: .string16 "Saving players and worlds"

FN signals_open
C GetCurrentThreadId
mov [rip + game_thread], eax
AT rdi, cb_session_watch
call thread_start
AT rdi, cb_on_console
mov esi, 1
C SetConsoleCtrlHandler
mov edi, 1
AT rsi, cb_on_exception
C AddVectoredExceptionHandler
AT rdi, cb_on_crash
C SetUnhandledExceptionFilter
clc
RET
END

ZERO
.balign 8
clock_rate: .quad 0
game_thread: .long 0
