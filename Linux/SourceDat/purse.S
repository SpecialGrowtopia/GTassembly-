#include "core.inc"
#include "tables/table.inc"

CONST
#include "tables/money.inc"
#include "tables/backpack.inc"

ROOM purse_first, PURSE_SIZE+4*BAG_HARD_LIMIT
ROOM purse_second, PURSE_SIZE+4*BAG_HARD_LIMIT
ROOM purse_changes, 64

FN purse_find
cmp esi, 0x10000
jae 2f
mov ecx, [rdi + PURSE_used]
lea rax, [rdi + PURSE_items]
lea rcx, [rax + rcx * 4]
1: cmp rax, rcx
jae 2f
cmp [rax], si
lea rax, [rax + 4]
jne 1b
sub rax, 4
RET
2: xor eax, eax
stc
RET
END

FN purse_count
call purse_find
jc 1f
movzx eax, byte ptr [rax + 2]
1: RET
END

FN purse_try, rbx, rbp, r12, r13
mov r8, rsi
mov rsi, rdi
mov rdi, rcx
mov rbx, rcx
mov ecx, [rsi + PURSE_used]
add ecx, PURSE_SIZE / 4
rep movsd
mov r12, r8
lea r13, [r8 + rdx * 8]
mov ebp, 1
1: mov r8, r12
2: cmp r8, r13
jae 9f
mov esi, [r8]
movsxd rdx, dword ptr [r8 + 4]
add r8, 8
mov eax, edx
shr eax, 31
cmp eax, ebp
jne 2b
cmp esi, GEM_ITEM
je 5f
cmp esi, CHANGE_VAULT
je 6f
cmp esi, CHANGE_SLOTS
je 7f
mov rdi, rbx
call purse_find
jc 3f
movzx ecx, byte ptr [rax + 2]
mov r9, rsi
ITEM_AT r9
cmp byte ptr [r9 + ITEM_kind], IS_FISH
jne 8f
test edx, edx
jg purse_full
8: add rcx, rdx
js purse_short
jz 4f
cmp ecx, STACK_MAX
ja purse_full
mov [rax + 2], cl
jmp 2b
4: mov ecx, [rbx + PURSE_used]
dec ecx
mov [rbx + PURSE_used], ecx
lea rcx, [rbx + rcx * 4 + PURSE_items]
sub rcx, rax
shr ecx, 2
mov rdi, rax
lea rsi, [rax + 4]
rep movsd
jmp 2b
3: test edx, edx
jz 2b
mov rcx, rdx
js purse_short
cmp edx, STACK_MAX
ja purse_full
mov eax, [rbx + PURSE_used]
cmp eax, [rbx + PURSE_slots]
jae purse_crowded
inc dword ptr [rbx + PURSE_used]
shl edx, 16
or edx, esi
mov [rbx + rax * 4 + PURSE_items], edx
jmp 2b
5: mov rcx, [rbx + PURSE_gems]
add rcx, rdx
js purse_short
mov [rbx + PURSE_gems], rcx
jmp 2b
6: mov rcx, [rbx + PURSE_vault]
add rcx, rdx
js purse_short
cmp rcx, VAULT_MAX
ja purse_full
mov [rbx + PURSE_vault], rcx
jmp 2b
7: add edx, [rbx + PURSE_slots]
cmp edx, BAG_LIMIT
ja purse_full
mov [rbx + PURSE_slots], edx
jmp 2b
9: dec ebp
jz 1b
clc
RET
purse_short:
neg rcx
mov eax, PURSE_SHORT
stc
RET
purse_full:
mov eax, PURSE_FULL
stc
RET
purse_crowded:
mov eax, PURSE_CROWDED
stc
RET
END

FN purse_take
mov ecx, [rsi + PURSE_used]
add ecx, PURSE_SIZE / 4
lea rdx, [rdi - ACCOUNT_purse]
rep movsd
TOUCH rdx
RET
END

FN purse_swap, rbx, rbp, r12, r13
mov rbx, rdi
mov rbp, rsi
AT r12, purse_first
AT r13, purse_changes
mov rsi, rdx
mov rdi, r13
mov ecx, 8
rep movsq
xor ecx, ecx
1: neg dword ptr [r13 + rcx * 8 + 4]
inc ecx
cmp ecx, 4
jb 1b
mov rdi, rbx
mov rsi, r13
mov edx, 8
mov rcx, r12
call purse_try
mov edx, 0
jc 3f
xor ecx, ecx
2: neg dword ptr [r13 + rcx * 8 + 4]
inc ecx
cmp ecx, 8
jb 2b
mov rdi, rbp
mov rsi, r13
mov edx, 8
AT rcx, purse_second
call purse_try
mov edx, 1
jc 3f
mov rdi, rbx
mov rsi, r12
call purse_take
mov rdi, rbp
AT rsi, purse_second
call purse_take
clc
3: RET
END

FN vault_plan, rbx, rbp, r12, r13, r14
mov rbx, rdi
mov r14, rsi
mov rbp, rdx
mov r13, rsi
neg r13
cmovs r13, rsi
mov eax, [rbx + PURSE_slots]
sub eax, [rbx + PURSE_used]
push rax
AT r12, lock_values
1: mov rdi, rbx
movzx esi, word ptr [r12]
mov [rbp], esi
call purse_count
test r14, r14
jns 3f
mov ecx, STACK_MAX
sub ecx, eax
test eax, eax
mov eax, ecx
jnz 3f
xor eax, eax
cmp dword ptr [rsp], 0
jle 3f
mov eax, ecx
3: mov ecx, eax
mov rax, r13
xor edx, edx
movzx esi, word ptr [r12 + 2]
div rsi
cmp rax, rcx
cmova rax, rcx
imul rsi, rax
sub r13, rsi
test r14, r14
js 4f
neg eax
jmp 5f
4: test eax, eax
jz 5f
cmp ecx, STACK_MAX
jne 5f
dec dword ptr [rsp]
5: mov [rbp + 4], eax
add rbp, 8
add r12, 4
AT rax, lock_values + lock_values_rows * 4
cmp r12, rax
jne 1b
mov dword ptr [rbp], CHANGE_VAULT
mov [rbp + 4], r14d
pop rax
mov edx, lock_values_rows + 1
neg r13
RET
END
