#include "core.inc"
#include "login.inc"

.equ SALT_TEXT, 24
.equ HASH_TEXT, 44
.equ SCRYPT_MEMORY, 0x0C000000

.equ SCRYPT_LN, 15
.equ SCRYPT_R, 8
.equ SCRYPT_P, 1

INBOX hash_inbox, 64
WORKER hash_worker, hash_inbox

CONST
secret_head: .ascii "scrypt$ln="
secret_form: .asciz "scrypt$ln=\001,r=\002,p=\003$\004$\005"
.globl secret_nobody
secret_nobody: .asciz "scrypt$ln=15,r=8,p=1$bm9ib2R5IGxpdmVzIGhlcg==$AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA="

FN secret_number
xor eax, eax
1: movzx ecx, byte ptr [rsi]
inc rsi
sub ecx, '0'
cmp ecx, 9
ja 2f
lea eax, [rax + rax * 4]
lea eax, [rcx + rax * 2]
cmp eax, 1000
jb 1b
2: add ecx, '0'
cmp ecx, edx
jne 3f
cmp edi, eax
jb 3f
cmp eax, 1
RET
3: stc
RET
END

FN secret_read, rbx, rbp
mov rbx, rsi
mov rbp, rdi
mov rdi, rsi
AT rsi, secret_head
mov ecx, 10
repe cmpsb
jne 9f
mov rsi, rdi
mov edi, 17
mov edx, ','
call secret_number
jc 9f
mov [rbp], al
cmp word ptr [rsi], '=' << 8 | 'r'
jne 9f
add rsi, 2
mov edi, 8
call secret_number
jc 9f
mov [rbp + 1], al
cmp word ptr [rsi], '=' << 8 | 'p'
jne 9f
add rsi, 2
mov edi, 16
mov edx, '$'
call secret_number
jc 9f
mov [rbp + 2], al
cmp byte ptr [rsi + SALT_TEXT], '$'
jne 9f
mov rbx, rsi
lea rdi, [rsi + SALT_TEXT + 1]
C strlen
cmp eax, HASH_TEXT
jne 9f
lea rdi, [rbp + 4]
mov rsi, rbx
mov edx, SALT_TEXT
C EVP_DecodeBlock
cmp eax, 18
jne 9f
lea rdi, [rbp + 24]
lea rsi, [rbx + SALT_TEXT + 1]
mov edx, HASH_TEXT
C EVP_DecodeBlock
cmp eax, 33
jne 9f
clc
RET
9: stc
RET
END

FN secret_run, rbx
mov rbx, rdi
mov edx, eax
mov eax, 1
mov cl, [rbx]
shl eax, cl
mov ecx, eax
movzx eax, byte ptr [rbx + 1]
movzx r8d, byte ptr [rbx + 2]
mov rdi, rsi
mov esi, edx
lea rdx, [rbx + 4]
push 32
lea r9, [rbx + 64]
push r9
push SCRYPT_MEMORY
push r8
mov r9d, eax
mov r8d, ecx
mov ecx, 16
C EVP_PBE_scrypt
add rsp, 32
cmp eax, 1
RET
END

FN secret_check, rbx, rbp, r12, r13
mov rbp, rsp
sub rsp, 96
mov r12, rsi
mov r13d, edx
mov rsi, rdi
mov rdi, rsp
cmp byte ptr [rsi], 0
je 8f
test edx, edx
jz 8f
call secret_read
jc 8f
mov rdi, rsp
mov rsi, r12
mov eax, r13d
call secret_run
mov ebx, LOGIN_BUSY
jc 9f
lea rdi, [rsp + 24]
lea rsi, [rsp + 64]
mov edx, 32
C CRYPTO_memcmp
test eax, eax
jnz 8f
mov eax, [rsp]
and eax, 0xffffff
xor eax, SCRYPT_P << 16 | SCRYPT_R << 8 | SCRYPT_LN
mov rsp, rbp
clc
RET
8: mov ebx, LOGIN_WRONG
9: mov eax, ebx
mov rsp, rbp
stc
RET
END

FN secret_make, rbx, rbp, r12, r13
mov rbp, rsp
sub rsp, 176
mov rbx, rdi
mov r12, rsi
mov r13d, edx
lea rdi, [rsp + 4]
mov esi, 16
C RAND_bytes
mov dword ptr [rsp], SCRYPT_P << 16 | SCRYPT_R << 8 | SCRYPT_LN
mov rdi, rsp
mov rsi, r12
mov eax, r13d
call secret_run
jc 1f
lea rdi, [rsp + 96]
lea rsi, [rsp + 4]
mov edx, 16
C EVP_EncodeBlock
lea rdi, [rsp + 128]
lea rsi, [rsp + 64]
mov edx, 32
C EVP_EncodeBlock
lea rax, [rsp + 96]
lea rcx, [rsp + 128]
mov rdi, rbx
lea r8, [rbx + SECRET_LIMIT - 1]
FILL secret_form, num SCRYPT_LN, num SCRYPT_R, num SCRYPT_P, str rax, str rcx
mov rax, rdi
sub rax, rbx
clc
1: mov rsp, rbp
RET
END

FN secret_work, rbx, rbp
mov rbx, rdi
lea rsi, [rbx + LOGIN_password]
mov edx, [rbx + LOGIN_password_size]
cmp byte ptr [rbx + LOGIN_stored], 0
je 3f
lea rdi, [rbx + LOGIN_stored]
call secret_check
jnc 2f
mov ebp, eax
cmp eax, LOGIN_WRONG
jne 6f
lea rdi, [rbx + LOGIN_password]
mov rsi, rdi
xor edx, edx
call url_decode
jc 6f
lea rsi, [rbx + LOGIN_password]
sub rdi, rsi
cmp edi, [rbx + LOGIN_password_size]
je 6f
mov [rbx + LOGIN_password_size], edi
mov edx, edi
lea rdi, [rbx + LOGIN_stored]
call secret_check
mov ebp, eax
jc 6f
2: xor ebp, ebp
test eax, eax
jz 7f
3: xor ebp, ebp
lea rdi, [rbx + LOGIN_fresh]
lea rsi, [rbx + LOGIN_password]
mov edx, [rbx + LOGIN_password_size]
call secret_make
mov [rbx + LOGIN_fresh_size], eax
jnc 7f
and dword ptr [rbx + LOGIN_fresh_size], 0
cmp byte ptr [rbx + LOGIN_stored], 0
jne 7f
mov ebp, LOGIN_BUSY
6: cmp ebp, LOGIN_WRONG
jne 8f
cmp byte ptr [rbx + LOGIN_signup], 0
je 8f
mov ebp, LOGIN_TAKEN
8: mov [rbx + JOB_status], ebp
call 9f
clc
RET
7: call 9f
mov rdi, rbx
AT rax, login_finish
mov [rbx + JOB_work], rax
AT rsi, data_inbox
call job_post
jc 1f
stc
RET
1: mov dword ptr [rbx + JOB_status], LOGIN_BUSY
clc
RET
9: lea rdi, [rbx + LOGIN_password]
mov esi, PASSWORD_LIMIT + 4
C OPENSSL_cleanse
BACK
END
