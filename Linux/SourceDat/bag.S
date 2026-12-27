#include "core.inc"
#include "feats.inc"
.equ GROWTOKEN, 1486

.equ MEGAPHONE, 2480

FN bag_send
mov eax, 0x09
call out_begin
mov ecx, [r15 + PLAYER_netid]
mov [rdi + HEAD_netid], ecx
mov rsi, [r15 + PLAYER_account]
mov byte ptr [rdi], 1
mov eax, [rsi + ACCOUNT_purse + PURSE_slots]
mov [rdi + 1], eax
mov ecx, [rsi + ACCOUNT_purse + PURSE_used]
mov [rdi + 5], cx
add rdi, 7
add rsi, ACCOUNT_purse + PURSE_items
rep movsd
GO post_me
END

FN gems_send
call client_of
mov rdx, [r15 + PLAYER_account]
mov rcx, [rdx + ACCOUNT_purse + PURSE_gems]
cmp dword ptr [rax + CLIENT_gem_bits], 64
jne 1f
mov eax, [rip + now_s]
xor edx, edx
mov edi, 86400
div edi
cvtsi2ss xmm0, edx
movd eax, xmm0
SAY me, gems_wide, big rcx, big 1, big 0, big rax, big 0
RET
1: mov eax, 0x7fffffff
cmp rcx, rax
cmova rcx, rax
SAY me, gems, big rcx, big 1, big 1
RET
END

FN bag_fits
push rsi
push rsi
mov [rsp], edi
mov [rsp + 4], esi
mov rsi, rsp
mov edx, 1
call bag_plan
pop rdx
pop rdx
RET
END

FN bag_move, rbx
mov ebx, edi
cmp edi, [r15 + PLAYER_planting]
jne 2f
test esi, esi
jns 2f
GO remote_spend
2: call bag_fits
jc 1f
call bag_take
mov esi, ebx
call bag_count
clc
1: RET
END

FN bag_tell, rbx, rbp
mov ebx, edi
mov ebp, esi
test esi, esi
jz 3f
cmp edi, [r15 + PLAYER_planting]
je 3f
cmp edi, GEM_ITEM
jne 1f
GO gems_send
1: mov eax, 0x0D
call out_begin
mov [rdi + HEAD_id], ebx
mov [rdi + HEAD_more], bpl
neg ebp
js 2f
mov byte ptr [rdi + HEAD_more], 0
mov [rdi + HEAD_less], bpl
call post_me
mov edi, ebx
GO clothes_check
2: GO post_me
3: RET
END

FN bag_change, rbx, rbp
mov ebx, edi
mov ebp, esi
call bag_move
jc 1f
push rax
mov edi, ebx
mov esi, ebp
call bag_tell
pop rax
clc
1: RET
END

FN bag_give, rbx, rbp
mov ebx, edi
mov ebp, esi
cmp edi, GROWTOKEN
jne 2f
FEAT F_TOKEN, esi
mov edi, ebx
mov esi, ebp
2: call bag_change
jnc 1f
call feet
mov edi, ebx
mov esi, ebp
GO drop_put
1: RET
END

FN item_tradable
mov eax, edi
ITEM_AT rax
cmp byte ptr [rax + ITEM_kind], 2
jb 1f
bt dword ptr [rax + ITEM_class], 7
1: RET
END

FN item_keep
mov eax, edi
ITEM_AT rax
cmp byte ptr [rax + ITEM_kind], 2
RET
END

FN item_owned, rbx
KEYNUM itemID
jc 1f
mov ebx, eax
cmp eax, [rip + item_count]
cmc
jc 1f
mov esi, eax
call bag_count
mov ecx, eax
mov eax, ebx
1: RET
END

FN trade_free
cmp qword ptr [r15 + PLAYER_trade], 0
je 1f
TELL trade_blocks_items
stc
1: RET
END

FN on_drop
AT rdi, dlg_drop
AT rsi, item_tradable
AT rdx, item_cannot_leave
GO item_ask
END

FN on_trash
AT rdi, dlg_trash
AT rsi, item_keep
AT rdx, item_cannot_trash
GO item_ask
END

FN item_ask
call trade_free
jc 1f
GO item_show
1: RET
END

FN item_show, rbx, rbp, r12, r13
mov rbx, rdi
mov r12, rsi
mov r13, rdx
call item_owned
jc 1f
mov ebp, eax
mov edi, eax
mov rax, r12
mov rdx, r13
mov r12d, ecx
call item_allowed
jc 1f
call page_begin
mov eax, ebp
ITEM_NAME rax
mov rsi, rbx
SHOW , str rax, num rbp, num r12
GO page_send
1: RET
END

FN item_allowed, rbx, rbp
mov ebx, edi
mov rbp, rdx
call rax
jnc 1f
mov eax, ebx
ITEM_NAME rax
mov rsi, rbp
LINE , str rax
SAY me, overlay, str rax
stc
1: RET
END

FN item_amount, rbx, rbp
call trade_free
jc 1f
call item_owned
jc 1f
mov ebx, eax
mov ebp, ecx
KEYNUM count
jc 1f
cmp eax, 1
jl 2f
cmp eax, ebp
cmova eax, ebp
mov ecx, eax
mov eax, ebx
clc
1: RET
2: stc
RET
END

FN ahead
call feet
lea eax, [rdx + 32]
lea esi, [rdx - 32]
test dword ptr [r15 + PLAYER_facing], FACING_LEFT
cmovnz eax, esi
mov r8d, [r14 + PLACE_wide]
shl r8d, 5
cmp eax, r8d
cmovb edx, eax
RET
END

FN on_drop_item, rbx, rbp
test dword ptr [r14 + LIVE_jams], JAM_DROPS
jz 1f
BUBBLE drops_off
RET
1: call item_amount
jc 9f
mov ebx, eax
mov ebp, ecx
mov edi, eax
AT rax, item_tradable
AT rdx, item_cannot_leave
call item_allowed
jc 9f
mov edi, ebx
mov esi, ebp
call maw_eat
jc 9f
call ahead
mov eax, [r15 + PLAYER_netid]
inc eax
mov [rip + thrower], eax
mov edi, ebx
mov esi, ebp
call drop_put
and dword ptr [rip + thrower], 0
push rax
sub ebp, eax
mov edi, ebx
mov esi, ebp
neg esi
call bag_change
mov edi, 1
mov esi, ebx
mov edx, ebp
call cam_log
mov edi, ebx
mov esi, ebp
AT rdx, haul_dropped
xor ecx, ecx
call haul
pop rax
test eax, eax
jz 9f
LINE drop_partial, num rbp
SAY me, overlay, str rax
9: RET
END

FN on_trash_item, rbx, rbp
call item_amount
jc 9f
mov ebx, eax
mov ebp, ecx
mov edi, eax
AT rax, item_keep
AT rdx, item_cannot_trash
call item_allowed
jc 9f
mov edi, ebx
mov esi, ebp
neg esi
call bag_change
ITEM_NAME rbx
TELL trash_done, num rbp, str rbx, num 0
9: RET
END

FN on_use_item, rbx
mov ebx, [rsi + HEAD_id]
mov eax, ebx
call just_chosen
je 9f
cmp ebx, [rip + item_count]
jae 9f
mov edi, ebx
call clothes_use
jnc 9f
mov edi, ebx
call goods_tap
jnc 9f
mov esi, ebx
call bag_count
jc 9f
cmp ebx, MEGAPHONE
jne 1f
GO megaphone_open
1: mov edi, ebx
call blast_named
jc 9f
mov edi, ebx
GO blast_open
9: RET
END

FN on_favorite, rbx, rbp
KEYNUM id
jc 9f
mov ebx, eax
test eax, eax
jz 9f
cmp eax, [rip + item_count]
jae 9f
mov rbp, [r15 + PLAYER_account]
lea rdi, [rbp + ACCOUNT_profile + PROFILE_favorites]
mov ecx, FAVORITES
repne scasw
jne 1f
mov rsi, rdi
sub rdi, 2
rep movsw
mov [rdi], cx
xor eax, eax
jmp 2f
1: mov esi, ebx
call bag_count
jc 9f
lea rdi, [rbp + ACCOUNT_profile + PROFILE_favorites]
xor eax, eax
mov ecx, FAVORITES
repne scasw
jne 3f
mov [rdi - 2], bx
inc eax
2: SAY me, favorite, big rbx, big rax
TOUCH rbp
9: RET
3: NOTICE favorite_full, num FAVORITES
RET
END

FN favorites_send, rbx
mov ebx, FAVORITES * 2
1: mov rcx, [r15 + PLAYER_account]
movzx eax, word ptr [rcx + rbx + ACCOUNT_profile + PROFILE_favorites - 2]
test eax, eax
jz 2f
SAY me, favorite, big rax, big 1
2: sub ebx, 2
jnz 1b
RET
END

FN on_favorite_help
call page_begin
SHOW dlg_favorites
GO page_send
END

.macro FACT bit, text
.long \bit
LINK \text
.endm


CONST
.balign 4
facts:
FACT 0x01, dlg_info_flip
FACT 0x02, dlg_info_wrench
FACT 0x04, dlg_info_seedless
FACT 0x08, dlg_info_keep
FACT 0x10, dlg_info_transmute
FACT 0x20, dlg_info_zombie
FACT 0x80, dlg_info_locked_world
facts_end:

.equ IS_AREA_FACT, 0x0E
.equ RARITY_NONE, 999

FN on_info, rbx, rbp
KEYNUM itemID
jc 9f
mov ebx, eax
cmp eax, [rip + item_count]
jae 9f
call page_begin
mov eax, ebx
ITEM_NAME rax
mov ecx, ebx
ITEM_ABOUT rcx
SHOW dlg_info, str rax, num rbx, str rcx
mov edi, ebx
call hunt_tell
mov edi, ebx
call goods_part
jc 6f
SHOW dlg_info_use
6: mov ebp, ebx
ITEM_AT rbx
movzx eax, word ptr [rbx + ITEM_rarity]
cmp eax, RARITY_NONE
jae 1f
SHOW dlg_info_rarity, num rax
mov eax, ebp
call chi_of
AT rcx, chi_names
lea rcx, [rcx + rax * 4]
FOLLOW rcx
SHOW dlg_info_chi, str rax
1: movzx ebp, byte ptr [rbx + ITEM_traits]
cmp ebp, IS_AREA_FACT
jne 2f
SHOW dlg_info_lock
jmp 5f
2: AT rbx, facts
3: test [rbx], ebp
jz 4f
lea rcx, [rbx + 4]
FOLLOW rcx
mov rsi, rax
SHOW
4: add rbx, 8
AT rax, facts_end
cmp rbx, rax
jb 3b
5: SHOW dlg_info_end
GO page_send
9: RET
END
