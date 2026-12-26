#include "core.inc"
#include "login.inc"

.equ GUESS_PAIR, 0
.equ GUESS_ADDRESS, 1
.equ GUESS_NAME, 2
.equ GUESS_SIGNUP, 3

.equ PAIR_FREE, 5
.equ ADDRESS_FREE, 20
.equ NAME_FREE, 20
.equ STRANGER_WAIT, 60000
.equ GUESS_FORGET, 900000
.equ LOOPBACK_WAIT, 5000
.equ LOOPBACK, 127

ROOM guesses, GUESSES*GUESS_SIZE
ROOM guess_seed, 16

CONST
guess_waits: .byte 5, 10, 20, 40, 60

FN guess_open
AT rdi, guess_seed
mov esi, 16
C RAND_bytes
cmp eax, 1
RET
END

FN guess_find, rbx, rbp, r12
mov rbp, rsp
sub rsp, 144
movups xmm0, [rip + guess_seed]
movups [rsp], xmm0
mov [rsp + 16], edi
mov [rsp + 20], esi
lea rdi, [rsp + 24]
mov rsi, rdx
rep movsb
mov rsi, rdi
mov rdi, rsp
sub rsi, rdi
lea rdx, [rsp + 104]
C SHA256
mov rax, [rsp + 104]
or rax, 1
mov rsp, rbp
AT rsi, guesses
mov ecx, GUESSES
or r8, -1
mov r9, [rip + now_ms]
1: mov rdx, [rsi + GUESS_key]
cmp rdx, rax
je 5f
test rdx, rdx
jz 3f
mov rdi, r9
sub rdi, [rsi + GUESS_seen]
mov edx, [rsi + GUESS_known]
shl rdx, 24
or edx, [rsi + GUESS_fails]
cmp rdi, GUESS_FORGET
jb 2f
shr rdx, 24
2: shl rdx, 36
sub rdx, rdi
add rdx, r9
cmp rdx, r8
jae 4f
mov r8, rdx
mov rbx, rsi
jmp 4f
3: mov rbx, rsi
jmp 6f
4: add rsi, GUESS_SIZE
dec ecx
jnz 1b
6: xor ecx, ecx
mov [rbx + GUESS_key], rax
mov [rbx + GUESS_until], rcx
mov [rbx + GUESS_fails], ecx
mov [rbx + GUESS_known], ecx
jmp 7f
5: mov rbx, rsi
mov rdi, r9
sub rdi, [rbx + GUESS_seen]
cmp rdi, GUESS_FORGET
jb 7f
and dword ptr [rbx + GUESS_fails], 0
7: mov [rbx + GUESS_seen], r9
mov rax, rbx
RET
END

FN guess_wait
mov rax, [rdi + GUESS_until]
sub rax, [rip + now_ms]
jle 1f
add rax, 999
xor edx, edx
mov ecx, 1000
div rcx
stc
RET
1: xor eax, eax
RET
END

FN guess_fail
inc dword ptr [rdi + GUESS_fails]
mov eax, [rdi + GUESS_fails]
sub eax, esi
jb 1f
mov ecx, 4
cmp eax, ecx
cmova eax, ecx
AT rcx, guess_waits
movzx eax, byte ptr [rcx + rax]
imul eax, eax, 1000
cmp eax, edx
cmova eax, edx
add rax, [rip + now_ms]
mov [rdi + GUESS_until], rax
1: RET
END

FN guess_take, rbx, rbp, r12, r13, r14
mov ebp, edi
mov r12, rsi
mov r13d, edx
cmp dil, LOOPBACK
je 1f
mov esi, ebp
mov edi, GUESS_ADDRESS
xor ecx, ecx
call guess_find
mov rdi, rax
call guess_wait
jc 9f
1: xor esi, esi
mov edi, GUESS_NAME
mov rdx, r12
mov ecx, r13d
call guess_find
mov r14d, [rax + GUESS_fails]
mov esi, ebp
mov edi, GUESS_PAIR
mov rdx, r12
mov ecx, r13d
call guess_find
mov rbx, rax
mov rdi, rax
call guess_wait
jc 9f
mov rdi, rbx
mov esi, PAIR_FREE
mov edx, 60000
mov ecx, LOOPBACK_WAIT
cmp bpl, LOOPBACK
cmove edx, ecx
call guess_fail
cmp r14d, NAME_FREE
jb 8f
cmp dword ptr [rbx + GUESS_known], 0
jne 8f
cmp bpl, LOOPBACK
je 8f
mov rax, [rip + now_ms]
add rax, STRANGER_WAIT
mov [rbx + GUESS_until], rax
8: clc
9: RET
END

FN guess_end, rbx, rbp, r12, r13
mov ebp, edi
mov r12, rsi
mov r13d, edx
mov ebx, ecx
lea eax, [rbx - LOGIN_WRONG]
cmp eax, 2
jb 2f
mov esi, ebp
mov edi, GUESS_PAIR
mov rdx, r12
mov ecx, r13d
call guess_find
and qword ptr [rax + GUESS_until], 0
test ebx, ebx
jz 1f
sub dword ptr [rax + GUESS_fails], 1
adc dword ptr [rax + GUESS_fails], 0
RET
1: mov [rax + GUESS_fails], ebx
mov dword ptr [rax + GUESS_known], 1
RET
2: xor esi, esi
mov edi, GUESS_NAME
mov rdx, r12
mov ecx, r13d
call guess_find
inc dword ptr [rax + GUESS_fails]
cmp bpl, LOOPBACK
je 3f
mov esi, ebp
mov edi, GUESS_ADDRESS
xor ecx, ecx
call guess_find
mov rdi, rax
mov esi, ADDRESS_FREE
mov edx, 60000
call guess_fail
3: RET
END

FN signup_take, rbx
cmp dil, LOOPBACK
je 1f
mov esi, edi
mov edi, GUESS_SIGNUP
xor ecx, ecx
call guess_find
mov rbx, rax
mov eax, 3600000
xor edx, edx
mov ecx, [rip + settings + SET_new_accounts_per_hour]
div ecx
mov ecx, eax
mov rax, [rip + now_ms]
mov rdx, [rbx + GUESS_until]
cmp rdx, rax
cmovb rdx, rax
add rdx, rcx
lea r8, [rdx - 3600000]
sub r8, rax
jg 2f
mov [rbx + GUESS_until], rdx
1: clc
RET
2: lea rax, [r8 + 59999]
xor edx, edx
mov ecx, 60000
div rcx
stc
RET
END
