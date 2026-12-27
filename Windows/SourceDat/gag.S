#include "core.inc"
#include "feats.inc"
#include "tables/table.inc"

.equ AURA_NEAR, 96
.equ SHIRT_CANNON, 3274
.equ ANTLERS, 1382
.equ DRINKS, 5718
.equ BURP_IN, 18
.equ SCANNER, 11406
.equ SCAN_IN, 300
.equ POD, 11398
.equ POD_IN, 25
.equ COMET_CAPE, 3144
.equ COMET_DUST, 2034
.equ DUST_IN, 5000
.equ COOKIE_TREE, 5751
.equ LUCKY_COOKIE_TREE, 9287
.equ COOKIE_LUCK, 50

.macro MIMIC item, gesture
.long \item
LINK \gesture
.endm

CONST
.balign 4
mimics:
MIMIC 7102, aura_omg
MIMIC 8516, aura_omg
MIMIC 724, face_tongue
MIMIC 470, face_tongue
MIMIC 2406, face_tongue
mimics_end:
.balign 2
dancers: .short 6300, 10878, 11532, 11904, 12990, 0
guns: .short 594, 472, 768, 1016, 4464, 6058, 0
shirts: .short 1746, 3272, 1960, 3276, 2758, 3278, 8518, 8574, 0
zodiacs: .short 10600, 10602, 10604, 10606, 10608, 10610, 10612, 10614, 11620, 13064, 14188, 15148, 15914, 0
finds: .short 11414, 11416, 11418, 11420, 11424, 11428, 11430, 11434, 11444, 11446, 11450
.equ finds_count, (. - finds) / 2
face_tongue: .asciz ":P"
face_dance: .asciz "/dance"

FN worn_of, rbp
mov rbp, rsi
1: movzx edi, word ptr [rbp]
cmp edi, 1
jb 2f
add rbp, 2
call wearing
jc 1b
2: RET
END

FN aura_tick, rbx
EACH qword ptr [rip + online]
test r14, r14
jz 9f
mov rbx, [r15 + PLAYER_account]
mov eax, [rbx + STAT_cursed]
sub eax, 1
jb 4f
cmp [rip + now_s], eax
jbe 4f
and dword ptr [rbx + STAT_cursed], 0
TOUCH rbx
TELL curse_over
call look_send
4: AT rbx, mimics
1: mov edi, [rbx]
call wearing
jc 2f
lea rcx, [rbx + 4]
FOLLOW rcx
mov rsi, rax
cmp byte ptr [rsi], ':'
jne 3f
3: mov rdi, r15
call aura_near
2: add rbx, 8
AT rax, mimics_end
cmp rbx, rax
jb 1b
mov edi, DRINKS
call wearing
jc 9f
mov edi, BURP_IN
call dice
test eax, eax
jnz 9f
call burp
9:
ENDEACH
RET
END

FN burp
AT rax, burp_says
mov ecx, [r15 + PLAYER_netid]
SAY seen, bubble, big rcx, str rax, big 0
HEAR seen, belch3
RET
END

FN aura_near, rbx, rbp, r12, r13
mov rbx, rdi
mov r13, rsi
cvttss2si ebp, [rbx + PLAYER_place_x]
cvttss2si r12d, [rbx + PLAYER_place_x + 4]
EACH qword ptr [r14 + LIVE_present]
cmp r15, rbx
jne 1f
cmp byte ptr [r13], ':'
jne 8f
1: cvttss2si eax, [r15 + PLAYER_place_x]
cvttss2si ecx, [r15 + PLAYER_place_x + 4]
sub eax, ebp
sub ecx, r12d
add eax, AURA_NEAR
add ecx, AURA_NEAR
cmp eax, AURA_NEAR * 2
ja 8f
cmp ecx, AURA_NEAR * 2
ja 8f
mov ecx, [r15 + PLAYER_netid]
SAY seen, gesture, big rcx, str r13
8:
ENDEACH
RET
END

FN dance_lead
AT rsi, face_dance
call text_same
jne 9f
AT rsi, dancers
call worn_of
jc 9f
mov rdi, r15
AT rsi, face_dance
GO aura_near
9: RET
END

FN gag_hit, rbx
call hand_item
cmp eax, SHIRT_CANNON
jne 1f
GO shirt_shot
1: AT rcx, guns
2: movzx edx, word ptr [rcx]
add rcx, 2
test edx, edx
jz 9f
cmp edx, eax
jne 2b
test dword ptr [r14 + LIVE_jams], JAM_PUNCH
jnz 9f
mov edi, ebx
call other_at
jc 9f
mov rbx, r15
mov r15, rax
mov edi, ANTLERS
call wearing
jc 3f
call on_respawn
3: mov r15, rbx
9: RET
END

FN shirt_shot, rbp, r12
AT rbp, shirts - 4
1: add rbp, 4
movzx edi, word ptr [rbp]
test edi, edi
jz 8f
call wearing
jc 1b
movzx edi, word ptr [rbp]
or esi, -1
call bag_change
jc 9f
mov edi, ebx
call other_at
jc 9f
mov r12, r15
mov r15, rax
movzx edi, word ptr [rbp + 2]
mov esi, 1
call prize_give
movzx edi, word ptr [rbp + 2]
call wearing
jnc 2f
movzx edi, word ptr [rbp + 2]
call clothes_use
2: mov r15, r12
9: RET
8: BUBBLE cannon_empty
RET
END

FN scan_fruit, rbx
mov edi, SCANNER
call wearing
jc 9f
mov edi, SCAN_IN
call dice
test eax, eax
jnz 9f
mov edi, POD_IN
call dice
mov ebx, POD
test eax, eax
jz 1f
mov edi, finds_count
call dice
AT rcx, finds
movzx ebx, word ptr [rcx + rax * 2]
1: mov edi, SCANNER
or esi, -1
call row_put
mov edi, ebx
mov esi, 1
call row_put
call rows_trade
jc 9f
ITEM_NAME rbx
TELL scan_found, str rbx
9: RET
END

FN dust_find
mov edi, COMET_CAPE
call wearing
jc 9f
mov edi, DUST_IN
call dice
test eax, eax
jnz 9f
mov edi, COMET_DUST
mov esi, 1
mov edx, ebx
GO drop_loot
9: RET
END

FN cookie_luck
cmp r12d, COOKIE_TREE
je 1f
cmp r12d, LUCKY_COOKIE_TREE
jne 8f
1: AT rsi, zodiacs
call worn_of
jc 8f
mov edi, 100
call dice
cmp eax, COOKIE_LUCK
cmc
RET
8: stc
RET
END
