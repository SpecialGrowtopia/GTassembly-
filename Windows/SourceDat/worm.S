#include "core.inc"
#include "feats.inc"
#include "button.inc"
#include "drop.inc"
#include "worm.inc"
#include "tables/table.inc"

.equ WORM_GROWN, 2 * DAY
.equ WORM_OLD, 15 * DAY
.equ WORM_LIFE, 20 * DAY
.equ SILK_MOST, 10
.equ TOY_BREAKS, 20
.equ WORM, 3316
.equ WORMS, 40
.equ DYE_ROW, 12
.equ LEASH, 3628
.equ GRUEL, 4410
.equ BUCKET, 822
.equ TOY, 3410
.equ TANK, 3004
.equ POOL_PORT, 3002
.equ TRAINED_ROW, 20
.equ OIL_SLICK, 7158
.equ LEVELS, 10
.equ FLAKES_XP, 50
.equ FLAKES_TIME, 7200
.equ CHUNK_TIME, FLAKES_TIME / FLAKES_XP

CONST
.balign 4
#include "tables/worms.inc"

ROOM beast, BEAST_SIZE, 8

FN beast_note
movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
ITEM_AT rax
movzx esi, byte ptr [rax + ITEM_kind]
mov edi, ebx
RET
END

FN beast_load
call beast_note
call note_get
GO beast_take
END

FN beast_take
AT rdi, beast
mov ecx, BEAST_SIZE / 4
jc 1f
lea rsi, [rax + NOTE_SIZE]
rep movsd
GO beast_settle
1: mov r8, rdi
xor eax, eax
rep stosd
cmp word ptr [r14 + rbx * 8 + PLACE_tiles], PORT
stc
je 2f
mov eax, [r14 + rbx * 4 + PLACE_stamps]
mov [r8 + BEAST_born], eax
add eax, DAY
mov [r8 + BEAST_fed], eax
mov [r8 + BEAST_wet], eax
or dword ptr [r8 + BEAST_tint], -1
GO beast_settle
2: RET
END

FN beast_save
call beast_settle
call beast_note
mov edx, BEAST_SIZE
call note_put
jc 1f
mov rdi, rax
AT rsi, beast
mov ecx, BEAST_SIZE / 4
rep movsd
mov edi, ebx
call tile_saved
clc
1: RET
END

FN beast_settle
AT r8, beast
cmp byte ptr [r8 + BEAST_dead], 0
jne 9f
mov r9d, [rip + now_s]
mov eax, [r8 + BEAST_fed]
mov edx, [r8 + BEAST_wet]
mov esi, DEAD_HUNGER
cmp word ptr [r8 + BEAST_item], 0
je 1f
or edx, -1
1: cmp edx, eax
jae 2f
xchg eax, edx
mov esi, DEAD_THIRST
2: mov ecx, [r8 + BEAST_ill]
test ecx, ecx
jnz 4f
lea ecx, [rax + DAY]
cmp ecx, r9d
jbe 4f
xor ecx, ecx
4: mov [r8 + BEAST_ill], ecx
add eax, 2 * DAY
cmp edx, eax
mov edi, DEAD_NEGLECT
cmovbe esi, edi
jrcxz 5f
add ecx, 2 * DAY
cmp ecx, eax
jae 5f
mov eax, ecx
mov esi, DEAD_ILL
5: cmp word ptr [r8 + BEAST_item], 0
jne 6f
mov ecx, [r8 + BEAST_born]
add ecx, WORM_LIFE
cmp ecx, eax
jae 6f
mov eax, ecx
mov esi, DEAD_AGE
6: cmp eax, r9d
ja 9f
mov [r8 + BEAST_dead], sil
9: clc
RET
END

FN beast_alive
AT r8, beast
AT rsi, beast_is_dead
cmp byte ptr [r8 + BEAST_dead], 1
cmc
RET
END

FN beast_state, rbx, rbp
AT rbx, beast
movzx ecx, byte ptr [rbx + BEAST_dead]
jrcxz 1f
AT rdx, deaths
lea rcx, [rdx + rcx * 4 - 4]
FOLLOW rcx
SHOW dlg_beast_dead, str rax
RET
1: xor ebp, ebp
AT rcx, beast_ill
cmp dword ptr [rbx + BEAST_ill], 0
je 2f
call 6f
2: mov eax, [rbx + BEAST_fed]
AT rcx, beast_hungry
AT rdx, beast_stuffed
call 5f
cmp word ptr [rbx + BEAST_item], 0
jne 3f
mov eax, [rbx + BEAST_wet]
AT rcx, worm_thirsty
AT rdx, worm_bloated
call 5f
call worm_ready
jc 3f
AT rcx, worm_silky
call 6f
3: test ebp, ebp
jnz 4f
AT rcx, beast_fine
call 6f
4: RET
5: sub eax, [rip + now_s]
jle 6f
cmp eax, DAY
jle 7f
mov rcx, rdx
6: SHOW dlg_op_line, str rcx
inc ebp
7: BACK
END

FN beast_give
call beast_alive
jc 9f
mov ecx, [rip + now_s]
mov eax, [r8 + rdx]
sub eax, ecx
AT rsi, beast_stuffed
AT r9, worm_bloated
cmp edx, BEAST_wet
cmove rsi, r9
cmp eax, DAY
stc
jg 9f
xor r9d, r9d
test eax, eax
cmovs eax, r9d
add eax, edi
add eax, ecx
mov [r8 + rdx], eax
clc
9: RET
END

FN beast_wake
call beast_alive
cmc
AT rsi, beast_lives
jc 1f
mov eax, [rip + now_s]
mov byte ptr [r8 + BEAST_dead], 0
and dword ptr [r8 + BEAST_ill], 0
mov [r8 + BEAST_fed], eax
mov [r8 + BEAST_wet], eax
1: RET
END

FN beast_care, r13
mov r13, rax
call tile_mine
jc 9f
call beast_load
AT rsi, port_empty
jc 8f
call r13
jc 8f
call beast_save
jc 9f
mov edi, r12d
or esi, -1
call bag_change
cmp r12d, BUCKET
jne 7f
FX water
jmp 9f
7: cmp r12d, TOY
je 6f
HEAR seen, eat
jmp 9f
6: FX hug
jmp 9f
8: GO feed_no
9: clc
RET
END

FN dye_of
movd xmm0, dword ptr [rip + beast + BEAST_tint]
AT rcx, dyes
AT r8, dyes_end
or edx, -1
1: movd xmm1, dword ptr [rcx]
psadbw xmm1, xmm0
movd esi, xmm1
cmp esi, edx
jae 2f
mov edx, esi
mov rax, rcx
2: add rcx, DYE_ROW
cmp rcx, r8
jb 1b
RET
END

FN worm_ready
call beast_alive
jc 1f
cmp dword ptr [r8 + BEAST_ill], 1
cmc
jc 1f
mov ecx, [rip + now_s]
mov eax, ecx
sub eax, [r8 + BEAST_silk]
cmp eax, DAY
jb 1f
sub ecx, [r8 + BEAST_born]
cmp ecx, WORM_GROWN
jb 1f
mov edi, SILK_MOST
mov eax, SILK_MOST / 2
cmp ecx, WORM_OLD
cmovae edi, eax
clc
1: RET
END

FN worm_hit, rbp
call beast_load
call worm_ready
jc 9f
call dice
lea ebp, [rax + 1]
xor ecx, ecx
xchg cl, [rip + beast + BEAST_size]
mov eax, SILK_MOST
test ecx, ecx
cmovnz ebp, eax
mov edi, 1
call drops_room
jc 9f
mov eax, [rip + now_s]
mov [rip + beast + BEAST_silk], eax
call beast_save
jc 9f
call dye_of
movzx edi, word ptr [rax + 4]
mov esi, ebp
mov edx, ebx
call drop_tile
9: RET
END

FN feed_worm
lea eax, [r12 - LEASH]
test eax, ~2
jz 2f
mov edi, r12d
AT rsi, worm_cares
AT rdx, worm_cares_end
call link_find
lea rcx, [rax + 4]
jc 1f
FOLLOW rcx
GO beast_care
1: mov ecx, r12d
ITEM_AT rcx
cmp byte ptr [rcx + ITEM_kind], IS_USED
stc
jne 9f
AT rax, worm_eat
GO beast_care
2: call tile_mine
cmc
jnc 9f
call beast_load
GO worm_tame
9: RET
END

FN worm_tame, rbp
call beast_alive
jc 8f
AT rsi, worm_young
mov eax, [rip + now_s]
sub eax, [r8 + BEAST_born]
cmp eax, WORM_GROWN
jb 8f
call dye_of
lea ecx, [r12 - LEASH]
movzx edi, word ptr [rax + rcx + 6]
mov esi, 1
call row_put
mov edi, r12d
or esi, -1
call row_put
call rows_trade
jc 9f
mov edi, ebx
call note_clear
lea rbp, [r14 + rbx * 8 + PLACE_tiles]
xor eax, eax
call tile_wipe
mov edi, ebx
call tile_send
FX hug
jmp 9f
8: BUBBLE
9: clc
RET
END

FN worm_drink
mov edi, DAY
mov edx, BEAST_wet
GO beast_give
END

FN worm_eat
mov edi, DAY
mov edx, BEAST_fed
call beast_give
jc 1f
cmp r12d, GRUEL
je 1f
mov ecx, r12d
or ecx, 1
AT rax, tints
mov ecx, [rax + rcx * 4]
cmp ecx, -1
je 1f
movd xmm0, dword ptr [r8 + BEAST_tint]
movd xmm1, ecx
pavgb xmm1, xmm0
pavgb xmm0, xmm1
movd dword ptr [r8 + BEAST_tint], xmm0
clc
1: RET
END

FN worm_sick
call worm_eat
jc 1f
mov eax, [rip + now_s]
mov [r8 + BEAST_ill], eax
1: RET
END

FN worm_charge
call worm_eat
jc 1f
mov byte ptr [r8 + BEAST_size], 1
1: RET
END

FN worm_play
call beast_alive
jc 1f
mov edi, TOY_BREAKS
call dice
AT rsi, worm_dance
cmp eax, 1
cmc
jc 1f
BUBBLE worm_broke
clc
1: RET
END

FN worm_soul
call beast_wake
jc 1f
mov [r8 + BEAST_silk], eax
sub eax, WORM_GROWN
mov [r8 + BEAST_born], eax
clc
1: RET
END

FN worm_page
call beast_load
call dye_of
movzx ecx, word ptr [rax + 4]
ITEM_NAME rcx
mov eax, [rip + now_s]
sub eax, [rip + beast + BEAST_born]
xor edx, edx
mov esi, DAY
div esi
SHOW dlg_worm, num rax, str rcx
call beast_state
SHOW dlg_worm_end, at beast + BEAST_name
RET
END

FN on_worm, rbx, rbp, r12
mov ebx, edi
call tile_mine
jc 9f
KEYTEXT name, WORM_NAME
mov rbp, rax
mov r12d, ecx
call beast_load
mov rsi, rbp
mov ecx, r12d
AT rdi, beast + BEAST_name
rep movsb
mov byte ptr [rdi], 0
call beast_save
9: RET
END

FN worm_extra
push rdi
cmp rbp, 1
mov rax, rbp
call beast_take
pop rdi
AT rdx, beast
mov r9d, [rip + now_s]
movzx r10d, byte ptr [rdx + BEAST_dead]
xor r11d, r11d
test r10d, r10d
setnz al
stosb
push rdi
add rdi, 2
lea rsi, [rdx + BEAST_name]
or ecx, -1
1: inc ecx
lodsb
stosb
test al, al
jnz 1b
dec rdi
pop rsi
mov [rsi], cx
mov eax, r9d
sub eax, [rdx + BEAST_born]
stosd
xor eax, eax
stosq
mov ecx, [rdx + BEAST_fed]
sub ecx, r9d
cmovs ecx, r11d
cmp ecx, DAY
setle al
test r10d, r10d
cmovnz eax, r11d
stosb
mov eax, ecx
stosd
mov eax, [rdx + BEAST_wet]
sub eax, r9d
cmovs eax, r11d
stosd
mov eax, [rdx + BEAST_tint]
stosd
sub r9d, [rdx + BEAST_ill]
cmp dword ptr [rdx + BEAST_ill], 0
cmovne r11d, r9d
mov eax, r11d
stosd
RET
END

FN port_spot
cmp r12d, WORM
jne 3f
AT rsi, worm_crowd
mov ecx, [r14 + PLACE_count]
lea rdi, [r14 + PLACE_tiles]
xor eax, eax
2: xor edx, edx
cmp word ptr [rdi], WORM
sete dl
add eax, edx
add rdi, 8
dec ecx
jnz 2b
cmp eax, WORMS
jb 1f
BUBBLE
clc
RET
3: cmp r12d, PORT
je 4f
cmp r12d, POOL_PORT
stc
jne 1f
4: cmp word ptr [rbp + TILE_back], TANK
stc
je 1f
BUBBLE port_tank
clc
1: RET
END

FN port_rank
AT rcx, port_steps
xor eax, eax
1: movzx edx, word ptr [rcx + rax * 2]
inc eax
cmp edi, edx
jb 2f
cmp eax, LEVELS
jb 1b
2: RET
END

FN trained_of
AT rax, trained
mov ecx, trained_rows
1: cmp [rax], di
je 2f
add rax, TRAINED_ROW
dec ecx
jnz 1b
stc
2: RET
END

FN feed_port, rbp
mov edi, r12d
AT rsi, port_cares
AT rdx, port_cares_end
call link_find
jc 1f
lea rcx, [rax + 4]
FOLLOW rcx
GO beast_care
1: mov ecx, r12d
ITEM_AT rcx
cmp byte ptr [rcx + ITEM_kind], IS_FISH
je 2f
cmp r12d, OIL_SLICK
stc
jne 9f
2: call tile_mine
jc 7f
mov esi, r12d
call bag_count
jc 7f
mov ebp, eax
call beast_load
jc 4f
movzx edi, word ptr [rip + beast + BEAST_item]
call trained_of
AT rsi, port_dislikes
jc 8f
mov ecx, 3
3: cmp [rax + 8], r12w
je 5f
add rax, 4
dec ecx
jnz 3b
jmp 8f
4: mov edi, r12d
call trained_of
AT rsi, port_other
jc 8f
call fish_of
AT rsi, port_perfect
cmp bp, [rax + 4]
jb 8f
AT r8, beast
mov [r8 + BEAST_item], r12w
mov [r8 + BEAST_size], bpl
mov eax, [rip + now_s]
mov [r8 + BEAST_fed], eax
jmp 6f
5: mov ecx, 1
cmp r12d, OIL_SLICK
cmove ebp, ecx
movzx eax, word ptr [rax + 10]
imul eax, ebp
add eax, 99
xor edx, edx
mov ecx, 100
div ecx
call port_feed
jc 8f
6: call beast_save
jc 7f
mov edi, r12d
mov esi, ebp
neg esi
call bag_change
jmp 7f
8: BUBBLE
7: clc
9: RET
END

FN port_chunk
mov eax, 1
GO port_feed
END

FN port_flakes
mov eax, FLAKES_XP
GO port_feed
END

FN port_feed, rbx, rbp
mov ebp, eax
call beast_alive
jc 9f
mov ebx, [r8 + BEAST_exp]
AT rsi, port_done
cmp ebx, PORT_XP
cmc
jc 9f
AT rsi, port_ill
cmp dword ptr [r8 + BEAST_ill], 1
cmc
jc 9f
imul edi, ebp, CHUNK_TIME
mov eax, DAY
cmp edi, eax
cmova edi, eax
mov edx, BEAST_fed
call beast_give
jc 9f
add ebp, ebx
mov eax, PORT_XP
cmp ebp, eax
cmova ebp, eax
mov [r8 + BEAST_exp], ebp
mov edi, ebx
call port_rank
mov ebx, eax
mov edi, ebp
call port_rank
cmp eax, ebx
je 9f
movzx ecx, word ptr [r8 + BEAST_item]
ITEM_NAME rcx
BUBBLE port_level, str rcx, num rax
FX grown
clc
9: RET
END

FN beast_cure
call beast_alive
jc 1f
AT rsi, port_well
cmp dword ptr [r8 + BEAST_ill], 1
jc 1f
and dword ptr [r8 + BEAST_ill], 0
movd xmm0, dword ptr [rip + now_s]
pshufd xmm0, xmm0, 0
movq xmm1, qword ptr [r8 + BEAST_fed]
pmaxud xmm0, xmm1
movq qword ptr [r8 + BEAST_fed], xmm0
clc
1: RET
END

FN port_page, rbp, r12
call beast_load
jc 4f
AT rbp, beast
mov edi, [rbp + BEAST_exp]
call port_rank
movzx ecx, word ptr [rbp + BEAST_item]
mov edx, ecx
ITEM_NAME rdx
movzx r8d, byte ptr [rbp + BEAST_size]
SHOW dlg_port, str rdx, num rcx, num rax, num [rbp + BEAST_exp], num r8
call beast_state
AT rcx, port_take
AT rax, port_claim
cmp dword ptr [rbp + BEAST_exp], PORT_XP
cmovae rcx, rax
AT rax, port_toss
cmp byte ptr [rbp + BEAST_dead], 0
cmovne rcx, rax
SHOW dlg_button, num 1, str rcx
AT rbp, port_cares
mov r12d, (port_cares_end - port_cares) / 8
3: mov edi, [rbp]
mov esi, 1
call port_offer
add rbp, 8
dec r12d
jnz 3b
movzx edi, word ptr [rip + beast + BEAST_item]
call trained_of
jc 7f
lea rbp, [rax + 8]
mov r12d, 3
5: movzx edi, word ptr [rbp]
mov esi, 1
call port_offer
add rbp, 4
dec r12d
jnz 5b
jmp 7f
4: SHOW dlg_port_none
AT rbp, trained
mov r12d, trained_rows
6: movzx edi, word ptr [rbp]
call fish_of
movzx esi, word ptr [rax + 4]
call port_offer
add rbp, TRAINED_ROW
dec r12d
jnz 6b
7: SHOW dlg_port_end
RET
END

FN port_offer, rbx, rbp
mov ebx, edi
mov ebp, esi
mov esi, edi
call bag_count
jc 1f
cmp eax, ebp
jb 1f
mov eax, ebx
ITEM_NAME rax
SHOW dlg_button, num rbx, str rax
1: RET
END

FN on_port, rbx, rbp, r12
mov ebx, edi
KEYNUM button
jc 9f
mov r12d, eax
call tile_mine
jc 9f
cmp r12d, 1
je 1f
cmp r12d, [rip + item_count]
jae 9f
mov esi, r12d
call bag_count
jc 9f
call feed_port
jc 9f
jmp 8f
1: call beast_load
jc 9f
AT r8, beast
cmp byte ptr [r8 + BEAST_dead], 0
jne 4f
movzx edi, word ptr [r8 + BEAST_item]
movzx esi, byte ptr [r8 + BEAST_size]
cmp dword ptr [r8 + BEAST_exp], PORT_XP
jb 3f
call trained_of
jc 9f
mov rbp, rax
2: mov edi, 3
call dice
movzx edi, word ptr [rbp + rax * 2 + 2]
test edi, edi
jz 2b
mov esi, 1
3: call row_put
call rows_trade
jc 9f
AT r8, beast
cmp dword ptr [r8 + BEAST_exp], PORT_XP
jb 4f
FEAT F_FISH
4: mov edi, ebx
call note_clear
mov edi, ebx
call tile_saved
8: call tile_page
call port_page
GO page_send
9: RET
END

FN port_extra
lea rdi, [rdi + 35]
test rbp, rbp
jz 1f
push rdi
lea rsi, [rbp + NOTE_SIZE]
movzx eax, byte ptr [rsi + BEAST_size]
mov [rdi - 35], eax
movzx eax, word ptr [rsi + BEAST_item]
mov [rdi - 29], eax
mov edi, [rsi + BEAST_exp]
call port_rank
mov edx, edi
pop rdi
mov [rdi - 25], edx
mov [rdi - 13], eax
1: RET
END
