#include "core.inc"

.equ PAGE_SIZE, 0x10000
.equ PAGE_TAIL, 2048
.equ HAIL_DELAY, 1000
.equ PANEL_SIZE, PAGE_SIZE * 2 + 512
.equ COLUMNS, 8

CONST
panel_name: .asciz "AssemblyPanel"
panel_hail: .asciz "hello"
panel_opens: .asciz "audio/dialog_open.wav"
panel_shuts: .asciz "audio/dialog_close.wav"
panel_head: .asciz "{\"active\":true,\"buttonAction\":\"ui\",\"buttonTemplate\":\"AssemblyPanel\",\"buttonState\":0,\"counter\":\001,\"counterMax\":0,\"itemIdIcon\":0,\"name\":\"AssemblyPanel\",\"notification\":0,\"order\":1,\"rcssClass\":\"\",\"text\":\""

FN page_begin
AT rax, page
mov [rip + page_at], rax
mov byte ptr [rax], 0
RET
END

FN page_add
mov rdi, [rip + page_at]
AT r8, page + PAGE_SIZE - 1
call fill
mov [rip + page_at], rdi
AT rax, page + PAGE_SIZE - PAGE_TAIL
cmp rax, rdi
RET
END

FN page_rows, rbx, rbp, r12
mov rbx, rdi
mov r12, rsi
mov rbp, rsp
sub rsp, COLUMNS * 8 + 512
1: cmp byte ptr [rbx], 0
je 5f
lea rdi, [rsp + COLUMNS * 8]
xor ecx, ecx
2: mov [rsp + rcx * 8], rdi
inc ecx
3: mov al, [rbx]
test al, al
jz 4f
inc rbx
cmp al, 10
je 4f
cmp al, '|'
je 6f
stosb
jmp 3b
6: mov byte ptr [rdi], 0
inc rdi
jmp 2b
4: mov byte ptr [rdi], 0
mov rsi, r12
xor edx, edx
mov rcx, rsp
call page_add
jnc 1b
5: mov rsp, rbp
RET
END

FN page_send
mov edi, CRASH_DIALOG
call risk_mark
SAY me, dialog, at page
RET
END

FN panel_put
call panel_fill
SAY me, page_show, at panel_name, big 1, at panel
RET
END

FN panel_send
test dword ptr [r15 + PLAYER_panel], PANEL_READY
jz 2f
AT rdi, page
call panel_put
test dword ptr [r15 + PLAYER_panel], PANEL_OPEN
jnz 1f
or dword ptr [r15 + PLAYER_panel], PANEL_OPEN
AT rsi, panel_opens
mov edi, ICON_AWAY
GO panel_hold
1: RET
2: GO page_send
END

FN panel_hold, rbx
mov ebx, edi
RAW raw_sound, str rsi
mov ecx, [r15 + PLAYER_netid]
SAY me, freeze, big rcx, big rbx
mov edi, ebx
GO icon_show
END

FN panel_hello
btr dword ptr [r15 + PLAYER_panel], PANEL_OPEN_BIT
jnc 2f
mov ecx, [r15 + PLAYER_netid]
SAY me, freeze, big rcx, big 0
2:
AT rdi, panel_hail
call panel_put
test dword ptr [r15 + PLAYER_panel], PANEL_READY
jnz 1f
AT rdi, panel_hail
call panel_fill
SAY me, page_later, big HAIL_DELAY, at panel_name, big 1, at panel
1: RET
END

FN panel_fill, rbx
mov rbx, rdi
xor dword ptr [r15 + PLAYER_panel], PANEL_TURN
mov eax, [r15 + PLAYER_panel]
and eax, PANEL_TURN
AT rdi, panel
AT r8, panel + PANEL_SIZE - 1
FILL panel_head, num rax
1: mov al, [rbx]
inc rbx
cmp al, 32
jb 3f
cmp al, 34
je 2f
cmp al, 92
jne 4f
2: mov byte ptr [rdi], 92
inc rdi
4: stosb
jmp 1b
3: cmp al, 10
mov ah, al
mov al, 'n'
je 2b
test ah, ah
jnz 1b
mov dword ptr [rdi], 0x7D22
RET
END

FN on_panel_ready
or dword ptr [r15 + PLAYER_panel], PANEL_READY
GO buzz_show
END

FN on_panel_closed
btr dword ptr [r15 + PLAYER_panel], PANEL_OPEN_BIT
jnc 1f
AT rsi, panel_shuts
xor edi, edi
call panel_hold
1: GO buzz_show
END

.globl page
ZERO
.balign 16
page: .zero PAGE_SIZE
page_at: .quad 0
panel: .zero PANEL_SIZE
