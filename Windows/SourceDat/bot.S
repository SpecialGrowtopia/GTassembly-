#include "core.inc"
#include "button.inc"

.equ COMMAND, 5672
.equ IS_COMMAND, 0x72
.equ SHOTS, 5
.equ COMMANDS, 17
.equ BOTS_MOST, 32
.equ ORDERS_MOST, 20
.equ WIDE_ORDER, 15
.equ BOT_EFFECT, 0x95
.equ SHOT_EFFECT, 0x61
.equ HURT_REST, 1
.equ DEAD_REST, 5
.equ BOT_ROW, 6

.macro BOT item, orders, touch, shot
.short \item
.byte \orders, \touch, \shot, 0
.endm

CONST
.balign 2
bots:
#include "tables/bots.inc"
.equ BOT_ROWS, (. - bots) / BOT_ROW
bot_ways: .byte 3, 1, 0, 2

ZERO
.balign 4
beat: .zero 4

FN tile_step
mov eax, edi
xor edx, edx
mov ecx, [r14 + PLACE_wide]
div ecx
test esi, 1
jz 1f
mov eax, 2
sub eax, esi
add edi, eax
add edx, eax
cmp edx, ecx
jmp 2f
1: lea eax, [rsi - 1]
imul eax, ecx
add edi, eax
cmp edi, [r14 + PLACE_count]
2: cmc
mov eax, edi
RET
END

FN player_hurt
mov eax, [rip + now_s]
cmp eax, [r15 + PLAYER_burnt]
jb 9f
mov ecx, HURT_REST
sub [r15 + PLAYER_health], edi
jg 1f
mov ecx, DEAD_REST
1: lea ecx, [rax + rcx]
mov [r15 + PLAYER_burnt], ecx
jg 2f
GO on_respawn
2: call body_tile
mov esi, eax
mov edi, SHOT_EFFECT
xor edx, edx
GO particle
9: RET
END

FN tile_hurt, rbx, rbp
mov ebx, edi
mov ebp, esi
test esi, esi
jz 9f
EACH qword ptr [r14 + LIVE_present]
call body_tile
cmp eax, ebx
jne 1f
mov edi, ebp
call player_hurt
1: ENDEACH
9: RET
END

FN bot_row
movzx edi, word ptr [r14 + rbx * 8 + PLACE_tiles]
AT rax, bots
mov ecx, BOT_ROWS
1: cmp [rax], di
je 2f
add rax, BOT_ROW
dec ecx
jnz 1b
stc
2: RET
END

FN bot_note
mov edi, ebx
mov esi, NOTE_BOT
GO note_get
END

FN bot_tick
inc dword ptr [rip + beat]
AT rdi, bots_run
GO worlds_each
END

FN bots_run, rbx
test dword ptr [r14 + LIVE_jams], JAM_BOT
jz 9f
xor edi, edi
call note_seek
1: cmp rax, rdx
jae 9f
cmp byte ptr [rax + NOTE_kind], NOTE_BOT
jne 2f
movzx ebx, word ptr [rax + NOTE_tile]
test byte ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], TILE_ON
jz 2f
push rax
push rdx
mov rdi, rax
call bot_run
pop rdx
pop rax
2: movzx ecx, word ptr [rax + NOTE_size]
add rax, rcx
jmp 1b
9: RET
END

FN bot_run, rbx, rbp, r12, r13
lea rbp, [rdi + BOTNOTE_orders]
call bot_row
jc 9f
mov r13, rax
movzx ecx, byte ptr [rbp - 1]
test ecx, ecx
jz 9f
mov eax, [rip + beat]
sub ax, [r14 + rbx * 2 + PLACE_values]
movzx eax, ax
shr eax, 1
setc r12b
movzx r12d, r12b
xor edx, edx
div ecx
push rdx
lea r12d, [r12 * 2 - 2]
1: movzx eax, byte ptr [rbp]
cmp eax, 3
ja 2f
AT rcx, bot_ways
movzx esi, byte ptr [rcx + rax]
mov edi, ebx
call tile_step
jc 2f
mov ecx, eax
call tile_solid
cmovnc ebx, eax
2: inc rbp
dec dword ptr [rsp]
jns 1b
pop rdx
mov edi, ebx
movzx esi, byte ptr [r13 + 3]
call tile_hurt
test r12d, r12d
jz 9f
mov edi, BOT_EFFECT
mov esi, ebx
xor edx, edx
call particle
movzx eax, byte ptr [rbp - 1]
sub eax, SHOTS
jb 9f
mov ebp, eax
and eax, 3
AT rcx, bot_ways
movzx r12d, byte ptr [rcx + rax]
and ebp, -4
add ebp, 4
4: mov edi, ebx
mov esi, r12d
call tile_step
jc 9f
mov ecx, eax
call tile_solid
jc 9f
mov ebx, eax
mov edi, SHOT_EFFECT
mov esi, ebx
xor edx, edx
call particle
mov edi, ebx
movzx esi, byte ptr [r13 + 4]
call tile_hurt
dec ebp
jnz 4b
9: RET
END

FN bot_page, rbp, r12, r13
call bot_row
jc 9f
movzx r13d, byte ptr [rax + 2]
call bot_note
sbb rbp, rbp
not rbp
and rbp, rax
xor ecx, ecx
test rbp, rbp
jz 1f
movzx ecx, byte ptr [rbp + BOTNOTE_count]
1: mov r12d, ecx
SHOW dlg_bot, num r12, num r13
cmp r12d, r13d
jae 2f
SHOW dlg_bot_add
2: mov r13d, r12d
neg r12
jz 4f
sub rbp, r12
3: movzx eax, byte ptr [rbp + r12 + BOTNOTE_orders]
lea eax, [rax * 2 + COMMAND]
ITEM_NAME rax
lea ecx, [r12 + r13 + 1]
SHOW dlg_bot_row, num rcx, str rax
inc r12
jnz 3b
AT rax, bot_start
AT rcx, bot_stop
test byte ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], TILE_ON
cmovnz rax, rcx
SHOW dlg_bot_run, str rax
4: SHOW dlg_bot_end
9: RET
END

FN on_bot, rbx, rbp, r12, r13
mov ebx, edi
call tile_mine
jc 9f
call bot_row
jc 9f
mov r13, rax
cmp dword ptr [r14 + PLACE_owner], 1
jnc 1f
BUBBLE bot_unlocked
9: RET
1: call bot_note
sbb rbp, rbp
not rbp
and rbp, rax
KEYNUM cmd
jnc 4f
test rbp, rbp
jz 9b
KEY button
jc 9b
cmp byte ptr [rax], 'r'
jne 2f
cmp byte ptr [rbp + BOTNOTE_count], 0
je 9b
xor word ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], TILE_ON
mov eax, [rip + beat]
inc eax
mov [r14 + rbx * 2 + PLACE_values], ax
jmp 8f
2: lea rsi, [rax + 1]
call number_read
jc 9b
dec eax
movzx ecx, byte ptr [rbp + BOTNOTE_count]
cmp eax, ecx
jae 9b
mov r12d, eax
movzx eax, byte ptr [rbp + r12 + BOTNOTE_orders]
lea edi, [rax * 2 + COMMAND]
mov esi, 1
call bag_change
jc 7f
dec byte ptr [rbp + BOTNOTE_count]
lea rdi, [rbp + r12 + BOTNOTE_orders]
lea rsi, [rdi + 1]
movzx ecx, byte ptr [rbp + BOTNOTE_count]
jnz 3f
and word ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], ~TILE_ON
3: sub ecx, r12d
rep movsb
jmp 8f
4: mov r12d, eax
sub eax, COMMAND
jb 9b
shr eax, 1
jc 9b
cmp eax, COMMANDS
jae 9b
cmp eax, SHOTS
jb 5f
cmp byte ptr [r13 + 4], 0
jne 5f
BUBBLE bot_unarmed
RET
5: test rbp, rbp
jnz 6f
call bots_count
cmp eax, BOTS_MOST
jae 10f
mov edi, ebx
mov esi, NOTE_BOT
mov edx, BOTNOTE_SIZE - NOTE_SIZE
call note_add
jc 9b
lea rbp, [rax - NOTE_SIZE]
mov rdi, rax
xor eax, eax
mov ecx, BOTNOTE_SIZE - NOTE_SIZE
rep stosb
6: mov al, [r13 + 2]
cmp [rbp + BOTNOTE_count], al
jae 9b
mov edi, r12d
or esi, -1
call bag_change
jc 9b
movzx ecx, byte ptr [rbp + BOTNOTE_count]
sub r12d, COMMAND
shr r12d, 1
mov [rbp + rcx + BOTNOTE_orders], r12b
inc byte ptr [rbp + BOTNOTE_count]
8: call jams_count
mov edi, ebx
call tile_saved
call tile_page
call bot_page
GO page_send
7: BUBBLE goods_full
RET
10: BUBBLE bot_crowd, num BOTS_MOST
RET
END

FN bots_count
xor edi, edi
call note_seek
xor r8d, r8d
1: cmp rax, rdx
jae 2f
cmp byte ptr [rax + NOTE_kind], NOTE_BOT
sete cl
movzx ecx, cl
add r8d, ecx
movzx ecx, word ptr [rax + NOTE_size]
add rax, rcx
jmp 1b
2: mov eax, r8d
RET
END

FN bot_extra, rbp
push rdi
call bot_note
pop rdi
mov rdx, rax
mov eax, 0
jc 1f
mov al, [rdx + BOTNOTE_count]
1: stosd
mov ebp, eax
2: dec ebp
js 3f
movzx eax, byte ptr [rdx + BOTNOTE_orders]
inc rdx
lea eax, [rax * 2 + COMMAND]
stosd
xor eax, eax
stosd
stosd
stosw
stosb
jmp 2b
3: xor eax, eax
stosd
test byte ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], TILE_ON
setnz al
stosd
RET
END
