#include "core.inc"
#include "feats.inc"
#include "button.inc"

.equ PROCESSOR, 4430
.equ TANK, 4432
.equ CENTRIFUGE, 4434
.equ REPLICATOR, 4436
.equ CATALYST, 4438
.equ SOLVENT, 4440
.equ SYNTHETIC, 4444
.equ GOGGLES, 4622
.equ TANKS, 10
.equ COLORS, 5
.equ CHEMS_LEAST, 5
.equ SPARED_IN, 10
.equ PRIZE_IN, 2
.equ SYNTH_XP, 25
.equ BUBBLES, 237

CONST
.balign 2
chems: .short 0, 916, 924, 914, 920, 918

ROOM synth_now, TANKS+6

FN synth_row
mov eax, ebx
xor edx, edx
div dword ptr [r14 + PLACE_wide]
add edx, TANKS
cmp edx, [r14 + PLACE_wide]
cmc
jc 2f
lea rsi, [r14 + rbx * 8 + PLACE_tiles]
mov ecx, TANKS
1: add rsi, 8
cmp word ptr [rsi], TANK
stc
jne 2f
dec ecx
jnz 1b
clc
2: RET
END

FN color_roll
mov edi, COLORS
call dice
inc eax
RET
END

FN synth_page
test byte ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], TILE_ON
jnz 1f
SHOW dlg_synth_go
RET
1: SHOW dlg_synth_stop
RET
END

FN on_synth, rbx, rbp, r12
mov ebx, edi
KEY button
jc 9f
mov r12b, [rax]
lea rbp, [r14 + rbx * 8 + PLACE_tiles]
test byte ptr [rbp + TILE_flags], TILE_ON
jnz 4f
cmp r12b, 'g'
jne 9f
call synth_row
jc 7f
mov r12d, COLORS
1: AT rcx, chems
movzx esi, word ptr [rcx + r12 * 2]
call bag_count
jc 8f
cmp eax, CHEMS_LEAST
jb 8f
dec r12d
jnz 1b
or word ptr [rbp + TILE_flags], TILE_ON
call my_id
mov [r14 + rbx * 4 + PLACE_stamps], eax
mov edi, ebx
call tile_send
mov ebp, TANKS
2: inc ebx
call color_roll
mov r12d, eax
call color_roll
shl eax, 4
or eax, r12d
mov [r14 + rbx * 2 + PLACE_values], ax
mov edi, ebx
call tile_send
dec ebp
jnz 2b
TOUCH r14
9: RET
4: cmp r12b, 's'
jne 9b
call my_id
cmp eax, [r14 + rbx * 4 + PLACE_stamps]
je 5f
call tile_mine
jc 9b
5: mov edi, ebx
GO synth_end
7: BUBBLE synth_tanks
RET
8: BUBBLE synth_chems, num CHEMS_LEAST
RET
END

FN synth_end, rbx, rbp
mov ebx, edi
and word ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], ~TILE_ON
mov edi, ebx
call tile_send
call synth_row
jc 9f
mov ebp, TANKS
1: inc ebx
and word ptr [r14 + rbx * 2 + PLACE_values], 0
mov edi, ebx
call tile_send
dec ebp
jnz 1b
9: TOUCH r14
RET
END

FN use_synth, rbx, rbp, r12, r13
cmp word ptr [rbp], TANK
jne 7f
mov ebp, -1
1: inc ebp
cmp ebp, TANKS
je 7f
dec ebx
js 7f
movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
cmp eax, TANK
je 1b
cmp eax, PROCESSOR
jne 7f
call synth_row
jc 7f
test byte ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], TILE_ON
jz 7f
call my_id
cmp eax, [r14 + rbx * 4 + PLACE_stamps]
jne 8f
AT rdi, synth_now
lea rsi, [r14 + rbx * 2 + PLACE_values + 2]
mov ecx, TANKS
2: lodsw
and al, 15
stosb
dec ecx
jnz 2b
AT rdi, synth_now
movzx eax, byte ptr [rdi + rbp]
AT rcx, chems
movzx r13d, word ptr [rcx + rax * 2]
mov esi, r13d
call bag_count
jc 6f
AT rdi, synth_now
mov edx, TANKS - 1
sub edx, ebp
movzx r12d, r12w
cmp r12d, SOLVENT
je 20f
cmp r12d, CATALYST
je 30f
cmp ebp, TANKS - 1
je 5f
cmp r12d, REPLICATOR
je 40f
test ebp, ebp
jz 5f
mov ecx, 1
cmp r12d, CENTRIFUGE
jne 10f
mov ecx, ebp
cmp ecx, edx
cmova ecx, edx
10: lea rsi, [rdi + rbp]
mov rdx, rsi
sub rsi, rcx
add rdx, rcx
mov al, [rsi]
xchg al, [rdx]
mov [rsi], al
dec ecx
jnz 10b
jmp 50f
20: mov ecx, edx
lea rdi, [rdi + rbp]
lea rsi, [rdi + 1]
rep movsb
call color_roll
mov [rip + synth_now + TANKS - 1], al
jmp 50f
30: movzx eax, byte ptr [rdi + rbp]
lea ecx, [rax + 1]
cmp eax, COLORS
mov esi, 1
cmove ecx, esi
mov esi, ebp
31: dec esi
js 32f
cmp [rdi + rsi], al
je 31b
32: inc esi
cmp esi, TANKS
je 50f
cmp [rdi + rsi], al
jne 50f
mov [rdi + rsi], cl
jmp 32b
40: mov ecx, edx
lea rsi, [rdi + TANKS - 2]
lea rdi, [rdi + TANKS - 1]
std
rep movsb
cld
50: mov edi, GOGGLES
call wearing
jc 51f
mov edi, SPARED_IN
call dice
test eax, eax
jz 52f
51: mov edi, r13d
or esi, -1
call bag_change
52: mov esi, r13d
call bag_count
mov ecx, 0
cmovc eax, ecx
mov ecx, r12d
ITEM_NAME rcx
ITEM_NAME r13
BUBBLE synth_used, str rcx, str r13, num rax
mov ebp, TANKS
xor r13d, r13d
53: AT rcx, synth_now
movzx ecx, byte ptr [rcx + rbp - 1]
lea r12d, [rbx + rbp]
movzx eax, word ptr [r14 + r12 * 2 + PLACE_values]
mov edx, eax
and edx, 0xF0
mov esi, ecx
shl esi, 4
cmp esi, edx
setne sil
or r13b, sil
or edx, ecx
cmp eax, edx
je 54f
mov [r14 + r12 * 2 + PLACE_values], dx
mov edi, r12d
call tile_send
mov edi, BUBBLES
mov esi, r12d
xor edx, edx
call particle
54: dec ebp
jnz 53b
TOUCH r14
test r13d, r13d
jz 55f
clc
RET
55: mov edi, ebx
call synth_end
FEAT F_CHEMSYNTH
SOUND sound_used
mov edi, SYNTH_XP
call xp_give
mov edi, PRIZE_IN
call dice
test eax, eax
jnz 56f
mov edi, SYNTHETIC
mov esi, 1
call bag_give
jnc 57f
mov edi, SYNTHETIC
mov esi, 1
mov edx, ebx
call drop_tile
57: BUBBLE synth_won
clc
RET
56: BUBBLE synth_done
clc
RET
5: BUBBLE synth_edge
stc
RET
6: ITEM_NAME r13
BUBBLE synth_need, str r13
stc
RET
7: BUBBLE synth_where
stc
RET
8: BUBBLE synth_taken
stc
RET
END

FN tank_extra
movzx eax, word ptr [r14 + rbx * 2 + PLACE_values]
mov ecx, eax
shr eax, 4
and ecx, 15
AT rdx, chems
movzx ecx, word ptr [rdx + rcx * 2]
mov [rdi], ecx
movzx eax, word ptr [rdx + rax * 2]
mov [rdi + 4], eax
add rdi, 8
RET
END
