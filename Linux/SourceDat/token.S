#include "core.inc"
#include "login.inc"

FN form_find
mov rdx, rdi
1: mov r8, rdx
2: mov al, [r8]
test al, al
jz 4f
cmp al, [rsi]
jne 3f
inc r8
inc rsi
jmp 2b
3: cmp al, '='
jne 5f
cmp byte ptr [rsi], 0
jne 5f
lea rax, [r8 + 1]
RET
4: stc
RET
5: sub r8, rdx
sub rsi, r8
6: mov al, [rdx]
inc rdx
cmp al, '&'
je 1b
test al, al
jnz 6b
stc
RET
END

FN url_decode, rbx
xor ebx, ebx
1: lodsb
cmp al, dl
je 4f
test al, al
jz 4f
cmp al, '%'
jne 3f
mov al, [rsi]
call hex_digit
jc 2f
shl eax, 4
mov ecx, eax
mov al, [rsi + 1]
call hex_digit
jc 2f
or eax, ecx
add rsi, 2
jmp 3f
2: inc ebx
mov al, '%'
3: stosb
jmp 1b
4: mov byte ptr [rdi], 0
neg ebx
RET
END

FN hex_digit
movzx eax, al
sub eax, '0'
cmp eax, 10
jb 1f
or eax, 32
sub eax, 'a' - '0'
cmp eax, 6
cmc
jc 2f
add eax, 10
1: clc
2: RET
END

FN base64_read, rbx
xor ebx, ebx
xor ecx, ecx
mov r8d, 1
1: movzx eax, byte ptr [rsi]
inc rsi
test eax, eax
jz 5f
cmp eax, ' '
je 1b
cmp eax, 9
je 1b
cmp eax, 13
je 1b
cmp eax, '='
je 4f
test ecx, ecx
js 8f
AT rdx, base64_ranges
2: movzx r9d, byte ptr [rdx]
sub r9d, 1
jb 8f
inc r9d
mov r10d, eax
sub r10d, r9d
movzx r9d, byte ptr [rdx + 1]
add rdx, 3
cmp r10d, r9d
jae 2b
movzx eax, byte ptr [rdx - 1]
add eax, r10d
shl r8d, 6
or r8d, eax
inc ebx
test ebx, 3
jnz 1b
bswap r8d
shr r8d, 8
mov [rdi], r8d
add rdi, 3
mov r8d, 1
jmp 1b
4: or ecx, -1
jmp 1b
5: and ebx, 3
jz 7f
dec ebx
jz 8f
neg ebx
lea ecx, [rbx * 2 + 6]
shr r8d, cl
neg ebx
cmp ebx, 1
je 6f
rol r8w, 8
mov [rdi], r8w
add rdi, 2
jmp 7f
6: mov [rdi], r8b
inc rdi
7: clc
RET
8: stc
RET
END

FN seal_open
AT rdi, seal_key
mov esi, 32
C RAND_bytes
cmp eax, 1
RET
END

FN seal_run, rbx, rbp, r12, r13, r14
lea r12, [rdi + SEAL_NONCE]
mov r13, rsi
mov r14d, edx
mov ebp, ecx
C EVP_CIPHER_CTX_new
mov rbx, rax
cmp rax, 1
jb 2f
C EVP_aes_256_gcm
mov rdi, rbx
mov rsi, rax
xor edx, edx
AT rcx, seal_key
lea r8, [r12 - SEAL_NONCE]
mov r9d, ebp
C EVP_CipherInit_ex
push rax
mov rdi, rbx
mov rsi, r12
mov rdx, rsp
mov rcx, r13
test ebp, ebp
cmovz rsi, r13
cmovz rcx, r12
mov r8d, r14d
C EVP_CipherUpdate
test ebp, ebp
jnz 1f
call seal_tag
1: mov rdi, rbx
lea rsi, [r12 + r14]
mov rdx, rsp
C EVP_CipherFinal_ex
pop rcx
mov r13d, eax
test ebp, ebp
jz 1f
call seal_tag
1: mov rdi, rbx
C EVP_CIPHER_CTX_free
cmp r13d, 1
2: RET
END

FN seal_tag
mov rdi, rbx
mov esi, 0x11
sub esi, ebp
mov edx, SEAL_TAG
lea rcx, [r12 + r14]
C EVP_CIPHER_CTX_ctrl
RET
END

FN seal, rbx, rbp, r12
mov rbx, rdi
mov r12, rsi
mov ebp, edx
mov byte ptr [rbx], SEAL_MARK
lea rdi, [rbx + 1]
mov esi, SEAL_NONCE
C RAND_bytes
lea rdi, [rbx + 1]
mov rsi, r12
mov edx, ebp
mov ecx, 1
call seal_run
lea eax, [rbp + SEAL_EXTRA]
RET
END

FN unseal
sub edx, SEAL_EXTRA
jb 1f
cmp edx, SEAL_TEXT + 1
cmc
jc 1f
cmp byte ptr [rsi], SEAL_MARK
jne 2f
mov byte ptr [rdi + rdx], 0
xchg rsi, rdi
inc rdi
xor ecx, ecx
call seal_run
1: RET
2: stc
RET
END

CONST
base64_ranges:
.byte 'A', 26, 0, 'a', 26, 26, '0', 10, 52, '+', 1, 62, '/', 1, 63, '-', 1, 62, '_', 1, 63, 0

ROOM seal_key, 32
