#include "core.inc"
#include "button.inc"
#include "ghost.inc"

.equ HOWL, 8
.equ TRICK, 15
.equ TRICKSTER, 8020
.equ BLASTS, 10
.equ HOWL_SPEED, 100
.equ HOWL_WAIT, 10
.equ CLOSE, 20

FN howl_read
movzx eax, word ptr [r14 + rdi * 2 + PLACE_values]
movzx ecx, ah
movzx eax, al
mov edx, HOWL_SPEED
test eax, eax
cmovz eax, edx
mov edx, HOWL_WAIT
test ecx, ecx
cmovz ecx, edx
RET
END

FN howl_page
mov edi, ebx
call howl_read
SHOW dlg_howl, num rax, num rcx
RET
END

FN on_howl, rbx, rbp
mov ebx, edi
call tile_mine
jc 9f
CLAMP speed, 10, 250
jc 9f
mov ebp, eax
CLAMP delay, 2, 20
jc 9f
shl eax, 8
or eax, ebp
mov [r14 + rbx * 2 + PLACE_values], ax
TOUCH r14
GO keep_now
9: RET
END

FN howl_fire, rbx, rbp, r12
mov ebx, edi
call howl_read
mov ebp, eax
mov eax, [rip + now_s]
add eax, ebx
xor edx, edx
div ecx
test edx, edx
jnz 9f
lea rdi, [r14 + LIVE_ghosts]
mov ecx, GHOSTS
1: mov al, [rdi + GHOST_type]
cmp al, HOWL
je 2f
cmp al, TRICK
jne 3f
2: inc edx
3: add rdi, GHOST_SIZE
dec ecx
jnz 1b
cmp edx, BLASTS
jae 9f
mov edi, HOWL
mov eax, TRICK
cmp word ptr [r14 + rbx * 8 + PLACE_tiles], TRICKSTER
cmove edi, eax
mov esi, ebx
call ghost_make
jc 9f
mov r12, rax
cvtsi2ss xmm0, ebp
movss [r12 + GHOST_speed], xmm0
movzx ebp, word ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags]
and ebp, TILE_FLIPPED
shr ebp, 4
inc ebp
4: mov edi, ebx
mov esi, ebp
call tile_step
jc 5f
mov ecx, eax
call tile_solid
jc 5f
mov ebx, eax
jmp 4b
5: mov eax, ebx
xor edx, edx
div dword ptr [r14 + PLACE_wide]
shl edx, 5
cvtsi2ss xmm0, edx
movss [r12 + GHOST_to_x], xmm0
mov rdi, r12
call howl_packet
GO post_world
9: RET
END

FN howl_show
cmp byte ptr [rdi + GHOST_type], HOWL
je 1f
cmp byte ptr [rdi + GHOST_type], TRICK
stc
jne 9f
1: call howl_packet
call post_me
clc
9: RET
END

FN howl_packet, rbx
mov rbx, rdi
mov esi, NPC_ADD
call ghost_packet
cvttss2si eax, [rbx + GHOST_speed]
mov [rdi + HEAD_tile_y], eax
xor eax, eax
movss xmm0, [rbx + GHOST_to_x]
ucomiss xmm0, [rbx + GHOST_x]
jae 1f
mov eax, 0x43340000
1: mov [rdi + HEAD_other], eax
mov eax, 0x41800000
movd xmm1, eax
punpckldq xmm1, xmm1
movdqu xmm0, [rdi + HEAD_x]
addps xmm0, xmm1
movdqu [rdi + HEAD_x], xmm0
RET
END

FN howl_step, rbx, rbp, r12
mov rbx, rdi
cvttss2si ebp, [rbx + GHOST_x]
cvttss2si eax, [rbx + GHOST_to_x]
sub eax, ebp
jz 8f
push rax
cvttss2si eax, [rbx + GHOST_speed]
mov ecx, 5
xor edx, edx
div ecx
mov ecx, eax
pop rax
cmp eax, ecx
cmovg eax, ecx
neg ecx
cmp eax, ecx
cmovl eax, ecx
add ebp, eax
cvtsi2ss xmm0, ebp
movss [rbx + GHOST_x], xmm0
cvttss2si r12d, [rbx + GHOST_y]
EACH qword ptr [r14 + LIVE_present]
test dword ptr [r15 + PLAYER_mods], MOD_SAFE
jnz 1f
cvttss2si eax, [r15 + PLAYER_place_x]
sub eax, ebp
add eax, CLOSE
cmp eax, CLOSE * 2
ja 1f
cvttss2si eax, [r15 + PLAYER_place_y]
sub eax, r12d
add eax, CLOSE
cmp eax, CLOSE * 2
ja 1f
mov edi, HEALTH_MOST
call player_hurt
1: ENDEACH
RET
8: mov rdi, rbx
GO ghost_end
END
