#include "core.inc"
#include "deed.inc"

.equ DAY, 86400
.equ MENU_ICON, 32
.equ MENU_WHO, 16
.equ AUTO_REACH, 6

.macro PERK name, unit, text
LINK key_\name
LINK perk_\name
LINK perk_\text
.long \unit
.endm

CONST
.balign 4
perks: PERK hide, 60, minutes
.equ PERK_SIZE, . - perks
PERK auto, 60, minutes
PERK instant, 1, blocks

FN perk_fresh
mov rcx, [r15 + PLAYER_account]
mov rax, [rcx + ACCOUNT_profile + PROFILE_used_since]
add rax, DAY
sub rax, [rip + now_s]
RET
END

FN perk_limit
call role_row
mov eax, [rax + rdi * 4 + ROLEROW_hide]
RET
END

FN perk_left
call perk_fresh
mov edx, [rcx + rdi * 4 + ACCOUNT_profile + PROFILE_used_hide]
mov esi, 0
cmovle edx, esi
call perk_limit
cmp eax, NO_LIMIT
je 1f
sub eax, edx
ja 1f
xor eax, eax
stc
RET
1: clc
RET
END

FN perk_ready
mov rcx, [r15 + PLAYER_account]
bt dword ptr [rcx + ACCOUNT_profile + PROFILE_switches], edi
cmc
jc 1f
call perk_left
1: RET
END

FN perk_use
call perk_limit
cmp eax, NO_LIMIT
je 2f
call perk_fresh
jg 1f
mov rax, [rip + now_s]
mov [rcx + ACCOUNT_profile + PROFILE_used_since], rax
xor eax, eax
mov [rcx + ACCOUNT_profile + PROFILE_used_hide], eax
mov [rcx + ACCOUNT_profile + PROFILE_used_auto], eax
mov [rcx + ACCOUNT_profile + PROFILE_used_instant], eax
1: inc dword ptr [rcx + rdi * 4 + ACCOUNT_profile + PROFILE_used_hide]
TOUCH rcx
2: RET
END

FN perk_name
imul eax, edi, PERK_SIZE
AT rcx, perks
lea rcx, [rcx + rax + 4]
FOLLOW rcx
RET
END

FN perk_tick, rbx
EACH qword ptr [rip + online]
xor ebx, ebx
test r14, r14
jz 3f
test dword ptr [r15 + PLAYER_status], STATUS_HIDDEN
jz 1f
mov edi, ebx
call perk_use
mov edi, ebx
call perk_left
jnc 1f
call hide_end
mov edi, ebx
call perk_name
TELL perk_over, str rax
1: mov ebx, PERK_AUTO
cmp dword ptr [r15 + PLAYER_auto_busy], 0
je 2f
and dword ptr [r15 + PLAYER_auto_busy], 0
mov edi, ebx
call perk_use
2: mov edi, ebx
call perk_out
mov edi, PERK_INSTANT
call perk_out
3: ENDEACH
RET
END

FN perk_out, rbx
mov ebx, edi
mov rcx, [r15 + PLAYER_account]
bt dword ptr [rcx + ACCOUNT_profile + PROFILE_switches], edi
jnc 1f
call perk_left
jnc 1f
mov rcx, [r15 + PLAYER_account]
btr dword ptr [rcx + ACCOUNT_profile + PROFILE_switches], ebx
TOUCH rcx
mov edi, ebx
call perk_name
TELL perk_over, str rax
1: RET
END

FN auto_tick, rbx, rbp, r12, r13
EACH qword ptr [rip + online]
mov ebx, [r15 + PLAYER_auto_tile]
test ebx, ebx
jz 9f
mov rax, [rip + now_ms]
cmp rax, [r15 + PLAYER_auto_at]
jl 9f
mov edi, PERK_AUTO
call perk_ready
jc 9f
test r14, r14
jz 8f
call stand_tile
mov edi, ebx
mov esi, AUTO_REACH
call tile_near
jc 8f
lea r12, [r14 + rbx * 8 + PLACE_tiles]
mov ebp, [r12]
test ebp, ebp
jz 9f
mov r13d, [r14 + rbx * 4 + LIVE_hits]
mov rax, [rip + now_ms]
add rax, AUTO_EVERY
mov [r15 + PLAYER_auto_at], rax
mov dword ptr [r15 + PLAYER_auto_busy], 1
mov edi, ebx
call punch
cmp ebp, [r12]
jne 9f
cmp r13d, [r14 + rbx * 4 + LIVE_hits]
jne 9f
8: and dword ptr [r15 + PLAYER_auto_tile], 0
9: ENDEACH
RET
END

FN hide_end, rbx
call witnesses
mov rbx, rax
and dword ptr [r15 + PLAYER_status], ~STATUS_HIDDEN
call witnesses
xor rax, rbx
mov rdi, rax
call spawn_show
call look_send
TELL hide_off
RET
END

FN on_invisible, rbx
test dword ptr [r15 + PLAYER_status], STATUS_HIDDEN
jz 1f
GO hide_end
1: mov edi, PERK_HIDE
call perk_left
jc 2f
call witnesses
mov rbx, rax
or dword ptr [r15 + PLAYER_status], STATUS_HIDDEN
call witnesses
xor rbx, rax
mov rdi, rbx
call spawn_hide
call look_send
TELL hide_on
RET
2: call perk_fresh
mov rcx, [rip + now_s]
add rcx, rax
call span
TELL perk_empty, str rax
RET
END

FN switch_turn
mov rcx, [r15 + PLAYER_account]
bt dword ptr [rcx + ACCOUNT_profile + PROFILE_switches], edi
setc cl
cmp al, cl
je 1f
test al, al
jz 2f
call perk_left
jnc 2f
call perk_fresh
mov rcx, [rip + now_s]
add rcx, rax
call span
TELL perk_empty, str rax
1: RET
2: mov rcx, [r15 + PLAYER_account]
btc dword ptr [rcx + ACCOUNT_profile + PROFILE_switches], edi
TOUCH rcx
RET
END

FN ghost_may
mov rcx, [r15 + PLAYER_account]
movzx eax, byte ptr [rcx + ACCOUNT_role]
cmp eax, [rip + settings + SET_allow_ghost]
RET
END

FN on_modmenu
xor edi, edi
GO menu_show
END

FN menu_show, rbx, rbp, r12, r13
mov ebx, edi
call page_begin
SHOW dlg_head, at mods_title, num MENU_ICON
mov edi, CAN_STAFF
call can
jc 1f
AT rax, tab_free
AT rcx, tab_off
mov rdx, rax
test ebx, ebx
cmovz rdx, rcx
cmovnz rax, rcx
push rax
SHOW dlg_panel_tab, num 0, at mods_general, str rdx
pop rax
SHOW dlg_panel_tab, num 1, at mods_staff, str rax
test dword ptr [r15 + PLAYER_panel], PANEL_READY
jz 2f
SHOW dlg_panel_page, num 0
call menu_powers_show
SHOW dlg_panel_page, num 1
call menu_staff_show
jmp 4f
2: test ebx, ebx
jz 1f
call menu_staff_show
jmp 4f
1: call menu_powers_show
4: SHOW dlg_menu_save
GO panel_send
END

FN menu_powers_show, rbx, rbp, r12, r13
SHOW dlg_section, at mods_today
mov rax, [r15 + PLAYER_account]
movzx eax, byte ptr [rax + ACCOUNT_role]
call role_label
mov rsi, rax
AT rdi, fact_role
call fact
call perk_fresh
mov ecx, DAY
test rax, rax
cmovle rax, rcx
mov rcx, [rip + now_s]
add rcx, rax
AT rdi, mods_reset
call fact_time
SHOW dlg_section, at mods_powers
AT rbx, perks
xor r12d, r12d
1: mov edi, r12d
call perk_limit
test eax, eax
jz 5f
mov ebp, eax
mov edi, r12d
call perk_left
AT rcx, perk_free
cmp ebp, NO_LIMIT
je 2f
xor edx, edx
mov ecx, [rbx + 12]
add eax, ecx
dec eax
div ecx
push rax
mov eax, ebp
xor edx, edx
div ecx
mov r13d, eax
lea rcx, [rbx + 8]
FOLLOW rcx
pop rcx
mov rsi, rax
LINE , num rcx, num r13
mov rcx, rax
2: mov r13, rcx
mov rcx, [r15 + PLAYER_account]
mov edx, [rcx + ACCOUNT_profile + PROFILE_switches]
and edx, ~1
mov eax, [r15 + PLAYER_status]
shr eax, 2
and eax, 1
or edx, eax
bt edx, r12d
setc bpl
movzx ebp, bpl
mov rcx, rbx
FOLLOW rcx
push rax
lea rcx, [rbx + 4]
FOLLOW rcx
pop rcx
SHOW dlg_perk, str rcx, str rax, num rbp, str r13
5: add rbx, PERK_SIZE
inc r12d
cmp r12d, 3
jb 1b
call ghost_may
jb 6f
mov eax, [r15 + PLAYER_status]
and eax, STATUS_GHOST
SHOW dlg_switch, at key_ghost, at mods_ghost, num rax
6: mov edi, PERK_AUTO
call perk_limit
test eax, eax
jz 7f
SHOW dlg_note, at mods_note
7: RET
END

FN menu_staff_show, rbp
SHOW dlg_section, at mods_here
mov rbp, r15
EACH qword ptr [r14 + LIVE_present]
mov rdi, rbp
call seen_by
jc 1f
mov rcx, [r15 + PLAYER_account]
mov eax, [rcx + ACCOUNT_id]
add eax, MENU_WHO
add rcx, ACCOUNT_name
SHOW dlg_panel_button, num rax, str rcx
1: ENDEACH
RET
END

FN on_modmenu_button, rbx
mov edi, CAN_MENU
call can
jc 9f
KEYNUM hide
jc 1f
mov ecx, [r15 + PLAYER_status]
shr ecx, 2
xor eax, ecx
test al, 1
jz 1f
call on_invisible
1: KEYNUM auto
jc 2f
and eax, 1
mov edi, PERK_AUTO
call switch_turn
2: KEYNUM instant
jc 3f
and eax, 1
mov edi, PERK_INSTANT
call switch_turn
3: KEYNUM ghost
jc 4f
xor eax, [r15 + PLAYER_status]
test al, STATUS_GHOST
jz 4f
call ghost_may
jb 4f
call on_ghost
4: KEYNUM button
jc 9f
mov edi, eax
cmp eax, 1
ja 5f
GO menu_show
5: sub edi, MENU_WHO
jbe 9f
GO panel_open
9: RET
END
