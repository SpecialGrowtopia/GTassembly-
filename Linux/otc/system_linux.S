#include "core.inc"

.equ POLLIN, 1
.equ SIGACTION_SIZE, 152

CODE
ENTRY bridge
push rbp
mov rbp, rsp
sub rsp, 48
and rsp, -16
movups xmm0, [rbp + 16]
movups [rsp], xmm0
movups xmm0, [rbp + 32]
movups [rsp + 16], xmm0
movups xmm0, [rbp + 48]
movups [rsp + 32], xmm0
xor eax, eax
call r11
leave
ret

FN bell_new, rbx
mov rbx, rdi
xor edi, edi
mov esi, 0x80800
C eventfd
mov dword ptr [rbx + BELL_handle + 4], POLLIN
mov dword ptr [rbx + BELL_watch], -1
mov dword ptr [rbx + BELL_watch + 4], POLLIN
mov [rbx + BELL_handle], eax
add eax, eax
RET
END

FN bell_ring
mov edi, [rdi + BELL_handle]
push 1
mov rsi, rsp
mov edx, 8
C write
pop rax
RET
END

FN bell_wait, rbx
mov rbx, rdi
mov edx, esi
mov esi, 2
C poll
cmp eax, 1
jl 1f
test byte ptr [rbx + BELL_handle + 6], POLLIN
jz 2f
mov edi, [rbx + BELL_handle]
push rax
mov rsi, rsp
mov edx, 8
C read
pop rax
2: clc
RET
1: stc
RET
END

FN bell_watch
mov [rdi + BELL_watch], esi
clc
RET
END

FN thread_start, rbx, r12, rbp
mov rbx, rdi
mov r12, rsi
mov rbp, rsp
sub rsp, 80
lea rdi, [rsp + 16]
C pthread_attr_init
lea rdi, [rsp + 16]
mov esi, 0x80000
C pthread_attr_setstacksize
mov rdi, rsp
lea rsi, [rsp + 16]
mov rdx, rbx
mov rcx, r12
C pthread_create
neg eax
jc 1f
mov rdi, [rsp]
C pthread_detach
clc
1: mov rsp, rbp
RET
END

FN sleep_ms
imul edi, edi, 1000
C usleep
RET
END

FN clock_us
mov edi, 1
mov esi, 1000
GO clock_read
END

FN clock_unix
xor edi, edi
mov esi, 1000000
GO clock_read
END

FN clock_read, rbx, rbp
mov ebx, esi
mov rbp, rsp
sub rsp, 16
mov rsi, rsp
C clock_gettime
mov eax, 1000000000
xor edx, edx
div ebx
mov rcx, [rsp]
imul rcx, rax
mov eax, [rsp + 8]
xor edx, edx
div ebx
add rax, rcx
mov rsp, rbp
RET
END

FN local_time, rbx, rbp
mov rbx, rdi
mov rbp, rsp
sub rsp, 80
xor edi, edi
mov rsi, rsp
C clock_gettime
mov rdi, rsp
lea rsi, [rsp + 16]
C localtime_r
mov eax, [rsp + 16 + 20]
add eax, 1900
mov [rbx], ax
mov eax, [rsp + 16 + 16]
inc eax
mov [rbx + 2], ax
mov eax, [rsp + 16 + 24]
mov [rbx + 4], ax
mov eax, [rsp + 16 + 12]
mov [rbx + 6], ax
mov eax, [rsp + 16 + 8]
mov [rbx + 8], ax
mov eax, [rsp + 16 + 4]
mov [rbx + 10], ax
mov eax, [rsp + 16]
mov [rbx + 12], ax
mov eax, [rsp + 8]
xor edx, edx
mov ecx, 1000000
div ecx
mov [rbx + 14], ax
mov rsp, rbp
RET
END

FN memory_used, rbx, r12, r13
AT rdi, statm
xor esi, esi
C open
mov ebx, eax
sub rsp, 128
mov edi, eax
mov rsi, rsp
mov edx, 127
C read
mov edi, ebx
C close
mov rsi, rsp
call statm_next
call statm_next
lea r12, [rax * 4]
call statm_next
lea r13, [rax * 4]
mov rdx, r12
sub rdx, r13
mov rax, r12
add rsp, 128
RET
statm_next:
xor eax, eax
xor ecx, ecx
1: mov cl, [rsi]
inc rsi
sub ecx, '0'
jb 2f
lea rax, [rax + rax * 4]
lea rax, [rcx + rax * 2]
xor ecx, ecx
jmp 1b
2: BACK
END

FN memory_trim
mov edi, -3
mov esi, 0x100000
C mallopt
xor edi, edi
C malloc_trim
clc
RET
END

FN file_sync
C fsync
RET
END

FN file_swap, rbx, rbp
mov rbx, rsi
mov rbp, rsp
C rename
neg eax
jc 3f
sub rsp, 264
mov rdi, rsp
mov word ptr [rdi], '.'
xor ecx, ecx
xor edx, edx
1: mov al, [rbx + rcx]
inc ecx
cmp al, '/'
cmove edx, ecx
test al, al
jnz 1b
mov rsi, rbx
mov ecx, edx
rep movsb
cmp rdi, rsp
je 2f
mov byte ptr [rdi], 0
2: mov rdi, rsp
mov esi, 0x90000
C open
mov ebx, eax
mov edi, eax
C fsync
mov edi, ebx
C close
clc
3: mov rsp, rbp
RET
END

FN on_signal
mov edi, 1
call stop_asked
RET
END

FN on_fault, rbx, rbp
mov ebp, edi
mov rbx, rdx
C gettid
cmp eax, [rip + game_thread]
jne 1f
mov rdi, [rbx + 168]
call fault_check
jc 1f
mov [rbx + 160], rax
mov [rbx + 168], rdx
RET
1: mov rdi, [rbx + 168]
call log_crash
call server_again
mov edi, ebp
xor esi, esi
C signal
mov edi, ebp
C raise
RET
END

FN server_again, rbx, rbp
mov rbp, rsp
call restart_next
jc 2f
mov edx, 1
C setenv
mov ebx, 1024
1: dec ebx
mov edi, ebx
C close
cmp ebx, 3
ja 1b
sub rsp, 1152
xor eax, eax
mov rdi, rsp
mov ecx, 144
rep stosq
mov edi, 2
mov rsi, rsp
xor edx, edx
C sigprocmask
AT rdi, self_path
lea rsi, [rsp + 128]
mov edx, 1000
C readlink
lea rdi, [rsp + 128]
mov [rsp], rdi
mov rsi, rsp
C execv
2: mov rsp, rbp
RET
END

FN signals_open, rbx, r12, rbp
C gettid
mov [rip + game_thread], eax
mov rbp, rsp
sub rsp, SIGACTION_SIZE
AT rbx, signal_table
1: movzx r12d, byte ptr [rbx]
xor eax, eax
mov rdi, rsp
mov ecx, SIGACTION_SIZE / 8
rep stosq
cmp r12d, 3
jae 2f
mov edi, r12d
xor esi, esi
mov rdx, rsp
C sigaction
cmp qword ptr [rsp], 1
je 4f
2: cmp r12d, 13
je 3f
AT rax, on_signal
AT rcx, on_fault
cmp byte ptr [rbx + 1], 0
cmovne rax, rcx
mov [rsp], rax
mov dword ptr [rsp + 136], 0x10000004
jmp 5f
3: mov qword ptr [rsp], 1
5: mov edi, r12d
mov rsi, rsp
xor edx, edx
C sigaction
4: add rbx, 2
cmp byte ptr [rbx], 0
jne 1b
mov rsp, rbp
clc
RET
END

CONST
statm: .asciz "/proc/self/statm"
self_path: .asciz "/proc/self/exe"
signal_table: .byte 1, 0, 2, 0, 15, 0, 13, 0, 11, 1, 7, 1, 8, 1, 4, 1, 0

ZERO
.balign 4
game_thread: .long 0
