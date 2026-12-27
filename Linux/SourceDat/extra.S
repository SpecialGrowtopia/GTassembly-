#include "core.inc"

.macro EXTRA kind, number, size, act, note=0
.byte \kind, \number, \size, \note
.ifb \act
.long 0
.else
LINK \act
.endif
.endm
.equ EXTRA_SIZE, 8

CONST
.balign 4
extras:
#include "tables/extras.inc"

FN wide_extra
AT rdx, extras
1: cmp [rdx], r8b
lea rdx, [rdx + EXTRA_SIZE]
jne 1b
movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags]
and eax, TILE_LOCKED
neg rax
or byte ptr [rdi + rax - 2], TILE_EXTRA
push rdx
mov dl, [rdx - EXTRA_SIZE + 3]
call note_own
pop rdx
mov al, [rdx - EXTRA_SIZE + 1]
stosb
movzx ecx, byte ptr [rdx - EXTRA_SIZE + 2]
push rdi
xor eax, eax
rep stosb
cmp [rdx - 4], eax
je 2f
pop rdi
lea rcx, [rdx - 4]
FOLLOW rcx
GO rax
2: pop rax
RET
END
