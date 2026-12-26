#include "core.inc"

.equ BUZZES, 64
.equ BUZZ_TEXT, 368
.equ BUZZ_REST, 60000
.equ BUZZ_IN, 3802
.equ BUZZ_OUT, 6
.equ BUZZ_WORLD, 12
.equ BUZZ_TRADE, 1434
.equ BUZZ_LEVEL, 394
.equ BUZZ_BUY, 112

.macro BUZZ icon, text, args:vararg
LINE \text, \args
mov edi, \icon
call buzz_add
.endm

STRUCT BUZZ
F at, 8
F icon, 8
F text, BUZZ_TEXT
ENDS

ROOM buzzes, BUZZES*BUZZ_SIZE
ROOM buzz_due, 8, 8
ROOM buzz_total, 4, 4

FN buzz_open
xor r15d, r15d
BUZZ BUZZ_IN, buzz_started
clc
RET
END

FN buzz_at
and eax, BUZZES - 1
imul eax, eax, BUZZ_SIZE
AT rdx, buzzes
add rdx, rax
RET
END

FN buzz_add, rbx
mov ebx, edi
test r15, r15
jz 1f
test dword ptr [r15 + PLAYER_status], STATUS_HIDDEN
jnz 3f
1: and qword ptr [rip + buzz_due], 0
mov eax, [rip + buzz_total]
dec eax
call buzz_at
push rdx
lea rdi, [rdx + BUZZ_text]
AT rsi, line_text
call text_same
pop rdx
je 2f
mov eax, [rip + buzz_total]
inc dword ptr [rip + buzz_total]
call buzz_at
mov [rdx + BUZZ_icon], rbx
lea rdi, [rdx + BUZZ_text]
AT rsi, line_text
mov ecx, BUZZ_TEXT - 1
rep movsb
2: mov rax, [rip + now_s]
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
mov edi, BUZZ_TRADE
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

FN buzz_page, rbx, rbp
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
SHOW buzz_head, num rcx, num rax, num [rip+buzz_total]
mov ebx, [rip + buzz_total]
lea ebp, [rbx - BUZZES]
1: dec ebx
js 2f
cmp ebx, ebp
jl 2f
mov eax, ebx
call buzz_at
mov rcx, [rip + now_s]
sub rcx, [rdx + BUZZ_at]
lea rax, [rdx + BUZZ_text]
SHOW buzz_row, num [rdx+BUZZ_icon], num rcx, str rax
jmp 1b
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
