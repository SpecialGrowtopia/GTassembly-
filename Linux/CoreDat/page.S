#include "core.inc"

.equ PAGE_SIZE, 0x10000
.equ PAGE_TAIL, 2048
.equ COLUMNS, 8

FN page_begin
AT rax, page
mov [rip + page_at], rax
mov byte ptr [rax], 0
RET
END

FN page_add
mov rdi, [rip + page_at]
AT r8, page + PAGE_SIZE - 1
call fill
mov [rip + page_at], rdi
AT rax, page + PAGE_SIZE - PAGE_TAIL
cmp rax, rdi
RET
END

FN page_rows, rbx, rbp, r12
mov rbx, rdi
mov r12, rsi
mov rbp, rsp
sub rsp, COLUMNS * 8 + 512
1: cmp byte ptr [rbx], 0
je 5f
lea rdi, [rsp + COLUMNS * 8]
xor ecx, ecx
2: mov [rsp + rcx * 8], rdi
inc ecx
3: mov al, [rbx]
test al, al
jz 4f
inc rbx
cmp al, 10
je 4f
cmp al, '|'
je 6f
stosb
jmp 3b
6: mov byte ptr [rdi], 0
inc rdi
jmp 2b
4: mov byte ptr [rdi], 0
mov rsi, r12
xor edx, edx
mov rcx, rsp
call page_add
jnc 1b
5: mov rsp, rbp
RET
END

FN page_send
SAY me, dialog, at page
RET
END

.globl page
ZERO
.balign 16
page: .zero PAGE_SIZE
page_at: .quad 0
