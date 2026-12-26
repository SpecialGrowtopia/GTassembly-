#include "core.inc"
#include "feats.inc"

.equ BASKET, 8908
.equ BASKET_TORN, 8940
.equ BASKET_IN, 200
.equ SPATULA, 9076
.equ TILE_FLIP, 0x20
.equ VIRUS, 782
.equ AURA_NEAR, 96
.equ CHARM, 6120
.equ GUARD_HOLDS, 5
.equ GUARD_RESTS, 300

.macro PERK item, feat, xp
.short \item, \feat, \xp
.endm

CONST
.balign 2
perks:
PERK 7750, F_GHOST, 200
PERK 7752, F_COOK, 200
PERK 7754, F_SURGERY, 300
PERK 7758, F_FOSSIL, 50
PERK 7760, F_STAR, 200
PERK 8046, F_PROVIDER, 2
perks_end:
fuels: .short 1746, 1960, 2758, 8518, 0
dips: .short 6046, 100, 6048, 150, 6050, 100
dips_end:

FN perk_give, rbp
AT rbp, perks
1: cmp [rbp + 2], bx
jne 2f
movzx edi, word ptr [rbp]
call wearing
jc 2f
movzx edi, word ptr [rbp + 4]
call xp_give
2: add rbp, 6
AT rax, perks_end
cmp rbp, rax
jb 1b
RET
END

FN dip_gems, rbp
AT rbp, dips
1: movzx edi, word ptr [rbp]
call buff_has
jc 2f
movzx esi, word ptr [rbp + 2]
mov edi, GEM_ITEM
call bag_change
2: add rbp, 4
AT rax, dips_end
cmp rbp, rax
jb 1b
RET
END

FN fuel_burn, rbp
AT rbp, fuels
1: movzx edi, word ptr [rbp]
cmp edi, 1
jb 2f
or esi, -1
call bag_change
lea rbp, [rbp + 2]
jc 1b
2: RET
END

FN flip_hit
call hand_item
cmp eax, SPATULA
jne 9f
mov edi, ebx
xor esi, esi
call tile_can
jc 9f
xor word ptr [rbp + TILE_flags], TILE_FLIP
mov edi, ebx
call tile_saved
9: RET
END

FN tea_loot, rbx, rbp, r12
mov ebx, edi
mov ebp, esi
mov r12d, edx
mov edi, BASKET
call wearing
jc 1f
mov edi, ebx
mov esi, ebp
call bag_change
jc 1f
mov edi, BASKET_IN
call dice
test eax, eax
jnz 9f
mov edi, BASKET
or esi, -1
call bag_change
mov edi, BASKET_TORN
mov esi, 1
GO bag_give
1: mov edi, ebx
mov esi, ebp
mov edx, r12d
GO drop_loot
9: RET
END

FN clock_hit
AT rsi, clock_says
call date_line
mov rsi, rax
BUBBLE
xor eax, eax
RET
END

FN warm_hit
sub rsp, 24
mov rdi, rsp
call local_time
movzx ecx, word ptr [rsp + 2]
add rsp, 24
AT rsi, warm_1
cmp ecx, 12
je 1f
cmp ecx, 3
jb 1f
AT rsi, warm_2
cmp ecx, 6
jb 1f
cmp ecx, 8
ja 1f
AT rsi, warm_3
1: BUBBLE
xor eax, eax
RET
END

FN laser_hit
xor word ptr [rbp + TILE_flags], TILE_ON
mov edi, ebx
call tile_saved
xor eax, eax
RET
END

FN virus_page, rbp
xor ebp, ebp
EACH qword ptr [rip + online]
mov edi, VIRUS
call buff_has
cmc
adc ebp, 0
ENDEACH
SHOW dlg_virus, num rbp
RET
END

FN aura_tick
EACH qword ptr [rip + online]
test r14, r14
jz 9f
mov edi, 7102
call wearing
jnc 1f
mov edi, 8516
call wearing
jc 9f
1: mov rdi, r15
call aura_near
9:
ENDEACH
RET
END

FN aura_near, rbx, rbp, r12
mov rbx, rdi
cvttss2si ebp, [rbx + PLAYER_place_x]
cvttss2si r12d, [rbx + PLAYER_place_x + 4]
EACH qword ptr [r14 + LIVE_present]
cmp r15, rbx
je 8f
cvttss2si eax, [r15 + PLAYER_place_x]
cvttss2si ecx, [r15 + PLAYER_place_x + 4]
sub eax, ebp
sub ecx, r12d
add eax, AURA_NEAR
add ecx, AURA_NEAR
cmp eax, AURA_NEAR * 2
ja 8f
cmp ecx, AURA_NEAR * 2
ja 8f
AT rax, aura_omg
mov ecx, [r15 + PLAYER_netid]
SAY seen, gesture, big rcx, str rax
8:
ENDEACH
RET
END

FN guard_check, rbx
mov rbx, rax
cmp rbx, r15
je 2f
push r15
push r15
mov r15, rbx
mov edi, CHARM
call wearing
pop r15
pop r15
jc 2f
mov eax, [rip + now_s]
mov ecx, eax
sub ecx, [rbx + PLAYER_guard_at]
cmp ecx, GUARD_HOLDS
jb 1f
cmp ecx, GUARD_RESTS
jb 2f
mov [rbx + PLAYER_guard_at], eax
1: BUBBLE guard_holds
stc
RET
2: mov rax, rbx
clc
RET
END
