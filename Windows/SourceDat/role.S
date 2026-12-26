#include "core.inc"

.macro ROLE name, tag, hide, auto, instant, list:vararg
.set rights, 0
CAN_ADD \list
.long rights, \hide, \auto, \instant
LINK role_tag_\name
LINK role_word_\name
.endm

CONST
.balign 4
roles:
#include "tables/roles.inc"
.purgem ROLE
.macro ROLE name, tag, rest:vararg
role_tag_\name: .asciz "\tag"
role_word_\name: .asciz "\name"
.endm
#include "tables/roles.inc"

FN role_row
mov rax, [r15 + PLAYER_account]
movzx eax, byte ptr [rax + ACCOUNT_role]
GO role_at
END

FN role_at
imul eax, eax, ROLEROW_SIZE
AT rcx, roles
add rax, rcx
RET
END

FN can
call role_row
bt dword ptr [rax + ROLEROW_rights], edi
cmc
RET
END

FN role_tag
call role_row
lea rcx, [rax + ROLEROW_tag]
FOLLOW rcx
RET
END

FN role_name, rbx
call role_at
mov rbx, rax
lea rcx, [rbx + ROLEROW_word]
FOLLOW rcx
RET
END

FN role_read, rbx, rbp
mov rbp, rsi
xor ebx, ebx
1: mov eax, ebx
call role_name
mov rdi, rax
mov rsi, rbp
call text_same
mov eax, ebx
je 2f
inc ebx
cmp ebx, role_count
jb 1b
stc
2: RET
END

FN role_below
mov rcx, [r15 + PLAYER_account]
movzx ecx, byte ptr [rcx + ACCOUNT_role]
cmp ecx, ROLE_developer
je 1f
cmp edi, ecx
cmc
1: RET
END

FN name_fit
mov rcx, [r15 + PLAYER_account]
lea rax, [rcx + ACCOUNT_name]
lea rdx, [rcx + ACCOUNT_profile + PROFILE_fakename]
cmp byte ptr [rdx], 0
cmovne rax, rdx
mov [r15 + PLAYER_name], rax
RET
END
