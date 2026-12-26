#include "core.inc"

.equ CRASHES, 16
.equ CRASH_NAME, 24
.equ CRASH_TEXT, 256
.equ CRASH_WAITS, 900
.equ CRASH_BLOCKS, 300
.equ CRASH_SILENT, 3000
.equ CRASH_SLACK, 2000
.equ CRASH_SPAN, 7000
.equ PROOF_TIME, 6000
.equ RESCUES, 3
.equ RESTARTS, 5
.equ RESTART_CALM, 600000
.equ RESTART_SPAN, 120000
.equ RESTART_REST, 1500
.equ LOGS, 'L' | 'O' << 8 | 'G' << 16 | 'S' << 24
.equ SIGN, 20

STRUCT CRASH
F at, 8
F id
F code
F tile, 2
F kind, 1
F waiting, 1
F who, CRASH_NAME
F world, WORLD_NAME + 4
ENDS

CONST
.balign 4
crash_words:
LINK crash_enter
LINK crash_place
LINK crash_dialog
LINK crash_wear
LINK crash_fault
LINK crash_server
restart_key: .asciz "GT_RESTARTS"

ROOM logs_place, 8, 8
ROOM restart_note, 8, 8
ROOM restart_until, 8, 8
ROOM started, 8, 8
ROOM fault_at, 4, 4
ROOM logs_door, 4, 4
ROOM crash_total, 4, 4
ROOM restarts, 4, 4
ROOM restart_digit, 4, 4
ROOM crash_text, CRASH_TEXT
ROOM crashes, CRASHES*CRASH_SIZE
ROOM proven, 0x2000

FN restart_read
mov rax, [rip + now_ms]
mov [rip + started], rax
AT rdi, restart_key
C getenv
test rax, rax
jz 1f
movzx eax, byte ptr [rax]
sub eax, '0'
mov [rip + restarts], eax
jbe 1f
mov edi, RESTART_REST
call sleep_ms
1: clc
RET
END

FN restart_next
mov rcx, [rip + now_ms]
sub rcx, [rip + started]
xor edx, edx
mov eax, [rip + restarts]
cmp rcx, RESTART_CALM
cmovae eax, edx
cmp eax, RESTARTS
cmc
jc 1f
add eax, '1'
mov [rip + restart_digit], eax
AT rdi, restart_key
AT rsi, restart_digit
clc
1: RET
END

FN logs_open, rbx
mov edi, 1
mov esi, LIVE_SIZE
C calloc
mov rbx, rax
cmp rax, 1
jb 3f
mov [rip + logs_place], rax
mov dword ptr [rbx + PLACE_name_size], 4
mov dword ptr [rbx + PLACE_name], LOGS
mov rdi, rbx
call world_make
mov rdi, rbx
call world_clear
mov byte ptr [rbx + KEEP_changed], 1
or eax, -1
1: inc eax
cmp word ptr [rbx + rax * 8 + PLACE_tiles], MAIN_DOOR
jne 1b
mov [rip + logs_door], eax
xor edx, edx
mov ecx, [rbx + PLACE_wide]
div ecx
imul eax, ecx
add eax, ecx
2: mov word ptr [rbx + rax * 8 + PLACE_tiles], BEDROCK
inc eax
loop 2b
cmp dword ptr [rip + restarts], 1
jb 4f
mov rax, [rip + now_ms]
add rax, RESTART_SPAN
mov [rip + restart_until], rax
xor r14d, r14d
xor r15d, r15d
mov edi, CRASH_SERVER
call crash_note
mov [rip + restart_note], rax
4: clc
3: RET
END

FN logs_named
cmp dword ptr [rdi], LOGS
jne 1f
cmp byte ptr [rdi + 4], 0
1: RET
END

FN crash_line, rbx, rbp
mov ebx, [rdi + CRASH_code]
movzx ecx, byte ptr [rdi + CRASH_kind]
AT rdx, crash_words
lea rdx, [rdx + rcx * 4]
FOLLOW rdx
mov rsi, rax
xor ebp, ebp
cmp ebx, [rip + item_count]
cmovb ebp, ebx
ITEM_NAME rbp
movzx edx, byte ptr [rdi + CRASH_tile]
movzx eax, byte ptr [rdi + CRASH_tile + 1]
AT rdi, crash_text
lea r8, [rdi + CRASH_TEXT - 1]
FILL , str rbp, num rdx, num rax, big rbx
AT rax, crash_text
RET
END

FN crash_note, rbx, rbp, r12, r13
mov ebp, [rip + crash_total]
inc dword ptr [rip + crash_total]
and ebp, CRASHES - 1
imul eax, ebp, CRASH_SIZE
AT rbx, crashes
add rbx, rax
mov [rbx + CRASH_code], esi
mov eax, edx
xor edx, edx
test r14, r14
jz 4f
div dword ptr [r14 + PLACE_wide]
mov dh, al
4: mov [rbx + CRASH_tile], dx
mov [rbx + CRASH_kind], dil
mov byte ptr [rbx + CRASH_waiting], 1
mov rax, [rip + now_s]
mov [rbx + CRASH_at], rax
xor eax, eax
AT rsi, server_name
test r15, r15
jz 1f
mov rsi, [r15 + PLAYER_account]
mov eax, [rsi + ACCOUNT_id]
add rsi, ACCOUNT_name
1: mov [rbx + CRASH_id], eax
lea rdi, [rbx + CRASH_who]
mov ecx, CRASH_NAME - 1
rep movsb
lea rdi, [rbx + CRASH_world]
mov dword ptr [rdi], '-'
mov r12, r14
test r14, r14
jz 2f
lea rsi, [r14 + PLACE_name]
mov ecx, WORLD_NAME
rep movsb
2: mov rdi, rbx
call crash_line
lea rcx, [rbx + CRASH_who]
lea rdx, [rbx + CRASH_world]
LOG warn, crash_logged, str rcx, str rdx, str rax
mov r14, [rip + logs_place]
LINE crash_sign, num [rip+crash_total], at crash_text
sub rdi, rax
mov r13d, edi
lea ebp, [rbp * 2 + 2]
add ebp, [rip + logs_door]
mov edi, ebp
mov esi, NOTE_SIGN
mov edx, r13d
call note_put
jc 3f
mov rdi, rax
AT rsi, line_text
mov ecx, r13d
rep movsb
mov word ptr [r14 + rbp * 8 + PLACE_tiles], SIGN
mov edi, ebp
call tile_send
3: mov r14, r12
mov rax, rbx
RET
END

FN logs_go, rbx, rbp
mov rbx, rdi
call shelf_forget
mov byte ptr [r15 + PLAYER_goal + WORLD_NAME + 1], 0
mov rdi, [rip + logs_place]
call world_enter
mov edi, CAN_STAFF
call can
jc 2f
mov ebp, [rip + crash_total]
xor eax, eax
sub ebp, CRASHES
cmovb ebp, eax
1: cmp ebp, [rip + crash_total]
jae 2f
mov edi, ebp
call crash_tell
inc ebp
jmp 1b
2: test rbx, rbx
jz 3f
mov byte ptr [rbx + CRASH_waiting], 0
mov rdi, rbx
call crash_line
TELL crash_told, str rax
3: RET
END

FN crash_tell, rbx
and edi, CRASHES - 1
imul edi, edi, CRASH_SIZE
AT rbx, crashes
add rbx, rdi
mov rdi, rbx
call crash_line
mov rax, [rip + now_s]
sub rax, [rbx + CRASH_at]
xor edx, edx
mov ecx, 60
div rcx
lea rcx, [rbx + CRASH_who]
lea rdx, [rbx + CRASH_world]
TELL crash_row, num rax, str rcx, str rdx, at crash_text
RET
END

FN crash_rescue
mov eax, [r15 + PLAYER_rescues]
inc eax
mov [r15 + PLAYER_rescues], eax
cmp eax, RESCUES + 1
je 1f
ja 2f
test dword ptr [r15 + PLAYER_state], ON_IN
jz 1f
mov edi, CRASH_FAULT
mov esi, [rip + fault_at]
xor edx, edx
call crash_note
mov rdi, rax
GO logs_go
1: GO player_drop
2: RET
END

FN crash_find
mov rax, [rip + restart_until]
cmp [rip + now_ms], rax
mov rax, [rip + restart_note]
jb 4f
mov rdx, [r15 + PLAYER_account]
mov edx, [rdx + ACCOUNT_id]
mov rcx, [rip + now_s]
sub rcx, CRASH_WAITS
AT rax, crashes
lea rsi, [rax + CRASHES * CRASH_SIZE]
1: cmp [rax + CRASH_id], edx
jne 2f
cmp byte ptr [rax + CRASH_waiting], 0
je 2f
cmp [rax + CRASH_at], rcx
jge 4f
2: add rax, CRASH_SIZE
cmp rax, rsi
jb 1b
xor eax, eax
4: RET
END

FN crash_past
mov rdx, [r15 + PLAYER_account]
mov edx, [rdx + ACCOUNT_id]
mov rcx, [rip + now_s]
sub rcx, CRASH_BLOCKS
AT r8, crashes
lea r9, [r8 + CRASHES * CRASH_SIZE]
xor eax, eax
1: cmp [r8 + CRASH_id], edx
jne 2f
cmp [r8 + CRASH_code], esi
jne 2f
cmp [r8 + CRASH_kind], dil
jne 2f
cmp [r8 + CRASH_at], rcx
jl 2f
inc eax
2: add r8, CRASH_SIZE
cmp r8, r9
jb 1b
RET
END

FN crash_gate, rbx
mov rbx, rdi
call place_hash
mov esi, eax
xor edi, edi
call crash_past
cmp eax, 2
cmc
jnc 1f
xor edi, edi
call logs_go
lea rax, [rbx + PLACE_name]
TELL crash_shut, str rax
stc
1: RET
END

FN place_check
cmp r14, [rip + logs_place]
jne 1f
BUBBLE crash_kept
stc
RET
1: mov edi, CRASH_PLACE
mov esi, r12d
call crash_past
neg eax
jnc 2f
mov rax, r12
ITEM_NAME rax
TELL crash_item, str rax
stc
2: RET
END

FN place_risk
bt dword ptr [rip + proven], r12d
jc 1f
EACH qword ptr [r14 + LIVE_present]
mov edi, CRASH_PLACE
mov esi, r12d
mov edx, ebx
call risk_mark
ENDEACH
1: RET
END

FN risk_mark
mov rax, [rip + now_ms]
mov [r15 + PLAYER_risk_at], rax
mov [r15 + PLAYER_risk_kind], edi
mov [r15 + PLAYER_risk_code], esi
mov [r15 + PLAYER_risk_tile], edx
RET
END

FN alive_check
call peer_of
mov ecx, [rcx + HOST_serviceTime]
sub ecx, [rax + PEER_lastReceiveTime]
mov rax, [rip + now_ms]
sub rax, rcx
mov [r15 + PLAYER_alive], rax
cmp dword ptr [r15 + PLAYER_risk_kind], CRASH_PLACE
jne 1f
sub rax, [r15 + PLAYER_risk_at]
cmp rax, PROOF_TIME
jl 1f
mov ecx, [r15 + PLAYER_risk_code]
AT rdx, proven
bts [rdx], ecx
and dword ptr [r15 + PLAYER_risk_kind], 0
1: RET
END

FN crash_judge
mov dword ptr [r15 + PLAYER_rescues], RESCUES + 1
cmp r14, [rip + logs_place]
je 9f
mov rcx, [r15 + PLAYER_alive]
mov rax, [rip + now_ms]
sub rax, rcx
cmp rax, CRASH_SILENT
jb 9f
add rcx, CRASH_SLACK
sub rcx, [r15 + PLAYER_risk_at]
cmp rcx, CRASH_SPAN
jae 9f
mov edi, [r15 + PLAYER_risk_kind]
mov esi, [r15 + PLAYER_risk_code]
mov edx, [r15 + PLAYER_risk_tile]
call crash_note
test r14, r14
jz 9f
cmp dword ptr [r15 + PLAYER_risk_kind], CRASH_PLACE
je place_undo
9: RET
END

FN place_undo, rbx, rbp, r12, r13
mov ebx, [r15 + PLAYER_risk_tile]
mov r12d, [r15 + PLAYER_risk_code]
AT rdx, proven
btr [rdx], r12d
lea rbp, [r14 + rbx * 8 + PLACE_tiles]
movzx eax, word ptr [rbp]
test eax, eax
jnz 1f
movzx eax, word ptr [rbp + TILE_back]
1: cmp eax, r12d
jne 2f
mov edi, ebx
call note_clear
call tile_gone
mov edi, r12d
GO item_return
2: RET
END

FN tile_shown
movzx ecx, ax
ITEM_AT rcx
movzx ecx, byte ptr [rcx + ITEM_kind]
AT rdx, kinds
test byte ptr [rdx + rcx], KIND_LATER
jz 1f
xor ax, ax
btr rax, 48
1: RET
END
