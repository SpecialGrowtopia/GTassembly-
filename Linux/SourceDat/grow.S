#include "core.inc"
#include "tables/table.inc"

.equ HOUR, 3600
.equ BLOCK, 0x11
.equ SOIL, 8772
.equ ROOTS, 8622
.equ ROOT_STEP, 6
.equ ROOT_KINDS, 16
.equ ROOT_SEED, 1
.equ ROOT_YOUNG, 2
.equ ROOT_MATURE, 4
.equ ROOT_LEVELS, 5
.equ CUTTINGS, 8740
.equ PINE_ROOTS, 9674
.equ PINE_CUTTING, 8
.equ PINE_XP, 6
.equ FUEL_BOX_LIT, 3128

CONST
#include "tables/grow.inc"

FN tree_age
movzx eax, word ptr [r14 + rdi * 8 + PLACE_tiles]
ITEM_AT rax
cmp byte ptr [rax + ITEM_kind], IS_SEED
jne 1f
mov ecx, [rip + now_s]
mov edx, [r14 + rdi * 4 + PLACE_stamps]
sub ecx, edx
cmp ecx, [rax + ITEM_grow]
jge 1f
sub edx, esi
mov [r14 + rdi * 4 + PLACE_stamps], edx
clc
RET
1: stc
RET
END

FN spray_time
mov edi, r12d
AT rdx, sprays
mov ecx, sprays_rows
call pair_find
imul esi, eax, HOUR
RET
END

FN use_spray
call tile_mine
jc 1f
call spray_time
mov edi, ebx
call tree_age
jc 2f
TOUCH r14
clc
1: RET
2: BUBBLE spray_refused
stc
RET
END

FN use_rain, r12, r13
call world_trust
jc 3f
call spray_time
mov r13d, esi
xor r12d, r12d
mov edi, [r14 + PLACE_count]
1: dec edi
js 2f
mov esi, r13d
call tree_age
cmc
adc r12d, 0
jmp 1b
2: test r12d, r12d
jz 4f
TOUCH r14
EACH qword ptr [r14 + LIVE_present]
mov rdi, r14
call world_enter
ENDEACH
clc
RET
3: GO trust_refuse
4: BUBBLE spray_refused
stc
RET
END

FN use_spatula
cmp word ptr [rbp], 0
je 2f
call tile_mine
jc 1f
xor word ptr [rbp + TILE_flags], TILE_FLIPPED
TOUCH r14
clc
RET
2: stc
1: RET
END

FN use_flan, r13
movzx r13d, word ptr [rbp]
movzx eax, word ptr [rbp + TILE_back]
test r13d, r13d
cmovz r13d, eax
test r13d, r13d
jz 8f
mov eax, r13d
ITEM_AT rax
movzx eax, byte ptr [rax + ITEM_kind]
sub eax, BLOCK
cmp eax, 1
ja 8f
mov edi, r13d
call prize_find
jnc 8f
mov edi, ebx
call note_seek
cmp rax, rdx
jae 1f
cmp [rax + NOTE_tile], bx
je 8f
1: mov edi, ebx
mov esi, TO_BREAK
call tile_check
jc 9f
mov edi, r13d
mov esi, 1
call bag_fits
jc 7f
call tile_gone
mov edi, r13d
mov esi, 1
call bag_change
clc
RET
7: BUBBLE goods_full
stc
RET
8: BUBBLE flan_refused
stc
9: RET
END

FN fire_set
cmp word ptr [rbp], 0
je 5f
mov edi, ebx
xor esi, esi
call tile_can
jc 6f
GO fire_light
5: stc
6: RET
END

FN fire_light
test word ptr [rbp + TILE_flags], TILE_WET | TILE_FIRE
jnz 5f
movzx edi, word ptr [rbp]
AT rdx, burns
mov ecx, burns_rows
call pair_find
jc 1f
mov [rbp], ax
mov ecx, [rip + now_s]
mov [r14 + rbx * 4 + PLACE_stamps], ecx
and word ptr [r14 + rbx * 2 + PLACE_values], 0
cmp eax, FUEL_BOX_LIT
jne 2f
call burn_box
1: or word ptr [rbp + TILE_flags], TILE_FIRE
2: TOUCH r14
mov edi, 0x96
mov esi, ebx
xor edx, edx
call particle
mov edi, ebx
call tile_send
clc
RET
5: stc
RET
END

FN fire_end
test word ptr [rbp + TILE_flags], TILE_FIRE
stc
jz 1f
call fire_out
clc
1: RET
END

FN area_each, rbx, rbp, r12, r13
push rcx
push rdx
push 0
mov eax, ebx
xor edx, edx
div dword ptr [r14 + PLACE_wide]
sub eax, esi
sub edx, esi
mov r12d, edx
mov r13d, eax
mov ecx, [rsp + 8]
imul ecx, ecx
1: dec ecx
js 3f
push rcx
mov eax, ecx
xor edx, edx
div dword ptr [rsp + 16]
add edx, r12d
add eax, r13d
cmp edx, [r14 + PLACE_wide]
jae 2f
cmp eax, [r14 + PLACE_high]
jae 2f
imul eax, [r14 + PLACE_wide]
lea ebx, [rax + rdx]
lea rbp, [r14 + rbx * 8 + PLACE_tiles]
call [rsp + 24]
cmc
adc dword ptr [rsp + 8], 0
2: pop rcx
jmp 1b
3: pop rax
pop rdx
pop rcx
cmp eax, 1
RET
END

FN use_balloon
AT rcx, fire_end
mov esi, 1
mov edx, 4
GO area_each
END

FN use_flame
AT rcx, fire_set
mov esi, 1
mov edx, 3
call area_each
jc 1f
HERALD tile_fire_started, str [r15+PLAYER_name]
clc
1: RET
END

FN root_kind
lea eax, [rdi - ROOTS]
xor edx, edx
mov ecx, ROOT_STEP
div ecx
cmp eax, ROOT_KINDS
cmc
RET
END

FN root_check
cmp word ptr [rbp], 0
jne 2f
mov edi, r12d
call root_kind
jc 2f
cmp edx, ROOT_SEED
jne 2f
mov eax, [r14 + PLACE_wide]
add eax, ebx
cmp eax, [r14 + PLACE_count]
jae 1f
movzx edi, word ptr [r14 + rax * 8 + PLACE_tiles]
cmp edi, SOIL
je 2f
call root_kind
jc 1f
cmp edx, ROOT_YOUNG
je 2f
1: BUBBLE root_soil
stc
RET
2: clc
RET
END

FN root_grow, rbx
mov ebx, edi
call root_kind
jc 9f
cmp edx, ROOT_SEED
jne 9f
mov edi, [r14 + PLACE_wide]
add edi, esi
cmp edi, [r14 + PLACE_count]
jae 9f
lea rcx, [r14 + rdi * 8 + PLACE_tiles]
lea r8, [r14 + rdi * 2 + PLACE_values]
inc ebx
mov edx, 1
movzx eax, word ptr [rcx]
cmp eax, ebx
jne 1f
mov dx, [r8]
inc edx
cmp edx, ROOT_LEVELS
jbe 2f
add ebx, ROOT_MATURE - ROOT_YOUNG
xor edx, edx
jmp 2f
1: cmp eax, SOIL
je 2f
push rdi
push rdx
mov edi, eax
call root_kind
sbb eax, eax
cmp edx, ROOT_YOUNG
pop rdx
pop rdi
jne 9f
test eax, eax
jnz 9f
lea rcx, [r14 + rdi * 8 + PLACE_tiles]
2: mov [rcx], bx
mov [r8], dx
TOUCH r14
GO tile_send
9: RET
END

FN root_take, r12, r13
cmp [rbp], r12w
jne 9f
mov edi, r12d
call root_kind
jc 2f
cmp edx, ROOT_MATURE
jne 9f
lea r12d, [rax * 2 + CUTTINGS]
mov edi, 3
call dice
lea r13d, [rax + 1]
mov edi, 12
call drops_room
jc 8f
mov edi, 11
call dice
lea edi, [rax + 5]
mov esi, ebx
call gems_tile
mov edi, 1
jmp 3f
2: lea eax, [r12 - PINE_ROOTS]
cmp eax, 4
ja 9f
mov edi, 1
call drops_room
jc 8f
add r12d, PINE_CUTTING
mov edi, 10
call dice
xor r13d, r13d
cmp eax, 1
adc r13d, 0
mov edi, PINE_XP
3: call xp_give
mov edi, r12d
mov esi, r13d
mov edx, ebx
call drop_tile
mov word ptr [rbp], SOIL
and word ptr [r14 + rbx * 2 + PLACE_values], 0
TOUCH r14
mov edi, ebx
call tile_send
clc
RET
8: BUBBLE tile_ground_full
clc
RET
9: stc
RET
END
