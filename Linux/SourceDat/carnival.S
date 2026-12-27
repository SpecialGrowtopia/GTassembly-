#include "core.inc"
#include "feats.inc"
#include "tables/table.inc"

.equ RULE_FAIR, 5
.equ FAIR, 37
.equ TENT, 1910
.equ BULL, 1908
.equ BACK, 1916
.equ FACES, 1918
.equ PLUS, 1924
.equ MAZE, 1926
.equ TICKET, 1898
.equ MASTER, 1900
.equ BOOTH, 1902
.equ SPIKEBALL, 2568
.equ FUNTIME, 3532
.equ WALL, 1882
.equ PAPER, 1878
.equ GROUND, 54
.equ WIDE, 100
.equ KEEP, 0xFFFF
.equ TENT_FIRST, 14
.equ CELLS, 192
.equ PAIRS, 4
.equ SCORE, 30
.equ K_SHOOT, 0
.equ K_TOUCH, 1
.equ K_CARDS, 2
.equ K_LIVE, 3
.equ RING_STEPS, 10
.equ RING_LEVEL, 20
.equ RING_COST, 10
.equ RING_SAME, 5
.equ GIVE_GEMS, 100
.equ GIVE_LOCKS, 101
.equ GIVE_ITEM, 102
.equ GEMS, 112
.equ WORLD_LOCK, 242

STRUCT GAME
F kind, 1
F lasts, 1
F start, 1
F from, 1
F to, 2
F odds, 1
F spare, 1
F prizes, 6
F more, 2
F layout
F name
ENDS

STRUCT RING
F kind, 2
F least, 2
F most, 2
F spare, 2
F text
ENDS

.macro GAME kind, lasts, start, from, to, odds, common, rare, best, layout, name
.byte \kind, \lasts, \start, \from
.short \to
.byte \odds, 0
.short \common, \rare, \best, 0
LINK \layout
LINK \name
.endm

.macro RING kind, least, most, text
.short \kind, \least, \most, 0
LINK \text
.endm

CONST
.balign 4
#include "tables/carnivals.inc"
.if ring_tasks_count - RING_TASKS
.error "carnival.S"
.endif

ROOM card_deck, 8

FN fair_on
cmp dword ptr [rip + settings + SET_holiday], FAIR
je 2f
sub rsp, 24
mov rdi, rsp
call local_time
movzx eax, byte ptr [rsp + 6]
movzx edx, byte ptr [rsp + 4]
add rsp, 24
add edx, 2
cmp edx, 7
jb 1f
sub edx, 7
1: cmp edx, 3
cmc
jc 3f
sub eax, edx
sub eax, 8
cmp eax, 7
cmc
RET
2: clc
3: RET
END

FN fair_make, rbx, rbp, r12, r13, r14
call bare_make
xor ecx, ecx
mov edx, GROUND - 1
mov r8d, WIDE
mov r9d, 1
mov esi, WALL
mov edi, KEEP
call box
call start_make
mov ecx, 8
mov edx, GROUND - 2
mov esi, BOOTH
call dot
mov ecx, 11
mov edx, GROUND - 2
mov esi, MASTER
call dot
xor ebx, ebx
1: lea ecx, [rbx * 8 + TENT_FIRST]
mov edx, GROUND - 2
mov esi, TENT
call dot
mov edi, ebx
call booth_spot
mov r12d, ecx
mov r13d, edx
dec ecx
dec edx
mov r8d, 18
mov r9d, 14
mov esi, WALL
mov edi, PAPER
call box
mov ecx, r12d
mov edx, r13d
mov r8d, 16
mov r9d, 12
xor esi, esi
mov edi, PAPER
call box
inc ebx
cmp ebx, games_count
jb 1b
RET
END

FN booth_spot
mov eax, edi
xor edx, edx
mov ecx, 5
div ecx
imul ecx, edx, 19
add ecx, 2
shl eax, 4
lea edx, [rax + 4]
RET
END

FN game_row
mov eax, [r15 + PLAYER_game]
sub eax, 1
jc 1f
imul ecx, eax, GAME_SIZE
AT rdx, games
add rcx, rdx
1: RET
END

FN game_cell, rbx
mov ebx, edi
mov edi, [r15 + PLAYER_game]
dec edi
call booth_spot
mov eax, ebx
and eax, 15
add ecx, eax
shr ebx, 4
add edx, ebx
GO cell
END

FN glyph_item
AT rcx, glyphs
1: movzx eax, word ptr [rcx]
test eax, eax
jz 2f
cmp eax, edi
je 2f
add rcx, 4
jmp 1b
2: movzx eax, word ptr [rcx + 2]
RET
END

FN game_fill, rbx, rbp, r12
call game_row
jc 9f
add rcx, GAME_layout
FOLLOW rcx
mov r12, rax
xor ebx, ebx
1: movzx edi, byte ptr [r12 + rbx]
call glyph_item
mov ebp, eax
mov edi, ebx
call game_cell
test word ptr [rdi + TILE_flags], TILE_ON | TILE_PUBLIC
jnz 2f
cmp [rdi], bp
je 3f
2: mov [rdi], bp
and word ptr [rdi + TILE_flags], 0xFFFF - (TILE_ON | TILE_PUBLIC)
mov edi, eax
call tile_send
3: inc ebx
cmp ebx, CELLS
jb 1b
9: RET
END

FN game_mess, rbx, rbp, r12, r13
call game_row
jc 9f
mov r13, rcx
cmp byte ptr [r13 + GAME_odds], 0
je 9f
call game_fill
lea rcx, [r13 + GAME_layout]
FOLLOW rcx
mov r12, rax
xor ebx, ebx
1: movzx eax, byte ptr [r12 + rbx]
cmp al, 'e'
je 4f
cmp al, [r13 + GAME_from]
jne 5f
movzx edi, byte ptr [r13 + GAME_odds]
call dice
test eax, eax
jnz 5f
mov edi, ebx
call game_cell
mov ebp, eax
cmp word ptr [r13 + GAME_to], SPIKEBALL
jne 2f
call stand_tile
mov edi, ebp
mov esi, 1
call tile_near
jnc 5f
2: mov ax, [r13 + GAME_to]
mov [r14 + rbp * 8 + PLACE_tiles], ax
3: mov edi, ebp
call tile_send
jmp 5f
4: mov edi, 2
call dice
test eax, eax
jz 5f
mov edi, ebx
call game_cell
mov ebp, eax
or word ptr [rdi + TILE_flags], TILE_ON
jmp 3b
5: inc ebx
cmp ebx, CELLS
jb 1b
9: RET
END

FN game_enter, rbx, rbp, r12
mov ebx, edi
call fair_on
jnc 1f
BUBBLE fair_shut
jmp 8f
1: mov eax, ebx
xor edx, edx
div dword ptr [r14 + PLACE_wide]
lea eax, [rdx - TENT_FIRST]
shr eax, 3
lea ebp, [rax + 1]
cmp eax, games_count
jae 8f
xor r12d, r12d
EACH qword ptr [r14 + LIVE_present]
cmp [r15 + PLAYER_game], ebp
sete al
movzx eax, al
or r12d, eax
ENDEACH
test r12d, r12d
jz 2f
BUBBLE fair_busy
jmp 8f
2: mov edi, TICKET
or esi, -1
call bag_change
jnc 3f
BUBBLE fair_ticket
8: mov edi, ebx
GO place_at
3: mov [r15 + PLAYER_game], ebp
xor eax, eax
mov [r15 + PLAYER_game_points], eax
mov [r15 + PLAYER_game_card], eax
mov [r15 + PLAYER_game_back], eax
call game_row
mov rbp, rcx
movzx eax, byte ptr [rbp + GAME_lasts]
add eax, [rip + now_s]
mov [r15 + PLAYER_game_ends], eax
call game_fill
movzx edi, byte ptr [rbp + GAME_start]
call game_cell
mov edi, eax
call place_at
movzx eax, byte ptr [rbp + GAME_kind]
cmp eax, K_SHOOT
jne 4f
call target_move
4: cmp byte ptr [rbp + GAME_kind], K_CARDS
jne 5f
call cards_deal
5: cmp byte ptr [rbp + GAME_from], 'm'
jne 6f
call maze_open
6: lea rcx, [rbp + GAME_name]
FOLLOW rcx
movzx ecx, byte ptr [rbp + GAME_lasts]
TELL fair_start, str rax, num rcx
RET
END

FN maze_open, rbx
mov ebx, 4
1: mov edi, 3
call dice
shl eax, 4
lea edi, [rax + rbx + 9 * 16]
call game_cell
or word ptr [rdi + TILE_flags], TILE_ON
mov edi, eax
call tile_send
add ebx, 3
cmp ebx, 14
jb 1b
RET
END

FN cards_deal, rbx, rbp, r12
movabs rax, 0x0303020201010000
mov [rip + card_deck], rax
mov ebx, 7
1: lea edi, [rbx + 1]
call dice
AT rcx, card_deck
mov dl, [rcx + rax]
xchg dl, [rcx + rbx]
mov [rcx + rax], dl
dec ebx
jnz 1b
call game_row
add rcx, GAME_layout
FOLLOW rcx
mov r12, rax
xor ebx, ebx
xor ebp, ebp
2: cmp byte ptr [r12 + rbx], 'c'
jne 3f
mov edi, ebx
call game_cell
AT rcx, card_deck
movzx ecx, byte ptr [rcx + rbp]
lea ecx, [rcx * 2 + FACES]
mov [r14 + rax * 2 + PLACE_values], cx
inc ebp
3: inc ebx
cmp ebx, CELLS
jb 2b
RET
END

FN target_move, rbx, rbp
mov ebx, 60
1: dec ebx
jz 9f
call stand_tile
mov ebp, ecx
mov edi, 9
call dice
lea ebp, [rbp + rax - 4]
mov edi, [r15 + PLAYER_game]
dec edi
call booth_spot
sub ebp, ecx
cmp ebp, 16
jae 1b
mov edi, 4
call dice
shl eax, 4
lea edi, [rax + rbp + 8 * 16]
call game_cell
cmp word ptr [rdi], 0
jne 1b
mov ebp, eax
call stand_tile
cmp eax, ebp
je 1b
mov word ptr [r14 + rbp * 8 + PLACE_tiles], BULL
mov edi, ebp
call tile_send
9: RET
END

FN fair_hit, rbp
cmp dword ptr [r14 + LIVE_rule], RULE_FAIR
jne 8f
cmp r12d, MASTER
je 6f
call game_row
jc 7f
movzx ebp, byte ptr [rcx + GAME_kind]
cmp r12d, BULL
jne 1f
cmp ebp, K_SHOOT
jne 7f
mov word ptr [r14 + rbx * 8 + PLACE_tiles], 0
mov edi, ebx
call tile_send
inc dword ptr [r15 + PLAYER_game_points]
mov ebp, [r15 + PLAYER_game_points]
cmp ebp, SCORE
jae 5f
BUBBLE fair_points, num rbp
call target_move
jmp 7f
1: cmp r12d, BACK
jne 7f
cmp ebp, K_CARDS
jne 7f
cmp dword ptr [r15 + PLAYER_game_back], 0
jne 7f
movzx ebp, word ptr [r14 + rbx * 2 + PLACE_values]
mov [r14 + rbx * 8 + PLACE_tiles], bp
mov edi, ebx
call tile_send
lea ecx, [rbx + 1]
mov eax, [r15 + PLAYER_game_card]
test eax, eax
jnz 2f
mov [r15 + PLAYER_game_card], ecx
jmp 7f
2: cmp [r14 + rax * 8 + PLACE_tiles - 8], bp
je 3f
mov [r15 + PLAYER_game_back], ecx
jmp 7f
3: and dword ptr [r15 + PLAYER_game_card], 0
inc dword ptr [r15 + PLAYER_game_points]
cmp dword ptr [r15 + PLAYER_game_points], PAIRS
jb 7f
5: mov edi, 1
call game_over
jmp 7f
6: mov edi, ebx
call tile_wrench
7: clc
RET
8: stc
RET
END

FN card_close
test eax, eax
jz 1f
mov word ptr [r14 + rax * 8 + PLACE_tiles - 8], BACK
lea edi, [rax - 1]
GO tile_send
1: RET
END

FN fair_tread, rbx
cmp word ptr [r14 + rdi * 8 + PLACE_tiles], BULL
jne 9f
call game_row
jc 9f
cmp byte ptr [rcx + GAME_kind], K_TOUCH
jne 9f
mov edi, 1
call game_over
9: RET
END

FN fair_tick, rbx
EACH qword ptr [rip + online]
call game_row
jc 9f
mov rbx, rcx
test r14, r14
jz 1f
cmp dword ptr [r14 + LIVE_rule], RULE_FAIR
je 2f
1: and dword ptr [r15 + PLAYER_game], 0
jmp 9f
2: xor eax, eax
xchg eax, [r15 + PLAYER_game_back]
test eax, eax
jz 3f
call card_close
xor eax, eax
xchg eax, [r15 + PLAYER_game_card]
call card_close
3: mov eax, [r15 + PLAYER_game_ends]
sub eax, [rip + now_s]
jle 4f
xor edx, edx
mov ecx, 3
div ecx
test edx, edx
jnz 9f
call game_mess
jmp 9f
4: xor edi, edi
cmp byte ptr [rbx + GAME_kind], K_LIVE
sete dil
call game_over
9: ENDEACH
RET
END

FN game_lost
call game_row
jc 1f
call game_fill
and dword ptr [r15 + PLAYER_game], 0
TELL fair_lost
1: RET
END

FN game_over, rbx, rbp, r12
mov ebx, edi
call game_row
jc 9f
mov rbp, rcx
mov r12d, [r15 + PLAYER_game]
call game_fill
and dword ptr [r15 + PLAYER_game], 0
lea edi, [r12 * 8 + TENT_FIRST - 8 + (GROUND - 2) * WIDE]
call place_at
test ebx, ebx
jnz 1f
TELL fair_lost
9: RET
1: mov edi, 50
call dice
test eax, eax
jnz 2f
mov edi, fair_mystery_rows
call dice
AT rcx, fair_mystery
movzx edi, word ptr [rcx + rax * 2]
jmp 4f
2: mov edi, 100
call dice
xor ecx, ecx
cmp eax, 15
adc ecx, 0
cmp eax, 3
adc ecx, 0
movzx edi, word ptr [rbp + rcx * 2 + GAME_prizes]
4: mov esi, 1
call prize_give
mov rbx, [r15 + PLAYER_account]
inc dword ptr [rbx + STAT_fair_wins]
TOUCH rbx
mov eax, [rbx + STAT_fair_wins]
xor edx, edx
mov ecx, 50
div ecx
test edx, edx
jnz 5f
mov edi, FUNTIME
mov esi, 1
call prize_give
5: HEAR me, slot_win
FEAT F_FAIR
RET
END

FN between, rbx
mov ebx, edi
sub esi, edi
lea edi, [rsi + 1]
call dice
add eax, ebx
RET
END

FN ring_row
mov rdx, [r15 + PLAYER_account]
mov eax, [rdx + STAT_ring_step]
sub eax, 1
jc 1f
imul ecx, [rdx + STAT_ring_row], RING_SIZE
AT rax, ring_tasks
add rcx, rax
1: RET
END

FN ring_next, rbx, rbp
mov rbx, [r15 + PLAYER_account]
inc dword ptr [rbx + STAT_ring_step]
and dword ptr [rbx + STAT_ring_have], 0
mov edi, ring_tasks_count
call dice
mov [rbx + STAT_ring_row], eax
call ring_row
mov rbp, rcx
movzx edi, word ptr [rbp + RING_least]
movzx esi, word ptr [rbp + RING_most]
call between
mov [rbx + STAT_ring_need], eax
mov edi, ring_goods_rows
call dice
AT rcx, ring_goods
movzx eax, word ptr [rcx + rax * 2]
movzx ecx, word ptr [rbp + RING_kind]
cmp ecx, GIVE_GEMS
mov edx, GEMS
cmove eax, edx
cmp ecx, GIVE_LOCKS
mov edx, WORLD_LOCK
cmove eax, edx
mov [rbx + STAT_ring_item], eax
TOUCH rbx
RET
END

FN ring_feat, rbx
mov ebx, esi
push rdi
push rdi
call ring_row
pop rdi
pop rdi
jc 9f
cmp [rcx + RING_kind], di
jne 9f
mov eax, [rdx + STAT_ring_need]
mov ecx, [rdx + STAT_ring_have]
cmp ecx, eax
jae 9f
add ecx, ebx
cmp ecx, eax
cmova ecx, eax
mov [rdx + STAT_ring_have], ecx
TOUCH rdx
jb 9f
TELL ring_ready
9: RET
END

FN ring_page, rbx, rbp
call fair_on
jnc 1f
SHOW dlg_ring_shut
jmp 9f
1: mov rbx, [r15 + PLAYER_account]
cmp word ptr [rbx + ACCOUNT_level], RING_LEVEL
jae 2f
SHOW dlg_ring_young
jmp 9f
2: call ring_row
jnc 3f
SHOW dlg_ring_offer
jmp 5f
3: mov rbp, rcx
cmp word ptr [rbp + RING_kind], GIVE_GEMS
jb 4f
mov edx, [rbx + STAT_ring_item]
ITEM_NAME rdx
SHOW dlg_ring_bring, num [rbx + STAT_ring_step], num [rbx + STAT_ring_need], str rdx
jmp 6f
4: lea rcx, [rbp + RING_text]
FOLLOW rcx
SHOW dlg_ring_task, num [rbx + STAT_ring_step], str rax, num [rbx + STAT_ring_have], num [rbx + STAT_ring_need]
6: SHOW dlg_ring_hand
5: call ring_same
jc 9f
ITEM_NAME rax
SHOW dlg_ring_swap, str rax
9: SHOW dlg_ring_end
RET
END

FN ring_same, rbx
xor ebx, ebx
1: AT rcx, rings
movzx esi, word ptr [rcx + rbx * 2]
call bag_count
jc 2f
cmp eax, RING_SAME
jb 2f
AT rcx, rings
movzx eax, word ptr [rcx + rbx * 2]
clc
RET
2: inc ebx
cmp ebx, rings_rows
jb 1b
stc
RET
END

FN ring_pick
mov edi, rings_rows
call dice
AT rcx, rings
movzx edi, word ptr [rcx + rax * 2]
mov esi, 1
GO prize_give
END

FN on_ring, rbx, rbp
cmp word ptr [r14 + rdi * 8 + PLACE_tiles], MASTER
jne 9f
KEY button
jc 9f
movzx ebp, byte ptr [rax]
call fair_on
jc 9f
mov rbx, [r15 + PLAYER_account]
cmp word ptr [rbx + ACCOUNT_level], RING_LEVEL
jb 9f
cmp ebp, 's'
jne 1f
call ring_same
jc 9f
mov edi, eax
mov esi, -RING_SAME
call bag_change
jc 9f
GO ring_pick
1: cmp dword ptr [rbx + STAT_ring_step], 0
jne 3f
cmp ebp, 'g'
jne 9f
mov edi, TICKET
mov esi, -RING_COST
call bag_change
jnc 2f
BUBBLE ring_poor
9: RET
2: GO ring_next
3: cmp ebp, 'q'
jne 4f
and dword ptr [rbx + STAT_ring_step], 0
TOUCH rbx
TELL ring_quit
RET
4: cmp ebp, 'h'
jne 9b
call ring_row
cmp word ptr [rcx + RING_kind], GIVE_GEMS
jae 5f
mov eax, [rbx + STAT_ring_have]
cmp eax, [rbx + STAT_ring_need]
jae 6f
BUBBLE ring_later
RET
5: and dword ptr [rip + rows_used], 0
mov edi, [rbx + STAT_ring_item]
mov esi, [rbx + STAT_ring_need]
neg esi
call row_put
call rows_trade
jnc 6f
BUBBLE ring_none
RET
6: cmp dword ptr [rbx + STAT_ring_step], RING_STEPS
jae 7f
mov eax, [rbx + STAT_ring_step]
TELL ring_done, num rax
GO ring_next
7: and dword ptr [rbx + STAT_ring_step], 0
TOUCH rbx
TELL ring_won
GO ring_pick
END
