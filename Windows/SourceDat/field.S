#include "core.inc"

ROOM empty_text, 8, 8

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
