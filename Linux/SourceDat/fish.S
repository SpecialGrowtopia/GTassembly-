#include "core.inc"
#include "feats.inc"
#include "drop.inc"
#include "tables/table.inc"

.equ WHIZMO, 3020
.equ DAILY_BAIT, 3432
.equ FEAST_ROD, 10262
.equ FISH_HAT, 3042
.equ HOOK_VEST, 9074
.equ TRAWLER, 10218
.equ FISH_CAKE, 4600
.equ FISH_TACO, 4592
.equ GEMONADE, 6914
.equ FISH_GEMS, 125
.equ FISH_XP, 5
.equ BITE_LEAST, 8000
.equ BITE_SPAN, 22000
.equ TOO_QUICK, 60
.equ BAIT_SIZE, 8
.equ FISH_ROW, 6
.equ ROD_SIZE, 10
.equ DAILY_BIT, 1 << 10
.equ CRAB_BAITS, 9
.equ ICE, 0x2000
.equ RADIO, 0x4000
.equ WILD, 0xE000
.equ ICE_HOLE, 5602
.equ HOT_HOLE, 4658
.equ FIND_IN, 4
.equ LIZARD, 11734
.equ DRESS_IN, 8
.equ BOARD_PRIZE, 10
.equ CHUNK, 3468
.equ CURSED, 1
.equ TRAP_BAIT, 5
.equ TRAP_LEAST, 25920
.equ TRAP_STEP, 57
.equ TRAP_LATE, 172800

CONST
.globl fishes, crabs, catches
#include "tables/fish.inc"
.balign 2
holes: .short 5522, ICE_HOLE, 5524, HOT_HOLE
board_prizes: .short 3032, 5486, 5450, 6806

FN month_now
sub rsp, 16
mov rdi, rsp
call local_time
movzx eax, word ptr [rsp + 2]
add rsp, 16
RET
END

FN bait_find
AT rax, baits
xor ecx, ecx
1: cmp [rax], r12w
je 2f
add rax, BAIT_SIZE
inc ecx
cmp ecx, baits_rows
jb 1b
stc
2: RET
END

FN bait_at
imul eax, edi, BAIT_SIZE
AT rcx, baits
add rax, rcx
RET
END

FN water_kind
movzx ecx, word ptr [rbp]
mov eax, ICE
cmp ecx, ICE_HOLE
je 2f
mov eax, RADIO
cmp ecx, HOT_HOLE
je 2f
1: xor eax, eax
RET
2: test word ptr [rbp + TILE_flags], TILE_ON
jz 1b
RET
END

FN fish_of
mov ecx, edi
AT rax, fishes
AT rdx, catches
1: cmp [rax], cx
je 2f
add rax, FISH_ROW
cmp rax, rdx
jb 1b
stc
2: RET
END

FN use_hole
mov edi, r12d
AT rdx, holes
mov ecx, 2
call pair_find
cmp [rbp], ax
jne 1f
mov eax, [rbp + TILE_flags]
and eax, TILE_WET | TILE_ON
cmp eax, TILE_WET
jne 1f
call tile_mine
jc 2f
or word ptr [rbp + TILE_flags], TILE_ON
TOUCH r14
clc
RET
1: ITEM_NAME rax
BUBBLE hole_needs, str rax
stc
2: RET
END

FN use_bait, r12, r13
cmp qword ptr [r15 + PLAYER_fish_place], 0
jne 7f
call bait_find
mov r13, rax
mov [r15 + PLAYER_fish_bait], ecx
call hand_item
AT r12, rods
mov ecx, rods_rows
1: cmp [r12], ax
je 2f
add r12, ROD_SIZE
dec ecx
jnz 1b
BUBBLE fish_rod
stc
RET
2: mov esi, 1
call tile_far_by
jc 8f
test word ptr [rbp + TILE_flags], TILE_WET
jz 8f
call water_kind
movzx ecx, word ptr [r13 + 2]
test ecx, ecx
jz 3f
cmp eax, ecx
jne 8f
3: movzx ecx, word ptr [r13 + 4]
test ecx, ecx
jz 4f
push rcx
push rcx
call month_now
pop rcx
pop rcx
cmp eax, ecx
jne 9f
4: mov [r15 + PLAYER_fish_tile], ebx
mov [r15 + PLAYER_fish_rod], r12
call fish_wait
call stand_tile
mov [r15 + PLAYER_fish_stand], eax
mov [r15 + PLAYER_fish_place], r14
mov esi, ebx
call fish_line
BUBBLE fish_cast
mov edi, FISH_HAT
call wearing
cmc
jnc 6f
mov edi, 20
call dice
cmp eax, 1
6: RET
7: BUBBLE fish_busy
stc
RET
8: BUBBLE fish_water
stc
RET
9: BUBBLE fish_season
stc
RET
END

FN fish_line
mov eax, 0x1F
call out_begin
call head_mine
GO post_seen
1: RET
END

FN fish_stop
xor esi, esi
mov [r15 + PLAYER_fish_place], rsi
GO fish_line
END

FN fish_wait, r12
mov r12, [r15 + PLAYER_fish_rod]
mov edi, BITE_SPAN
call dice
add eax, BITE_LEAST
movzx ecx, word ptr [r12 + 2]
imul eax, ecx
xor edx, edx
mov ecx, 100
div ecx
mov r12, rax
mov edi, TRAWLER
call buff_has
jc 1f
shr r12d, 1
1: add r12, [rip + now_ms]
mov [r15 + PLAYER_fish_at], r12
and qword ptr [r15 + PLAYER_fish_end], 0
RET
END

FN fish_tick
EACH qword ptr [rip + online]
mov rax, [r15 + PLAYER_fish_place]
test rax, rax
jz 4f
cmp rax, r14
jne 5f
call stand_tile
cmp eax, [r15 + PLAYER_fish_stand]
jne 3f
call hand_item
mov rcx, [r15 + PLAYER_fish_rod]
cmp [rcx], ax
jne 3f
mov eax, [r15 + PLAYER_fish_tile]
test word ptr [r14 + rax * 8 + PLACE_tiles + TILE_flags], TILE_WET
jz 3f
mov rax, [rip + now_ms]
mov rdx, [r15 + PLAYER_fish_end]
test rdx, rdx
jnz 2f
cmp rax, [r15 + PLAYER_fish_at]
jb 4f
mov [r15 + PLAYER_fish_at], rax
movzx ecx, word ptr [rcx + 4]
add rax, rcx
mov [r15 + PLAYER_fish_end], rax
NOTICE fish_bite
FX bite, [r15 + PLAYER_fish_tile]
jmp 4f
2: cmp rax, rdx
jbe 4f
call fish_wait
jmp 4f
3: call fish_stop
BUBBLE fish_gone
jmp 4f
5: and qword ptr [r15 + PLAYER_fish_place], 0
4: ENDEACH
RET
END

FN fish_scan
xor eax, eax
1: movzx esi, word ptr [rdx + 2]
and esi, r8d
cmp esi, r9d
jne 2f
cmp eax, edi
je 3f
inc eax
2: add rdx, FISH_ROW
dec ecx
jnz 1b
stc
RET
3: mov rax, rdx
RET
END

FN fish_pick, rbx, rbp, r12, r13
mov rbx, rdx
mov ebp, ecx
xor r13d, r13d
bts r13d, edi
not esi
and esi, WILD
lea r12d, [rsi + r13]
or edi, -1
call 5f
mov edi, eax
cmp eax, 1
jb 4f
cmp r13d, DAILY_BIT
je 2f
call dice
mov edi, eax
jmp 3f
2: push rax
push rax
call today
xor edx, edx
div dword ptr [rsp]
pop rcx
pop rcx
mov edi, edx
3: call 5f
4: RET
5: mov rdx, rbx
mov ecx, ebp
mov r8d, r12d
mov r9d, r13d
call fish_scan
BACK
END

FN fish_weigh, rbx
movzx ebx, word ptr [rdi + 4]
movzx eax, word ptr [rsi + 6]
test eax, eax
jnz 1f
mov eax, ebx
shr eax, 2
add eax, ebx
mov ebx, eax
1: cmp ebx, eax
cmova ebx, eax
mov edi, ebx
call dice
inc eax
mov ecx, ebx
RET
END

FN fish_pull, rbp, r12, r13
cmp [r15 + PLAYER_fish_place], r14
stc
jne 9f
cmp [r15 + PLAYER_fish_tile], ebx
stc
jne 9f
call fish_stop
cmp qword ptr [r15 + PLAYER_fish_end], 0
je 7f
mov rax, [rip + now_ms]
sub rax, [r15 + PLAYER_fish_at]
cmp rax, TOO_QUICK
jb 7f
mov edi, [r15 + PLAYER_fish_bait]
call bait_at
mov r12, rax
mov r13, [r15 + PLAYER_fish_rod]
cmp word ptr [r13], FEAST_ROD
je 2f
movzx eax, word ptr [r12]
cmp eax, WHIZMO
je 1f
cmp eax, DAILY_BAIT
jne 2f
1: mov edi, 3
call dice
test eax, eax
jz 7f
2: mov edi, 26
call ill_mine
jc 1f
mov edi, 4
call dice
test eax, eax
jz 7f
1: lea rbp, [r14 + rbx * 8 + PLACE_tiles]
call water_kind
mov ebp, eax
cmp word ptr [r13], FEAST_ROD
je 1f
mov edi, FIND_IN
call dice
test eax, eax
jnz 1f
call fish_find
jnc 8f
1: mov edi, [r15 + PLAYER_fish_bait]
mov esi, ebp
AT rdx, fishes
mov ecx, fishes_rows
call fish_pick
jc 7f
mov rbp, rax
mov rdi, rax
mov rsi, r12
call fish_weigh
mov r12d, eax
push rcx
push rcx
mov edi, HOOK_VEST
call wearing
pop rcx
pop rcx
jc 3f
push rcx
push rcx
mov edi, 25
call dice
pop rcx
pop rcx
test eax, eax
jnz 3f
add r12d, r12d
cmp r12d, ecx
cmova r12d, ecx
3: mov edi, FISH_CAKE
call buff_has
sbb eax, eax
and eax, -5
movzx ecx, word ptr [r13 + 6]
lea eax, [rax + rcx + 5]
imul eax, r12d
xor edx, edx
mov ecx, 100
div ecx
mov r12d, eax
movzx ebp, word ptr [rbp]
movzx r13d, word ptr [r13 + 8]
test r13d, r13d
jz 6f
mov edi, 10
call dice
sub eax, 1
ja 5f
je 4f
cmp r13d, CURSED
je 3f
mov edi, r13d
mov esi, 1
call bag_give
jmp 6f
3: mov r12d, STACK_MAX
jmp 6f
4: mov edi, ebp
mov esi, r12d
call fish_land
jmp 6f
5: cmp eax, 1
jne 6f
mov edi, ebp
mov esi, r12d
call fish_land
BUBBLE fish_curse
call on_respawn
jmp 8f
6: mov edi, ebp
mov esi, r12d
call fish_land
jmp 8f
7: BUBBLE fish_gone
8: clc
9: RET
END

FN fish_find, rbx
mov edi, DRESS_IN
call dice
cmp eax, dressed_rows
jae 1f
AT rcx, dressed
lea rcx, [rcx + rax * 4]
movzx edi, word ptr [rcx]
movzx ebx, word ptr [rcx + 2]
call wearing
jc 1f
cmp ebx, LIZARD
jne 2f
call gilded
jnc 2f
1: mov edi, [r15 + PLAYER_fish_bait]
mov esi, ebp
AT rdx, catches
mov ecx, catches_rows
call fish_pick
jc 3f
movzx ebx, word ptr [rax]
2: mov edi, ebx
mov esi, 1
call bag_give
mov edi, ebx
mov esi, 1
call fish_fly
ITEM_NAME rbx
HERALD fish_found, str [r15 + PLAYER_name], str rbx
clc
3: RET
END

FN fish_fly
mov edx, [r15 + PLAYER_fish_tile]
GO fly_mine
END

FN fish_land, rbx, rbp, r12
mov ebx, edi
mov ebp, esi
mov edi, 5940
call guild_brew
jc 4f
mov edi, 10
call dice
test eax, eax
jnz 4f
add ebp, ebp
4: mov eax, STACK_MAX
cmp ebp, eax
cmova ebp, eax
mov edi, ebx
call fish_of
movzx r12d, word ptr [rax + 4]
mov edi, ebx
mov esi, ebp
call bag_give
mov edi, ebx
mov esi, ebp
call fish_fly
AT rdx, nothing
cmp ebp, r12d
jb 1f
AT rdx, fish_perfect
je 1f
AT rdx, fish_massive
1: push rdx
push rdx
FEAT F_WEIGHT, ebp
pop rdx
pop rdx
ITEM_NAME rbx
HERALD fish_caught, str [r15 + PLAYER_name], str rdx, num rbp, str rbx
mov edi, FISH_TACO
call buff_has
jc 1f
mov eax, ebp
xor edx, edx
mov ecx, 5
div ecx
mov edi, eax
call fish_gems
1: mov edi, GEMONADE
call buff_has
jc 2f
mov edi, FISH_GEMS
call fish_gems
2: xor edi, edi
cmp ebp, r12d
setae dil
call ill_fish
mov edi, FISH_XP
GO xp_give
END

FN fish_gems
push rdi
push rdi
call stand_tile
pop rdi
pop rdi
mov esi, eax
GO gems_tile
END

FN fish_cut, rbp, r12
AT rbp, fishes
1: mov edi, ebx
movzx esi, word ptr [rbp]
mov edx, 1
call pile_find
jnc 2f
add rbp, FISH_ROW
AT rax, catches
cmp rbp, rax
jb 1b
RET
2: movzx r12d, byte ptr [rsi + DROP_count]
mov edi, 1
call drops_room
jc 9f
mov edi, ebx
movzx esi, word ptr [rbp]
mov edx, r12d
call drop_spend
jc 9f
mov eax, r12d
xor edx, edx
mov ecx, 10
div ecx
mov esi, eax
test eax, eax
jnz 3f
mov edi, ecx
call dice
cmp eax, r12d
mov esi, 1
jb 3f
BUBBLE fish_mess
RET
3: mov edi, CHUNK
mov edx, ebx
call drop_tile
cmp r12w, [rbp + 4]
jb 9f
movzx edi, word ptr [rbp]
AT rdx, board_prizes
mov ecx, 2
call pair_find
jc 9f
mov ebp, eax
mov edi, BOARD_PRIZE
call dice
test eax, eax
jnz 9f
mov edi, ebp
mov esi, 1
mov edx, ebx
GO drop_tile
9: RET
END

FN feed_trap, r13
call bait_find
jc 9f
mov r13d, ecx
cmp ecx, CRAB_BAITS
jae 8f
test word ptr [rbp + TILE_flags], TILE_WET
jz 8f
mov ecx, [r14 + PLACE_wide]
add ecx, ebx
cmp ecx, [r14 + PLACE_count]
jae 8f
movzx eax, word ptr [r14 + rcx * 8 + PLACE_tiles]
ITEM_AT rax
cmp byte ptr [rax + ITEM_solid], 1
jne 8f
cmp word ptr [r14 + rbx * 2 + PLACE_values], 0
jne 7f
call tile_mine
cmc
jnc 9f
mov edi, r12d
mov esi, -TRAP_BAIT
call bag_change
jc 8f
mov edi, 4096
call dice
inc r13d
shl r13d, 12
or eax, r13d
mov [r14 + rbx * 2 + PLACE_values], ax
mov eax, [rip + now_s]
mov [r14 + rbx * 4 + PLACE_stamps], eax
TOUCH r14
BUBBLE trap_set
clc
RET
7: BUBBLE trap_wait
clc
RET
8: BUBBLE trap_needs
clc
9: RET
END

FN trap_hit, r12, r13
movzx r12d, word ptr [r14 + rbx * 2 + PLACE_values]
test r12d, r12d
jz 9f
mov eax, r12d
and eax, 4095
imul eax, TRAP_STEP
add eax, TRAP_LEAST
mov r13d, [rip + now_s]
sub r13d, [r14 + rbx * 4 + PLACE_stamps]
sub r13d, eax
js 7f
and word ptr [r14 + rbx * 2 + PLACE_values], 0
TOUCH r14
cmp r13d, TRAP_LATE
ja 8f
shr r12d, 12
lea edi, [r12 - 1]
call bait_at
mov r13, rax
lea edi, [r12 - 1]
xor esi, esi
AT rdx, crabs
mov ecx, crabs_rows
call fish_pick
jc 9f
movzx r12d, word ptr [rax]
mov rdi, rax
mov rsi, r13
call fish_weigh
xor esi, esi
mov ecx, ebx
1: test word ptr [r14 + rcx * 8 + PLACE_tiles + TILE_flags], TILE_WET
jz 2f
add esi, eax
sub ecx, [r14 + PLACE_wide]
jb 2f
lea edx, [rax + rax * 2]
cmp esi, edx
jb 1b
2: lea eax, [rsi + 2]
xor edx, edx
mov ecx, 3
div ecx
mov esi, eax
mov edi, r12d
mov edx, ebx
call drop_tile
FX bite
RET
7: BUBBLE trap_wait
RET
8: BUBBLE trap_empty
9: RET
END
