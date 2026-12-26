#include "core.inc"
#include "tables/table.inc"

.equ WAR, 36
.equ RULE_WAR, 6
.equ SMALL, 4844
.equ LARGE, 4848
.equ LAUNCHER, 4840
.equ TARGET, 9234
.equ STATION, 4858
.equ RACK, 4882
.equ BOARD, 4856
.equ GLOVE, 7532
.equ COCOA, 10490
.equ ROUND, 28800
.equ DRY_TIME, 30
.equ REFILL, 30
.equ BOUNTY, 20
.equ TARGETS, 25
.equ TARGET_EVERY, 180
.equ TARGET_LASTS, 30
.equ LEAST, 20
.equ GOOD, 500
.equ GREAT, 1500
.equ MVP, 5000
.equ PLANK, 102
.equ GROUND, 54
.equ WIDE, 100
.equ KEEP, 0xFFFF
.equ SCORES, PLACE_stamps

CONST
war_names: .asciz "Punch\0\0"
.asciz "Grow\0\0\0"
.asciz "Build\0\0"
war_times: .byte 1, 2, 5, 7, 7, 9
.balign 2
war_decor: .short 20, RACK, 35, STATION, 50, RACK, 65, STATION, 80, RACK, 0

ROOM war_points, 12, 4

FN war_make, rbx, rbp, r12, r14
call bare_make
xor ecx, ecx
mov edx, GROUND - 1
mov r8d, WIDE
mov r9d, 1
mov esi, 442
mov edi, KEEP
call box
call start_make
mov ecx, 12
mov edx, GROUND - 2
mov esi, BOARD
call dot
mov ebx, GROUND - 1
1: AT r12, war_decor
2: movzx ecx, word ptr [r12]
test ecx, ecx
jz 3f
movzx esi, word ptr [r12 + 2]
lea edx, [rbx - 1]
call dot
add r12, 4
jmp 2b
3: sub ebx, 3
cmp ebx, GROUND - 25
jb 4f
mov ecx, ebx
and ecx, 1
lea ecx, [rcx * 8 + 10]
mov edx, ebx
mov r8d, 80
mov r9d, 1
mov esi, PLANK
mov edi, KEEP
call box
jmp 1b
4: RET
END

FN war_open
cmp dword ptr [r14 + LIVE_rule], RULE_WAR
jne 9f
cmp dword ptr [rip + holiday], WAR
jne 1f
call season_year
cmp [r14 + SCORES + 12], eax
je 1f
mov [r14 + SCORES + 12], eax
xor eax, eax
mov [r14 + SCORES], rax
mov [r14 + SCORES + 8], eax
TOUCH r14
1: mov rax, [r14 + SCORES]
mov [rip + war_points], rax
mov eax, [r14 + SCORES + 8]
mov [rip + war_points + 8], eax
9: RET
END

FN war_team
call season_year
mov rcx, [r15 + PLAYER_account]
add eax, [rcx + ACCOUNT_id]
xor edx, edx
mov ecx, 3
div ecx
mov eax, edx
RET
END

FN war_power
mov eax, [rip + now_s]
xor edx, edx
mov ecx, ROUND
div ecx
xor edx, edx
mov ecx, 3
div ecx
mov eax, edx
RET
END

FN war_worth, rbx, rbp
xor eax, eax
cmp dword ptr [r14 + LIVE_rule], RULE_WAR
jne 9f
cmp dword ptr [rip + holiday], WAR
jne 9f
mov ebx, 2
cmp r12d, SMALL
je 1f
lea ebx, [rbx + 5]
cmp r12d, LARGE
jne 1f
lea ebx, [rbx + 5]
1: call war_power
mov ebp, eax
call war_team
cmp eax, ebp
sete al
movzx ebp, al
mov edi, GLOVE
call wearing
jc 2f
add ebp, 2
2: cmp ebp, 3
jne 3f
mov edi, COCOA
call buff_has
jc 3f
add ebp, 2
3: AT rcx, war_times
movzx eax, byte ptr [rcx + rbp]
imul eax, ebx
9: RET
END

FN war_add, rbx, rbp
mov ebx, edi
call war_team
mov ebp, eax
add [r14 + rbp * 4 + SCORES], ebx
mov eax, [r14 + rbp * 4 + SCORES]
AT rcx, war_points
mov [rcx + rbp * 4], eax
TOUCH r14
call season_year
mov rcx, [r15 + PLAYER_account]
cmp [rcx + STAT_war_year], eax
je 1f
mov [rcx + STAT_war_year], eax
and dword ptr [rcx + STAT_war], 0
1: add [rcx + STAT_war], ebx
TOUCH rcx
AT rcx, war_names
lea rcx, [rcx + rbp * 8]
BUBBLE war_scored, num rbx, str rcx
RET
END

FN war_far
cmp r12d, SMALL
jb 1f
cmp r12d, LARGE + 1
cmc
jc 1f
call hand_item
cmp eax, LAUNCHER
jne 1f
call stand_tile
mov edi, ebx
mov esi, 8
GO tile_near
1: stc
RET
END

FN use_splash, rbp, r13
test dword ptr [r14 + LIVE_jams], JAM_BALLOON
jz 1f
BUBBLE war_jammed
stc
RET
1: call war_worth
mov ebp, eax
test eax, eax
jz 2f
cmp dword ptr [r15 + PLAYER_wet], 0
je 2f
BUBBLE war_wet
stc
RET
2: cmp word ptr [r14 + rbx * 8 + PLACE_tiles], TARGET
jne 3f
mov word ptr [r14 + rbx * 8 + PLACE_tiles], 0
jmp 7f
3: mov edi, ebx
call other_at
jnc 4f
BUBBLE buff_nobody
stc
RET
4: mov r13, rax
test ebp, ebp
jz 6f
mov eax, [rip + now_s]
cmp eax, [r13 + PLAYER_dry]
jae 5f
BUBBLE war_soaked
stc
RET
5: call war_team
push r15
push rax
mov r15, r13
call war_team
pop rcx
pop r15
cmp eax, ecx
jne 6f
BUBBLE war_friend
stc
RET
6: push r15
push rbp
mov r15, r13
call war_splash
pop rbp
pop r15
jc 8f
add ebp, eax
7: test ebp, ebp
jz 8f
inc dword ptr [r15 + PLAYER_streak]
mov edi, ebp
call war_add
8: clc
RET
END

FN war_splash
cmp dword ptr [r15 + PLAYER_shield], 0
je 1f
and dword ptr [r15 + PLAYER_shield], 0
BUBBLE war_popped
stc
RET
1: xor eax, eax
cmp dword ptr [r14 + LIVE_rule], RULE_WAR
jne 2f
mov dword ptr [r15 + PLAYER_wet], 1
mov eax, [rip + now_s]
add eax, DRY_TIME
mov [r15 + PLAYER_dry], eax
xor eax, eax
xchg eax, [r15 + PLAYER_streak]
cmp eax, BOUNTY
sbb ecx, ecx
not ecx
and eax, ecx
2: push rax
push rax
BUBBLE war_splashed
pop rax
pop rax
clc
RET
END

FN war_tread
cmp word ptr [r14 + rdi * 8 + PLACE_tiles], RACK
jne 1f
cmp dword ptr [r15 + PLAYER_wet], 0
je 1f
and dword ptr [r15 + PLAYER_wet], 0
BUBBLE war_towel
1: RET
END

FN station_hit
cmp dword ptr [r14 + LIVE_rule], RULE_WAR
stc
jne 9f
cmp dword ptr [rip + holiday], WAR
jne 1f
mov eax, [rip + now_s]
cmp eax, [r15 + PLAYER_refill]
jb 1f
add eax, REFILL
mov [r15 + PLAYER_refill], eax
mov edi, SMALL
call trek_give
jmp 8f
1: BUBBLE war_empty
8: clc
9: RET
END

FN use_repellent
cmp dword ptr [r14 + LIVE_rule], RULE_WAR
jne 1f
cmp dword ptr [rip + holiday], WAR
jne 1f
mov dword ptr [r15 + PLAYER_shield], 1
BUBBLE war_shield
clc
RET
1: BUBBLE war_only
stc
RET
END

FN war_tick
AT rdi, war_world
GO worlds_each
END

FN war_world, rbx
cmp dword ptr [r14 + LIVE_rule], RULE_WAR
jne 9f
cmp dword ptr [rip + holiday], WAR
jne 9f
mov eax, [rip + now_s]
cmp eax, [r14 + LIVE_mood]
jae 1f
add eax, TARGET_EVERY - TARGET_LASTS
cmp eax, [r14 + LIVE_mood]
jb 9f
GO targets_clear
1: add eax, TARGET_EVERY
mov [r14 + LIVE_mood], eax
mov ebx, TARGETS
2: mov edi, WIDE * (GROUND - 1)
call dice
cmp dword ptr [r14 + rax * 8 + PLACE_tiles], 0
jne 3f
mov word ptr [r14 + rax * 8 + PLACE_tiles], TARGET
mov edi, eax
call tile_send
3: dec ebx
jnz 2b
9: RET
END

FN targets_clear, rbx
xor ebx, ebx
1: cmp word ptr [r14 + rbx * 8 + PLACE_tiles], TARGET
jne 2f
mov word ptr [r14 + rbx * 8 + PLACE_tiles], 0
mov edi, ebx
call tile_send
2: inc ebx
cmp ebx, [r14 + PLACE_count]
jb 1b
RET
END

FN war_page, rbx, rbp, r12
call war_team
AT rcx, war_names
lea rbx, [rcx + rax * 8]
call war_power
AT rcx, war_names
lea rbp, [rcx + rax * 8]
mov rax, [r15 + PLAYER_account]
mov r12d, [rax + STAT_war]
AT rdx, war_points
SHOW dlg_war, num [rdx], num [rdx + 4], num [rdx + 8], str rbx, num r12, str rbp
call war_prize
jc 1f
SHOW dlg_war_claim
1: SHOW dlg_war_end
RET
END

FN war_prize
cmp dword ptr [rip + holiday], WAR
je 8f
call season_year
mov rcx, [r15 + PLAYER_account]
cmp [rcx + STAT_war_year], eax
jne 8f
mov rax, [rip + war_points]
or eax, [rip + war_points + 4]
or eax, [rip + war_points + 8]
jz 8f
cmp dword ptr [rcx + STAT_war], LEAST
RET
8: stc
RET
END

FN on_war, rbx, rbp
cmp word ptr [r14 + rdi * 8 + PLACE_tiles], BOARD
jne 9f
KEY button
jc 9f
call war_prize
jc 9f
xor ebp, ebp
mov rax, [r15 + PLAYER_account]
xchg ebp, [rax + STAT_war]
TOUCH rax
call war_team
mov ebx, eax
AT rcx, war_points
mov edx, [rcx + rbx * 4]
xor eax, eax
cmp edx, [rcx]
adc eax, 0
cmp edx, [rcx + 4]
adc eax, 0
cmp edx, [rcx + 8]
adc eax, 0
imul ecx, ebx, 6
lea edi, [rcx + rax * 2 + 7534]
mov esi, 1
call prize_give
cmp ebp, GOOD
jb 9f
mov edi, 10428
mov esi, 1
call prize_give
cmp ebp, GREAT
jb 9f
mov edi, 10392
mov esi, 1
call prize_give
cmp ebp, MVP
jb 9f
lea edi, [rbx * 2 + 7552]
mov esi, 1
call prize_give
mov edi, BOARD
mov esi, 1
call prize_give
9: RET
END
