#include "core.inc"
#include "feats.inc"
#include "tables/table.inc"

.equ HENCHMAN, 2380
.equ BOOTS, 9070
.equ MASK, 7748
.equ BURGER, 4598
.equ CRIME_LASTS, 86400
.equ HANDS, 5
.equ FIGHTER_LIFE, 8
.equ LUCKY, 2446
.equ MIRROR, 2316
.equ SPEAR, 2726
.equ ATOMIC, 2628
.equ COMET, 3148
.equ STAR, 3150
.equ LUNAR, 3152
.equ NEBULA, 3154
.equ HARVEST, 3842
.equ PLAIN_CARDS, 20
.equ FIRST_FEAST, 14
.equ PADDY, 14
.equ TOP_ROGUE, 2

.equ FIRE, 0
.equ MUSCLE, 1
.equ SPARK, 2
.equ ICE, 3
.equ COSMIC, 4

.equ PICKING, 1
.equ FIGHTING, 2

STRUCT SIDE
F life
F most
F hand, HANDS*4
F rest, HANDS*4
F pick
F element
F hit
F source
F gone
F plus
F wall
F charge
F zombies
F warns
F taped
F seen
F moods, 0
F heat
F flame
F frost
F puddle
F mend
F storm
F revive
F tape
F egg
F shield
F tired
F block
F see
F moods_end, 0
ENDS
.equ MOODS, (SIDE_moods_end - SIDE_moods) / 4
.equ MOODS_SHOWN, 11

STRUCT FIGHT
F uid
F turn
F stage
F tile
F world, 8
F mask, 8
F rogue
F spare
F me, SIDE_SIZE
F foe, SIDE_SIZE
ENDS

.macro CARD id, element, rest, act
.short \id
.byte \element, \rest
LINK \act
.endm
.equ CARD_SIZE, 8
.equ CARD_element, 2
.equ CARD_rest, 3
.equ CARD_act, 4

.macro ROGUE name, talk, portrait, rank, life, prize, hand:vararg
LINK \name
LINK \talk
.short \portrait, \prize
.byte \rank, \life, 0, 0
.short \hand, 0
.endm
.equ ROGUE_SIZE, 28
.equ ROGUE_portrait, 8
.equ ROGUE_prize, 10
.equ ROGUE_rank, 12
.equ ROGUE_life, 13
.equ ROGUE_hand, 16

CONST
fight_empty: .byte 0
#include "tables/crime.inc"
.balign 4
.globl rogue_count
rogue_count: .long (summons - rogues) / ROGUE_SIZE
ranks:
LINK rank_low
LINK rank_mid
LINK rank_top
beats:
LINK beat_burn
LINK beat_smash
LINK beat_shock
LINK beat_freeze
mood_names:
LINK mood_heat
LINK mood_flame
LINK mood_frost
LINK mood_puddle
LINK mood_mend
LINK mood_storm
LINK mood_revive
LINK mood_tape
LINK mood_egg
LINK mood_shield
LINK mood_tired

ROOM fights, SLOTS*FIGHT_SIZE

FN fight_mine
imul edx, [r15 + PLAYER_index], FIGHT_SIZE
AT rax, fights
add rax, rdx
mov rcx, [r15 + PLAYER_account]
mov ecx, [rcx + ACCOUNT_id]
cmp [rax + FIGHT_uid], ecx
jne 1f
cmp [rax + FIGHT_world], r14
jne 1f
cmp [rax + FIGHT_stage], edi
je 2f
1: stc
2: RET
END

FN rogue_at
mov eax, [rbx + FIGHT_rogue]
GO rogue_row
END

FN rogue_row
imul eax, eax, ROGUE_SIZE
AT rcx, rogues
add rcx, rax
RET
END

FN rogue_name
call rogue_at
FOLLOW rcx
RET
END

FN crime_extra
movzx eax, word ptr [r14 + rbx * 2 + PLACE_values]
sub eax, 1
adc eax, 0
call rogue_row
FOLLOW rcx
mov rsi, rax
mov rdx, rdi
stosw
1: lodsb
stosb
test al, al
jnz 1b
dec rdi
lea eax, [rdi - 2]
sub eax, edx
mov [rdx], ax
xor eax, eax
stosd
stosb
RET
END

FN card_at
AT rcx, cards
lea rcx, [rcx + rax * CARD_SIZE]
RET
END

FN card_find
AT rcx, cards
xor eax, eax
1: cmp [rcx + rax * CARD_SIZE], di
je 2f
inc eax
jmp 1b
2: RET
END

FN card_name
call card_at
movzx eax, word ptr [rcx]
ITEM_NAME rax
RET
END

FN crime_here
mov eax, [rbx + FIGHT_tile]
cmp word ptr [r14 + rax * 8 + PLACE_tiles], CRIME
jne 1f
movzx ecx, word ptr [r14 + rax * 2 + PLACE_values]
dec ecx
cmp [rbx + FIGHT_rogue], ecx
je 2f
1: and dword ptr [rbx + FIGHT_stage], 0
TELL crime_gone
stc
2: RET
END

FN crime_open, rbp
mov eax, [rip + now_s]
sub eax, [r14 + rbx * 4 + PLACE_stamps]
movzx ebp, word ptr [r14 + rbx * 2 + PLACE_values]
sub ebp, 1
jb 1f
cmp ebp, [rip + rogue_count]
jae 1f
cmp eax, CRIME_LASTS
jb 2f
1: lea rbp, [r14 + rbx * 8 + PLACE_tiles]
call tile_gone
TELL crime_gone
RET
2: imul edx, [r15 + PLAYER_index], FIGHT_SIZE
AT rdi, fights
add rdi, rdx
push rdi
mov ecx, FIGHT_SIZE / 4
xor eax, eax
rep stosd
pop rdi
mov rax, [r15 + PLAYER_account]
mov eax, [rax + ACCOUNT_id]
mov [rdi + FIGHT_uid], eax
mov [rdi + FIGHT_tile], ebx
mov [rdi + FIGHT_world], r14
mov [rdi + FIGHT_rogue], ebp
mov dword ptr [rdi + FIGHT_stage], PICKING
push rbx
mov rbx, rdi
call crime_show
pop rbx
RET
END

FN crime_show, rbp, r12, r13
call page_begin
call rogue_at
mov rbp, rcx
movzx eax, byte ptr [rbp + ROGUE_rank]
AT rcx, ranks
lea rcx, [rcx + rax * 4]
FOLLOW rcx
mov r12, rax
movzx r13d, byte ptr [rbp + ROGUE_life]
call rogue_name
SHOW dlg_crime, str rax, str r12, num r13
xor ebp, ebp
xor r13d, r13d
AT r12, cards
1: movzx esi, word ptr [r12]
call bag_count
jc 3f
test eax, eax
jz 3f
inc r13d
AT rcx, fight_empty
AT rdx, frame_blue
bt [rbx + FIGHT_mask], rbp
jnc 2f
AT rcx, crime_picked
AT rdx, frame_yellow
2: movzx r8d, word ptr [r12]
SHOW dlg_crime_card, num rbp, str rcx, str rdx, num r8, num rax
3: add r12, CARD_SIZE
inc ebp
cmp ebp, cards_rows
jb 1b
test r13d, r13d
jnz 4f
SHOW dlg_crime_none
4: popcnt rax, [rbx + FIGHT_mask]
SHOW dlg_crime_end, num rax
GO page_send
END

FN on_crime, rbx, rbp, r12
mov edi, PICKING
call fight_mine
jc 9f
mov rbx, rax
KEY button
jc 9f
cmp byte ptr [rax], 'r'
jne 1f
call page_begin
SHOW dlg_crime_rules
GO page_send
1: call crime_here
jc 9f
KEY button
cmp byte ptr [rax], 'b'
jne 3f
cmp word ptr [rax + 2], 't' | 't' << 8
jne 8f
popcnt rax, [rbx + FIGHT_mask]
cmp eax, HANDS
je 2f
BUBBLE crime_cards
jmp 8f
2: call crime_begin
RET
3: KEYNUM button
jc 9f
cmp eax, cards_rows
jae 9f
mov ebp, eax
btr [rbx + FIGHT_mask], rbp
jc 8f
call card_at
movzx esi, word ptr [rcx]
call bag_count
jc 8f
popcnt rcx, [rbx + FIGHT_mask]
cmp ecx, HANDS
jae 8f
bts [rbx + FIGHT_mask], rbp
8: call crime_show
9: RET
END

FN crime_begin, rbp, r12, r13
mov rbp, [rbx + FIGHT_mask]
xor r12d, r12d
1: bsf r13, rbp
jz 3f
btr rbp, r13
mov eax, r13d
call card_at
movzx esi, word ptr [rcx]
call bag_count
jc 2f
test eax, eax
jz 2f
mov [rbx + r12 * 4 + FIGHT_me + SIDE_hand], r13d
inc r12d
jmp 1b
2: btr [rbx + FIGHT_mask], r13
call crime_show
RET
3: mov edi, BOOTS
call wearing
sbb ebp, ebp
4: dec r12d
js 6f
test ebp, ebp
jnz 5f
mov edi, 5
call dice
test eax, eax
jz 4b
5: mov eax, [rbx + r12 * 4 + FIGHT_me + SIDE_hand]
call card_at
movzx edi, word ptr [rcx]
or esi, -1
call bag_change
jmp 4b
6: call rogue_at
mov rbp, rcx
movzx eax, byte ptr [rbp + ROGUE_life]
AT r12, menaces
mov r13d, menaces_rows
call any_worn
jc 7f
sub eax, 2
7: mov [rbx + FIGHT_foe + SIDE_life], eax
mov [rbx + FIGHT_foe + SIDE_most], eax
mov eax, FIGHTER_LIFE
AT r12, stouts
mov r13d, stouts_rows
call any_worn
jc 8f
add eax, 2
8: mov [rbx + FIGHT_me + SIDE_life], eax
mov [rbx + FIGHT_me + SIDE_most], eax
xor r12d, r12d
9: movzx edi, word ptr [rbp + r12 * 2 + ROGUE_hand]
test edi, edi
jz 10f
call card_find
jmp 11f
10: mov edi, PLAIN_CARDS
call dice
11: mov [rbx + r12 * 4 + FIGHT_foe + SIDE_hand], eax
inc r12d
cmp r12d, HANDS
jb 9b
mov dword ptr [rbx + FIGHT_stage], FIGHTING
mov edi, 1 << 20
call dice
mov [rbx + FIGHT_turn], eax
call foe_plan
call page_begin
SHOW dlg_fight
call rogue_name
push rax
call rogue_at
add rcx, 4
FOLLOW rcx
pop rcx
SHOW dlg_fight_talk, str rcx, str rax
call fight_show
RET
END

FN any_worn
push rax
1: movzx edi, word ptr [r12]
call wearing
jnc 2f
add r12, 2
dec r13d
jnz 1b
stc
2: pop rax
RET
END

FN card_ready
cmp dword ptr [rdi + rax * 4 + SIDE_rest], 0
jne 9f
lea ecx, [rax + 1]
cmp [rdi + SIDE_gone], ecx
je 9f
mov eax, [rdi + rax * 4 + SIDE_hand]
call card_at
movzx eax, byte ptr [rcx + CARD_element]
cmp eax, COSMIC
je 9f
cmp dword ptr [rdi + SIDE_frost], 1
jne 1f
cmp eax, FIRE
jne 9f
1: cmp dword ptr [rdi + SIDE_tired], 1
jne 2f
cmp eax, SPARK
jne 9f
2: cmp dword ptr [rdi + SIDE_tape], 0
je 3f
cmp [rdi + SIDE_taped], eax
je 9f
3: clc
RET
9: stc
RET
END

FN foe_plan, rbp, r12
xor ebp, ebp
xor r12d, r12d
1: lea rdi, [rbx + FIGHT_foe]
mov eax, ebp
call card_ready
jc 2f
bts r12d, ebp
2: inc ebp
cmp ebp, HANDS
jb 1b
or dword ptr [rbx + FIGHT_foe + SIDE_pick], -1
popcnt edi, r12d
jz 5f
call dice
3: bsf ecx, r12d
btr r12d, ecx
dec eax
jns 3b
mov [rbx + FIGHT_foe + SIDE_pick], ecx
5: RET
END

FN side_name
lea rcx, [rbx + FIGHT_me]
cmp rcx, rdi
jne 1f
mov rax, [r15 + PLAYER_name]
RET
1: GO rogue_name
END

FN pick_name
mov eax, [rdi + SIDE_pick]
test eax, eax
js 1f
mov eax, [rdi + rax * 4 + SIDE_hand]
GO card_name
1: AT rax, fight_none
RET
END

FN side_show, rbp, r12
mov rbp, rdi
call side_name
SHOW dlg_fight_life, str rax, num [rbp+SIDE_life], num [rbp+SIDE_most]
xor r12d, r12d
1: cmp dword ptr [rbp + r12 * 4 + SIDE_moods], 0
jle 2f
AT rcx, mood_names
lea rcx, [rcx + r12 * 4]
FOLLOW rcx
SHOW dlg_fight_mood, str rax
2: inc r12d
cmp r12d, MOODS_SHOWN
jb 1b
cmp dword ptr [rbp + SIDE_wall], 0
je 3f
SHOW dlg_fight_mood, at mood_wall
3: cmp dword ptr [rbp + SIDE_charge], 0
je 4f
SHOW dlg_fight_mood, at mood_charge
4: mov eax, [rbp + SIDE_zombies]
test eax, eax
jz 5f
LINE mood_zombie, num rax
SHOW dlg_fight_mood, str rax
5: mov eax, [rbp + SIDE_warns]
test eax, eax
jz 6f
LINE mood_warn, num rax
SHOW dlg_fight_mood, str rax
6: RET
END

FN fight_show, rbp, r12
cmp dword ptr [rbx + FIGHT_me + SIDE_see], 1
jne 1f
lea rdi, [rbx + FIGHT_foe]
call pick_name
push rax
call rogue_name
pop rcx
LINE fight_see, str rax, str rcx
SHOW dlg_fight_line, str rax
1: lea rdi, [rbx + FIGHT_me]
call side_show
lea rdi, [rbx + FIGHT_foe]
call side_show
xor ebp, ebp
2: lea rdi, [rbx + FIGHT_me]
mov eax, ebp
call card_ready
AT r12, frame_blue
AT rdx, fight_empty
jnc 3f
AT r12, frame_none
AT rdx, crime_rests
3: mov ecx, [rbx + rbp * 4 + FIGHT_me + SIDE_hand]
AT rax, cards
movzx ecx, word ptr [rax + rcx * CARD_SIZE]
AT rax, fight_empty
SHOW dlg_crime_card, num rbp, str rdx, str r12, num rcx, str rax
inc ebp
cmp ebp, HANDS
jb 2b
SHOW dlg_fight_end, num [rbx+FIGHT_turn]
GO page_send
END

FN on_fight, rbx, rbp, r12
mov edi, FIGHTING
call fight_mine
jc 9f
mov rbx, rax
KEYNUM turn
jc 9f
cmp eax, [rbx + FIGHT_turn]
jne 9f
call crime_here
jc 9f
KEY button
jc 7f
KEYNUM button
jc 9f
or ebp, -1
cmp eax, HANDS
ja 9f
je 1f
mov ebp, eax
lea rdi, [rbx + FIGHT_me]
call card_ready
jc 9f
1: mov [rbx + FIGHT_me + SIDE_pick], ebp
inc dword ptr [rbx + FIGHT_turn]
call page_begin
SHOW dlg_fight
call fight_turn
cmp dword ptr [rbx + FIGHT_foe + SIDE_life], 0
jle 6f
cmp dword ptr [rbx + FIGHT_me + SIDE_life], 0
jle 5f
call foe_plan
call fight_show
RET
5: SHOW dlg_fight_lost
call page_send
FXME lost
7: call rogue_name
TELL crime_lost, str rax
and dword ptr [rbx + FIGHT_stage], 0
RET
6: call fight_over
9: RET
END

FN fight_turn, rbp, r12, r13
lea rbp, [rbx + FIGHT_me]
call side_ready
lea rbp, [rbx + FIGHT_foe]
call side_ready
lea rdi, [rbx + FIGHT_me]
lea rsi, [rbx + FIGHT_foe]
call stopped
sbb r12d, r12d
lea rdi, [rbx + FIGHT_foe]
lea rsi, [rbx + FIGHT_me]
call stopped
sbb r13d, r13d
lea rdi, [rbx + FIGHT_me]
lea rsi, [rbx + FIGHT_foe]
test r13d, r13d
jnz 1f
xchg rdi, rsi
test r12d, r12d
jnz 1f
lea rdi, [rbx + FIGHT_foe]
call pick_name
push rax
call rogue_name
push rax
lea rdi, [rbx + FIGHT_me]
call pick_name
pop rcx
pop rdx
LINE fight_both, str [r15+PLAYER_name], str rax, str rcx, str rdx
SHOW dlg_fight_line, str rax
jmp 2f
1: call stop_tell
2: push rbx
lea rbp, [rbx + FIGHT_foe]
lea rbx, [rbx + FIGHT_me]
mov eax, r12d
call side_act
xchg rbx, rbp
mov eax, r13d
call side_act
pop rbx
lea rdi, [rbx + FIGHT_me]
lea rsi, [rbx + FIGHT_foe]
call strike
lea rdi, [rbx + FIGHT_foe]
lea rsi, [rbx + FIGHT_me]
call strike
lea rdi, [rbx + FIGHT_me]
lea rsi, [rbx + FIGHT_foe]
call side_end
lea rdi, [rbx + FIGHT_foe]
lea rsi, [rbx + FIGHT_me]
call side_end
lea rdi, [rbx + FIGHT_me]
call side_fade
lea rdi, [rbx + FIGHT_foe]
GO side_fade
END

FN side_ready
and dword ptr [rbp + SIDE_hit], 0
or dword ptr [rbp + SIDE_element], -1
mov eax, [rbp + SIDE_pick]
test eax, eax
js 2f
mov eax, [rbp + rax * 4 + SIDE_hand]
call card_at
movzx eax, byte ptr [rcx + CARD_element]
cmp word ptr [rcx], LUCKY
jne 1f
mov edi, 4
call dice
1: mov [rbp + SIDE_element], eax
2: RET
END

FN has_card
mov ecx, HANDS - 1
1: mov eax, [rdi + rcx * 4 + SIDE_hand]
AT rdx, cards
cmp [rdx + rax * CARD_SIZE], si
je 2f
dec ecx
jns 1b
stc
2: RET
END

FN quarter
push rdi
push rsi
call has_card
jc 1f
mov edi, 4
call dice
cmp eax, 1
cmc
1: pop rsi
pop rdi
RET
END

FN stopped
mov eax, [rsi + SIDE_element]
mov ecx, [rdi + SIDE_element]
test eax, eax
js 2f
test ecx, ecx
js 2f
inc eax
and eax, 3
cmp eax, ecx
jne 2f
cmp ecx, FIRE
jne 1f
cmp dword ptr [rdi + SIDE_heat], 1
je 2f
1: mov esi, NEBULA
GO quarter
2: clc
RET
END

FN stop_tell, rbp, r12, r13
mov rbp, rdi
mov r12, rsi
mov eax, [rbp + SIDE_element]
AT rcx, beats
lea rcx, [rcx + rax * 4]
FOLLOW rcx
mov r13, rax
mov rdi, r12
call pick_name
push rax
mov rdi, r12
call side_name
push rax
mov rdi, rbp
call pick_name
push rax
mov rdi, rbp
call side_name
pop rcx
pop rdx
pop r8
LINE fight_stop, str rax, str rcx, str r13, str rdx, str r8
SHOW dlg_fight_line, str rax
mov rdi, rbp
mov esi, COMET
call quarter
jc 1f
inc dword ptr [r12 + SIDE_hit]
mov eax, [rbp + SIDE_element]
mov [r12 + SIDE_source], eax
1: RET
END

FN side_act, rbx, rbp, r12
mov ecx, [rbx + SIDE_pick]
test ecx, ecx
js 9f
mov r12d, [rbx + rcx * 4 + SIDE_hand]
AT rcx, cards
lea rcx, [rcx + r12 * CARD_SIZE]
test eax, eax
jz 3f
cmp word ptr [rcx], SPEAR
jne 1f
mov edi, 1
call hurt
call weary
jmp 9f
1: mov eax, [rbp + SIDE_pick]
mov eax, [rbp + rax * 4 + SIDE_hand]
AT rdx, cards
cmp word ptr [rdx + rax * CARD_SIZE], MIRROR
jne 9f
push rcx
SHOW dlg_fight_line, at fight_mirror
pop rcx
xchg rbx, rbp
3: add rcx, CARD_act
FOLLOW rcx
call rax
9: RET
END

FN hurt
mov ecx, [rbx + SIDE_element]
add edi, [rbx + SIDE_plus]
cmp ecx, SPARK
jne 1f
add edi, [rbx + SIDE_charge]
1: cmp ecx, FIRE
jne 2f
cmp dword ptr [rbx + SIDE_heat], 1
jne 2f
inc edi
2: add [rbp + SIDE_hit], edi
mov [rbp + SIDE_source], ecx
RET
END

FN strike, rbx, rbp, r12
mov rbp, rdi
mov r12, rsi
mov eax, [rbp + SIDE_hit]
test eax, eax
jz 9f
cmp dword ptr [rbp + SIDE_shield], 0
jle 1f
cmp eax, 1
je 8f
and dword ptr [rbp + SIDE_shield], 0
1: cmp dword ptr [rbp + SIDE_wall], 0
je 2f
and dword ptr [rbp + SIDE_wall], 0
cmp dword ptr [rbp + SIDE_source], SPARK
jne 8f
2: sub eax, [rbp + SIDE_block]
jle 8f
mov ecx, [rbp + SIDE_zombies]
cmp ecx, eax
cmova ecx, eax
sub [rbp + SIDE_zombies], ecx
sub eax, ecx
jz 8f
mov [rbp + SIDE_hit], eax
mov eax, [rbp + SIDE_life]
shl eax, 2
cmp eax, [rbp + SIDE_most]
ja 3f
mov rdi, rbp
mov esi, LUNAR
call quarter
jnc 8f
3: mov eax, [rbp + SIDE_hit]
sub [rbp + SIDE_life], eax
and dword ptr [r12 + SIDE_plus], 0
cmp dword ptr [rbp + SIDE_source], MUSCLE
jne 4f
and dword ptr [rbp + SIDE_storm], 0
and dword ptr [rbp + SIDE_charge], 0
4: mov rdi, rbp
call side_name
LINE fight_hit, str rax, num [rbp+SIDE_hit]
SHOW dlg_fight_line, str rax
mov eax, [rbp + SIDE_flame]
dec eax
cmp eax, 3
jae 5f
dec dword ptr [r12 + SIDE_life]
5: cmp dword ptr [rbp + SIDE_hit], 1
jbe 9f
mov rdi, rbp
mov esi, STAR
call has_card
jc 6f
dec dword ptr [r12 + SIDE_life]
6: mov rdi, r12
mov esi, HARVEST
call has_card
jc 9f
call heal
9: RET
8: mov rdi, rbp
call side_name
LINE fight_guard, str rax
SHOW dlg_fight_line, str rax
RET
END

FN heal
mov eax, [rdi + SIDE_life]
cmp eax, [rdi + SIDE_most]
jge 1f
inc dword ptr [rdi + SIDE_life]
1: RET
END

FN side_end, rbp, r12
mov rbp, rdi
mov r12, rsi
mov eax, [r12 + SIDE_storm]
dec eax
cmp eax, 2
jae 1f
dec dword ptr [rbp + SIDE_life]
1: mov eax, [r12 + SIDE_zombies]
sub [rbp + SIDE_life], eax
mov ecx, [rbp + SIDE_element]
test ecx, ecx
js 4f
cmp ecx, SPARK
jne 2f
mov eax, [rbp + SIDE_puddle]
dec eax
cmp eax, 3
jae 2f
dec dword ptr [rbp + SIDE_life]
2: mov eax, [rbp + SIDE_egg]
dec eax
cmp eax, 4
jae 4f
bt [rbp + SIDE_seen], ecx
jnc 3f
and dword ptr [rbp + SIDE_egg], 0
sub dword ptr [rbp + SIDE_life], 5
mov rdi, rbp
call side_name
LINE fight_burst, str rax
SHOW dlg_fight_line, str rax
jmp 4f
3: bts [rbp + SIDE_seen], ecx
4: cmp dword ptr [rbp + SIDE_mend], 0
jle 5f
mov rdi, rbp
call heal
5: cmp dword ptr [rbp + SIDE_life], 0
jg 6f
and dword ptr [rbp + SIDE_life], 0
cmp dword ptr [rbp + SIDE_revive], 0
jle 6f
and dword ptr [rbp + SIDE_revive], 0
inc dword ptr [rbp + SIDE_life]
mov rdi, rbp
call side_name
LINE fight_back, str rax
SHOW dlg_fight_line, str rax
6: cmp dword ptr [rbp + SIDE_warns], 3
jb 7f
and dword ptr [rbp + SIDE_life], 0
mov rdi, rbp
call side_name
LINE fight_ban, str rax
SHOW dlg_fight_line, str rax
7: RET
END

FN side_fade
mov ecx, MOODS - 1
1: cmp dword ptr [rdi + rcx * 4 + SIDE_moods], 0
jle 2f
dec dword ptr [rdi + rcx * 4 + SIDE_moods]
2: dec ecx
jns 1b
mov ecx, HANDS - 1
3: cmp dword ptr [rdi + rcx * 4 + SIDE_rest], 0
je 4f
dec dword ptr [rdi + rcx * 4 + SIDE_rest]
4: dec ecx
jns 3b
mov edx, [rdi + SIDE_pick]
test edx, edx
js 5f
mov eax, [rdi + rdx * 4 + SIDE_hand]
call card_at
movzx eax, byte ptr [rcx + CARD_rest]
mov [rdi + rdx * 4 + SIDE_rest], eax
5: RET
END

FN power_none
RET
END

FN power_one
mov edi, 1
GO hurt
END

FN power_two
mov edi, 2
GO hurt
END

FN power_three
mov edi, 3
GO hurt
END

FN power_burn
mov edi, 1
cmp dword ptr [rbp + SIDE_element], MUSCLE
jne 1f
inc edi
1: GO hurt
END

FN power_flame
mov dword ptr [rbx + SIDE_flame], 4
mov rdi, rbx
GO heal
END

FN power_melt
mov eax, [rbp + SIDE_pick]
test eax, eax
js 1f
inc eax
mov [rbp + SIDE_gone], eax
1: GO power_one
END

FN power_heat
mov dword ptr [rbx + SIDE_heat], 2
RET
END

FN power_frost
mov dword ptr [rbp + SIDE_frost], 2
RET
END

FN power_wall
mov dword ptr [rbx + SIDE_wall], 1
RET
END

FN power_puddle
mov dword ptr [rbp + SIDE_puddle], 4
RET
END

FN power_speed
mov dword ptr [rbx + SIDE_see], 2
GO power_one
END

FN power_rage
mov dword ptr [rbx + SIDE_block], 1
mov dword ptr [rbx + SIDE_plus], 1
RET
END

FN power_crush
cmp dword ptr [rbp + SIDE_element], SPARK
jne 1f
GO power_three
1: RET
END

FN power_mend
mov dword ptr [rbx + SIDE_mend], 2
RET
END

FN power_storm
mov dword ptr [rbx + SIDE_storm], 3
RET
END

FN power_charge
mov dword ptr [rbx + SIDE_charge], 1
RET
END

FN power_revive
mov dword ptr [rbx + SIDE_revive], 4
RET
END

FN power_ban
inc dword ptr [rbp + SIDE_warns]
RET
END

FN power_zombie
inc dword ptr [rbx + SIDE_zombies]
RET
END

FN power_tape
mov eax, [rbp + SIDE_element]
test eax, eax
js 1f
mov [rbp + SIDE_taped], eax
mov dword ptr [rbp + SIDE_tape], 4
1: RET
END

FN power_egg
mov dword ptr [rbp + SIDE_egg], 5
and dword ptr [rbp + SIDE_seen], 0
RET
END

FN power_luck
mov edi, 5
call dice
push rax
LINE fight_luck, num rax
SHOW dlg_fight_line, str rax
pop rdi
test edi, edi
jz 1f
GO hurt
1: RET
END

FN power_shield
mov dword ptr [rbx + SIDE_shield], 5
RET
END

FN power_spear
call power_three
GO weary
END

FN weary
mov dword ptr [rbx + SIDE_tired], 2
RET
END

FN power_atomic
call power_one
1: mov edi, HANDS
call dice
mov eax, [rbx + rax * 4 + SIDE_hand]
call card_at
cmp word ptr [rcx], ATOMIC
je 2f
add rcx, CARD_act
FOLLOW rcx
GO rax
2: RET
END

FN fight_over, rbp, r12, r13
SHOW dlg_fight_won
call page_send
FXME won
and dword ptr [rbx + FIGHT_stage], 0
call rogue_name
TELL_WORLD crime_won, str [r15+PLAYER_name], str rax
call rogue_at
mov rbp, rcx
mov r12d, [rbx + FIGHT_rogue]
push rbx
mov ebx, [rbx + FIGHT_tile]
push rbp
lea rbp, [r14 + rbx * 8 + PLACE_tiles]
call tile_gone
pop rbp
pop rbx
mov rax, [r15 + PLAYER_account]
inc dword ptr [rax + STAT_crimes]
TOUCH rax
FEAT F_VILLAIN, 1, r12d
FEAT F_DUEL
mov edi, CRIME
cmp r12d, FIRST_FEAST
jb 1f
lea edi, [r12 + 0x7100]
1: call crime_pull
mov edi, 5
call dice
test eax, eax
jnz 2f
mov edi, HENCHMAN
call crime_give
2: mov edi, 6
call dice
test eax, eax
jnz 3f
movzx edi, word ptr [rbp + ROGUE_portrait]
call crime_give
3: mov edi, 4
call dice
test eax, eax
jnz 5f
movzx edi, word ptr [rbp + ROGUE_prize]
test edi, edi
jnz 4f
mov edi, 2292
call crime_pull
jmp 5f
4: call crime_give
5: mov edi, BURGER
call buff_has
jc 6f
mov edi, GEM_ITEM
mov esi, 100
call crime_hand
6: movzx r13d, byte ptr [rbp + ROGUE_rank]
inc r13d
imul r13d, r13d, 25
mov edi, MASK
call wearing
jc 7f
add r13d, 200
7: mov edi, r13d
GO xp_give
END

FN crime_pull
call pull
GO crime_hand
END

FN crime_give
mov esi, 1
GO crime_hand
END

FN crime_hand, rbx, rbp
mov ebx, edi
mov ebp, esi
call bag_give
ITEM_NAME rbx
TELL crime_prize, num rbp, str rbx
RET
END

.equ SCATTER, 7919

FN spot_solid, rbx, rbp
mov ebp, [r14 + PLACE_count]
sub ebp, [r14 + PLACE_wide]
mov edi, ebp
call dice
mov ebx, ebp
1: cmp word ptr [r14 + rax * 8 + PLACE_tiles], 0
jne 2f
mov ecx, eax
add ecx, [r14 + PLACE_wide]
movzx ecx, word ptr [r14 + rcx * 8 + PLACE_tiles]
ITEM_AT rcx
cmp byte ptr [rcx + ITEM_solid], 1
je 3f
2: add eax, SCATTER
xor edx, edx
div ebp
mov eax, edx
dec ebx
jnz 1b
stc
3: RET
END

FN crime_put, rbx, rbp, r12
mov r12d, edi
call spot_solid
jnc 3f
RET
3: mov ebx, eax
lea rbp, [r14 + rbx * 8 + PLACE_tiles]
mov word ptr [rbp], CRIME
and word ptr [rbp + TILE_flags], TILE_STAYS
and dword ptr [r14 + rbx * 4 + LIVE_hits], 0
lea eax, [r12 + 1]
mov [r14 + rbx * 2 + PLACE_values], ax
mov eax, [rip + now_s]
mov [r14 + rbx * 4 + PLACE_stamps], eax
TOUCH r14
mov edi, ebx
call tile_send
mov eax, r12d
call rogue_row
FOLLOW rcx
TELL_WORLD crime_comes, str rax
clc
RET
END

FN rogue_draw
mov edi, 10
call dice
mov edx, eax
mov edi, 4
cmp edx, 7
jb 1f
cmp edx, 9
jb 2f
mov edi, 5
call dice
add eax, 8
RET
1: GO dice
2: call dice
add eax, 4
RET
END

FN use_crime, rbp
call tile_mine
jc 9f
mov ebp, 1
cmp r12d, HENCHMAN
je 1f
mov ebp, 4
mov edi, 100
call dice
test eax, eax
jnz 1f
mov edi, PADDY
call crime_put
jc 8f
dec ebp
1: call rogue_draw
mov edi, eax
call crime_put
jc 7f
dec ebp
jnz 1b
clc
RET
7: cmp r12d, HENCHMAN
je 8f
cmp ebp, 4
jb 6f
8: BUBBLE crime_room
stc
9: RET
6: clc
RET
END

FN use_rogue
call tile_mine
jc 9f
AT rcx, summons
1: cmp [rcx], r12w
je 2f
add rcx, 4
jmp 1b
2: movzx edi, word ptr [rcx + 2]
call crime_put
jnc 9f
BUBBLE crime_room
stc
9: RET
END
