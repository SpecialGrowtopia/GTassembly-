#include "core.inc"
#include "button.inc"
#include "play.inc"
#include "game.inc"
#include "tables/table.inc"

.equ IS_GENERATOR, 0x35
.equ IS_GAMEPIECE, 0x34
.equ STAGE, 1616
.equ GRAVE, 1656
.equ EGG_GRAVE, 6000
.equ FLAG, 1622
.equ EGG, 5992
.equ BUSTED, 1620
.equ DOWN_FOR, 2500

ROOM game_key, 8, 8
ROOM game_form, RULES_SIZE, 8

CONST
#include "tables/games.inc"

FN game_rules
mov edi, [r14 + LIVE_game]
dec edi
GO rules_of
END

FN rules_of
mov esi, IS_GENERATOR
call note_get
lea rax, [rax + NOTE_SIZE]
jnc 1f
AT rdi, game_form
AT rsi, rules
xor ecx, ecx
2: mov eax, ecx
shl eax, 5
mov ax, [rsi + rax + 4]
mov [rdi + rcx * 2], ax
inc ecx
cmp ecx, rules_rows
jb 2b
mov word ptr [rdi + rcx * 2], SWITCHES_USUAL
AT rsi, game_usual_name
add rdi, RULE_NAME
mov ecx, 16
rep movsb
AT rax, game_form
1: RET
END

FN team_name
shl eax, 5
AT rcx, team_names
add rax, rcx
RET
END

FN squad_team
mov eax, [r15 + PLAYER_squad]
dec eax
GO team_name
END

FN squad_room, rbx, rbp
mov ebx, edi
call game_rules
movzx ecx, word ptr [rax + RULE_MOST * 2]
xor ebp, ebp
push rcx
EACH qword ptr [r14 + LIVE_present]
xor eax, eax
cmp [r15 + PLAYER_squad], ebx
sete al
add ebp, eax
ENDEACH
pop rcx
mov eax, ebp
dec ecx
cmp ecx, eax
RET
END

FN squad_pick, rbx, rbp, r12, r13
call game_rules
movzx r12d, word ptr [rax + RULE_TEAMS * 2]
inc r12d
cmp r12d, 2
sbb ebx, ebx
add ebx, 2
or ebp, -1
xor r13d, r13d
1: mov edi, ebx
call squad_room
jc 2f
cmp eax, ebp
jae 2f
mov ebp, eax
mov r13d, ebx
2: inc ebx
cmp ebx, r12d
jbe 1b
mov eax, r13d
cmp eax, 1
RET
END

FN squad_join, rbx
mov ebx, eax
call game_rules
movzx ecx, word ptr [rax + RULE_LIVES * 2]
mov [r15 + PLAYER_squad], ebx
mov [r15 + PLAYER_spares], ecx
xor eax, eax
mov [r15 + PLAYER_tally], eax
mov [r15 + PLAYER_hurts], eax
mov [r15 + PLAYER_foe], eax
mov [r15 + PLAYER_flag], eax
RET
END

FN squad_able
cmp dword ptr [r15 + PLAYER_squad], 1
cmc
jc 1f
call game_rules
test byte ptr [rax + RULE_SWITCHES * 2], OWNER_PLAYS
jnz 1f
mov rax, [r15 + PLAYER_account]
mov eax, [rax + ACCOUNT_id]
cmp eax, [r14 + PLACE_owner]
stc
je 1f
clc
1: RET
END

FN squad_greet
call game_rules
cmp word ptr [rax + RULE_TEAMS * 2], 0
je 2f
call squad_team
BUBBLE game_side, str rax
2: mov edi, [r15 + PLAYER_spawn]
call spawn_tile
cmp eax, [r15 + PLAYER_spawn]
je 1f
mov edi, eax
GO place_at
1: RET
END

FN stage_team
call body_tile
cmp word ptr [r14 + rax * 8 + PLACE_tiles], STAGE
stc
jne 1f
movzx eax, word ptr [r14 + rax * 2 + PLACE_values]
clc
1: RET
END

FN game_start, rbx, rbp, r12, r13
lea eax, [rbx + 1]
mov [r14 + LIVE_game], eax
call game_rules
movzx r12d, word ptr [rax + RULE_TEAMS * 2]
movzx r13d, word ptr [rax + RULE_LEAST * 2]
xor ebx, ebx
1: EACH qword ptr [r14 + LIVE_present]
test ebx, ebx
jnz 2f
and dword ptr [r15 + PLAYER_tally], 0
2: call squad_able
jc 5f
cmp ebx, 2
je 4f
call stage_team
jc 5f
cmp ebx, 1
je 4f
test eax, eax
jz 5f
cmp eax, r12d
ja 5f
lea edi, [rax + 1]
push rdi
push rdi
call squad_room
pop rax
pop rax
jnc 3f
jmp 5f
4: call squad_pick
jc 5f
3: call squad_join
5: ENDEACH
inc ebx
cmp ebx, 3
jb 1b
xor ebp, ebp
xor ebx, ebx
6: inc ebx
mov edi, ebx
call squad_room
add ebp, eax
cmp ebx, 1
jne 7f
test r12d, r12d
jnz 8f
7: cmp eax, r13d
jb 9f
8: cmp ebx, r12d
jbe 6b
test ebp, ebp
jz 9f
call game_rules
movzx ecx, word ptr [rax + RULE_TIME * 2]
xor edx, edx
test ecx, ecx
jz 1f
imul edx, ecx, 1000
add rdx, [rip + now_ms]
1: mov [r14 + LIVE_game_end], rdx
xor ecx, ecx
mov [r14 + LIVE_tallies], rcx
mov [r14 + LIVE_tallies + 8], rcx
mov [r14 + LIVE_tallies + 16], ecx
add rax, RULE_NAME
TELL_WORLD game_on, str rax
call sides_left
mov [r14 + LIVE_sides], eax
mov rdi, [r14 + LIVE_present]
call match_show
EACH qword ptr [r14 + LIVE_present]
cmp dword ptr [r15 + PLAYER_squad], 0
je 2f
call squad_greet
2: ENDEACH
RET
9: and dword ptr [r14 + LIVE_game], 0
call game_clear
BUBBLE game_short
RET
END

FN sides_left, rbx, rbp
xor ebx, ebx
xor ebp, ebp
EACH qword ptr [r14 + LIVE_present]
mov eax, [r15 + PLAYER_squad]
test eax, eax
jz 1f
cmp eax, 1
adc ebp, 0
cmp eax, 1
jne 2f
inc ebp
2: bts ebx, eax
1: ENDEACH
btr ebx, 1
popcnt eax, ebx
add eax, ebp
RET
END

FN game_clear
call match_end
and dword ptr [r14 + LIVE_game], 0
EACH qword ptr [r14 + LIVE_present]
and dword ptr [r15 + PLAYER_squad], 0
and dword ptr [r15 + PLAYER_flag], 0
ENDEACH
RET
END

FN game_reset, rbx, rbp
xor ebx, ebx
lea rbp, [r14 + PLACE_tiles]
1: movzx eax, word ptr [rbp]
cmp eax, BUSTED
je 2f
lea ecx, [rax - FLAG]
cmp ecx, 4
ja 3f
je 4f
cmp ecx, 2
je 2f
3: lea ecx, [rax - EGG]
cmp ecx, 4
ja 5f
je 4f
cmp ecx, 2
jne 5f
2: sub word ptr [rbp], 2
mov edi, ebx
call tile_saved
jmp 5f
4: call tile_gone
5: add rbp, 8
inc ebx
cmp ebx, [r14 + PLACE_count]
jb 1b
RET
END

FN game_open
xor eax, eax
mov [r14 + LIVE_game], eax
mov [r14 + LIVE_lens], eax
cmp [r14 + LIVE_rule], eax
jne 1f
test dword ptr [r14 + LIVE_jams], JAM_STEP
jz 1f
GO game_reset
1: RET
END

FN game_tick
AT rdi, game_second
GO worlds_each
END

FN game_second
call lens_tick
call show_second
cmp dword ptr [r14 + LIVE_game], 0
je 1f
mov rax, [r14 + LIVE_game_end]
test rax, rax
jz 1f
cmp rax, [rip + now_ms]
ja 1f
GO match_over
1: RET
END

FN match_over, rbx, rbp, r12, r13
call game_rules
movzx r12d, word ptr [rax + RULE_TEAMS * 2]
mov ebp, 0x80000000
xor ebx, ebx
xor r13d, r13d
test r12d, r12d
jz 2f
1: mov eax, [r14 + r12 * 4 + LIVE_tallies]
cmp eax, ebp
je 6f
jl 7f
mov ebp, eax
mov eax, r12d
call team_name
mov rbx, rax
xor r13d, r13d
7: dec r12d
jnz 1b
jmp 5f
6: inc r13d
jmp 7b
2: EACH qword ptr [r14 + LIVE_present]
mov eax, [r15 + PLAYER_tally]
mov ecx, eax
or ecx, [r15 + PLAYER_squad]
jz 4f
cmp eax, ebp
je 3f
jl 4f
mov ebp, eax
mov rbx, [r15 + PLAYER_name]
or r13d, -1
3: inc r13d
4: ENDEACH
5: cmp ebp, 0x80000000
je 9f
test r13d, r13d
jnz 8f
TELL_WORLD game_won, str rbx, num rbp
jmp 9f
8: TELL_WORLD game_tied, num rbp
9: call game_reset
GO game_clear
END

FN squad_score, rbx, rbp, r12
cmp dword ptr [r15 + PLAYER_squad], 0
je 9f
mov ebx, edi
call game_rules
mov r12, rax
movsx ebx, word ptr [rax + rbx * 2]
test ebx, ebx
jz 9f
add [r15 + PLAYER_tally], ebx
mov ebp, [r15 + PLAYER_tally]
mov ecx, [r15 + PLAYER_squad]
dec ecx
jz 1f
add [r14 + rcx * 4 + LIVE_tallies], ebx
mov ebp, [r14 + rcx * 4 + LIVE_tallies]
1: mov edi, ebx
call match_score
call squad_team
TELL_WORLD game_scored, str [r15+PLAYER_name], num rbx, str rax, num rbp
test ebx, ebx
jle 4f
test byte ptr [r12 + RULE_SWITCHES * 2], RESET_ON_SCORE
jz 3f
call game_reset
EACH qword ptr [r14 + LIVE_present]
cmp dword ptr [r15 + PLAYER_squad], 0
je 2f
call match_drop
and dword ptr [r15 + PLAYER_flag], 0
call squad_down
2: ENDEACH
jmp 4f
3: test byte ptr [r12 + RULE_SWITCHES * 2], RESPAWN_ON_SCORE
jz 4f
call flag_drop
call squad_down
4: call game_rules
movzx ecx, word ptr [rax + RULE_TARGET * 2]
test ecx, ecx
jz 9f
cmp ebp, ecx
jl 9f
GO match_over
9: RET
END

FN squad_down
and dword ptr [r15 + PLAYER_hurts], 0
and dword ptr [r15 + PLAYER_foe], 0
mov rax, [rip + now_ms]
add rax, DOWN_FOR
mov [r15 + PLAYER_downed], rax
GO die_show
END

FN squad_died, rbx
cmp dword ptr [r15 + PLAYER_squad], 0
je 9f
call flag_drop
xor ecx, ecx
mov [r15 + PLAYER_hurts], ecx
mov rax, [rip + now_ms]
add rax, DOWN_FOR
mov [r15 + PLAYER_downed], rax
xchg ecx, [r15 + PLAYER_foe]
dec ecx
js 1f
bt [r14 + LIVE_present], rcx
jnc 1f
push r15
push r14
call player_at
mov edi, RULE_KILL
call squad_score
pop r14
pop r15
1: mov edi, RULE_DIE
call squad_score
cmp dword ptr [r15 + PLAYER_squad], 0
je 9f
call game_rules
cmp word ptr [rax + RULE_LIVES * 2], 0
je 9f
dec dword ptr [r15 + PLAYER_spares]
mov eax, [r15 + PLAYER_spares]
jz 2f
TELL game_spares, num rax
9: RET
2: GO squad_out
END

FN squad_out
cmp dword ptr [r15 + PLAYER_squad], 0
je 9f
call flag_drop
call match_leave
and dword ptr [r15 + PLAYER_squad], 0
TELL_WORLD game_out, str [r15+PLAYER_name]
call sides_left
cmp eax, 1
ja 9f
jb 8f
cmp dword ptr [r14 + LIVE_sides], 1
jbe 9f
push 0
push 0
EACH qword ptr [r14 + LIVE_present]
cmp dword ptr [r15 + PLAYER_squad], 0
je 1f
mov [rsp + 24], r15
1: ENDEACH
pop rax
pop rcx
push r15
push rcx
mov r15, rax
and dword ptr [r14 + LIVE_sides], 0
mov edi, RULE_LAST
call squad_score
pop rcx
pop r15
cmp dword ptr [r14 + LIVE_game], 0
je 9f
8: GO match_over
9: RET
END

FN squad_leave
call show_leave
and dword ptr [r15 + PLAYER_tally], 0
GO squad_out
END

FN flag_drop, rbx, rbp, r12
xor r12d, r12d
xchg r12d, [r15 + PLAYER_flag]
lea eax, [r12 - 1]
cmp eax, [r14 + PLACE_count]
jae 9f
xor edx, edx
call match_drop
movzx eax, word ptr [r14 + r12 * 2 + PLACE_values - 2]
call team_name
TELL_WORLD game_dropped, str [r15+PLAYER_name], str rax
lea rdx, [r14 + r12 * 8 + PLACE_tiles - 8]
movzx ecx, word ptr [rdx]
cmp ecx, FLAG + 2
je 1f
cmp ecx, EGG + 2
jne 9f
1: call body_tile
mov ebx, eax
lea rbp, [r14 + rbx * 8 + PLACE_tiles]
lea rdx, [r14 + r12 * 8 + PLACE_tiles - 8]
cmp word ptr [rbp], 0
je 2f
sub word ptr [rdx], 2
lea edi, [r12 - 1]
GO tile_saved
2: mov ax, [rdx]
add eax, 2
mov [rbp], ax
mov ax, [r14 + r12 * 2 + PLACE_values - 2]
mov [r14 + rbx * 2 + PLACE_values], ax
mov [r14 + rbx * 4 + PLACE_stamps], r12d
mov edi, ebx
GO tile_saved
9: RET
END

FN flag_tread
cmp dword ptr [r15 + PLAYER_squad], 0
je 9f
cmp dword ptr [r15 + PLAYER_flag], 0
jne 9f
movzx eax, word ptr [r14 + rbx * 2 + PLACE_values]
inc eax
cmp eax, [r15 + PLAYER_squad]
je 9f
dec eax
call team_name
push rax
movzx eax, word ptr [rbp]
cmp eax, FLAG
je 1f
cmp eax, EGG
je 1f
mov eax, [r14 + rbx * 4 + PLACE_stamps]
lea ecx, [rax - 1]
cmp ecx, [r14 + PLACE_count]
jae 3f
mov [r15 + PLAYER_flag], eax
call match_carry
call tile_gone
jmp 2f
1: lea eax, [rbx + 1]
mov [r15 + PLAYER_flag], eax
mov esi, ebx
call match_take
add word ptr [rbp], 2
mov edi, ebx
call tile_saved
2: pop rax
TELL_WORLD game_took, str [r15+PLAYER_name], str rax
9: RET
3: pop rax
GO tile_gone
END

FN goal_tread
movzx eax, word ptr [r14 + rbx * 2 + PLACE_values]
inc eax
cmp eax, [r15 + PLAYER_squad]
jne 9f
xor eax, eax
xchg eax, [r15 + PLAYER_flag]
test eax, eax
jz 1f
mov edx, 1
call match_drop
mov edi, RULE_FLAG
call squad_score
cmp dword ptr [r15 + PLAYER_squad], 0
je 9f
call game_rules
test byte ptr [rax + RULE_SWITCHES * 2], RESPAWN_ON_SCORE | RESET_ON_SCORE
jnz 9f
1: mov edi, RULE_GOAL
GO squad_score
9: RET
END

FN piece_poke
cmp dword ptr [r14 + LIVE_game], 1
RET
END

FN block_poke, rbx
cmp dword ptr [r14 + LIVE_game], 1
jc 9f
cmp dword ptr [r15 + PLAYER_squad], 0
je 9f
call game_rules
movzx ecx, word ptr [rax + RULE_BLOCKS * 2]
test ecx, ecx
jz 9f
movzx edx, word ptr [r14 + rbx * 2 + PLACE_values]
inc edx
cmp edx, [r15 + PLAYER_squad]
mov edx, SMASH_ENEMY
mov esi, SMASH_OWN
cmove edx, esi
test [rax + RULE_SWITCHES * 2], dl
jz 9f
push rcx
push rcx
call hits_now
pop rcx
pop rcx
cmp eax, ecx
jae 1f
call tile_crack
clc
RET
1: add word ptr [rbp], 2
and dword ptr [r14 + rbx * 4 + LIVE_hits], 0
mov edi, ebx
call tile_saved
mov edi, RULE_SMASH
call squad_score
clc
9: RET
END

FN game_punch, rbx, rbp, r12, r13
mov ebx, edi
mov r12d, [r15 + PLAYER_squad]
test r12d, r12d
jz 9f
call game_rules
movzx ebp, word ptr [rax + RULE_HITS * 2]
test ebp, ebp
jz 9f
mov r13d, [r15 + PLAYER_index]
inc r13d
EACH qword ptr [r14 + LIVE_present]
mov eax, [r15 + PLAYER_index]
inc eax
cmp eax, r13d
je 1f
mov eax, [r15 + PLAYER_squad]
cmp eax, 1
jb 1f
je 2f
cmp eax, r12d
je 1f
2: mov rax, [rip + now_ms]
cmp rax, [r15 + PLAYER_downed]
jb 1f
call stand_tile
cmp eax, ebx
je 3f
call body_tile
cmp eax, ebx
jne 1f
3: mov [r15 + PLAYER_foe], r13d
inc dword ptr [r15 + PLAYER_hurts]
cmp [r15 + PLAYER_hurts], ebp
jb 1f
call on_respawn
1: ENDEACH
9: RET
END

FN spawn_tile, rbx, rbp, r12, r13
mov r13d, edi
mov r12d, [r15 + PLAYER_squad]
dec r12d
js 9f
xor ebx, ebx
xor ebp, ebp
1: movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
cmp eax, GRAVE
je 2f
cmp eax, EGG_GRAVE
jne 3f
2: movzx eax, word ptr [r14 + rbx * 2 + PLACE_values]
cmp eax, r12d
jne 3f
inc ebp
mov edi, ebp
call dice
test eax, eax
cmovz r13d, ebx
3: inc ebx
cmp ebx, [r14 + PLACE_count]
jb 1b
9: mov eax, r13d
RET
END

FN match_enter
AT rsi, tile_show
call lens_show
and dword ptr [r15 + PLAYER_squad], 0
and dword ptr [r15 + PLAYER_tally], 0
cmp dword ptr [r14 + LIVE_game], 0
je 1f
call game_rules
test byte ptr [rax + RULE_SWITCHES * 2], LATE_JOINS
jz 1f
call squad_able
jc 1f
call squad_pick
jc 1f
call squad_join
call match_join
mov eax, [r15 + PLAYER_index]
xor edi, edi
bts rdi, rax
call match_show
GO squad_greet
1: mov eax, [r15 + PLAYER_index]
xor edi, edi
bts rdi, rax
GO match_show
END

FN team_extra
mov al, [r14 + rbx * 2 + PLACE_values]
sub al, 1
jnc 1f
mov al, 4
1:
stosb
RET
END

FN team_page, rbp
movzx eax, word ptr [r14 + rbx * 2 + PLACE_values]
call team_name
SHOW dlg_team, str rax
xor ebp, ebp
1: mov eax, ebp
call team_name
inc ebp
SHOW dlg_team_row, num rbp, str rax
cmp ebp, 5
jb 1b
SHOW dlg_team_end
RET
END

FN on_team, rbx, rbp
mov ebx, edi
KEYNUM button
jc 9f
lea ebp, [rax - 1]
cmp ebp, 5
jae 9f
call tile_mine
jc 9f
cmp dword ptr [r14 + LIVE_game], 0
jne 8f
mov [r14 + rbx * 2 + PLACE_values], bp
mov edi, ebx
GO tile_saved
8: BUBBLE game_busy
9: RET
END

FN rule_key
lea eax, [rcx + 'a']
mov [rip + game_key], eax
AT rsi, game_key
RET
END

FN game_page, rbp, r12, r13
mov edi, ebx
call rules_of
mov rbp, rax
xor r12d, r12d
call tile_mine
sbb r13d, r13d
jc 5f
cmp dword ptr [r14 + LIVE_game], 0
jne 5f
lea rax, [rbp + RULE_NAME]
SHOW dlg_game_name, str rax
1: mov ecx, r12d
call rule_key
movsx edx, word ptr [rbp + r12 * 2]
mov ecx, r12d
shl ecx, 5
AT rax, rules + 8
add rcx, rax
SHOW dlg_game_rule, str rsi, str rcx, num rdx
inc r12d
cmp r12d, rules_rows
jb 1b
2: mov ecx, r12d
call rule_key
lea ecx, [r12 - rules_rows]
xor edx, edx
bt [rbp + RULE_SWITCHES * 2], ecx
adc edx, 0
shl ecx, 5
AT rax, switches
add rcx, rax
SHOW dlg_game_switch, str rsi, str rcx, num rdx
inc r12d
cmp r12d, rules_rows + switches_rows
jb 2b
SHOW dlg_game_end
RET
5: lea rax, [rbp + RULE_NAME]
SHOW dlg_game_title, str rax
6: movsx edx, word ptr [rbp + r12 * 2]
test edx, edx
jz 7f
mov ecx, r12d
shl ecx, 5
AT rax, rules + 8
add rcx, rax
SHOW dlg_game_row, str rcx, num rdx
7: inc r12d
cmp r12d, rules_rows
jb 6b
xor r12d, r12d
8: bt [rbp + RULE_SWITCHES * 2], r12d
jnc 1f
mov ecx, r12d
shl ecx, 5
AT rax, switches
add rcx, rax
SHOW dlg_game_line, str rcx
1: inc r12d
cmp r12d, switches_rows
jb 8b
cmp dword ptr [r14 + LIVE_game], 0
je 4f
movzx r12d, word ptr [rbp + RULE_TEAMS * 2]
test r12d, r12d
jz 3f
2: mov eax, r12d
call team_name
mov ecx, [r14 + r12 * 4 + LIVE_tallies]
SHOW dlg_game_row, str rax, num rcx
dec r12d
jnz 2b
3: test r13d, r13d
jnz 4f
SHOW dlg_game_stop
4: SHOW dlg_game_close
RET
END

FN on_game, rbx, rbp, r12, r13
mov ebx, edi
call tile_mine
jc 9f
KEYNUM button
sbb ecx, ecx
not ecx
and eax, ecx
mov r13d, eax
cmp dword ptr [r14 + LIVE_game], 0
je 1f
cmp eax, 2
jne 9f
GO match_over
1: xor r12d, r12d
AT rbp, game_form
2: mov ecx, r12d
call rule_key
mov ecx, r12d
shl ecx, 5
AT rax, rules
movsx edi, word ptr [rax + rcx]
movsx edx, word ptr [rax + rcx + 2]
call key_clamp
jc 9f
mov [rbp + r12 * 2], ax
inc r12d
cmp r12d, rules_rows
jb 2b
xor ebp, ebp
3: mov ecx, r12d
call rule_key
call key_number
jc 4f
cmp eax, 1
jne 4f
lea ecx, [r12 - rules_rows]
bts ebp, ecx
4: inc r12d
cmp r12d, rules_rows + switches_rows
jb 3b
AT rax, game_form
mov [rax + RULE_SWITCHES * 2], bp
mov rbp, rax
KEYTEXT name, GAME_NAME
lea rdi, [rbp + RULE_NAME]
mov rsi, rax
inc ecx
rep movsb
mov edi, ebx
mov esi, IS_GENERATOR
mov edx, RULES_SIZE
call note_put
jc 9f
mov rdi, rax
mov rsi, rbp
mov ecx, RULES_SIZE
rep movsb
TOUCH r14
cmp r13d, 1
jne 9f
call game_start
9: RET
END
