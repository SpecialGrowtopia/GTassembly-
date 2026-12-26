#include "core.inc"

FN file_load
xor esi, esi
GO file_load_after
END

FN file_load_after, rbx, rbp, r12, r13
mov r13d, esi
AT rsi, mode_read
C fopen
mov rbx, rax
xor r12d, r12d
test rax, rax
jz 2f
mov rdi, rbx
xor esi, esi
mov edx, 2
C fseek
mov rdi, rbx
C ftell
mov ebp, eax
test eax, eax
js 1f
mov rdi, rbx
xor esi, esi
xor edx, edx
C fseek
lea rdi, [rbp + r13 + 1]
C malloc
mov r12, rax
test rax, rax
jz 1f
lea rdi, [rax + r13]
mov esi, 1
mov rdx, rbp
mov rcx, rbx
C fread

lea rcx, [r12 + r13]
mov byte ptr [rcx + rax], 0
cmp rax, rbp
je 1f
mov rdi, r12
C free
xor r12d, r12d
1: mov rdi, rbx
C fclose
2: mov rax, r12
mov edx, ebp
cmp rax, 1
RET
END

FN file_save, rbx, rbp, r12, r13
mov r12, rdi
mov r13, rsi
mov rbp, rdx
AT rdi, file_name
lea r8, [rdi + 250]
FILL temporary, str r12
AT rdi, file_name
AT rsi, mode_write
C fopen
mov rbx, rax
cmp rax, 1
jb 3f
mov rdi, r13
mov esi, 1
mov rdx, rbp
mov rcx, rbx
C fwrite
xor rbp, rax
mov rdi, rbx
C fflush
cdqe
or rbp, rax
mov rdi, rbx
C fileno
mov edi, eax
call file_sync
cdqe
or rbp, rax
mov rdi, rbx
C fclose
cdqe
or rbp, rax
neg rbp
jc 3f
AT rdi, file_name
mov rsi, r12
call file_swap
3: RET
END

FN file_aside, rbx
mov rbx, rdi
call clock_unix
xor edx, edx
mov ecx, 1000
div rcx
AT rdi, file_name
lea r8, [rdi + 250]
FILL aside, str rbx, big rax
mov rdi, rbx
AT rsi, file_name
GO file_swap
END

CONST
mode_read: .asciz "rb"
mode_write: .asciz "wb"
temporary: .asciz "\001.tmp"
aside: .asciz "\001.\002"

ZERO
file_name: .zero 256
