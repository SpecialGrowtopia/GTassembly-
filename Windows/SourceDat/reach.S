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
div dword ptr [r14 + PLACE_wide]
lea ecx, [rsi - 1]
test edx, edx
jz 1f
call [rsp]
jc 5f
1: lea ecx, [rsi + 1]
inc edx
cmp edx, [r14 + PLACE_wide]
je 2f
call [rsp]
jc 5f
2: mov ecx, esi
sub ecx, [r14 + PLACE_wide]
test eax, eax
jz 3f
call [rsp]
jc 5f
3: mov ecx, esi
add ecx, [r14 + PLACE_wide]
inc eax
cmp eax, [r14 + PLACE_high]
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
cmp edx, IS_FRIEND_GATE
je 2f
cmp edx, IS_VIP
je 2f
lea edi, [rdx - 0x68]
cmp edi, 3
jb 2f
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
push rdx
mov edi, ecx
xor esi, esi
call tile_can
pop rdx
jnc 1b
cmp edx, IS_VIP
je 4f
cmp edx, IS_FRIEND_GATE
stc
jne 3f
mov rdi, [r15 + PLAYER_account]
mov esi, [r14 + PLACE_owner]
call friend_is
3: RET
4: mov edi, [rsp + 24]
mov rax, [r15 + PLAYER_account]
mov esi, [rax + ACCOUNT_id]
call note_person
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
mov eax, [r14 + PLACE_wide]
dec eax
cmp ecx, eax
cmova ecx, eax
add edx, 15
shr edx, 5
mov eax, [r14 + PLACE_high]
dec eax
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
mov eax, [r14 + PLACE_wide]
imul eax, edx
add eax, ecx
RET
END

FN tile_near, rbx
mov r8d, ecx
mov ebx, edx
mov eax, edi
xor edx, edx
div dword ptr [r14 + PLACE_wide]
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

FN is_far, rdi
mov edi, CAN_FAR
call can
RET
END

FN tile_far
push rsi
call is_far
pop rsi
jnc 1f
push rsi
call stand_tile
pop rsi
test [r15 + PLAYER_mods], esi
setnz sil
movzx esi, sil
add esi, REACH_HAND
GO tile_near
1: clc
RET
END

FN tile_reach, rbx, rbp
mov ebx, edi
call is_far
jnc 1f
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
