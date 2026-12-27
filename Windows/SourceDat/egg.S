#include "core.inc"
#include "tables/table.inc"

.equ EASTER, 32
.equ BUNNY, 610
.equ EGG_FULL, 2001
.equ BASKET, 2558
.equ BASKET_FULL, 2560
.equ BASKET_LASTS, 1800
.equ FLOWER, 3462
.equ CANNON, 8056
.equ BASKET_PULL, 29040
.equ BUNNY_PULL, 29041

CONST
#include "tables/eggs.inc"

FN egg_lay
mov edi, r12d
or esi, -1
call bag_change
jc 9f
mov word ptr [rbp], BUNNY
mov word ptr [r14 + rbx * 2 + PLACE_values], 1
TOUCH r14
mov edi, ebx
GO tile_send
9: RET
END

FN feed_bunny
cmp r12d, 611
stc
jne 9f
movzx eax, word ptr [r14 + rbx * 2 + PLACE_values]
cmp eax, EGG_FULL
jae 8f
mov edi, r12d
or esi, -1
call bag_change
jc 8f
inc word ptr [r14 + rbx * 2 + PLACE_values]
TOUCH r14
mov edi, ebx
call tile_send
movzx eax, word ptr [r14 + rbx * 2 + PLACE_values]
xor edx, edx
mov ecx, 10
div ecx
BUBBLE egg_size, num rax, num rdx
8: clc
9: RET
END

FN bunny_extra
movzx eax, word ptr [r14 + rbx * 2 + PLACE_values]
stosd
RET
END

FN bunny_hit
test edx, edx
jnz 9f
movzx eax, word ptr [r14 + rbx * 2 + PLACE_values]
and word ptr [r14 + rbx * 2 + PLACE_values], 0
AT rcx, egg_sizes
xor edi, edi
1: cmp ax, [rcx + rdi * 2]
jbe 2f
inc edi
cmp edi, egg_sizes_rows - 1
jb 1b
2: test edi, edi
jz 8f
add edi, BUNNY_PULL - 1
call pull
mov edx, ebx
call drop_tile
FX hatch
RET
8: BUBBLE egg_splat
FX egg
9: RET
END

FN basket_found
mov edi, BASKET
or esi, -1
call row_put
mov edi, BASKET_FULL
mov esi, 1
call row_put
call rows_trade
jc 9f
mov edi, 5934
call guild_brew
sbb edx, edx
and edx, BASKET_LASTS / 4
add edx, BASKET_LASTS * 3 / 4
mov rcx, [r15 + PLAYER_account]
mov [rcx + STAT_basket], edx
TOUCH rcx
mov edi, BASKET_FULL
call clothes_use
TELL basket_got
9: RET
END

FN basket_tick, rbx
EACH qword ptr [rip + online]
mov rbx, [r15 + PLAYER_account]
test rbx, rbx
jz 9f
test r14, r14
jz 9f
cmp dword ptr [rbx + STAT_basket], 0
je 9f
dec dword ptr [rbx + STAT_basket]
jnz 9f
TOUCH rbx
call basket_ready
9: ENDEACH
RET
END

FN basket_ready
mov edi, BASKET_FULL
or esi, -1
call row_put
mov edi, BASKET
mov esi, 1
call row_put
call rows_trade
jc 9f
mov edi, BASKET_PULL
call trek_give
mov edi, FLOWER
call wearing
jc 9f
mov edi, 4
call dice
test eax, eax
jnz 9f
mov edi, BASKET_PULL
call trek_give
9: RET
END

FN use_bilby
mov rcx, [r15 + PLAYER_account]
cmp dword ptr [rcx + STAT_basket], 1
jbe 1f
mov dword ptr [rcx + STAT_basket], 1
clc
RET
1: BUBBLE bilby_waits
stc
RET
END

FN cannon_shot, r12, r13
call hand_item
cmp eax, CANNON
jne 9f
AT r13, egg_fuels
mov r12d, egg_fuels_rows
1: movzx edi, word ptr [r13]
call wearing
jnc 2f
add r13, 4
dec r12d
jnz 1b
BUBBLE cannon_empty
9: RET
2: movzx edi, word ptr [r13]
or esi, -1
call bag_change
mov edi, ebx
call other_at
jc 9b
push r15
mov r15, rax
movzx edi, word ptr [r13 + 2]
mov esi, 1
call prize_give
pop r15
FX egg
RET
END
