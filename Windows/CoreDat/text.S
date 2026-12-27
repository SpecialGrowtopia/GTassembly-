#include "core.inc"

FN fill, rbx, rbp, r12
mov rbx, rcx
mov r9d, edx
1: cmp rdi, r8
jae 9f
lodsb
cmp al, 8
jbe 2f
stosb
jmp 1b
2: movzx ecx, al
sub ecx, 1
jb 9f
mov rax, [rbx + rcx * 8]
add ecx, ecx
mov edx, r9d
shr edx, cl
and edx, 3
jnz 5f
test rax, rax
jz 1b
3: mov cl, [rax]
inc rax
test cl, cl
jz 1b
cmp rdi, r8
jae 9f
mov [rdi], cl
inc rdi
jmp 3b
5: mov r10, rsi
mov r12, r8
cmp edx, 2
je 6f
cdqe
ja 7f
6: call number_put
4: mov rsi, r10
mov r8, r12
jmp 1b
7: mov eax, eax
lea rcx, [rdi + 27]
cmp rcx, r8
jae 9f
call comma_put
dec rdi
jmp 4b
9: mov byte ptr [rdi], 0
RET
END

FN number_put
sub rsp, 24
lea rsi, [rsp + 24]
mov r11, rsi
mov ecx, 10
mov rdx, rax
neg rax
cmovs rax, rdx
sar rdx, 63
push rdx
1: xor edx, edx
div rcx
add dl, '0'
dec rsi
mov [rsi], dl
test rax, rax
jnz 1b
pop rdx
test rdx, rdx
jz 2f
dec rsi
mov byte ptr [rsi], '-'
2: mov rcx, r11
sub rcx, rsi
mov rax, r8
sub rax, rdi
cmp rcx, rax
cmova rcx, rax
rep movsb
add rsp, 24
RET
END

FN digits_put
mov r8d, 10
lea rsi, [rdi + rcx]
push rsi
1: dec rsi
xor edx, edx
div r8d
add dl, '0'
mov [rsi], dl
dec ecx
jnz 1b
pop rdi
RET
END

FN line
AT rdi, line_text
lea r8, [rdi + LINE_SIZE - 1]
call fill
AT rax, line_text
RET
END

FN text_hash
mov eax, 0x811c9dc5
1: movzx ecx, byte ptr [rsi]
inc rsi
test ecx, ecx
jz 2f
xor eax, ecx
imul eax, eax, 0x01000193
jmp 1b
2: RET
END

FN text_same
1: mov al, [rdi]
cmp al, [rsi]
jne 2f
inc rdi
inc rsi
test al, al
jnz 1b
2: RET
END

FN text_read
AT rdi, heard_text
AT r8, pieces
mov r9, rdi
and word ptr [r8], 0
mov ecx, 1
1: sub edx, 1
jb 4f
lodsb
cmp al, '|'
je 3f
cmp al, 32
jae 2f
cmp al, 10
je 3f
cmp al, 13
je 5f
cmp al, 9
jne 1b
2: cmp al, 127
je 1b
5: stosb
jmp 1b
3: mov byte ptr [rdi], 0
inc rdi
mov eax, edi
sub eax, r9d
mov [r8 + rcx * 2], ax
inc ecx
jmp 1b
4: mov byte ptr [rdi], 0
mov [rip + piece_count], ecx
RET
END

FN key, rbx
AT r9, pieces
AT r10, heard_text
mov r8d, [rip + piece_count]
dec r8d
mov ebx, 2
1: xor ecx, ecx
2: cmp ecx, r8d
jae 4f
movzx eax, word ptr [r9 + rcx * 2]
add rax, r10
xor edx, edx
3: mov dil, [rax + rdx]
cmp dil, [rsi + rdx]
jne 5f
inc edx
test dil, dil
jnz 3b
movzx eax, word ptr [r9 + rcx * 2 + 2]
add rax, r10
RET
5: add ecx, ebx
jmp 2b
4: dec ebx
jnz 1b
xor eax, eax
stc
RET
END

FN key_number
call key
mov rsi, rax
jc 9f
1: lodsb
cmp al, 32
je 1b
cmp al, '+'
je 2f
dec rsi
2: call number_read
jc 9f
movsxd rcx, eax
cmp rcx, rax
je 9f
3: stc
9: RET
END

FN number_read
xor eax, eax
xor ecx, ecx
mov dl, [rsi]
cmp dl, '-'
sete dil
jne 1f
inc rsi
1: mov cl, [rsi]
sub ecx, '0'
cmp ecx, 9
ja 2f
imul rax, rax, 10
jo 3f
add rax, rcx
jo 3f
inc rsi
mov dl, '0'
jmp 1b
2: cmp cl, 32 - '0'
jne 4f
inc rsi
mov cl, [rsi]
sub cl, '0'
jmp 2b
4: cmp cl, -'0'
jne 3f
cmp dl, '0'
jne 3f
mov rcx, rax
neg rcx
test dil, dil
cmovnz rax, rcx
clc
RET
3: xor eax, eax
stc
RET
END

.globl line_text, heard_text, pieces, piece_count
ZERO
.balign 16
line_text: .zero LINE_SIZE
heard_text: .zero TEXT_LIMIT + 8
pieces: .zero TEXT_LIMIT * 2 + 8
piece_count: .long 0
