#include "core.inc"

.equ PLAYER_BIT_LAVA, 0x40
.equ LAVA_HURT, 2
.equ MOVE_MS_MOST, 1000
.equ SPAWN_STEPS, 6
.equ IDLE_EVERY, 1000

CONST
move_scale: .float 0.4

ROOM moves_late, 8, 8
ROOM move_every, 4, 4

FN moves_open
mov ecx, [rip + settings + SET_movement_per_second]
mov eax, 1000
xor edx, edx
cmp ecx, 1
jae 1f
xor eax, eax
mov ecx, 1
1: div ecx
mov [rip + move_every], eax
clc
RET
END

FN on_move, rbx, rbp
mov rbx, rsi
call move_fair
jnc 1f
GO move_fix
1: call watch_move
test dword ptr [r15 + PLAYER_state], ON_WORLD
jz 5f
mov rax, [rbx + HEAD_x]
mov [r15 + PLAYER_place_x], rax
mov ebp, [rbx + HEAD_flags]
mov [r15 + PLAYER_facing], ebp
mov eax, [r15 + PLAYER_netid]
mov [rbx + HEAD_netid], eax
and dword ptr [rbx + HEAD_length], 0
and dword ptr [rbx + HEAD_type], 0xff
mov rax, [rip + now_ms]
mov rcx, rax
sub rax, [r15 + PLAYER_said]
sub rcx, [r15 + PLAYER_turned]
lea rdi, [r15 + PLAYER_step]
lea rsi, [rbx - 60]
xor edx, edx
cmp [rdi + 60 + HEAD_flags], ebp
setne dl
movdqu xmm0, [rsi]
movdqu xmm1, [rsi + 16]
movdqu xmm2, [rsi + 32]
movdqu xmm3, [rsi + 44]
movdqu xmm4, [rdi + 16]
movdqu xmm5, [rdi + 32]
pcmpeqd xmm4, xmm1
pcmpeqd xmm5, xmm2
pand xmm4, xmm5
pmovmskb r8d, xmm4
movdqu [rdi], xmm0
movdqu [rdi + 16], xmm1
movdqu [rdi + 32], xmm2
movdqu [rdi + 44], xmm3
mov r9d, [rip + move_every]
mov r10d, IDLE_EVERY
cmp r8d, 0xffff
cmove r9d, r10d
cmp rax, r9
jae 3f
cmp r8d, 0xffff
je 4f
test edx, edx
jz 2f
cmp ecx, [rip + move_every]
jb 2f
mov rax, [rip + now_ms]
mov [r15 + PLAYER_turned], rax
jmp 3f
2: mov ecx, [r15 + PLAYER_index]
bts qword ptr [rip + moves_late], rcx
jmp 4f
3: call move_say
4: cmp dword ptr [r15 + PLAYER_race], 0
je 7f
call race_touch
7: cmp dword ptr [r14 + LIVE_rule], 0
je 7f
call rule_tread
7: test dword ptr [r14 + LIVE_jams], JAM_STEP
jz 8f
call tread
8: test dword ptr [r15 + PLAYER_mods], MOD_REAP
jz 6f
call reap
6: test ebp, PLAYER_BIT_LAVA
jz 5f
mov eax, [r15 + PLAYER_mods]
test eax, MOD_SAFE
jnz 5f
bt eax, 9
sbb eax, eax
add eax, LAVA_HURT
sub [r15 + PLAYER_health], eax
jg 5f
GO on_respawn
5: RET
END

FN move_say
mov rax, [rip + now_ms]
mov [r15 + PLAYER_said], rax
mov ecx, [r15 + PLAYER_index]
btr qword ptr [rip + moves_late], rcx
lea rsi, [r15 + PLAYER_step]
AT rdi, out
mov ecx, 15
rep movsd
GO post_seen
END

FN moves_flush
cmp qword ptr [rip + moves_late], 0
je 2f
EACH qword ptr [rip + moves_late]
mov rax, [rip + now_ms]
sub rax, [r15 + PLAYER_said]
cmp eax, [rip + move_every]
jb 1f
test r14, r14
jz 3f
call move_say
jmp 1f
3: mov ecx, [r15 + PLAYER_index]
btr qword ptr [rip + moves_late], rcx
1: ENDEACH
2: RET
END

FN move_fair, rbp, r12, r13
cmp dword ptr [rip + settings + SET_movement_guard], 0
je 8f
call is_far
jnc 8f
test dword ptr [r15 + PLAYER_status], STATUS_GHOST
jnz 8f
movq xmm0, [rbx + HEAD_x]
movq xmm1, [r15 + PLAYER_place_x]
subps xmm0, xmm1
mulps xmm0, xmm0
haddps xmm0, xmm0
sqrtss xmm0, xmm0
mulss xmm0, [rip + move_scale]
cvttss2si ecx, xmm0
mov rax, [r15 + PLAYER_moved]
mov rdx, [rip + now_ms]
cmp rax, rdx
cmovb rax, rdx
add rax, rcx
sub rdx, rax
cmp rdx, -MOVE_MS_MOST
jl 2f
mov r13, rax
call body_tile
mov ebp, eax
mov r8d, ecx
mov r9d, edx
cvttss2si ecx, [rbx + HEAD_x]
cvttss2si edx, [rbx + HEAD_y]
call body_index
mov r12d, eax
cmp eax, ebp
je 7f
sub ecx, r8d
mov eax, ecx
neg eax
cmovns ecx, eax
sub edx, r9d
mov eax, edx
neg eax
cmovns edx, eax
lea edx, [rdx + rcx + 8]
mov edi, ebp
mov esi, r12d
call path_open
jnc 7f
2: cvttss2si ecx, [rbx + HEAD_x]
cvttss2si edx, [rbx + HEAD_y]
call body_index
mov esi, eax
mov edi, [r15 + PLAYER_spawn]
mov edx, SPAWN_STEPS
GO path_open
7: mov [r15 + PLAYER_moved], r13
8: clc
RET
END

FN move_fix
mov rax, [rip + now_ms]
mov rcx, rax
sub rax, [r15 + PLAYER_fixed]
cmp rax, FIX_EVERY
jl 1f
mov [r15 + PLAYER_fixed], rcx
mov ecx, [r15 + PLAYER_netid]
SAY me, set_pos, big rcx, big [r15+PLAYER_place_x]
mov edi, CHEAT_wall
GO suspect
1: RET
END

FN on_icon
mov edi, [rsi + HEAD_tile_x]
cmp edi, ICON_AWAY
ja 1f
test dword ptr [r15 + PLAYER_panel], PANEL_OPEN
jnz 1f
call icon_fill
jc 1f
GO post_peers
1: RET
END

FN icon_show
call icon_fill
jc 1f
GO post_seen
1: RET
END

FN icon_fill
cmp edi, [r15 + PLAYER_icon]
je 1f
mov [r15 + PLAYER_icon], edi
mov eax, 0x12
call out_begin
mov eax, [r15 + PLAYER_icon]
mov [rdi + HEAD_tile_x], eax
mov ecx, [r15 + PLAYER_netid]
mov [rdi + HEAD_netid], ecx
clc
RET
1: stc
RET
END

FN on_respawn
call trade_stop
call play_died
call squad_died
GO die_show
END

FN die_show
mov dword ptr [r15 + PLAYER_health], HEALTH_MOST
mov ecx, [r15 + PLAYER_netid]
SAY me, freeze, big rcx, big 2
mov ecx, [r15 + PLAYER_netid]
SAY seen, killed, big rcx
jmp 2f
1: SAY me, killed, big rcx
2: mov esi, 2020
GO spawn_back
END

FN on_respawn_spike
mov esi, 2000
GO spawn_back
END

FN spawn_back, rbx
mov ebx, esi
cmp dword ptr [r15 + PLAYER_trek_load], 0
je 1f
call egg_drop
1: call game_lost
mov edi, [r15 + PLAYER_spawn]
call spawn_tile
mov edi, eax
call spot_of
mov ecx, [r15 + PLAYER_netid]
SAY me, set_pos_later, big rcx, big 2000, big rax
mov ecx, [r15 + PLAYER_netid]
SAY me, freeze_later, big rcx, big rbx, big 0
RET
END
