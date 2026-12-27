#include "core.inc"
#include "button.inc"
#include "play.inc"
#include "tables/table.inc"

.equ IS_BEGIN, 0x65
.equ ROBBER_ITEMS, 7
.equ LIT_FOR, 10000
.equ LIVES_MOST, 99
.equ SECONDS_MOST, 9999
.equ PART_SIZE, 128
.equ STORY_ROWS, 15
.equ STORY_CHOICES, 5

ROOM story_room, 1280, 16
ROOM story_key_text, 8, 8

.macro FEED id, handler
.long \id
LINK \handler
.endm

CONST
.balign 4
treads:
#include "tables/treads.inc"
treads_end:
pokes:
#include "tables/pokes.inc"
pokes_end:
#include "tables/relics.inc"

FN tread, rbx, rbp
call body_tile
cmp eax, [r15 + PLAYER_trod]
je 9f
mov ebx, eax
lea rbp, [r14 + rbx * 8 + PLACE_tiles]
movzx edi, word ptr [rbp]
AT rsi, treads
AT rdx, treads_end
call link_find
jc 8f
mov [r15 + PLAYER_trod], ebx
lea rcx, [rax + 4]
FOLLOW rcx
call rax
RET
8: GO steam_tread
9: RET
END

FN tile_poke
mov edi, r12d
AT rsi, pokes
AT rdx, pokes_end
call link_find
jc 1f
lea rcx, [rax + 4]
FOLLOW rcx
GO rax
1: RET
END

FN page_poke
mov eax, [rip + now_ms]
mov ecx, eax
or ecx, 255
sub ecx, [r14 + rbx * 4 + LIVE_hits]
cmp ecx, 6000
jb 1f
xor al, al
mov [r14 + rbx * 4 + LIVE_hits], eax
mov edi, ebx
call tile_wrench
1: mov edi, ebx
mov esi, TO_BREAK
call tile_can
cmc
RET
END

FN play_reset
lea rdi, [r15 + PLAYER_quest_has]
mov ecx, (PLAYER_play_end - PLAYER_quest_has) / 4
xor eax, eax
rep stosd
RET
END

FN relic_is
AT rdx, relics
mov ecx, relics_rows
GO pair_find
END

FN relic_take
mov edi, r12d
call relic_is
test [r15 + PLAYER_quest_has], eax
jnz 1f
mov edi, eax
call quest_turn
mov eax, r12d
ITEM_NAME rax
BUBBLE relic_got, str rax
1: stc
RET
END

FN gorilla_poke
mov eax, [r15 + PLAYER_quest_has]
and eax, RELIC_BANANA | RELIC_FED
cmp eax, RELIC_BANANA
stc
jne 1f
mov rax, [rip + now_ms]
add rax, LIT_FOR
mov [r15 + PLAYER_quest_fed], rax
mov edi, RELIC_BANANA | RELIC_FED
call quest_turn
BUBBLE gorilla_eats
clc
1: RET
END

FN quest_turn, rbx, rbp, r12
xor [r15 + PLAYER_quest_has], edi
mov ebp, edi
mov r12d, ebx
AT rbx, veils
1: movzx eax, word ptr [rbx]
test eax, ebp
jz 2f
xor esi, esi
test [r15 + PLAYER_quest_has], eax
mov eax, TILE_ON
cmovnz esi, eax
movzx edi, word ptr [rbx + 2]
call veil_show
2: add rbx, 4
AT rax, veils_end
cmp rbx, rax
jb 1b
mov edi, ebp
mov esi, r12d
GO relics_show
END

FN veil_show, rbx, rbp, r12, r13
mov r12d, edi
mov r13d, esi
xor ebx, ebx
lea rbp, [r14 + PLACE_tiles]
1: cmp [rbp], r12w
jne 2f
xor [rbp + TILE_flags], r13w
mov edi, ebx
call tile_show
xor [rbp + TILE_flags], r13w
2: add rbp, 8
inc ebx
cmp ebx, [r14 + PLACE_count]
jb 1b
RET
END

FN quest_stop
xor eax, eax
xchg eax, [r15 + PLAYER_quest_lives]
test eax, eax
jz 1f
call lives_show
1: and dword ptr [r15 + PLAYER_quest_tile], 0
and qword ptr [r15 + PLAYER_quest_end], 0
mov edi, [r15 + PLAYER_quest_has]
GO quest_turn
END

FN quest_fail
BUBBLE
call quest_stop
call main_door
mov [r15 + PLAYER_spawn], eax
RET
END

FN begin_note
mov edi, ebx
mov esi, IS_BEGIN
call note_get
AT rcx, quest_none
lea rax, [rax + NOTE_SIZE]
cmovc rax, rcx
RET
END

FN begin_tread, rbp
lea eax, [rbx + 1]
cmp [r15 + PLAYER_quest_tile], eax
je 3f
call quest_stop
lea eax, [rbx + 1]
mov [r15 + PLAYER_quest_tile], eax
mov rcx, [rip + now_ms]
mov [r15 + PLAYER_quest_start], rcx
call begin_note
mov rbp, rax
movzx eax, byte ptr [rbp + QUEST_lives]
mov [r15 + PLAYER_quest_lives], eax
call lives_show
movzx eax, word ptr [rbp + QUEST_seconds]
test eax, eax
jz 1f
imul eax, eax, 1000
add rax, [r15 + PLAYER_quest_start]
mov [r15 + PLAYER_quest_end], rax
1: lea rsi, [rbp + QUEST_text]
AT rax, quest_begins
cmp byte ptr [rsi], 0
cmove rsi, rax
NOTICE raw_text, str rsi
movzx eax, byte ptr [rbp + QUEST_lives]
test eax, eax
jz 2f
TELL quest_lives, num rax
2: movzx eax, word ptr [rbp + QUEST_seconds]
test eax, eax
jz 3f
TELL quest_time, num rax
3: RET
END

FN finish_tread
cmp dword ptr [r15 + PLAYER_quest_tile], 0
je 1f
mov rax, [r15 + PLAYER_quest_start]
call since
TELL_WORLD quest_done, str [r15+PLAYER_name], num rax, num rdx
GO quest_stop
1: RET
END

FN since
mov rcx, rax
mov rax, [rip + now_ms]
sub rax, rcx
xor edx, edx
mov ecx, 100
div rcx
xor edx, edx
mov ecx, 10
div rcx
RET
END

FN brazier_tread
mov eax, [r15 + PLAYER_quest_has]
test eax, RELIC_TORCH
jz 1f
not eax
and eax, RELIC_LIT
lea edi, [rax + RELIC_TORCH]
mov rax, [rip + now_ms]
add rax, LIT_FOR
mov [r15 + PLAYER_quest_lit], rax
call quest_turn
BUBBLE brazier_lit
1: RET
END

FN pedestal_tread
test dword ptr [r15 + PLAYER_quest_has], RELIC_IDOL
jz 1f
mov edi, RELIC_IDOL | RELIC_PLACED
call quest_turn
BUBBLE idol_placed
1: RET
END

FN robber_tread
movzx edi, word ptr [r14 + rbx * 2 + PLACE_values]
and edi, [r15 + PLAYER_quest_has]
and edi, (1 << ROBBER_ITEMS) - 1
jz 1f
or edi, RELIC_PAID
call quest_turn
BUBBLE robber_took
1: RET
END

FN start_tread
cmp qword ptr [r15 + PLAYER_quest_race], 0
jne 2f
mov rax, [rip + now_ms]
mov [r15 + PLAYER_quest_race], rax
mov ecx, [r15 + PLAYER_netid]
SAY seen, race_on, big rcx
BUBBLE lap_go
2: RET
END

FN end_tread
xor eax, eax
xchg rax, [r15 + PLAYER_quest_race]
test rax, rax
jz 1f
call since
TELL_WORLD lap_done, str [r15+PLAYER_name], num rax, num rdx
call race_stop
call main_door
mov [r15 + PLAYER_spawn], eax
1: RET
END

FN race_stop
mov ecx, [r15 + PLAYER_netid]
SAY seen, race_off, big rcx
1: RET
END

FN play_died
xor eax, eax
xchg rax, [r15 + PLAYER_quest_race]
test rax, rax
jz 4f
call race_stop
4: mov edi, [r15 + PLAYER_quest_has]
and edi, RELIC_GOBLET
jz 1f
call quest_turn
BUBBLE goblet_broke
1: cmp dword ptr [r15 + PLAYER_quest_lives], 0
je 2f
dec dword ptr [r15 + PLAYER_quest_lives]
call lives_show
mov eax, [r15 + PLAYER_quest_lives]
AT rsi, quest_over
test eax, eax
jnz 3f
GO quest_fail
3: TELL quest_lives, num rax
2: RET
END

FN quest_tick, rbx
EACH qword ptr [rip + online]
mov rbx, [rip + now_ms]
xor edi, edi
mov eax, [r15 + PLAYER_quest_has]
test eax, RELIC_LIT
jz 1f
cmp rbx, [r15 + PLAYER_quest_lit]
jb 1f
or edi, RELIC_LIT
1: test eax, RELIC_FED
jz 2f
cmp rbx, [r15 + PLAYER_quest_fed]
jb 2f
or edi, RELIC_FED
2: test edi, edi
jz 3f
call quest_turn
3: mov rax, [r15 + PLAYER_quest_end]
test rax, rax
jz 4f
cmp rbx, rax
jb 4f
AT rsi, race_late
call quest_fail
mov edi, [r15 + PLAYER_spawn]
call place_at
4: ENDEACH
RET
END

FN begin_page, rbp
call begin_note
mov rbp, rax
movzx eax, byte ptr [rbp + QUEST_lives]
movzx ecx, word ptr [rbp + QUEST_seconds]
lea rdx, [rbp + QUEST_text]
SHOW dlg_begin, str rdx, num rax, num rcx
RET
END

FN on_begin, rbx, rbp, r12, r13
mov ebx, edi
call tile_mine
jc 9f
xor edi, edi
mov edx, LIVES_MOST
AT rsi, key_lives
call key_clamp
jc 9f
mov r12d, eax
xor edi, edi
mov edx, SECONDS_MOST
AT rsi, key_seconds
call key_clamp
jc 9f
mov r13d, eax
mov edi, ebx
mov esi, IS_BEGIN
mov edx, QUEST_SIZE
call note_put
jc 9f
mov rbp, rax
mov [rbp + QUEST_lives], r12w
mov [rbp + QUEST_seconds], r13w
KEYTEXT message, QUEST_WORDS
lea rdi, [rbp + QUEST_text]
mov rsi, rax
rep movsb
mov [rdi], cl
TOUCH r14
BUBBLE quest_saved
9: RET
END

FN robber_page, rbp, r12
movzx r12d, word ptr [r14 + rbx * 2 + PLACE_values]
AT rbp, relics
1: AT rcx, robber_leaves
test r12d, [rbp + 2]
AT rax, robber_steals
cmovnz rcx, rax
AT rax, relics
mov rdx, rbp
sub rdx, rax
shr edx, 2
inc edx
movzx eax, word ptr [rbp]
ITEM_NAME rax
SHOW dlg_robber, num rdx, str rax, str rcx
add rbp, 4
AT rax, relics_end
cmp rbp, rax
jb 1b
SHOW dlg_robber_end
RET
END

FN on_robber, rbx
mov ebx, edi
call tile_mine
jc 9f
KEYNUM button
jc 9f
lea ecx, [rax - 1]
cmp ecx, ROBBER_ITEMS
jae 9f
mov eax, 1
shl eax, cl
xor [r14 + rbx * 2 + PLACE_values], ax
TOUCH r14
call tile_page
call robber_page
GO page_send
9: RET
END

FN story_rule, rbx
xor ebx, ebx
1: movzx eax, byte ptr [rsi]
cmp al, '&'
je 4f
cmp al, '+'
je 2f
cmp al, '-'
je 2f
cmp al, '#'
jne 5f
2: movzx ecx, byte ptr [rsi + 1]
and ecx, ~32
AT rdi, story_codes
xor edx, edx
3: cmp [rdi + rdx], cl
je 6f
inc edx
cmp edx, ROBBER_ITEMS
jb 3b
5: mov eax, ebx
clc
RET
6: bt [r15 + PLAYER_quest_has], edx
setc cl
cmp al, '-'
setne ch
cmp cl, ch
stc
jne 9f
cmp al, '#'
jne 7f
bts ebx, edx
7: inc rsi
4: inc rsi
jmp 1b
9: RET
END

FN story_note
mov edi, ebx
mov esi, NOTE_DOOR
call note_get
jc 1f
movzx ecx, byte ptr [rax + DOORNOTE_label]
movzx edx, byte ptr [rax + DOORNOTE_target]
add ecx, edx
mov dl, [rax + DOORNOTE_id]
lea ecx, [rcx + rdx + DOORNOTE_SIZE]
cmp cx, [rax + NOTE_size]
cmc
lea rax, [rax + rcx]
1: RET
END

FN story_text
1: dec ecx
js 2f
3: inc rax
cmp byte ptr [rax - 1], 0
jne 3b
jmp 1b
2: RET
END

FN story_page, rbp, r12
call door_parts
SHOW dlg_story, at note_parts, at note_parts+PART_SIZE*2, num rax
call story_note
AT rcx, story_none
cmovc rax, rcx
mov rbp, rax
xor r12d, r12d
1: call story_key
AT rax, story_words
lea rcx, [rax + rcx * 8]
SHOW dlg_story_row, at story_key_text, str rcx, num rdx, str rbp, num rdi
2: inc rbp
cmp byte ptr [rbp - 1], 0
jne 2b
inc r12d
cmp r12d, STORY_ROWS
jb 1b
SHOW dlg_story_end
RET
END

FN story_key
mov eax, r12d
xor edx, edx
mov ecx, STORY_CHOICES
div ecx
mov ecx, eax
inc edx
mov eax, edx
shl eax, 8
lea eax, [rax + rcx + 0x3061]
mov [rip + story_key_text], eax
AT rax, story_sizes
movzx edi, byte ptr [rax + rcx]
RET
END

FN on_story_edit, rbx, rbp, r12
mov ebx, edi
cmp word ptr [r14 + rbx * 8 + PLACE_tiles], GATEWAY
jne 9f
xor esi, esi
call tile_can
jc 9f
mov edi, ebx
call on_door_edit
mov edi, ebx
mov esi, NOTE_DOOR
call note_get
jc 9f
movzx ecx, word ptr [rax + NOTE_size]
sub ecx, NOTE_SIZE
lea rsi, [rax + NOTE_SIZE]
AT rdi, story_room
rep movsb
mov rbp, rdi
xor r12d, r12d
1: call story_key
AT rsi, story_key_text
call key_words
call world_caps_last
mov rsi, rax
mov rdi, rbp
inc ecx
rep movsb
mov rbp, rdi
inc r12d
cmp r12d, STORY_ROWS
jb 1b
AT rax, story_room
sub ebp, eax
mov edi, ebx
mov esi, NOTE_DOOR
mov edx, ebp
call note_put
jc 9f
mov rdi, rax
AT rsi, story_room
mov ecx, ebp
rep movsb
9: RET
END

FN world_caps_last
cmp r12d, STORY_CHOICES * 2
jb 1f
GO world_caps
1: RET
END

FN story_open, rbx, rbp, r12, r13
mov ebx, edi
call story_note
jc 9f
mov rbp, rax
mov ecx, [r15 + PLAYER_netid]
SAY me, freeze, big rcx, big 0
xor edi, edi
call view_send
call tile_page
xor r12d, r12d
1: mov rsi, rbp
cmp byte ptr [rsi], 0
je 3f
call story_rule
jc 3f
cmp r12d, STORY_CHOICES
jae 2f
SHOW dlg_story_line, str rsi
jmp 3f
2: lea eax, [r12 - STORY_CHOICES + 1]
SHOW dlg_story_choice, num rax, str rsi
3: inc rbp
cmp byte ptr [rbp - 1], 0
jne 3b
inc r12d
cmp r12d, STORY_CHOICES * 2
jb 1b
SHOW dlg_story_close
call page_send
clc
9: RET
END

FN on_story, rbx, rbp, r12
mov ebx, edi
cmp word ptr [r14 + rbx * 8 + PLACE_tiles], GATEWAY
jne 9f
test word ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], TILE_CLOSED
jz 1f
xor esi, esi
call tile_can
jc 9f
1: KEYNUM button
jc 9f
lea ebp, [rax - 1]
cmp ebp, STORY_CHOICES
jae 9f
call story_note
jc 9f
mov r12, rax
lea ecx, [rbp + STORY_CHOICES]
call story_text
cmp byte ptr [rax], 0
je 9f
mov rsi, rax
call story_rule
jc 9f
mov edi, eax
mov rax, r12
lea ecx, [rbp + STORY_CHOICES * 2]
call story_text
AT rcx, door_text
2: mov dl, [rax]
mov [rcx], dl
inc rax
inc rcx
test dl, dl
jnz 2b
call quest_turn
cmp byte ptr [rip + door_text], 0
mov dword ptr [rip + door_noise], 0
je 3f
GO door_go
3: mov edi, [r15 + PLAYER_spawn]
GO door_in
9: RET
END
