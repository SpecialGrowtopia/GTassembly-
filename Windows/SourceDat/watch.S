#include "core.inc"
#include "sql.inc"

.equ DOUBT_TELL, 30000
.equ DOUBT_KICK, 100000
.equ DOUBT_REST, 60000
.equ RUN_SPAN, 4000
.equ RUN_MOST, 700
.equ LOFT_SPAN, 8000
.equ LOFT_FALL, 64
.equ RICH_LOCKS, 5000
.equ RICH_GEMS, 2000000
.equ HAUL_LEAST, 10

.macro CHEAT name, points, most
.long \points * 1000, \most * 1000
LINK cheat_\name
.long 0
.endm

CONST
.balign 4
cheats:
#include "tables/cheats.inc"

FN staff_warn
push rdi
push rdi
LOG warn, watch_seen, at line_text
call staff_hear
pop rdi
pop rdi
or edi, HIDDEN
xor esi, esi
call buzz_add
GO keep_now
END

FN suspect, rbx, rbp, r12
mov ebx, edi
cmp dword ptr [rip + settings + SET_cheat_guard], 0
je 9f
test dword ptr [r15 + PLAYER_state], ON_IN
jz 9f
mov edi, CAN_STAFF
call can
jnc 9f
AT rax, cheats
shl ebx, 4
add rbx, rax
mov r12, [rip + now_ms]
mov rbp, [r15 + PLAYER_doubt]
cmp rbp, r12
cmovb rbp, r12
sub rbp, r12
mov ecx, [rbx + 4]
cmp rcx, rbp
cmovb rcx, rbp
mov eax, [rbx]
add rbp, rax
cmp rbp, rcx
cmova rbp, rcx
lea rax, [r12 + rbp]
mov [r15 + PLAYER_doubt], rax
AT rsi, cheat_out
cmp rbp, DOUBT_KICK
jb 1f
cmp dword ptr [rip + settings + SET_cheat_guard], 2
jb 1f
call cheat_tell
TELL cheat_kicked
GO player_drop
1: AT rsi, cheat_told
cmp rbp, DOUBT_TELL
jb 9f
sub r12, [r15 + PLAYER_doubt_told]
cmp r12, DOUBT_REST
jb 9f
add r12, [r15 + PLAYER_doubt_told]
mov [r15 + PLAYER_doubt_told], r12
call cheat_tell
9: RET
END

FN cheat_tell
push rsi
lea rcx, [rbx + 8]
FOLLOW rcx
call place_said
pop rsi
LINE , str [r15+PLAYER_name], str rax, str rcx
mov edi, BUZZ_WATCH
GO staff_warn
END

FN place_said
AT rcx, place_none
test r14, r14
lea r8, [r14 + PLACE_name]
cmovnz rcx, r8
RET
END

FN watch_move
mov r8, [rip + now_ms]
cvttss2si eax, [rbx + HEAD_x]
cvttss2si ecx, [r15 + PLAYER_place_x]
sub eax, ecx
mov ecx, eax
neg ecx
cmovns eax, ecx
add eax, [r15 + PLAYER_run]
mov [r15 + PLAYER_run], eax
mov rcx, r8
sub rcx, [r15 + PLAYER_run_at]
cmp rcx, RUN_SPAN
jb 1f
mov [r15 + PLAYER_run_at], r8
and dword ptr [r15 + PLAYER_run], 0
imul rax, rax, 1000
xor edx, edx
div rcx
cmp rax, RUN_MOST
jb 1f
mov edi, CHEAT_speed
call suspect
1: test dword ptr [r15 + PLAYER_status], STATUS_GHOST
jnz 8f
cvttss2si ecx, [rbx + HEAD_x]
cvttss2si edx, [rbx + HEAD_y]
call body_index
test ecx, ecx
jz 8f
test edx, edx
jz 8f
mov esi, [r14 + PLACE_wide]
dec esi
cmp ecx, esi
je 8f
lea edi, [rdx + 1]
cmp edi, [r14 + PLACE_high]
je 8f
lea esi, [rsi * 8 + 8]
lea rdx, [r14 + rax * 8 + PLACE_tiles]
sub rdx, rsi
mov ecx, 3
2: mov ax, [rdx - 8]
or ax, [rdx]
or ax, [rdx + 8]
jnz 8f
add rdx, rsi
dec ecx
jnz 2b
mov r8, [rip + now_ms]
cvttss2si eax, [rbx + HEAD_y]
mov rcx, [r15 + PLAYER_loft_at]
test rcx, rcx
jz 7f
lea edx, [rax - LOFT_FALL]
cmp edx, [r15 + PLAYER_loft_y]
jg 7f
sub rcx, r8
cmp rcx, -LOFT_SPAN
jg 9f
mov [r15 + PLAYER_loft_at], r8
mov edi, CHEAT_loft
GO suspect
7: mov [r15 + PLAYER_loft_at], r8
mov [r15 + PLAYER_loft_y], eax
RET
8: and qword ptr [r15 + PLAYER_loft_at], 0
9: RET
END

FN locks_owned, rbx, rbp
mov rax, [r15 + PLAYER_account]
mov rbx, [rax + ACCOUNT_purse + PURSE_vault]
.irp lock, WORLD_LOCK, DIAMOND_LOCK, BLUE_LOCK
mov esi, \lock
call bag_count
mov ecx, 0
cmovc eax, ecx
.ifc \lock, DIAMOND_LOCK
imul eax, eax, 100
.endif
.ifc \lock, BLUE_LOCK
imul eax, eax, 10000
.endif
add rbx, rax
.endr
mov rax, rbx
RET
END

FN riches_tick
EACH qword ptr [rip + online]
call riches_check
ENDEACH
RET
END

FN riches_check
call locks_owned
mov rcx, rax
xchg rcx, [r15 + PLAYER_riches]
sub rax, rcx
mov rdx, [r15 + PLAYER_account]
mov rdx, [rdx + ACCOUNT_purse + PURSE_gems]
mov rcx, rdx
xchg rcx, [r15 + PLAYER_rich_gems]
sub rdx, rcx
bts dword ptr [r15 + PLAYER_rich_known], 0
jnc 9f
cmp rax, RICH_LOCKS
jge 1f
cmp rdx, RICH_GEMS
jl 9f
1: push rax
push rdx
mov edi, CAN_STAFF
call can
pop rdx
pop rax
jnc 9f
cmp dword ptr [rip + settings + SET_cheat_guard], 0
je 9f
xor ecx, ecx
test rax, rax
cmovs rax, rcx
test rdx, rdx
cmovs rdx, rcx
LINE cheat_riches, str [r15+PLAYER_name], big rax, big rdx
mov edi, BUZZ_WATCH
GO staff_warn
9: RET
END

FN haul, rbx, rbp, r12, r13
mov ebx, edi
mov ebp, esi
mov r12, rdx
mov r13d, ecx
cmp edi, DIAMOND_LOCK
je 1f
cmp edi, BLUE_LOCK
je 1f
test ecx, ecx
jnz 1f
cmp edi, WORLD_LOCK
jne 9f
cmp esi, HAUL_LEAST
jb 9f
1: mov edx, ebx
ITEM_NAME rdx
call place_said
mov rsi, r12
LINE , str [r15+PLAYER_name], num rbp, str rdx, str rcx, num r13
xor esi, esi
test r13d, r13d
cmovnz esi, [r14 + PLACE_owner]
mov edi, HIDDEN
or edi, ebx
GO buzz_add
9: RET
END

FN device_good
mov rsi, rax
xor ecx, ecx
mov dl, [rsi]
xor r8d, r8d
1: mov al, [rsi + rcx]
test al, al
jz 2f
cmp al, dl
setne al
or r8b, al
inc ecx
cmp ecx, DEVICE_SIZE
jbe 1b
2: xor ecx, DEVICE_SIZE
xor r8b, 1
or cl, r8b
neg ecx
RET
END

FN device_read
KEY rid
jc 1f
call device_good
jnc 2f
1: KEY wk
jc 9f
call device_good
jc 9f
2: mov rdi, rsi
mov esi, DEVICE_SIZE
lea rdx, [r15 + PLAYER_device]
C SHA256
9: RET
END

FN device_check
cmp qword ptr [r15 + PLAYER_device], 0
je 9f
mov edi, 20 + DEVICE_SIZE
mov esi, SQL_device_put + 1 | (SQL_device_trim + 1) << 8 | (SQL_device_banned + 1) << 16
AT rdx, device_judged
call ask_new
jc 9f
lea rdi, [rax + ASK_args]
mov rcx, [r15 + PLAYER_account]
mov ecx, [rcx + ACCOUNT_id]
mov [rdi], rcx
mov rcx, [rip + now_s]
mov [rdi + 8], rcx
mov dword ptr [rdi + 16], DEVICE_SIZE
movdqu xmm0, [r15 + PLAYER_device]
movdqu [rdi + 20], xmm0
movdqu xmm0, [r15 + PLAYER_device + 16]
movdqu [rdi + 36], xmm0
mov rdi, rax
call ask_send
9: RET
END

FN device_judged, rbx, rbp
mov rbx, rdi
test r15, r15
jz 9f
cmp dword ptr [rbx + ASK_rows + 8], 0
je 9f
cmp dword ptr [rip + settings + SET_device_ban], 0
je 9f
mov edi, CAN_STAFF
call can
jnc 9f
mov rbp, [rbx + ASK_answers + BUF_SIZE * 2 + BUF_data]
LINE device_tried, str [r15+PLAYER_name]
mov edi, HIDDEN | BUZZ_WATCH
mov esi, [rbp]
call buzz_add
mov rcx, [rbp + 8]
call span
LINE device_told, str rax
mov rsi, rax
call login_deny
9: mov rdi, rbx
GO ask_free
END
