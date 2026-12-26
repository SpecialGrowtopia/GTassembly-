#include "core.inc"
#include "tables/table.inc"

.equ LENS_FOR, 90
.equ PINEAPPLE, 2734
.equ SUPER_PINEAPPLE, 4752
.equ SPIKY_PINEAPPLE, 8520

CONST
#include "tables/lenses.inc"

FN use_lens
AT rsi, lens_busy
cmp dword ptr [r14 + LIVE_lens], 0
jne 8f
call spot_solid
jnc 3f
AT rsi, lens_full
8: BUBBLE
stc
RET
3: inc eax
mov [r14 + LIVE_lens], eax
mov eax, [rip + now_s]
add eax, LENS_FOR
mov [r14 + LIVE_lens_end], eax
mov edi, lens_looks_rows
call dice
AT rcx, lens_looks
movzx eax, word ptr [rcx + rax * 2]
mov [r14 + LIVE_lens_look], eax
AT rsi, tile_send
call lens_show
HERALD lens_on
clc
RET
END

FN lens_show
mov edi, [r14 + LIVE_lens]
dec edi
js 1f
cmp word ptr [r14 + rdi * 8 + PLACE_tiles], 0
jne 1f
mov eax, [r14 + LIVE_lens_look]
push rdi
push rdi
mov [r14 + rdi * 8 + PLACE_tiles], ax
call rsi
pop rdi
pop rdi
and word ptr [r14 + rdi * 8 + PLACE_tiles], 0
1: RET
END

FN lens_shut
xor edi, edi
xchg edi, [r14 + LIVE_lens]
dec edi
js 1f
GO tile_send
1: RET
END

FN lens_tick
cmp dword ptr [r14 + LIVE_lens], 0
je 1f
mov eax, [rip + now_s]
cmp eax, [r14 + LIVE_lens_end]
jb 1f
TELL_WORLD lens_gone
GO lens_shut
1: RET
END

FN lens_hit, rbx
lea eax, [rdi + 1]
cmp eax, [r14 + LIVE_lens]
clc
jne 1f
cmp word ptr [r14 + rdi * 8 + PLACE_tiles], 0
clc
jne 1f
call lens_shut
mov edi, lens_prizes_rows
call dice
AT rcx, lens_prizes
movzx ebx, word ptr [rcx + rax * 2]
mov edi, ebx
call item_return
ITEM_NAME rbx
TELL_WORLD lens_won, str [r15+PLAYER_name], str rbx
stc
1: RET
END

FN guzzler_feed
cmp r12d, PINEAPPLE
je 1f
cmp r12d, SPIKY_PINEAPPLE
je 1f
cmp r12d, SUPER_PINEAPPLE
stc
jne 9f
1: mov edi, r12d
or esi, -1
call bag_change
jc 9f
mov edi, PINEAPPLE
cmp r12d, SUPER_PINEAPPLE
cmove edi, r12d
call buff_give
cmp r12d, SUPER_PINEAPPLE
je 2f
inc word ptr [r14 + rbx * 2 + PLACE_values]
TOUCH r14
mov edi, 4
call dice
cmp ax, [r14 + rbx * 2 + PLACE_values]
jb 2f
movzx eax, word ptr [r14 + rbx * 2 + PLACE_values]
imul eax, eax, 25
BUBBLE guzzler_yum, num rax
clc
RET
2: call tile_gone
BUBBLE guzzler_boom
clc
9: RET
END
