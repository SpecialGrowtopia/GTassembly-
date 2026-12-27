#include "core.inc"
#include "arena.inc"

.equ PET_BATTLE, 0x21
.equ R_LOOK, 0
.equ R_NEW, 1
.equ R_END, 2
.equ R_SWAP, 3
.equ R_USE, 4
.equ R_MOOD, 5
.equ R_HIT, 6
.equ R_HEAL, 7
.equ R_REST, 2
.equ BUFF_ROOM, 10 * 9
.equ MOOD_FAST, 0x16

FN ring_begin
mov eax, PET_BATTLE
call out_begin
mov [rdi + HEAD_more], sil
mov rax, rbx
AT rcx, arenas
sub rax, rcx
xor edx, edx
mov ecx, ARENA_SIZE
div ecx
mov [rdi + HEAD_tile_x], eax
RET
END

FN ring_text
lea rdx, [rdi + 2]
mov rcx, rdi
mov rdi, rdx
call words_add
mov rax, rdi
sub rax, rdx
mov [rcx], ax
RET
END

FN ring_pet, rbx, rbp
mov rbx, rax
mov rbp, rdi
AT rdi, pet_text
lea rsi, [rbx + PET_items]
call pet_title
mov rdi, rbp
AT rsi, pet_text
call ring_text
mov eax, [rbx + PET_life]
stosd
mov eax, [rbx + PET_most]
stosd
xor ecx, ecx
1: movzx eax, word ptr [rbx + rcx * 2 + PET_items]
stosd
movzx eax, byte ptr [rbx + rcx + PET_cool]
imul eax, eax, 1000
stosd
inc ecx
cmp ecx, 3
jb 1b
RET
END

FN ring_new, rbp, r12, r13
mov esi, R_NEW
call ring_begin
xor eax, eax
stosd
mov rbp, rbx
1: mov rax, [rbp + SIDE_who]
test rax, rax
jz 2f
mov rsi, [rax + PLAYER_name]
mov r12d, [rax + PLAYER_netid]
xor r13d, r13d
jmp 3f
2: mov eax, [rbx + ARENA_tile]
xor edx, edx
div dword ptr [r14 + PLACE_wide]
shl eax, 8
lea r13d, [rax + rdx]
or r12d, -1
mov eax, [rbx + ARENA_tile]
push rdi
push rdi
call trainer_name
pop rdi
pop rdi
mov rsi, rax
3: call ring_text
mov eax, r12d
stosd
mov eax, r13d
stosw
mov eax, [rbp + SIDE_swap]
imul eax, eax, 1000
stosd
.irp n, active, resting
push rdi
push rdi
mov rdi, rbp
call pet_\n
pop rdi
pop rdi
call ring_pet
.endr
xor eax, eax
mov ecx, BUFF_ROOM
rep stosb
add rbp, SIDE_SIZE
lea rax, [rbx + 2 * SIDE_SIZE]
cmp rbp, rax
jb 1b
call post_world
.irp n, 0, 1, 2, 3
mov eax, [rbx + SIDE_SIZE * (\n / 2) + PET_SIZE * (\n % 2) + PET_life]
mov [rbx + ARENA_seen + 4 * \n], eax
.endr
mov dword ptr [rbx + ARENA_moods], 0
RET
END

FN ring_over
mov esi, R_END
call ring_begin
GO post_world
END

FN ring_cast, rbx
mov rbx, [r12 + SIDE_home]
mov esi, R_USE
call ring_begin
xor eax, eax
cmp r12, rbx
setne al
mov [rdi + HEAD_netid], eax
xor eax, 1
mov [rdi + HEAD_uid], eax
movzx eax, word ptr [r13 + PETROW_item]
mov [rdi + HEAD_tile_y], eax
imul eax, [r12 + SIDE_wait], 1000
cvtsi2ss xmm0, eax
movss [rdi + HEAD_other], xmm0
GO post_world
END

FN ring_sync, rbp, r12
xor r12d, r12d
mov rbp, rbx
1: mov eax, [rbp + SIDE_active]
cmp eax, [rbx + r12 * 4 + ARENA_shown]
je 2f
mov [rbx + r12 * 4 + ARENA_shown], eax
mov esi, R_SWAP
call ring_begin
mov [rdi + HEAD_netid], r12d
imul eax, [rbp + SIDE_active], PET_SIZE
movzx eax, word ptr [rbp + rax + PET_items]
mov [rdi + HEAD_tile_y], eax
mov dword ptr [rdi + HEAD_id], 1000
imul eax, [rbp + SIDE_swap], 1000
cvtsi2ss xmm0, eax
movss [rdi + HEAD_other], xmm0
call post_world
2: add rbp, SIDE_SIZE
inc r12d
cmp r12d, 2
jb 1b
xor r12d, r12d
3: mov ebp, r12d
shr ebp, 1
imul eax, ebp, SIDE_SIZE
lea rcx, [rbx + rax]
mov edx, r12d
and edx, 1
imul eax, edx, PET_SIZE
mov eax, [rcx + rax + PET_life]
mov r8d, eax
sub eax, [rbx + r12 * 4 + ARENA_seen]
jz 5f
mov [rbx + r12 * 4 + ARENA_seen], r8d
mov esi, R_HEAL
jg 4f
neg eax
mov esi, R_HIT
4: cmp edx, [rcx + SIDE_active]
lea ecx, [rsi + R_REST]
cmovne esi, ecx
push r8
push rax
call ring_begin
pop rax
mov [rdi + HEAD_tile_y], eax
pop rax
mov [rdi + HEAD_id], eax
mov [rdi + HEAD_netid], ebp
call post_world
5: inc r12d
cmp r12d, 4
jb 3b
GO ring_moods
END

FN ring_moods, rbp, r12, r13
xor r12d, r12d
1: mov ebp, r12d
shr ebp, 1
imul edi, ebp, SIDE_SIZE
add rdi, rbx
call pet_active
mov ecx, E_HASTE
mov edx, E_SLOW
test r12b, 1
cmovnz ecx, edx
movzx r13d, byte ptr [rax + rcx + PET_secs]
test r13d, r13d
setnz al
cmp al, [rbx + r12 + ARENA_moods]
je 2f
mov [rbx + r12 + ARENA_moods], al
mov esi, R_MOOD
call ring_begin
mov [rdi + HEAD_netid], ebp
mov eax, r12d
and eax, 1
add eax, MOOD_FAST
mov [rdi + HEAD_uid], eax
movzx eax, byte ptr [rbx + r12 + ARENA_moods]
mov [rdi + HEAD_tile_y], eax
mov [rdi + HEAD_id], eax
imul eax, r13d, 1000
cvtsi2ss xmm0, eax
movss [rdi + HEAD_other], xmm0
call post_world
2: inc r12d
cmp r12d, 4
jb 1b
RET
END

FN ring_look, rbx
mov rbx, rsi
mov eax, LEASH
call wears
jc 9f
mov eax, PET_BATTLE
call out_begin
mov eax, [r15 + PLAYER_netid]
mov [rdi + HEAD_netid], eax
mov rax, [r15 + PLAYER_account]
movzx eax, word ptr [rax + STAT_pets]
mov [rdi + HEAD_tile_y], eax
mov rsi, rbx
GO post
9: RET
END

FN on_battle, rbx, rbp
mov rbp, [r15 + PLAYER_side]
test rbp, rbp
jz 9f
mov rbx, [rbp + SIDE_home]
mov esi, [rsi + HEAD_tile_y]
mov rdi, rbp
dec esi
cmp esi, 3
ja 9f
je 1f
call cast
jmp 2f
1: call swap_try
2: jc 9f
call arena_settle
jc 9f
call ring_sync
9: RET
END
