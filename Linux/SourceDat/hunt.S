#include "core.inc"
#include "tables/table.inc"
#include "feats.inc"

.equ HUNT_ROW, 24
.equ ANY_SKY, 0xFF
.equ ZOMBIE, 1
.equ TREASURE_MAP, 7592
.equ FRAGMENT, 7590
.equ GLOW_MAP, 7596
.equ DETECTOR, 9096
.equ TREASURE_WORLD, 7588
.equ FRAGMENT_LUCK, 20
.equ SCROLL, 2916
.equ SCROLL_WORDS, 20

CONST
#include "tables/hunts.inc"
.balign 2
relics: .short 7620, 7622, 7624, 7626, 7630, 0

FN hunt_row
AT rcx, hunts
mov eax, hunts_rows
1: cmp [rcx], di
je 2f
add rcx, HUNT_ROW
dec eax
jnz 1b
stc
2: RET
END

FN hunt_ready, rbx
mov rbx, rcx
movzx eax, word ptr [rbx + 2]
cmp eax, ANY_SKY
je 1f
cmp al, [r14 + PLACE_head + WORLDHEAD_weather]
jne 9f
1: cmp word ptr [rbx + 14], 0
je 2f
call today
add eax, 3
xor edx, edx
mov ecx, 7
div ecx
inc edx
cmp dx, [rbx + 14]
jne 9f
2: movzx ecx, word ptr [rbx + 4]
cmp ecx, ZOMBIE
jb 8f
jne 3f
test dword ptr [r15 + PLAYER_status], STATUS_ZOMBIE
jz 9f
clc
RET
3: push rcx
call stand_tile
pop rcx
cmp cx, [r14 + rax * 8 + PLACE_tiles]
je 8f
add eax, [r14 + PLACE_wide]
cmp eax, [r14 + PLACE_count]
jae 9f
cmp cx, [r14 + rax * 8 + PLACE_tiles]
jne 9f
8: clc
RET
9: stc
RET
END

FN hunt_tell, rbx
mov ebx, edi
test r14, r14
jz 9f
call hunt_row
jc 2f
mov rbx, rcx
call hunt_ready
sbb rcx, rcx
lea rcx, [rbx + rcx * 4 + 20]
1: FOLLOW rcx
SHOW dlg_hunt, str rax
9: RET
2: cmp ebx, SCROLL
je 5f
AT rcx, clues
AT rdx, clues_end
3: cmp [rcx], bx
lea rcx, [rcx + 4]
je 1b
add rcx, 4
cmp rcx, rdx
jb 3b
RET
5: mov rax, [r15 + PLAYER_account]
mov eax, [rax + ACCOUNT_id]
xor edx, edx
mov ecx, SCROLL_WORDS
div ecx
lea ebx, [rdx + 1]
AT rax, scroll_words
6: dec edx
js 8f
7: inc rax
cmp byte ptr [rax - 1], 0
jne 7b
jmp 6b
8: LINE scroll_word, num rbx, str rax
SHOW dlg_hunt, str rax
RET
END

FN hunt_feat, rbx, rbp
mov ebx, edi
mov ebp, esi
test r14, r14
jz 9f
cmp ebx, F_GEIGER
jne 2f
mov esi, GLOW_MAP
call bag_count
test eax, eax
jz 9f
mov eax, GLOW_MAP
jmp 3f
2: call hand_item
3: mov edi, eax
call hunt_row
jc 9f
cmp [rcx + 6], bx
jne 9f
cmp bp, [rcx + 8]
jb 9f
cmp bp, [rcx + 10]
ja 9f
mov rbx, rcx
call hunt_ready
jc 9f
movzx edi, word ptr [rbx]
or esi, -1
call row_put
mov esi, 1
movzx edi, word ptr [rbx + 12]
test edi, edi
jnz 1f
mov edi, TREASURE_MAP
call pull
1: call row_put
call rows_trade
jc 9f
TELL hunt_found
FXME luck
FEAT F_MAP, 50
9: RET
END

FN hunt_break
cmp word ptr [r14 + PLACE_head + WORLDHEAD_blast], TREASURE_WORLD
jne 9f
AT rcx, relics
1: movzx eax, word ptr [rcx]
add rcx, 2
test eax, eax
jz 9f
cmp eax, r12d
jne 1b
call hand_item
mov edi, FRAGMENT_LUCK
cmp eax, DETECTOR
jne 2f
shr edi, 1
2: call dice
test eax, eax
jnz 9f
mov edi, FRAGMENT
mov esi, 1
mov edx, ebx
call drop_tile
TELL hunt_piece
FEAT F_MAP
9: RET
END
