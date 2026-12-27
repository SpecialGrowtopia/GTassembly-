#include "core.inc"

.equ SUN_FULL, 86400
.equ ENGINE, 6954
.equ GHOST_BLOCK, 10056
.equ SLIME, 3728
.equ VIRUS, 764

ZERO
.balign 4
.globl door_noise, thrower
door_noise: .zero 4
thrower: .zero 4

FN tree_taken
xor eax, eax
call tile_wipe
mov eax, 0x0C
call out_begin
mov esi, ebx
call head_mine
or dword ptr [rdi + HEAD_uid], -1
call post_world
GO tile_rest
1: call tile_crack
GO tile_gone
END

FN door_in
call spot_of
mov [r15 + PLAYER_place_x], rax
mov eax, 0x1D
call out_begin
mov rax, [r15 + PLAYER_place_x]
mov [rdi + HEAD_x], rax
mov eax, [r15 + PLAYER_netid]
mov [rdi + HEAD_netid], eax
mov eax, [rip + door_noise]
mov [rdi + HEAD_id], eax
GO post_seen
1: GO place_at
END

FN solar_extra
mov ecx, [rip + now_s]
sub ecx, [r14 + rbx * 4 + PLACE_stamps]
mov eax, SUN_FULL
cmp ecx, eax
cmova ecx, eax
mov [rdi + 1], ecx
add rdi, 5
RET
END

FN prep_extra
xor ecx, ecx
test word ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], TILE_ON
jz 1f
mov eax, [r14 + rbx * 4 + PLACE_stamps]
sub eax, [rip + now_s]
cmovg ecx, eax
1: mov [rdi], ecx
add rdi, 4
RET
END

FN cloud_extra
mov byte ptr [rdi + 4], 1
add rdi, 12
RET
END

FN flag_extra
mov ax, [r14 + rbx * 2 + PLACE_values]
test eax, 0xffff
jz 1f
mov byte ptr [rdi], 2
mov [rdi + 2], ax
add rdi, 2
1: add rdi, 2
RET
END

FN side_extra
sub r8d, 0x67
mov [rdi + 4], r8b
add rdi, 5
RET
END

FN auto_extra
test rbp, rbp
jz 1f
xor ecx, ecx
mov eax, [rbp + AUTONOTE_gems]
cmp word ptr [rbp + AUTONOTE_on], 0
cmove eax, ecx
mov [rdi], eax
movzx eax, word ptr [rbp + AUTONOTE_item]
mov [rdi + 8], eax
1: movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
add rdi, 12
cmp eax, ENGINE
jne 2f
push rdi
mov edi, ebx
mov esi, NOTE_MAGNET
call note_get
pop rdi
jc 3f
movzx ecx, word ptr [rax + MAGNETNOTE_item]
mov [rdi], ecx
movzx ecx, word ptr [rax + MAGNETNOTE_count]
mov [rdi + 4], ecx
3: add rdi, 18
2: RET
END

FN on_slime
call body_tile
add eax, [r14 + PLACE_wide]
dec eax
mov ecx, 3
1: cmp eax, [r14 + PLACE_count]
jae 2f
cmp word ptr [r14 + rax * 8 + PLACE_tiles], GHOST_BLOCK
je 3f
2: inc eax
dec ecx
jnz 1b
RET
3: mov edi, SLIME
GO buff_give
END

FN zombie_bite
test dword ptr [r15 + PLAYER_status], STATUS_ZOMBIE
jz 9f
test dword ptr [r14 + LIVE_jams], JAM_ZOMBIE
jnz 9f
call other_at
jc 9f
test dword ptr [rax + PLAYER_status], STATUS_ZOMBIE
jnz 9f
push r15
mov r15, rax
mov edi, VIRUS
call buff_give
pop r15
9: RET
END
