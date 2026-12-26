#include "core.inc"
#include "feats.inc"
#include "tables/table.inc"

.equ HARVEST, 34
.equ PASS_MOST, 5400
.equ PASS_DAY_MOST, 300
.equ PASS_SHOWN, 5
.equ PASS_FREE, 2
.equ PASS_ROYAL, 6
.equ ROYAL, 31
.equ DECEMBER, 12
.equ WISH, 150
.equ JOY_SKY, 1500
.equ JOY_FULL, 5500
.equ JOY_SHARE, 500
.equ SKY_PARTY, 18
.equ GOLD_BOX, 7672
.equ LATEST_KEY, 16266
.equ VOUCHERS, 15
.equ CURTAIN, 5660
.equ DUST, 97
.equ DESTRUCTO, 1010
.equ ZAP_LASTS, 3000
.equ CHARM, 8924
.equ PENDANT, 10158
.equ BUNDLE, 10228
.equ BALANCE, 1828
.equ BALANCE_ODDS, 200
.equ CAKE_ODDS, 20
.equ ANCESTOR, 4
.equ ANCESTOR_ODDS, 300
.equ MUTANT_FULL, 100
.equ PULL_MUTANT, 29060

CONST
#include "tables/fests.inc"
curtain_love: .asciz "/love"

ROOM pass_clock, 16

FN joy_item, rbx
AT rax, joys
mov ecx, joys_rows
1: cmp [rax], di
je 2f
add rax, 4
dec ecx
jnz 1b
stc
9: RET
2: movzx ebx, word ptr [rax + 2]
add [r15 + PLAYER_joy], ebx
mov eax, [r14 + LIVE_joy]
add ebx, eax
mov [r14 + LIVE_joy], ebx
cmp eax, JOY_SKY
jae 3f
cmp ebx, JOY_SKY
jb 8f
SAY world, weather, big SKY_PARTY
HERALD joy_party
8: clc
RET
3: cmp eax, JOY_FULL
jae 8b
cmp ebx, JOY_FULL
jb 8b
HERALD joy_full
EACH qword ptr [r14 + LIVE_present]
cmp dword ptr [r15 + PLAYER_joy], JOY_SHARE
jb 4f
mov edi, GOLD_BOX
mov esi, 1
call prize_give
4: ENDEACH
clc
RET
END

FN mutant_row
AT rax, mutants
mov ecx, mutants_rows
1: cmp [rax], r12w
je 2f
add rax, 4
dec ecx
jnz 1b
stc
2: RET
END

FN fest_used
mov edi, r12d
call joy_item
jnc 1f
call mutant_row
jnc 1f
mov rax, [r15 + PLAYER_account]
and dword ptr [rax + STAT_mutation], 0
1: RET
END

FN use_mutant, rbp
call mutant_row
movzx ebp, word ptr [rax + 2]
call use_food
mov rax, [r15 + PLAYER_account]
add ebp, [rax + STAT_mutation]
mov [rax + STAT_mutation], ebp
TOUCH rax
cmp ebp, MUTANT_FULL
jae 2f
TELL mutant_level, num rbp
clc
RET
2: mov rax, [r15 + PLAYER_account]
and dword ptr [rax + STAT_mutation], 0
mov edi, DUST
mov esi, ebx
xor edx, edx
call particle
HERALD mutant_burst, str [r15 + PLAYER_name]
mov edi, PULL_MUTANT
call pull
call prize_give
clc
RET
END

FN use_double, rbx
AT rbx, doubles
1: cmp [rbx], r12w
je 2f
add rbx, 4
jmp 1b
2: mov edi, LATEST_KEY
mov esi, 1
call prize_give
movzx edi, word ptr [rbx + 2]
mov esi, 1
call prize_give
clc
RET
END

FN moon_fruit, rbp, r12
cmp dword ptr [rip + holiday], HARVEST
jne 9f
mov edi, ANCESTOR_ODDS
call dice
test eax, eax
jnz 1f
mov edi, ANCESTOR
mov esi, ebx
call ghost_new
1: xor ebp, ebp
xor r12d, r12d
mov edi, PENDANT
call wearing
setnc bpl
mov edi, CHARM
call wearing
setnc r12b
lea ecx, [rbp + r12]
mov edi, BALANCE_ODDS
shr edi, cl
call dice
test eax, eax
jnz 5f
mov r12d, 1
test ebp, ebp
jz 3f
mov edi, 3
call dice
lea r12d, [rax + 1]
3: mov edi, BALANCE
mov esi, r12d
mov edx, ebx
call drop_tile
cmp r12d, 2
jb 9f
mov edi, 2
call dice
test eax, eax
jnz 9f
mov edi, PENDANT
call clothes_use
mov edi, PENDANT
or esi, -1
call bag_change
BUBBLE moon_broke
mov edi, BUNDLE
mov esi, 1
call prize_give
RET
5: mov edi, CAKE_ODDS
mov ecx, ebp
shl edi, cl
call dice
test eax, eax
jnz 9f
mov edi, 4
call dice
AT rcx, moon_cakes
movzx edi, word ptr [rcx + rax * 2]
mov esi, 1
mov edx, ebx
call drop_tile
9: RET
END

FN curtain_tread, rbx, rbp
cmp word ptr [r14 + rdi * 8 + PLACE_tiles], CURTAIN
jne 9f
mov ebx, edi
call other_at
jc 9f
mov rbp, rax
mov rdi, [r15 + PLAYER_account]
mov rsi, [rbp + PLAYER_account]
mov esi, [rsi + ACCOUNT_id]
call friend_is
jc 2f
call curtain_kiss
xchg r15, rbp
call curtain_kiss
mov r15, rbp
RET
2: mov edi, DUST
mov esi, ebx
xor edx, edx
call particle
9: RET
END

FN curtain_kiss
mov ecx, [r15 + PLAYER_netid]
SAY seen, gesture, big rcx, at curtain_love
RET
END

FN zap_hit, rbp
call hand_item
cmp eax, DESTRUCTO
jne 8f
mov edi, CAN_MUTE
call can
jc 8f
mov edi, ebx
call other_at
jc 7f
mov rbp, r15
mov r15, rax
mov ecx, [r15 + PLAYER_netid]
SAY me, freeze, big rcx, big 2
mov ecx, [r15 + PLAYER_netid]
SAY me, freeze_later, big rcx, big ZAP_LASTS, big 0
BUBBLE zapped
mov r15, rbp
7: clc
RET
8: stc
RET
END

FN pass_now
AT rdi, pass_clock
call local_time
movzx eax, word ptr [rip + pass_clock]
sub eax, 2000
shl eax, 4
movzx ecx, word ptr [rip + pass_clock + 2]
add eax, ecx
shl eax, 5
movzx ecx, word ptr [rip + pass_clock + 6]
add eax, ecx
mov rcx, [r15 + PLAYER_account]
mov edx, [rcx + STAT_pass_day]
xor edx, eax
test edx, 0xFFFF
jz 9f
test edx, 0xFFE0
jnz 1f
mov [rcx + STAT_pass_day], ax
mov word ptr [rcx + STAT_pass_points + 2], 0
RET
1: mov [rcx + STAT_pass_day], eax
and dword ptr [rcx + STAT_pass_points], 0
9: RET
END

FN pass_feat, rbx, rbp
AT rbx, tasks
mov ecx, tasks_rows
1: cmp [rbx], di
je 2f
add rbx, 6
dec ecx
jnz 1b
9: RET
2: mov ebp, esi
movzx edi, word ptr [rbx + 2]
call dice
cmp eax, ebp
jae 9b
movzx ebx, word ptr [rbx + 4]
call pass_now
cmp word ptr [rcx + STAT_pass_points + 2], PASS_DAY_MOST
jae 9b
add [rcx + STAT_pass_points + 2], bx
mov edi, ebx
GO pass_add
END

FN pass_add, rbx, rbp
mov ebx, edi
call pass_now
movzx ebp, word ptr [rcx + STAT_pass_points]
add ebx, ebp
mov eax, PASS_MOST
cmp ebx, eax
cmova ebx, eax
mov [rcx + STAT_pass_points], bx
TOUCH rcx
mov edi, ebp
mov esi, ebx
mov edx, PASS_FREE
call pass_gifts
mov rcx, [r15 + PLAYER_account]
bt dword ptr [rcx + STAT_pass_day], ROYAL
jnc 9f
mov edi, ebp
mov esi, ebx
mov edx, PASS_ROYAL
call pass_gifts
9: RET
END

FN pass_gifts, rbx, rbp, r12, r13
mov ebx, edi
mov ebp, esi
mov r12d, edx
AT r13, pass
1: movzx eax, word ptr [r13]
cmp eax, ebx
jbe 3f
cmp eax, ebp
ja 9f
cmp r12d, PASS_FREE
jne 2f
TELL pass_step, num rax
2: movzx edi, word ptr [r13 + r12]
movzx esi, word ptr [r13 + r12 + 2]
test edi, edi
jz 3f
call prize_give
3: add r13, 10
AT rax, pass + pass_rows * 10
cmp r13, rax
jb 1b
9: RET
END

FN use_royal
call pass_now
bts dword ptr [rcx + STAT_pass_day], ROYAL
jc 8f
TOUCH rcx
TELL pass_royal
mov rcx, [r15 + PLAYER_account]
xor edi, edi
movzx esi, word ptr [rcx + STAT_pass_points]
mov edx, PASS_ROYAL
call pass_gifts
clc
RET
8: BUBBLE pass_again
stc
RET
END

FN use_wish
call pass_now
cmp word ptr [rip + pass_clock + 2], DECEMBER
jne 8f
cmp word ptr [rcx + STAT_pass_points], PASS_MOST
jae 8f
mov edi, WISH
call pass_add
clc
RET
8: BUBBLE wish_not_now
stc
RET
END

FN on_pass, rbx, rbp, r12
call page_begin
call pass_now
movzx ebp, word ptr [rcx + STAT_pass_points]
movzx edx, word ptr [rcx + STAT_pass_points + 2]
SHOW dlg_pass, num rbp, num rdx, num PASS_DAY_MOST
mov rcx, [r15 + PLAYER_account]
bt dword ptr [rcx + STAT_pass_day], ROYAL
jc 1f
SHOW dlg_pass_poor
1: AT rbx, pass
mov r12d, PASS_SHOWN
2: cmp [rbx], bp
jbe 4f
movzx eax, word ptr [rbx]
SHOW dlg_pass_step, num rax
movzx eax, word ptr [rbx + PASS_FREE]
test eax, eax
jz 3f
AT rsi, dlg_pass_free
mov edx, PASS_FREE
call pass_line
3: movzx eax, word ptr [rbx + PASS_ROYAL]
test eax, eax
jz 5f
AT rsi, dlg_pass_king
mov edx, PASS_ROYAL
call pass_line
5: dec r12d
jz 6f
4: add rbx, 10
AT rax, pass + pass_rows * 10
cmp rbx, rax
jb 2b
6: SHOW dlg_pass_end
GO page_send
END

FN pass_line
movzx ecx, word ptr [rbx + rdx + 2]
mov r8d, eax
ITEM_NAME r8
SHOW, num rax, str r8, num rcx
RET
END

FN use_voucher
call page_begin
SHOW dlg_voucher
mov edi, VOUCHERS
call shop_rows
SHOW dlg_voucher_end
call page_send
stc
RET
END
