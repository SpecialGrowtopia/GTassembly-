#include "core.inc"
#include "sql.inc"
#include "deed.inc"

.equ NAME_LEAST, 3
.equ OPTIONS_MOST, 6
.equ OPTIONS_SIZE, 1024

.macro DEED name, usage, handler, right, shape, target, act=0, flags=0
HASH \name
LINK \handler
LINK deed_word_\name
LINK help_\usage
.byte CAN_\right, READ_\shape, TO_\target, \flags
.long \act
.endm
.macro ALIAS rest:vararg
DEED \rest
.endm
.macro PRESS rest:vararg
DEED \rest
.endm

CONST
.balign 4
deeds:
#include "tables/deeds.inc"
deeds_end:
.purgem DEED
.macro DEED name, rest:vararg
deed_word_\name: .asciz "\name"
.endm
#include "tables/deeds.inc"

FN deed_at
imul eax, eax, DEEDROW_SIZE
AT rcx, deeds
add rax, rcx
RET
END

FN deed_find
AT rbx, deeds
AT r9, deeds_end
mov r8d, DEEDROW_SIZE
GO row_find
END

FN deed_new
mov edi, DEED_SIZE - JOB_data
call job_new
jc 1f
AT rcx, deed_do
mov [rax + JOB_done], rcx
mov [rax + DEED_row], rbx
or dword ptr [rax + DEED_view], -1
1: RET
END

FN on_deed, rbx, rbp, r12
mov r12, rsi
lea rsi, [rdi + 1]
call deed_find
jc 9f
call deed_new
jc 9f
mov rbp, rax
movzx eax, byte ptr [rbx + DEEDROW_target]
sub eax, TO_PLAYER
jb 4f
je 2f
mov rsi, r12
cmp eax, TO_HERE - TO_PLAYER
jne 1f
lea rsi, [r14 + PLACE_name]
1: lea rdi, [rbp + DEED_name]
call world_name
AT rsi, world_name_invalid
jc 8f
lea rsi, [rbp + DEED_name]
call place_key
AT rsi, shelf_key
lea rdi, [rbp + DEED_shelf]
mov ecx, 32
rep movsb
jmp 5f
2: mov rsi, r12
call word_cut
mov rsi, r12
mov r12, rax
lea rdi, [rbp + DEED_name]
lea r8, [rdi + DEED_NAME_MOST]
call fill
cmp byte ptr [rbp + DEED_name], 0
jne 5f
lea rcx, [rbx + DEEDROW_help]
FOLLOW rcx
mov rsi, rax
8: SAY me, console, str rsi, big 0
mov rdi, rbp
GO job_free
4: mov rcx, [r15 + PLAYER_account]
mov ecx, [rcx + ACCOUNT_id]
mov [rbp + DEED_uid], ecx
5: mov rsi, r12
call deed_read
jc 8b
mov rdi, rbp
GO deed_send
9: RET
END

FN deed_read, r12
mov r12, rsi
movzx eax, byte ptr [rbx + DEEDROW_shape]
sub eax, READ_ROLE
jb 1f
je 2f
cmp eax, READ_HOURS - READ_ROLE
ja 5f
je 4f
call item_read
mov [rbp + DEED_item], eax
mov [rbp + DEED_number], rdx
RET
1: inc eax
jne 6f
call number_read
jc 8f
mov [rbp + DEED_number], rax
RET
2: mov al, [rsi]
inc rsi
lea ecx, [rax - 'A']
cmp cl, 26
jae 3f
or byte ptr [rsi - 1], 32
3: cmp al, 32
jne 7f
mov byte ptr [rsi - 1], '_'
7: test al, al
jnz 2b
mov rsi, r12
call role_read
jc 8f
mov [rbp + DEED_number], rax
RET
4: cmp byte ptr [rsi], 0
je 6f
call word_cut
mov rsi, r12
mov r12, rax
call number_read
jc 8f
mov [rbp + DEED_number], rax
5: mov rdi, r12
mov esi, DEED_TEXT_MOST
call text_clean
mov rsi, rax
lea rdi, [rbp + DEED_text]
lea r8, [rdi + DEED_TEXT_MOST]
call fill
6: clc
RET
8: lea rcx, [rbx + DEEDROW_help]
FOLLOW rcx
mov rsi, rax
stc
RET
END

FN item_read, rbx, rbp, r12
mov rbp, rsi
mov r12d, 1
cmp byte ptr [rsi], r12b
AT rsi, item_which
jb 9f
mov rsi, rbp
call item_find
cmp eax, 2
je 5f
mov rdi, rbp
C strlen
lea rcx, [rbp + rax]
1: dec rcx
cmp rcx, rbp
jbe 3f
cmp byte ptr [rcx], 32
jne 1b
mov rbx, rcx
lea rsi, [rcx + 1]
call number_read
jc 3f
mov r12, rax
mov byte ptr [rbx], 0
3: mov rsi, rbp
call number_read
jc 4f
mov ecx, [rip + item_count]
cmp rax, rcx
jb 6f
4: mov rsi, rbp
call item_find
5: cmp ecx, 1
mov eax, edx
je 6f
jb 7f
LINE item_options, str rbp, at page
jmp 8f
7: LINE item_unknown, str rbp
8: mov rsi, rax
stc
9: RET
6: mov rdx, r12
clc
RET
END

FN item_find, rbx, rbp, r12, r13
mov rbp, rsi
mov ebx, 2
xor r12d, r12d
xor r13d, r13d
push r12
push r12
1: cmp ebx, [rip + item_count]
jae 7f
mov edi, ebx
ITEM_NAME rdi
mov rsi, rbp
call text_starts
jc 6f
mov eax, 2
je 2f
dec eax
mov ecx, ebx
ITEM_AT rcx
cmp byte ptr [rcx + ITEM_kind], IS_SEED
je 6f
2: cmp eax, r12d
jb 6f
je 3f
mov r12d, eax
xor r13d, r13d
3: inc r13d
cmp r13d, OPTIONS_MOST
ja 6f
AT r8, page + OPTIONS_SIZE
AT rdi, page
cmp r13d, 1
jne 4f
mov [rsp], ebx
jmp 5f
4: mov rdi, [rsp + 8]
FILL list_separator
5: mov ecx, ebx
ITEM_NAME rcx
FILL item_option, str rcx, num rbx
mov [rsp + 8], rdi
6: inc ebx
jmp 1b
7: pop rdx
pop rcx
mov ecx, r13d
mov eax, r12d
RET
END

FN deed_send, rbx, rbp
mov rbp, rdi
cmp dword ptr [rbp + DEED_uid], 0
je 1f
lea rsi, [rbp + DEED_shelf]
GO shelf_lend
1: mov edi, DEED_NAME_MOST + 5
mov esi, SQL_account_name + 1
AT rdx, deed_found
call ask_new
jc 2f
mov rbx, rax
mov [rbx + JOB_note], rbp
lea rdi, [rbp + DEED_name]
C strlen
mov ecx, eax
lea rdi, [rbx + ASK_args]
stosd
lea rsi, [rbp + DEED_name]
call key_fold
mov rdi, rbx
call ask_send
jnc 3f
2: TELL login_storage_down
mov rdi, rbp
call job_free
3: RET
END

FN deed_found, rbx, rbp
mov rbx, rdi
mov rbp, [rbx + JOB_note]
test r15, r15
jz 7f
AT rsi, login_storage_down
cmp dword ptr [rbx + JOB_status], 0
jne 5f
mov rcx, [rbx + ASK_answers + BUF_data]
cmp dword ptr [rbx + ASK_rows], 0
jne 1f
lea rsi, [rbp + DEED_name]
mov edi, NAME_LEAST
call player_seek
lea rcx, [rbp + DEED_name]
jb 3f
ja 4f
mov rcx, [rax + PLAYER_account]
add rcx, ACCOUNT_id
1: mov eax, [rcx]
mov [rbp + DEED_uid], eax
mov rdi, rbp
call deed_send
jmp 8f
3: LINE deed_unknown, str rcx
jmp 6f
4: LINE msg_name_unclear, str rcx
6: mov rsi, rax
5: SAY me, console, str rsi, big 0
7: mov rdi, rbp
call job_free
8: mov rdi, rbx
GO ask_free
END

FN deed_do, rbx, rbp, r12
mov rbp, rdi
test r15, r15
jz 9f
mov edi, CAN_STAFF
call can
jc 9f
mov r12, [rbp + DEED_row]
lea rsi, [rbp + DEED_shelf]
call shelf_load
call shelf_find
jc 5f
mov rbx, rax
cmp qword ptr [rbx + KEEP_pack], 0
je 5f
cmp byte ptr [rbx + KEEP_code], OPEN_MISSING
je 6f
call deed_run
mov rdi, rbx
mov esi, [rbp + DEED_view]
test esi, esi
js 9f
GO panel_show
5: AT rsi, login_storage_down
cmp dword ptr [rbp + JOB_status], OPEN_MISSING
jne 7f
6: AT rsi, deed_missing
7: call tell_me
9: RET
END

FN deed_run
call deed_check
jc 1f
lea rcx, [r12 + DEEDROW_call]
FOLLOW rcx
call rax
jc 2f
mov rdi, rbx
call keep_label
mov rdx, rax
lea rcx, [r12 + DEEDROW_word]
FOLLOW rcx
mov rcx, [r15 + PLAYER_account]
add rcx, ACCOUNT_name
lea rsi, [rbp + DEED_text]
LOG info, staff_deed, str rcx, str rax, str rdx, big [rbp+DEED_number], num [rbp+DEED_item], str rsi
call deed_trail
clc
RET
1: call tell_me
stc
2: RET
END

FN deed_trail
mov rdi, rbx
call keep_label
mov rdx, rax
lea rcx, [r12 + DEEDROW_word]
FOLLOW rcx
mov ecx, [rbp + DEED_item]
AT r8, nothing
test ecx, ecx
jz 1f
ITEM_NAME rcx
mov r8, rcx
1: lea r9, [rbp + DEED_text]
LINE deed_row, str [r15+PLAYER_name], str rax, str rdx, big [rbp+DEED_number], str r8, str r9
xor esi, esi
cmp dword ptr [rbx + KEEP_key], esi
cmove esi, [rbx + ACCOUNT_id]
mov edi, HIDDEN | 32
call buzz_add
GO keep_now
END

FN deed_check
movzx edi, byte ptr [r12 + DEEDROW_right]
call can
AT rsi, deed_no_right
jc 2f
cmp byte ptr [r12 + DEEDROW_target], TO_HERE
jae 2f
test byte ptr [r12 + DEEDROW_flags], LOOK
jnz 2f
cmp rbx, [r15 + PLAYER_account]
je 1f
movzx edi, byte ptr [rbx + ACCOUNT_role]
call role_below
AT rsi, deed_above
RET
1: AT rsi, deed_not_self
test byte ptr [r12 + DEEDROW_flags], OTHERS
jz 2f
stc
2: RET
END

FN staff_hear
EACH qword ptr [rip + online]
mov edi, CAN_STAFF
call can
jc 1f
SAY me, console, at line_text, big 0
1: ENDEACH
RET
END

FN panel_open, rbx, rbp
mov ebp, edi
mov edi, CAN_STAFF
call can
jc 1f
mov eax, DO_panel
call deed_at
mov rbx, rax
call deed_new
jc 1f
mov [rax + DEED_uid], ebp
mov rdi, rax
GO deed_send
1: RET
END
