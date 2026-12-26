#include "core.inc"
#include "feats.inc"
#include "button.inc"
#include "drop.inc"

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
jc 9f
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

FN cook_check, rbp, r12, r13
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
cmp r9d, [rsi + OVEN_count]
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
RET
8: BUBBLE cook_burnt, num r12
9: RET
END

FN oven_extra
push rdi
call oven_find
pop rdi
jc 3f
mov eax, [rsi + OVEN_speed]
stosd
mov rdx, rdi
stosd
and dword ptr [rdx], 0
mov ecx, [rsi + OVEN_count]
add rsi, OVEN_events
1: lodsd
movzx r8d, ax
cmp r8d, FIST
je 2f
shr eax, 16
xchg eax, r8d
stosd
xchg eax, r8d
stosd
add dword ptr [rdx], 2
2: dec ecx
jnz 1b
xor eax, eax
stosq
stosd
RET
3: add rdi, 20
RET
END
