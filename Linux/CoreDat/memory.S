#include "core.inc"

.equ BLOCK_HEAD, 16
.equ BLOCK_CLASSES, 16
.equ BLOCK_LARGE, 8192
.equ CHUNK, 0x10000

FN mem_new, rbx, r12
add rdi, BLOCK_HEAD
cmp rdi, BLOCK_LARGE
ja 5f
lea rax, [rdi - 1]
or eax, 63
bsr ecx, eax
lea edx, [rcx - 1]
bt eax, edx
adc ecx, ecx
sub ecx, 10
mov ebx, ecx
AT rdx, free_blocks
mov rax, [rdx + rbx * 8]
test rax, rax
jz 1f
mov rcx, [rax]
mov [rdx + rbx * 8], rcx
RET
1: mov ecx, ebx
and ecx, 1
lea r12d, [rcx + 3]
mov ecx, ebx
shr ecx, 1
add ecx, 4
shl r12, cl
2: mov rax, [rip + chunk_at]
lea rcx, [rax + r12]
cmp rcx, [rip + chunk_end]
ja 4f
mov [rip + chunk_at], rcx
mov [rax], rbx
add rax, BLOCK_HEAD
RET
4: mov edi, CHUNK
C malloc
cmp rax, 1
jb 6f
mov [rip + chunk_at], rax
add rax, CHUNK
mov [rip + chunk_end], rax
jmp 2b
5: C malloc
cmp rax, 1
jb 6f
mov qword ptr [rax], -1
add rax, BLOCK_HEAD
RET
6: xor eax, eax
stc
RET
END

FN mem_free
test rdi, rdi
jz 1f
mov rax, [rdi - BLOCK_HEAD]
test rax, rax
js 2f
AT rdx, free_blocks
mov rcx, [rdx + rax * 8]
mov [rdi], rcx
mov [rdx + rax * 8], rdi
1: RET
2: sub rdi, BLOCK_HEAD
C free
RET
END

FN mem_blank, rbx
mov ebx, edi
call mem_new
jc 1f
mov rdx, rax
mov rdi, rax
mov ecx, ebx
xor eax, eax
rep stosb
mov rax, rdx
1: RET
END

CALLBACK mem_blank
CALLBACK mem_free

ZERO
.balign 16
free_blocks: .zero BLOCK_CLASSES * 8
chunk_at: .quad 0
chunk_end: .quad 0
