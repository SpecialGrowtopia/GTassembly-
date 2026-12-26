#include "core.inc"
#include "login.inc"

ROOM tickets, TICKETS*TICKET_SIZE

FN ticket_new, rbx, rbp, r12, r13
mov ebp, edi
mov r12d, esi
AT rsi, tickets
mov ecx, TICKETS
xor ebx, ebx
xor r13d, r13d
xor r9d, r9d
or r10, -1
mov r8, r10
1: mov rax, [rsi + TICKET_born]
mov rdx, [rip + now_ms]
sub rdx, rax
cmp rdx, TICKET_LIFE
jbe 2f
xor eax, eax
and dword ptr [rsi + TICKET_uid], 0
2: cmp [rsi + TICKET_uid], ebp
jne 3f
inc r9d
cmp rax, r10
jae 3f
mov r10, rax
mov r13, rsi
3: cmp rax, r8
jae 4f
mov r8, rax
mov rbx, rsi
4: add rsi, TICKET_SIZE
dec ecx
jnz 1b
cmp r9d, TICKETS_EACH
cmovae rbx, r13
lea rdi, [rbx + TICKET_uuid]
mov esi, 24
C RAND_bytes
cmp eax, 1
mov eax, 0
xchg eax, [rbx + TICKET_uid]
jb 5f
and eax, 0x7fffffff
mov ecx, 1
cmovz eax, ecx
mov [rbx + TICKET_token], eax
mov [rbx + TICKET_uid], ebp
mov [rbx + TICKET_address], r12d
and dword ptr [rbx + TICKET_wrong], 0
mov rax, [rip + now_ms]
mov [rbx + TICKET_born], rax
mov rax, rbx
clc
5: RET
END

FN uuid_read
mov ecx, 16
1: mov al, [rsi]
call hex_digit
jc 2f
shl eax, 4
mov edx, eax
mov al, [rsi + 1]
call hex_digit
jc 2f
or eax, edx
stosb
add rsi, 2
dec ecx
jnz 1b
cmp byte ptr [rsi], 1
cmc
2: RET
END

FN uuid_put
AT rdx, digits
mov ecx, 16
1: movzx eax, byte ptr [rsi]
inc rsi
mov r8d, eax
shr eax, 4
and r8d, 15
mov al, [rdx + rax]
stosb
mov al, [rdx + r8]
stosb
dec ecx
jnz 1b
mov byte ptr [rdi], 0
RET
END

FN ticket_use, rbx
AT rbx, tickets
mov r8d, TICKETS
xor r9d, r9d
test rdx, rdx
jz 1f
movdqu xmm0, [rdx]
1: test edi, edi
jz 5f
cmp [rbx + TICKET_uid], edi
jne 5f
mov rax, [rip + now_ms]
sub rax, [rbx + TICKET_born]
cmp rax, TICKET_LIFE
ja 5f
test rdx, rdx
jz 2f
movdqu xmm1, [rbx + TICKET_uuid]
pxor xmm1, xmm0
ptest xmm1, xmm1
jnz 5f
jmp 4f
2: cmp dword ptr [rbx + TICKET_wrong], 3
jae 5f
cmp rax, TICKET_TOKEN_LIFE
ja 5f
cmp [rbx + TICKET_token], esi
jne 3f
cmp [rbx + TICKET_address], ecx
je 4f
3: inc dword ptr [rbx + TICKET_wrong]
jmp 5f
4: mov r9, rbx
5: add rbx, TICKET_SIZE
dec r8d
jnz 1b
cmp r9, 1
jb 6f
pxor xmm0, xmm0
movdqu [r9], xmm0
movdqu [r9 + 16], xmm0
movdqu [r9 + 32 - 8], xmm0
clc
6: RET
END

CONST
digits: .ascii "0123456789ABCDEF"
