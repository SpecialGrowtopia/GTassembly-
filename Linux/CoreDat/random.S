#include "core.inc"

ROOM dice_state, 8, 8

FN random_open
AT rdi, dice_state
mov esi, 8
C RAND_bytes
clc
RET
END

FN dice
movabs rax, 0xA0761D6478BD642F
add rax, [rip + dice_state]
mov [rip + dice_state], rax
movabs rdx, 0xE7037ED1A0B428DB
xor rdx, rax
mul rdx
xor rax, rdx
shr rax, 32
mov edi, edi
imul rax, rdi
shr rax, 32
RET
END
