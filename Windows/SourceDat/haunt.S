#include "core.inc"
#include "feats.inc"
#include "tables/table.inc"
#include "ghost.inc"

.equ GHOST, 1
.equ JAR, 2
.equ ELDER, 4
.equ SHARK, 6
.equ FROSTY, 7
.equ TRAP, 10
.equ BOSS, 11
.equ LAUGH, 800
.equ MIND, 12
.equ CATCHABLE, 1 << GHOST | 1 << ELDER | 1 << SHARK | 1 << FROSTY | 1 << MIND
.equ PULLABLE, CATCHABLE | 1 << BOSS
.equ RUNNERS, 1 << 9 | 1 << 14
.equ SHOTS, 1 << 8 | 1 << 15

.equ GHOST_MOST, 25
.equ ROAM_X, 6
.equ ROAM_Y, 4
.equ JAR_WAKES, 2000
.equ JAR_ENDS, 7000
.equ LEAVES, 1000
.equ HIT_AGAIN, 7000
.equ MIND_WAIT, 30000
.equ BEAM_LASTS, 400
.equ HAUNT_DAYS, 7
.equ NODE_LASTS, 300
.equ BOSS_LIFE, 60000
.equ BOSS_HURT, 100
.equ CORE_LASTS, 2000
.equ FULL_JARS, 20
.equ GESTURE_LASTS, 5000
.equ BOARD_REACH, 3
.equ BOARD_RARITY, 80
.equ GESTURES, 11
.equ CLEAN_PRICE, 15

.equ GUN, 3716
.equ PACK, 3714
.equ GLOVE, 6086
.equ RUBBER, 3718
.equ GLORY, 8496
.equ FOIL, 6092
.equ PROTECTOR, 6374
.equ SLIME, 3728
.equ CHILL, 1368
.equ GHOST_JAR, 3720
.equ GHOST_IN, 3722
.equ MIND_IN, 6080
.equ MOONCAKE, 3870
.equ TART, 7056
.equ STORAGE, 3724
.equ NODE, 6084
.equ GOO, 6078
.equ CORE, 6090
.equ JUICER, 6096
.equ COMMANDER, 9098
.equ SPIRIT_BOARD, 6062
.equ GUIDE, 6064
.equ IS_BOARD, 0x76
.equ HALLOWEEN, 8
.equ SPIRIT_PULLS, 28960
.equ GOO_PULL, 28980
.equ SPIRITS_IN, 20
.equ SPIRITS_BLOW, 22
.equ WRECK, 3726

.macro RIDDLE name, text
.ascii "\name"
LINK \text
.endm

CONST
.balign 16
chest: .float 10, 15, 0, 0
middle: .float 16, 16, 0, 0
beam_far: .float 160, 160, 0, 0
beam_near: .float 40, 40, 0, 0
beam_flat: .float 12, 12, 12, 12
no_sign: .long 0x7FFFFFFF, 0x7FFFFFFF, 0x7FFFFFFF, 0x7FFFFFFF
tick_part: .float 0.2
one: .float 1
pull_far: .float 224
pull_wide: .float 784
pull_speed: .float 90
ghost_speeds: .byte 0, 50, 0, 0, 50, 0, 70, 50, 0, 150, 0, 35, 110, 0, 120
ghost_gives: .short 0, GHOST_IN, 0, 0, MOONCAKE, 0, GHOST_IN, GHOST_IN, 0, 0, 0, 0, MIND_IN
spirit_bands: .byte 23, 26, 28, 34, 38, 41, 44, 45, 48, 49, 51, 53, 54, 255
.balign 4
riddles:
RIDDLE "/no\0", riddle_no
RIDDLE "/che", riddle_cheer
RIDDLE "/wav", riddle_wave
RIDDLE "/rol", riddle_rolleyes
RIDDLE "/idk", riddle_idk
RIDDLE "/dan", riddle_dance
RIDDLE "/fol", riddle_fold
RIDDLE "/fur", riddle_furious
RIDDLE "/yes", riddle_yes
RIDDLE "/lov", riddle_love
RIDDLE "/fp\0", riddle_fp

ROOM board_letter, 4

FN ghost_packet, rbx, rbp
mov rbx, rdi
mov ebp, esi
mov eax, 34
call out_begin
mov al, [rbx + GHOST_type]
mov [rdi + HEAD_extra], al
lea rax, [r14 + LIVE_ghosts]
neg rax
add rax, rbx
shr eax, 5
mov [rdi + HEAD_less], al
mov [rdi + HEAD_more], bpl
movdqu xmm0, [rbx + GHOST_x]
movdqu [rdi + HEAD_x], xmm0
mov eax, [rbx + GHOST_speed]
mov [rdi + HEAD_other], eax
cmp byte ptr [rbx + GHOST_type], MONSTER
jne 1f
GO foe_look
1: RET
END

FN ghost_tell
call ghost_packet
GO post_world
END

FN ghost_leave
mov byte ptr [rdi + GHOST_leaves], 1
mov eax, [rip + now_ms]
add eax, LEAVES
mov [rdi + GHOST_at], eax
GO ghost_tell
END

FN ghost_end, rbx
mov rbx, rdi
mov esi, NPC_DELETE
call ghost_tell
mov word ptr [rbx + GHOST_type], 0
dec dword ptr [r14 + LIVE_haunts]
RET
END

FN ghost_new, rbx
call ghost_make
jc 9f
mov rbx, rax
mov rdi, rax
mov esi, NPC_ADD
call ghost_tell
mov rax, rbx
clc
9: RET
END

FN ghost_make, rbx, rbp
mov ebx, edi
mov ebp, esi
lea rdx, [r14 + LIVE_ghosts]
mov ecx, GHOSTS
xor r8d, r8d
xor r9d, r9d
1: movzx eax, byte ptr [rdx + GHOST_type]
test eax, eax
cmovz r8, rdx
mov esi, PULLABLE
bt esi, eax
adc r9d, 0
add rdx, GHOST_SIZE
dec ecx
jnz 1b
test r8, r8
jz 8f
mov esi, CATCHABLE
bt esi, ebx
jnc 2f
cmp r9d, GHOST_MOST
jae 8f
2: inc dword ptr [r14 + LIVE_haunts]
mov [r8 + GHOST_type], bx
mov eax, [r15 + PLAYER_index]
mov [r8 + GHOST_owner], ax
mov eax, [r15 + PLAYER_netid]
mov [r8 + GHOST_by], eax
mov eax, [rip + now_ms]
mov [r8 + GHOST_at], eax
and dword ptr [r8 + GHOST_speed], 0
mov eax, ebp
xor edx, edx
div dword ptr [r14 + PLACE_wide]
shl eax, 5
shl edx, 5
movd xmm0, edx
movd xmm1, eax
punpckldq xmm0, xmm1
punpcklqdq xmm0, xmm0
cvtdq2ps xmm0, xmm0
movups [r8 + GHOST_x], xmm0
mov rax, r8
clc
RET
8: stc
RET
END

FN ghost_fit
xor edx, edx
test eax, eax
cmovs eax, edx
dec ecx
shl ecx, 5
cmp eax, ecx
cmovg eax, ecx
RET
END

FN ghost_roam, rbx
mov rbx, rdi
mov edi, ROAM_X * 2 + 1
call dice
sub eax, ROAM_X
shl eax, 5
cvttss2si ecx, [rbx + GHOST_x]
add eax, ecx
mov ecx, [r14 + PLACE_wide]
call ghost_fit
cvtsi2ss xmm0, eax
movss [rbx + GHOST_to_x], xmm0
mov edi, ROAM_Y * 2 + 1
call dice
sub eax, ROAM_Y
shl eax, 5
cvttss2si ecx, [rbx + GHOST_y]
add eax, ecx
mov ecx, [r14 + PLACE_high]
call ghost_fit
cvtsi2ss xmm0, eax
movss [rbx + GHOST_to_y], xmm0
movzx eax, byte ptr [rbx + GHOST_type]
AT rcx, ghost_speeds
movzx eax, byte ptr [rcx + rax]
cvtsi2ss xmm0, eax
movss [rbx + GHOST_speed], xmm0
mov rdi, rbx
mov esi, NPC_MOVE
GO ghost_tell
END

FN ghost_step
movq xmm0, [rdi + GHOST_x]
movq xmm1, [rdi + GHOST_to_x]
movaps xmm2, xmm1
subps xmm2, xmm0
call way_long
movss xmm4, [rdi + GHOST_speed]
mulss xmm4, [rip + tick_part]
comiss xmm3, xmm4
jbe 1f
divss xmm4, xmm3
shufps xmm4, xmm4, 0
mulps xmm2, xmm4
addps xmm0, xmm2
movq [rdi + GHOST_x], xmm0
RET
1: movq [rdi + GHOST_x], xmm1
cmp dword ptr [r14 + LIVE_rule], 8
je 2f
GO ghost_roam
2: RET
END

FN way_long
movaps xmm3, xmm2
mulps xmm3, xmm3
pshufd xmm4, xmm3, 1
addss xmm3, xmm4
sqrtss xmm3, xmm3
RET
END

FN haunt_tick
AT rdi, haunt_world
GO worlds_each
END

FN haunt_world, rbx, rbp
mov eax, [rip + now_s]
cmp [r14 + LIVE_haunt_s], eax
je 1f
mov [r14 + LIVE_haunt_s], eax
cmp dword ptr [r14 + LIVE_nodes], 0
je 1f
call nodes_check
1: cmp dword ptr [r14 + LIVE_haunts], 0
je 9f
cmp dword ptr [r14 + LIVE_rule], 8
je 9f
lea rbx, [r14 + LIVE_ghosts]
mov ebp, GHOSTS
2: movzx eax, byte ptr [rbx + GHOST_type]
test eax, eax
jz 5f
mov rdi, rbx
cmp byte ptr [rbx + GHOST_leaves], 0
je 3f
mov ecx, [rip + now_ms]
sub ecx, [rbx + GHOST_at]
js 5f
call ghost_end
jmp 5f
3: mov ecx, RUNNERS
bt ecx, eax
jnc 6f
call runner_step
jmp 5f
6: mov ecx, SHOTS
bt ecx, eax
jnc 6f
call howl_step
jmp 5f
6: mov ecx, PULLABLE
bt ecx, eax
jc 4f
call jar_step
jmp 5f
4: call ghost_step
mov rdi, rbx
call ghost_touch
5: add rbx, GHOST_SIZE
dec ebp
jnz 2b
9: RET
END

FN ghost_touch, rbx
mov rbx, rdi
EACH qword ptr [r14 + LIVE_present]
mov rax, [rip + now_ms]
cmp rax, [r15 + PLAYER_ghost_at]
jb 5f
test dword ptr [r15 + PLAYER_status], STATUS_HIDDEN
jnz 5f
movq xmm0, [rbx + GHOST_x]
movq xmm1, [r15 + PLAYER_place_x]
subps xmm0, xmm1
cvttps2dq xmm0, xmm0
movd eax, xmm0
pshufd xmm0, xmm0, 1
movd ecx, xmm0
add eax, 22
cmp eax, 44
ja 5f
add ecx, 26
cmp ecx, 52
ja 5f
movzx edi, byte ptr [rbx + GHOST_type]
call ghost_hit
5: ENDEACH
RET
END

FN ghost_hit, rbx
mov ebx, edi
mov edi, GLORY
call wearing
jnc 9f
cmp ebx, SHARK
je 3f
cmp ebx, FROSTY
je 4f
mov edi, RUBBER
cmp ebx, MIND
jne 1f
mov edi, PROTECTOR
call wearing
jnc 9f
mov edi, FOIL
1: call wearing
jnc 9f
call 5f
BUBBLE ghost_slimed
mov edi, SLIME
GO buff_give
3: call 5f
BUBBLE ghost_eaten
GO on_respawn
4: call 5f
BUBBLE ghost_frozen
mov edi, CHILL
GO buff_give
5: mov rax, [rip + now_ms]
add rax, HIT_AGAIN
mov [r15 + PLAYER_ghost_at], rax
BACK
9: RET
END

FN jar_step, rbx, rbp, r12
mov rbx, rdi
mov eax, [rip + now_ms]
sub eax, [rbx + GHOST_at]
cmp eax, JAR_WAKES
jb 9f
cmp eax, JAR_ENDS
jb 1f
GO ghost_end
1: lea r12, [r14 + LIVE_ghosts]
mov ebp, GHOSTS
2: movzx eax, word ptr [r12 + GHOST_type]
cmp eax, 31
ja 3f
mov ecx, CATCHABLE
bt ecx, eax
jnc 3f
movq xmm0, [rbx + GHOST_x]
movq xmm1, [r12 + GHOST_x]
subps xmm0, xmm1
cvttps2dq xmm0, xmm0
movd eax, xmm0
pshufd xmm0, xmm0, 1
movd ecx, xmm0
mov edx, 24
mov esi, 96
cmp byte ptr [rbx + GHOST_type], TRAP
jne 4f
mov edx, 56
mov esi, 144
4: add eax, edx
add edx, edx
cmp eax, edx
ja 3f
add ecx, 16
cmp ecx, esi
jbe 5f
3: add r12, GHOST_SIZE
dec ebp
jnz 2b
9: RET
5: movq xmm0, [rbx + GHOST_x]
movq [r12 + GHOST_to_x], xmm0
mov eax, [rip + now_ms]
add eax, LEAVES
mov byte ptr [r12 + GHOST_leaves], 1
mov [r12 + GHOST_at], eax
mov byte ptr [rbx + GHOST_leaves], 1
mov [rbx + GHOST_at], eax
mov rdi, r12
mov esi, NPC_SUCKED
call ghost_packet
lea rax, [r14 + LIVE_ghosts]
neg rax
add rax, rbx
shr eax, 5
mov [rdi + HEAD_extra], al
call post_world
movzx r12d, byte ptr [r12 + GHOST_type]
movzx eax, word ptr [rbx + GHOST_owner]
mov ebx, [rbx + GHOST_by]
push r15
imul r15d, eax, PLAYER_SIZE
AT rax, players
add r15, rax
cmp [r15 + PLAYER_world], r14
jne 6f
cmp [r15 + PLAYER_netid], ebx
jne 6f
AT rax, ghost_gives
movzx ebx, word ptr [rax + r12 * 2]
mov edi, ebx
mov esi, 1
call bag_give
ITEM_NAME rbx
BUBBLE ghost_caught, str rbx
FEAT F_GHOST
mov edi, TART
call buff_has
jc 6f
mov edi, 50
call xp_give
6: pop r15
RET
END

FN ghost_beam, rbx, rbp, r12
call hand_item
mov ebp, eax
cmp eax, GUN
je 1f
cmp eax, GLOVE
je 1f
8: stc
RET
1: mov edi, PACK
call wearing
jc 8b
mov eax, ebx
xor edx, edx
div dword ptr [r14 + PLACE_wide]
shl eax, 5
shl edx, 5
movd xmm1, edx
movd xmm0, eax
punpckldq xmm1, xmm0
cvtdq2ps xmm1, xmm1
cmp ebp, GLOVE
jne 2f
movq [r15 + PLAYER_beam], xmm1
FX glove
call ghosts_punch
stc
RET
2: addps xmm1, [rip + middle]
movq xmm0, [r15 + PLAYER_place_x]
addps xmm0, [rip + chest]
movaps xmm2, xmm1
subps xmm2, xmm0
movaps xmm3, xmm2
andps xmm3, [rip + no_sign]
cmpnltps xmm3, [rip + beam_flat]
andps xmm2, xmm3
call way_long
comiss xmm3, [rip + one]
jbe 7f
shufps xmm3, xmm3, 0
divps xmm2, xmm3
movaps xmm3, xmm2
mulps xmm3, [rip + beam_far]
addps xmm3, xmm0
movq [r15 + PLAYER_beam], xmm0
movq [r15 + PLAYER_beam + 8], xmm3
movq [r15 + PLAYER_beam_way], xmm2
mov rax, [rip + now_ms]
mov [r15 + PLAYER_beam_at], rax
cmp dword ptr [r14 + LIVE_haunts], 0
je 5f
lea rbx, [r14 + LIVE_ghosts]
mov r12d, GHOSTS
3: movzx eax, word ptr [rbx + GHOST_type]
cmp eax, 31
ja 4f
mov ecx, PULLABLE
bt ecx, eax
jnc 4f
call ghost_pull
4: add rbx, GHOST_SIZE
dec r12d
jnz 3b
5: call beams_cross
7: clc
RET
END

FN ghost_pull
movq xmm0, [r15 + PLAYER_beam]
movq xmm2, [r15 + PLAYER_beam_way]
movq xmm1, [rbx + GHOST_x]
addps xmm1, [rip + middle]
subps xmm1, xmm0
movaps xmm3, xmm1
mulps xmm3, xmm2
pshufd xmm4, xmm3, 1
addss xmm3, xmm4
xorps xmm4, xmm4
comiss xmm3, xmm4
jb 9f
comiss xmm3, [rip + pull_far]
ja 9f
pshufd xmm3, xmm2, 0xE1
mulps xmm3, xmm1
pshufd xmm4, xmm3, 1
subss xmm3, xmm4
mulss xmm3, xmm3
comiss xmm3, [rip + pull_wide]
ja 9f
mulps xmm2, [rip + beam_near]
addps xmm2, xmm0
subps xmm2, [rip + middle]
movq [rbx + GHOST_to_x], xmm2
mov eax, [rip + pull_speed]
mov [rbx + GHOST_speed], eax
cmp byte ptr [rbx + GHOST_type], BOSS
jne 1f
mov ecx, [r15 + PLAYER_index]
bts [r14 + LIVE_boss_by], rcx
mov edi, CORE
call buff_has
jc 1f
mov rax, [rip + now_ms]
add rax, CORE_LASTS
mov [r14 + LIVE_boss_core], rax
1: mov rdi, rbx
mov esi, NPC_MOVE
GO ghost_tell
9: RET
END

FN ghosts_punch, rbx, r12
lea rbx, [r14 + LIVE_ghosts]
mov r12d, GHOSTS
1: movzx eax, word ptr [rbx + GHOST_type]
cmp eax, 31
ja 2f
mov ecx, CATCHABLE
bt ecx, eax
jnc 2f
movq xmm0, [rbx + GHOST_x]
movq xmm1, [r15 + PLAYER_beam]
subps xmm0, xmm1
cvttps2dq xmm0, xmm0
movd eax, xmm0
pshufd xmm0, xmm0, 1
movd ecx, xmm0
add eax, 64
cmp eax, 128
ja 2f
add ecx, 64
cmp ecx, 128
ja 2f
mov rdi, rbx
mov esi, NPC_DIE
call ghost_leave
2: add rbx, GHOST_SIZE
dec r12d
jnz 1b
RET
END

FN beam_side
movq xmm0, [rdi + PLAYER_beam]
movq xmm2, [rdi + PLAYER_beam_way]
pshufd xmm2, xmm2, 0xE1
movq xmm1, [rsi + PLAYER_beam]
subps xmm1, xmm0
mulps xmm1, xmm2
pshufd xmm3, xmm1, 1
subss xmm3, xmm1
movq xmm1, [rsi + PLAYER_beam + 8]
subps xmm1, xmm0
mulps xmm1, xmm2
pshufd xmm4, xmm1, 1
subss xmm4, xmm1
mulss xmm3, xmm4
xorps xmm4, xmm4
comiss xmm3, xmm4
RET
END

FN beams_cross, rbx
mov rbx, r15
EACH qword ptr [r14 + LIVE_present]
cmp r15, rbx
je 5f
mov rax, [rip + now_ms]
sub rax, [r15 + PLAYER_beam_at]
cmp rax, BEAM_LASTS
ja 5f
mov rdi, rbx
mov rsi, r15
call beam_side
jnc 5f
mov rdi, r15
mov rsi, rbx
call beam_side
jnc 5f
call 6f
push r15
mov r15, rbx
call 6f
pop r15
5: ENDEACH
RET
6: and qword ptr [r15 + PLAYER_beam_at], 0
BUBBLE beams_crossed
call on_respawn
BACK
END

FN ghost_season
mov eax, edi
mov ecx, SHARK
cmp dword ptr [rip + holiday], HALLOWEEN
cmove eax, ecx
mov ecx, FROSTY
cmp dword ptr [rip + holiday], 33
cmove eax, ecx
RET
END

FN use_ghost, rbp
mov edi, GHOST
cmp r12d, MIND_IN
jne 1f
mov rax, [rip + now_ms]
cmp rax, [r15 + PLAYER_mind_at]
jb 7f
mov edi, MIND
1: call ghost_season
mov edi, eax
mov esi, ebx
call ghost_new
jc 8f
cmp r12d, MIND_IN
jne 2f
mov rax, [rip + now_ms]
add rax, MIND_WAIT
mov [r15 + PLAYER_mind_at], rax
2: BUBBLE ghost_free
clc
RET
7: BUBBLE ghost_wait
stc
RET
8: BUBBLE ghost_full
stc
RET
END

FN use_jar
movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
ITEM_AT rax
cmp byte ptr [rax + ITEM_solid], 1
je 7f
mov edi, JAR
mov eax, TRAP
cmp r12d, GHOST_JAR
cmovne edi, eax
mov esi, ebx
call ghost_new
jc 8f
RET
7: BUBBLE jar_blocked
stc
RET
8: BUBBLE ghost_full
stc
RET
END

FN ghosts_clear, rbx, rbp, r12
lea rbx, [r14 + LIVE_ghosts]
mov ebp, GHOSTS
xor r12d, r12d
1: movzx eax, word ptr [rbx + GHOST_type]
cmp eax, 31
ja 2f
mov ecx, CATCHABLE
bt ecx, eax
jnc 2f
inc r12d
mov rdi, rbx
mov esi, NPC_DIE
call ghost_leave
2: add rbx, GHOST_SIZE
dec ebp
jnz 1b
cmp r12d, 1
RET
END

FN use_begone
call ghosts_clear
jc 1f
FXME begone
BUBBLE ghost_gone
clc
RET
1: BUBBLE ghost_none
stc
RET
END

FN haunt_open, rbx, rbp
xor eax, eax
lea rdi, [r14 + LIVE_ghosts]
mov ecx, (LIVE_field - LIVE_ghosts) / 4
rep stosd
mov dword ptr [r14 + LIVE_nodes], 1
mov eax, [rip + now_s]
xor edx, edx
mov ecx, 86400
div ecx
movzx ebx, word ptr [r14 + PLACE_head + WORLDHEAD_visited]
cmp ebx, eax
je 9f
mov [r14 + PLACE_head + WORLDHEAD_visited], ax
test ebx, ebx
jz 9f
sub eax, ebx
mov ebx, eax
TOUCH r14
cmp ebx, HAUNT_DAYS
jl 9f
test dword ptr [r14 + LIVE_jams], JAM_CHARM
jnz 9f
mov edi, 9
call dice
lea ebp, [rax + 4]
1: mov edi, 5
call dice
mov edi, GHOST
mov ecx, MIND
test eax, eax
cmovz edi, ecx
call ghost_season
mov ebx, eax
mov edi, [r14 + PLACE_count]
call dice
mov edi, ebx
mov esi, eax
call ghost_new
dec ebp
jnz 1b
9: RET
END

FN haunt_show, rbx, rbp
cmp dword ptr [r14 + LIVE_rule], 8
jne 3f
SAY me, monsters, at foe_names
3: cmp dword ptr [r14 + LIVE_haunts], 0
je 9f
lea rbx, [r14 + LIVE_ghosts]
mov ebp, GHOSTS
1: cmp word ptr [rbx + GHOST_type], 0
je 2f
mov rdi, rbx
call howl_show
jnc 2f
mov rdi, rbx
mov esi, NPC_ADD
call ghost_packet
call post_me
cmp byte ptr [rbx + GHOST_type], MONSTER
je 2f
mov rdi, rbx
mov esi, NPC_MOVE
call ghost_packet
call post_me
2: add rbx, GHOST_SIZE
dec ebp
jnz 1b
9: RET
END

FN spirits_extra
movzx eax, word ptr [r14 + rbx * 2 + PLACE_values]
stosd
RET
END

FN feed_spirits
cmp r12d, GOO
je 4f
cmp r12d, GHOST_IN
je 1f
cmp r12d, MIND_IN
stc
jne 9f
1: call tile_mine
cmc
jnc 9f
mov edi, 1
call drops_room
jc 5f
call 7f
jc 8f
mov edi, r12d
mov esi, 1
mov edx, ebx
call drop_tile
BUBBLE spirits_wait
8: clc
9: RET
4: call tile_mine
cmc
jnc 9b
cmp word ptr [r14 + rbx * 2 + PLACE_values], FULL_JARS
jb 6f
call 7f
jc 8b
mov edi, GOO_PULL
call spirits_blow
clc
RET
5: BUBBLE tile_ground_full
clc
RET
6: BUBBLE goo_early
clc
RET
7: mov edi, r12d
or esi, -1
call bag_change
BACK
END

FN jar_near, rbx, rbp, r12, r13
mov ebx, edi
xor ebp, ebp
1: mov edi, ebx
mov esi, ebp
shr esi, 1
jz 2f
lea esi, [rsi * 2 - 1]
call tile_step
jc 3f
mov edi, eax
2: mov r13d, edi
mov r12d, GHOST_IN
mov eax, MIND_IN
test ebp, 1
cmovnz r12d, eax
mov esi, r12d
mov edx, 1
call pile_find
jnc 4f
3: inc ebp
cmp ebp, 6
jb 1b
stc
RET
4: mov edi, r13d
mov esi, r12d
clc
RET
END

FN spirits_steam, rbx, rbp
mov ebx, edi
call jar_near
jc 9f
mov edx, 1
call drop_spend
movzx ebp, word ptr [r14 + rbx * 2 + PLACE_values]
inc ebp
mov [r14 + rbx * 2 + PLACE_values], bp
TOUCH r14
mov edi, ebx
call tile_send
mov edi, 100
call dice
lea ecx, [rbp - FULL_JARS]
mov edx, eax
mov edi, COMMANDER
push rcx
push rdx
call wearing
pop rdx
pop rcx
jc 2f
add edx, edx
2: cmp edx, ecx
jl 3f
mov edi, SPIRITS_IN
mov esi, ebx
call steam_show
imul ecx, ebp, 5
cmp ebp, FULL_JARS
ja 1f
BUBBLE spirits_level, num rcx
RET
1: BUBBLE spirits_risk, num rcx
9: RET
3: AT rcx, spirit_bands
mov edi, SPIRIT_PULLS - 1
4: inc edi
cmp [rcx], bpl
lea rcx, [rcx + 1]
jb 4b
GO spirits_blow
END

FN spirits_blow, rbp, r12
call pull
mov ebp, edi
mov r12d, esi
mov edi, SPIRITS_BLOW
mov esi, ebx
call steam_show
lea rax, [r14 + rbx * 8 + PLACE_tiles]
mov word ptr [rax], WRECK
and word ptr [rax + TILE_flags], TILE_STAYS
and word ptr [r14 + rbx * 2 + PLACE_values], 0
and dword ptr [r14 + rbx * 4 + LIVE_hits], 0
TOUCH r14
mov edi, ebx
call tile_send
mov edi, ebp
mov esi, r12d
mov edx, ebx
call drop_tile
ITEM_NAME rbp
TELL_WORLD spirits_burst, str rbp
RET
END

FN on_spirits, rbx, r12
mov ebx, edi
KEYNUM button
jc 9f
cmp eax, GOO
jne 9f
mov r12d, eax
mov esi, eax
call bag_count
jc 9f
call feed_spirits
9: RET
END

FN spirits_page
movzx eax, word ptr [r14 + rbx * 2 + PLACE_values]
imul ecx, eax, 5
SHOW dlg_spirits, num rax, num rcx
cmp word ptr [r14 + rbx * 2 + PLACE_values], FULL_JARS
jb 1f
SHOW dlg_spirits_risk
mov edi, GOO
mov esi, 1
call port_offer
1: mov edi, ebx
call jar_near
AT rcx, spirits_jar
AT rax, spirits_no_jar
cmovc rcx, rax
SHOW dlg_spirits_end, str rcx
RET
END

FN feed_node
cmp r12d, GHOST_IN
stc
jne 9f
test byte ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], TILE_ON
jz 1f
BUBBLE node_busy
clc
RET
1: mov edi, r12d
or esi, -1
call bag_change
jc 8f
or byte ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], TILE_ON
mov eax, [rip + now_s]
mov [r14 + rbx * 4 + PLACE_stamps], eax
TOUCH r14
mov dword ptr [r14 + LIVE_nodes], 1
mov edi, ebx
call tile_send
mov edi, GHOST
mov esi, ebx
call ghost_new
FX node
BUBBLE node_on
8: clc
9: RET
END

FN nodes_check, rbx, rbp, r12
lea rbp, [r14 + LIVE_field]
mov eax, 0x7FFFFFFF
mov [rbp], eax
mov [rbp + 4], eax
or qword ptr [rbp + 8], -1
xor ebx, ebx
xor r12d, r12d
1: cmp word ptr [r14 + rbx * 8 + PLACE_tiles], NODE
jne 3f
test byte ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], TILE_ON
jz 3f
mov eax, [rip + now_s]
sub eax, [r14 + rbx * 4 + PLACE_stamps]
cmp eax, NODE_LASTS
jb 2f
and byte ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], ~TILE_ON
TOUCH r14
mov edi, ebx
call tile_send
jmp 3f
2: inc r12d
mov eax, ebx
xor edx, edx
div dword ptr [r14 + PLACE_wide]
cmp edx, [rbp]
jge 4f
mov [rbp], edx
4: cmp eax, [rbp + 4]
jge 5f
mov [rbp + 4], eax
5: cmp edx, [rbp + 8]
jle 6f
mov [rbp + 8], edx
6: cmp eax, [rbp + 12]
jle 3f
mov [rbp + 12], eax
3: inc ebx
cmp ebx, [r14 + PLACE_count]
jb 1b
mov [r14 + LIVE_nodes], r12d
cmp r12d, 4
jb 9f
cmp dword ptr [r14 + LIVE_boss_life], 0
jle 9f
lea rbx, [r14 + LIVE_ghosts]
mov ecx, GHOSTS
7: cmp word ptr [rbx + GHOST_type], BOSS
je 8f
add rbx, GHOST_SIZE
dec ecx
jnz 7b
9: RET
8: cvttss2si eax, [rbx + GHOST_x]
cvttss2si ecx, [rbx + GHOST_y]
shr eax, 5
shr ecx, 5
cmp eax, [rbp]
jl 9b
cmp eax, [rbp + 8]
jg 9b
cmp ecx, [rbp + 4]
jl 9b
cmp ecx, [rbp + 12]
jg 9b
mov rdi, rbx
GO boss_hurt
END

FN boss_hurt, rbx, rbp
mov rbx, rdi
mov ebp, [r14 + LIVE_boss_life]
mov ecx, BOSS_HURT
mov rax, [rip + now_ms]
cmp rax, [r14 + LIVE_boss_core]
mov eax, BOSS_HURT * 2
cmovb ecx, eax
mov eax, ebp
sub ebp, ecx
mov [r14 + LIVE_boss_life], ebp
jle 2f
mov ecx, 10000
xor edx, edx
div ecx
push rax
mov eax, ebp
xor edx, edx
div ecx
pop rcx
cmp eax, ecx
je 1f
TELL_WORLD boss_left, num rbp
1: mov rdi, rbx
mov esi, NPC_OUCH
GO ghost_tell
2: and dword ptr [r14 + LIVE_boss_life], 0
mov rdi, rbx
mov esi, NPC_DIE
call ghost_leave
TELL_WORLD boss_over
mov rax, [r14 + LIVE_boss_by]
and rax, [r14 + LIVE_present]
EACH rax
mov ebp, 1
mov edi, JUICER
call buff_has
jc 3f
and qword ptr [rax], 0
inc ebp
3: mov edi, GOO
mov esi, ebp
call bag_give
NOTICE boss_goo, num rbp
FEAT F_BOSS
ENDEACH
and qword ptr [r14 + LIVE_boss_by], 0
RET
END

FN boss_call
cmp dword ptr [r14 + LIVE_boss_life], 0
jg 9f
mov edi, BOSS
call ghost_new
jc 9f
mov dword ptr [r14 + LIVE_boss_life], BOSS_LIFE
and qword ptr [r14 + LIVE_boss_by], 0
mov rdi, rax
mov esi, NPC_PLACE
call ghost_packet
mov dword ptr [rdi + HEAD_tile_y], LAUGH
call post_world
TELL_WORLD boss_here
9: RET
END

FN board_seed
movzx eax, word ptr [r14 + rbx * 2 + PLACE_values]
test eax, eax
jnz 1f
mov edi, 65535
call dice
inc eax
mov [r14 + rbx * 2 + PLACE_values], ax
push rax
TOUCH r14
pop rax
1: RET
END

FN board_item
imul eax, edi, 7919
xor edx, edx
div dword ptr [rip + item_count]
mov eax, edx
mov ecx, [rip + item_count]
1: inc eax
cmp eax, [rip + item_count]
jb 2f
xor eax, eax
2: mov edx, eax
ITEM_AT rdx
cmp byte ptr [rdx + ITEM_kind], IS_CLOTHES
jne 3f
cmp word ptr [rdx + ITEM_rarity], BOARD_RARITY
ja 3f
cmp word ptr [rdx + ITEM_SIZE + ITEM_parent_a], 0
je 3f
cmp word ptr [rdx + ITEM_SIZE + ITEM_parent_b], 0
jne 4f
3: dec ecx
jnz 1b
4: RET
END

FN board_near
call stand_tile
mov edi, ebx
mov esi, BOARD_REACH
GO tile_near
END

FN board_crowd, rbp, r12, r13
mov ebp, edi
xor r12d, r12d
xor r13d, r13d
EACH qword ptr [r14 + LIVE_present]
call board_near
jc 1f
inc r12d
mov edi, ebp
call wearing
jc 1f
inc r13d
1: ENDEACH
mov eax, r12d
mov ecx, r13d
RET
END

FN board_page, rbp, r12, r13
call board_seed
mov ebp, eax
mov edi, eax
call board_item
mov r12d, eax
mov edi, eax
call board_crowd
mov r13d, ecx
cmp eax, 2
jae 1f
SHOW dlg_board_alone
RET
1: ITEM_AT r12
movsxd rcx, dword ptr [r12 + ITEM_name]
add rcx, [rip + names]
movzx eax, byte ptr [rcx]
AT rcx, board_letter
mov [rcx], eax
mov edi, 2
call dice
movzx eax, word ptr [r12 + rax * 2 + ITEM_SIZE + ITEM_parent_a]
ITEM_NAME rax
movzx edx, word ptr [r12 + ITEM_rarity]
mov r12d, ebp
and r12d, 1
inc r12d
SHOW dlg_board_wear, at board_letter, num r12, num rdx, str rax
cmp r13d, r12d
jb 2f
mov eax, ebp
shr eax, 1
xor edx, edx
mov ecx, GESTURES
div ecx
AT rax, riddles
lea rcx, [rax + rdx * 8 + 4]
FOLLOW rcx
SHOW dlg_board_move, str rax
2: SHOW dlg_board_end
RET
END

FN on_board, rbx
mov ebx, edi
movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
ITEM_AT rax
cmp byte ptr [rax + ITEM_kind], IS_BOARD
jne 9f
KEY button
jc 9f
cmp byte ptr [rax], 'a'
jne 9f
mov edi, ebx
GO tile_wrench
9: RET
END

FN board_hear, rbx, rbp, r12, r13
test r14, r14
jz 9f
call stand_tile
mov r12d, ecx
mov r13d, edx
sub r13d, BOARD_REACH
mov ebp, BOARD_REACH * 2 + 1
1: cmp r13d, [r14 + PLACE_high]
jae 4f
lea ecx, [r12 - BOARD_REACH]
mov edx, BOARD_REACH * 2 + 1
2: cmp ecx, [r14 + PLACE_wide]
jae 3f
mov ebx, r13d
imul ebx, [r14 + PLACE_wide]
add ebx, ecx
movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
ITEM_AT rax
cmp byte ptr [rax + ITEM_kind], IS_BOARD
jne 3f
cmp word ptr [r14 + rbx * 2 + PLACE_values], 0
jne 5f
3: inc ecx
dec edx
jnz 2b
4: inc r13d
dec ebp
jnz 1b
9: RET
5: movzx ebp, word ptr [r14 + rbx * 2 + PLACE_values]
mov edi, ebp
call board_item
mov edi, eax
call board_crowd
cmp eax, 2
jb 9b
mov eax, ebp
and eax, 1
cmp ecx, eax
jbe 9b
shr ebp, 1
mov eax, ebp
xor edx, edx
mov ecx, GESTURES
div ecx
AT rax, riddles
mov ebp, [rax + rdx * 8]
mov r12, [rip + now_ms]
sub r12, GESTURE_LASTS
xor r13d, r13d
EACH qword ptr [r14 + LIVE_present]
call board_near
jc 6f
cmp [r15 + PLAYER_gesture], ebp
jne 7f
cmp [r15 + PLAYER_gesture_at], r12
jge 6f
7: inc r13d
6: ENDEACH
test r13d, r13d
jnz 9b
EACH qword ptr [r14 + LIVE_present]
and dword ptr [r15 + PLAYER_gesture], 0
ENDEACH
call board_answer
RET
END

FN board_answer, rbx, rbp, r12
and word ptr [r14 + rbx * 2 + PLACE_values], 0
TOUCH r14
mov ebp, 50
mov edi, GUIDE
call wearing
jc 1f
shr ebp, 1
1: mov edi, 5
call dice
lea r12d, [rax + 1]
cmp word ptr [r14 + rbx * 8 + PLACE_tiles], SPIRIT_BOARD
je 3f
mov edi, 3
call dice
cmp eax, 1
je 2f
mov ebp, 100
mov r12d, 0
jb 4f
mov ebp, 50
mov esi, ebx
call boss_call
jmp 5f
2: mov edi, 3
call dice
lea r12d, [rax + 6]
3: mov edi, 5
call dice
mov edi, GHOST
mov ecx, MIND
test eax, eax
cmovz edi, ecx
call ghost_season
mov edi, eax
mov esi, ebx
call ghost_new
dec r12d
jnz 3b
TELL_WORLD board_ghosts
jmp 5f
4: TELL_WORLD board_nothing
5: mov edi, 100
call dice
cmp eax, ebp
jae 9f
mov edi, 97
mov esi, ebx
xor edx, edx
call particle
lea rbp, [r14 + rbx * 8 + PLACE_tiles]
call tile_gone
9: RET
END

FN clean_page
SHOW dlg_clean, num CLEAN_PRICE
RET
END

FN clean_buy
cmp dword ptr [r14 + LIVE_haunts], 0
je 1f
mov edi, CLEAN_PRICE
call locks_pay
jc 2f
call ghosts_clear
BUBBLE ghost_gone
RET
1: BUBBLE ghost_none
RET
2: BUBBLE vend_poor, num CLEAN_PRICE
RET
END
