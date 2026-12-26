#include "core.inc"
#include "feats.inc"
#include "tables/table.inc"

.equ CRYSTAL, 2242
.equ RAINBOW, 3146
.equ HARMONIZER, 5258
.equ HARMONIC_LOCK, 5260
.equ BORROWS, 0x9248
.equ FULL, 5
.equ SLACK, 5
.equ SLACK_WIDE, 15
.equ WANT_LEAST, 8
.equ WANT_SPREAD, 40

.macro MADE red, green, blue, white, black, item, count=1
.short \red | \green << 3 | \blue << 6 | \white << 9 | \black << 12, \item, \count
.endm

CONST
TABLE made, 3
#include "tables/crystals.inc"
ENDTABLE
.balign 8
chi:
#include "tables/chi.inc"
.balign 4
.globl chi_names
chi_names:
.irp n, earth, water, fire, wind
LINK chi_\n
.endr
chi_amounts:
.irp n, bit, some, far, vast
LINK chi_\n
.endr

ROOM chi_left, 16

FN chi_of
AT rdx, chi
mov ecx, eax
shr eax, 3
movzx eax, byte ptr [rdx + rax]
and ecx, 6
shr eax, cl
and eax, 3
RET
END

FN crystal_unit
lea ecx, [rax + rax * 2 - 3 * CRYSTAL]
shr ecx, 1
mov eax, 1
shl eax, cl
RET
END

FN crystal_now
movzx eax, word ptr [r14 + rbx * 2 + PLACE_values]
test eax, eax
jnz 1f
movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
call crystal_unit
1: RET
END

FN crystal_match
mov esi, eax
xor eax, eax
AT rdx, made
mov ecx, made_rows
1: movzx edi, word ptr [rdx]
mov r8d, edi
xor r8d, esi
sub edi, esi
jz 3f
xor r8d, edi
test r8d, BORROWS
jnz 2f
or eax, edi
2: add rdx, 6
dec ecx
jnz 1b
stc
3: RET
END

FN chi_take
movzx eax, word ptr [rax]
test eax, eax
jz 1f
mov edi, eax
ITEM_AT rdi
movzx edi, word ptr [rdi + ITEM_rarity]
cmp edi, 999
jae 1f
call chi_of
AT rdx, chi_left
sub [rdx + rax * 4], edi
1: RET
END

FN crystal_left, rbp
movd xmm0, dword ptr [r14 + rbx * 4 + PLACE_stamps]
pxor xmm1, xmm1
punpcklbw xmm0, xmm1
punpcklwd xmm0, xmm1
movdqa [rip + chi_left], xmm0
mov eax, ebx
xor edx, edx
div dword ptr [r14 + PLACE_wide]
lea r8d, [rax - 1]
lea r9d, [rdx - 1]
mov ebp, 8
1: cmp ebp, 4
je 2f
mov eax, ebp
xor edx, edx
mov ecx, 3
div ecx
add eax, r8d
add edx, r9d
cmp eax, [r14 + PLACE_high]
jae 2f
cmp edx, [r14 + PLACE_wide]
jae 2f
imul eax, [r14 + PLACE_wide]
add eax, edx
lea rsi, [r14 + rax * 8 + PLACE_tiles]
mov rax, rsi
call chi_take
lea rax, [rsi + TILE_back]
call chi_take
2: dec ebp
jns 1b
mov ecx, SLACK_WIDE
mov edx, SLACK
cmp word ptr [r14 + rbx * 8 + PLACE_tiles + TILE_back], HARMONIZER
cmove edx, ecx
movzx eax, word ptr [r14 + PLACE_head + WORLDHEAD_lock_tile]
cmp eax, [r14 + PLACE_count]
jae 3f
cmp word ptr [r14 + rax * 8 + PLACE_tiles], HARMONIC_LOCK
cmove edx, ecx
3: AT rsi, chi_left
lea r8d, [rdx + rdx]
xor edi, edi
mov ecx, 3
4: mov eax, [rsi + rcx * 4]
add eax, edx
cmp r8d, eax
adc edi, 0
cmp r8d, eax
jb 5f
and dword ptr [rsi + rcx * 4], 0
5: dec ecx
jns 4b
neg edi
RET
END

FN crystal_say
call crystal_match
jnc 2f
test eax, eax
jz 1f
BUBBLE crystal_hums
RET
1: BUBBLE crystal_silent
RET
2: BUBBLE crystal_peak
RET
END

FN crystal_put, r12, r13
movzx eax, word ptr [rbp]
sub eax, CRYSTAL
cmp eax, 8
ja tile_put_here
mov edi, ebx
xor esi, esi
call tile_check
jc 9f
call crystal_now
mov r13d, eax
xor edx, edx
mov ecx, 7
div ecx
cmp edx, FULL
jae 8f
push rdx
mov edi, r12d
or esi, -1
call bag_change
pop rdx
jc 9f
mov eax, r12d
mov r12d, edx
call crystal_unit
add r13d, eax
mov [r14 + rbx * 2 + PLACE_values], r13w
TOUCH r14
cmp r12d, FULL - 1
jne 2f
xor r12d, r12d
1: mov edi, WANT_SPREAD
call dice
add eax, WANT_LEAST
rol r12d, 8
add r12d, eax
test r12d, 0xff000000
jz 1b
mov [r14 + rbx * 4 + PLACE_stamps], r12d
2: mov edi, 0x2c
call spark
mov eax, r13d
GO crystal_say
8: BUBBLE crystal_full
9: RET
tile_put_here: GO tile_put
END

FN crystal_spill, r12
call crystal_now
mov r12d, eax
xor edi, edi
1: mov esi, r12d
and esi, 7
jz 2f
push rdi
lea edi, [rdi + rdi + CRYSTAL]
mov edx, ebx
call drop_tile
pop rdi
2: inc edi
shr r12d, 3
jnz 1b
RET
END

FN crystal_hit, r12, r13
call crystal_now
mov r13d, eax
call crystal_match
jc 9f
mov r12, rdx
call crystal_left
jc 9f
mov edi, ebx
mov esi, TO_BREAK
call tile_can
jc 9f
mov edi, 2
call drops_room
jnc 1f
BUBBLE tile_ground_full
clc
9: RET
1: call tile_gone
cmp word ptr [rbp + TILE_back], HARMONIZER
jne 2f
and word ptr [rbp + TILE_back], 0
mov edi, ebx
call tile_send
2: movzx edi, word ptr [r12 + 2]
movzx esi, word ptr [r12 + 4]
mov edx, ebx
call drop_tile
movzx edx, word ptr [r12 + 2]
FEAT F_CRYSTAL, 1, edx
call day_shards
mov edi, 0x2c
call spark
mov eax, ebx
add eax, [r14 + PLACE_wide]
cmp eax, [r14 + PLACE_count]
jae 8f
cmp word ptr [r14 + rax * 8 + PLACE_tiles], RAINBOW
jne 8f
mov edi, 5
call dice
test eax, eax
jnz 8f
mov edi, 5
call dice
mov edi, CRYSTAL - 2
3: add edi, 2
mov ecx, r13d
and ecx, 7
shr r13d, 3
sub eax, ecx
jns 3b
mov esi, 1
mov edx, ebx
call drop_tile
8: clc
RET
END

FN crystal_page, rbp, r12, r13
call crystal_now
mov r12d, eax
mov r13d, eax
mov ebp, CRYSTAL
1: mov eax, r13d
and eax, 7
jz 2f
mov ecx, ebp
ITEM_NAME rcx
SHOW dlg_crystal, num rax, str rcx, num rbp
2: add ebp, 2
shr r13d, 3
jnz 1b
mov eax, r12d
call crystal_match
jnc 5f
mov r13d, eax
mov ebp, CRYSTAL
test eax, eax
jnz 3f
SHOW dlg_crystal_silent
jmp 9f
3: test r13d, 7
jz 4f
mov ecx, ebp
ITEM_NAME rcx
SHOW dlg_crystal_wants, str rcx
4: add ebp, 2
shr r13d, 3
jnz 3b
jmp 9f
5: call crystal_left
jc 6f
SHOW dlg_crystal_ready
jmp 9f
6: SHOW dlg_crystal_off
xor ebp, ebp
7: AT rax, chi_left
mov eax, [rax + rbp * 4]
test eax, eax
jz 8f
cdq
xor eax, edx
sub eax, edx
xor ecx, ecx
.irp n, 15, 25, 40
cmp eax, \n
cmc
adc ecx, 0
.endr
AT r12, chi_more
AT r13, chi_less
test edx, edx
cmovs r12, r13
AT rdx, chi_amounts
lea rdx, [rdx + rcx * 4]
FOLLOW rdx
mov r13, rax
AT rdx, chi_names
lea rdx, [rdx + rbp * 4]
FOLLOW rdx
SHOW dlg_crystal_chi, str r13, str r12, str rax
8: inc ebp
cmp ebp, 4
jb 7b
9: SHOW dlg_info_end
RET
END
