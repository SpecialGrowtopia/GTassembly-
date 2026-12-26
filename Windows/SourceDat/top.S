#include "core.inc"
#include "sql.inc"
#include "top.inc"

.equ TOP_FRESH, 30000
.equ TOP_ICON, 394
.equ MANNEQUIN, 1420
.equ PICK_CATEGORY, 0x100
.equ PICK_PAGE, 0x200
.equ PICKS, 0x300

.macro PICK group, mask, value, label
.byte \group, \mask, \value
.asciz "\label"
.org top_picks + pick_count * PICK_SIZE
.set pick_count, pick_count + 1
.endm

ROOM boards, BOARDS*BOARD_SIZE
ROOM stands, SLOTS*STAND_SIZE
ROOM top_self, TOPROW_SIZE
ROOM top_profile, PROFILE_SIZE
ROOM top_number, 32
ROOM top_rank, 16

FN board_at
and eax, 15
imul eax, eax, BOARD_SIZE
AT rcx, boards
add rax, rcx
RET
END

FN stand_mine
imul edx, [r15 + PLAYER_index], STAND_SIZE
AT rsi, stands
add rsi, rdx
mov rcx, [r15 + PLAYER_account]
mov eax, [rcx + ACCOUNT_id]
cmp [rsi + STAND_uid], eax
je 1f
mov rdi, rsi
stosd
xor eax, eax
mov ecx, STAND_SIZE / 4 - 1
rep stosd
1: mov rax, rsi
RET
END

FN on_top
test dword ptr [r15 + PLAYER_panel], PANEL_READY
jz 1f
call stand_mine
mov dword ptr [rax + STAND_want], TOP_ALL + 1
GO top_go
1: xor edi, edi
xor esi, esi
xor edx, edx
GO top_open
END

FN on_top_button
KEYNUM button
jc 1f
cmp eax, PICKS
jae 1f
mov esi, eax
and esi, 3
mov edi, eax
shr edi, 2
and edi, 3
movzx edx, al
shr edx, 4
GO top_open
1: RET
END

FN top_open, rbx
cmp edi, SCORES
jae 1f
cmp esi, SPANS
jae 1f
cmp edx, TOP_PAGES
ja 1f
shl edx, 4
lea eax, [rsi + rdi * 4]
lea ebx, [rax + rdx + 1]
call stand_mine
mov [rax + STAND_want], ebx
GO top_go
1: RET
END

FN board_ready, rbx, r12
mov ebx, eax
call board_at
mov r12, rax
mov edx, ebx
and edx, 3
AT rcx, score_now
mov edx, [rcx + rdx * 4]
mov rcx, [rax + BOARD_at]
test rcx, rcx
jz 1f
cmp [rax + BOARD_span], edx
jne 1f
sub rcx, [rip + now_ms]
cmp rcx, -TOP_FRESH
jl 1f
clc
RET
1: xor eax, eax
cmp [r12 + BOARD_asked], eax
jne 2f
mov [r12 + BOARD_span], edx
mov edi, SQL_top_xp_week + 1
AT rsi, board_land
call top_ask
jc 2f
inc dword ptr [r12 + BOARD_asked]
xor eax, eax
2: stc
RET
END

FN top_go, rbx, rbp, r12, r13
call stand_mine
mov rbp, rax
mov ebx, [rax + STAND_want]
dec ebx
cmp ebx, TOP_ALL
je 3f
mov eax, ebx
call board_ready
jc 7f
mov edi, ebx
call top_place
jc 2f
and dword ptr [rbp + STAND_want], 0
mov edi, ebx
GO top_show
2: mov eax, ebx
call board_at
mov ecx, ebx
and ecx, 15
lea rcx, [rbp + rcx * 8 + STAND_places]
mov eax, [rax + BOARD_at]
cmp [rcx + PLACING_at], eax
je 9f
mov [rcx + PLACING_at], eax
or dword ptr [rcx + PLACING_rank], -1
mov edi, SQL_ahead_xp_week + 1
AT rsi, place_land
call top_ask
jnc 9f
jmp 8f
3: xor r12d, r12d
mov r13d, BOARDS - 1
4: mov eax, r13d
mov ebx, r13d
call board_ready
jnc 5f
test eax, eax
jnz 8f
inc r12d
5: dec r13d
jns 4b
test r12d, r12d
jnz 9f
and dword ptr [rbp + STAND_want], 0
GO top_panel
7: test eax, eax
jz 9f
8: and dword ptr [rbp + STAND_want], 0
TELL login_storage_down
9: RET
END

FN top_ask, r12
mov rdx, rsi
mov eax, ebx
and eax, 15
lea esi, [rdi + rax]
mov edi, 24
call ask_new
jc 1f
mov r12, rax
mov [rax + JOB_note], rbx
mov eax, ebx
call board_at
mov eax, [rax + BOARD_span]
mov [r12 + ASK_args], rax
mov qword ptr [r12 + ASK_args + 8], ROLE_regular_mod
mov rcx, [rip + top_self + TOPROW_value]
mov [r12 + ASK_args + 16], rcx
mov rdi, r12
GO ask_send
1: mov eax, 1
stc
RET
END

FN board_land, rbx, rbp
mov rbx, rdi
mov eax, [rdi + JOB_note]
call board_at
mov rbp, rax
and dword ptr [rax + BOARD_asked], 0
cmp dword ptr [rbx + JOB_status], 0
jne 1f
mov rdi, rax
mov rsi, rbx
call board_read
1: mov rdi, rbx
call ask_free
EACH qword ptr [rip + online]
call stand_mine
mov rcx, rax
mov eax, [rax + STAND_want]
sub eax, 1
jb 3f
cmp eax, TOP_ALL
je 1f
push rcx
call board_at
pop rcx
cmp rax, rbp
jne 3f
1: cmp dword ptr [rbx + JOB_status], 0
jne 2f
call top_go
jmp 3f
2: and dword ptr [rcx + STAND_want], 0
TELL login_storage_down
3: ENDEACH
RET
END

FN board_read, rbx, rbp, r12, r13
mov rax, [rip + now_ms]
mov [rdi + BOARD_at], rax
mov ebp, [rsi + ASK_rows]
mov [rdi + BOARD_count], ebp
lea rbx, [rdi + BOARD_rows]
mov rsi, [rsi + ASK_answers + BUF_data]
xor r12d, r12d
1: cmp r12d, ebp
jae 4f
inc r12d
lodsq
mov [rbx + TOPROW_uid], eax
lodsq
mov [rbx + TOPROW_value], rax
mov ecx, r12d
cmp ecx, 1
je 2f
cmp rax, [rbx - TOPROW_SIZE + TOPROW_value]
cmove ecx, [rbx - TOPROW_SIZE + TOPROW_rank]
2: mov [rbx + TOPROW_rank], ecx
lodsq
mov [rbx + TOPROW_level], eax
call row_blob
mov r8, rdx
mov r9, rsi
call row_blob
mov byte ptr [r9], 0
mov r13, rsi
lea rsi, [rdx + 1]
sub eax, 1
adc eax, 0
mov ecx, PROFILE_SIZE
cmp eax, ecx
cmova eax, ecx
sub ecx, eax
xchg eax, ecx
AT rdi, top_profile
rep movsb
mov ecx, eax
xor eax, eax
rep stosb
mov rdi, rbx
AT rsi, top_profile
mov rdx, r8
call row_face
mov rsi, r13
add rbx, TOPROW_SIZE
jmp 1b
4: RET
END

FN row_face
mov eax, MANNEQUIN
.irp slot, 6, 0, 7
movzx ecx, word ptr [rsi + PROFILE_clothes + \slot * 2]
cmp ecx, [rip + item_count]
jae 1f
test ecx, ecx
cmovnz eax, ecx
1:
.endr
mov [rdi + TOPROW_item], eax
add rsi, PROFILE_fakename
cmp byte ptr [rsi], 0
cmove rsi, rdx
add rdi, TOPROW_name
mov ecx, TOPROW_SIZE - TOPROW_name - 1
2: lodsb
stosb
test al, al
loopnz 2b
mov byte ptr [rdi], 0
RET
END

FN top_place, rbx, rbp
mov ebx, edi
and ebx, 15
mov eax, ebx
call board_at
mov rbp, rax
mov r8, [r15 + PLAYER_account]
AT rdi, top_self
lea rsi, [r8 + ACCOUNT_profile]
lea rdx, [r8 + ACCOUNT_name]
call row_face
AT rdi, top_self
mov edx, ebx
shr edx, 2
mov rax, [r8 + rdx * 8 + ACCOUNT_profile + PROFILE_score]
sub rax, [r8 + rbx * 8 + ACCOUNT_profile + PROFILE_score_base]
mov [rdi + TOPROW_value], rax
movzx ecx, word ptr [r8 + ACCOUNT_level]
mov [rdi + TOPROW_level], ecx
mov edx, [r8 + ACCOUNT_id]
mov [rdi + TOPROW_uid], edx
xor r9d, r9d
cmp byte ptr [r8 + ACCOUNT_role], ROLE_regular_mod
jae 3f
test rax, rax
jz 3f
lea rsi, [rbp + BOARD_rows]
mov ecx, [rbp + BOARD_count]
1: dec ecx
js 2f
cmp [rsi + TOPROW_uid], edx
je 4f
cmp rax, [rsi + TOPROW_value]
adc r9d, 0
add rsi, TOPROW_SIZE
jmp 1b
2: inc r9d
cmp r9d, TOP_MOST
jbe 3f
call stand_mine
lea rcx, [rax + rbx * 8 + STAND_places]
mov r9d, [rcx + PLACING_rank]
mov eax, [rbp + BOARD_at]
cmp [rcx + PLACING_at], eax
stc
jne 5f
cmp r9d, -1
stc
je 5f
3: mov [rip + top_self + TOPROW_rank], r9d
clc
RET
4: mov ecx, TOPROW_SIZE
rep movsb
clc
5: RET
END

FN place_land, rbx, rbp
mov rbx, rdi
xor ebp, ebp
cmp dword ptr [rdi + ASK_rows], 0
je 1f
mov rax, [rdi + ASK_answers + BUF_data]
mov ebp, [rax]
inc ebp
1: call ask_free
test r15, r15
jz 2f
call stand_mine
mov ecx, [rbx + JOB_note]
and ecx, 15
mov [rax + rcx * 8 + STAND_places + PLACING_rank], ebp
cmp dword ptr [rax + STAND_want], 0
je 2f
GO top_go
2: RET
END

FN top_rows
lea eax, [rsi + rdi * 4]
mov esi, ecx
call board_at
mov r8d, [rax + BOARD_count]
dec edx
mov ecx, r8d
xor edi, edi
sub ecx, edx
cmovs ecx, edi
cmp ecx, esi
cmova ecx, esi
imul edx, edx, TOPROW_SIZE
lea rax, [rax + rdx + BOARD_rows]
AT rdx, top_self
RET
END

CONST
.set pick_count, 1
.equ PICK_SIZE, 16
top_picks:
PICK 0, 3, 0, "Week"
PICK 0, 3, 1, "Month"
PICK 0, 3, 2, "Year"
PICK 0, 3, 3, "All time"
PICK 1, 12, 0, "Level"
PICK 1, 12, 4, "Blocks"
PICK 1, 12, 8, "Gems"
top_units: .asciz "XP"
.org top_units + 8
.asciz "blocks"
.org top_units + 16
.asciz "gems"
top_plain: .asciz "`o"
top_chosen: .asciz "`2"
top_over: .asciz "50+"
top_none: .asciz "-"
top_heads: .asciz "XP"
.org top_heads + 8
.asciz "Blocks"
.org top_heads + 16
.asciz "Gems"

FN top_show, rbx, rbp, r12, r13, r14
mov ebx, edi
call page_begin
SHOW dlg_head, at top_title, num TOP_ICON
mov ebp, ebx
cmp ebx, 32
jb 1f
and ebp, 15
or ebp, 16
1: AT r12, top_picks
2: movzx ecx, byte ptr [r12 + 1]
movzx eax, byte ptr [r12 + 2]
mov edx, ebx
and edx, ecx
not ecx
and ecx, ebp
or ecx, eax
movzx edi, byte ptr [r12]
shl edi, 8
or ecx, edi
AT rsi, top_plain
AT rdi, top_chosen
cmp edx, eax
cmove rsi, rdi
lea rdx, [r12 + 3]
SHOW dlg_top_pick, num rcx, str rsi, str rdx
add r12, PICK_SIZE
AT rax, top_picks + 7 * PICK_SIZE
cmp r12, rax
jb 2b
SHOW dlg_top_columns
mov ebp, ebx
shr ebp, 4
imul edx, ebp, TOP_TEN
sub edx, TOP_TEN - 1
mov ecx, TOP_TEN
mov eax, 1
mov edi, TOP_FEW
test ebp, ebp
cmovz edx, eax
cmovz ecx, edi
mov esi, ebx
and esi, 3
mov edi, ebx
shr edi, 2
and edi, 3
AT r14, top_units
lea r14, [r14 + rdi * 8]
call top_rows
mov r12, rax
mov r13d, ecx
push r8
test ecx, ecx
jnz 3f
SHOW dlg_note, at top_nobody
jmp 5f
3: mov rax, [r12 + TOPROW_value]
AT rdi, top_number
call comma_put
lea rdx, [r12 + TOPROW_name]
SHOW dlg_top_row, num [r12+TOPROW_rank], str rdx, str rax, str r14, num [r12+TOPROW_level], num [r12+TOPROW_item]
add r12, TOPROW_SIZE
dec r13d
jnz 3b
5: AT r12, top_self
mov rax, [r12 + TOPROW_value]
AT rdi, top_number
call comma_put
AT rsi, dlg_top_self
cmp dword ptr [r12 + TOPROW_rank], 0
jne 6f
AT rsi, dlg_top_unranked
6: SHOW , num [r12+TOPROW_rank], str rax, str r14, num [r12+TOPROW_level]
pop r12
mov r13d, ebx
and r13d, 15
or r13d, PICK_PAGE
test ebp, ebp
jnz 7f
cmp r12d, TOP_FEW
jbe 9f
lea ecx, [r13 + 16]
SHOW dlg_top_pick, num rcx, at top_plain, at top_all
jmp 9f
7: imul eax, ebp, TOP_TEN
shl ebp, 4
cmp r12d, eax
jbe 8f
lea ecx, [r13 + rbp + 16]
SHOW dlg_top_pick, num rcx, at top_plain, at top_next
8: cmp ebp, 32
jb 8f
lea ecx, [r13 + rbp - 16]
SHOW dlg_top_pick, num rcx, at top_plain, at top_previous
8: SHOW dlg_top_pick, num r13, at top_plain, at top_back
9: SHOW dlg_close, at top_name
GO page_send
END

FN top_panel, rbx, rbp, r12, r13, r14
call page_begin
SHOW dlg_head, at top_title, num TOP_ICON
SHOW dlg_top_tabs
xor ebx, ebx
1: mov ecx, ebx
mov edx, ebx
shr ecx, 2
and edx, 3
AT rax, top_heads
lea rax, [rax + rcx * 8]
SHOW dlg_top_board, num rcx, num rdx, str rax
mov edi, ebx
call top_place
setc r14b
mov eax, ebx
call board_at
lea r12, [rax + BOARD_rows]
mov ebp, [rax + BOARD_count]
xor r13d, r13d
test ebp, ebp
jnz 2f
SHOW dlg_note, at top_nobody
jmp 4f
2: cmp r13d, TOP_FEW
jne 3f
SHOW dlg_top_more, at top_all
3: AT rdi, top_number
mov rax, [r12 + TOPROW_value]
call comma_put
lea rdx, [r12 + TOPROW_name]
SHOW dlg_top_place, num [r12+TOPROW_rank], str rdx, str rax, num [r12+TOPROW_level], num [r12+TOPROW_item]
add r12, TOPROW_SIZE
inc r13d
cmp r13d, TOP_SHOWN
je 4f
cmp r13d, ebp
jb 2b
4: AT rdi, top_number
AT r12, top_self
mov rax, [r12 + TOPROW_value]
call comma_put
mov rbp, rax
AT rsi, top_over
test r14b, r14b
jnz 5f
mov eax, [r12 + TOPROW_rank]
AT rsi, top_none
test eax, eax
jz 5f
AT rdi, top_rank
lea r8, [rdi + 15]
call number_put
mov byte ptr [rdi], 0
AT rsi, top_rank
5: SHOW dlg_top_you, str rsi, str rbp, num [r12+TOPROW_level], num [r12+TOPROW_item]
mov rax, [r15 + PLAYER_account]
cmp byte ptr [rax + ACCOUNT_role], ROLE_regular_mod
jb 6f
SHOW dlg_note, at top_staff
6: inc ebx
cmp ebx, BOARDS
jb 1b
SHOW dlg_top_end, at top_name
GO panel_send
END
