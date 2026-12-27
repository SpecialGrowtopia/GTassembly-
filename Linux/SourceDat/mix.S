#include "core.inc"
#include "drop.inc"

.equ REPLICATOR, 12148
.equ ICY_IGLOO, 7454
.equ MIX_ROW, 12
.equ WINTER, 0x10
.equ CAR, 0x20
.equ IGLOO, 0x40
.equ LEAF, 0x80
.equ LEAF_BLOCK, 2790
.equ LABORATORY, 912
.equ FREEZE, 1368
.equ STACKS, 3
.equ DECEMBER, 12

CONST
.balign 4
#include "tables/mixes.inc"

ROOM stacks, STACKS*4

FN stacks_at, rbx, rbp, r12, r13
mov ebx, edi
lea rbp, [r14 + PLACE_drops]
mov r12d, [r14 + PLACE_drop_count]
xor r13d, r13d
1: sub r12d, 1
jb 3f
mov rsi, rbp
call pile_tile
cmp eax, ebx
jne 2f
inc r13d
cmp r13d, STACKS
ja 3f
mov eax, [rbp]
shl eax, 16
mov al, [rbp + DROP_count]
AT rcx, stacks
mov [rcx + r13 * 4 - 4], eax
2: add rbp, DROP_SIZE
jmp 1b
3: mov eax, r13d
RET
END

FN mix_find
mov eax, [rip + stacks]
mov ecx, [rip + stacks + 4]
mov edx, [rip + stacks + 8]
cmp eax, ecx
jbe 1f
xchg eax, ecx
1: cmp ecx, edx
jbe 2f
xchg ecx, edx
2: cmp eax, ecx
jbe 3f
xchg eax, ecx
3: movzx esi, dl
shl esi, 8
mov sil, cl
shl esi, 8
mov sil, al
shr eax, 16
shr edx, 16
shl rdx, 32
or rax, rdx
xor cx, cx
or rax, rcx
AT rdi, mixes
4: mov rcx, [rdi]
shl rcx, 16
shr rcx, 16
cmp rcx, rax
jne 5f
mov ecx, [rdi + 8]
and ecx, 0xFFFFFF
cmp ecx, esi
je 6f
5: add rdi, MIX_ROW
AT rcx, mixes_end
cmp rdi, rcx
jb 4b
stc
6: RET
END

FN mix_allowed
movzx edx, byte ptr [rdi + 11]
AT rsi, mix_elsewhere
test dl, CAR
jz 2f
cmp r12d, REPLICATOR
jne 9f
2: test dl, IGLOO
jz 4f
AT rsi, mix_igloo
mov ecx, [r14 + PLACE_wide]
mov eax, ebx
sub eax, ecx
jb 9f
add ecx, ebx
cmp ecx, [r14 + PLACE_count]
jae 9f
test ebx, ebx
jz 9f
cmp word ptr [r14 + rax * 8 + PLACE_tiles], ICY_IGLOO
jne 9f
cmp word ptr [r14 + rcx * 8 + PLACE_tiles], ICY_IGLOO
jne 9f
cmp word ptr [rbp - 8], ICY_IGLOO
jne 9f
cmp word ptr [rbp + 8], ICY_IGLOO
jne 9f
4: test dl, WINTER
jz 5f
push rdi
sub rsp, 16
mov rdi, rsp
call local_time
cmp byte ptr [rsp + 2], DECEMBER
lea rsp, [rsp + 16]
pop rdi
AT rsi, mix_winter
jne 9f
5: test dl, LEAF
jz 6f
AT rsi, mix_midnight
cmp r12d, LABORATORY
jne 9f
mov eax, ebx
add eax, [r14 + PLACE_wide]
cmp eax, [r14 + PLACE_count]
jae 9f
cmp word ptr [r14 + rax * 8 + PLACE_tiles], LEAF_BLOCK
jne 9f
push rdi
sub rsp, 16
mov rdi, rsp
call local_time
cmp dword ptr [rsp + 8], 0
lea rsp, [rsp + 16]
pop rdi
AT rsi, mix_midnight
jne 9f
6: clc
RET
9: stc
RET
END

FN mixer_hit, rbp, r12, r13
xor word ptr [rbp + TILE_flags], TILE_ON
TOUCH r14
mov edi, ebx
call tile_send
test word ptr [rbp + TILE_flags], TILE_ON
jnz 9f
mov edi, ebx
call stacks_at
AT rsi, mix_three
cmp eax, STACKS
je 3f
test eax, eax
jz 9f
jmp 8f
3: call mix_find
AT rsi, mix_wrong
jc 8f
call mix_allowed
jc 8f
mov rbp, rdi
xor r13d, r13d
1: movzx esi, word ptr [rbp + r13 * 2]
movzx edx, byte ptr [rbp + r13 + 8]
mov edi, ebx
call drop_spend
inc r13d
cmp r13d, STACKS
jb 1b
movzx r13d, word ptr [rbp + 6]
test byte ptr [rbp + 11], LEAF
jz 2f
mov edi, 4
call dice
lea r13d, [r13 + rax * 2]
mov edi, FREEZE
call buff_give
2: mov edi, r13d
movzx esi, byte ptr [rbp + 11]
and esi, 15
mov edx, ebx
call drop_tile
mov ecx, r13d
ITEM_NAME rcx
movzx edx, byte ptr [rbp + 11]
and edx, 15
BUBBLE mix_made, num rdx, str rcx
FX mixed
9: RET
8: GO feed_no
END
