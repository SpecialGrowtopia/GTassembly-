#include "core.inc"
#include "feats.inc"
#include "button.inc"
#include "arena.inc"

.equ ARENAS, 64
.equ LIFE, 100
.equ ARENA_LONG, 240
.equ SWAP_WAIT, 3
.equ TRAINER_XP, 100

.macro PET item, kind, cool, hit, flags, op1, a1, s1, op2, a2, s2, n
.short \item
.byte \kind, \cool, \hit, \flags, \op1, \a1, \s1, \op2, \a2, \s2
LINK pet_\n
.endm

.macro PCT who, effect, sign
cmp byte ptr [\who + PET_secs + \effect], 0
je .Lpct\@
movzx eax, byte ptr [\who + PET_amts + \effect]
\sign esi, eax
.Lpct\@:
.endm

CONST
#include "tables/pets.inc"
.balign 4
op_acts:
.irp n, rand, wild, static, grow, eat, zap, need, last, prec, vs, clean, heal, mend, back, mind, wish, throw, sky, drain, push, splash, spill, cold, spirit
LINK op_\n
.endr

ROOM arenas, ARENAS*ARENA_SIZE

FN pet_find
AT rdx, pets
xor ecx, ecx
1: cmp [rdx], ax
je 2f
add rdx, PETROW_SIZE
inc ecx
cmp ecx, PETS
jb 1b
xor eax, eax
AT rdx, pets
stc
RET
2: mov eax, ecx
RET
END

FN row_word
imul eax, eax, PETROW_SIZE
AT rdx, pets
add rdx, rax
xor ecx, ecx
GO row_text
END

FN pet_word
push rcx
call pet_find
pop rcx
GO row_text
END

FN row_text
add rdx, PETROW_words
movsxd rax, dword ptr [rdx]
add rax, rdx
1: dec ecx
js 3f
2: inc rax
cmp byte ptr [rax - 1], 0
jne 2b
jmp 1b
3: RET
END

FN pet_active
mov eax, [rdi + SIDE_active]
imul eax, eax, PET_SIZE
add rax, rdi
RET
END

FN pet_resting
mov eax, [rdi + SIDE_active]
xor eax, 1
imul eax, eax, PET_SIZE
add rax, rdi
RET
END

FN pet_hurt
sub [rdi + PET_life], esi
jg 1f
xor eax, eax
mov [rdi + PET_life], eax
xchg al, [rdi + PET_secs + E_REVIVE]
test eax, eax
jz 1f
movzx eax, byte ptr [rdi + PET_amts + E_REVIVE]
imul eax, [rdi + PET_most]
xor edx, edx
mov ecx, 100
div ecx
mov [rdi + PET_life], eax
1: RET
END

FN pet_heal
mov eax, [rdi + PET_life]
test eax, eax
jz 1f
cmp byte ptr [rdi + PET_secs + E_TRAUMA], 0
jne 1f
add eax, esi
mov esi, [rdi + PET_most]
cmp eax, esi
cmova eax, esi
mov [rdi + PET_life], eax
1: RET
END

FN pet_put
cmp eax, BAD
jb 2f
bt dword ptr [rdi + PET_traits], T_DUCK
jnc 1f
cmp byte ptr [rdi + PET_duck], 0
jne 1f
mov byte ptr [rdi + PET_duck], 30
RET
1: bt dword ptr [rdi + PET_traits], T_SHELL
jnc 2f
mov r8d, 1
sub ecx, 2
cmovle ecx, r8d
2: cmp eax, E_BOOST
jne 3f
cmp byte ptr [rdi + PET_secs + E_BOOST], 0
je 3f
movzx r8d, byte ptr [rdi + PET_amts + E_BOOST]
add edx, r8d
mov r8d, 250
cmp edx, r8d
cmova edx, r8d
3: mov [rdi + rax + PET_secs], cl
mov [rdi + rax + PET_amts], dl
RET
END

FN pet_build, rbx, rbp
mov rbx, rdi
mov rax, [rsi]
mov [rbx + PET_items], rax
xor ebp, ebp
1: movzx eax, word ptr [rbx + rbp * 2 + PET_items]
call pet_find
mov [rbx + rbp + PET_rows], al
test byte ptr [rdx + PETROW_flags], PASSIVE
jz 2f
movzx eax, byte ptr [rdx + PETROW_ops + 1]
bts dword ptr [rbx + PET_traits], eax
2: test ebp, ebp
jnz 3f
mov al, [rdx + PETROW_kind]
mov [rbx + PET_kind], al
3: inc ebp
cmp ebp, 3
jb 1b
mov eax, LIFE
bt dword ptr [rbx + PET_traits], T_BIG
jnc 4f
mov eax, LIFE * 13 / 10
4: mov [rbx + PET_life], eax
mov [rbx + PET_most], eax
RET
END

FN side_swap, rbx, rbp
mov rbx, rdi
call pet_resting
cmp dword ptr [rax + PET_life], 0
je 9f
mov [rbx + SIDE_swap], esi
call pet_active
mov rbp, rax
mov rdi, [rbx + SIDE_foe]
call pet_active
cmp byte ptr [rax + PET_secs + E_SURPRISE], 0
je 1f
mov byte ptr [rax + PET_secs + E_SURPRISE], 0
movzx esi, byte ptr [rax + PET_amts + E_SURPRISE]
push rsi
mov rdi, rbx
call pet_resting
mov rdi, rax
call pet_hurt
pop rsi
mov rdi, rbp
call pet_hurt
1: cmp byte ptr [rbp + PET_secs + E_LASH], 0
je 2f
movzx esi, byte ptr [rbp + PET_amts + E_LASH]
mov rdi, rbp
call pet_hurt
2: pxor xmm0, xmm0
movups [rbp + PET_secs], xmm0
movups [rbp + PET_secs + 16], xmm0
xor dword ptr [rbx + SIDE_active], 1
mov rdi, rbx
call pet_active
bt dword ptr [rax + PET_traits], T_WIND
jc 3f
mov ecx, 0x010101
movd xmm0, ecx
movd xmm1, dword ptr [rax + PET_cool]
pmaxub xmm0, xmm1
movd dword ptr [rax + PET_cool], xmm0
3: mov rax, [rbx + SIDE_home]
mov dword ptr [rax + ARENA_dirty], 1
clc
RET
9: stc
RET
END

FN swap_try
cmp dword ptr [rdi + SIDE_swap], 0
jne 9f
call pet_active
cmp byte ptr [rax + PET_secs + E_LOCK], 0
jne 9f
mov esi, SWAP_WAIT
GO side_swap
9: stc
RET
END

FN bite
mov esi, [r12 + SIDE_power]
cmp byte ptr [rbp + PET_secs + E_ABSORB], 0
je 1f
mov rdi, rbp
call pet_heal
mov eax, 3
jmp 9f
1: cmp byte ptr [rbp + PET_secs + E_ESCAPE], 0
je 2f
mov byte ptr [rbp + PET_secs + E_ESCAPE], 0
mov rdi, [r12 + SIDE_foe]
mov esi, SWAP_WAIT
call side_swap
jc 2f
mov rdi, [r12 + SIDE_foe]
call pet_active
mov word ptr [rax + PET_secs + E_DODGE], 4
jmp 7f
2: test byte ptr [r13 + PETROW_flags], SURE
jnz 3f
cmp byte ptr [rbp + PET_secs + E_DODGE], 0
jne 7f
bt dword ptr [rbp + PET_traits], T_SOAR
jnc 3f
mov edi, 4
call dice
test eax, eax
jz 7f
3: test byte ptr [r13 + PETROW_flags], PIERCE
jnz 4f
cmp byte ptr [rbp + PET_secs + E_BLOCK], 0
jne 8f
4: mov esi, [r12 + SIDE_extra]
add esi, 100
PCT rbx, E_BOOST, add
PCT rbx, E_CHARGE, add
PCT rbx, E_WEAK, sub
PCT rbp, E_SOFT, add
PCT rbp, E_GHOST, sub
mov byte ptr [rbx + PET_secs + E_CHARGE], 0
bt dword ptr [rbp + PET_traits], T_TOUGH
sbb eax, eax
and eax, 25
sub esi, eax
movzx eax, byte ptr [rbp + PET_kind]
sub eax, [r12 + SIDE_element]
and eax, 3
jz 5f
cmp eax, 2
je 5f
mov ecx, [r12 + SIDE_versus]
lea ecx, [rsi + rcx + 25]
lea esi, [rsi - 25]
cmovb esi, ecx
5: mov rcx, [r12 + SIDE_home]
cmp dword ptr [rcx + ARENA_sky_left], 0
je 6f
cmp dword ptr [rcx + ARENA_sky], SKY_HAZE
jne 6f
lea ecx, [rsi + 25]
sub esi, 25
cmp dword ptr [r12 + SIDE_element], FIRE
cmove esi, ecx
6: mov eax, 10
cmp esi, eax
cmovl esi, eax
imul esi, [r12 + SIDE_power]
lea eax, [rsi + 99]
xor edx, edx
mov ecx, 100
div ecx
mov [r12 + SIDE_dealt], eax
cmp byte ptr [rbx + PET_secs + E_CRIT], 0
je 6f
mov edi, 100
call dice
cmp al, [rbx + PET_amts + E_CRIT]
jae 6f
shl dword ptr [r12 + SIDE_dealt], 1
6: cmp byte ptr [rbp + PET_static], 10
adc byte ptr [rbp + PET_static], 0
mov rdi, rbp
mov esi, [r12 + SIDE_dealt]
call pet_hurt
cmp byte ptr [rbp + PET_secs + E_THORNS], 0
je 6f
movzx esi, byte ptr [rbp + PET_amts + E_THORNS]
mov rdi, rbx
GO pet_hurt
6: RET
7: mov eax, 1
jmp 9f
8: mov eax, 2
9: mov [r12 + SIDE_result], eax
RET
END

FN cast, rbx, rbp, r12, r13
mov r12, rdi
call pet_active
mov rbx, rax
mov rdi, [r12 + SIDE_foe]
call pet_active
mov rbp, rax
cmp esi, 3
jae 9f
cmp byte ptr [rbx + PET_secs + E_STUN], 0
jne 9f
cmp byte ptr [rbx + rsi + PET_cool], 0
jne 9f
movzx ecx, byte ptr [rbx + rsi + PET_rows]
imul eax, ecx, PETROW_SIZE
AT r13, pets
add r13, rax
test byte ptr [r13 + PETROW_flags], PASSIVE
jnz 9f
inc ecx
mov [r12 + SIDE_last], ecx
movzx eax, byte ptr [r13 + PETROW_cool]
mov ecx, 1
bt dword ptr [rbx + PET_traits], T_WIND
jnc 1f
sub eax, 2
cmovle eax, ecx
1: cmp byte ptr [rbx + PET_secs + E_CHILL], 0
je 2f
add al, [rbx + PET_amts + E_CHILL]
sbb ecx, ecx
or eax, ecx
2: mov [rbx + rsi + PET_cool], al
mov rax, [r12 + SIDE_home]
mov dword ptr [rax + ARENA_dirty], 1
xor eax, eax
mov [r12 + SIDE_dealt], eax
mov [r12 + SIDE_result], eax
mov [r12 + SIDE_extra], eax
mov [r12 + SIDE_versus], eax
mov al, [r13 + PETROW_kind]
mov [r12 + SIDE_element], eax
mov al, [r13 + PETROW_hit]
mov [r12 + SIDE_power], eax
cmp byte ptr [rbx + PET_secs + E_FAIL], 0
je 3f
mov edi, 100
call dice
cmp al, [rbx + PET_amts + E_FAIL]
jb 8f
3: cmp byte ptr [rbx + PET_secs + E_POSSESS], 0
je 4f
mov byte ptr [rbx + PET_secs + E_POSSESS], 0
mov rbp, rbx
4: xor esi, esi
call ops_run
cmp dword ptr [r12 + SIDE_result], 0
jne 5f
cmp dword ptr [r12 + SIDE_power], 0
je 6f
call bite
6: mov esi, 1
call ops_run
5: clc
RET
8: mov dword ptr [r12 + SIDE_result], 4
clc
RET
9: stc
RET
END

FN ops_run
push rsi
lea rdi, [r13 + PETROW_ops]
call op_one
pop rsi
lea rdi, [r13 + PETROW_ops + 3]
GO op_one
END

FN op_one
movzx eax, byte ptr [rdi]
movzx edx, byte ptr [rdi + 1]
movzx ecx, byte ptr [rdi + 2]
cmp eax, NONE
je 9f
lea r8d, [rax - P_RAND]
cmp r8d, A_HEAL - P_RAND
setb r9b
xor r9b, sil
jz 9f
test al, 0x80
jnz 4f
mov rdi, rbx
test al, FOE
jz 1f
cmp dword ptr [r12 + SIDE_result], 0
jne 9f
mov rdi, rbp
1: test al, MATE
jz 2f
mov r8d, eax
mov rdi, r12
call pet_resting
mov rdi, rax
mov eax, r8d
2: and eax, 31
GO pet_put
4: cmp eax, H_DRAIN
jb 5f
cmp dword ptr [r12 + SIDE_result], 0
jne 9f
5: AT r9, op_acts
lea r9, [r9 + r8 * 4]
movsxd r8, dword ptr [r9]
add r8, r9
GO r8
9: RET
END

FN effects_mask
movups xmm0, [rdi]
pxor xmm1, xmm1
pcmpeqb xmm0, xmm1
pmovmskb eax, xmm0
xor eax, 0xffff
RET
END

FN bits_clear
xor eax, eax
1: test esi, esi
jz 2f
bsf r8d, esi
btr esi, r8d
mov byte ptr [rdi + r8], 0
inc eax
jmp 1b
2: RET
END

FN op_rand
mov edi, edx
call dice
inc eax
mov [r12 + SIDE_power], eax
RET
END

FN op_wild
mov edi, 4
call dice
mov [r12 + SIDE_element], eax
RET
END

FN op_static
movzx eax, byte ptr [rbx + PET_static]
mov byte ptr [rbx + PET_static], 0
imul eax, edx
mov [r12 + SIDE_power], eax
test eax, eax
jnz 1f
mov dword ptr [r12 + SIDE_result], 4
1: RET
END

FN op_grow
movzx ecx, byte ptr [rbx + PET_grow]
imul edx, ecx
add [r12 + SIDE_power], edx
cmp ecx, 5
adc byte ptr [rbx + PET_grow], 0
inc ecx
mov [rbx + PET_secs + E_BLOCK], cl
RET
END

FN op_eat
push rdx
mov rdi, rbx
call effects_mask
mov esi, eax
call bits_clear
pop rdx
imul eax, edx
add [r12 + SIDE_power], eax
RET
END

FN op_zap
lea rdi, [rbp + BAD]
call effects_mask
jz 1f
bsf eax, eax
mov byte ptr [rdi + rax], 0
add [r12 + SIDE_power], edx
1: RET
END

FN op_need
mov rdi, rbx
call effects_mask
jz 1f
bsf eax, eax
mov byte ptr [rdi + rax], 0
RET
1: mov dword ptr [r12 + SIDE_result], 4
RET
END

FN op_last
mov eax, [rbx + PET_most]
sub eax, [rbx + PET_life]
imul eax, eax, 100
xor edx, edx
div dword ptr [rbx + PET_most]
add [r12 + SIDE_extra], eax
RET
END

FN op_prec
movzx eax, word ptr [rbp + PET_secs + E_DODGE]
test eax, eax
jz 1f
add [r12 + SIDE_extra], edx
1: RET
END

FN op_vs
mov [r12 + SIDE_versus], edx
RET
END

FN op_clean
push rdx
lea rdi, [rbx + BAD]
call effects_mask
mov esi, eax
call bits_clear
pop rdx
imul eax, edx
mov [r12 + SIDE_power], eax
RET
END

FN op_heal
mov rdi, rbx
mov esi, edx
GO pet_heal
END

FN op_mend
mov rdi, r12
call pet_resting
mov rdi, rax
mov esi, edx
GO pet_heal
END

FN op_back
mov rdi, rbx
mov esi, edx
GO pet_hurt
END

FN op_mind
pxor xmm2, xmm2
.irp part, PET_secs, PET_amts
movups xmm0, [rbp + \part]
movups [rbx + \part], xmm0
movups xmm1, [rbx + \part + BAD]
movups [rbp + \part + BAD], xmm1
movups [rbp + \part], xmm2
movups [rbx + \part + BAD], xmm2
.endr
RET
END

FN op_wish
mov rdi, r12
call pet_resting
cmp dword ptr [rax + PET_life], 0
jne 1f
mov [rax + PET_life], edx
1: RET
END

FN op_throw
mov rdi, r12
call pet_resting
mov esi, [rax + PET_life]
shr esi, 1
jz 1f
sub [rax + PET_life], esi
mov [r12 + SIDE_dealt], esi
push rsi
mov rdi, rbp
call pet_hurt
pop rdx
GO op_splash
1: RET
END

FN op_sky
mov rax, [r12 + SIDE_home]
mov [rax + ARENA_sky], edx
mov [rax + ARENA_sky_left], ecx
RET
END

FN op_drain
mov rdi, rbx
mov esi, [r12 + SIDE_dealt]
GO pet_heal
END

FN op_push
mov rdi, [r12 + SIDE_foe]
mov esi, ecx
GO side_swap
END

FN op_splash
mov rdi, [r12 + SIDE_foe]
call pet_resting
mov rdi, rax
mov esi, edx
cmp dword ptr [rdi + PET_life], 0
je 1f
GO pet_hurt
1: RET
END

FN op_spill
mov edx, [r12 + SIDE_dealt]
cmp dword ptr [rbp + PET_life], 0
jne 1f
GO op_splash
1: RET
END

FN op_cold
mov ecx, 2
1: movzx eax, byte ptr [rbp + rcx + PET_cool]
test eax, eax
jz 2f
add al, dl
jc 2f
mov [rbp + rcx + PET_cool], al
2: dec ecx
jns 1b
RET
END

FN op_spirit
movups xmm3, [rbp + PET_secs]
movups xmm4, [rbp + PET_secs + BAD]
sub rsp, 32
movups [rsp], xmm3
movups [rsp + 16], xmm4
call op_push
movups xmm3, [rsp]
movups xmm4, [rsp + 16]
lea rsp, [rsp + 32]
jc 1f
mov rdi, [r12 + SIDE_foe]
call pet_active
movups [rax + PET_secs], xmm3
movups [rax + PET_secs + BAD], xmm4
movups xmm3, [rbp + PET_amts]
movups xmm4, [rbp + PET_amts + BAD]
movups [rax + PET_amts], xmm3
movups [rax + PET_amts + BAD], xmm4
1: RET
END

FN vector_down
pxor xmm3, xmm3
movdqa xmm2, xmm0
psubusb xmm0, xmm1
pcmpeqb xmm2, xmm3
pcmpeqb xmm3, xmm0
pmovmskb eax, xmm2
pmovmskb ecx, xmm3
cmp eax, ecx
je 1f
mov dword ptr [rbx + ARENA_dirty], 1
1: RET
END

FN pet_second
mov ecx, 0x010101
cmp byte ptr [rbp + PET_secs + E_HASTE], 0
je 1f
add ecx, ecx
1: cmp byte ptr [rbp + PET_secs + E_SLOW], 0
je 2f
test byte ptr [rbx + ARENA_time], 1
jz 2f
xor ecx, ecx
2: movd xmm0, dword ptr [rbp + PET_cool]
movd xmm1, ecx
call vector_down
movd dword ptr [rbp + PET_cool], xmm0
mov rdi, rbp
cmp byte ptr [rbp + PET_secs + E_SPORE], 1
jne 3f
movzx esi, byte ptr [rbp + PET_amts + E_SPORE]
call pet_hurt
3: cmp byte ptr [rbp + PET_secs + E_DOOM], 1
jne 3f
mov esi, [rbp + PET_life]
call pet_hurt
3: cmp byte ptr [rbp + PET_secs + E_BURN], 0
je 3f
movzx esi, byte ptr [rbp + PET_amts + E_BURN]
call pet_hurt
3: cmp byte ptr [rbp + PET_secs + E_TOAST], 0
je 3f
mov eax, [rbx + ARENA_time]
xor edx, edx
mov ecx, 3
div ecx
test edx, edx
jnz 3f
movzx esi, byte ptr [rbp + PET_amts + E_TOAST]
call pet_hurt
3: cmp byte ptr [rbp + PET_secs + E_REGEN], 0
je 3f
movzx esi, byte ptr [rbp + PET_amts + E_REGEN]
call pet_heal
3: cmp dword ptr [rbx + ARENA_sky_left], 0
je 6f
mov eax, [rbx + ARENA_sky]
cmp eax, SKY_FIRE
jne 4f
test byte ptr [rbx + ARENA_time], 1
jnz 6f
mov esi, 8
call pet_hurt
jmp 6f
4: cmp dword ptr [rbx + ARENA_fifth], 0
jne 6f
cmp eax, SKY_TOXIC
jne 5f
mov esi, 4
call pet_hurt
jmp 6f
5: cmp eax, SKY_MIST
jne 6f
mov esi, 6
call pet_heal
6: pcmpeqb xmm4, xmm4
pxor xmm1, xmm1
psubb xmm1, xmm4
movups xmm0, [rbp + PET_secs]
call vector_down
movups [rbp + PET_secs], xmm0
movups xmm0, [rbp + PET_secs + BAD]
call vector_down
movups [rbp + PET_secs + BAD], xmm0
cmp byte ptr [rbp + PET_duck], 1
cmc
sbb byte ptr [rbp + PET_duck], 0
cmp dword ptr [rbx + ARENA_fifth], 0
jne 9f
mov rdi, r12
call pet_active
cmp rax, rbp
je 9f
mov rdi, rbp
bt dword ptr [rbp + PET_traits], T_GIFT
jnc 7f
mov esi, 7
call pet_heal
7: bt dword ptr [rbp + PET_traits], T_FOUL
jnc 9f
mov rdi, [r12 + SIDE_foe]
call pet_active
mov rdi, rax
mov esi, 5
GO pet_hurt
9: RET
END

FN arena_second, rbp, r12, r13
inc dword ptr [rbx + ARENA_time]
mov eax, [rbx + ARENA_fifth]
inc eax
cmp eax, 5
sbb ecx, ecx
and eax, ecx
mov [rbx + ARENA_fifth], eax
xor r13d, r13d
1: mov eax, r13d
shr eax, 1
imul eax, eax, SIDE_SIZE
lea r12, [rbx + rax]
mov eax, r13d
and eax, 1
imul eax, eax, PET_SIZE
lea rbp, [r12 + rax]
cmp dword ptr [rbp + PET_life], 0
je 2f
call pet_second
2: inc r13d
cmp r13d, 4
jb 1b
.irp n, SIDE_swap, SIDE_SIZE + SIDE_swap, ARENA_sky_left
lea rdi, [rbx + \n]
call count_down
.endr
RET
END

FN count_down
sub dword ptr [rdi], 1
adc dword ptr [rdi], 0
RET
END

FN arena_think, rbp
lea rdi, [rbx + SIDE_SIZE]
cmp qword ptr [rdi + SIDE_who], 0
jne 9f
dec dword ptr [rdi + SIDE_think]
jg 9f
mov edi, 2
call dice
add eax, 2
mov [rbx + SIDE_SIZE + SIDE_think], eax
mov edi, 5
call dice
test eax, eax
jz 3f
mov edi, 3
call dice
lea ebp, [rax + 3]
1: mov eax, ebp
xor edx, edx
mov ecx, 3
div ecx
mov esi, edx
lea rdi, [rbx + SIDE_SIZE]
call cast
jnc 9f
inc ebp
cmp ebp, 8
jb 1b
3: lea rdi, [rbx + SIDE_SIZE]
GO swap_try
9: RET
END

FN arena_settle, rbp, r12, r13
xor r13d, r13d
mov r12d, 1
mov rbp, rbx
1: mov rdi, rbp
call pet_active
cmp dword ptr [rax + PET_life], 0
jne 3f
mov rdx, rax
call pet_resting
cmp dword ptr [rax + PET_life], 0
jne 2f
btr dword ptr [rdx + PET_traits], T_DAWN
jnc 4f
mov dword ptr [rax + PET_life], LIFE * 3 / 10
2: mov esi, SWAP_WAIT
call side_swap
jmp 1b
4: or r13d, r12d
3: add rbp, SIDE_SIZE
add r12d, r12d
cmp r12d, 4
jb 1b
test r13d, r13d
jz 5f
mov esi, r13d
call arena_end
stc
5: RET
END

FN arena_end, rbp, r12, r13, r15
mov r13d, esi
xor r12d, r12d
xor eax, eax
xchg rax, [rbx + ARENA_place]
mov rbp, rbx
1: mov r15, [rbp + SIDE_who]
test r15, r15
jz 5f
and qword ptr [r15 + PLAYER_side], 0
AT rax, arena_draw_text
cmp r13d, 3
je 2f
AT rax, arena_lost_text
bt r13d, r12d
jc 2f
AT rax, arena_won_text
2: push rax
call page_begin
pop rax
SHOW dlg_arena_over, str rax
call page_send
bt r13d, r12d
jc 5f
TELL_WORLD arena_won, str [r15+PLAYER_name]
mov eax, [rbx + ARENA_tile]
test eax, eax
jz 5f
call trainer_beaten
5: add rbp, SIDE_SIZE
inc r12d
cmp r12d, 2
jb 1b
RET
END

FN trainer_beaten, rbx, rbp
mov ebx, eax
lea rbp, [r14 + rbx * 8 + PLACE_tiles]
cmp word ptr [rbp], TRAINER
jne 1f
mov eax, ebx
call trainer_name
TELL trainer_gives, str rax
FEAT F_TRAINER
call dip_gems
mov edi, MEDAL
mov esi, 1
call bag_give
mov edi, TRAINER_XP
call xp_give
call tile_gone
GO keep_now
1: RET
END

FN arena_tick, rbx, rbp
AT rbx, arenas
mov ebp, ARENAS
1: mov r14, [rbx + ARENA_place]
test r14, r14
jz 4f
call arena_second
call arena_settle
jc 4f
call arena_think
call arena_settle
jc 4f
cmp dword ptr [rbx + ARENA_time], ARENA_LONG
jb 3f
mov eax, [rbx + PET_life]
add eax, [rbx + PET_SIZE + PET_life]
mov ecx, [rbx + SIDE_SIZE + PET_life]
add ecx, [rbx + SIDE_SIZE + PET_SIZE + PET_life]
mov esi, 3
cmp eax, ecx
je 2f
sbb esi, esi
add esi, 2
2: call arena_end
jmp 4f
3: call arena_show
4: add rbx, ARENA_SIZE
dec ebp
jnz 1b
RET
END

FN arena_show, r15
xor eax, eax
xchg eax, [rbx + ARENA_dirty]
test eax, eax
jz 2f
mov r15, [rbx + SIDE_who]
mov rdi, rbx
call arena_side
mov r15, [rbx + SIDE_SIZE + SIDE_who]
test r15, r15
jz 2f
lea rdi, [rbx + SIDE_SIZE]
call arena_side
2: RET
END

FN arena_open, rbx, rbp, r12, r13
mov rbp, rdi
mov r12, rsi
mov r13d, edx
AT rbx, arenas
mov ecx, ARENAS
1: cmp qword ptr [rbx + ARENA_place], 0
je 2f
add rbx, ARENA_SIZE
dec ecx
jnz 1b
stc
RET
2: mov rdi, rbx
xor eax, eax
mov ecx, ARENA_SIZE / 4
rep stosd
mov [rbx + ARENA_place], r14
mov [rbx + ARENA_tile], r13d
mov dword ptr [rbx + ARENA_dirty], 1
lea rax, [rbx + SIDE_SIZE]
mov [rbx + SIDE_foe], rax
mov [rax + SIDE_foe], rbx
mov [rbx + SIDE_home], rbx
mov [rax + SIDE_home], rbx
mov dword ptr [rax + SIDE_think], 3
mov rdi, rbx
mov rsi, rbp
call side_fill
lea rdi, [rbx + SIDE_SIZE]
mov rsi, r12
test rsi, rsi
jz 3f
call side_fill
jmp 6f
3: xor ebp, ebp
sub rsp, 8
4: xor r12d, r12d
mov [rsp], r12
5: mov edi, PETS
call dice
imul eax, eax, PETROW_SIZE
AT rcx, pets
mov ax, [rcx + rax]
mov [rsp + r12 * 2], ax
inc r12d
cmp r12d, 3
jb 5b
imul eax, ebp, PET_SIZE
lea rdi, [rbx + rax + SIDE_SIZE]
mov rsi, rsp
call pet_build
inc ebp
cmp ebp, 2
jb 4b
add rsp, 8
6: call arena_show
clc
RET
END

FN side_fill, rbx, rbp
mov rbx, rdi
mov [rbx + SIDE_who], rsi
mov [rsi + PLAYER_side], rbx
mov rbp, [rsi + PLAYER_account]
lea rsi, [rbp + STAT_pets]
call pet_build
lea rdi, [rbx + PET_SIZE]
lea rsi, [rbp + STAT_pets + 8]
GO pet_build
END

FN on_arena, rbx, rbp
mov rbp, [r15 + PLAYER_side]
test rbp, rbp
jz 9f
mov rbx, [rbp + SIDE_home]
KEY button
jc 9f
movzx ecx, byte ptr [rax]
movzx esi, byte ptr [rax + 1]
mov rdi, rbp
cmp ecx, 'k'
jne 1f
sub esi, '0'
call cast
jmp 3f
1: cmp ecx, 's'
jne 2f
call swap_try
3: jc 4f
call arena_settle
jc 9f
call arena_show
RET
4: mov rdi, rbp
GO arena_side
2: cmp ecx, 'q'
jne 9f
call arena_quit
9: RET
END

FN arena_quit, rbx
mov rbx, [r15 + PLAYER_side]
test rbx, rbx
jz 1f
and qword ptr [r15 + PLAYER_side], 0
and qword ptr [rbx + SIDE_who], 0
mov rax, rbx
mov rbx, [rbx + SIDE_home]
xor esi, esi
cmp rax, rbx
setne sil
inc esi
call arena_end
1: RET
END
