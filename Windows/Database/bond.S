#include "core.inc"
#include "sql.inc"

.equ FRIENDS_MOST, 200
.equ WAITING_MOST, 50
.equ IGNORED_MOST, 200

.macro STEPS none, asked, waiting, friends
.irp step, \none, \asked, \waiting, \friends
.byte BOND_\step
.endr
.endm

CONST
bond_steps:
STEPS SENT, WAITING, ADDED, ALREADY
STEPS UNASKED, UNASKED, ADDED, ALREADY
STEPS UNASKED, UNASKED, DECLINED, UNASKED
STEPS UNLISTED, REMOVED, REMOVED, REMOVED
bond_after: .byte 0, 1, 2, 3, 3, 0, 0, 0, 0

FN bond_read
lea rcx, [rbx + BOND_row]
GO data_query
END

FN bond_work, rbx, rbp
mov rbx, rdi
mov rbp, rsp
sub rsp, 80
xor eax, eax
mov [rbx + BOND_row + BUF_data], rax
mov [rbx + BOND_row + BUF_used], rax
mov [rbx + BOND_row + BUF_room], rax
mov [rbx + BOND_mine], eax
lea rdi, [rbx + BOND_counts]
mov ecx, 4
rep stosq
call ask_late
jc 9f
mov esi, SQL_account_seek
lea rdx, [rbx + BOND_other]
cmp qword ptr [rdx], 0
jne 1f
mov esi, SQL_account_name
lea rdx, [rbx + BOND_key_size]
1: call bond_read
jc 9f
mov ecx, BOND_UNKNOWN
test eax, eax
jz 8f
lodsq
mov [rbx + BOND_other], rax
lea rdi, [rbx + BOND_name_size]
mov ecx, [rsi]
add ecx, 4
rep movsb
mov ecx, BOND_SELF
mov rdx, [rbx + BOND_me]
cmp rax, rdx
je 8f
mov [rsp], rdx
mov [rsp + 8], rax
mov [rsp + 16], rax
mov [rsp + 24], rdx
mov esi, SQL_bond_pair
mov rdx, rsp
call bond_read
jc 9f
2: dec eax
js 3f
xor ecx, ecx
mov rdx, [rsi]
cmp rdx, [rbx + BOND_me]
setne cl
mov dl, [rsi + 8]
mov dh, [rsi + 16]
mov [rbx + rcx * 2 + BOND_mine], dx
add rsi, 24
jmp 2b
3: mov esi, SQL_bond_count
mov rdx, rsp
call bond_read
jc 9f
4: dec eax
js 6f
lea rdi, [rbx + BOND_counts]
lea rcx, [rdi + 16]
mov rdx, [rsi]
cmp rdx, [rbx + BOND_me]
cmovne rdi, rcx
mov ecx, 4
5: add rsi, 8
mov edx, [rsi]
mov [rdi], edx
add rdi, 4
dec ecx
jnz 5b
add rsi, 8
jmp 4b
6: call bond_judge
mov ecx, eax
cmp eax, BOND_NOTHING
jae 8f
mov [rbx + BOND_result], eax
call clock_unix
xor edx, edx
mov ecx, 1000
div rcx
mov [rsp + 32], rax
mov [rsp + 72], rax
mov rax, [rbx + BOND_me]
mov rdx, [rbx + BOND_other]
mov [rsp], rax
mov [rsp + 8], rdx
mov [rsp + 40], rdx
mov [rsp + 48], rax
movzx eax, byte ptr [rbx + BOND_mine]
mov [rsp + 16], rax
movzx eax, byte ptr [rbx + BOND_mine + 1]
mov [rsp + 24], rax
movzx eax, byte ptr [rbx + BOND_theirs]
mov [rsp + 56], rax
movzx eax, byte ptr [rbx + BOND_theirs + 1]
mov [rsp + 64], rax
mov esi, SQL_bond_put
mov rdx, rsp
call bond_read
jc 9f
mov esi, SQL_bond_clean
mov rdx, rsp
call bond_read
mov ecx, [rbx + BOND_result]
8: mov [rbx + BOND_result], ecx
xor eax, eax
9: mov [rbx + JOB_status], eax
lea rdi, [rbx + BOND_row]
call buf_free
mov rsp, rbp
clc
RET
END

FN bond_judge
mov ecx, [rbx + BOND_act]
cmp ecx, BOND_IGNORE
jae 6f
movzx edx, byte ptr [rbx + BOND_mine]
and edx, 3
AT rsi, bond_steps
lea rcx, [rsi + rcx * 4]
movzx eax, byte ptr [rcx + rdx]
cmp eax, BOND_ADDED
ja 4f
mov ecx, eax
mov eax, BOND_FULL
cmp dword ptr [rbx + BOND_counts], FRIENDS_MOST
jae 5f
mov eax, BOND_REFUSED
mov dl, [rbx + BOND_mine + 1]
or dl, [rbx + BOND_theirs + 1]
jnz 5f
cmp dword ptr [rbx + BOND_counts + 16], FRIENDS_MOST
jae 5f
cmp ecx, BOND_ADDED
je 3f
cmp dword ptr [rbx + BOND_counts + 24], WAITING_MOST
jae 5f
mov eax, BOND_WAITING_FULL
cmp dword ptr [rbx + BOND_counts + 4], WAITING_MOST
jae 5f
3: mov eax, ecx
4: cmp eax, BOND_REMOVED
ja 5f
AT rsi, bond_after
mov cl, [rsi + rax * 2 - 1]
mov [rbx + BOND_mine], cl
mov cl, [rsi + rax * 2]
mov [rbx + BOND_theirs], cl
5: RET
6: mov eax, BOND_IGNORE_FULL
jne 7f
cmp byte ptr [rbx + BOND_mine + 1], 0
mov ecx, BOND_ALREADY
cmovne eax, ecx
jne 5b
cmp dword ptr [rbx + BOND_counts + 12], IGNORED_MOST
jae 5b
mov byte ptr [rbx + BOND_mine + 1], 1
mov eax, BOND_IGNORED
RET
7: mov eax, BOND_UNLISTED
cmp byte ptr [rbx + BOND_mine + 1], 0
je 5b
mov byte ptr [rbx + BOND_mine + 1], 0
mov eax, BOND_HEARD
RET
END
