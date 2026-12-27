#include "core.inc"

.equ LEGEND_DONE, 1
.equ TITLES, 17
.equ PER_ROW, 8

ROOM emoji_name, 32

FN title_open, rbx, rbp, r12
call page_begin
SHOW dlg_title
xor r12d, r12d
mov rcx, [r15 + PLAYER_account]
bt dword ptr [rcx + STAT_legend_done], LEGEND_DONE
jnc 1f
inc r12d
SHOW dlg_title_row, num r12, at legend_title
1: AT rbx, titles
mov ebp, TITLES
2: movzx esi, word ptr [rbx]
call bag_count
jc 3f
inc r12d
movzx eax, word ptr [rbx]
mov ecx, eax
ITEM_NAME rcx
SHOW dlg_title_row, num rax, str rcx
3: add rbx, 2
dec ebp
jnz 2b
test r12d, r12d
jnz 4f
SHOW dlg_title_none
4: mov rax, [r15 + PLAYER_account]
add rax, ACCOUNT_profile + PROFILE_title
cmp byte ptr [rax], 0
je 5f
SHOW dlg_title_now, str rax
5: SHOW dlg_title_end
GO page_send
END

FN on_title, rbx
mov edi, QUOTA_looks
call quota_check
jc 9f
KEYNUM button
jc 9f
cmp eax, 1
ja 1f
mov rbx, [r15 + PLAYER_account]
jb 3f
bt dword ptr [rbx + STAT_legend_done], LEGEND_DONE
jnc 9f
AT rsi, legend_title
GO title_flip
1: cmp eax, [rip + item_count]
jae 9f
mov edi, eax
GO title_tap
3: mov byte ptr [rbx + ACCOUNT_profile + PROFILE_title], 0
TOUCH rbx
GO name_send
9: RET
END

FN emojis_open, rbx, rbp, r12
mov rbp, [r15 + PLAYER_account]
call page_begin
SHOW dlg_emojis
AT rbx, emoticons
xor r12d, r12d
1: movzx eax, word ptr [rbx]
movzx ecx, byte ptr [rbx + 2]
add rbx, 3
mov rdx, rbx
2: inc rbx
cmp byte ptr [rbx - 1], 0
jne 2b
test eax, eax
jz 4f
bt [rbp + STAT_emotes], ecx
jc 3f
inc r12d
ITEM_NAME rax
SHOW dlg_emoji_locked, str rax
jmp 4f
3: push rax
push rax
AT rdi, emoji_name
mov rsi, rdx
5: lodsb
stosb
cmp al, '|'
jne 5b
mov byte ptr [rdi - 1], 0
pop rax
pop rax
ITEM_NAME rax
AT rdx, emoji_name
SHOW dlg_emoji_open, str rax, str rdx
4: AT rax, emoticons_end
cmp rbx, rax
jb 1b
SHOW dlg_emojis_end
GO page_send
END
