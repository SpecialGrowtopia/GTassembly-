#include "core.inc"
#include "feats.inc"
#include "tables/table.inc"

.equ GIFT_ROOM, 4
.equ LEVEL_PARTICLE, 46

CONST
#include "tables/levels.inc"
.balign 8
half_tile: .float 16, 16

FN level_need
imul eax, eax
add eax, LEVEL_XP_PLUS
imul eax, eax, LEVEL_XP_SCALE
RET
END

FN xp_give, rbx, rbp
push rdi
xor edi, edi
call boon_roll
pop rdi
mov ecx, 0
adc cl, 0
shl edi, cl
push rdi
call sub_luck
pop rdi
mov ecx, 0
adc cl, 0
shl edi, cl
push rdi
FEAT F_XP, edi
pop rdi
mov rbx, [r15 + PLAYER_account]
add [rbx + ACCOUNT_xp], edi
EARN XP, rbx, rdi
TOUCH rbx
xor ebp, ebp
1: movzx eax, word ptr [rbx + ACCOUNT_level]
call level_need
mov ecx, [rbx + ACCOUNT_xp]
cmp word ptr [rbx + ACCOUNT_level], LEVEL_MAX
jae 2f
sub ecx, eax
jb 3f
mov [rbx + ACCOUNT_xp], ecx
inc word ptr [rbx + ACCOUNT_level]
inc ebp
call level_show
movzx edi, word ptr [rbx + ACCOUNT_level]
call mentor_step
jmp 1b
2: cmp ecx, eax
jbe 3f
mov [rbx + ACCOUNT_xp], eax
3: test ebp, ebp
jz 4f
movzx edi, word ptr [rbx + ACCOUNT_level]
call buzz_rise
GO rewards_give
4: RET
END

FN level_show, rbx
mov rcx, [r15 + PLAYER_account]
movzx ebx, word ptr [rcx + ACCOUNT_level]
cmp ebx, LEVEL_MAX
jne 1f
test r14, r14
jz 1f
call country_send
1: SAY me, level_up, big rbx
LINE level_up, str [r15+PLAYER_name], num rbx
test r14, r14
jnz 2f
SAY me, console, at line_text, big 0
RET
2: movq xmm0, [r15 + PLAYER_place_x]
movq xmm1, [rip + half_tile]
addps xmm0, xmm1
movq rax, xmm0
SAY seen, particle, big LEVEL_PARTICLE, big rax, big 0, big 0
mov ecx, [r15 + PLAYER_netid]
SAY seen, bubble, big rcx, at line_text, big 0
SAY seen, console, at line_text, big 0
RET
END

FN rewards_give, rbx, rbp, r12
mov rbx, [r15 + PLAYER_account]
test r14, r14
jz 9f
1: movzx ebp, word ptr [rbx + ACCOUNT_profile + PROFILE_rewarded]
cmp bp, [rbx + ACCOUNT_level]
jae 9f
mov edi, GIFT_ROOM
call drops_room
jc 9f
inc ebp
mov [rbx + ACCOUNT_profile + PROFILE_rewarded], bp
TOUCH rbx
AT rcx, level_gems + level_gems_rows * 4
2: sub rcx, 4
cmp bp, [rcx]
jb 2b
movzx esi, word ptr [rcx + 2]
EARN GEMS, rbx, rsi
mov edi, GEM_ITEM
call bag_change
AT r12, level_gifts
3: cmp [r12], bp
jne 4f
movzx edi, word ptr [r12 + 2]
movzx esi, word ptr [r12 + 4]
call bag_give
4: add r12, 6
AT rax, level_gifts + level_gifts_rows * 6
cmp r12, rax
jb 3b
jmp 1b
9: RET
END
