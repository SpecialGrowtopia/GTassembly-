#include "core.inc"
#include "tables/table.inc"

.equ VIEW_NORMAL, 0x461C4000
.equ SKIN_GHOST, -140
.equ SKIN_BARE, -256
.equ SKIN_CURSED, 0x808080FF
.equ NO_FACE, 16
.equ FACELESS, 3774
.equ SLOT_FACE, 4
.equ SLOT_BACK, 6
.equ BATHTUB, 230
.equ GILT_TUB, 6158
.equ SHAMPOO, 3830
.equ WASH_FINDS, 20
.equ RED_DYE, 3822
.equ DYE_STEP, 32
.equ LOOK_NAME, 192
.equ OM_MERAH, 16624

CONST
#include "tables/punches.inc"
#include "tables/forms.inc"
name_colors: .asciz "w", "2", "^"
shower: .asciz "/shower"

ROOM look_name, LOOK_NAME

FN name_look
movzx edi, word ptr [r14 + PLACE_head + WORLDHEAD_lock_tile]
xor eax, eax
test edi, edi
jz 1f
call lock_place_of
1: AT rcx, name_colors
lea rdx, [rcx + 2]
lea rsi, [rcx + 4]
cmp eax, RANK_ACCESS
cmova rcx, rdx
cmove rcx, rsi
push rcx
call role_tag
pop rcx
AT rdi, look_name
lea r8, [rdi + LOOK_NAME - 1]
FILL name_colored, str rax, str rcx, str [r15+PLAYER_name]
mov rdx, [r15 + PLAYER_account]
add rdx, ACCOUNT_profile + PROFILE_title
AT rsi, name_titled
cmp byte ptr [rdx], 0
je 2f
FILL , str rdx
2: AT rax, look_name
RET
END

FN name_send
test r14, r14
jz 1f
call name_look
mov ecx, [r15 + PLAYER_netid]
SAY seen, name_changed, big rcx, str rax
1: RET
END

FN country_send
mov rdx, [r15 + PLAYER_account]
lea rax, [r15 + PLAYER_country]
cmp word ptr [rdx + ACCOUNT_level], LEVEL_MAX
jb 1f
LINE country_best, str rax
1: mov ecx, [r15 + PLAYER_netid]
SAY me, country, big rcx, str rax
RET
END

FN look_send
call witnesses
mov rdi, rax
GO look_show
END

FN look_show, rbx, rbp, r12
mov r12, rdi
mov rbx, [r15 + PLAYER_account]
mov ebp, [r15 + PLAYER_netid]
sub rsp, 48
xor ecx, ecx
1: movzx eax, word ptr [rbx + rcx * 2 + ACCOUNT_profile + PROFILE_clothes]
test dword ptr [r15 + PLAYER_status], STATUS_BARE
jz 2f
cmp ecx, SLOT_BACK
je 2f
xor eax, eax
2: cvtsi2ss xmm0, eax
movss [rsp + rcx * 4], xmm0
inc ecx
cmp ecx, SLOTS_WORN
jb 1b
and qword ptr [rsp + 40], 0
mov r8, rsp
call skin_now
SAY_SET r12, clothing, big rbp, big [r8], big [r8+8], big [r8+12], big [r8+20], big [r8+24], big [r8+32], big rax, big [r8+36], big [r8+44]
add rsp, 48
mov eax, 0x14
call out_begin
mov al, [r15 + PLAYER_punch]
mov [rdi + HEAD_extra], al
mov ecx, 0x8080
cmp word ptr [rbx + ACCOUNT_profile + PROFILE_clothes + SLOT_BACK * 2], OM_MERAH
jne 4f
call is_far
mov ecx, 0x8480
mov eax, 0x8B80
cmovnc ecx, eax
4: mov [rdi + HEAD_less], cx
mov [rdi + HEAD_netid], ebp
mov dword ptr [rdi + HEAD_amount], 0x42FA0000
mov ecx, [r15 + PLAYER_status]
cmp word ptr [rbx + ACCOUNT_profile + PROFILE_clothes + SLOT_FACE * 2], FACELESS
je 6f
mov eax, [rbx + STAT_cursed]
cmp [rip + now_s], eax
jae 5f
6: or ecx, NO_FACE
5: mov [rdi + HEAD_id], ecx
mov dword ptr [rdi + HEAD_x], 0x44960000
mov dword ptr [rdi + HEAD_y], 0x43480000
mov dword ptr [rdi + HEAD_speed_x], 0x437A0000
mov dword ptr [rdi + HEAD_speed_y], 0x447A0000
mov ecx, [rbx + ACCOUNT_profile + PROFILE_hair]
mov [rdi + HEAD_tile_x], ecx
call mods_tune
mov rsi, r12
call post
mov rsi, r12
GO ring_look
END

FN view_send
SAY me, zoom, big rdi, big VIEW_NORMAL, big 1000
RET
END

FN skin_now
mov rdx, [r15 + PLAYER_account]
mov eax, [rdx + ACCOUNT_profile + PROFILE_skin]
mov ecx, [r15 + PLAYER_tone]
test ecx, ecx
cmovnz eax, ecx
mov ecx, SKIN_CURSED
mov edx, [rdx + STAT_cursed]
cmp [rip + now_s], edx
cmovb eax, ecx
mov ecx, SKIN_GHOST
test dword ptr [r15 + PLAYER_status], STATUS_GHOST
cmovnz eax, ecx
mov ecx, SKIN_BARE
test dword ptr [r15 + PLAYER_status], STATUS_BARE
cmovnz eax, ecx
RET
END

FN punch_of
AT rdx, punches
mov ecx, punches_rows
call pair_find
jnc 1f
xor eax, eax
1: RET
END

FN look_count, rbx, rbp
mov rbx, [r15 + PLAYER_account]
add rbx, ACCOUNT_profile + PROFILE_clothes
call punch_of
mov ebp, SLOTS_WORN
1: test eax, eax
jnz 2f
dec ebp
js 2f
movzx edi, word ptr [rbx + rbp * 2]
call punch_of
jmp 1b
2: mov [r15 + PLAYER_punch], eax
GO mods_count
END

FN form_back
mov rdx, [r15 + PLAYER_account]
movzx edi, word ptr [rdx + ACCOUNT_profile + PROFILE_clothes + SLOT_BACK * 2]
AT rdx, forms
mov ecx, forms_rows
call pair_find
jc 1f
or [r15 + PLAYER_status], eax
1: RET
END

FN clothes_use, rbx
mov ebx, edi
cmp dword ptr [r15 + PLAYER_show], 0
jne 2f
mov rsi, [r15 + PLAYER_account]
call clothes_turn
jc 1f
mov edi, eax
mov esi, ebx
call clothes_told
mov edi, CRASH_WEAR
mov esi, ebx
call risk_mark
clc
1: RET
2: BUBBLE show_dressed
stc
RET
END

FN clothes_turn, rbx, rbp
mov ebx, edi
mov rbp, rsi
ITEM_AT rdi
movzx ecx, byte ptr [rdi + ITEM_wear]
cmp ecx, SLOTS_WORN
jae 8f
lea r8, [rbp + rcx * 2 + ACCOUNT_profile + PROFILE_clothes]
mov al, [rdi + ITEM_kind]
cmp al, IS_CLOTHES
je 1f
cmp al, IS_ANCES
jne 8f
1: xor eax, eax
cmp [r8], bx
je 2f
lea rdi, [rbp + ACCOUNT_purse]
mov esi, ebx
call purse_find
jc 9f
mov eax, ebx
2: mov [r8], ax
mov ebx, eax
TOUCH rbp
mov eax, ebx
clc
9: RET
8: stc
RET
END

FN clothes_told, rbx
mov ebx, esi
call look_count
test r14, r14
jz 1f
mov ecx, [r15 + PLAYER_netid]
SAY me, equipped, big rcx, big rbx
GO dress_send
1: RET
END

FN clothes_check, rbx
mov ebx, edi
mov rdi, [r15 + PLAYER_account]
add rdi, ACCOUNT_purse
mov esi, ebx
call purse_find
jnc 2f
mov rdi, [r15 + PLAYER_account]
add rdi, ACCOUNT_profile + PROFILE_clothes
mov ecx, SLOTS_WORN
mov eax, ebx
repne scasw
jne 2f
and word ptr [rdi - 2], 0
xor edi, edi
call look_count
mov rcx, [r15 + PLAYER_account]
TOUCH rcx
test r14, r14
jz 2f
GO dress_send
2: RET
END

FN skin_set
mov rcx, [r15 + PLAYER_account]
mov [rcx + ACCOUNT_profile + PROFILE_skin], eax
TOUCH rcx
call look_send
call skin_now
mov ecx, [r15 + PLAYER_netid]
SAY seen, skin, big rcx, big rax
RET
END

FN on_set_skin
KEY color
jc 1f
mov rsi, rax
call number_read
jc 1f
mov ecx, 0x80000000
lea rdx, [rcx + rcx * 2]
add rcx, rax
cmp rcx, rdx
jae 1f
GO skin_set
1: RET
END

FN on_skin
AT rdi, usage_skin
xor edx, edx
dec edx
call command_number
jc 1f
push rax
mov edi, QUOTA_looks
call quota_check
pop rax
jc 1f
GO skin_set
1: RET
END

FN on_punch
AT rdi, usage_punch
mov edx, 255
call command_number
jc 1f
push rax
mov edi, QUOTA_looks
call quota_check
pop rax
jc 1f
mov [r15 + PLAYER_punch], eax
GO look_send
1: RET
END

FN on_ghost
mov edi, QUOTA_looks
call quota_check
jc 1f
xor dword ptr [r15 + PLAYER_status], STATUS_GHOST
call skin_now
mov ecx, [r15 + PLAYER_netid]
SAY seen, skin, big rcx, big rax
GO look_send
1: RET
END

FN hair_dye
call stand_tile
cmp eax, ebx
jne 2f
cmp word ptr [rbp], BATHTUB
je 1f
cmp word ptr [rbp], GILT_TUB
jne 3f
1: mov edi, ebx
xor esi, esi
call tile_check
jc 4f
lea ecx, [r12 * 4 - RED_DYE * 4 + 8]
mov eax, DYE_STEP
shl rax, cl
movd xmm1, eax
xor eax, DYE_STEP * 0x1010100
movd xmm2, eax
cmp r12d, SHAMPOO
jne 5f
movaps xmm1, xmm2
pxor xmm2, xmm2
5: mov rcx, [r15 + PLAYER_account]
movd xmm0, [rcx + ACCOUNT_profile + PROFILE_hair]
paddusb xmm0, xmm1
psubusb xmm0, xmm2
movd [rcx + ACCOUNT_profile + PROFILE_hair], xmm0
TOUCH rcx
mov ecx, [r15 + PLAYER_netid]
SAY seen, gesture, big rcx, at shower
call look_send
cmp r12d, SHAMPOO
jne 5f
mov edi, WASH_FINDS
call dice
test eax, eax
jnz 6f
mov edi, r12d
call pull
call bag_give
6: BUBBLE hair_washed
clc
RET
5: BUBBLE tile_hair_dyed
clc
RET
2: BUBBLE tile_hair_on_self
stc
RET
3: BUBBLE tile_hair_needs_bathtub
stc
4: RET
END

FN taped_check
mov rcx, [r15 + PLAYER_account]
mov rax, [rcx + ACCOUNT_profile + PROFILE_muted_until]
sub rax, [rip + now_s]
setg al
mov ecx, [r15 + PLAYER_status]
shr ecx, 13
xor eax, ecx
and eax, 1
jz 1f
xor dword ptr [r15 + PLAYER_status], STATUS_TAPED
test r14, r14
jz 1f
GO look_send
1: RET
END

FN taped_tick
EACH qword ptr [rip + online]
call taped_check
ENDEACH
RET
END
