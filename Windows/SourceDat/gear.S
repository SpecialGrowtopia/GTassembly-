#include "core.inc"
#include "button.inc"
#include "tables/table.inc"

.equ OBELISK, 974
.equ SOLAR, 3078
.equ ENGINE, 3558
.equ STEAM_LAMP, 3770
.equ DEATHTRAP, 6154
.equ LAMP_LIFE, 15
.equ LAMPS_NEEDED, 7
.equ TRAP_EVERY, 3
.equ TRAPS_MOST, 64
.equ SUN_FULL, 86400
.equ HOWLER, 4344
.equ TRICKSTER, 8020
.equ AUTO_GEMS, 8000
.equ GAIA, 6950
.equ ORGANIC, 6954
.equ ORGANIC_MOST, 3000
.equ AUTOS_MOST, 10
.equ HARVESTS, 2
.equ BREAKS, 1

ROOM auto_dried, 4

FN jams_count
xor eax, eax
mov [r14 + LIVE_give], rax
mov [r14 + LIVE_dry], rax
mov [r14 + LIVE_hearts], eax
mov r8, [rip + items]
lea rsi, [r14 + PLACE_tiles]
mov ecx, [r14 + PLACE_count]
1: movzx edx, word ptr [rsi]
test edx, edx
jz 3f
shl edx, ITEM_SHIFT
movzx edx, word ptr [r8 + rdx + ITEM_mods]
test edx, edx
jz 3f
cmp edx, JAM_XENO
jae 4f
5: test byte ptr [rsi + TILE_flags], TILE_ON
jnz 2f
and edx, JAM_ALWAYS
2: or eax, edx
3: add rsi, 8
dec ecx
jnz 1b
mov [r14 + LIVE_jam_next], eax
cmp dword ptr [r14 + LIVE_jam_left], 0
je 8f
mov ecx, [r14 + LIVE_jams]
xor ecx, eax
and ecx, JAM_BALLOON
xor eax, ecx
8: mov [r14 + LIVE_jams], eax
RET
4: je 6f
cmp edx, JAM_HEART
je 7f
cmp edx, JAM_CAMERA
jne 5b
inc dword ptr [r14 + LIVE_cams]
jmp 3b
6: call xeno_count
jmp 3b
7: inc dword ptr [r14 + LIVE_hearts]
jmp 3b
END

FN worlds_each, rbx
mov rbx, rdi
EACH qword ptr [rip + online]
test r14, r14
jz 1f
bsf rax, [r14 + LIVE_present]
cmp eax, [r15 + PLAYER_index]
jne 1f
call rbx
1: ENDEACH
RET
END

FN gear_tick
AT rdi, gear_world
GO worlds_each
END

FN gear_world, rbx, rbp, r12
call ovens_tick
mov r12d, [r14 + LIVE_jams]
test r12d, JAM_BID
jz 1f
call bids_end
1: mov eax, [rip + now_s]
xor edx, edx
mov ecx, TRAP_EVERY
div ecx
cmp edx, 1
sbb ebp, ebp
and ebp, DEATHTRAP
test r12d, JAM_LAMP | JAM_TRAP | JAM_ENGINE
jz 9f
xor ebx, ebx
mov r12d, TRAPS_MOST
2: movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
test eax, eax
jz 5f
cmp eax, ebp
jne 3f
dec r12d
js 5f
jmp 4f
3: cmp eax, ENGINE
je 6f
cmp eax, STEAM_LAMP
je 7f
cmp eax, HOWLER
je 8f
cmp eax, TRICKSTER
je 8f
cmp eax, OBELISK
jne 5f
7: test byte ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], TILE_ON
jz 5f
mov ecx, [rip + now_s]
sub ecx, [r14 + rbx * 4 + PLACE_stamps]
cmp ecx, LAMP_LIFE
jb 5f
4: xor word ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], TILE_ON
mov edi, ebx
call tile_send
5: inc ebx
cmp ebx, [r14 + PLACE_count]
jb 2b
GO jams_count
6: mov edi, ebx
call engine_run
jmp 5b
8: mov edi, ebx
call howl_fire
jmp 5b
9: RET
END

FN lamp_hit
or word ptr [rbp + TILE_flags], TILE_ON
or dword ptr [r14 + LIVE_jams], JAM_LAMP
mov eax, [rip + now_s]
mov [r14 + rbx * 4 + PLACE_stamps], eax
xor eax, eax
RET
END

FN lamps_lit
lea rsi, [r14 + PLACE_tiles]
mov ecx, [r14 + PLACE_count]
xor eax, eax
1: cmp word ptr [rsi], OBELISK
jne 2f
bt dword ptr [rsi + TILE_flags], 6
adc eax, 0
2: add rsi, 8
dec ecx
jnz 1b
cmp eax, LAMPS_NEEDED
jae 3f
BUBBLE sungate_dark, num rax, num LAMPS_NEEDED
stc
3: RET
END

FN sun_feed
test dword ptr [r14 + LIVE_jams], JAM_SUN
jz 9f
xor ecx, ecx
mov eax, [rip + now_s]
1: cmp word ptr [r14 + rcx * 8 + PLACE_tiles], SOLAR
jne 2f
mov edx, eax
sub edx, [r14 + rcx * 4 + PLACE_stamps]
cmp edx, SUN_FULL
jae 3f
2: inc ecx
cmp ecx, [r14 + PLACE_count]
jb 1b
9: RET
3: mov [r14 + rcx * 4 + PLACE_stamps], eax
mov edi, ecx
call tile_send
mov ecx, r12d
ITEM_AT rcx
mov eax, [rcx + ITEM_grow]
shr eax, 2
sub [r14 + rbx * 4 + PLACE_stamps], eax
RET
END

FN auto_modes
movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
ITEM_AT rax
movzx eax, byte ptr [rax + ITEM_kind]
sub eax, 0x7A
lea ecx, [rax - 1]
cmp ecx, HARVESTS | BREAKS
cmc
RET
END

FN auto_note
mov edi, ebx
mov esi, NOTE_AUTO
GO note_get
END

FN auto_stock
mov edi, ebx
mov esi, NOTE_MAGNET
GO note_get
END

FN auto_page, rbp, r12
call auto_note
jnc 1f
SHOW dlg_auto, num 0, sum AUTO_GEMS
SHOW dlg_auto_none
SHOW dlg_auto_pick
SHOW dlg_auto_end, num 1
RET
1: mov rbp, rax
SHOW dlg_auto, sum [rbp+AUTONOTE_gems], sum AUTO_GEMS
movzx eax, word ptr [rbp + AUTONOTE_item]
test eax, eax
jz 2f
ITEM_NAME rax
SHOW dlg_auto_target, str rax
jmp 3f
2: SHOW dlg_auto_none
3: SHOW dlg_auto_pick
call auto_stock
jc 4f
movzx r12d, word ptr [rax + MAGNETNOTE_count]
movzx ecx, word ptr [rax + MAGNETNOTE_item]
movzx edx, word ptr [rax + MAGNETNOTE_most]
ITEM_NAME rcx
SHOW dlg_auto_kept, sum r12, sum rdx, str rcx
test r12d, r12d
jz 4f
SHOW dlg_auto_take
4: movzx eax, word ptr [rbp + AUTONOTE_on]
SHOW dlg_auto_end, num rax
RET
END

FN auto_keep
cmp word ptr [r14 + rbx * 8 + PLACE_tiles], ORGANIC
jne 1f
call auto_stock
jnc 2f
mov edi, ebx
mov esi, NOTE_MAGNET
mov edx, MAGNETNOTE_SIZE - NOTE_SIZE
call note_add
jc 1f
sub rax, NOTE_SIZE
mov word ptr [rax + MAGNETNOTE_most], ORGANIC_MOST
2: mov ecx, r12d
and ecx, ~1
mov [rax + MAGNETNOTE_item], cx
1: RET
END

FN auto_refund
call auto_note
jc 1f
mov esi, [rax + AUTONOTE_gems]
test esi, esi
jz 1f
mov edi, GEM_ITEM
GO bag_change
1: RET
END

FN auto_takes, rbx, r12, r13
mov r12d, edi
call auto_modes
jc 8f
mov r13, r12
ITEM_AT r13
movzx ecx, byte ptr [r13 + ITEM_kind]
cmp ecx, IS_SEED
jne 1f
test al, HARVESTS
jz 8f
RET
1: test al, BREAKS
jz 8f
cmp ecx, 2
jbe 8f
cmp ecx, IS_LOCK
je 8f
cmp ecx, IS_MAIN_DOOR
je 8f
cmp ecx, IS_STRONG
je 8f
cmp ecx, IS_CLOTHES
je 8f
cmp ecx, IS_USED
je 8f
bt dword ptr [rip + holders], ecx
jc 8f
test byte ptr [r13 + ITEM_class], 2
jnz 8f
cmp word ptr [r13 + ITEM_mods], 0
jne 8f
mov edi, r12d
call prize_find
cmc
RET
8: stc
RET
END

FN on_gear, rbx, rbp, r12, r13
mov ebx, edi
call tile_mine
jc 9f
call auto_modes
jc 9f
call auto_note
mov rbp, rax
jnc 1f
mov edi, ebx
mov esi, NOTE_AUTO
mov edx, AUTONOTE_SIZE - NOTE_SIZE
call note_add
jc 9f
lea rbp, [rax - NOTE_SIZE]
mov word ptr [rbp + AUTONOTE_on], 1
1: KEYNUM target
jc 2f
cmp eax, [rip + item_count]
jae 9f
mov r12d, eax
mov edi, eax
call auto_takes
jc 11f
call auto_stock
jc 8f
cmp word ptr [rax + MAGNETNOTE_count], 0
je 8f
mov ecx, r12d
and ecx, ~1
cmp [rax + MAGNETNOTE_item], cx
jne 14f
8: mov [rbp + AUTONOTE_item], r12w
and dword ptr [rbp + AUTONOTE_at], 0
call auto_keep
call jams_count
jmp 7f
2: KEY button
jc 3f
cmp byte ptr [rax], 'k'
je 10f
3: xor r13d, r13d
CHECK on, 1
mov [rbp + AUTONOTE_on], r13w
KEYNUM gems
jc 5f
test eax, eax
jle 5f
mov ecx, AUTO_GEMS
sub ecx, [rbp + AUTONOTE_gems]
jle 15f
cmp eax, ecx
cmova eax, ecx
mov r12d, eax
mov edi, GEM_ITEM
mov esi, eax
neg esi
call bag_change
jc 6f
add [rbp + AUTONOTE_gems], r12d
FX refuel
7: mov edi, ebx
call tile_saved
call keep_now
mov edi, ebx
GO tile_wrench
5: mov edi, ebx
call tile_saved
call keep_now
KEY button
jc 4f
cmp byte ptr [rax], 'f'
je 12f
4: test r13d, r13d
jz 9f
cmp word ptr [rbp + AUTONOTE_item], 0
je 13f
cmp dword ptr [rbp + AUTONOTE_gems], 0
jne 9f
12: BUBBLE auto_no_fuel
9: RET
13: BUBBLE auto_no_target
RET
14: BUBBLE auto_not_empty
RET
15: mov edi, ebx
call tile_saved
BUBBLE auto_tank_full
RET
6: BUBBLE auto_poor, sum r12
RET
10: call auto_stock
jc 9b
mov rbp, rax
movzx r12d, word ptr [rbp + MAGNETNOTE_item]
movzx r13d, word ptr [rbp + MAGNETNOTE_count]
test r13d, r13d
jz 9b
call magnet_hands
jz 16f
mov r13d, eax
mov edi, r12d
mov esi, eax
call bag_change
jc 16f
sub [rbp + MAGNETNOTE_count], r13w
mov edi, ebx
call tile_saved
call keep_now
ITEM_NAME r12
BUBBLE magnet_took, num r13, str r12
RET
16: BUBBLE goods_full
RET
11: movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
cmp eax, GAIA
je 17f
cmp eax, ORGANIC
je 18f
BUBBLE auto_refused_block
RET
17: BUBBLE auto_refused_seed
RET
18: BUBBLE auto_refused
RET
END

FN keeper_of, rbx, rbp
mov ebx, edi
mov rbp, [r14 + LIVE_present]
1: bsf rcx, rbp
stc
jz 2f
btr rbp, rcx
call player_at
mov edi, ebx
mov esi, TO_BREAK
call tile_can
jc 1b
2: RET
END

FN auto_machines
AT rdi, autos_run
GO worlds_each
END

FN autos_run, rbx, rbp
test dword ptr [r14 + LIVE_jams], JAM_AUTO
jz 9f
xor ebx, ebx
mov ebp, AUTOS_MOST
1: mov edi, ebx
call note_seek
2: cmp rax, rdx
jae 9f
cmp byte ptr [rax + NOTE_kind], NOTE_AUTO
je 3f
movzx ecx, word ptr [rax + NOTE_size]
add rax, rcx
jmp 2b
3: movzx ebx, word ptr [rax + NOTE_tile]
inc ebx
cmp word ptr [rax + AUTONOTE_on], 0
je 1b
cmp word ptr [rax + AUTONOTE_item], 0
je 1b
cmp dword ptr [rax + AUTONOTE_gems], 0
je 1b
mov rdi, rax
call auto_step
dec ebp
jnz 1b
9: RET
END

FN auto_step, rbx, rbp, r12, r13, r15
mov r13, rdi
movzx edi, word ptr [r13 + NOTE_tile]
call keeper_of
jc 9f
movzx r12d, word ptr [r13 + AUTONOTE_item]
mov ebx, [r13 + AUTONOTE_at]
mov ebp, [r14 + PLACE_count]
mov eax, r12d
ITEM_AT rax
mov r8d, [rax + ITEM_grow]
movzx eax, byte ptr [rax + ITEM_kind]
xor eax, IS_SEED
mov ecx, [rip + now_s]
sub ecx, r8d
1: cmp ebx, [r14 + PLACE_count]
jb 2f
xor ebx, ebx
2: movzx edx, word ptr [r14 + rbx * 8 + PLACE_tiles]
test edx, edx
jnz 3f
movzx edx, word ptr [r14 + rbx * 8 + PLACE_tiles + TILE_back]
3: cmp edx, r12d
jne 4f
test eax, eax
jnz 5f
cmp ecx, [r14 + rbx * 4 + PLACE_stamps]
jge 5f
4: inc ebx
dec ebp
jnz 1b
RET
5: lea ecx, [rbx + 1]
mov [r13 + AUTONOTE_at], ecx
mov edi, ebx
mov esi, TO_BREAK
call tile_can
jc 9f
mov edi, 2
call drops_room
jc 9f
TOUCH r14
movzx edi, word ptr [r13 + NOTE_tile]
AT rsi, fx_autowork
call fx_at
movzx eax, word ptr [r13 + NOTE_tile]
xor ecx, ecx
dec dword ptr [r13 + AUTONOTE_gems]
cmovnz eax, ecx
mov [rip + auto_dried], eax
lea rbp, [r14 + rbx * 8 + PLACE_tiles]
mov r13, r12
ITEM_AT r13
cmp byte ptr [r13 + ITEM_kind], IS_SEED
jne 6f
FX autoharvest
call tile_ripe
jmp 8f
6: FX autobreak
cmp word ptr [rbp], 0
je 7f
mov edi, ebx
call note_clear
7: call tile_gone
mov edi, r12d
mov esi, ebx
call seed_give
8: mov eax, [rip + auto_dried]
test eax, eax
jz 9f
movzx eax, word ptr [r14 + rax * 8 + PLACE_tiles]
ITEM_NAME rax
BUBBLE auto_dry, str rax
mov edi, [rip + auto_dried]
call tile_send
9: RET
END
