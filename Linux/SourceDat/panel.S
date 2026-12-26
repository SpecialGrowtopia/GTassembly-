#include "core.inc"
#include "sql.inc"
#include "deed.inc"

.equ PANEL_ICON, 32
.equ TAB_LABEL, 16
.equ ACT_LABEL, 24
.equ FIELD_LETTERS, NAME_SHOWN - 1
.equ FIELD_NUMBER, 1
.equ FIELD_GEMS, 2

ROOM save_text, DEED_TEXT_MOST + 1
ROOM gems_text, 32

.macro FIELD name, deed, offset, kind=0
LINK key_\name
.long DO_\deed, \offset, \kind
.endm

.macro ACT right, deed, amount, label
.long CAN_\right, (DO_\deed + 1) * PANEL_PRESS + \amount
.asciz "\label"
.org acts + act_count * ACT_LABEL
.set act_count, act_count + 1
.endm

CONST
.balign 4
views: LINK view_status
LINK view_edit
LINK view_bag
LINK view_worn
LINK view_acts
views_end:
.equ VIEWS, (views_end - views) / 4
.equ VIEW_BAG, 2

fields: FIELD fakename, fakename, ACCOUNT_profile+PROFILE_fakename
.equ FIELD_SIZE, . - fields
FIELD title, title, ACCOUNT_profile+PROFILE_title
FIELD level, level, ACCOUNT_level, FIELD_NUMBER
FIELD gems, setgems, ACCOUNT_purse+PURSE_gems, FIELD_GEMS
FIELD name, setname, ACCOUNT_name
fields_end:

.set act_count, 1
acts: ACT KICK, kick, 0, "Kick"
ACT MUTE, mute, 1, "Mute 1 hour"
ACT MUTE, mute, 24, "Mute 1 day"
ACT MUTE, mute, 168, "Mute 7 days"
ACT MUTE_LONG, mute, 0, "Mute forever"
ACT UNMUTE, unmute, 0, "Unmute"
ACT BAN, ban, 48, "Ban 2 days"
ACT BAN, ban, 168, "Ban 7 days"
ACT BAN_LONG, ban, 17496, "Ban 729 days"
ACT BAN_LONG, ban, 0, "Ban forever"
ACT UNBAN, unban, 0, "Unban"
acts_end:

tabs: .asciz "Status"
.org tabs + TAB_LABEL
.asciz "Edit"
.org tabs + 2 * TAB_LABEL
.asciz "Backpack"
.org tabs + 3 * TAB_LABEL
.asciz "Outfit"
.org tabs + 4 * TAB_LABEL
.asciz "Actions"
.globl tab_off, tab_free
tab_off: .asciz "off"
tab_free: .asciz "noflags"

FN panel_show, rbx, rbp, r12
mov rbx, rdi
mov ebp, esi
call page_begin
lea rax, [rbx + ACCOUNT_name]
LINE panel_title, str rax
SHOW dlg_head, str rax, num PANEL_ICON
lea eax, [rbp - PANEL_ITEM]
cmp eax, [rip + item_count]
jae 1f
SHOW dlg_panel_who, num [rbx+ACCOUNT_id], num rbp
lea edi, [rbp - PANEL_ITEM]
call view_item
jmp 5f
1: xor r12d, r12d
cmp ebp, VIEWS
cmovae ebp, r12d
SHOW dlg_panel_who, num [rbx+ACCOUNT_id], num rbp
2: AT rcx, tab_free
AT rdx, tab_off
cmp r12d, ebp
cmove rcx, rdx
imul eax, r12d, TAB_LABEL
AT rdx, tabs
add rax, rdx
SHOW dlg_panel_tab, num r12, str rax, str rcx
inc r12d
cmp r12d, VIEWS
jb 2b
test dword ptr [r15 + PLAYER_panel], PANEL_READY
jz 4f
xor r12d, r12d
3: SHOW dlg_panel_page, num r12
mov eax, r12d
call view_draw
inc r12d
cmp r12d, VIEWS
jb 3b
jmp 5f
4: mov eax, ebp
call view_draw
5: SHOW dlg_close, at panel_name_key
GO panel_send
END

FN view_draw
AT rcx, views
lea rcx, [rcx + rax * 4]
FOLLOW rcx
call rax
RET
END

FN fact
mov rax, rsi
SHOW dlg_fact, str rdi, str rax
RET
END

FN fact_time
AT rsi, fact_no
sub rcx, [rip + now_s]
jle 1f
add rcx, [rip + now_s]
push rdi
call span
pop rdi
mov rsi, rax
1: GO fact
END

FN view_status, rbp
mov rdi, rbx
call player_of
mov eax, 0
AT rsi, fact_no
jz 1f
AT rsi, fact_menu
test rcx, rcx
jz 1f
add rcx, PLACE_name
LINE fact_world, str rcx
mov rsi, rax
1: AT rdi, fact_online
call fact
movzx eax, byte ptr [rbx + ACCOUNT_role]
call role_label
mov rsi, rax
AT rdi, fact_role
call fact
movzx eax, word ptr [rbx + ACCOUNT_level]
mov ecx, eax
imul ecx, eax
lea ecx, [rcx + 2]
imul ecx, ecx, 50
SHOW dlg_fact_level, num rax, num [rbx+ACCOUNT_xp], num rcx
mov rax, [rbx + ACCOUNT_purse + PURSE_gems]
AT rdi, gems_text
call comma_put
mov rsi, rax
AT rdi, fact_gems
call fact
SHOW dlg_fact_bag, num [rbx+ACCOUNT_purse+PURSE_used], num [rbx+ACCOUNT_purse+PURSE_slots]
.irp what, fakename, title
AT rcx, alias_none
lea rsi, [rbx + ACCOUNT_profile + PROFILE_\what]
cmp byte ptr [rsi], 0
cmove rsi, rcx
AT rdi, fact_\what
call fact
.endr
mov rcx, [rbx + ACCOUNT_profile + PROFILE_muted_until]
AT rdi, fact_muted
call fact_time
mov rcx, [rbx + ACCOUNT_banned_until]
AT rdi, fact_banned
GO fact_time
END

FN role_label
call role_at
lea rcx, [rax + ROLEROW_tag]
FOLLOW rcx
AT rcx, role_plain
cmp byte ptr [rax], 0
cmove rax, rcx
RET
END

FN view_edit, rbp, r12
xor ebp, ebp
mov edi, CAN_RENAME
call can
jc 1f
inc ebp
lea rax, [rbx + ACCOUNT_name]
lea rcx, [rbx + ACCOUNT_profile + PROFILE_fakename]
lea rdx, [rbx + ACCOUNT_profile + PROFILE_title]
SHOW dlg_panel_names, str rax, str rcx, str rdx, num FIELD_LETTERS
1: mov edi, CAN_ITEMS
call can
jc 2f
inc ebp
movzx eax, word ptr [rbx + ACCOUNT_level]
SHOW dlg_panel_numbers, num rax, big [rbx+ACCOUNT_purse+PURSE_gems]
2: test ebp, ebp
jz 3f
SHOW dlg_panel_button, num "(DO_save + 1) * PANEL_PRESS", at panel_save
3: mov edi, CAN_RAISE
call can
jc 5f
inc ebp
SHOW dlg_section, at panel_role
xor r12d, r12d
4: mov rcx, [r15 + PLAYER_account]
cmp r12b, [rcx + ACCOUNT_role]
jae 5f
mov eax, r12d
call role_label
lea ecx, [r12 + (DO_role + 1) * PANEL_PRESS]
SHOW dlg_panel_button, num rcx, str rax
inc r12d
jmp 4b
5: test ebp, ebp
jnz 6f
SHOW dlg_note, at deed_no_right
6: RET
END

FN face_put
mov ecx, edi
ITEM_NAME rcx
SHOW dlg_panel_tile, num rsi, str rcx, num rdi, num rdx
RET
END

FN view_bag, r12, r13
mov edi, CAN_ITEMS
call can
jc 1f
SHOW dlg_panel_add, num "(DO_giveitems + 1) * PANEL_PRESS", at panel_add
1: mov r12d, [rbx + ACCOUNT_purse + PURSE_used]
lea r13, [rbx + ACCOUNT_purse + PURSE_items]
2: dec r12d
js 3f
movzx edi, word ptr [r13]
movzx edx, byte ptr [r13 + 2]
add r13, 4
lea esi, [rdi + PANEL_ITEM]
call face_put
jmp 2b
3: SHOW dlg_panel_tiles
RET
END

FN view_worn, r12, r13
SHOW dlg_note, at panel_worn
lea r13, [rbx + ACCOUNT_profile + PROFILE_clothes]
mov r12d, SLOTS_WORN
1: movzx edi, word ptr [r13]
add r13, 2
test edi, edi
jz 2f
lea esi, [rdi + (DO_wear + 1) * PANEL_PRESS]
mov edx, 1
call face_put
2: dec r12d
jnz 1b
SHOW dlg_panel_tiles
RET
END

FN view_acts, r12
SHOW dlg_panel_reason
AT r12, acts
1: mov edi, [r12]
call can
jc 2f
lea rax, [r12 + 8]
SHOW dlg_panel_button, num [r12+4], str rax
2: add r12, ACT_LABEL
AT rax, acts_end
cmp r12, rax
jb 1b
RET
END

FN view_item, r12, r13
mov r12d, edi
mov esi, edi
lea rdi, [rbx + ACCOUNT_purse]
call purse_count
mov r13d, eax
mov ecx, r12d
ITEM_NAME rcx
SHOW dlg_panel_item, str rcx, num r12, num r13
mov edi, CAN_ITEMS
call can
jc 1f
lea ecx, [r12 + (DO_setitems + 1) * PANEL_PRESS]
SHOW dlg_panel_count, num r13, num rcx
mov ecx, r12d
ITEM_AT rcx
cmp byte ptr [rcx + ITEM_wear], SLOTS_WORN
jae 1f
lea ecx, [r12 + (DO_wear + 1) * PANEL_PRESS]
SHOW dlg_panel_button, num rcx, at panel_wear
1: SHOW dlg_panel_button, num VIEW_BAG, at top_back
RET
END

FN form_line
call key
AT rdx, tab_free + 7
cmovc rax, rdx
mov rdi, rax
mov esi, DEED_TEXT_MOST
GO text_clean
END

FN on_player_panel, rbx, rbp, r12, r13
KEYNUM uid
jc 9f
lea ecx, [rax - 1]
cmp ecx, 0x7ffffffe
ja 9f
mov ebp, eax
KEYNUM view
jc 9f
mov r13d, eax
KEYNUM button
jc 9f
mov r12d, eax
mov edi, CAN_STAFF
call can
jc 9f
mov eax, r12d
shr eax, 20
jnz 1f
mov r13d, r12d
mov eax, DO_panel + 1
1: dec eax
cmp eax, deed_count
jae 9f
call deed_at
mov rbx, rax
cmp byte ptr [rbx + DEEDROW_target], TO_PLAYER
jne 9f
and r12d, PANEL_PRESS - 1
call deed_new
jc 9f
mov [rax + DEED_uid], ebp
mov [rax + DEED_view], r13d
mov rbp, rax
mov [rbp + DEED_number], r12
cmp byte ptr [rbx + DEEDROW_flags], LOOK
jne 2f
mov [rbp + DEED_number], r13
jmp 7f
2: movzx eax, byte ptr [rbx + DEEDROW_shape]
cmp eax, READ_NOTHING
je 7f
sub eax, READ_ROLE
jb 8f
je 6f
dec eax
je 4f
dec eax
je 3f
dec eax
je 8f
call form_pack
jmp 7f
3: AT rsi, key_text
call form_line
mov rsi, rax
lea rdi, [rbp + DEED_text]
lea r8, [rdi + BAN_REASON - 1]
call fill
jmp 7f
4: test r12d, r12d
jz 5f
mov [rbp + DEED_item], r12d
KEYNUM count
mov ecx, 1
cmovc eax, ecx
test eax, eax
js 8f
mov [rbp + DEED_number], rax
jmp 7f
5: AT rsi, key_item
call form_line
mov rsi, rax
call deed_read
jnc 7f
SAY me, console, str rsi, big 0
mov eax, DO_panel
call deed_at
mov [rbp + DEED_row], rax
mov [rbp + DEED_number], r13
jmp 7f
6: cmp r12d, role_count
jae 8f
7: mov rdi, rbp
GO deed_send
8: mov rdi, rbp
GO job_free
9: RET
END

FN form_pack, r12, r13
AT r12, fields
lea r13, [rbp + DEED_text]
1: mov rcx, r12
FOLLOW rcx
mov rsi, rax
call key
mov byte ptr [r13], 1
jc 3f
mov rdi, rax
mov esi, FIELD_LETTERS + 1
call text_clean
mov rsi, rax
mov ecx, FIELD_LETTERS + 1
2: lodsb
mov [r13], al
test al, al
jz 4f
inc r13
dec ecx
jnz 2b
dec r13
3: inc r13
4: mov byte ptr [r13], 0
inc r13
add r12, FIELD_SIZE
AT rax, fields_end
cmp r12, rax
jb 1b
RET
END

FN deed_save, r12, r13
lea rsi, [rbp + DEED_text]
AT rdi, save_text
mov r13, rdi
mov ecx, DEED_TEXT_MOST + 1
rep movsb
AT r12, fields
1: cmp byte ptr [r13], 1
je 6f
push rbx
push r12
mov eax, [r12 + 4]
call deed_at
mov rbx, rax
mov byte ptr [rbp + DEED_text], 0
mov rsi, r13
call deed_read
mov rax, rbx
pop r12
pop rbx
jc 5f
push r12
push r13
mov r13, rax
movsxd rsi, dword ptr [r12 + 8]
add rsi, rbx
mov eax, [r12 + 12]
mov r12, r13
test eax, eax
jz 2f
mov rcx, [rsi]
movzx edx, cx
dec eax
cmovz rcx, rdx
cmp rcx, [rbp + DEED_number]
jmp 3f
2: lea rdi, [rbp + DEED_text]
C strcmp
test eax, eax
3: je 4f
call deed_run
4: pop r13
pop r12
jmp 6f
5: SAY me, console, str rsi, big 0
6: inc r13
cmp byte ptr [r13 - 1], 0
jne 6b
add r12, FIELD_SIZE
AT rax, fields_end
cmp r12, rax
jb 1b
stc
RET
END
