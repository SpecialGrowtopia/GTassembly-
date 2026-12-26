#include "core.inc"

.macro KIND kind, number, traits=0
.org kinds + \kind
.byte \number | \traits
.endm

CONST
.globl kinds
kinds:
#include "tables/kinds.inc"
.org kinds + 256

FN map_send, rbx, rbp, r12, r13
mov eax, 4
call out_begin
mov rbx, rdi
call client_of
mov ecx, [rax + CLIENT_map_version]
mov [rbx], cx
mov ecx, [rax + CLIENT_map_value]
mov [rbx + 2], ecx
lea rdi, [rbx + 6]
mov ecx, [r14 + PLACE_name_size]
mov eax, ecx
stosw
lea rsi, [r14 + PLACE_name]
rep movsb
mov eax, [r14 + PLACE_wide]
stosd
mov eax, [r14 + PLACE_high]
stosd
mov eax, [r14 + PLACE_count]
stosd
xor eax, eax
stosd
stosb
xor ebx, ebx
lea rbp, [r14 + PLACE_tiles]
mov r12, [r14 + PLACE_notes + BUF_data]
AT r13, kinds
1: mov rax, [rbp + rbx * 8]
call tile_shown
stosq
bt rax, 49
jnc 2f
shr rax, 32
stosw
2: movzx eax, word ptr [rbp + rbx * 8]
test eax, eax
jz 5f
ITEM_AT rax
movzx eax, byte ptr [rax + ITEM_kind]
test byte ptr [r13 + rax], KIND_NUMBER
jz 5f
mov rcx, [r14 + PLACE_notes + BUF_data]
add rcx, [r14 + PLACE_notes + BUF_used]
3: cmp r12, rcx
jae 4f
cmp [r12 + NOTE_tile], bx
jae 4f
movzx eax, word ptr [r12 + NOTE_size]
add r12, rax
jmp 3b
4: mov esi, ebx
mov rdx, r12
call tile_extra
5: inc ebx
cmp ebx, [r14 + PLACE_count]
jb 1b
xor eax, eax
stosq
stosd
mov ecx, [r14 + PLACE_drop_count]
mov eax, ecx
stosd
mov eax, [r14 + PLACE_head + WORLDHEAD_last_drop]
stosd
lea rsi, [r14 + PLACE_drops]
add ecx, ecx
rep movsq
GO post_me
END

FN tile_extra, rbx, rbp, r12
mov ebx, esi
mov rbp, rdx
movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
ITEM_AT rax
movzx r8d, byte ptr [rax + ITEM_kind]
AT rcx, kinds
movzx eax, byte ptr [rcx + r8]
and eax, KIND_NUMBER
cmp eax, 1
jb 9f
mov rcx, [r14 + PLACE_notes + BUF_data]
add rcx, [r14 + PLACE_notes + BUF_used]
cmp rbp, rcx
jae 1f
cmp [rbp + NOTE_tile], bx
je 2f
1: xor ebp, ebp
2: cmp eax, KIND_WIDE
je 14f
stosb
xor ecx, ecx
cmp al, 2
jb 3f
je 5f
cmp al, 4
jb 6f
mov edx, eax
cmp al, 8
je 11f
cmp al, 9
ja 12f
mov eax, [rip + now_s]
sub eax, [r14 + rbx * 4 + PLACE_stamps]
cmovs eax, ecx
stosd
cmp dl, 4
jne 8f
11: mov al, [r14 + rbx * 2 + PLACE_values]
stosb
jmp 8f
12: xor eax, eax
xor r8d, r8d
test rbp, rbp
jz 13f
mov eax, [rbp + VENDNOTE_price]
movzx r8d, word ptr [rbp + NOTE_body]
13: xchg eax, r8d
stosd
cmp dl, 0x18
jne 8f
mov eax, r8d
stosd
jmp 8f
14: call wide_extra
jmp 8f
3: cmp r8d, IS_MAIN_DOOR
jne 4f
AT rsi, world_door_label - 1
10: inc ecx
cmp byte ptr [rsi + rcx], 0
jne 10b
inc rsi
dec ecx
4: test rbp, rbp
jz 7f
movzx ecx, byte ptr [rbp + DOORNOTE_label]
lea rsi, [rbp + DOORNOTE_texts]
7: mov eax, ecx
stosw
rep movsb
xor eax, eax
stosb
8: clc
9: RET
5: test rbp, rbp
jz 1f
movzx ecx, word ptr [rbp + NOTE_size]
sub ecx, NOTE_SIZE
lea rsi, [rbp + NOTE_body]
1: mov eax, ecx
stosw
rep movsb
or eax, -1
stosd
jmp 8b
6: mov r12, rdi
xor eax, eax
cmp bx, [r14 + PLACE_head + WORLDHEAD_lock_tile]
jne 1f
mov eax, [r14 + PLACE_head]
and eax, WORLD_NO_MUSIC | WORLD_HIDDEN_MUSIC
shl eax, 3
1: mov [r12], al
mov edi, ebx
call lock_owner
mov [r12 + 1], eax
lea rdi, [r12 + 9]
mov rcx, [r14 + PLACE_notes + BUF_data]
add rcx, [r14 + PLACE_notes + BUF_used]
2: test rbp, rbp
jz 4f
cmp rbp, rcx
jae 4f
cmp [rbp + NOTE_tile], bx
jne 4f
cmp byte ptr [rbp + NOTE_kind], NOTE_PERSON
jne 3f
mov eax, [rbp + PERSONNOTE_uid]
stosd
3: movzx eax, word ptr [rbp + NOTE_size]
add rbp, rax
jmp 2b
4: mov rax, rdi
sub rax, r12
sub eax, 9
shr eax, 2
mov [r12 + 5], eax
jmp 8b
END

FN head_mine
mov ecx, [r15 + PLAYER_netid]
mov [rdi + HEAD_netid], ecx
mov rcx, [r15 + PLAYER_place_x]
mov [rdi + HEAD_x], rcx
GO head_tile
END

FN head_tile
mov eax, esi
xor edx, edx
div dword ptr [r14 + PLACE_wide]
mov [rdi + HEAD_tile_x], edx
mov [rdi + HEAD_tile_y], eax
RET
END

FN tile_packet, rbx
mov ebx, edi
mov eax, 5
call out_begin
mov esi, ebx
call head_tile
mov rax, [r14 + rbx * 8 + PLACE_tiles]
call tile_shown
movzx ecx, ax
mov [rdi + HEAD_id], ecx
stosq
bt rax, 49
jnc 1f
shr rax, 32
stosw
1: push rdi
mov edi, ebx
call note_seek
pop rdi
mov rdx, rax
mov esi, ebx
call tile_extra
jnc 2f
mov byte ptr [rdi], 0
inc rdi
2: RET
END

FN tile_send
call tile_packet
GO post_world
END

FN tile_show
call tile_packet
GO post_me
END

FN tile_change
mov eax, 3
call out_begin
mov [rdi + HEAD_id], edx
cmp edx, [r15 + PLAYER_planting]
jne 1f
mov dword ptr [rdi + HEAD_other], 0x3F800000
1: call head_mine
GO post_world
END

FN particle
xor ecx, ecx
xor r8d, r8d
GO particle_late
END

FN particle_late, rbx, rbp
mov ebx, edi
mov ebp, edx
mov eax, 0x11
push rcx
call out_begin
mov [rdi + HEAD_id], ecx
cvtsi2ss xmm0, r8d
movss [rdi + HEAD_other], xmm0
call head_tile
shl eax, 5
shl edx, 5
cvtsi2ss xmm0, edx
movss [rdi + HEAD_x], xmm0
cvtsi2ss xmm0, eax
movss [rdi + HEAD_y], xmm0
cvtsi2ss xmm0, rbp
movss [rdi + HEAD_speed_x], xmm0
cvtsi2ss xmm0, ebx
movss [rdi + HEAD_speed_y], xmm0
xor eax, eax
mov [rdi + HEAD_tile_x], rax
pop rax
mov [rdi + HEAD_netid], eax
GO post_world
END
