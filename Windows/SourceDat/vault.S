#include "core.inc"
#include "tables/table.inc"

CONST
#include "tables/money.inc"
vault_page: .asciz "show_world_lock_storage"

ROOM vault_rows, 64

FN lock_swap, rbx
AT rbx, swaps
1: cmp di, [rbx]
je 2f
add rbx, 8
AT rax, swaps + swaps_rows * 8
cmp rbx, rax
jb 1b
stc
RET
2: AT rsi, vault_rows
movzx eax, word ptr [rbx]
mov [rsi], eax
movzx eax, word ptr [rbx + 2]
neg eax
mov [rsi + 4], eax
movzx eax, word ptr [rbx + 4]
mov [rsi + 8], eax
movzx eax, word ptr [rbx + 6]
mov [rsi + 12], eax
mov edx, 2
call bag_plan
jc 3f
call bag_take
AT rsi, vault_rows
mov edx, 2
call changes_tell
movzx eax, word ptr [rbx + 2]
movzx ecx, word ptr [rbx]
ITEM_NAME rcx
movzx edx, word ptr [rbx + 6]
movzx ebx, word ptr [rbx + 4]
ITEM_NAME rbx
NOTICE lock_exchanged, num rax, str rcx, num rdx, str rbx
3: clc
RET
END

FN vault_open
SAY me, page, at vault_page
RET
END

FN on_vault
AT rdi, page + 4
mov word ptr [rdi], 0x9095
add rdi, 2
mov rax, [r15 + PLAYER_account]
mov eax, [rax + ACCOUNT_purse + PURSE_vault]
cmp eax, 128
jb 3f
cmp eax, 256
jb 2f
cmp eax, 65536
jb 1f
mov byte ptr [rdi], 0xCE
bswap eax
mov [rdi + 1], eax
add rdi, 5
jmp 4f
1: mov byte ptr [rdi], 0xCD
xchg al, ah
mov [rdi + 1], ax
add rdi, 3
jmp 4f
2: mov byte ptr [rdi], 0xCC
inc rdi
3: stosb
4: xor eax, eax
mov [rdi], eax
add rdi, 3
AT rax, page
sub edi, eax
sub edi, 4
mov [rax], edi
SAY me, vault, at page
RET
END

FN on_vault_change, rbx, rbp
KEYNUM type
jc 9f
lea ecx, [rax + 1]
test ecx, ~2
jnz 9f
mov ebx, eax
KEYNUM amount
jc 9f
test eax, eax
jle 9f
mov ebp, eax
imul ebx, eax
call my_purse
movsxd rsi, ebx
mov rcx, [rdi + PURSE_vault]
lea rax, [rcx + rsi]
mov edx, VAULT_MAX
AT r8, bank_short
test rax, rax
js 4f
AT r8, bank_limit
cmp rax, rdx
cmova rcx, rdx
ja 4f
AT rdx, vault_rows
call vault_plan
mov ecx, ebp
AT r8, bank_not_exact
AT rax, bank_no_room
mov ebp, edx
jz 1f
test ebx, ebx
cmovs r8, rax
jmp 4f
1: AT rsi, vault_rows
call bag_plan
AT r8, bank_no_room
jc 4f
call bag_take
AT rsi, vault_rows
lea edx, [rbp - 1]
call changes_tell
test ebx, ebx
jns 2f
AT rsi, vault_rows
lea edx, [rbp - 1]
call changes_list
NOTICE bank_received, str rax
2: call keep_now
GO on_vault
4: mov rsi, r8
BUBBLE , num rcx
GO on_vault
9: RET
END
