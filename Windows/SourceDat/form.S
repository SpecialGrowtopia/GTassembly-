#include "core.inc"
#include "login.inc"

ROOM form_raw, TEXT_LIMIT+4
ROOM form_text, TEXT_LIMIT+4

CONST
form_name: .asciz "growId"
form_password: .asciz "password"
form_signup: .asciz "reg"
folds: .ascii "ol2eas6t89"

FN login_read, rbx, rbp
mov rbx, rdi
xor edx, edx
AT rdi, form_text
call url_decode
jc 9f
AT rsi, form_text
AT rdi, form_raw
call base64_read
jc 9f
mov byte ptr [rdi], 0
AT rsi, form_raw
mov rbp, rdi
sub rbp, rsi
cmp rbp, 1
jb 9f
mov rdi, rsi
mov esi, ebp
lea rdx, [rbx + LOGIN_digest]
C SHA256
AT rsi, form_raw
cmp byte ptr [rsi], SEAL_MARK
jne 1f
mov dword ptr [rbx + LOGIN_digest_size], DIGEST_SIZE
AT rdi, form_text
AT rsi, form_raw
mov edx, ebp
call unseal
jnc 2f
lea rdi, [rbx + LOGIN_key_size]
lea rsi, [rbx + LOGIN_digest_size]
mov ecx, DIGEST_SIZE + 4
rep movsb
clc
RET
1: AT rdi, form_raw
C strlen
cmp rax, rbp
stc
jne 9f
AT rsi, form_raw
AT rdi, form_text
lea ecx, [rbp + 1]
rep movsb
2: AT rsi, form_name
lea rdi, [rbx + LOGIN_name_size]
mov edx, NAME_LIMIT
call form_take
jc 9f
AT rsi, form_password
lea rdi, [rbx + LOGIN_password_size]
mov edx, PASSWORD_LIMIT
call form_take
jc 9f
AT rdi, form_text
AT rsi, form_signup
call form_find
jc 3f
cmp byte ptr [rax], '1'
jne 3f
mov al, [rax + 1]
cmp al, '&'
je 4f
test al, al
jnz 3f
4: inc byte ptr [rbx + LOGIN_signup]
lea rdi, [rbx + LOGIN_password]
mov rsi, rdi
xor edx, edx
call url_decode
lea rsi, [rbx + LOGIN_password]
sub rdi, rsi
mov [rbx + LOGIN_password_size], edi
3: mov rdi, rbx
call login_key
clc
9: RET
END

FN login_key
lea rsi, [rdi + LOGIN_name]
mov ecx, [rdi + LOGIN_name_size]
mov [rdi + LOGIN_key_size], ecx
add rdi, LOGIN_key
GO key_fold
END

FN key_fold
5: lodsb
lea edx, [rax - 'A']
lea r8d, [rax + 32]
cmp dl, 26
cmovb eax, r8d
stosb
dec ecx
jnz 5b
RET
END

FN form_take, rbx, rbp
mov rbx, rdi
mov ebp, edx
AT rdi, form_text
call form_find
jc 3f
mov rsi, rax
lea rdi, [rbx + 4]
xor ecx, ecx
1: lodsb
cmp al, '&'
je 2f
test al, al
jz 2f
cmp ecx, ebp
cmc
jc 3f
stosb
inc ecx
jmp 1b
2: mov byte ptr [rdi], 0
mov [rbx], ecx
cmp ecx, 1
3: RET
END

FN name_check, rbx, rbp, r12
mov rbx, rdi
mov ebp, esi
lea edx, [rbp - 3]
AT rax, login_name_length
cmp edx, 18 - 3
ja 9f
xor r12d, r12d
xor ecx, ecx
1: movzx edx, byte ptr [rbx + rcx]
inc ecx
lea eax, [rdx - '0']
cmp eax, 10
jb 3f
mov r12d, ecx
or edx, 32
sub edx, 'a'
cmp edx, 26
jae 8f
3: cmp ecx, ebp
jb 1b
AT rsi, reserved_names
4: xor ecx, ecx
5: lodsb
cmp al, ' '
jbe 6f
call letter_fold
mov edx, eax
mov al, [rbx + rcx]
inc ecx
call letter_fold
cmp al, dl
je 5b
or ecx, 64
jmp 5b
6: cmp ecx, ebp
je 7f
cmp ecx, r12d
je 7f
test al, al
jnz 4b
clc
RET
7: AT rax, login_name_reserved
stc
RET
8: AT rax, login_name_characters
9: stc
RET
END

FN letter_fold
movzx eax, al
lea r8d, [rax - '0']
cmp r8d, 10
jae 1f
AT rax, folds
mov al, [rax + r8]
RET
1: or eax, 32
cmp al, 'i'
jne 2f
mov al, 'l'
2: RET
END

FN password_check
mov ecx, esi
sub esi, 6
AT rax, login_password_length
cmp esi, 64 - 6
ja 3f
AT rax, login_password_characters
AT r8, password_refused
1: movzx edx, byte ptr [rdi]
inc rdi
bt [r8], edx
jc 3f
dec ecx
jnz 1b
clc
RET
3: stc
RET
END

CONST
.balign 8
password_refused:
.quad 0x08000861ffffffff, 0x9000000100000000, -1, -1
