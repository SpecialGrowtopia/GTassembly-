#include "core.inc"
#include "tables/table.inc"
#include "feats.inc"

.equ WIZARD, 1790
.equ LEGEND_LEVEL, 40
.equ LEGENDS, 9
.equ STEPS, 20
.equ GEMS, 112
.equ ORB, 1794

CONST
#include "tables/legends.inc"

FN legend_row
mov rdx, [r15 + PLAYER_account]
mov eax, [rdx + STAT_legend]
cmp eax, 1
jb 1f
movzx ecx, al
shr eax, 8
imul eax, eax, STEPS
lea eax, [rax + rcx - STEPS]
AT rcx, errands
lea rcx, [rcx + rax * 8]
clc
1: RET
END

FN legend_name
mov rdx, [r15 + PLAYER_account]
movzx eax, byte ptr [rdx + STAT_legend + 1]
AT rcx, legends
lea rcx, [rcx + rax * 8 - 8]
FOLLOW rcx
RET
END

FN feat, rbx, rbp, r12
mov ebx, edi
mov ebp, esi
mov r12d, edx
call perk_give
call day_feat
mov edi, ebx
mov esi, ebp
call winter_feat
mov edi, ebx
mov esi, ebp
call ring_feat
mov edi, ebx
mov esi, ebp
call pass_feat
call legend_row
jc 3f
cmp [rcx + 6], bx
jne 3f
mov eax, [rcx]
mov ecx, [rdx + STAT_legend_count]
cmp ecx, eax
jae 3f
add ecx, ebp
cmp ecx, eax
cmovae ecx, eax
mov [rdx + STAT_legend_count], ecx
TOUCH rdx
jb 3f
TELL legend_ready
3: mov edi, ebx
mov esi, r12d
GO hunt_feat
END

FN wizard_owner
movzx edi, word ptr [r14 + PLACE_head + WORLDHEAD_lock_tile]
test edi, edi
jz 1f
call lock_place_of
cmp eax, RANK_OWNER
je 2f
1: stc
2: RET
END

FN wizard_page, rbp, r12, r13
call wizard_owner
jnc 1f
SHOW dlg_legend_owner
RET
1: call legend_row
mov rbp, rdx
jnc 5f
cmp word ptr [rbp + ACCOUNT_level], LEGEND_LEVEL
jae 2f
SHOW dlg_legend_young
RET
2: SHOW dlg_legend_pick
xor r12d, r12d
3: AT rcx, legends
lea rcx, [rcx + r12 * 8]
FOLLOW rcx
inc r12d
SHOW dlg_legend_road, num r12, str rax
bt [rbp + STAT_legend_done], r12d
jnc 4f
SHOW dlg_legend_done
4: cmp r12d, LEGENDS
jb 3b
SHOW dlg_legend_end
RET
5: mov r12, rcx
movzx eax, word ptr [r12 + 4]
mov r13d, [r12]
test eax, eax
jz 6f
ITEM_NAME rax
LINE legend_bring, num r13, str rax
jmp 7f
6: movzx eax, word ptr [r12 + 6]
AT rcx, deeds
lea rcx, [rcx + rax * 4 - 4]
FOLLOW rcx
mov rsi, rax
LINE , num r13
7: push rax
call legend_name
pop rcx
movzx edx, byte ptr [rbp + STAT_legend]
inc edx
mov esi, [rbp + STAT_legend_count]
SHOW dlg_legend_now, str rax, num rdx, str rcx, num rsi, num r13
cmp word ptr [r12 + 4], 0
je 8f
SHOW dlg_legend_give
jmp 9f
8: cmp [rbp + STAT_legend_count], r13d
jb 9f
SHOW dlg_legend_next
9: SHOW dlg_legend_quit
RET
END

FN on_legend, rbx, rbp
mov ebx, edi
cmp word ptr [r14 + rbx * 8 + PLACE_tiles], WIZARD
jne 9f
call wizard_owner
jc 9f
KEY button
jc 9f
mov ebp, [rax]
call legend_row
mov rcx, rdx
setnc al
cmp bpl, 'q'
je 1f
test al, al
jz 9f
cmp bpl, 'g'
je 3f
cmp bpl, 'l'
je 4f
cmp bpl, 's'
jne 9f
and dword ptr [rcx + STAT_legend], 0
TOUCH rcx
jmp 8f
1: test al, al
jnz 9f
cmp word ptr [rcx + ACCOUNT_level], LEGEND_LEVEL
jb 9f
shr ebp, 8
movzx eax, bp
sub eax, '1'
cmp eax, LEGENDS
jae 9f
inc eax
shl eax, 8
mov [rcx + STAT_legend], eax
and dword ptr [rcx + STAT_legend_count], 0
TOUCH rcx
call legend_name
TELL legend_begun, str rax
jmp 8f
3: call legend_give
jmp 8f
4: call page_begin
mov edi, ebx
call tile_page
SHOW dlg_legend_sure
GO page_send
8: cmp word ptr [r14 + rbx * 8 + PLACE_tiles], WIZARD
jne 9f
mov edi, ebx
GO tile_wrench
9: RET
END

FN legend_give, rbp, r12, r13
call legend_row
mov r12, rcx
mov rbp, rdx
mov r13d, [r12]
sub r13d, [rbp + STAT_legend_count]
jbe 5f
movzx edi, word ptr [r12 + 4]
test edi, edi
jz 9f
call legend_take
AT rcx, likes
mov edx, likes_rows
1: movzx eax, word ptr [rcx + 2]
cmp ax, [r12 + 4]
jne 2f
push rcx
push rdx
movzx edi, word ptr [rcx]
call legend_take
pop rdx
pop rcx
2: add rcx, 4
dec edx
jnz 1b
mov eax, [r12]
sub eax, [rbp + STAT_legend_count]
cmp eax, r13d
jne 3f
BUBBLE legend_empty
RET
3: xchg r13d, eax
sub eax, r13d
movzx ecx, word ptr [r12 + 4]
ITEM_NAME rcx
TELL legend_took, num rax, str rcx, num r13
test r13d, r13d
jnz 9f
5: and dword ptr [rbp + STAT_legend_count], 0
inc byte ptr [rbp + STAT_legend]
TOUCH rbp
movzx eax, byte ptr [rbp + STAT_legend]
TELL legend_step, num rax
cmp byte ptr [rbp + STAT_legend], STEPS
je legend_finish
9: RET
legend_finish:
call legend_name
TELL_WORLD legend_ended, str [r15+PLAYER_name], str rax
movzx eax, byte ptr [rbp + STAT_legend + 1]
bts [rbp + STAT_legend_done], eax
and dword ptr [rbp + STAT_legend], 0
AT rcx, legends
movzx edi, word ptr [rcx + rax * 8 - 4]
push rbp
push rbp
lea rbp, [r14 + rbx * 8 + PLACE_tiles]
push rdi
call tile_gone
mov edi, ebx
call tile_send
pop rdi
pop rbp
pop rbp
test edi, edi
jz 6f
mov esi, 1
GO bag_give
6: AT rsi, legend_title
lea rdi, [rbp + ACCOUNT_profile + PROFILE_title]
mov ecx, 10
rep movsb
TELL legend_title_got
GO name_send
END

FN legend_take, rbx
mov ebx, edi
mov rcx, [rbp + ACCOUNT_purse + PURSE_gems]
cmp edi, GEMS
je 1f
mov esi, edi
call bag_count
mov ecx, eax
1: mov eax, [r12]
sub eax, [rbp + STAT_legend_count]
cmp rcx, rax
cmova rcx, rax
test ecx, ecx
jz 9f
mov edi, ebx
mov ebx, ecx
mov esi, ecx
neg esi
call row_put
xor edx, edx
xchg edx, [rip + rows_used]
AT rsi, prize_rows
call goods_swap
jc 9f
add [rbp + STAT_legend_count], ebx
TOUCH rbp
9: RET
END
