#include "core.inc"
#include "button.inc"
#include "tables/table.inc"

.equ SCAN_ROWS, 50
.equ SCAN_WORD, 24
.equ DAY, 86400
.equ JIM_PRIZE, 1486
.equ TV_SHOWS, 5
.equ TV_PRIZE, 9644
.equ WAND_SECONDS, 600
.equ GROWPEDIA, 6336

.macro TASK field, need, item, count, text
.long ACCOUNT_\field, \need
.short \item, \count
LINK \text
.endm

.macro PHONE number, page
.long \number
LINK \page
.endm

CONST
#include "tables/quests.inc"
.balign 4
phones:
#include "tables/phones.inc"
.long 0
screams:
.asciz "THE PARTY STARTS NOW, EVERYBODY GET IN HERE!!"
.asciz "WHO NEEDS SLEEP?? BRING CAKE AND DANCE!!"
.asciz "THIS PARTY IS SO LOUD THE BEDROCK IS SHAKING!!"
.asciz "FREE HUGS, LOUD MUSIC, ZERO BEDTIME!!"
.asciz "LAST ONE HERE CLEANS THE CONFETTI!!"
hell_name: .asciz "HELL"
.globl hell_name

ROOM scan_counts, 0x40000
ROOM scan_word, SCAN_WORD + 8
ROOM scan_drops, 4, 4
ROOM scan_at, 4, 4
ROOM jim_rows, 16

FN today
mov eax, [rip + now_s]
xor edx, edx
mov ecx, DAY
div ecx
RET
END

FN scan_page
xor eax, eax
mov [rip + scan_word], al
mov [rip + scan_drops], eax
mov [rip + scan_at], eax
GO scan_show
END

FN scan_show, rbp, r12, r13
AT r8, scan_counts
mov rdi, r8
mov ecx, [rip + item_count]
xor eax, eax
rep stosd
cmp [rip + scan_drops], eax
jne 2f
lea rsi, [r14 + PLACE_tiles]
mov ecx, [r14 + PLACE_count]
1: movzx eax, word ptr [rsi]
movzx edx, word ptr [rsi + TILE_back]
inc dword ptr [r8 + rax * 4]
inc dword ptr [r8 + rdx * 4]
add rsi, 8
dec ecx
jnz 1b
jmp 4f
2: lea rsi, [r14 + PLACE_drops]
mov ecx, [r14 + PLACE_drop_count]
3: dec ecx
js 4f
movzx eax, word ptr [rsi]
movzx edx, byte ptr [rsi + 10]
add [r8 + rax * 4], edx
add rsi, 16
jmp 3b
4: SHOW dlg_scan, at scan_word
imul r12d, [rip + scan_at], SCAN_ROWS
xor r13d, r13d
xor ebp, ebp
5: inc ebp
cmp ebp, [rip + item_count]
jae 7f
AT r8, scan_counts
cmp dword ptr [r8 + rbp * 4], 0
je 5b
mov eax, ebp
ITEM_NAME rax
AT rsi, scan_word
call name_has
jc 5b
dec r12d
jns 5b
inc r13d
cmp r13d, SCAN_ROWS
ja 6f
mov eax, ebp
ITEM_NAME rax
AT r8, scan_counts
SHOW dlg_scan_row, str rax, num [r8+rbp*4], num rbp
jmp 5b
6: SHOW dlg_scan_next
7: cmp dword ptr [rip + scan_at], 0
je 8f
SHOW dlg_scan_back
8: mov eax, [rip + scan_drops]
AT rcx, dlg_scan_blocks
AT rsi, dlg_scan_drops
test eax, eax
cmovnz rsi, rcx
SHOW
SHOW dlg_scan_end, num [rip+scan_at], num [rip+scan_drops]
RET
END

FN name_has
cmp byte ptr [rsi], 0
je 4f
1: xor ecx, ecx
2: mov dl, [rsi + rcx]
test dl, dl
jz 4f
mov dh, [rax + rcx]
test dh, dh
jz 3f
or edx, 0x2020
inc ecx
cmp dl, dh
je 2b
inc rax
jmp 1b
3: stc
4: RET
END

FN on_scan, rbx, rbp
mov ebx, edi
movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
ITEM_AT rax
cmp byte ptr [rax + ITEM_kind], 0x74
jne 9f
xor esi, esi
call tile_can
jc 9f
CLAMP at, 0, 400
mov ecx, 0
cmovc eax, ecx
mov [rip + scan_at], eax
CLAMP drops, 0, 1
mov ecx, 0
cmovc eax, ecx
mov [rip + scan_drops], eax
KEYTEXT find, SCAN_WORD
mov rsi, rax
AT rdi, scan_word
rep movsb
mov [rdi], cl
KEY button
jc 3f
mov al, [rax]
cmp al, 'n'
jne 1f
inc dword ptr [rip + scan_at]
jmp 4f
1: cmp al, 'b'
jne 2f
dec dword ptr [rip + scan_at]
jns 4f
2: xor dword ptr [rip + scan_drops], 1
cmp al, 's'
je 3f
xor dword ptr [rip + scan_drops], 1
3: and dword ptr [rip + scan_at], 0
4: call tile_page
call scan_show
GO page_send
9: RET
END

FN phone_page
SHOW dlg_phone
RET
END

FN on_phone, rbx, rbp
mov ebx, edi
mov esi, 3
call tile_far_by
jc 9f
KEY button
sbb rdx, rdx
not rdx
and rax, rdx
movzx ecx, word ptr [r14 + rbx * 8 + PLACE_tiles]
cmp ecx, 7482
je 6f
cmp ecx, 2398
je 6f
cmp ecx, 3682
jne 7f
6: test rax, rax
jz 9f
mov edi, ebx
GO on_sale
7: cmp ecx, 3898
jne 9f
test rax, rax
jz 1f
cmp byte ptr [rax], 'j'
je 4f
cmp word ptr [rax], 'c' + 'l' * 256
je 5f
mov edi, ebx
GO on_sale
5: GO clean_buy
4: GO jim_take
1: KEYNUM dial
jc 9f
AT rbp, phones
2: cmp dword ptr [rbp], 0
je 3f
cmp [rbp], eax
lea rbp, [rbp + 8]
jne 2b
call tile_page
sub rbp, 4
FOLLOW rbp
call rax
GO page_send
3: BUBBLE phone_silent
9: RET
END

FN tile_far_by
push rsi
call stand_tile
pop rsi
mov edi, ebx
GO tile_near
END

FN jim_pick
call today
xor edx, edx
mov ecx, quests_rows
div ecx
AT rsi, quests
mov edx, [rsi + rdx * 4]
movzx ecx, dx
shr edx, 16
AT rsi, jim_rows
mov [rsi], ecx
neg edx
mov [rsi + 4], edx
imul eax, eax, 5
add eax, 3
xor edx, edx
mov r8d, quests_rows
div r8d
AT rdi, quests
mov eax, [rdi + rdx * 4]
movzx edx, ax
cmp edx, ecx
jne 1f
mov eax, [rdi]
cmp ax, cx
jne 1f
mov eax, [rdi + 4]
1: movzx edx, ax
shr eax, 16
neg eax
mov [rsi + 8], edx
mov [rsi + 12], eax
RET
END

FN jim_page, rbp
call today
mov rcx, [r15 + PLAYER_account]
cmp [rcx + STAT_jim_day], eax
jne 1f
SHOW dlg_jim_done
RET
1: call jim_pick
SHOW dlg_jim
xor ebp, ebp
2: AT rsi, jim_rows
mov esi, [rsi + rbp * 8]
call bag_count
AT rsi, jim_rows
mov ecx, [rsi + rbp * 8]
mov edx, [rsi + rbp * 8 + 4]
neg edx
mov r8d, ecx
ITEM_NAME r8
SHOW dlg_jim_row, num rdx, str r8, num rcx, num rax
inc ebp
cmp ebp, 2
jb 2b
SHOW dlg_jim_end
RET
END

FN jim_take, rbx
call today
mov ebx, eax
mov rcx, [r15 + PLAYER_account]
cmp [rcx + STAT_jim_day], eax
je 9f
call jim_pick
AT rsi, jim_rows
mov edx, 2
call bag_plan
jc 8f
call bag_take
AT rsi, jim_rows
mov edx, 2
call changes_tell
mov rcx, [r15 + PLAYER_account]
mov [rcx + STAT_jim_day], ebx
TOUCH rcx
mov edi, JIM_PRIZE
mov esi, 1
call bag_give
call keep_now
BUBBLE jim_thanks
9: RET
8: BUBBLE jim_short
RET
END

FN tv_left
call today
mov rcx, [r15 + PLAYER_account]
cmp [rcx + STAT_tv_day], eax
je 1f
mov [rcx + STAT_tv_day], eax
and dword ptr [rcx + STAT_tv_used], 0
1: mov eax, TV_SHOWS
sub eax, [rcx + STAT_tv_used]
RET
END

FN tv_page
call tv_left
SHOW dlg_tv, num rax
RET
END

FN on_tv
movzx eax, word ptr [r14 + rdi * 8 + PLACE_tiles]
cmp eax, 9466
jne 9f
call tv_left
jbe 8f
inc dword ptr [rcx + STAT_tv_used]
TOUCH rcx
mov edi, 2
call dice
lea edi, [rax * 2 + TV_PRIZE]
mov esi, 1
push rdi
call bag_give
pop rcx
ITEM_NAME rcx
BUBBLE tv_won, str rcx
9: RET
8: BUBBLE tv_over
RET
END

FN use_growpedia, rbx, rbp, r12
call page_begin
SHOW dlg_tasks
AT rbx, tasks
xor ebp, ebp
1: mov rcx, [r15 + PLAYER_account]
mov eax, [rbx]
mov eax, [rcx + rax]
mov edx, [rbx + 4]
cmp eax, edx
cmova eax, edx
lea rsi, [rbx + 12]
push rax
FOLLOW rsi
mov r8, rax
pop rax
movzx ecx, word ptr [rbx + 8]
ITEM_NAME rcx
movzx r9d, word ptr [rbx + 10]
SHOW dlg_task, str r8, num rax, num rdx, num r9, str rcx
mov rcx, [r15 + PLAYER_account]
bt dword ptr [rcx + STAT_tasks], ebp
jc 2f
mov eax, [rbx]
mov eax, [rcx + rax]
cmp eax, [rbx + 4]
jb 3f
SHOW dlg_task_take, num rbp
jmp 3f
2: SHOW dlg_task_done
3: add rbx, 16
inc ebp
cmp ebp, tasks_count
jb 1b
SHOW dlg_tasks_end
call page_send
stc
RET
END

FN on_tasks, rbx, rbp
mov esi, GROWPEDIA
call bag_count
jc 9f
KEYNUM button
jc 9f
cmp eax, tasks_count
jae 9f
mov ebp, eax
shl eax, 4
AT rbx, tasks
add rbx, rax
mov rcx, [r15 + PLAYER_account]
mov eax, [rbx]
mov eax, [rcx + rax]
cmp eax, [rbx + 4]
jb 9f
bts dword ptr [rcx + STAT_tasks], ebp
jc 9f
TOUCH rcx
movzx edi, word ptr [rbx + 8]
movzx esi, word ptr [rbx + 10]
call bag_give
call use_growpedia
9: RET
END

FN wand_target
call stander
jc 2f
mov rcx, [rax + PLAYER_account]
mov cl, [rcx + ACCOUNT_role]
mov rdx, [r15 + PLAYER_account]
cmp cl, [rdx + ACCOUNT_role]
cmc
jnc 3f
2: BUBBLE wand_nobody
stc
3: RET
END

FN wand_until
mov rax, [rip + now_s]
add rax, WAND_SECONDS
RET
END

FN use_ban_wand, rbx, r15
mov edi, CAN_BAN
call can
jc 9f
call wand_target
jc 9f
mov r15, rax
mov rbx, [rax + PLAYER_account]
call wand_until
mov [rbx + ACCOUNT_banned_until], rax
mov byte ptr [rbx + ACCOUNT_marked], 1
mov byte ptr [rbx + ACCOUNT_ban_reason], 0
TOUCH rbx
TELL_WORLD wand_banned, str [r15+PLAYER_name]
call keep_now
mov rdi, rbx
call ban_line
mov rsi, rax
call login_deny
9: stc
RET
END

FN use_curse_wand, rbx, r15
mov edi, CAN_KICK
call can
jc 9f
call wand_target
jc 9f
mov r15, rax
mov rbx, [rax + PLAYER_account]
call wand_until
mov [rbx + STAT_cursed], eax
TOUCH rbx
TELL_WORLD curse_told, str [r15+PLAYER_name]
TELL curse_you
AT rsi, hell_name
xor edi, edi
call world_go
9: stc
RET
END

FN use_screamer
mov edi, QUOTA_broadcast
call quota_check
jc 9f
mov edi, 5
call dice
AT rsi, screams
1: dec eax
js 3f
2: inc rsi
cmp byte ptr [rsi - 1], 0
jne 2b
jmp 1b
3: call shout
clc
9: RET
END
