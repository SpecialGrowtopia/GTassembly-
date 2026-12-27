#include "core.inc"
#include "tables/table.inc"

.equ BEACH, 830
.equ FIREWORK, 834
.equ FIREWORKS, 100
.equ CAVE, 14

CONST
#include "tables/newworld.inc"
wotd_key: .asciz "wotd_world"
wotd_name: .asciz "START"

FN world_name
mov rdx, rdi
mov ecx, WORLD_NAME + 1
1: lodsb
stosb
test al, al
jz 2f
mov ah, al
sub ah, '0'
cmp ah, 10
jb 3f
and al, 0xDF
mov [rdi - 1], al
sub al, 'A'
cmp al, 26
cmc
jc 4f
3: dec ecx
jnz 1b
4: stc
RET
2: cmp byte ptr [rdx], 1
RET
END

FN world_exit
cmp dword ptr [rdi], 'E' | 'X' << 8 | 'I' << 16 | 'T' << 24
jne 1f
cmp byte ptr [rdi + 4], 0
1: RET
END

FN on_join_request
mov dil, RATE_travel
call rate_take
AT rsi, world_move_wait
jnc 1f
GO world_refuse
1: KEY name
mov rsi, rax
jnc 2f
AT rsi, nothing
2: xor edi, edi
GO world_go
END

FN world_go, rbx, rbp
mov rbx, rdi
mov rbp, rsi
and dword ptr [r15 + PLAYER_blast], 0
mov rax, [r15 + PLAYER_account]
mov eax, [rax + STAT_cursed]
cmp eax, [rip + now_s]
jbe 7f
xor ebx, ebx
AT rbp, hell_name
7: mov rsi, rbp
AT rdi, wotd_key
call text_same
jne 1f
AT rbp, wotd_name
1: mov rsi, rbp
lea rdi, [r15 + PLAYER_goal]
call world_name
AT rsi, world_name_invalid
jc 5f
lea rdi, [r15 + PLAYER_goal]
call world_exit
AT rsi, world_name_reserved
je 5f
lea rdi, [r15 + PLAYER_goal]
call logs_named
jne 6f
xor edi, edi
GO logs_go
6: lea rdi, [r15 + PLAYER_goal + WORLD_NAME + 1]
mov ecx, DOOR_ID
2: xor eax, eax
test rbx, rbx
jz 3f
mov al, [rbx]
inc rbx
3: stosb
test al, al
jz 4f
loop 2b
mov [rdi], cl
4: lea rsi, [r15 + PLAYER_goal]
GO place_want
5: GO world_refuse
END

FN world_refuse, rbx
mov rbx, rsi
test r14, r14
jz 1f
mov ecx, [r15 + PLAYER_netid]
SAY me, freeze, big rcx, big 0
1: SAY me, console, str rbx, big 0
call trade_stop
SAY me, trade_end
SAY me, enter_failed
RET
END

FN place_hash
xor eax, eax
crc32 rax, qword ptr [rdi + PLACE_name]
crc32 rax, qword ptr [rdi + PLACE_name + 8]
crc32 rax, qword ptr [rdi + PLACE_name + 16]
RET
END

FN place_size
mov [rdi + PLACE_wide], esi
mov [rdi + PLACE_high], edx
imul esi, edx
mov [rdi + PLACE_count], esi
RET
END

FN world_make, rbx, rbp, r12, r13, r14, r15
mov rbx, rdi
push qword ptr [rip + dice_state]
call place_hash
mov [rip + dice_state], rax
mov esi, [rip + settings + SET_world_wide]
mov edx, [rip + settings + SET_world_high]
call place_size
imul eax, [rbx + PLACE_high], GROUND_ROW
xor edx, edx
mov ecx, GROUND_OF
div ecx
mov r14d, [rbx + PLACE_high]
sub r14d, eax
sub r14d, GROUND_FIXED
imul eax, [rbx + PLACE_wide]
mov r15d, eax
mov r12d, eax
AT rbp, world_layers
1: movzx eax, word ptr [rbp]
test eax, eax
cmovz eax, r14d
imul eax, [rbx + PLACE_wide]
lea r13d, [r12 + rax]
2: movzx edi, word ptr [rbp + 10]
call dice
movzx ecx, word ptr [rbp + 2]
movzx edx, word ptr [rbp + 6]
cmp ax, [rbp + 8]
cmovb ecx, edx
mov [rbx + r12 * 8 + PLACE_tiles + TILE_front], cx
mov cx, [rbp + 4]
mov [rbx + r12 * 8 + PLACE_tiles + TILE_back], cx
inc r12d
cmp r12d, r13d
jb 2b
add rbp, 12
cmp r12d, [rbx + PLACE_count]
jb 1b
imul eax, [rbx + PLACE_wide], DOOR_COLUMNS
xor edx, edx
mov ecx, DOOR_OF
div ecx
mov edi, eax
call dice
lea eax, [r15 + rax + DOOR_COLUMN_MIN]
mov word ptr [rbx + rax * 8 + PLACE_tiles], BEDROCK
sub eax, [rbx + PLACE_wide]
mov word ptr [rbx + rax * 8 + PLACE_tiles], MAIN_DOOR
pop qword ptr [rip + dice_state]
mov word ptr [rbx + PLACE_head + WORLDHEAD_tempo], 100
mov byte ptr [rbx + PLACE_head + WORLDHEAD_entry_level], 1
mov byte ptr [rbx + KEEP_code], 0
RET
END

FN world_clear
lea rsi, [rdi + PLACE_tiles]
mov ecx, [rdi + PLACE_count]
xor eax, eax
1: cmp word ptr [rsi], BEDROCK
je 2f
mov [rsi + TILE_back], ax
cmp word ptr [rsi], MAIN_DOOR
je 2f
mov [rsi], rax
2: add rsi, 8
loop 1b
RET
END

FN fresh_check, rbp
mov rdi, rbx
call place_hash
mov ebp, eax
lea rdi, [r15 + PLAYER_fresh]
mov ecx, FRESH
repne scasd
je 1f
mov edi, QUOTA_create
call quota_take
jc 2f
mov ecx, [r15 + PLAYER_fresh_at]
mov [r15 + rcx * 4 + PLAYER_fresh], ebp
xor eax, eax
inc ecx
cmp ecx, FRESH
cmove ecx, eax
mov [r15 + PLAYER_fresh_at], ecx
1: clc
2: RET
END

FN world_ready, rbx, rbp
mov rbx, rdi
xor ebp, ebp
xchg ebp, [r15 + PLAYER_blast]
test ebp, ebp
jnz blast_ready
test rdi, rdi
jz 5f
cmp esi, OPEN_MISSING
jne 1f
call fresh_check
jc 4f
mov rdi, rbx
call world_make
mov rdi, rbx
call park_make
1: mov rdi, rbx
call nuke_check
jc 3f
movzx ebp, byte ptr [rbx + PLACE_head + WORLDHEAD_entry_level]
mov rax, [r15 + PLAYER_account]
cmp [rax + ACCOUNT_level], bp
jae 2f
push r14
mov r14, rbx
call world_trust
pop r14
jnc 2f
lea rax, [rbx + PLACE_name]
LINE world_level_low, str rax, num rbp
mov rsi, rax
jmp 3f
2: mov rdi, rbx
call crash_gate
jc 7f
mov rdi, rbx
GO world_enter
4: LINE world_create_wait, num rax
mov rsi, rax
3: GO world_refuse
5: cmp esi, OPEN_DAMAGED
AT rsi, world_storage_down
jne 6f
lea rax, [r15 + PLAYER_goal]
LINE world_unreadable, str rax
mov rsi, rax
6: GO world_refuse
7: RET
blast_ready:
cmp ebp, 2580
je worlds_trade
cmp esi, OPEN_MISSING
jne 7f
test rbx, rbx
jz 7f
call fresh_check
jnc 1f
TELL world_create_wait, num rax
RET
1: cmp ebp, BEACH
jne 2f
mov esi, FIREWORK
call bag_count
cmp eax, FIREWORKS
jae 2f
TELL blast_fireworks
RET
2: mov rdi, [r15 + PLAYER_account]
add rdi, ACCOUNT_purse
mov esi, ebp
call purse_find
jc 8f
mov rdi, rbx
call world_make
mov rdi, rbx
mov esi, ebp
call blast_make
mov edi, ebp
or esi, -1
call bag_change
cmp ebp, BEACH
jne 3f
mov edi, FIREWORK
mov esi, -FIREWORKS
call bag_change
3: call keep_now
mov rdi, rbx
GO world_enter
7: test rbx, rbx
jz 9f
lea rax, [rbx + PLACE_name]
TELL blast_world_exists, str rax
RET
8: TELL blast_item_missing
RET
9: TELL blast_failed
RET
worlds_trade:
call worlds_swap
RET
END

FN world_blast
call blast_row
jnc 1f
GO system_later
1: push rdi
lea rdi, [r15 + PLAYER_goal]
call world_name
pop rcx
AT rsi, world_name_invalid
jc 2f
lea rdi, [r15 + PLAYER_goal]
call world_exit
AT rsi, world_name_reserved
je 2f
lea rdi, [r15 + PLAYER_goal]
call logs_named
je 2f
mov byte ptr [r15 + PLAYER_goal + WORLD_NAME + 1], 0
mov [r15 + PLAYER_blast], ecx
lea rsi, [r15 + PLAYER_goal]
GO place_want
2: SAY me, console, str rsi, big 0
RET
END

FN world_enter, rbx
mov rbx, rdi
call world_leave
mov r14, rbx
mov [r15 + PLAYER_world], rbx
mov dword ptr [r15 + PLAYER_state], ON_WORLD
call key_drop
mov eax, [rip + now_s]
mov [r15 + PLAYER_entered], eax
and dword ptr [r15 + PLAYER_opened], 0
cmp qword ptr [r14 + LIVE_present], 0
jne 2f
and dword ptr [r14 + LIVE_jam_left], 0
call jams_count
call haunt_open
call rule_open
call game_open
2: xor edi, edi
call look_count
mov rdi, rbx
call place_hash
mov esi, eax
xor edi, edi
call risk_mark
mov eax, [r14 + LIVE_next_netid]
inc eax
mov [r14 + LIVE_next_netid], eax
mov [r15 + PLAYER_netid], eax
lea rsi, [r15 + PLAYER_goal + WORLD_NAME + 1]
call door_named
jnc 1f
call main_door
1: mov [r15 + PLAYER_spawn], eax
mov byte ptr [r15 + PLAYER_goal + WORLD_NAME + 1], 0
SAY me, trade_end
call map_send
call sky_here
SAY me, weather, big rax
call spawn_enter
call haunt_show
mov edi, 2
xor esi, esi
xor edx, edx
call cam_log
call match_enter
call emblem_fresh
call recent_add
call sub_daily
call buzz_enter
GO rewards_give
END

FN spawn_hide, rbx, rbp
mov rbp, rdi
mov eax, [r15 + PLAYER_netid]
LINE leave_netid, num rax
mov rbx, rax
mov rcx, [r15 + PLAYER_account]
mov ecx, [rcx + ACCOUNT_id]
AT rdi, page
AT r8, page + 64
FILL leave_user, num rcx
SAY_SET rbp, remove, str rbx, at page
RET
END

FN world_leave
test r14, r14
jz 1f
mov edi, 3
xor esi, esi
xor edx, edx
call cam_log
call op_abandon
call trade_stop
call remote_lose
call arena_quit
and dword ptr [r15 + PLAYER_pet_by], 0
and dword ptr [r15 + PLAYER_offer_count], 0
and dword ptr [r15 + PLAYER_auto_tile], 0
and qword ptr [r15 + PLAYER_race], 0
call play_reset
call squad_leave
mov byte ptr [r15 + PLAYER_star_sector], 0
call key_drop
mov ecx, [r15 + PLAYER_index]
btr [r14 + LIVE_present], rcx
btr [rip + moves_late], rcx
btr [r14 + LIVE_boss_by], rcx
and dword ptr [r15 + PLAYER_joy], 0
xor eax, eax
cmp [r14 + LIVE_present], rax
cmovne eax, [r14 + LIVE_joy]
mov [r14 + LIVE_joy], eax
call name_look
push rax
mov rdi, [r14 + LIVE_present]
call open_count
mov ecx, eax
pop rax
LINE world_player_left, str rax, num rcx
SAY seen, console, str rax, big 0
call witnesses
mov rdi, rax
call spawn_hide
xor r14d, r14d
mov [r15 + PLAYER_world], r14
mov dword ptr [r15 + PLAYER_state], ON_MENU
mov [r15 + PLAYER_netid], r14d
GO keep_now
1: RET
END

FN on_quit_to_exit
call shelf_forget
call world_leave
GO menu_send
END

FN on_validate_world, rbx
KEY name
jc 1f
mov rbx, rax
mov rsi, rax
AT rdi, page
call world_name
sbb eax, eax
AT rdi, page
test eax, eax
cmovnz rdi, rbx
jnz 2f
call world_exit
mov ecx, -1
cmove eax, ecx
2: RAW name_checked, str rdi, num rax
1: RET
END

FN recent_add, rbx
cmp r14, [rip + logs_place]
je 3f
cmp dword ptr [r14 + LIVE_ends], 0
jne 3f
mov rbx, [r15 + PLAYER_account]
TOUCH rbx
add rbx, ACCOUNT_profile + PROFILE_recent
xor edx, edx
1: lea rdi, [rbx + rdx]
lea rsi, [r14 + PLACE_name]
mov ecx, WORLD_NAME
repe cmpsb
je 2f
add edx, WORLD_NAME
cmp edx, WORLD_NAME * (RECENT_WORLDS - 1)
jb 1b
2: lea rdi, [rbx + WORLD_NAME]
mov rsi, rbx
C memmove
mov rdi, rbx
lea rsi, [r14 + PLACE_name]
mov ecx, WORLD_NAME
rep movsb
3: RET
END

FN worlds_busy, rbx, rbp
mov rbx, rdi
xor ebp, ebp
EACH qword ptr [rip + online]
test r14, r14
jz 4f
cmp r14, [rip + logs_place]
je 4f
test dword ptr [r14 + LIVE_jams], JAM_SIGNAL
jnz 4f
mov rdx, [r14 + LIVE_present]
bsf rax, rdx
cmp eax, [r15 + PLAYER_index]
jne 4f
popcnt rdx, rdx
mov ecx, ebp
1: test ecx, ecx
jz 2f
mov rsi, [rbx + rcx * 8 - 8]
popcnt rax, [rsi + LIVE_present]
cmp rax, rdx
jae 2f
cmp ecx, BUSY_MOST
jae 5f
mov [rbx + rcx * 8], rsi
5: dec ecx
jmp 1b
2: cmp ecx, BUSY_MOST
jae 3f
mov [rbx + rcx * 8], r14
3: cmp ebp, BUSY_MOST
adc ebp, 0
4: ENDEACH
mov eax, ebp
RET
END

FN sky_here
movzx eax, byte ptr [r14 + PLACE_head + WORLDHEAD_weather]
mov ecx, 18
cmp dword ptr [r14 + LIVE_joy], 1500
cmovae eax, ecx
RET
END
