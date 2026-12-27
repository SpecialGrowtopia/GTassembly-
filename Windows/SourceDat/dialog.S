#include "core.inc"
#include "button.inc"

.equ DAY, 86400
.equ MINUTE, 60000
.equ TABS, 3
.equ LANDS_MOST, 200
.equ PRICE_MOST, 200
.equ FIND_PREFIX, 25
.equ TAB_PREFIX, 14

.macro EFFECT bit, text
.long \bit
LINK \text
.endm

CONST
.balign 4
popup_buttons:
BUTTON acceptlock, lock_accept
BUTTON my_worlds, worlds_show
BUTTON billboard_edit, billboard_open
BUTTON seed_diary_customization, diary_open
BUTTON open_worldlock_storage, vault_open
BUTTON trade, trade_ask, 1
BUTTON sendpm, message_open, 1
BUTTON friend_add, friend_ask, 1
BUTTON show_clothes, clothes_open, 1
BUTTON ignore_player, ignore_flip, 1
BUTTON report_player, report_send, 1
BUTTON guild_invite, guild_call, 1
BUTTON pet_fight, pet_call, 1
BUTTON surgery, op_on_player, 1
BUTTON transform, shape_open
BUTTON title_edit, title_open
BUTTON emojis, emojis_open
popup_buttons_end:
effects:
EFFECT STATUS_TAPED, player_effect_taped
EFFECT STATUS_GHOST, player_effect_ghost
EFFECT STATUS_JUMP, player_effect_double_jump
effects_end:
diary_page: .asciz "show_seed_diary_ui"
find_button: .ascii "searchableItemListButton_"
tab_button: .ascii "myWorldsUiTab_"

ROOM land_text, WORLD_NAME+8

FN on_wrench, rbx, rbp, r12
KEYNUM netid
jc 9f
mov edi, eax
call player_here
jc 9f
mov rbx, rax
mov r12, [rax + PLAYER_account]
movzx ebp, word ptr [r12 + ACCOUNT_level]
call page_begin
mov eax, ebp
call level_need
mov ecx, [rbx + PLAYER_netid]
SHOW dlg_player, num rcx, str [rbx+PLAYER_name], num rbp, num [r12+ACCOUNT_xp], num rax
cmp rbx, r15
je 1f
mov rdi, [r15 + PLAYER_account]
mov esi, [r12 + ACCOUNT_id]
call ignores
AT rax, dlg_other_ignore
AT rcx, dlg_other_unignore
cmovc rax, rcx
SHOW dlg_other, str [rbx+PLAYER_name], num rbp, str rax
mov rdi, rbx
call pets_ready
jc 4f
mov rdi, r15
call pets_ready
jc 4f
SHOW dlg_other_pet
4: cmp dword ptr [rbx + PLAYER_guild], 0
je 3f
lea rcx, [rbx + PLAYER_guild_name]
SHOW dlg_other_guild, str rcx
jmp 2f
3: cmp dword ptr [r15 + PLAYER_guild_grade], 2
jb 2f
SHOW dlg_other_invite
jmp 2f
1: call self_page
2: call op_button
SHOW dlg_player_end
GO page_send
9: RET
END

FN self_page, rbx, rbp, r12
cmp dword ptr [r15 + PLAYER_offer_count], 0
je 1f
movzx edi, word ptr [r15 + PLAYER_offers]
call lock_name
SHOW dlg_self_accept, str rax
1: SHOW dlg_self_menu
xor edi, edi
call shape_find
jc 4f
SHOW dlg_self_shape
4:
SHOW_ROWS dlg_self_tile, dlg_self_tiles_first
SHOW dlg_self_awards, num 0, num 0
SHOW_ROWS dlg_self_tile, dlg_self_tiles_last
mov rbx, [r15 + PLAYER_account]
mov rax, [rip + now_s]
sub rax, [rbx + ACCOUNT_born]
xor edx, edx
mov ecx, DAY
div rcx
mov r12, rax
mov rax, [rip + now_ms]
sub rax, [r15 + PLAYER_since]
xor edx, edx
mov ecx, MINUTE
div rcx
mov rbp, rax
call stand_tile
lea rax, [r14 + PLACE_name]
SHOW dlg_self_facts, str rax, num rcx, num rdx, num [rbx+ACCOUNT_purse+PURSE_used], num [rbx+ACCOUNT_purse+PURSE_slots], num [rbx+ACCOUNT_profile+PROFILE_fires], num rbp, num r12
AT rbx, effects
2: mov eax, [rbx]
test [r15 + PLAYER_status], eax
jz 3f
lea rcx, [rbx + 4]
FOLLOW rcx
SHOW dlg_self_effect, str rax
3: add rbx, 8
AT rax, effects_end
cmp rbx, rax
jb 2b
GO buffs_page
END

FN on_popup, rbx
KEY button
jc 9f
mov rsi, rax
AT rbx, popup_buttons
AT r9, popup_buttons_end
mov r8d, BUTTON_SIZE
call row_find
jnc 1f
GO system_later
1: xor edi, edi
cmp byte ptr [rbx + BUTTON_act], 0
je 2f
KEYNUM netID
jc 9f
mov edi, eax
call player_here
jc 9f
cmp rax, r15
je 9f
mov rdi, rax
2: add rbx, 4
FOLLOW rbx
GO rax
9: RET
END

FN diary_open
SAY me, page, at diary_page
RET
END

FN message_open, rbx
mov rbx, rdi
call page_begin
mov rax, [rbx + PLAYER_account]
SHOW dlg_message, str [rbx+PLAYER_name], num [rax+ACCOUNT_id]
GO page_send
END

FN clothes_open, rbx, rbp, r12
mov rbx, [rdi + PLAYER_account]
call page_begin
lea rax, [rbx + ACCOUNT_name]
SHOW dlg_clothes, str rax
xor ebp, ebp
xor r12d, r12d
1: movzx eax, word ptr [rbx + rbp * 2 + ACCOUNT_profile + PROFILE_clothes]
or r12d, eax
test eax, eax
jz 2f
mov ecx, eax
ITEM_NAME rcx
SHOW dlg_clothes_item, str rcx, num rax
2: inc ebp
cmp ebp, SLOTS_WORN
jb 1b
test r12d, r12d
jnz 3f
SHOW dlg_clothes_none
3: SHOW dlg_clothes_end
GO page_send
END

FN billboard_open, rbx
call page_begin
SHOW dlg_billboard
mov rbx, [r15 + PLAYER_account]
add rbx, ACCOUNT_profile
movzx eax, word ptr [rbx + PROFILE_billboard_item]
test eax, eax
jz 1f
mov ecx, eax
ITEM_NAME rcx
SHOW dlg_billboard_item, str rcx, num rax
1: movzx eax, byte ptr [rbx + PROFILE_billboard_flags]
mov ecx, eax
and ecx, BILLBOARD_SHOWN
mov edx, eax
shr edx, 1
and edx, 1
shr eax, 2
and eax, 1
mov r8d, eax
xor r8d, 1
movzx edi, word ptr [rbx + PROFILE_billboard_price]
cmp edi, 1
adc edi, 0
SHOW dlg_billboard_form, num rcx, num rdx, num rdi, num r8, num rax
GO page_send
END

FN on_billboard, rbx, rbp, r12, r13
mov rbx, [r15 + PLAYER_account]
movzx ebp, word ptr [rbx + ACCOUNT_profile + PROFILE_billboard_item]
KEY billboard_item
jc 2f
cmp byte ptr [rax], 0
je 1f
KEYNUM billboard_item
jc 2f
cmp eax, [rip + item_count]
jae 9f
mov ebp, eax
test eax, eax
jz 2f
mov edi, eax
AT rax, item_tradable
AT rdx, item_cannot_leave
call item_allowed
jnc 2f
9: RET
1: xor ebp, ebp
2: xor r13d, r13d
CHECK billboard_toggle, BILLBOARD_SHOWN
CHECK billboard_buying_toggle, BILLBOARD_BUYING
CHECK chk_perlock, BILLBOARD_PER_LOCK
CHECK chk_peritem, BILLBOARD_PER_LOCK*2
movzx r12d, word ptr [rbx + ACCOUNT_profile + PROFILE_billboard_price]
CLAMP setprice, 1, PRICE_MOST
cmovnc r12d, eax
cmp r12d, 1
adc r12d, 0
movzx ecx, byte ptr [rbx + ACCOUNT_profile + PROFILE_billboard_flags]
and ecx, BILLBOARD_PER_LOCK
mov eax, r13d
and eax, BILLBOARD_PER_LOCK * 3
jz 3f
xor ecx, BILLBOARD_PER_LOCK
cmp eax, BILLBOARD_PER_LOCK * 3
je 3f
mov ecx, eax
and ecx, BILLBOARD_PER_LOCK
3: and r13d, BILLBOARD_SHOWN | BILLBOARD_BUYING
or r13d, ecx
mov [rbx + ACCOUNT_profile + PROFILE_billboard_item], bp
mov [rbx + ACCOUNT_profile + PROFILE_billboard_price], r12w
mov [rbx + ACCOUNT_profile + PROFILE_billboard_flags], r13b
TOUCH rbx
mov rdi, [r14 + LIVE_present]
GO board_send
END

FN land_each, rbx, rbp, r12, r13
mov r13d, LANDS_MOST
mov r12, rdi
mov rax, [r15 + PLAYER_account]
mov rbx, [rax + ACCOUNT_worlds + BUF_data]
mov rbp, [rax + ACCOUNT_worlds + BUF_used]
add rbp, rbx
1: cmp rbx, rbp
jae 2f
mov ecx, [rbx]
lea rsi, [rbx + 4]
lea rbx, [rsi + rcx]
AT rdi, land_text
rep movsb
mov [rdi], cl
AT rsi, land_text
call r12
jc 2f
dec r13d
jnz 1b
2: RET
END

FN land_button
SHOW dlg_worlds_row, at land_text, at land_text
RET
END

FN land_same
KEY button
mov rdi, rax
AT rsi, land_text
call text_same
jne 1f
stc
RET
1: clc
RET
END

FN worlds_show, rbx, rbp
mov ebx, edi
call page_begin
SHOW dlg_worlds
xor ebp, ebp
1: xor eax, eax
cmp ebp, ebx
sete al
SHOW dlg_worlds_tab, num rbp, num rax
inc ebp
cmp ebp, TABS
jb 1b
AT rsi, dlg_worlds_home
cmp ebx, 1
je 3f
AT rsi, dlg_worlds_favorite
ja 3f
SHOW dlg_worlds_locked
mov rax, [r15 + PLAYER_account]
AT rsi, dlg_worlds_none
cmp qword ptr [rax + ACCOUNT_worlds + BUF_used], 0
je 3f
AT rdi, land_button
call land_each
jmp 4f
3: SHOW
4: SHOW dlg_worlds_end
GO page_send
END

FN on_worlds_button, rbx
KEY button
jc 9f
mov rbx, rax
mov rsi, rax
AT rdi, tab_button
mov ecx, TAB_PREFIX
repe cmpsb
jne 1f
movzx edi, word ptr [rsi]
sub edi, '0'
cmp edi, TABS
jae 9f
GO worlds_show
1: AT rdi, land_same
call land_each
jnc 9f
test r14, r14
jz 2f
lea rdi, [r14 + PLACE_name]
mov rsi, rbx
call text_same
jne 2f
TELL worlds_already_here, str rbx
9: RET
2: mov edi, QUOTA_travel
call quota_check
jc 9b
mov rsi, rbx
xor edi, edi
GO world_go
END

FN on_find
call page_begin
SHOW dlg_find
GO page_send
END

FN on_find_item, rbx
KEY button
jc 9f
mov rsi, rax
AT rdi, find_button
mov ecx, FIND_PREFIX
repe cmpsb
jne 9f
mov rdi, rsi
1: mov al, [rdi]
inc rdi
test al, al
jz 9f
cmp al, '_'
jne 1b
mov byte ptr [rdi - 1], 0
call number_read
jc 9f
mov ecx, [rip + item_count]
cmp rax, rcx
jae 9f
mov ebx, eax
mov edi, CAN_ITEMS
call can
jc 9f
mov edi, ebx
AT rax, item_keep
AT rdx, find_refused
call item_allowed
jc 9f
mov esi, ebx
call bag_count
mov esi, STACK_MAX
sub esi, eax
mov edi, ebx
call bag_change
jnc 9f
SAY me, overlay, at find_no_room
9: RET
END
