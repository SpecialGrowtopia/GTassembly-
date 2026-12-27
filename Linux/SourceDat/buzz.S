#include "core.inc"
#include "sql.inc"

.equ BUZZES, 256
.equ BUZZ_SHOWN, 64
.equ BUZZ_HURRY, 128
.equ BUZZ_TEXT, 368
.equ BUZZ_REST, 60000
.equ BUZZ_IN, 3802
.equ BUZZ_OUT, 6
.equ BUZZ_WORLD, 12
.equ BUZZ_TRADE, 1434
.equ BUZZ_LEVEL, 394
.equ BUZZ_BUY, 112

.macro BUZZ kind, text, args:vararg
LINE \text, \args
mov edi, \kind
xor esi, esi
call buzz_add
.endm

STRUCT BUZZ
F at, 8
F icon, 2
F kind, 2
F kept
F me
F other
F text, BUZZ_TEXT
ENDS

ROOM buzzes, BUZZES*BUZZ_SIZE
ROOM buzz_due, 8, 8
ROOM buzz_total, 4, 4
ROOM buzz_shown, 4, 4
ROOM buzz_packed, 4, 4
ROOM trail_keep, KEEP_SIZE
ROOM trail_text, BUZZ_TEXT

FN buzz_open
xor r15d, r15d
AT rax, trail_pack
AT rdx, trail_keep
mov [rdx + KEEP_pack], rax
mov byte ptr [rdx + KEEP_key], 1
mov dword ptr [rdx + KEEP_key + 4], 'L' | 'O' << 8 | 'G' << 16
mov edi, 8
mov esi, SQL_trail_load + 1
AT rdx, trail_loaded
call ask_new
jc 1f
mov rdi, rax
call ask_send
1: clc
RET
END

FN trail_row
mov ecx, [rbp]
lea rsi, [rbp + 4]
lea rbp, [rsi + rcx]
mov eax, BUZZ_TEXT - 1
cmp ecx, eax
cmova ecx, eax
AT rdi, trail_text
1: sub ecx, 1
js 3f
lodsb
cmp al, '|'
jne 2f
mov al, dl
2: stosb
jmp 1b
3: mov byte ptr [rdi], 0
AT rax, trail_text
RET
END

FN trail_loaded, rbx, rbp
mov rbx, rdi
mov rbp, [rbx + ASK_answers + BUF_data]
1: sub dword ptr [rbx + ASK_rows], 1
js 2f
inc dword ptr [rip + buzz_shown]
mov eax, [rip + buzz_total]
inc dword ptr [rip + buzz_total]
call buzz_at
mov r8, rdx
mov rax, [rbp]
mov [r8 + BUZZ_at], rax
mov eax, [rbp + 8]
mov [r8 + BUZZ_icon], ax
and word ptr [r8 + BUZZ_kind], 0
mov byte ptr [r8 + BUZZ_kept], 1
add rbp, 16
mov edx, '|'
call trail_row
mov rsi, rax
lea rdi, [r8 + BUZZ_text]
mov ecx, BUZZ_TEXT
rep movsb
jmp 1b
2: mov rdi, rbx
call ask_free
BUZZ BUZZ_IN, buzz_started
RET
END

FN trail_pack, rbx, rbp, r12
mov ebx, [rip + buzz_total]
sub ebx, BUZZES
cmp ebx, [rip + buzz_packed]
cmovl ebx, [rip + buzz_packed]
1: cmp ebx, [rip + buzz_total]
je 3f
mov eax, ebx
call buzz_at
mov rbp, rdx
cmp dword ptr [rbp + BUZZ_kept], 0
jne 2f
lea rdi, [rbp + BUZZ_text]
C strlen
mov r12d, eax
AT rdi, trail_keep
mov esi, SQL_trail_add
lea edx, [r12 + 5 * 8 + 4]
call record_begin
jc 9f
mov rdi, rax
mov rax, [rbp + BUZZ_at]
stosq
movzx eax, word ptr [rbp + BUZZ_kind]
stosq
movzx eax, word ptr [rbp + BUZZ_icon]
stosq
mov eax, [rbp + BUZZ_me]
stosq
mov eax, [rbp + BUZZ_other]
stosq
mov eax, r12d
stosd
mov ecx, eax
lea rsi, [rbp + BUZZ_text]
rep movsb
call record_end
2: inc ebx
jmp 1b
3: mov [rip + buzz_packed], ebx
clc
9: RET
END

FN buzz_at
and eax, BUZZES - 1
imul eax, eax, BUZZ_SIZE
AT rdx, buzzes
add rdx, rax
RET
END

FN buzz_add, rbx, rbp, r12
mov ebx, edi
mov ebp, esi
xor r12d, r12d
test r15, r15
jz 1f
mov rax, [r15 + PLAYER_account]
mov r12d, [rax + ACCOUNT_id]
cmp ebx, HIDDEN
jae 2f
test dword ptr [r15 + PLAYER_status], STATUS_HIDDEN
jnz 3f
cmp ebx, LASTING
jae 1f
mov edi, QUOTA_buzz
call quota_take
jc 3f
mov eax, [rip + buzz_total]
dec eax
call buzz_at
push rdx
lea rdi, [rdx + BUZZ_text]
AT rsi, line_text
call text_same
pop rdx
je 4f
1: and qword ptr [rip + buzz_due], 0
inc dword ptr [rip + buzz_shown]
2: mov eax, [rip + buzz_total]
inc dword ptr [rip + buzz_total]
call buzz_at
mov [rdx + BUZZ_icon], ebx
and dword ptr [rdx + BUZZ_kept], 0
mov [rdx + BUZZ_me], r12d
mov [rdx + BUZZ_other], ebp
lea rdi, [rdx + BUZZ_text]
AT rsi, line_text
mov ecx, BUZZ_TEXT - 1
rep movsb
AT rcx, trail_keep
TOUCH rcx
mov eax, [rip + buzz_total]
sub eax, [rip + buzz_packed]
cmp eax, BUZZ_HURRY
jb 4f
call keep_now
4: mov rax, [rip + now_s]
mov [rdx + BUZZ_at], rax
3: RET
END

FN buzz_enter
cmp r14, [rip + logs_place]
je 1f
lea rax, [r14 + PLACE_name]
BUZZ BUZZ_WORLD, buzz_world, str [r15+PLAYER_name], str rax
1: RET
END

FN buzz_arrive
BUZZ BUZZ_IN, buzz_in, str [r15+PLAYER_name]
RET
END

FN buzz_leave
BUZZ BUZZ_OUT, buzz_out, str [r15+PLAYER_name]
RET
END

FN buzz_lock
mov eax, edi
push rax
ITEM_NAME rax
lea rcx, [r14 + PLACE_name]
LINE buzz_claim, str [r15+PLAYER_name], str rax, str rcx
pop rdi
or edi, LASTING
xor esi, esi
GO buzz_add
END

FN buzz_rise
BUZZ BUZZ_LEVEL, buzz_level, str [r15+PLAYER_name], num rdi
RET
END

FN buzz_sale
BUZZ BUZZ_BUY, buzz_buy, str [r15+PLAYER_name], str rsi
RET
END

FN buzz_swap, rbx
mov rbx, [r15 + PLAYER_trade]
test dword ptr [rbx + PLAYER_status], STATUS_HIDDEN
jnz 1f
LINE buzz_trade, str [r15+PLAYER_name], str [rbx+PLAYER_name]
AT rsi, buzz_side
call buzz_goods
xchg rbx, r15
AT rsi, buzz_next
call buzz_goods
xchg rbx, r15
mov edi, BUZZ_TRADE | LASTING
mov rsi, [rbx + PLAYER_account]
mov esi, [rsi + ACCOUNT_id]
GO buzz_add
1: RET
END

FN buzz_goods, rbx, rbp
mov rbx, rdi
mov rbp, rsi
lea rsi, [r15 + PLAYER_offer]
mov edx, TRADE_SLOTS
call changes_list
mov rdi, rbx
cmp byte ptr [rax], 0
je 1f
AT r8, line_text + BUZZ_TEXT - 1
FILL buzz_gave, str rbp, str [r15+PLAYER_name], str rax
1: RET
END

FN buzz_page, rbx, rbp, r12
call page_begin
mov rax, [rip + now_ms]
sub rax, [rip + started]
xor edx, edx
mov ecx, 1000
div rcx
push rax
mov rdi, [rip + online]
call open_count
pop rcx
SHOW buzz_head, num rcx, num rax, num [rip+buzz_shown]
mov ebx, [rip + buzz_total]
lea ebp, [rbx - BUZZES]
mov r12d, BUZZ_SHOWN
1: dec ebx
js 2f
cmp ebx, ebp
jl 2f
mov eax, ebx
call buzz_at
cmp word ptr [rdx + BUZZ_kind], HIDDEN >> 16
je 1b
mov rcx, [rip + now_s]
sub rcx, [rdx + BUZZ_at]
lea rax, [rdx + BUZZ_text]
movzx edx, word ptr [rdx + BUZZ_icon]
SHOW buzz_row, num rdx, num rcx, str rax
dec r12d
jnz 1b
2: RET
END

FN buzz_show
cmp r14, [rip + logs_place]
jne 1f
call buzz_page
GO buzz_send
1: RET
END

FN buzz_send
mov eax, [r15 + PLAYER_panel]
and eax, PANEL_READY | PANEL_OPEN
cmp eax, PANEL_READY
jne 1f
AT rdi, page
GO panel_put
1: RET
END

FN buzz_tick
mov rax, [rip + now_ms]
cmp rax, [rip + buzz_due]
jl 1f
add rax, BUZZ_REST
mov [rip + buzz_due], rax
mov rax, [rip + logs_place]
cmp qword ptr [rax + LIVE_present], 0
je 1f
call buzz_page
mov rax, [rip + logs_place]
EACH qword ptr [rax + LIVE_present]
call buzz_send
ENDEACH
1: RET
END

FN deed_logs
mov edi, 16 + 80
mov esi, SQL_trail_list + 1 | (SQL_device_mates + 1) << 8
AT rdx, logs_found
call ask_new
jc 1f
mov ecx, [rbx + ACCOUNT_id]
mov [rax + ASK_args], rcx
mov [rax + ASK_args + 8], rcx
lea rdi, [rax + ASK_args + 16]
lea rsi, [rbx + ACCOUNT_name]
movzx ecx, byte ptr [rbx + ACCOUNT_name_size]
rep movsb
mov rdi, rax
call ask_send
1: stc
RET
END

FN logs_found, rbx, rbp, r12
mov rbx, rdi
test r15, r15
jz 9f
cmp dword ptr [rbx + JOB_status], 0
jne 8f
call page_begin
lea rax, [rbx + ASK_args + 16]
SHOW dlg_logs, str rax
mov rbp, [rbx + ASK_answers + BUF_SIZE + BUF_data]
1: sub dword ptr [rbx + ASK_rows + 4], 1
js 2f
xor edx, edx
call trail_row
SHOW dlg_logs_mate, str rax
jmp 1b
2: mov rbp, [rbx + ASK_answers + BUF_data]
mov r12d, [rbx + ASK_rows]
test r12d, r12d
jnz 3f
SHOW dlg_logs_none
3: dec r12d
js 4f
push [rbp + 8]
mov rax, [rip + now_s]
sub rax, [rbp]
add rbp, 16
xor edx, edx
mov ecx, 60
div rcx
AT r8, age_minutes
cmp rax, rcx
jb 5f
xor edx, edx
div rcx
AT r8, age_hours
mov ecx, 24
cmp rax, rcx
jb 5f
xor edx, edx
div rcx
AT r8, age_days
5: mov r9, rax
push r8
push r9
mov edx, ' '
call trail_row
pop r9
pop r8
pop rcx
SHOW dlg_logs_row, str rax, num rcx, num r9, str r8
jmp 3b
4: SHOW dlg_logs_end
call page_send
jmp 9f
8: TELL login_storage_down
9: mov rdi, rbx
GO ask_free
END
