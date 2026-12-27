#include "core.inc"
#include "feats.inc"
#include "button.inc"
#include "drop.inc"
#include "tables/table.inc"

.equ MASTER, 4620
.equ REPLICATOR, 6412
.equ DOUBLE_IN, 20
.equ PASS, 60
.equ PASS_MASTER, 50
.equ PIN, 7310
.equ PIN_MORE, 3
.equ TOTS, 10270
.equ TOTS_MORE, 10
.equ GEMONADE, 6914
.equ COOK_GEMS, 300
.equ BUNNY, 5984
.equ BILBY, 9456
.equ BILBY_RECIPE, 9468
.equ OPTIONAL, 0xFFFE
.equ SLACK, 10
.equ SLACK_START, 60
.equ COOK_MOST, 2000
.equ EVENTS, 11
.equ OVENS, 64
.equ COOK_XP, 5
.equ SPICES, 4568
.equ FIRE_IN, 4
.equ IS_OVEN, 0x62
.equ WORD_ROW, 12

STRUCT OVEN
F place, 8
F tile
F start
F speed
F count
F events, EVENTS * 4 + 4
ENDS

CONST
.balign 2
#include "tables/cooks.inc"
heats: .asciz "Low\0\0\0\0"
.asciz "Medium\0"
.asciz "High\0\0\0"
.macro WORD most, text
1: .byte \most
.asciz "\text"
.org 1b + WORD_ROW
.endm
words: WORD 10, Raw
WORD 50, Uncooked
WORD 85, Underdone
WORD 97, Cooked
WORD 105, Perfect
WORD 130, "Well-Done"
WORD 170, Overcooked
WORD 255, Burnt

ROOM ovens, OVENS*OVEN_SIZE

FN cook_known
AT rax, cooks
1: cmp word ptr [rax], 0
je 4f
add rax, 2
2: movzx ecx, word ptr [rax]
add rax, 4
cmp ecx, 1
jb 3f
cmp ecx, edi
jne 2b
RET
3: sub rax, 2
jmp 1b
4: stc
RET
END

FN oven_time
mov eax, [rip + now_ms]
sub eax, [rsi + OVEN_start]
mul dword ptr [rsi + OVEN_speed]
mov ecx, 100
div ecx
cmp eax, COOK_MOST
RET
END

FN oven_find
AT rsi, ovens
mov edi, OVENS
1: cmp [rsi + OVEN_place], r14
jne 2f
cmp [rsi + OVEN_tile], ebx
jne 2f
call oven_time
jb 3f
2: add rsi, OVEN_SIZE
dec edi
jnz 1b
stc
RET
3: clc
RET
END

FN feed_oven
mov edi, r12d
call cook_known
jc 8f
call tile_mine
cmc
jnc 9f
call oven_find
jnc 1f
call tile_page
mov eax, r12d
ITEM_NAME rax
SHOW dlg_oven, str rax, num r12
call page_send
clc
RET
1: mov edx, r12d
call oven_add
clc
9: RET
8: AT rsi, cook_no
GO feed_refuse
END

FN oven_add, rbp, r12
mov rbp, rsi
mov r12d, edx
cmp dword ptr [rbp + OVEN_count], EVENTS
jae 9f
cmp r12d, FIST
je 1f
mov edi, r12d
or esi, -1
call bag_change
jc 9f
1: mov rsi, rbp
call oven_time
mov ecx, [rbp + OVEN_count]
inc dword ptr [rbp + OVEN_count]
shl eax, 16
or eax, r12d
mov [rbp + rcx * 4 + OVEN_events], eax
mov eax, [rip + now_ms]
sub eax, [rbp + OVEN_start]
xor edx, edx
mov ecx, 1000
div ecx
BUBBLE cook_time, num rax
mov edi, ebx
call tile_send
mov rsi, rbp
GO cook_check
9: RET
END

FN on_oven, rbx, rbp, r12, r13
mov ebx, edi
KEYNUM item
jc 9f
mov r12d, eax
mov edi, eax
call cook_known
jc 9f
KEY button
jc 9f
mov rsi, rax
call number_read
jc 9f
mov r13d, eax
dec eax
cmp eax, 3
jae 9f
call tile_mine
jc 9f
call oven_find
jnc 9f
AT rbp, ovens
mov r8d, OVENS
1: mov rsi, rbp
cmp qword ptr [rbp + OVEN_place], 0
je 2f
call oven_time
jae 2f
add rbp, OVEN_SIZE
dec r8d
jnz 1b
9: RET
2: mov edi, r12d
or esi, -1
call bag_change
jc 9b
mov [rbp + OVEN_place], r14
mov [rbp + OVEN_tile], ebx
mov eax, [rip + now_ms]
mov [rbp + OVEN_start], eax
mov [rbp + OVEN_speed], r13d
mov dword ptr [rbp + OVEN_count], 1
mov [rbp + OVEN_events], r12d
lea rbp, [r14 + rbx * 8 + PLACE_tiles]
or word ptr [rbp + TILE_flags], TILE_ON
call oven_shows
FX lit
RET
END

FN oven_hit
call oven_find
jc 9f
mov ecx, [rsi + OVEN_count]
1: cmp word ptr [rsi + rcx * 4 + OVEN_events - 4], FIST
je 2f
dec ecx
jnz 1b
mov edx, FIST
GO oven_add
2: BUBBLE cook_thrown
FX charred
GO oven_off
9: RET
END

FN oven_off
call oven_find
jc 1f
and qword ptr [rsi + OVEN_place], 0
1: and word ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], ~TILE_ON
GO oven_shows
END

FN oven_shows
TOUCH r14
mov edi, ebx
GO tile_send
END

FN oven_kinds
xor r8d, r8d
xor edx, edx
mov ecx, [rsi + OVEN_count]
1: movzx eax, word ptr [rsi + rcx * 4 + OVEN_events - 4]
inc r8d
sub eax, SPICES
cmp eax, 4
ja 2f
bts edx, eax
sbb r8d, 0
2: dec ecx
jnz 1b
RET
END

FN cook_check, rbp, r12, r13
call oven_kinds
AT r13, cooks
1: movzx ebp, word ptr [r13]
test ebp, ebp
jz 9f
add r13, 2
xor r9d, r9d
xor r10d, r10d
xor r11d, r11d
xor r12d, r12d
2: movzx eax, word ptr [r13]
add r13, 2
test eax, eax
jz 6f
movzx edx, word ptr [r13]
add r13, 2
mov ecx, [rsi + OVEN_count]
3: cmp [rsi + rcx * 4 + OVEN_events - 4], ax
je 4f
dec ecx
jnz 3b
cmp edx, OPTIONAL
setne cl
add r12d, ecx
jmp 2b
4: inc r9d
cmp edx, OPTIONAL
jae 2b
movzx eax, word ptr [rsi + rcx * 4 + OVEN_events - 2]
sub eax, edx
mov ecx, eax
neg ecx
cmovns eax, ecx
mov ecx, 100 + SLACK
test edx, edx
mov edx, 100 + SLACK_START
cmovz ecx, edx
sub ecx, eax
mov eax, 0
cmovs ecx, eax
mov eax, 100
cmp ecx, eax
cmova ecx, eax
sub eax, ecx
or ax, [r13 - 2]
jz 2b
add r10d, ecx
inc r11d
jmp 2b
6: test r12d, r12d
jnz 1b
cmp r9d, r8d
jne 1b
mov eax, r10d
xor edx, edx
div r11d
mov r12d, eax
mov edi, PIN
call wearing
jc 1f
add r12d, PIN_MORE
1: mov edi, TOTS
call buff_has
jc 1f
add r12d, TOTS_MORE
1: mov edi, 29
call ill_mine
jc 1f
sub r12d, 10
mov eax, 0
cmovs r12d, eax
1: mov edi, 12780
call wearing
jc 1f
add r12d, 3
1: mov eax, 100
cmp r12d, eax
cmova r12d, eax
call oven_off
movzx r13d, word ptr [r14 + rbx * 8 + PLACE_tiles]
mov ecx, PASS
mov eax, PASS_MASTER
cmp r13d, MASTER
cmove ecx, eax
cmp r12d, ecx
jb 8f
AT rdx, ranks
mov ecx, ranks_rows
2: cmp [rdx], bp
jne 3f
cmp r12w, [rdx + 2]
jae 3f
movzx ebp, word ptr [rdx + 4]
3: add rdx, 6
dec ecx
jnz 2b
test ebp, ebp
jz 8f
cmp ebp, BUNNY
jne 1f
mov esi, BILBY_RECIPE
call bag_count
jc 1f
mov ebp, BILBY
1: mov esi, 1
cmp r13d, REPLICATOR
jne 1f
mov edi, DOUBLE_IN
call dice
cmp eax, 1
mov esi, 1
adc esi, 0
1: mov edi, ebp
mov edx, ebx
call drop_tile
mov edi, GEMONADE
call buff_has
jc 1f
mov edi, COOK_GEMS
mov esi, ebx
call gems_tile
1: mov edi, r12d
call ill_cook
mov edi, COOK_XP
call xp_give
FEAT F_COOK
call day_dish
ITEM_NAME rbp
BUBBLE cook_done, str rbp, num r12
FX served
RET
8: BUBBLE cook_burnt, num r12
FX charred
GO oven_fire
9: RET
END

FN oven_fire, rbp
mov edi, FIRE_IN
call dice
test eax, eax
jnz 9f
lea rbp, [r14 + rbx * 8 + PLACE_tiles]
GO fire_light
9: RET
END

FN oven_extra, r12, r13
push rdi
push rdi
call oven_find
pop rdi
pop rdi
jc 3f
mov r12d, eax
mov eax, [rsi + OVEN_speed]
stosd
mov r13, rdi
stosd
and dword ptr [r13], 0
mov ecx, [rsi + OVEN_count]
add rsi, OVEN_events
1: lodsd
cmp ax, FIST
je 2f
movzx r8d, ax
shr eax, 16
call oven_dose
xchg eax, r8d
stosd
xchg eax, r8d
stosd
add dword ptr [r13], 2
2: dec ecx
jnz 1b
xor eax, eax
stosd
RET
3: add rdi, 12
RET
END

FN oven_dose
sub eax, r12d
neg eax
lea eax, [rax + rax * 2]
xor edx, edx
mov r9d, 10
div r9d
RET
END

FN oven_word
push rax
push rax
AT rdx, doneness
mov ecx, doneness_rows
call pair_find
pop rcx
pop rcx
AT rsi, nothing
jc 9f
movsx edi, ax
mov eax, edi
neg eax
cmovns edi, eax
imul eax, ecx, 100
xor edx, edx
div edi
mov ecx, 255
cmp eax, ecx
cmova eax, ecx
AT rsi, words
1: cmp al, [rsi]
lea rsi, [rsi + WORD_ROW]
ja 1b
sub rsi, WORD_ROW - 1
9: RET
END

FN oven_page, rbp, r12, r13
call oven_find
jnc 1f
SHOW dlg_oven_cold
SHOW dlg_shut
RET
1: mov rbp, rsi
mov r12d, eax
mov ecx, [rbp + OVEN_speed]
imul edi, ecx, 10
xor edx, edx
div edi
AT rdx, heats
lea rcx, [rdx + rcx * 8 - 8]
SHOW dlg_oven_hot, str rcx, num rax
xor r13d, r13d
2: movzx edi, word ptr [rbp + r13 * 4 + OVEN_events]
cmp edi, FIST
je 3f
movzx eax, word ptr [rbp + r13 * 4 + OVEN_events + 2]
call oven_dose
push rax
push rax
call oven_word
pop rax
pop rax
mov ecx, 3
imul ecx, [rbp + OVEN_speed]
xor edx, edx
div ecx
movzx ecx, word ptr [rbp + r13 * 4 + OVEN_events]
mov rdx, rcx
ITEM_NAME rdx
SHOW dlg_oven_row, num rcx, str rdx, str rsi, num rax
3: inc r13d
cmp r13d, [rbp + OVEN_count]
jb 2b
SHOW dlg_oven_end
SHOW dlg_shut
RET
END

FN ovens_tick, rbx, rbp, r12
AT rbp, ovens
mov r12d, OVENS
1: cmp [rbp + OVEN_place], r14
jne 4f
mov ebx, [rbp + OVEN_tile]
cmp ebx, [r14 + PLACE_count]
jae 2f
movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
ITEM_AT rax
cmp byte ptr [rax + ITEM_kind], IS_OVEN
jne 2f
test word ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], TILE_ON
jz 2f
mov rsi, rbp
call oven_time
jae 3f
mov edi, ebx
call tile_send
jmp 4f
2: and qword ptr [rbp + OVEN_place], 0
jmp 4f
3: FX charred
and qword ptr [rbp + OVEN_place], 0
call oven_off
call oven_fire
4: add rbp, OVEN_SIZE
dec r12d
jnz 1b
RET
END
