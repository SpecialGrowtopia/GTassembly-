#include "core.inc"
#include "tables/table.inc"

.equ CHEST, 3402
.equ WELL, 10656
.equ DRY_WELL, 10658
.equ WELL_FULL, 200
.equ WELL_TAKES, 5
.equ JUICER, 13548
.equ JUICE_TAP, 13538
.equ JUICE_FULL, 50
.equ JUICE_MIXED, 10
.equ JUICE_LISTS, 28950
.equ LOUD_LEVEL, 21
.equ PINEAPPLE, 2734
.equ SUPER_PINEAPPLE, 4752

ROOM juice_cups, 20

CONST
#include "tables/treats.inc"

FN use_thaw, rbx, rbp
mov edi, r12d
AT rsi, thaws
mov edx, thaws_rows
mov ecx, 8
call swap_row
mov rbx, rax
mov ebp, 8
1: movzx eax, word ptr [rbx + 6]
add eax, ebp
AT rcx, outfits - 2
movzx edi, word ptr [rcx + rax]
call wearing
jc 8f
sub ebp, 2
jnz 1b
mov edi, r12d
movzx esi, word ptr [rbx + 2]
neg esi
call row_put
movzx edi, word ptr [rbx + 4]
mov esi, 1
call row_put
call rows_trade
jc 7f
mov edi, r12d
call hear_item
7: stc
RET
8: movzx ecx, word ptr [rbx + 4]
ITEM_NAME rcx
movzx eax, word ptr [rbx + 2]
BUBBLE thaw_dress, num rax, str rcx
stc
RET
END

FN use_valentine
mov edi, ebx
call other_at
jc 1f
GO use_buff
1: BUBBLE buff_nobody
stc
RET
END

FN use_warp, rbx
call stand_tile
cmp eax, ebx
AT rsi, warp_self
jne 8f
mov edi, PINEAPPLE
call buff_has
jnc 1f
mov edi, SUPER_PINEAPPLE
call buff_has
AT rsi, warp_none
jc 8f
1: mov rbx, rax
call buff_ends
mov rcx, [r15 + PLAYER_account]
TOUCH rcx
call buff_show
clc
RET
8: BUBBLE
stc
RET
END

FN use_loud
mov rax, [r15 + PLAYER_account]
cmp word ptr [rax + ACCOUNT_level], LOUD_LEVEL
jbe 1f
GO use_megaphone
1: BUBBLE loud_level
stc
RET
END

FN well_feed
cmp r12d, CHEST
stc
jne 9f
cmp word ptr [r14 + rbx * 2 + PLACE_values], WELL_FULL
jae 8f
mov edi, CHEST
mov esi, -WELL_TAKES
call row_put
mov edi, CHEST
call pull
call row_put
call rows_trade
jc 7f
add word ptr [r14 + rbx * 2 + PLACE_values], WELL_TAKES
TOUCH r14
movzx eax, word ptr [r14 + rbx * 2 + PLACE_values]
BUBBLE well_took, num rax
FX water
7: clc
9: RET
8: BUBBLE wish_full
clc
RET
END

FN well_hit
cmp word ptr [r14 + rbx * 2 + PLACE_values], WELL_FULL
jb 9f
and word ptr [r14 + rbx * 2 + PLACE_values], 0
mov word ptr [rbp], DRY_WELL
TOUCH r14
mov edi, ebx
call tile_send
FX luck
mov edi, WELL
call pull
push rdx
push rdi
call bag_give
pop rcx
pop rdi
test edi, edi
cmovnz edi, ecx
GO rare_tell
9: RET
END

FN juice_find
lea eax, [rdi - JUICE_TAP]
cmp eax, JUICER - JUICE_TAP + 1
cmc
RET
END

FN juice_tap, rbx, rbp
call juice_find
jc 9f
call page_begin
SHOW dlg_juice
xor ebx, ebx
1: AT rcx, juices
movzx ebp, word ptr [rcx + rbx * 2]
mov esi, ebp
call bag_count
mov ecx, 0
cmovc eax, ecx
push rax
mov ecx, ebx
call rule_key
pop rax
ITEM_NAME rbp
SHOW dlg_juice_row, str rsi, str rbp, num rax
inc ebx
cmp ebx, juices_rows
jb 1b
SHOW dlg_juice_end
call page_send
clc
9: RET
END

FN on_juice, rbx, rbp, r12, r13
AT r13, juice_cups
xor ebx, ebx
xor ebp, ebp
xor r12d, r12d
1: mov ecx, ebx
call rule_key
xor edi, edi
mov edx, JUICE_FULL
call key_clamp
mov ecx, 0
cmovc eax, ecx
mov [r13 + rbx * 4], eax
add ebp, eax
cmp eax, 1
sbb r12d, -1
inc ebx
cmp ebx, juices_rows
jb 1b
cmp ebp, JUICE_FULL
jne 8f
cmp r12d, 3
jne 8f
mov edi, JUICE_FULL
call dice
2: dec ebx
sub eax, [r13 + rbx * 4]
jns 2b
lea ebp, [rbx + JUICE_LISTS]
mov edi, JUICE_MIXED
call dice
test eax, eax
mov edi, JUICER
cmovnz edi, ebp
call pull
call row_put
xor ebx, ebx
3: AT rcx, juices
movzx edi, word ptr [rcx + rbx * 2]
xor esi, esi
sub esi, [r13 + rbx * 4]
jz 4f
call row_put
4: inc ebx
cmp ebx, juices_rows
jb 3b
GO rows_trade
8: BUBBLE juice_rule
RET
END
