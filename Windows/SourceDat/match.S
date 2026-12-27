#include "core.inc"
#include "game.inc"

.equ MATCH_JOIN, 0x1B
.equ MATCH_EVENT, 0x1C
.equ M_START, 0
.equ M_END, 1
.equ M_SCORE, 2
.equ M_TEAM, 3
.equ M_TAKE, 4
.equ M_CARRY, 5
.equ M_LEAVE, 6
.equ M_QUIET, 0x80
.equ EMPTY, 255
.equ EGG, 5992

FN match_send
mov r8d, edi
mov eax, MATCH_EVENT
call out_begin
mov [rdi + HEAD_tile_x], r8d
mov [rdi + HEAD_tile_y], esi
mov [rdi + HEAD_id], edx
test r15, r15
jz 2f
mov ecx, [r15 + PLAYER_netid]
mov [rdi + HEAD_netid], ecx
2: mov rsi, r9
GO post
1: RET
END

FN match_say
mov r9, [r14 + LIVE_present]
GO match_send
END

CONST
match_blank: .byte 0

FN match_end
cmp dword ptr [r14 + LIVE_game], 0
je 1f
SAY world, clock, num 0, num 0, at match_blank
mov edi, M_END
GO match_say
1: RET
END

FN match_leave
mov edi, M_LEAVE
GO match_say
END

FN match_score, rbx
mov ebx, edi
mov esi, edi
mov edi, M_SCORE
call match_say
mov edx, [r15 + PLAYER_squad]
sub edx, 2
js 1f
mov esi, ebx
mov edi, M_TEAM
GO match_say
1: RET
END

FN match_take
mov edi, M_TAKE
GO match_say
END

FN match_carry
call flag_code
mov esi, eax
mov edi, M_CARRY
GO match_say
END

FN match_drop
mov edi, M_CARRY
mov esi, EMPTY
GO match_say
END

FN flag_code
mov eax, [r15 + PLAYER_flag]
movzx ecx, word ptr [r14 + rax * 2 + PLACE_values - 2]
dec ecx
jns 1f
movzx ecx, word ptr [r14 + rax * 8 + PLACE_tiles - 8]
cmp ecx, EGG
sbb ecx, ecx
add ecx, 5
1: mov eax, ecx
RET
END

FN match_join
mov r9, [r14 + LIVE_present]
GO match_tell
END

FN match_tell
mov eax, MATCH_JOIN
call out_begin
mov eax, [r15 + PLAYER_netid]
mov [rdi + HEAD_netid], eax
mov eax, [r15 + PLAYER_squad]
sub eax, 2
mov ecx, 4
cmovs eax, ecx
mov [rdi + HEAD_tile_x], eax
mov rsi, r9
GO post
1: RET
END

FN match_show, rbx, rbp
cmp dword ptr [r14 + LIVE_game], 0
je 9f
mov rbx, rdi
call game_rules
mov rbp, rax
mov eax, MATCH_EVENT
call out_begin
mov dword ptr [rdi + HEAD_tile_y], M_QUIET
lea rsi, [rbp + RULE_NAME]
call ring_text
xor eax, eax
stosd
movzx ecx, word ptr [rbp + RULE_TEAMS * 2]
mov al, cl
stosb
lea rsi, [r14 + LIVE_tallies + 4]
rep movsd
mov rsi, rbx
call post
mov rax, [r14 + LIVE_game_end]
test rax, rax
jz 3f
xor edx, edx
sub rax, [rip + now_ms]
cmovs rax, rdx
mov ecx, 1000
div rcx
add rbp, RULE_NAME
SAY_SET rbx, clock, num rax, num 1, str rbp
3: EACH qword ptr [r14 + LIVE_present]
cmp dword ptr [r15 + PLAYER_squad], 0
je 2f
mov r9, rbx
call match_tell
mov esi, [r15 + PLAYER_tally]
test esi, esi
jz 1f
mov edi, M_SCORE
mov r9, rbx
call match_send
1: cmp dword ptr [r15 + PLAYER_flag], 0
je 2f
call flag_code
mov esi, eax
mov edi, M_CARRY
mov r9, rbx
call match_send
2: ENDEACH
9: RET
END

FN clock_off_say
mov ecx, [r15 + PLAYER_netid]
SAY world, clock_off, big rcx
1: RET
END

FN clock_say, rbx, rbp, r12
mov rbx, rdi
mov ebp, esi
mov r12d, edx
mov ecx, [r15 + PLAYER_netid]
SAY world, clock_flags, big rcx, big rbp, big r12
mov ecx, [r15 + PLAYER_netid]
SAY world, clock_on, big rcx, big rbx, big -1
1: RET
END
