#include "core.inc"
#include "tables/table.inc"

.equ SKIN_GHOST, -140
.equ SLOT_BACK, 6
.equ BATHTUB, 230
.equ RED_DYE, 3822
.equ DYE_STEP, 32

CONST
#include "tables/punches.inc"
name_colors: .asciz "w", "2", "^"
wing: .asciz "Wing"
shower: .asciz "/shower"

ROOM look_name, 96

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
AT rdi, look_name
lea r8, [rdi + 95]
FILL name_colored, str rcx, str [r15+PLAYER_name]
AT rax, look_name
RET
END

FN name_send
test r14, r14
jz 1f
call name_look
mov ecx, [r15 + PLAYER_netid]
SAY world, name_changed, big rcx, str rax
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
mov rdi, [r14 + LIVE_present]
GO look_show
END

FN look_show, rbx, rbp, r12
mov r12, rdi
mov rbx, [r15 + PLAYER_account]
mov ebp, [r15 + PLAYER_netid]
sub rsp, 48
xor ecx, ecx
1: movzx eax, word ptr [rbx + rcx * 2 + ACCOUNT_profile + PROFILE_clothes]
cvtsi2ss xmm0, eax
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
mov word ptr [rdi + HEAD_less], 0x8080
mov [rdi + HEAD_netid], ebp
mov dword ptr [rdi + HEAD_amount], 0x42FA0000
mov ecx, [r15 + PLAYER_status]
mov [rdi + HEAD_id], ecx
mov dword ptr [rdi + HEAD_x], 0x44960000
mov dword ptr [rdi + HEAD_y], 0x43480000
mov dword ptr [rdi + HEAD_speed_x], 0x437A0000
mov dword ptr [rdi + HEAD_speed_y], 0x447A0000
mov ecx, [rbx + ACCOUNT_profile + PROFILE_hair]
mov [rdi + HEAD_tile_x], ecx
mov rsi, r12
GO post
END

FN skin_now
mov rax, [r15 + PLAYER_account]
mov eax, [rax + ACCOUNT_profile + PROFILE_skin]
mov ecx, SKIN_GHOST
test dword ptr [r15 + PLAYER_status], STATUS_GHOST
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
and dword ptr [r15 + PLAYER_status], ~STATUS_JUMP
movzx eax, word ptr [rbx + SLOT_BACK * 2]
ITEM_NAME rax
3: mov ecx, [rax]
inc rax
cmp ecx, [rip + wing]
je 4f
test cl, cl
jnz 3b
RET
4: or dword ptr [r15 + PLAYER_status], STATUS_JUMP
RET
END

FN clothes_use, rbx, rbp
mov ebx, edi
mov rax, rdi
ITEM_AT rax
movzx ebp, byte ptr [rax + ITEM_wear]
cmp ebp, SLOTS_WORN
jae 8f
mov al, [rax + ITEM_kind]
cmp al, IS_CLOTHES
je 1f
cmp al, IS_ANCES
jne 8f
1: mov rcx, [r15 + PLAYER_account]
lea rbp, [rcx + rbp * 2 + ACCOUNT_profile + PROFILE_clothes]
xor edi, edi
cmp [rbp], bx
je 2f
lea rdi, [rcx + ACCOUNT_purse]
mov esi, ebx
call purse_find
jc 9f
mov edi, ebx
2: mov [rbp], di
call look_count
mov rcx, [r15 + PLAYER_account]
TOUCH rcx
mov ecx, [r15 + PLAYER_netid]
SAY me, equipped, big rcx, big rbx
call look_send
9: clc
RET
8: stc
RET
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
GO look_send
2: RET
END

FN skin_set
mov rcx, [r15 + PLAYER_account]
mov [rcx + ACCOUNT_profile + PROFILE_skin], eax
TOUCH rcx
call look_send
call skin_now
mov ecx, [r15 + PLAYER_netid]
SAY world, skin, big rcx, big rax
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
SAY world, skin, big rcx, big rax
GO look_send
1: RET
END

FN hair_dye
call stand_tile
cmp eax, ebx
jne 2f
cmp word ptr [rbp], BATHTUB
je 1f
cmp word ptr [rbp + TILE_back], BATHTUB
jne 3f
1: mov edi, ebx
xor esi, esi
call tile_check
jc 4f
lea ecx, [r12 * 4 - RED_DYE * 4 + 8]
mov eax, DYE_STEP
shl eax, cl
movd xmm1, eax
xor eax, DYE_STEP * 0x1010100
movd xmm2, eax
mov rcx, [r15 + PLAYER_account]
movd xmm0, [rcx + ACCOUNT_profile + PROFILE_hair]
paddusb xmm0, xmm1
psubusb xmm0, xmm2
movd [rcx + ACCOUNT_profile + PROFILE_hair], xmm0
TOUCH rcx
mov ecx, [r15 + PLAYER_netid]
SAY world, gesture, big rcx, at shower
call look_send
BUBBLE tile_hair_dyed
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
