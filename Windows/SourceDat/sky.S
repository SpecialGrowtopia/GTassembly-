#include "core.inc"
#include "button.inc"
#include "tables/table.inc"

.equ HEATWAVE, 3694
.equ EPOCH, 5958
.equ EPOCH_FIRST, 38
.equ INFINITY, 10058
.equ LOOP_MOST, 10
.equ MINUTES_MOST, 1440
.equ GRAVITY_MOST, 1000
.equ GRAVITY, 50
.equ FLAMES, 0x0080FFFF

CONST
TABLE loops, 2
.short 5958, 0
.short 3832, 0
.short 5000, 0
.short 3694, 0
.short 6280, 0
.short 5654, 0
.short 4892, 0
.short 13640, 0
.short 6854, 0
.short 5716, 0
.short 10058, 0
ENDTABLE

FN sky_kind
cmp eax, IS_WEATHER
je 1f
cmp eax, 0x51
je 1f
cmp eax, 0x59
je 1f
cmp eax, 0x86
1: RET
END

FN sky_note
mov esi, NOTE_SKY
GO note_get
END

FN sky_turn, rbx, rbp
mov ebx, edi
movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
cmp eax, EPOCH
jne 2f
movzx ebp, word ptr [r14 + rbx * 2 + PLACE_values]
mov ecx, ebp
shr ecx, 3
and ebp, 7
mov eax, EPOCH_FIRST
jz 9f
popcnt r8d, ebp
call sky_step
1: test edx, edx
jz 3f
lea eax, [rbp - 1]
and ebp, eax
dec edx
jmp 1b
3: bsf eax, ebp
add eax, EPOCH_FIRST
clc
9: RET
2: cmp eax, INFINITY
jne 4f
call sky_note
jc 8f
mov rbp, rax
movzx ecx, word ptr [rbp + SKYNOTE_minutes]
movzx r8d, word ptr [rbp + SKYNOTE_count]
test r8d, r8d
jz 8f
call sky_step
movzx eax, word ptr [rbp + rdx * 2 + SKYNOTE_items]
4: mov edi, eax
GO sky_find
8: stc
RET
END

FN sky_step
mov eax, 1
test ecx, ecx
cmovz ecx, eax
imul ecx, ecx, 60
mov eax, [rip + now_s]
xor edx, edx
div ecx
xor edx, edx
div r8d
RET
END

FN sky_tick
AT rdi, sky_check
GO worlds_each
END

FN sky_check, rbx
movzx ebx, word ptr [r14 + PLACE_head + WORLDHEAD_weather_tile]
test ebx, ebx
jz 9f
movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
cmp eax, EPOCH
je 1f
cmp eax, INFINITY
jne 9f
1: mov edi, ebx
call sky_turn
jc 9f
cmp [r14 + PLACE_head + WORLDHEAD_weather], al
je 9f
mov edi, eax
GO sky_set
9: RET
END

FN sky_rows, rbx, r12, r13
mov r13, rsi
xor ebx, ebx
1: cmp ebx, r12d
jae 2f
movzx eax, word ptr [rbp + rbx * 2 + SKYNOTE_items]
mov ecx, eax
ITEM_NAME rax
mov rsi, r13
SHOW , num rbx, str rax, num rcx
inc ebx
jmp 1b
2: RET
END

FN sky_page, rbp, r12
movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
movzx ebp, word ptr [r14 + rbx * 2 + PLACE_values]
mov r12d, [r14 + rbx * 4 + PLACE_stamps]
cmp eax, WALLPAPER
je 1f
cmp eax, HEATWAVE
je 2f
cmp eax, STUFF
je 3f
cmp eax, EPOCH
je 5f
mov edi, ebx
call sky_note
jc 7f
mov rbp, rax
movzx r12d, word ptr [rbp + SKYNOTE_count]
SHOW dlg_sky_about
test r12d, r12d
jz 8f
AT rsi, dlg_sky_row
call sky_rows
movzx eax, word ptr [rbp + SKYNOTE_minutes]
SHOW dlg_sky_loop, num rax
SHOW dlg_sky_drop
SHOW dlg_sky_end
RET
7: SHOW dlg_sky_about
SHOW dlg_sky_loop, num 10
SHOW dlg_sky_end
RET
8: movzx eax, word ptr [rbp + SKYNOTE_minutes]
SHOW dlg_sky_loop, num rax
SHOW dlg_sky_end
RET
1: mov ecx, ebp
ITEM_NAME rbp
SHOW dlg_sky_wall, str rbp, num rcx
RET
2: test ebp, ebp
mov eax, FLAMES
cmovz r12d, eax
mov eax, r12d
movzx ecx, ah
mov edx, eax
shr edx, 16
movzx edx, dl
shr eax, 24
SHOW dlg_sky_heat, num rcx, num rdx, num rax
RET
3: test ebp, ebp
mov eax, GRAVITY
cmovz r12d, eax
movsx eax, r12w
xor r12d, eax
shr r12d, 16
mov ecx, r12d
and ecx, 1
shr r12d, 1
and r12d, 1
mov edx, ebp
ITEM_NAME rbp
SHOW dlg_sky_stuff, str rbp, num rax, num rcx, num r12, num rdx
RET
5: mov eax, ebp
and eax, 1
mov ecx, ebp
shr ecx, 1
and ecx, 1
mov edx, ebp
shr edx, 2
and edx, 1
shr ebp, 3
SHOW dlg_sky_epoch, num rax, num rcx, num rdx, num rbp
RET
END

FN on_sky, rbx, rbp, r12, r13
mov ebx, edi
call tile_mine
jc 9f
movzx r12d, word ptr [r14 + rbx * 8 + PLACE_tiles]
cmp r12d, HEATWAVE
je 2f
cmp r12d, EPOCH
je 3f
cmp r12d, INFINITY
je 5f
KEYNUM item
jnc 1f
cmp r12d, STUFF
jne 9f
movzx eax, word ptr [r14 + rbx * 2 + PLACE_values]
1: mov ebp, eax
test eax, eax
jz 9f
cmp eax, [rip + item_count]
jae 9f
ITEM_AT rax
cmp r12d, STUFF
je 4f
cmp r12d, WALLPAPER
jne 9f
cmp byte ptr [rax + ITEM_kind], IS_BACK
jne 11f
4: mov esi, ebp
call bag_count
jnc 12f
cmp [r14 + rbx * 2 + PLACE_values], bp
jne 9f
12: movzx ecx, word ptr [r14 + rbx * 2 + PLACE_values]
mov [r14 + rbx * 2 + PLACE_values], bp
cmp r12d, STUFF
jne 8f
test ecx, ecx
jnz 18f
mov dword ptr [r14 + rbx * 4 + PLACE_stamps], GRAVITY
18: CLAMP gravity, -GRAVITY_MOST, GRAVITY_MOST
jc 8f
mov ebp, eax
xor r13d, r13d
CHECK spin, 1 << 16
CHECK invert, 2 << 16
xor ebp, r13d
mov [r14 + rbx * 4 + PLACE_stamps], ebp
jmp 8f
2: CLAMP red, 0, 255
mov ebp, eax
CLAMP green, 0, 255
shl eax, 8
or ebp, eax
CLAMP blue, 0, 255
shl eax, 16
or ebp, eax
shl ebp, 8
jz 14f
or ebp, 255
mov [r14 + rbx * 4 + PLACE_stamps], ebp
mov word ptr [r14 + rbx * 2 + PLACE_values], 1
jmp 8f
3: xor r13d, r13d
CHECK ice, 1
CHECK fire, 2
CHECK isles, 4
CLAMP minutes, 1, MINUTES_MOST
lea eax, [rax * 8 + r13]
mov [r14 + rbx * 2 + PLACE_values], ax
jmp 8f
5: mov edi, ebx
call sky_note
jnc 6f
mov edi, ebx
mov esi, NOTE_SKY
mov edx, SKYNOTE_SIZE - NOTE_SIZE
call note_add
jc 9f
mov dword ptr [rax], 10
sub rax, NOTE_SIZE
6: mov rbp, rax
CLAMP minutes, 1, MINUTES_MOST
jc 17f
mov [rbp + SKYNOTE_minutes], ax
17:
KEY button
jc 7f
cmp byte ptr [rax], 'r'
je 15f
cmp byte ptr [rax], 'l'
jne 7f
lea rsi, [rax + 1]
call number_read
jc 9f
movzx ecx, word ptr [rbp + SKYNOTE_count]
cmp eax, ecx
jae 9f
dec word ptr [rbp + SKYNOTE_count]
lea rdi, [rbp + rax * 2 + SKYNOTE_items]
lea rsi, [rdi + 2]
sub ecx, eax
dec ecx
rep movsw
jmp 8f
7: KEYNUM item
jc 8f
mov r13d, eax
mov edi, eax
AT rdx, loops
mov ecx, loops_rows
call pair_find
jnc 11f
mov edi, r13d
call sky_find
jc 11f
mov esi, r13d
call bag_count
jc 9f
movzx ecx, word ptr [rbp + SKYNOTE_count]
cmp ecx, LOOP_MOST
jae 13f
mov [rbp + rcx * 2 + SKYNOTE_items], r13w
inc word ptr [rbp + SKYNOTE_count]
8: cmp [r14 + PLACE_head + WORLDHEAD_weather_tile], bx
jne 10f
mov edi, ebx
call sky_turn
jc 10f
mov edi, eax
call sky_set
10: mov edi, ebx
call tile_saved
call sky_renew
call keep_now
cmp r12d, WALLPAPER
je 9f
KEYNUM item
jnc 16f
KEY button
jc 9f
cmp byte ptr [rax], 'l'
jne 9f
16: mov edi, ebx
GO tile_wrench
14: BUBBLE sky_black
RET
15: TOUCH r14
call tile_page
SHOW dlg_sky_which
AT rsi, dlg_sky_cut
movzx r12d, word ptr [rbp + SKYNOTE_count]
call sky_rows
SHOW dlg_sky_which_end
GO page_send
11: BUBBLE sky_wrong
9: RET
13: BUBBLE sky_many, num LOOP_MOST
RET
END

FN sky_renew
cmp [r14 + PLACE_head + WORLDHEAD_weather_tile], bx
jne 1f
SAY world, sky_changed, big rbx
1: RET
END

FN sky_extra
movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
movzx ecx, word ptr [r14 + rbx * 2 + PLACE_values]
cmp eax, HEATWAVE
je 1f
cmp eax, WALLPAPER
mov eax, 0
cmove eax, ecx
stosd
RET
1: mov eax, FLAMES
test ecx, ecx
cmovnz eax, [r14 + rbx * 4 + PLACE_stamps]
stosd
RET
END

FN stuff_extra
cmp word ptr [r14 + rbx * 8 + PLACE_tiles], STUFF
jne 1f
movzx eax, word ptr [r14 + rbx * 2 + PLACE_values]
test eax, eax
jz 1f
mov [rdi], eax
mov ecx, [r14 + rbx * 4 + PLACE_stamps]
movsx eax, cx
mov [rdi + 4], eax
xor ecx, eax
shr ecx, 16
mov [rdi + 8], cl
1: add rdi, 9
RET
END

FN loop_extra
test rbp, rbp
jz 2f
movzx eax, word ptr [rbp + SKYNOTE_minutes]
stosd
movzx ecx, word ptr [rbp + SKYNOTE_count]
mov eax, ecx
stosd
lea rsi, [rbp + SKYNOTE_items]
1: dec ecx
js 3f
lodsw
stosd
jmp 1b
2: add rdi, 8
3: RET
END
