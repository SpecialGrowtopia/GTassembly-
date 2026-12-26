#include "core.inc"

.equ QUOTA_ROWS, 256

STRUCT SHARE
F id, 8
F times, quota_count * 8
ENDS

.macro QUOTA name, burst, every
.long \every, (\burst - 1) * \every
.endm

CONST
.balign 4
quotas:
#include "tables/quotas.inc"

ROOM shares, QUOTA_ROWS*SHARE_SIZE, 8

FN quota_take, rbx
mov ebx, edi
mov rax, [r15 + PLAYER_account]
cmp byte ptr [rax + ACCOUNT_role], ROLE_PLAYER
jne 9f
mov edi, [rax + ACCOUNT_id]
mov r9, [rip + now_ms]
AT rsi, shares
movzx r8d, dil
imul r8d, r8d, SHARE_SIZE
add r8, rsi
mov ecx, QUOTA_ROWS
1: cmp [rsi + SHARE_id], edi
je 5f
mov edx, quota_count
2: cmp [rsi + rdx * 8 + SHARE_times - 8], r9
ja 3f
dec edx
jnz 2b
mov r8, rsi
3: add rsi, SHARE_SIZE
dec ecx
jnz 1b
mov rsi, r8
mov [rsi + SHARE_id], rdi
xor eax, eax
mov ecx, quota_count
lea rdi, [rsi + SHARE_times]
rep stosq
5: AT rcx, quotas
mov eax, [rcx + rbx * 8]
mov ecx, [rcx + rbx * 8 + 4]
lea rsi, [rsi + rbx * 8 + SHARE_times]
mov rdx, [rsi]
cmp rdx, r9
cmovb rdx, r9
sub rdx, r9
sub rdx, rcx
jg 6f
lea rdx, [rdx + rcx]
add rdx, r9
add rdx, rax
mov [rsi], rdx
clc
9: RET
6: lea rax, [rdx + 999]
xor edx, edx
mov ecx, 1000
div ecx
stc
RET
END
