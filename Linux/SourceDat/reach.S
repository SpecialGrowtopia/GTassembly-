#include "core.inc"

.equ REACH_HAND, 6
.equ REACH_BODY, 4
.equ REACH_STEPS, 10

ROOM marks, WORLD_TILES*4
ROOM marks_turn, 4, 4
ROOM path_queue, WORLD_TILES*4

FN marks_new
AT r10, marks
mov r11d, [rip + marks_turn]
inc r11d
mov [rip + marks_turn], r11d
RET
END

FN around, rdx
mov eax, esi
xor edx, edx
mov ecx, WORLD_WIDE
div ecx
lea ecx, [rsi - 1]
test edx, edx
jz 1f
call [rsp]
jc 5f
1: lea ecx, [rsi + 1]
cmp edx, WORLD_WIDE - 1
je 2f
call [rsp]
jc 5f
2: lea ecx, [rsi - WORLD_WIDE]
test eax, eax
jz 3f
call [rsp]
jc 5f
3: lea ecx, [rsi + WORLD_WIDE]
cmp eax, WORLD_HIGH - 1
je 4f
call [rsp]
jc 5f
4: clc
5: RET
END

FN tile_solid, rax, rcx, rdx, rsi, rdi
movzx eax, word ptr [r14 + rcx * 8 + PLACE_tiles]
ITEM_AT rax
movzx edx, byte ptr [rax + ITEM_kind]
cmp edx, IS_GATE
je 2f
cmp byte ptr [rax + ITEM_solid], 1
jne 1f
AT rax, kinds
test byte ptr [rax + rdx], KIND_OPEN
jnz 1f
stc
RET
1: clc
RET
2: test byte ptr [r14 + rcx * 8 + PLACE_tiles + TILE_flags], TILE_PUBLIC
jnz 1b
mov edi, ecx
xor esi, esi
call tile_can
RET
END

FN path_step, rax, rdx
cmp [r10 + rcx * 4], r11d
je 1f
mov [r10 + rcx * 4], r11d
call tile_solid
jc 2f
cmp ecx, ebp
je 3f
mov eax, r8d
shl eax, 16
or eax, ecx
mov [rbx + r9 * 4], eax
inc r9d
2: clc
1: RET
3: stc
RET
END

FN path_open, rbx, rbp, r12, r13
cmp edi, esi
je 3f
mov ebp, esi
mov r13d, edx
call marks_new
AT rbx, path_queue
mov [rbx], edi
mov [r10 + rdi * 4], r11d
xor r12d, r12d
mov r9d, 1
1: cmp r12d, r9d
jae 2f
mov r8d, [rbx + r12 * 4]
inc r12d
movzx esi, r8w
shr r8d, 16
cmp r8d, r13d
jae 1b
inc r8d
AT rdx, path_step
call around
jnc 1b
clc
RET
2: stc
3: RET
END

FN body_tile
cvttss2si ecx, [r15 + PLAYER_place_x]
cvttss2si edx, [r15 + PLAYER_place_y]
GO body_index
END

FN body_index
add ecx, 10
shr ecx, 5
mov eax, WORLD_WIDE - 1
cmp ecx, eax
cmova ecx, eax
add edx, 15
shr edx, 5
mov eax, WORLD_HIGH - 1
cmp edx, eax
cmova edx, eax
GO tile_index
END

FN stand_tile
cvttss2si ecx, [r15 + PLAYER_place_x]
shr ecx, 5
cvttss2si edx, [r15 + PLAYER_place_y]
shr edx, 5
GO tile_index
END

FN tile_index
imul eax, edx, WORLD_WIDE
add eax, ecx
RET
END

FN tile_near, rbx
mov r8d, ecx
mov ebx, edx
mov eax, edi
xor edx, edx
mov ecx, WORLD_WIDE
div ecx
sub edx, r8d
add edx, esi
sub eax, ebx
add eax, esi
add esi, esi
cmp esi, edx
jb 1f
cmp esi, eax
1: RET
END

FN is_staff
mov rax, [r15 + PLAYER_account]
cmp byte ptr [rax + ACCOUNT_role], ROLE_PLAYER
RET
END

FN tile_far
call is_staff
jne 1f
call stand_tile
mov esi, REACH_HAND
GO tile_near
1: clc
RET
END

FN tile_reach, rbx, rbp
mov ebx, edi
call is_staff
jne 1f
test dword ptr [r15 + PLAYER_status], STATUS_GHOST
jnz 1f
call body_tile
mov ebp, eax
mov esi, REACH_BODY
call tile_near
jc 2f
mov edi, ebp
mov esi, ebx
mov edx, REACH_STEPS
GO path_open
1: clc
2: RET
END
