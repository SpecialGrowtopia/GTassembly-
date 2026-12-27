#include "core.inc"

.equ MAGPLANT, 5638
.equ REMOTE, 5640
.equ BEACON, 6946
.equ TESSERACT, 6948
.equ MAGPLANT_MOST, 5000
.equ BEACON_MOST, 1500
.equ PAUSED, 1
.equ BLINKS, 26
.equ FEW, 16
.equ LOOSE, 1 | 1 << 1 | 1 << IS_LOCK | 1 << IS_GEM | 1 << IS_USED | 1 << IS_MAIN_DOOR | 1 << IS_STRONG | 1 << IS_CLOTHES | 1 << IS_PART

FN magnet_note
mov edi, ebx
mov esi, NOTE_MAGNET
GO note_get
END

FN tile_middle
mov eax, edi
xor edx, edx
div dword ptr [r14 + PLACE_wide]
shl rax, 32
or rax, rdx
shl rax, 5
mov rdx, 0x1000000010
add rax, rdx
movq xmm0, rax
cvtdq2ps xmm0, xmm0
movq rax, xmm0
RET
END

FN drop_loot, rbx, rbp, r12, r13
test dword ptr [r14 + LIVE_jams], JAM_MAGNET
jz 5f
mov ebx, edi
mov ebp, esi
mov r13d, edx
mov r12, [r14 + PLACE_notes + BUF_data]
1: mov rax, [r14 + PLACE_notes + BUF_data]
add rax, [r14 + PLACE_notes + BUF_used]
cmp r12, rax
jae 4f
cmp byte ptr [r12 + NOTE_kind], NOTE_MAGNET
jne 2f
cmp [r12 + MAGNETNOTE_item], bx
jne 2f
test byte ptr [r12 + MAGNETNOTE_flags], PAUSED
jnz 2f
movzx ecx, word ptr [r12 + MAGNETNOTE_most]
sub cx, [r12 + MAGNETNOTE_count]
jz 2f
cmp ecx, ebp
cmova ecx, ebp
add [r12 + MAGNETNOTE_count], cx
sub ebp, ecx
push rcx
push rcx
movzx edi, word ptr [r12 + NOTE_tile]
call tile_middle
push rax
push rax
mov edi, r13d
call tile_middle
pop rdx
pop rdx
pop rcx
pop rcx
SAY world, item_fly, big 6, big rbx, big rcx, big rax, big rdx, big -1
mov rdi, r12
call magnet_blink
TOUCH r14
2: movzx ecx, word ptr [r12 + NOTE_size]
add r12, rcx
test ebp, ebp
jnz 1b
RET
4: mov edi, ebx
mov esi, ebp
mov edx, r13d
5: GO drop_tile
END

FN magnet_blink
movzx eax, word ptr [rdi + MAGNETNOTE_count]
cmp eax, FEW
jb 2f
add eax, BLINKS
cmp ax, [rdi + MAGNETNOTE_most]
jb 1f
2: movzx edi, word ptr [rdi + NOTE_tile]
GO tile_send
1: RET
END

FN magnet_boss
mov edi, ebx
call tile_lock
mov edi, eax
call lock_rank
cmp eax, RANK_ACCESS
RET
END

FN magnet_takes
mov eax, edi
ITEM_AT rax
movzx eax, byte ptr [rax + ITEM_kind]
cmp eax, IS_ANCES
je 2f
cmp eax, IS_REMOTE
je 2f
cmp eax, 64
jae 1f
mov rcx, LOOSE
bt rcx, rax
jc 2f
1: clc
RET
2: stc
RET
END

FN magnet_page, rbp, r12
call magnet_note
jc 1f
mov rbp, rax
movzx ecx, word ptr [rbp + MAGNETNOTE_item]
mov r12d, ecx
ITEM_NAME r12
movzx r8d, word ptr [rbp + MAGNETNOTE_count]
movzx r9d, word ptr [rbp + MAGNETNOTE_most]
AT rdx, magnet_works
AT rax, magnet_filled
cmp r8d, r9d
cmove rdx, rax
AT rax, magnet_paused
test byte ptr [rbp + MAGNETNOTE_flags], PAUSED
cmovnz rdx, rax
SHOW dlg_magnet, str r12, num rcx, sum r8, sum r9, str rdx
call magnet_boss
jc 3f
movzx eax, byte ptr [rbp + MAGNETNOTE_flags]
and eax, PAUSED
xor eax, PAUSED
SHOW dlg_magnet_do, num rax
movzx esi, word ptr [rbp + MAGNETNOTE_item]
call bag_count
jc 2f
SHOW dlg_magnet_put
2: AT rsi, dlg_magnet_take
AT rax, dlg_magnet_clear
cmp word ptr [rbp + MAGNETNOTE_count], 0
cmove rsi, rax
SHOW
3: cmp word ptr [r14 + rbx * 8 + PLACE_tiles], MAGPLANT
jne 4f
SHOW dlg_magnet_remote
4: SHOW dlg_magnet_end
RET
1: call magnet_boss
jc 5f
movzx ecx, word ptr [r14 + rbx * 8 + PLACE_tiles]
AT rsi, magnet_any_hint
AT rax, magnet_seed_hint
cmp ecx, BEACON
cmove rsi, rax
AT rax, magnet_block_hint
cmp ecx, TESSERACT
cmove rsi, rax
SHOW dlg_magnet_pick, str rsi
RET
5: SHOW dlg_magnet_idle
RET
END

FN magnet_ask, rbp
mov ebp, eax
call tile_page
movzx ecx, r12w
mov eax, ecx
ITEM_NAME rax
SHOW dlg_magnet_move, str rax, num rcx, num r13, num rbp
GO page_send
END

FN on_magnet, rbx, rbp, r12, r13
mov ebx, edi
call tile_mine
jc 9f
call magnet_note
jnc 3f
call magnet_boss
jc 9f
KEYNUM item
jc 9f
cmp eax, [rip + item_count]
jae 9f
mov r12d, eax
mov esi, eax
call bag_count
jc 9f
mov edi, r12d
xor eax, eax
call box_takes
jc 9f
mov edi, r12d
call magnet_takes
jc 6f
movzx ecx, word ptr [r14 + rbx * 8 + PLACE_tiles]
mov r13d, MAGPLANT_MOST
cmp ecx, MAGPLANT
je 2f
mov r13d, BEACON_MOST
mov eax, r12d
ITEM_AT rax
cmp byte ptr [rax + ITEM_kind], IS_SEED
setne al
cmp ecx, TESSERACT
sete dl
cmp al, dl
jne 18f
2: mov edi, ebx
mov esi, NOTE_MAGNET
mov edx, MAGNETNOTE_SIZE - NOTE_SIZE
call note_add
jc 9f
mov [rax], r12d
mov [rax + 4], r13d
jmp 8f
3: mov rbp, rax
movzx r12d, word ptr [rbp + MAGNETNOTE_item]
movzx r13d, word ptr [rbp + MAGNETNOTE_count]
KEY button
jc 10f
cmp byte ptr [rax], 'r'
je 7f
10: call magnet_boss
jc 9f
KEYNUM collect
jc 11f
test eax, eax
setz al
mov [rbp + MAGNETNOTE_flags], al
mov edi, ebx
call tile_saved
11: KEYNUM mode
jc 12f
cmp eax, 1
je 4f
cmp eax, 2
je 5f
RET
12: KEY button
jc 9f
movzx eax, byte ptr [rax]
cmp eax, 'p'
je 13f
cmp eax, 't'
je 14f
cmp eax, 'c'
jne 9f
test r13d, r13d
jnz 9f
mov rdi, rbp
call note_cut
jmp 8f
13: call magnet_room
jz 20f
mov r13d, 1
jmp 17f
14: call magnet_hands
jz 16f
mov r13d, 2
17: call magnet_ask
RET
4: call magnet_room
jz 9f
mov r13d, eax
KEYNUM count
jc 9f
cmp eax, r13d
cmova eax, r13d
mov r13d, eax
test eax, eax
jz 9f
neg eax
mov esi, eax
mov edi, r12d
call bag_change
jc 9f
add [rbp + MAGNETNOTE_count], r13w
mov edi, ebx
call tile_saved
call keep_now
ITEM_NAME r12
BUBBLE magnet_added, num r13, str r12
RET
5: call magnet_hands
jz 16f
mov r13d, eax
KEYNUM count
jc 9f
cmp eax, r13d
cmova eax, r13d
mov r13d, eax
test eax, eax
jz 9f
mov edi, r12d
mov esi, r13d
call bag_change
jc 16f
sub [rbp + MAGNETNOTE_count], r13w
mov edi, ebx
call tile_saved
call keep_now
ITEM_NAME r12
BUBBLE magnet_took, num r13, str r12
RET
8: call jams_count
mov edi, ebx
call tile_saved
call keep_now
mov edi, ebx
GO tile_wrench
6: BUBBLE magnet_wrong
9: RET
18: test dl, dl
jz 19f
BUBBLE magnet_blocks_only
RET
19: BUBBLE magnet_seeds_only
RET
20: BUBBLE magnet_filled
RET
7: cmp word ptr [r14 + rbx * 8 + PLACE_tiles], MAGPLANT
jne 9b
call remote_lose
lea eax, [rbx + 1]
mov [r15 + PLAYER_magnet], eax
mov eax, ebx
xor edx, edx
div dword ptr [r14 + PLACE_wide]
SAY me, planter, big r12, big rdx, big rax
mov edi, REMOTE
mov esi, 1
call bag_change
jc 15f
ITEM_NAME r12
BUBBLE magnet_linked, str r12
RET
15: and dword ptr [r15 + PLAYER_magnet], 0
16: BUBBLE goods_full
RET
END

FN magnet_room
mov esi, r12d
call bag_count
cmc
sbb ecx, ecx
and eax, ecx
movzx ecx, word ptr [rbp + MAGNETNOTE_most]
sub ecx, r13d
cmp eax, ecx
cmova eax, ecx
test eax, eax
RET
END

FN magnet_hands
mov esi, r12d
call bag_count
cmc
sbb ecx, ecx
and ecx, eax
mov eax, STACK_MAX
sub eax, ecx
cmp eax, r13d
cmova eax, r13d
test eax, eax
RET
END

FN remote_lose
and dword ptr [r15 + PLAYER_magnet], 0
mov esi, REMOTE
call bag_count
jc 1f
neg eax
mov esi, eax
mov edi, REMOTE
call bag_change
SAY me, planter, big 0, big 0, big 0
1: RET
END

FN remote_link
mov edi, [r15 + PLAYER_magnet]
dec edi
js 1f
cmp word ptr [r14 + rdi * 8 + PLACE_tiles], MAGPLANT
jne 1f
mov esi, NOTE_MAGNET
GO note_get
1: stc
RET
END

FN remote_put, r12, r13
call remote_link
jc 4f
cmp word ptr [rax + MAGNETNOTE_count], 0
je 5f
movzx r12d, word ptr [rax + MAGNETNOTE_item]
mov r13, r12
ITEM_AT r13
call put_way
jc 3f
mov [r15 + PLAYER_planting], r12d
call rax
and dword ptr [r15 + PLAYER_planting], 0
3: RET
4: call remote_lose
BUBBLE magnet_unlinked
RET
5: BUBBLE magnet_empty
RET
END

FN remote_spend, rbx
mov ebx, esi
call remote_link
jc 1f
movzx ecx, word ptr [rax + MAGNETNOTE_count]
add ecx, ebx
cmc
jc 1f
mov [rax + MAGNETNOTE_count], cx
mov rdi, rax
call magnet_blink
TOUCH r14
clc
1: RET
END

FN magnet_extra
test rbp, rbp
jz 1f
movzx eax, word ptr [rbp + MAGNETNOTE_item]
stosd
movzx eax, word ptr [rbp + MAGNETNOTE_count]
stosd
xor eax, eax
test byte ptr [rbp + MAGNETNOTE_flags], PAUSED
setz ah
stosw
movzx eax, word ptr [rbp + MAGNETNOTE_most]
stosd
RET
1: add rdi, 14
RET
END
