#include "core.inc"

ROOM empty_text, 8, 8

.equ PERSON_PREFIX, 10

CONST
person_key: .ascii "LockAdmin#"

FN key_check
push rdi
call key_number
pop rdi
jc 1f
cmp eax, 1
jne 1f
or r13d, edi
1: RET
END

FN key_clamp
push rdx
push rdi
call key_number
pop rdi
pop rdx
jc 1f
cmp eax, edi
cmovl eax, edi
cmp eax, edx
cmovg eax, edx
clc
1: RET
END

FN ticks, rbx, rbp, r12, r13
mov r12d, edi
xor r13d, r13d
mov ebp, 1
1: cmp ebp, [rip + piece_count]
jae 2f
AT rax, pieces
AT rcx, heard_text
movzx esi, word ptr [rax + rbp * 2 - 2]
movzx edx, word ptr [rax + rbp * 2]
inc ebp
movzx ebx, word ptr [rcx + rdx]
sub ebx, '0'
cmp ebx, 1
ja 1b
add rsi, rcx
cmp [rsi], r12b
jne 1b
inc rsi
call number_read
jc 1b
cmp eax, 31
ja 1b
mov ecx, eax
shl ebx, cl
or r13d, ebx
or r12d, 1 << 8
jmp 1b
2: mov eax, r13d
bt r12d, 8
cmc
RET
END

FN people_off, rbp, r12
mov r12, rdi
mov ebp, 1
1: cmp ebp, [rip + piece_count]
jae 2f
AT rax, pieces
AT rcx, heard_text
movzx esi, word ptr [rax + rbp * 2 - 2]
movzx edx, word ptr [rax + rbp * 2]
inc ebp
cmp word ptr [rcx + rdx], '0'
jne 1b
add rsi, rcx
AT rdi, person_key
mov ecx, PERSON_PREFIX
repe cmpsb
jne 1b
call number_read
jc 1b
mov esi, eax
mov edi, ebx
call r12
jmp 1b
2: RET
END

FN key_words, rbx
mov ebx, edi
call key
mov rdi, rax
mov esi, ebx
jc 1f
GO text_clean
1: AT rax, empty_text
mov byte ptr [rax], 0
xor ecx, ecx
RET
END
