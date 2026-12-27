#include "core.inc"

.equ DIALOG_REACH, 17
.equ ANY_KIND, 0xFF

STRUCT ACT
F hash
F call
F states, 1
F rate, 1
F pieces, 1
F spare, 1
F bytes, 2
F spare2, 2
ENDS

STRUCT DLG
F hash
F call
F states, 1
F kind, 1
F other, 1
F spare, 1
ENDS

STRUCT CMD
F hash
F call
F right, 1
F rate, 1
F setting, 2
F help
ENDS

STRUCT PACK
F call
F states, 1
F rate, 1
F needs, 1
F spare, 1
ENDS

.equ ANYONE, 0xffff
.equ BODY_MOVE, 0xfffe
.equ STRANGERS, 100
.equ STRANGER_LETTERS, 48

.macro ONCE name
.ifdef \name
.error "\name is listed twice"
.endif
.set \name, 1
.endm

.macro ACTION name, handler, states, rate, bytes, pieces
ONCE once_action_\name
HASH \name
LINK \handler
.byte \states, RATE_\rate, \pieces, 0
.short \bytes, 0
.endm

.macro DIALOG name, handler, states, kind=0, other=0, third=0
ONCE once_dialog_\name
.if (\kind) && ((\states) & ON_MENU)
.error "\name: a tile dialog needs a world"
.endif
HASH \name
LINK \handler
.byte \states, \kind, \other, \third
.endm

.macro HELP text
.long 0
LINK command_help
.byte CAN_ANY, RATE_general
.short ANYONE
LINK \text
.endm

.macro GESTURE name, shown=0
ONCE once_command_\name
HASH \name
LINK on_gesture
.byte CAN_ANY, RATE_general
.short BODY_MOVE
.ifc \shown,0
.long 0
.else
LINK \shown
.endif
.endm

.macro COMMAND name, handler, rate, help=0, right=ANY, setting
ONCE once_command_\name
HASH \name
LINK \handler
.byte CAN_\right, RATE_\rate
.ifb \setting
.short ANYONE
.else
.short SET_\setting
.endif
.ifc \help,0
.long 0
.else
LINK \help
.endif
.endm

.macro DEED name, usage, handler, right, rest:vararg
COMMAND \name, on_deed, general, help_\usage, \right
.endm

.macro ALIAS name, usage, handler, right, rest:vararg
COMMAND \name, on_deed, general, 0, \right
.endm

.macro PRESS rest:vararg
.endm

.macro PACKET type, handler, states, rate, needs
.org packets + (\type) * PACK_SIZE
LINK \handler
.byte \states, RATE_\rate, \needs, 0
.endm

.macro RATE name, burst, every
.long \every, (\burst - 1) * \every
.endm

CONST
.balign 4
rates:
#include "tables/rates.inc"
actions:
#include "tables/actions.inc"
actions_end:
dialogs:
#include "tables/dialogs.inc"
dialogs_end:
commands:
#include "tables/commands.inc"
#include "tables/deeds.inc"
commands_end:
packets:
#include "tables/packets.inc"
.org packets + PACKET_TYPES * PACK_SIZE

FN rate_take
movzx edi, dil
AT rcx, rates
mov eax, [rcx + rdi * 8]
mov ecx, [rcx + rdi * 8 + 4]
mov rdx, [r15 + rdi * 8 + PLAYER_rates]
mov rsi, [rip + now_us]
cmp rdx, rsi
cmovb rdx, rsi
sub rdx, rsi
cmp rcx, rdx
jb 1f
add rdx, rsi
add rdx, rax
mov [r15 + rdi * 8 + PLAYER_rates], rdx
1: RET
END

FN on_packet, rbx, rbp
mov rbx, rsi
mov ebp, edx
test dword ptr [r15 + PLAYER_state], ON_ANY
jz 9f
call flood_check
jc 9f
cmp ebp, 5
jbe 9f
mov eax, [rbx]
cmp eax, 4
je 1f
sub eax, 2
cmp eax, 1
ja 9f
cmp ebp, TEXT_LIMIT
ja 9f
lea rsi, [rbx + 4]
lea edx, [rbp - 5]
call text_read
mov edx, ebp
call on_text
9: RET
1: cmp ebp, 60
jb 9b
lea rsi, [rbx + 60]
movzx ecx, byte ptr [rsi + HEAD_type]
cmp ecx, PACKET_TYPES
jae 9b
AT rbx, packets
lea rbx, [rbx + rcx * PACK_SIZE]
mov al, [r15 + PLAYER_state]
test [rbx + PACK_states], al
jz 9b
sub ebp, 60
cmp ebp, [rsi + HEAD_length]
jae 2f
and dword ptr [rsi + HEAD_length], 0
2: movups xmm0, [rsi + HEAD_x]
call finite
jnz 5f
test byte ptr [rbx + PACK_needs], NEED_TILE
jz 3f
mov eax, [rsi + HEAD_tile_x]
cmp eax, [r14 + PLACE_wide]
jae 9b
mov eax, [rsi + HEAD_tile_y]
cmp eax, [r14 + PLACE_high]
jae 9b
3: test byte ptr [rbx + PACK_needs], NEED_SPOT
jz 4f
roundss xmm0, [rsi + HEAD_x], 1
cvttss2si eax, xmm0
mov ecx, [r14 + PLACE_wide]
shl ecx, 5
cmp eax, ecx
jae 9b
roundss xmm0, [rsi + HEAD_y], 1
cvttss2si eax, xmm0
mov ecx, [r14 + PLACE_high]
shl ecx, 5
cmp eax, ecx
jae 9b
4: push rsi
mov dil, [rbx + PACK_rate]
call rate_take
pop rsi
jc 9b
FOLLOW rbx
call guarded
RET
5: mov edi, CHEAT_number
GO suspect
END

FN finite
mov eax, 0x7F800000
movd xmm1, eax
pshufd xmm1, xmm1, 0
pand xmm0, xmm1
pcmpeqd xmm0, xmm1
pmovmskb eax, xmm0
test eax, eax
RET
END

FN row_find
push rsi
call text_hash
pop rsi
1: cmp rbx, r9
jae 2f
cmp [rbx], eax
je 3f
add rbx, r8
jmp 1b
2: stc
3: RET
END

FN on_text, rbx, rbp
mov ebp, edx
AT rdi, heard_text
AT rsi, key_action
call text_same
AT rsi, heard_text
jne 1f
KEY action
jc 9f
mov rsi, rax
1: AT rbx, actions
AT r9, actions_end
mov r8d, ACT_SIZE
call row_find
jc 5f
mov al, [r15 + PLAYER_state]
test [rbx + ACT_states], al
jz 9f
movzx eax, word ptr [rbx + ACT_bytes]
cmp ebp, eax
ja 9f
movzx eax, byte ptr [rbx + ACT_pieces]
cmp [rip + piece_count], eax
jb 9f
mov dil, [rbx + ACT_rate]
call rate_take
jc 9f
add rbx, ACT_call
FOLLOW rbx
call guarded
9: RET
5: test dword ptr [r15 + PLAYER_state], ON_IN
jz 9b
call stranger
jc 9b
LOG info, action_unknown, str rsi
RET
END

FN stranger
mov rdx, rsi
mov ecx, STRANGER_LETTERS
1: movzx eax, byte ptr [rdx]
inc rdx
test eax, eax
jz 3f
cmp al, '_'
je 2f
or al, 32
sub al, 'a'
cmp al, 26
jb 2f
add al, 'a' - '0'
cmp al, 10
jae 4f
2: dec ecx
jnz 1b
4: stc
RET
3: push rsi
call text_hash
pop rsi
AT rdi, stranger_names
mov ecx, [rip + stranger_count]
mov [rdi + rcx * 4], eax
inc ecx
repne scasd
test ecx, ecx
jnz 4b
mov ecx, STRANGERS - 1
cmp ecx, [rip + stranger_count]
jb 5f
inc dword ptr [rip + stranger_count]
5: RET
END

pickers: .asciz "put"
.asciz "item"
.asciz "stock"
.asciz "target"
.asciz "cloth"
.asciz "feed"
.asciz "cmd"
.asciz "mascot"
.asciz "billboard_item"
.asciz "s0"
.asciz "s1"
.asciz "s2"
.byte 0

FN choice_note, rbx
KEY button
jnc 4f
AT rbx, pickers
1: mov rsi, rbx
call key_number
jnc 3f
2: inc rbx
cmp byte ptr [rbx - 1], 0
jne 2b
cmp byte ptr [rbx], 0
jne 1b
4: RET
3: mov [r15 + PLAYER_chosen], eax
mov rax, [rip + now_ms]
mov [r15 + PLAYER_chose_at], rax
RET
END

FN just_chosen
cmp eax, [r15 + PLAYER_chosen]
jne 1f
mov rcx, [rip + now_ms]
sub rcx, [r15 + PLAYER_chose_at]
cmp rcx, 250
sbb ecx, ecx
inc ecx
1: RET
END

FN on_dialog, rbx, rbp
call choice_note
KEY dialog_name
jc 9f
mov rsi, rax
AT rbx, dialogs
AT r9, dialogs_end
mov r8d, DLG_SIZE
call row_find
jc 8f
mov al, [r15 + PLAYER_state]
test [rbx + DLG_states], al
jz 9f
cmp byte ptr [rbx + DLG_kind], 0
je 3f
KEYNUM tilex
jc 9f
mov ebp, eax
KEYNUM tiley
jc 9f
mov esi, eax
mov edi, ebp
call tile_open
jc 9f
mov dl, [rbx + DLG_kind]
cmp dl, ANY_KIND
je 4f
cmp dl, [rax + ITEM_kind]
je 4f
mov dx, [rbx + DLG_other]
mov al, [rax + ITEM_kind]
cmp al, dl
je 4f
cmp al, dh
jne 9f
4: mov edi, [r14 + PLACE_wide]
imul edi, esi
add edi, ebp
3: add rbx, DLG_call
FOLLOW rbx
call guarded
9: RET
8: call stranger
jc 1f
LOG info, dialog_unknown, str rsi
1: KEY button
jc 9b
GO system_later
END

FN tile_open
cmp edi, [r14 + PLACE_wide]
jae 8f
cmp esi, [r14 + PLACE_high]
jae 8f
mov r8d, edi
mov edi, CAN_FAR
call can
mov edi, r8d
jnc 2f
cvttss2si eax, [r15 + PLAYER_place_x]
shr eax, 5
sub eax, edi
add eax, DIALOG_REACH
cmp eax, DIALOG_REACH * 2
ja 8f
cvttss2si eax, [r15 + PLAYER_place_y]
shr eax, 5
sub eax, esi
add eax, DIALOG_REACH
cmp eax, DIALOG_REACH * 2
ja 8f
2: mov eax, [r14 + PLACE_wide]
imul eax, esi
add eax, edi
movzx eax, word ptr [r14 + rax * 8 + PLACE_tiles]
ITEM_AT rax
clc
RET
8: stc
RET
END

FN on_nothing
RET
END

FN on_command, rbx, rbp, r12
mov rbp, rsi
lea r12, [rsi - 1]
1: mov al, [rbp]
mov cl, al
sub cl, 'A'
cmp cl, 26
jae 2f
or byte ptr [rbp], 32
2: inc rbp
test al, al
jz 3f
cmp al, 32
jne 1b
mov byte ptr [rbp - 1], 0
inc rbp
3: dec rbp
4: cmp byte ptr [rbp], 32
jne 5f
inc rbp
jmp 4b
5: cmp word ptr [rsi], '?'
jne 6f
AT rsi, command_help_name
6: AT rbx, commands
AT r9, commands_end
mov r8d, CMD_SIZE
call row_find
jc 8f
call command_rank
jc 8f
mov dil, [rbx + CMD_rate]
call rate_take
jc 9f
mov rdi, r12
cmp word ptr [rbx + CMD_setting], BODY_MOVE
jne 7f
cmp dword ptr [rbx + CMD_help], 0
je 7f
lea rcx, [rbx + CMD_help]
FOLLOW rcx
mov rdi, rax
7: mov rsi, rbp
add rbx, CMD_call
FOLLOW rbx
call guarded
9: RET
8: TELL command_unknown
RET
END

FN command_rank
movzx edi, byte ptr [rbx + CMD_right]
call can
jc 1f
movzx ecx, word ptr [rbx + CMD_setting]
cmp ecx, BODY_MOVE
jae 1f
AT rdx, settings
mov rax, [r15 + PLAYER_account]
movzx eax, byte ptr [rax + ACCOUNT_role]
cmp eax, [rdx + rcx]
1: RET
END

FN command_help, rbx
RAW raw_line, at help_title
AT rbx, commands
1: cmp dword ptr [rbx + CMD_help], 0
je 2f
cmp word ptr [rbx + CMD_setting], BODY_MOVE
je 2f
call command_rank
jc 2f
lea rcx, [rbx + CMD_help]
FOLLOW rcx
RAW raw_line, str rax
2: add rbx, CMD_SIZE
AT rax, commands_end
cmp rbx, rax
jb 1b
RET
END

CONST
command_help_name: .asciz "help"
gesture_fp: .asciz "/fp"
gesture_idk: .asciz "/idk"
gesture_fold: .asciz "/fold"

ZERO
.balign 4
stranger_count: .long 0
stranger_names: .zero (STRANGERS + 1) * 4
