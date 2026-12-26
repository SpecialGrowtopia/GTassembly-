#include "core.inc"

.equ LIST_SIZE, 4096

ROOM list_text, LIST_SIZE

FN my_purse
mov rdi, [r15 + PLAYER_account]
add rdi, ACCOUNT_purse
RET
END

FN bag_plan
call my_purse
AT rcx, purse_first
GO purse_try
END

FN bag_take
call my_purse
AT rsi, purse_first
GO purse_take
END

FN bag_count
call my_purse
GO purse_count
END

FN changes_tell, rbx, rbp
mov rbx, rsi
mov ebp, edx
1: mov edi, [rbx]
mov esi, [rbx + 4]
cmp edi, GEM_ITEM
je 2f
cmp edi, CHANGE_SLOTS
jae 2f
call bag_tell
2: add rbx, 8
dec ebp
jnz 1b
RET
END

FN changes_list, rbx, rbp, r12
mov rbx, rsi
mov ebp, edx
AT r12, list_text
mov byte ptr [r12], 0
1: cmp dword ptr [rbx + 4], 0
jle 3f
cmp dword ptr [rbx], CHANGE_SLOTS
jae 3f
AT rax, list_text
cmp r12, rax
je 2f
mov rdi, r12
AT r8, list_text + LIST_SIZE - 1
FILL list_separator
mov r12, rdi
2: mov ecx, [rbx]
ITEM_NAME rcx
mov rdi, r12
AT r8, list_text + LIST_SIZE - 1
FILL list_item, num [rbx+4], str rcx
mov r12, rdi
3: add rbx, 8
dec ebp
jnz 1b
AT rax, list_text
RET
END
