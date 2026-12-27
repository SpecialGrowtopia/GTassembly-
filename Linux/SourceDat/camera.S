#include "core.inc"
#include "button.inc"

.equ IS_CAMERA, 0x32
.equ SWITCHES, 7
.equ GROUPS, 4
.equ SHOWN, (1 << GROUPS) - 1
.equ CAMERAS, 8

ROOM shot_name, 24

CONST
.balign 4
cam_lines:
LINK cam_took
LINK cam_dropped
LINK cam_entered
LINK cam_left
cam_names:
LINK cam_1
LINK cam_2
LINK cam_3
LINK cam_4
LINK cam_5
LINK cam_6
LINK cam_7

FN cam_note
mov edi, ebx
mov esi, NOTE_CAMERA
GO note_get
END

FN cam_who
mov rax, [r15 + PLAYER_account]
mov eax, [rax + ACCOUNT_id]
cmp eax, [r14 + PLACE_owner]
mov eax, GROUPS
je 1f
movzx edi, word ptr [r14 + PLACE_head + WORLDHEAD_lock_tile]
test edi, edi
mov eax, GROUPS + 2
jz 1f
call lock_rank
cmp eax, RANK_ACCESS
setne al
movzx eax, al
add eax, GROUPS + 1
1: RET
END

FN cam_log, rbx, rbp, r12, r13
cmp dword ptr [r14 + LIVE_cams], 0
je 9f
test dword ptr [r15 + PLAYER_status], STATUS_GHOST
jnz 9f
mov r12d, edi
shl edx, 16
lea ebp, [rdx + rsi]
call cam_who
mov r13d, eax
xor ebx, ebx
1: movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
test eax, eax
jz 2f
ITEM_AT rax
cmp byte ptr [rax + ITEM_kind], IS_CAMERA
jne 2f
movzx eax, word ptr [r14 + rbx * 2 + PLACE_values]
bt eax, r12d
jc 2f
bt eax, r13d
jc 2f
call cam_shot
2: inc ebx
cmp ebx, [r14 + PLACE_count]
jb 1b
9: RET
END

FN cam_shot
call cam_note
jnc 1f
mov edi, ebx
mov esi, NOTE_CAMERA
mov edx, SHOTS * SHOT + 4
call note_add
jc 9f
and dword ptr [rax], 0
sub rax, NOTE_SIZE
1: mov rsi, rax
mov eax, [rsi + NOTE_SIZE]
inc dword ptr [rsi + NOTE_SIZE]
xor edx, edx
mov ecx, SHOTS
div ecx
shl edx, 5
lea rdi, [rsi + rdx + NOTE_SIZE + 4]
mov eax, [rip + now_s]
mov [rdi], eax
mov [rdi + 4], r12w
mov [rdi + 6], ebp
mov rax, [r15 + PLAYER_account]
lea rsi, [rax + ACCOUNT_name]
movzx eax, byte ptr [rax + ACCOUNT_name_size]
mov ecx, SHOT - SHOT_NAME - 1
cmp ecx, eax
cmova ecx, eax
add rdi, SHOT_NAME
rep movsb
mov [rdi], cl
TOUCH r14
9: RET
END

FN cam_page, rbp, r12, r13
call cam_note
jc 3f
lea r13, [rax + NOTE_SIZE]
mov r12d, [r13]
mov ebp, r12d
sub ebp, SHOTS
mov eax, 0
cmovb ebp, eax
1: cmp r12d, ebp
jbe 3f
dec r12d
mov eax, r12d
xor edx, edx
mov ecx, SHOTS
div ecx
shl edx, 5
lea rdi, [r13 + rdx + 4]
push rdi
mov eax, [rdi]
call ago
pop rdi
movzx edx, byte ptr [rdi + 4]
AT r8, cam_lines
lea r8, [r8 + rdx * 4]
push rax
FOLLOW r8
mov r8, rax
pop rax
movzx edx, word ptr [rdi + 6]
movzx r9d, word ptr [rdi + 8]
ITEM_NAME rdx
test r9d, r9d
lea rdi, [rdi + SHOT_NAME]
jz 2f
SHOW dlg_cam_item, str rdi, str r8, num r9, str rdx, num rax, str rcx
jmp 1b
2: SHOW dlg_cam_walk, str rdi, str r8, num rax, str rcx
jmp 1b
3: call cam_note
jnc 5f
SHOW dlg_cam_none
5: SHOW dlg_cam_ask
movzx r12d, word ptr [r14 + rbx * 2 + PLACE_values]
xor r12d, SHOWN
xor ebp, ebp
4: AT rcx, cam_names
lea rcx, [rcx + rbp * 4]
FOLLOW rcx
xor ecx, ecx
bt r12d, ebp
adc ecx, ecx
SHOW dlg_cam_set, num rbp, str rax, num rcx
inc ebp
cmp ebp, SWITCHES
jb 4b
SHOW dlg_cam_end
RET
END

FN on_camera, rbx
mov ebx, edi
call tile_mine
jc 9f
mov edi, 's'
call ticks
jc 1f
xor eax, SHOWN
and eax, (1 << SWITCHES) - 1
mov [r14 + rbx * 2 + PLACE_values], ax
1: TOUCH r14
call keep_now
KEY button
jc 9f
cmp byte ptr [rax], 'c'
jne 9f
call cam_note
jc 2f
mov rdi, rax
call note_cut
2: mov edi, ebx
GO tile_wrench
9: RET
END

FN cam_room
cmp word ptr [r13 + ITEM_mods], JAM_CAMERA
clc
jne 9f
cmp dword ptr [r14 + LIVE_cams], CAMERAS
cmc
jnc 9f
BUBBLE cam_many, num CAMERAS
stc
9: RET
END

FN heart_put
cmp word ptr [r13 + ITEM_mods], JAM_HEART
jne 9f
mov edi, ebx
mov esi, NOTE_HEART
mov edx, 4
call note_mine
or word ptr [rbp + TILE_flags], TILE_ON
9: RET
END

FN heart_extra
test rbp, rbp
jz 1f
mov eax, [rbp + NOTE_SIZE]
stosd
movzx ecx, word ptr [rbp + NOTE_size]
sub ecx, NOTE_SIZE + 4
mov eax, ecx
stosw
lea rsi, [rbp + NOTE_SIZE + 4]
rep movsb
RET
1: add rdi, 6
RET
END

FN heart_tick
AT rdi, heart_check
GO worlds_each
END

FN heart_check, rbx, rbp
cmp dword ptr [r14 + LIVE_hearts], 0
je 9f
mov rbx, [r14 + PLACE_notes + BUF_data]
mov rbp, [r14 + PLACE_notes + BUF_used]
add rbp, rbx
1: cmp rbx, rbp
jae 9f
cmp byte ptr [rbx + NOTE_kind], NOTE_HEART
jne 2f
mov edi, [rbx + NOTE_SIZE]
call player_find
mov eax, 0
mov ecx, TILE_ON
cmovnc eax, ecx
movzx edi, word ptr [rbx + NOTE_tile]
xor ax, [r14 + rdi * 8 + PLACE_tiles + TILE_flags]
and eax, TILE_ON
jz 2f
xor [r14 + rdi * 8 + PLACE_tiles + TILE_flags], ax
call tile_send
2: movzx eax, word ptr [rbx + NOTE_size]
add rbx, rax
jmp 1b
9: RET
END
