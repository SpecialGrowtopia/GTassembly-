#include "core.inc"
#include "feats.inc"
#include "worm.inc"
#include "drop.inc"
#include "tables/table.inc"

.equ RING, 3174
.equ APRON, 3178
.equ TOOLS, 3180
.equ FORGE, 3194
.equ FUEL, 3196
.equ FORGED, 100
.equ FORGE_HOT, 1000
.equ FORGE_MOST, 1900
.equ FUEL_HEAT, 100
.equ GARBAGE, 856
.equ COMPACTOR, 2452
.equ GRINDER, 4582
.equ DRESS, 2644
.equ DRESS_FIRST, 2648
.equ DRESS_LAST, 2658
.equ ORE, 4234
.equ PREP, 3938
.equ FOSSIL, 3936
.equ POLISHED, 4134
.equ PREP_LEAST, 3600
.equ PREP_EXTRA, 82800
.equ HAMMER, 3932
.equ CHISEL, 3934
.equ ROCK, 10
.equ LOOSEN_IN, 6
.equ FOSSIL_IN, 4
.equ AMBER, 6844
.equ AMBER_IN, 20
.equ DROP_FRESH, 1
.equ KIND_ROW, 0x10000
.equ CUT_ROW, 14
.equ SOUL, 5202

.macro FEED id, handler
.long \id
LINK \handler
.endm
.macro WORK id, handler
FEED \id, \handler
.endm

CONST
#include "tables/forges.inc"
#include "tables/stones.inc"
.balign 4
feeds:
#include "tables/feeds.inc"
feeds_end:
works:
#include "tables/works.inc"
works_end:
dna_sources: .short 3948, 3942, 3950, 3946, 0

FN tile_feed
movzx edi, word ptr [rbp]
AT rsi, feeds
AT rdx, feeds_end
call link_find
jc 1f
lea rcx, [rax + 4]
FOLLOW rcx
GO rax
1: RET
END

FN tile_work
push rcx
AT rsi, works
AT rdx, works_end
mov edi, r12d
call link_find
jnc 1f
movzx edi, byte ptr [r13 + ITEM_kind]
or edi, KIND_ROW
call link_find
1: pop rdx
jc 2f
lea rcx, [rax + 4]
FOLLOW rcx
GO rax
2: RET
END

FN wearing
mov rax, [r15 + PLAYER_account]
add rax, ACCOUNT_profile + PROFILE_clothes
mov ecx, SLOTS_WORN
1: cmp [rax], di
je 2f
add rax, 2
dec ecx
jnz 1b
stc
2: RET
END

FN row_put
movsxd rax, dword ptr [rip + rows_used]
inc dword ptr [rip + rows_used]
AT rcx, prize_rows
mov [rcx + rax * 8], edi
mov [rcx + rax * 8 + 4], esi
RET
END

FN rows_trade
xor edx, edx
xchg edx, [rip + rows_used]
AT rsi, prize_rows
GO goods_trade
END

FN grind_row
mov edi, r12d
AT rsi, grinds
mov edx, grinds_rows
mov ecx, 8
GO swap_row
END

FN feed_grinder, r13
call grind_row
jc 7f
call stander
jnc 6f
call grind_row
movzx r13d, word ptr [rax + 2]
mov esi, r12d
call bag_count
push rax
push rax
xor edx, edx
div r13d
mov [rsp], rax
test eax, eax
jz 8f
call tile_page
pop rax
pop rcx
mov rdx, r12
ITEM_NAME rdx
SHOW dlg_grind, num rcx, str rdx, num r13, num rax, num r12
call page_send
clc
RET
6: AT rsi, grind_stander
GO feed_no
7: AT rsi, grind_no
GO feed_refuse
8: pop rax
pop rax
mov rdx, r12
ITEM_NAME rdx
BUBBLE swap_needs, num r13, str rdx
HEAR me, cant_place_tile
clc
RET
END

FN on_grind, rbx, rbp, r12, r13
mov ebx, edi
cmp word ptr [r14 + rbx * 8 + PLACE_tiles], GRINDER
jne 9f
KEYNUM item
jc 9f
mov r12d, eax
KEYNUM count
jc 9f
mov r13d, eax
dec eax
cmp eax, STACK_MAX
jae 9f
call grind_row
jc 9f
mov rbp, rax
movzx esi, word ptr [rbp + 2]
imul esi, r13d
neg esi
mov edi, r12d
call bag_change
jc 9f
movzx r12d, word ptr [rbp + 4]
movzx esi, word ptr [rbp + 6]
imul r13d, esi
mov edi, r12d
mov esi, r13d
call bag_give
mov edi, r12d
mov esi, r13d
mov edx, ebx
call fly_mine
ITEM_NAME r12
BUBBLE grind_done, num r13, str r12
FX ground
9: RET
END

FN feed_compactor, rbp, r12
AT rsi, compact_refused
cmp byte ptr [r13 + ITEM_kind], IS_CLOTHES
jne 8f
cmp dword ptr [r13 + ITEM_SIZE + ITEM_parent_a], 0
je 8f
mov edi, r12d
call item_tradable
jc 8f
mov edi, r12d
or esi, -1
call row_put
mov edi, 100
call dice
sub eax, 50
jb 1f
sub eax, 20
jb 2f
sub eax, 20
jb 3f
sub eax, 9
jb 4f
mov edi, COMPACTOR
call pull
lea ecx, [r12 - DRESS_FIRST]
cmp ecx, DRESS_LAST - DRESS_FIRST
mov ecx, DRESS
cmovbe edi, ecx
jmp 6f
1: movzx edi, word ptr [r13 + ITEM_rarity]
shr edi, 2
inc edi
call dice
lea esi, [rax + 1]
mov edi, GEM_ITEM
jmp 7f
2: lea edi, [r12 + 1]
jmp 6f
3: mov edi, 2
call dice
movzx edi, word ptr [r13 + rax * 2 + ITEM_SIZE + ITEM_parent_a]
jmp 6f
4: mov edi, GARBAGE
6: mov esi, 1
7: mov ebp, edi
mov r12d, esi
call row_put
call rows_trade
jc 5f
ITEM_NAME rbp
BUBBLE compact_done, num r12, str rbp
FX pressed
5: clc
RET
8: AT rsi, compact_refused
GO feed_refuse
END

FN feed_extractor, rbp, r12
AT rbp, dna_sources
cmp r12d, ORE
jne 2f
1: movzx r12d, word ptr [rbp]
AT rsi, extract_empty
test r12d, r12d
jz 8f
add rbp, 2
mov esi, r12d
call bag_count
jc 1b
mov edi, ORE
or esi, -1
call row_put
mov edi, r12d
call pull
jmp 4f
2: movzx eax, word ptr [rbp]
add rbp, 2
AT rsi, extract_only
cmp eax, 1
jb 9f
cmp eax, r12d
jne 2b
mov edi, r12d
call pull
mov ebp, edi
mov edi, 100
call dice
cmp eax, 2
mov edi, ebp
mov esi, 1
jb 4f
mov edi, r12d
or esi, -1
call bag_change
BUBBLE extract_dust
FX dust
clc
RET
4: mov ebp, edi
call row_put
mov edi, r12d
or esi, -1
call row_put
call rows_trade
jc 5f
mov edi, ebp
mov esi, 1
mov edx, ebx
call fly_mine
ITEM_NAME rbp
BUBBLE extract_done, str rbp
FX living
5: clc
RET
8: GO feed_no
9: GO feed_refuse
END

FN forge_heat
mov eax, [r14 + rdi * 4 + PLACE_stamps]
sub eax, [rip + now_s]
mov ecx, 0
cmovs eax, ecx
RET
END

FN feed_forge
AT rsi, forge_only
cmp r12d, FUEL
jne 7f
call tile_mine
cmc
jnc 9f
mov edi, ebx
call forge_heat
cmp eax, FORGE_MOST
ja 8f
add eax, FUEL_HEAT
push rax
mov edi, r12d
or esi, -1
call bag_change
TOUCH r14
pop rax
mov ecx, eax
add ecx, [rip + now_s]
mov [r14 + rbx * 4 + PLACE_stamps], ecx
push rcx
push rax
mov edi, ebx
call tile_send
pop rax
pop rcx
BUBBLE forge_heated, num rax
FX heat
clc
9: RET
7: GO feed_refuse
8: AT rsi, forge_full
GO feed_no
END

FN forge_near, rbp
mov eax, ebx
xor edx, edx
div dword ptr [r14 + PLACE_wide]
mov ebp, edx
test edx, edx
jz 1f
lea edi, [rbx - 1]
call 3f
jnc 2f
1: inc ebp
cmp ebp, [r14 + PLACE_wide]
cmc
jc 2f
lea edi, [rbx + 1]
call 3f
2: RET
3: cmp word ptr [r14 + rdi * 8 + PLACE_tiles], FORGE
stc
jne 4f
call forge_heat
cmp eax, FORGE_HOT
4: BACK
END

FN feed_anvil, rbx, rbp, r13
mov edi, r12d
AT rsi, forges
mov edx, forges_rows
mov ecx, 6
call swap_row
jc 9f
mov r13, rax
mov ebp, ebx
call tile_mine
jc 7f
AT rsi, forge_cold
call forge_near
jc 8f
mov ebx, edi
AT rsi, forge_clothes
mov edi, RING
call wearing
jc 8f
mov edi, APRON
call wearing
jc 8f
movzx esi, word ptr [r13 + 4]
test esi, esi
jz 4f
call bag_count
AT rsi, forge_design
jc 8f
4: mov edi, r12d
mov esi, -FORGED
call row_put
mov edi, TOOLS
or esi, -1
call row_put
movzx edi, word ptr [r13 + 2]
mov esi, 1
call row_put
call rows_trade
jc 7f
and dword ptr [r14 + rbx * 4 + PLACE_stamps], 0
TOUCH r14
movzx ecx, word ptr [r13 + 2]
ITEM_NAME rcx
BUBBLE forge_made, str rcx
FX forged, ebp
7: clc
9: RET
8: GO feed_no
END

FN prep_busy
cmp r12d, PREP
jne 1f
test word ptr [rbp + TILE_flags], TILE_ON
jz 1f
BUBBLE prep_working
stc
RET
1: call craft_busy
jc 2f
GO pool_busy
2: RET
END

FN feed_prep
cmp r12d, FOSSIL
je 1f
AT rsi, prep_only
cmp r12d, POLISHED
jne 6f
1: call tile_mine
cmc
jnc 9f
test word ptr [rbp + TILE_flags], TILE_ON
jnz 8f
mov edi, r12d
or esi, -1
call bag_change
jc 7f
mov edi, PREP_EXTRA
call dice
add eax, PREP_LEAST
add eax, [rip + now_s]
mov [r14 + rbx * 4 + PLACE_stamps], eax
mov [r14 + rbx * 2 + PLACE_values], r12w
or word ptr [rbp + TILE_flags], TILE_ON
TOUCH r14
mov edi, ebx
call tile_send
BUBBLE prep_started
FX soaked
7: clc
9: RET
6: GO feed_refuse
8: AT rsi, prep_working
GO feed_no
END

FN prep_hit, r12, r13
test word ptr [rbp + TILE_flags], TILE_ON
jz 9f
mov eax, [r14 + rbx * 4 + PLACE_stamps]
sub eax, [rip + now_s]
jg 8f
movzx edi, word ptr [r14 + rbx * 2 + PLACE_values]
call pull
jc 7f
mov r12d, edi
mov r13d, esi
call row_put
call rows_trade
jc 9f
ITEM_NAME r12
BUBBLE prep_ready, num r13, str r12
FX rinsed
7: and word ptr [rbp + TILE_flags], ~TILE_ON
and word ptr [r14 + rbx * 2 + PLACE_values], 0
TOUCH r14
mov edi, ebx
GO tile_send
8: xor edx, edx
mov ecx, 60
div ecx
inc eax
BUBBLE prep_left, num rax
9: RET
END

FN rock_hit, r13
mov r13d, edx
call hand_item
test word ptr [rbp + TILE_flags], TILE_ON
jnz 2f
cmp eax, HAMMER
jne 9f
mov edi, LOOSEN_IN
call dice
test eax, eax
jnz 9f
or word ptr [rbp + TILE_flags], TILE_ON
BUBBLE rock_loose
FX chisel
jmp 5f
2: cmp eax, HAMMER
jne 3f
mov word ptr [rbp], ROCK
and word ptr [rbp + TILE_flags], ~TILE_ON
BUBBLE rock_ruined
FX crack
5: TOUCH r14
mov edi, ebx
GO tile_send
3: cmp eax, CHISEL
jne 9f
test r13d, r13d
jnz 9f
FEAT F_FOSSIL
mov edi, AMBER
call wearing
mov r13d, 1
jc 4f
mov edi, AMBER_IN
call dice
cmp eax, 1
adc r13d, 0
4: mov edi, FOSSIL
mov esi, r13d
mov edx, ebx
call drop_tile
mov edi, ebx
mov esi, FOSSIL
mov edx, r13d
call pile_find
jc 9f
or byte ptr [rsi + DROP_flags], DROP_FRESH
FX chisel
9: RET
END

FN use_brush
mov edi, ebx
mov esi, FOSSIL
mov edx, 1
call pile_find
jc 8f
btr dword ptr [rsi + DROP_flags], 0
jnc 8f
mov edi, ebx
mov esi, FOSSIL
mov edx, 1
call drop_spend
mov edi, POLISHED
mov esi, 1
mov edx, ebx
call drop_tile
clc
RET
8: BUBBLE brush_refused
stc
RET
END

FN fossil_tick
EACH qword ptr [rip + online]
call fossil_grow
ENDEACH
RET
END

FN fossil_grow, rbx
test r14, r14
jz 9f
bsf rax, [r14 + LIVE_present]
jz 9f
cmp eax, [r15 + PLAYER_index]
jne 9f
mov edi, FOSSIL_IN
call dice
test eax, eax
jnz 9f
mov edi, [r14 + PLACE_count]
call dice
mov ebx, eax
movzx edi, word ptr [r14 + rbx * 8 + PLACE_tiles]
AT rdx, fossils
mov ecx, fossils_rows
call pair_find
jc 9f
mov [r14 + rbx * 8 + PLACE_tiles], ax
and dword ptr [r14 + rbx * 4 + LIVE_hits], 0
TOUCH r14
mov edi, ebx
GO tile_send
9: RET
END

FN cut, rbp
AT rbp, cuts
mov ecx, cuts_rows
1: cmp [rbp], r12w
jne 2f
push rcx
call hand_item
pop rcx
cmp ax, [rbp + 2]
je 3f
cmp ax, [rbp + 4]
je 3f
2: add rbp, CUT_ROW
dec ecx
jnz 1b
sub rbp, CUT_ROW
cmp [rbp], r12w
jne 5f
call hand_item
cmp ax, [rbp + 2]
je 4f
cmp ax, [rbp + 4]
jne 5f
4: GO fish_cut
5: RET
3: push rcx
mov edi, 1
call drops_room
jc 4f
mov edi, ebx
movzx esi, word ptr [rbp + 6]
movzx edx, word ptr [rbp + 8]
call drop_spend
4: pop rcx
jc 2b
movzx edi, word ptr [rbp + 10]
movzx esi, word ptr [rbp + 12]
mov edx, ebx
GO drop_tile
END

FN use_stone, rbp
mov edi, r12d
AT rdx, stones
mov ecx, stones_rows
call pair_find
mov ebp, eax
mov edi, eax
call wearing
jc 8f
mov edi, r12d
or esi, -1
call row_put
mov edi, SOUL
or esi, -1
call row_put
mov edi, ebp
or esi, -1
call row_put
lea edi, [rbp + 2]
mov esi, 1
call row_put
call rows_trade
jc 9f
lea edi, [rbp + 2]
call clothes_use
FXME wish
mov edi, r12d
call hear_item
9: stc
RET
8: ITEM_NAME rbp
BUBBLE stone_needs, str rbp
stc
RET
END

ZERO
.balign 4
.globl rows_used
rows_used: .zero 4
