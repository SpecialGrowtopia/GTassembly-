#include "core.inc"
#include "tables/table.inc"

.equ BLAST_ROW, 24
.equ KEEP, 0xFFFF
.equ DIRT, 2
.equ LAVA, 4
.equ ROCK, 10
.equ CAVERN, 14
.equ WATER, 822
.equ CHEST, 596
.equ FIREWORK, 834
.equ BEACH, 830
.equ CAVE, 3562
.equ CAVE_DIRT, 3564
.equ CAVE_BACK, 3556
.equ RUNE_DOOR, 9358
.equ STONES, 9356
.equ TORCH, 3578
.equ BOOM, 9368
.equ MAGIC, 9380
.equ MAGIC_BACK, 9382
.equ VEIN, 9384
.equ ORE, 9386
.equ ORB, 1794
.equ GREAT_ORB, 1792
.equ RULE_MINE, 1
.equ RULE_TREK, 16
.equ SAND, 12252
.equ CLAM, 12260
.equ MINE_LASTS, 1800
.equ MINE_WIDE, 100
.equ MINE_HIGH, 60
.equ BURN_OUT, 12
.equ BEACH_PULL, 28990
.equ SHIP_BLAST, 6420
.equ PROTO_WIDE, 48
.equ PROTO_HIGH, 11
.equ HELM, 6428
.equ FUEL_FULL, 100

.macro BLAST item, sky, fill, stone, deep, back, bed, cap, decor, make
.short \item, \sky, \fill, \stone, \deep, \back, \bed, \cap
.long \decor - ., \make - .
.endm

CONST
#include "tables/blasts.inc"
#include "tables/protostar.inc"
.globl sound_boom
sound_boom: .asciz "audio/explode.wav"
.balign 2
jungle_prizes: .short 4778, 4778, 4778, 4778, 4778, 4778, 4714, 4714, 4714, 13766, 13782, 10066, 11188
desert_prizes: .short 976, 976, 976, 976, 970, 970, 970, 970, 12292, 12294
root_trees: .short 8623, 8671, 8647, 8695
statue: .short 4788, 4786, 4790, 4792

FN blast_row
AT rcx, blasts
mov eax, blasts_rows
1: cmp [rcx], di
je 2f
add rcx, BLAST_ROW
dec eax
jnz 1b
stc
2: RET
END

FN blast_sky
movzx edi, word ptr [r14 + PLACE_head + WORLDHEAD_blast]
call blast_row
mov edi, 0
jc 1f
movzx edi, word ptr [rcx + 2]
1: RET
END

FN cell
cmp ecx, [r14 + PLACE_wide]
cmc
jc 1f
cmp edx, [r14 + PLACE_high]
cmc
jc 1f
mov eax, [r14 + PLACE_wide]
imul eax, edx
add eax, ecx
lea rdi, [r14 + rax * 8 + PLACE_tiles]
clc
1: RET
END

FN box, rbx, rbp, r12, r13
mov ebx, ecx
mov ebp, edx
mov r12d, edi
1: mov r13d, r8d
mov ecx, ebx
2: mov edx, ebp
call cell
jc 5f
movzx eax, word ptr [rdi]
ITEM_AT rax
movzx eax, byte ptr [rax + ITEM_kind]
cmp eax, IS_STRONG
je 5f
cmp eax, IS_MAIN_DOOR
je 5f
cmp esi, KEEP
je 3f
mov [rdi], si
3: cmp r12d, KEEP
je 5f
mov [rdi + TILE_back], r12w
5: inc ecx
dec r13d
jnz 2b
inc ebp
dec r9d
jnz 1b
RET
END

FN dot
mov r8d, 1
mov r9d, r8d
mov edi, KEEP
GO box
END

FN door_spot
call main_door
xor edx, edx
div dword ptr [r14 + PLACE_wide]
mov ecx, edx
lea edx, [rax + 1]
RET
END

FN ground_at
xor edx, edx
1: call cell
jc 2f
inc edx
cmp word ptr [rdi], 0
je 1b
dec edx
2: RET
END

FN decor_put
cmp eax, WATER
jne 1f
or word ptr [rdi + TILE_flags], TILE_WET
RET
1: mov ecx, eax
ITEM_AT rcx
cmp byte ptr [rcx + ITEM_kind], IS_BACK
jne 2f
mov [rdi + TILE_back], ax
RET
2: mov [rdi], ax
RET
END

FN decor_pick, rbx, rbp
mov rbx, rsi
mov rbp, rdi
1: movzx eax, word ptr [rbx]
test eax, eax
jz 2f
movzx edi, word ptr [rbx + 2]
call dice
add rbx, 4
test eax, eax
jnz 1b
movzx eax, word ptr [rbx - 4]
mov rdi, rbp
GO decor_put
2: RET
END

FN decorate, rbx, rbp, r12, r13
mov rbx, rsi
xor r12d, r12d
1: mov ecx, r12d
call ground_at
mov r13d, edx
test edx, edx
jz 5f
mov ecx, r12d
call cell
jc 5f
movzx eax, word ptr [rdi]
ITEM_AT rax
cmp byte ptr [rax + ITEM_kind], IS_MAIN_DOOR
je 5f
cmp byte ptr [rax + ITEM_solid], 1
jne 5f
mov eax, [r14 + PLACE_wide]
shl eax, 3
sub rdi, rax
mov rsi, rbx
call decor_pick
5: mov rbp, rbx
2: add rbp, 4
cmp word ptr [rbp - 4], 0
jne 2b
sub rbp, 2
mov edx, r13d
3: mov ecx, r12d
push rdx
call cell
jc 4f
movzx eax, word ptr [rdi]
cmp eax, r15d
jne 4f
test r15d, r15d
jz 4f
mov rsi, rbp
call decor_pick
4: pop rdx
inc edx
cmp edx, [r14 + PLACE_high]
jb 3b
6: add rbp, 4
cmp word ptr [rbp - 4], 0
jne 6b
sub rbp, 2
sub r13d, 2
jle 8f
7: mov ecx, r12d
mov edx, r13d
call cell
cmp qword ptr [rdi], 0
jne 9f
mov rsi, rbp
call decor_pick
9: dec r13d
jnz 7b
8: inc r12d
cmp r12d, [r14 + PLACE_wide]
jb 1b
RET
END

FN blast_make, rbx, rbp, r12, r14, r15
mov r14, rdi
mov edi, esi
mov ebp, esi
call blast_row
jc 9f
mov rbx, rcx
mov [r14 + PLACE_head + WORLDHEAD_blast], bp
mov ax, [rbx + 2]
mov [r14 + PLACE_head + WORLDHEAD_weather], al
movzx r15d, word ptr [rbx + 4]
lea rdi, [r14 + PLACE_tiles]
mov ecx, [r14 + PLACE_count]
1: movzx eax, word ptr [rdi]
mov edx, eax
cmp eax, DIRT
cmove edx, r15d
cmp eax, ROCK
cmove dx, [rbx + 6]
cmp eax, LAVA
cmove dx, [rbx + 8]
cmp eax, BEDROCK
cmove dx, [rbx + 12]
mov [rdi], dx
cmp word ptr [rdi + TILE_back], CAVERN
jne 2f
mov dx, [rbx + 10]
mov [rdi + TILE_back], dx
2: add rdi, 8
dec ecx
jnz 1b
movzx r12d, word ptr [rbx + 14]
test r12d, r12d
jz 4f
call door_spot
push rdx
xor ecx, ecx
mov esi, r12d
mov edi, KEEP
mov r8d, [r14 + PLACE_wide]
mov r9d, 1
call box
pop rdx
4: cmp word ptr [rbx + 12], CAVE_DIRT
jbe 5f
mov eax, [r14 + PLACE_count]
mov ecx, [r14 + PLACE_wide]
sub eax, ecx
lea rdi, [r14 + rax * 8 + PLACE_tiles]
mov eax, [rbx + 12]
cmp ax, 7372
je 5f
add eax, 2
3: mov [rdi], ax
add rdi, 8
loop 3b
5: lea rcx, [rbx + 16]
FOLLOW rcx
mov rsi, rax
call decorate
mov edi, ebp
lea rcx, [rbx + 20]
FOLLOW rcx
call rax
TOUCH r14
9: RET
END

FN blast_done
RET
END

FN chests_fill, rbx
xor ebx, ebx
1: cmp word ptr [r14 + rbx * 8 + PLACE_tiles], CHEST
jne 2f
mov edi, BEACH_PULL
call pull
mov edx, ebx
call drop_tile
2: inc ebx
cmp ebx, [r14 + PLACE_count]
jb 1b
RET
END

FN pyramid, rbx, rbp, r12, r13
mov ebx, ecx
mov ebp, edx
mov r12d, esi
xor r13d, r13d
1: mov ecx, ebx
mov eax, r12d
sub eax, r13d
sub ecx, eax
lea r8d, [rax + rax + 1]
mov edx, ebp
sub edx, r13d
dec edx
mov r9d, 1
mov esi, 332
mov edi, 436
call box
inc r13d
cmp r13d, r12d
jbe 1b
lea ecx, [rbx - 1]
lea edx, [rbp - 3]
mov r8d, 3
mov r9d, r8d
xor esi, esi
mov edi, 436
call box
mov ecx, ebx
lea edx, [rbp - 1]
mov esi, 972
call dot
mov ecx, ebx
mov edx, ebp
sub edx, r12d
sub edx, 2
RET
END

FN desert_make, rbx, rbp, r12
call door_spot
mov ebp, edx
lea ebx, [rcx + 2]
mov r12d, 4
1: lea ecx, [rbx + r12]
mov edx, ebp
mov esi, r12d
call pyramid
lea ebx, [rbx + r12 * 2 + 2]
add r12d, 2
cmp r12d, 8
jbe 1b
call cell
jc 9f
mov ebx, eax
AT rsi, desert_prizes
mov edi, 10
call prize_spot
9: RET
END

FN prize_spot, rbp
mov rbp, rsi
call dice
movzx edi, word ptr [rbp + rax * 2]
mov esi, 1
mov edx, ebx
GO drop_tile
END

FN farm_make, rbx, rbp, r12
call door_spot
lea ebp, [rdx - 1]
mov r12d, ecx
xor ebx, ebx
1: cmp ebx, r12d
je 3f
mov edi, [r14 + PLACE_wide]
dec edi
call dice
cmp eax, 99
jae 3f
2: mov edi, 2400
call dice
lea edi, [rax * 2 + 15]
mov ecx, edi
ITEM_AT rcx
cmp byte ptr [rcx + ITEM_kind], IS_SEED
jne 2b
cmp word ptr [rcx + ITEM_rarity], 60
ja 2b
mov ecx, ebx
mov edx, ebp
call tree_grown
3: inc ebx
cmp ebx, [r14 + PLACE_wide]
jb 1b
RET
END

FN tree_grown, rbx, rbp
mov ebp, edi
call cell
jc 1f
mov ebx, eax
mov [rdi], bp
or word ptr [rdi + TILE_flags], TILE_EXTRA | TILE_TREE
mov edi, 4
call dice
inc eax
mov [r14 + rbx * 2 + PLACE_values], ax
1: RET
END

FN roots_make, rbx, rbp, r12
call door_spot
mov ebp, edx
mov r12d, ecx
xor ebx, ebx
1: cmp ebx, r12d
je 2f
mov edi, 4
call dice
test eax, eax
jnz 2f
mov ecx, ebx
mov edx, ebp
mov esi, 8772
call dot
mov edi, 4
call dice
AT rcx, root_trees
movzx edi, word ptr [rcx + rax * 2]
mov ecx, ebx
lea edx, [rbp - 1]
call tree_grown
2: inc ebx
cmp ebx, [r14 + PLACE_wide]
jb 1b
RET
END

FN jungle_make, rbx, rbp, r12, r13
call door_spot
mov ebp, edx
lea ebx, [rcx + 4]
mov ecx, ebx
lea edx, [rbp - 3]
mov r8d, 3
mov r9d, r8d
mov esi, 4784
mov edi, KEEP
call box
xor r12d, r12d
1: AT rcx, statue
movzx esi, word ptr [rcx + r12 * 2]
lea ecx, [rbx + 1]
lea edx, [rbp + r12 - 7]
call dot
inc r12d
cmp r12d, 4
jb 1b
lea ecx, [rbx + 1]
lea edx, [rbp - 8]
xor esi, esi
call dot
lea ecx, [rbx + 1]
lea edx, [rbp - 8]
call cell
jc 2f
mov edi, 1696
mov esi, 1
mov edx, eax
call drop_tile
2: add ebx, 9
xor r12d, r12d
3: lea ecx, [rbx + r12 * 2]
lea eax, [r12 + r12 + 2]
mov edx, ebp
sub edx, eax
imul eax, r12d, 4
mov r8d, 21
sub r8d, eax
mov r9d, 2
mov esi, 4702
mov edi, 434
call box
inc r12d
cmp r12d, 5
jb 3b
lea ecx, [rbx + 7]
lea edx, [rbp - 4]
mov r8d, 7
mov r9d, 4
xor esi, esi
mov edi, 434
call box
lea ecx, [rbx + 1]
lea edx, [rbp - 2]
mov r8d, 6
mov r9d, 2
xor esi, esi
mov edi, 434
call box
mov ecx, ebx
lea edx, [rbp - 2]
mov r8d, 1
mov r9d, 2
mov esi, 4698
mov edi, 434
call box
lea ecx, [rbx + 10]
lea edx, [rbp - 1]
call cell
jc 9f
mov ebx, eax
AT rsi, jungle_prizes
mov edi, 13
call prize_spot
9: RET
END

FN peaks_make, rbx, rbp, r12, r13
call door_spot
mov ebp, edx
mov r13d, ecx
xor ebx, ebx
1: mov edi, 10
call dice
lea r12d, [rax + 6]
lea eax, [rbx + r12]
sub eax, r13d
cdq
xor eax, edx
sub eax, edx
lea ecx, [r12 + 2]
cmp eax, ecx
jbe 3f
xor r9d, r9d
2: push r9
mov ecx, ebx
add ecx, r9d
lea r8d, [r12 + r12 + 1]
sub r8d, r9d
sub r8d, r9d
mov edx, ebp
sub edx, r9d
dec edx
mov esi, 7620
lea eax, [r12 - 2]
cmp r9d, eax
mov eax, 440
cmovae esi, eax
mov edi, 7622
mov r9d, 1
call box
pop r9
inc r9d
cmp r9d, r12d
jbe 2b
3: add ebx, r12d
add ebx, 5
cmp ebx, [r14 + PLACE_wide]
jb 1b
AT rsi, decor_peaks
GO decorate
END

FN ward_make, rbx, rbp, r12
call door_spot
mov ebp, edx
lea ebx, [rcx + 3]
mov ecx, ebx
lea edx, [rbp - 11]
mov r8d, 26
mov r9d, 11
mov esi, 8560
mov edi, 8562
call box
xor r12d, r12d
1: lea ecx, [rbx + 1]
imul eax, r12d, 5
lea edx, [rbp - 5]
sub edx, eax
mov r8d, 24
mov r9d, 5
sub r9d, r12d
xor esi, esi
mov edi, 1290
call box
2: inc r12d
cmp r12d, 2
jb 1b
lea ecx, [rbx + 1]
lea edx, [rbp - 6]
mov r8d, 24
mov r9d, 1
mov esi, 8560
mov edi, 8562
call box
lea ecx, [rbx + 20]
lea edx, [rbp - 6]
mov r8d, 2
mov r9d, 6
mov esi, 1304
mov edi, KEEP
call box
xor r12d, r12d
3: lea ecx, [rbx + r12 * 4 + 5]
lea edx, [rbp - 1]
mov esi, 1256
call dot
lea ecx, [rbx + r12 * 4 + 5]
lea edx, [rbp - 7]
mov esi, 8558
call dot
lea ecx, [rbx + r12 * 4 + 4]
lea edx, [rbp - 9]
mov r8d, 2
mov r9d, 1
mov esi, KEEP
mov edi, 1292
call box
inc r12d
cmp r12d, 4
jb 3b
mov ecx, ebx
lea edx, [rbp - 2]
mov r8d, 1
mov r9d, 2
xor esi, esi
mov edi, 1290
call box
mov ecx, ebx
lea edx, [rbp - 1]
mov esi, 224
call dot
lea ecx, [rbx + 2]
lea edx, [rbp - 1]
mov esi, 14668
call dot
lea ecx, [rbx + 1]
lea edx, [rbp - 1]
call cell
jc 9f
mov edi, 8554
mov esi, 1
mov edx, eax
GO drop_tile
9: RET
END

FN tiles_clear
lea rdi, [r14 + PLACE_tiles]
mov ecx, [r14 + PLACE_count]
xor eax, eax
rep stosq
RET
END

FN protostar_make
call tiles_clear
mov r9d, [r14 + PLACE_wide]
mov eax, [r14 + PLACE_high]
sub eax, PROTO_HIGH
shr eax, 1
imul eax, r9d
sub r9d, PROTO_WIDE
mov ecx, r9d
shr ecx, 1
add eax, ecx
lea rdi, [r14 + rax * 8 + PLACE_tiles]
AT rsi, proto_map
mov r8d, PROTO_HIGH
1: mov ecx, PROTO_WIDE
2: lodsb
AT rdx, proto_keys
3: cmp [rdx], al
lea rdx, [rdx + 6]
jne 3b
mov eax, [rdx - 4]
stosq
dec ecx
jnz 2b
lea rdi, [rdi + r9 * 8]
dec r8d
jnz 1b
RET
END

FN ship_make, rbx, rbp, r12, r13
sub edi, SHIP_BLAST
shr edi, 1
cmp edi, 4
mov eax, 3
cmovae edi, eax
imul edi, edi, 18
push rdi
call tiles_clear
mov edi, 3
call dice
imul r12d, eax, 6
add r12d, 26
mov edi, 2
call dice
lea r13d, [rax + rax + 11]
mov ebx, [r14 + PLACE_wide]
sub ebx, r12d
shr ebx, 1
mov ebp, [r14 + PLACE_high]
sub ebp, r13d
shr ebp, 1
lea ecx, [rbx - 1]
lea edx, [rbp - 1]
lea r8d, [r12 + 2]
lea r9d, [r13 + 2]
mov esi, 6576
xor edi, edi
call plate
mov ecx, ebx
mov edx, ebp
mov r8d, r12d
mov r9d, r13d
mov esi, 6554
mov edi, 6388
call plate
lea ecx, [rbx + 1]
mov edx, ebp
lea r8d, [r12 - 2]
mov r9d, 1
mov esi, 6552
mov edi, 6388
call plate
lea ecx, [rbx + 1]
lea edx, [rbp + r13 - 1]
lea r8d, [r12 - 2]
mov r9d, 1
mov esi, 6550
mov edi, 6388
call plate
lea ecx, [rbx + 1]
lea edx, [rbp + 1]
lea r8d, [r12 - 2]
lea r9d, [r13 - 2]
xor esi, esi
mov edi, 6388
call plate
lea ecx, [rbx + 1]
lea edx, [rbp + 5]
lea r8d, [r12 - 2]
mov r9d, 1
mov esi, 6386
mov edi, 6388
call plate
lea ecx, [rbx + 8]
lea edx, [rbp + 5]
mov r8d, 2
lea r9d, [r13 - 6]
mov esi, 6400
mov edi, 6388
call plate
xor r9d, r9d
1: push r9
lea ecx, [rbx + r9 + 3]
lea edx, [rbp + 2]
mov r8d, 1
mov r9d, r8d
mov esi, KEEP
mov edi, 6396
call box
pop r9
add r9d, 4
lea eax, [r12 - 4]
cmp r9d, eax
jb 1b
lea ecx, [rbx + 2]
lea edx, [rbp + r13 - 2]
mov esi, 6548
call dot
lea ecx, [rbx + r12 - 7]
lea edx, [rbp + 4]
mov esi, 6394
call dot
mov esi, [rsp]
add esi, HELM
lea ecx, [rbx + r12 - 5]
lea edx, [rbp + 4]
call dot
mov esi, [rsp]
add esi, HELM + 6
lea ecx, [rbx + r12 - 5]
lea edx, [rbp + r13 - 2]
call dot
pop rsi
add esi, HELM + 12
lea ecx, [rbx + r12 - 3]
lea edx, [rbp + 4]
GO dot
END

FN plate, rbx, rbp, r12
mov ebp, ecx
mov ebx, r8d
mov r12d, edi
1: mov ecx, ebp
mov r8d, ebx
2: call cell
jc 3f
mov [rdi], si
mov [rdi + TILE_back], r12w
3: inc ecx
dec r8d
jnz 2b
inc edx
dec r9d
jnz 1b
RET
END

FN carve, rbx, rbp, r12, r13
mov ebx, ecx
mov ebp, edx
mov r12d, esi
mov r13d, esi
neg r13d
1: mov eax, r13d
cdq
xor eax, edx
sub eax, edx
mov ecx, r12d
sub ecx, eax
push rcx
mov edi, 2
call dice
pop rcx
add ecx, eax
lea r8d, [rcx + rcx + 1]
neg ecx
add ecx, ebx
lea edx, [rbp + r13]
mov r9d, 1
xor esi, esi
mov edi, KEEP
call box
inc r13d
cmp r13d, r12d
jle 1b
RET
END

FN worm, rbx, rbp, r12, r13
mov ebx, ecx
mov ebp, edx
mov r12d, esi
mov r13d, edi
1: mov edi, 2
call dice
lea esi, [rax + 1]
mov ecx, ebx
mov edx, ebp
call carve
lea ebx, [rbx + r12]
mov edi, 5
call dice
cmp eax, 1
ja 2f
lea eax, [rax + rax - 1]
add ebp, eax
2: mov eax, [r14 + PLACE_high]
sub eax, 9
cmp ebp, eax
cmovg ebp, eax
cmp ebp, r15d
cmovl ebp, r15d
lea eax, [rbx - 3]
mov ecx, [r14 + PLACE_wide]
sub ecx, 6
cmp eax, ecx
jb 3f
neg r12d
lea ebx, [rbx + r12 * 2]
3: dec r13d
jnz 1b
RET
END

FN cave_carve, rbx, rbp, r12
mov r15d, edx
mov ebx, ecx
mov ebp, edx
mov esi, 1
mov edi, [r14 + PLACE_wide]
call worm
mov ecx, ebx
mov edx, ebp
or esi, -1
mov edi, [r14 + PLACE_wide]
call worm
mov r12d, [r14 + PLACE_wide]
shr r12d, 4
1: mov edi, [r14 + PLACE_wide]
sub edi, 12
call dice
lea ecx, [rax + 6]
push rcx
mov edi, [r14 + PLACE_high]
sub edi, r15d
sub edi, 9
call dice
lea edx, [rax + r15]
pop rcx
mov esi, 1
mov edi, 25
call worm
dec r12d
jnz 1b
RET
END

FN cave_dress, rbx, rbp, r12, r13
xor r12d, r12d
xor r13d, r13d
mov ebx, [r14 + PLACE_wide]
imul ebx, r15d
mov ebp, [r14 + PLACE_wide]
1: lea rdi, [r14 + rbx * 8 + PLACE_tiles]
cmp word ptr [rdi + TILE_back], CAVE_BACK
jne 8f
cmp word ptr [rdi], CAVE_DIRT
jne 2f
push rdi
mov edi, 45
call dice
pop rdi
test eax, eax
jnz 8f
mov word ptr [rdi], 3608
jmp 8f
2: cmp word ptr [rdi], 0
jne 8f
mov eax, ebx
sub eax, ebp
cmp word ptr [r14 + rax * 8 + PLACE_tiles], CAVE_DIRT
jne 3f
push rdi
mov edi, 7
call dice
pop rdi
test eax, eax
jnz 3f
mov word ptr [rdi], 3570
jmp 8f
3: lea eax, [rbx + rbp]
cmp word ptr [r14 + rax * 8 + PLACE_tiles], CAVE_DIRT
jne 8f
push rdi
inc r12d
mov edi, r12d
call dice
test eax, eax
cmovz r13d, ebx
mov edi, 60
call dice
pop rdi
mov ecx, 3568
cmp eax, 6
jb 4f
mov ecx, 3584
cmp eax, 9
jb 4f
mov ecx, 3566
cmp eax, 11
jb 4f
mov ecx, 3572
cmp eax, 13
jb 4f
mov ecx, 3604
cmp eax, 14
jae 8f
4: mov [rdi], cx
8: inc ebx
mov eax, [r14 + PLACE_count]
imul ecx, ebp, 7
sub eax, ecx
cmp ebx, eax
jb 1b
mov eax, r13d
RET
END

FN cave_make, rbx, rbp, r15
call door_spot
mov ebx, ecx
mov ebp, edx
lea ecx, [rbx + 3]
mov r8d, 2
mov r9d, 10
xor esi, esi
mov edi, KEEP
call box
lea ecx, [rbx + 3]
lea edx, [rbp + 9]
call cave_carve
lea r15d, [rbp + 5]
call cave_dress
mov word ptr [r14 + rax * 8 + PLACE_tiles], RUNE_DOOR
mov r15d, 1
1: lea ecx, [rbx + 3]
lea edx, [rbp + r15 * 4 - 1]
mov r8d, 1
mov r9d, r8d
mov esi, 3572
mov edi, KEEP
call box
inc r15d
cmp r15d, 3
jb 1b
lea ecx, [rbx + 1]
lea edx, [rbp - 1]
call cell
jc 9f
mov edi, TORCH
mov esi, 10
mov edx, eax
GO drop_tile
9: RET
END

FN mine_make, rbx, rbp, r12, r13, r14, r15
mov r14, rdi
lea rdi, [r14 + PLACE_tiles]
mov ecx, MINE_WIDE * (MINE_HIGH - 4)
mov eax, CAVE_DIRT | CAVE_BACK << 16
rep stosq
mov ecx, MINE_WIDE * 4
mov eax, BEDROCK
rep stosq
mov ecx, 50
mov edx, 8
call cave_carve
mov r12d, 9
1: mov edi, 88
call dice
lea ebx, [rax + 6]
mov edi, 36
call dice
lea ebp, [rax + 14]
lea ecx, [rbx - 3]
lea edx, [rbp - 1]
mov r8d, 7
mov r9d, 4
mov esi, MAGIC
mov edi, MAGIC_BACK
call box
mov r13d, 5
2: mov edi, 7
call dice
lea ecx, [rbx + rax - 3]
push rcx
mov edi, 4
call dice
lea edx, [rbp + rax - 1]
pop rcx
mov esi, VEIN
mov eax, ORE
cmp r13d, 2
cmovbe esi, eax
call dot
dec r13d
jnz 2b
dec r12d
jnz 1b
mov r15d, 10
call cave_dress
mov r12d, 4
3: mov edi, 80
call dice
lea ebx, [rax + 5]
imul ebp, r12d, 10
add ebp, 8
call fort_make
dec r12d
jnz 3b
mov ecx, 46
mov edx, 4
mov r8d, 9
mov r9d, 5
xor esi, esi
mov edi, CAVE_BACK
call box
mov ecx, 46
mov edx, 9
mov r8d, 9
mov r9d, 1
mov esi, 9388
mov edi, 9390
call box
mov word ptr [r14 + (8 * MINE_WIDE + 50) * 8 + PLACE_tiles], MAIN_DOOR
mov word ptr [r14 + (9 * MINE_WIDE + 50) * 8 + PLACE_tiles], BEDROCK
mov word ptr [r14 + PLACE_head + WORLDHEAD_tempo], 100
mov byte ptr [r14 + PLACE_head + WORLDHEAD_entry_level], 1
mov word ptr [r14 + PLACE_head + WORLDHEAD_blast], CAVE
RET
END

FN fort_make
mov ecx, ebx
mov edx, ebp
mov r8d, 11
mov r9d, 6
mov esi, 9388
mov edi, 9390
call box
lea ecx, [rbx + 1]
lea edx, [rbp + 1]
mov r8d, 9
mov r9d, 4
xor esi, esi
mov edi, 9390
call box
mov ecx, ebx
lea edx, [rbp + 3]
mov r8d, 11
mov r9d, 2
xor esi, esi
mov edi, 9390
call box
lea ecx, [rbx + 2]
lea edx, [rbp + 1]
mov r8d, 1
mov r9d, 4
mov esi, 9392
mov edi, KEEP
call box
lea ecx, [rbx + 8]
lea edx, [rbp + 1]
mov r8d, 1
mov r9d, 4
mov esi, 9392
mov edi, KEEP
call box
lea ecx, [rbx + 5]
lea edx, [rbp + 4]
call cell
mov word ptr [rdi], CHEST
push rax
push rax
mov edx, eax
mov edi, BOOM
mov esi, 5
call drop_tile
mov edi, 2
call dice
lea edi, [rax * 2 + 12522]
mov esi, 5
pop rdx
pop rax
GO drop_tile
END

FN mine_key
xor ecx, ecx
AT rdi, shelf_key + 4
mov dword ptr [rdi], 'M' | 'I' << 8 | 'N' << 16 | 'E' << 24
mov byte ptr [rdi + 4], '_'
1: mov edx, eax
and edx, 15
lea esi, [rdx + '0']
lea r8d, [rdx + 'A' - 10]
cmp edx, 10
cmovae esi, r8d
mov [rdi + rcx + 5], sil
shr eax, 4
inc ecx
cmp ecx, 8
jb 1b
mov dword ptr [rip + shelf_key], 13
RET
END

FN rule_world, rbx, rbp, r12, r13
mov ebp, edi
mov r12d, esi
mov r13, rdx
call shelf_find
jnc 9f
mov edi, 1
mov esi, LIVE_SIZE
C calloc
mov rbx, rax
cmp rax, 1
jb 9f
mov byte ptr [rbx + KEEP_changed], 2
AT rax, place_pack
mov [rbx + KEEP_pack], rax
AT rax, place_free
mov [rbx + KEEP_free], rax
mov rdi, rbx
call shelf_add
mov rdi, rbx
mov esi, MINE_WIDE
mov edx, MINE_HIGH
call place_size
mov rdi, rbx
call r13
mov [rbx + LIVE_rule], ebp
mov eax, [rip + now_s]
add eax, r12d
mov [rbx + LIVE_ends], eax
mov word ptr [rbx + PLACE_head + WORLDHEAD_tempo], 100
mov byte ptr [rbx + PLACE_head + WORLDHEAD_entry_level], 1
mov rax, rbx
9: RET
END

FN mine_enter
mov edi, STONES
call wearing
jnc 1f
BUBBLE mine_dark
RET
1: call shelf_blank
mov rdi, r14
call place_hash
call mine_key
mov edi, RULE_MINE
mov esi, MINE_LASTS
AT rdx, mine_make
call rule_world
jc 9f
mov ecx, [rip + now_s]
cmp ecx, [rax + LIVE_ends]
jb 4f
BUBBLE mine_fallen
9: RET
4: mov rdi, rax
mov byte ptr [r15 + PLAYER_goal + WORLD_NAME + 1], 0
call world_enter
TELL mine_hello
RET
END

FN rule_place
mov eax, [r14 + LIVE_rule]
cmp eax, 1
cmc
jnc 1f
jne 2f
cmp r12d, BOOM
je 1f
BUBBLE mine_only
stc
1: RET
2: BUBBLE park_only
stc
RET
END

FN rule_break
mov eax, [r14 + LIVE_rule]
cmp eax, 1
cmc
jnc 1f
jne 2f
cmp r12d, MAGIC
je 2f
cmp r12d, VEIN
je 2f
cmp r12d, ORE
je 2f
clc
1: RET
2: cmp r12d, SAND
je 1b
cmp r12d, CLAM
je 1b
stc
RET
END

FN boom_hit, rbx, rbp, r12, r13
cmp dword ptr [r14 + LIVE_rule], RULE_MINE
jne 9f
mov edi, 0x61
mov esi, ebx
mov edx, BOOM
call particle
SOUND sound_boom
mov eax, ebx
xor edx, edx
div dword ptr [r14 + PLACE_wide]
mov r12d, edx
mov r13d, eax
mov ebp, 8
1: mov eax, ebp
xor edx, edx
mov ecx, 3
div ecx
lea ecx, [r12 + rdx - 1]
lea edx, [r13 + rax - 1]
call cell
jc 2f
mov ebx, eax
call boom_tile
2: dec ebp
jns 1b
EACH qword ptr [r14 + LIVE_present]
call stand_tile
sub ecx, r12d
sub edx, r13d
inc ecx
inc edx
cmp ecx, 2
ja 3f
cmp edx, 2
ja 3f
call on_respawn
3: ENDEACH
9: xor eax, eax
RET
END

FN boom_tile, rbp
mov rbp, rdi
movzx eax, word ptr [rbp]
or ax, [rbp + TILE_back]
jz 9f
movzx eax, word ptr [rbp]
mov ecx, eax
ITEM_AT rcx
movzx ecx, byte ptr [rcx + ITEM_kind]
cmp ecx, IS_STRONG
je 9f
cmp ecx, IS_MAIN_DOOR
je 9f
mov edi, ORE
cmp eax, ORE
je 1f
mov edi, 2
cmp eax, VEIN
jne 2f
call dice
lea edi, [rax + MAGIC]
mov esi, 1
jmp 3f
1: call pull
3: mov edx, ebx
call drop_tile
2: xor eax, eax
mov [rbp], eax
mov [r14 + rbx * 4 + LIVE_hits], eax
and word ptr [rbp + TILE_flags], TILE_STAYS
mov edi, ebx
GO tile_send
9: RET
END

FN mine_tick
AT rdi, mine_world
GO worlds_each
END

FN mine_world
cmp dword ptr [r14 + LIVE_rule], RULE_MINE
jne 9f
mov eax, [r14 + LIVE_ends]
sub eax, [rip + now_s]
jle 1f
cmp eax, 60
je 2f
cmp eax, 300
jne 9f
2: xor edx, edx
mov ecx, 60
div ecx
TELL_WORLD mine_left, num rax
RET
1: EACH qword ptr [r14 + LIVE_present]
TELL mine_over
call on_quit_to_exit
ENDEACH
9: RET
END

FN torch_tick, rbx
EACH qword ptr [rip + online]
test r14, r14
jz 3f
cmp word ptr [r14 + PLACE_head + WORLDHEAD_blast], CAVE
jne 3f
mov ebx, TORCH
1: mov edi, ebx
call wearing
jc 2f
mov edi, BURN_OUT
call dice
test eax, eax
jnz 2f
mov edi, ebx
or esi, -1
call bag_change
mov eax, ebx
ITEM_NAME rax
TELL torch_out, str rax
2: cmp ebx, STONES
mov ebx, STONES
jne 1b
3: ENDEACH
RET
END

FN mountain_make, rbx, rbp, r12, r13, r14
mov r14, rdi
call door_spot
mov ebp, edx
mov ebx, ecx
xor ecx, ecx
mov r8d, [r14 + PLACE_wide]
mov r9d, 1
mov esi, LAVA
mov edi, KEEP
call box
lea ecx, [rbx - 3]
mov edx, ebp
mov r8d, 7
mov r9d, 1
mov esi, 7624
mov edi, KEEP
call box
add ebx, 5
mov r12d, 1
sub ebp, 2
1: mov ecx, ebx
mov edx, ebp
mov r8d, 2
mov r9d, 1
mov esi, 7624
mov edi, KEEP
call box
xor r13d, 1
jz 2f
lea ecx, [rbx + 2]
lea eax, [rbx - 1]
test r12d, r12d
cmovs ecx, eax
mov edx, ebp
mov esi, 162
call dot
2: lea ebx, [rbx + r12 * 4]
sub ebp, 2
lea eax, [rbx - 6]
mov ecx, [r14 + PLACE_wide]
sub ecx, 14
cmp eax, ecx
jb 3f
neg r12d
lea ebx, [rbx + r12 * 8]
3: cmp ebp, 6
ja 1b
mov ecx, ebx
mov edx, ebp
mov r8d, 3
mov r9d, 1
mov esi, 7624
mov edi, KEEP
call box
lea ecx, [rbx + 1]
lea edx, [rbp - 1]
mov esi, 1792
call dot
9: RET
END

FN orb_touch
mov esi, ORB
call bag_count
test eax, eax
jnz 1f
mov edi, ORB
mov esi, 1
call bag_give
TELL orb_got
1: RET
END

FN rule_tread
call stand_tile
mov edi, eax
cmp dword ptr [r14 + LIVE_rule], RULE_TREK
jb 1f
GO trek_tread
1: cmp dword ptr [r14 + LIVE_rule], 5
jne 3f
GO fair_tread
3: cmp dword ptr [r14 + LIVE_rule], 6
jne 4f
GO war_tread
4: cmp word ptr [r14 + rdi * 8 + PLACE_tiles], GREAT_ORB
jne 2f
GO orb_touch
2: RET
END
