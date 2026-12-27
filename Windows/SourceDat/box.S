#include "core.inc"
#include "button.inc"
#include "tables/table.inc"

.equ BOX_BOUND, 0x100
.equ BOX_ONE, 0x200
.equ DISPLAY_BOX, 1422
.equ GIFT_BOX, 1452
.equ IS_SAFE, 0x82
.equ SECRET, 18
.equ ASK_MOST, 60

CONST
#include "tables/boxes.inc"
.balign 4
.globl holders
holders: .long 0, 3 << 29 | 1 << 15 | 1 << 17 | 1 << 23, 1 << 19, 1 << 1 | 1 << 15, 1 << 2, 0, 0, 0

ROOM box_rows, 32
ROOM digests, 64
ROOM digest_text, 64

FN tile_full
movzx eax, byte ptr [r13 + ITEM_kind]
bt dword ptr [rip + holders], eax
jc 1f
cmp eax, 0x55
je 1f
cmp eax, 0x71
je 1f
test word ptr [r13 + ITEM_mods], JAM_BID | JAM_AUTO
jz 4f
1: mov edi, ebx
call note_seek
2: cmp rax, rdx
jae 4f
cmp [rax + NOTE_tile], bx
jne 4f
movzx ecx, byte ptr [rax + NOTE_kind]
xor r8d, r8d
cmp ecx, NOTE_GOODS
je 5f
cmp ecx, NOTE_BID
je 5f
cmp ecx, NOTE_LETTER
cmove r8w, [rax + LETTERNOTE_item]
je 6f
cmp ecx, NOTE_VEND
je 3f
cmp ecx, NOTE_RACE
je 7f
cmp ecx, NOTE_BOT
je 8f
cmp ecx, NOTE_DRESS
je 9f
cmp ecx, NOTE_MAGNET
cmove r8d, [rax + MAGNETNOTE_item]
je 10f
jmp 6f
7: mov r8w, [rax + RACENOTE_stock]
jmp 6f
8: mov r8b, [rax + BOTNOTE_count]
jmp 6f
9: mov r8, [rax + DRESSNOTE_worn]
or r8, [rax + DRESSNOTE_worn + 8]
or r8w, [rax + DRESSNOTE_worn + 16]
jmp 6f
10: shr r8d, 16
jmp 6f
3: mov r8, [rax + VENDNOTE_stock]
6: test r8, r8
jnz 5f
movzx ecx, word ptr [rax + NOTE_size]
add rax, rcx
jmp 2b
4: clc
RET
5: stc
RET
END

FN box_rule
movzx edi, word ptr [r14 + rbx * 8 + PLACE_tiles]
AT rdx, boxes
mov ecx, boxes_rows
GO pair_find
END

FN box_seek
mov edi, ebx
call note_seek
xor ecx, ecx
1: cmp rax, rdx
jae 3f
cmp [rax + NOTE_tile], bx
jne 3f
cmp byte ptr [rax + NOTE_kind], NOTE_GOODS
jne 2f
cmp ecx, r8d
je 4f
inc ecx
2: movzx edi, word ptr [rax + NOTE_size]
add rax, rdi
jmp 1b
3: stc
4: RET
END

FN display_page, rbp
or ebp, -1
1: inc ebp
mov r8d, ebp
call box_seek
jc 2f
movzx ecx, word ptr [rax + GOODNOTE_item]
mov edx, ecx
ITEM_NAME rdx
SHOW dlg_display, str rdx, num rcx
jmp 1b
2: test ebp, ebp
jnz 4f
SHOW dlg_display_none
4: mov edi, ebx
xor esi, esi
call tile_can
jc 3f
GO box_page
3: SHOW dlg_box_end
RET
END

FN box_page, rbp, r12, r13
call box_rule
jc 9f
movzx r12d, al
or r8d, -1
call box_seek
mov r13d, ecx
SHOW dlg_box_used, num r13, num r12
cmp r13d, r12d
jae 1f
SHOW dlg_box_put
1: xor ebp, ebp
2: mov r8d, ebp
call box_seek
jc 3f
movzx ecx, word ptr [rax + GOODNOTE_item]
movzx edx, word ptr [rax + GOODNOTE_count]
SHOW dlg_box_row, num rbp, num rcx, num rdx
inc ebp
jmp 2b
3: test ebp, ebp
jz 5f
SHOW dlg_box_rows
5: call box_step
jc 4f
SHOW dlg_box_step
4: movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
ITEM_AT rax
cmp byte ptr [rax + ITEM_kind], IS_SAFE
jne 9f
SHOW dlg_box_lock
9: SHOW dlg_box_end
RET
END

FN shelf_extra
lea r8, [rdi + 16]
mov rdx, [r14 + PLACE_notes + BUF_data]
add rdx, [r14 + PLACE_notes + BUF_used]
test rbp, rbp
jz 3f
1: cmp rbp, rdx
jae 3f
cmp [rbp + NOTE_tile], bx
jne 3f
cmp byte ptr [rbp + NOTE_kind], NOTE_GOODS
jne 2f
movzx eax, word ptr [rbp + GOODNOTE_item]
stosd
cmp rdi, r8
jae 3f
2: movzx eax, word ptr [rbp + NOTE_size]
add rbp, rax
jmp 1b
3: mov rdi, r8
RET
END

FN box_step
movzx edi, word ptr [r14 + rbx * 8 + PLACE_tiles]
AT rdx, box_steps
mov ecx, box_steps_rows
GO pair_find
END

FN box_takes, rbx, rbp
mov ebp, eax
mov ebx, edi
call item_keep
jc 2f
mov edi, ebx
call item_tradable
sbb eax, eax
neg eax
shr ebp, 8
and ebp, 1
cmp eax, ebp
jne 2f
RET
2: BUBBLE box_refused
stc
RET
END

FN on_box, rbx, rbp, r12, r13
mov ebx, edi
xor esi, esi
call tile_can
jc 9f
call box_rule
jc 9f
test eax, BOX_BOUND
jz 7f
call my_id
cmp eax, [r14 + PLACE_owner]
jne 8f
7: movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
ITEM_AT rax
cmp byte ptr [rax + ITEM_kind], IS_SAFE
jne 1f
lea eax, [rbx + 1]
cmp eax, [r15 + PLAYER_opened]
jne 9f
1: KEYNUM put
jc 2f
cmp eax, [rip + item_count]
jae 9f
mov r12d, eax
or ebp, -1
mov esi, eax
call bag_count
jc 9f
mov r13d, eax
jmp box_ask
2: KEY button
jc 5f
mov cl, [rax]
cmp cl, 's'
je box_grow
cmp cl, 'l'
je box_forget
lea rdi, [rax]
3: mov cl, [rdi]
inc rdi
test cl, cl
jz 5f
cmp cl, '_'
jne 3b
mov byte ptr [rdi - 1], 0
push rdi
mov rsi, rax
call number_read
pop rsi
jc 9f
mov ebp, eax
call number_read
jc 9f
mov r12d, eax
mov r8d, ebp
call box_seek
jc 9f
cmp [rax + GOODNOTE_item], r12w
jne 9f
movzx r13d, word ptr [rax + GOODNOTE_count]
box_ask:
call tile_page
mov eax, r12d
ITEM_NAME rax
SHOW dlg_box_many, str rax, num r12, num r13, num rbp
GO page_send
8: BUBBLE box_refused
9: RET
5: KEYNUM item
jc 9b
mov r12d, eax
cmp eax, [rip + item_count]
jae 9b
KEYNUM count
jc 9b
mov r13d, eax
lea ecx, [rax - 1]
cmp ecx, STACK_MAX
jae 9b
KEYNUM slot
jc 9b
test eax, eax
js box_put
mov r8d, eax
call box_seek
jc 9b
mov rbp, rax
cmp [rbp + GOODNOTE_item], r12w
jne 9b
movzx eax, word ptr [rbp + GOODNOTE_count]
cmp r13d, eax
cmova r13d, eax
mov edi, r12d
mov esi, r13d
call bag_change
jnc 6f
BUBBLE vend_no_room
RET
6: sub [rbp + GOODNOTE_count], r13w
jnz box_done
mov rdi, rbp
call note_cut
box_done:
TOUCH r14
mov edi, ebx
call tile_send
call keep_now
mov edi, ebx
GO tile_wrench
box_put:
call box_rule
push rax
mov edi, r12d
call box_takes
pop rax
jc 9b
mov ecx, 1
test eax, BOX_ONE
cmovnz r13d, ecx
push rax
mov ebp, STACK_MAX
sub ebp, r13d
xor r8d, r8d
1: call box_seek
jc 2f
inc r8d
cmp [rax + GOODNOTE_item], r12w
jne 1b
cmp [rax + GOODNOTE_count], bp
ja 1b
test dword ptr [rsp], BOX_ONE
jnz 1b
pop rcx
mov rbp, rax
jmp 3f
2: pop rax
movzx eax, al
cmp ecx, eax
jb 4f
BUBBLE box_full
RET
4: mov edi, ebx
mov esi, NOTE_GOODS
mov edx, GOODNOTE_SIZE - NOTE_SIZE
call note_add
jc 9b
mov [rax], r12d
lea rbp, [rax - NOTE_SIZE]
3: mov edi, r12d
mov esi, r13d
neg esi
call bag_change
jc 5f
add [rbp + GOODNOTE_count], r13w
jmp box_done
5: cmp word ptr [rbp + GOODNOTE_count], 0
jne 9b
mov rdi, rbp
GO note_cut
box_grow:
call box_step
jc 9b
mov r12d, eax
AT rsi, box_rows
movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
mov [rsi], eax
mov dword ptr [rsi + 4], -1
mov dword ptr [rsi + 8], DISPLAY_BOX
mov dword ptr [rsi + 12], -20
mov dword ptr [rsi + 16], GIFT_BOX
mov dword ptr [rsi + 20], -5
mov edx, 3
call bag_plan
jc 6f
call bag_take
AT rsi, box_rows
mov edx, 3
call changes_tell
mov [r14 + rbx * 8 + PLACE_tiles], r12w
jmp box_done
6: BUBBLE box_step_short
RET
box_forget:
mov edi, ebx
mov esi, NOTE_SAFE
call note_get
jc 9b
mov rdi, rax
call note_cut
jmp box_done
END

FN safe_page
mov edi, ebx
mov esi, NOTE_SAFE
call note_get
jc 1f
lea ecx, [rbx + 1]
cmp ecx, [r15 + PLAYER_opened]
je 2f
movzx ecx, word ptr [rax + NOTE_size]
sub ecx, SAFENOTE_SIZE
lea rsi, [rax + SAFENOTE_ask]
AT rdi, digest_text
rep movsb
mov [rdi], cl
SHOW dlg_safe, at digest_text
RET
1: SHOW dlg_safe_new
RET
2: GO box_page
END

FN digest_put
push rdi
push rcx
mov rsi, rax
AT rdi, digest_text
movdqu xmm0, [r14 + PLACE_name]
movdqu [rdi], xmm0
add rdi, 16
rep movsb
pop rsi
add esi, 16
pop rdx
AT rdi, digest_text
C SHA256
RET
END

FN safe_read
AT rdi, digests
KEYTEXT pass, SECRET
push rcx
AT rdi, digests
call digest_put
KEYTEXT answer, SECRET
push rcx
AT rdi, digests + 32
call digest_put
pop rcx
pop rax
RET
END

FN safe_same
movdqu xmm0, [rdi]
movdqu xmm1, [rsi]
pxor xmm0, xmm1
movdqu xmm1, [rdi + 16]
movdqu xmm2, [rsi + 16]
pxor xmm1, xmm2
por xmm0, xmm1
ptest xmm0, xmm0
RET
END

FN on_safe, rbx, rbp, r12
mov ebx, edi
xor esi, esi
call tile_can
jc 9f
mov edi, QUOTA_secret
call quota_check
jc 9f
call safe_read
mov r12d, eax
cmp r12d, ecx
cmova r12d, ecx
mov edi, ebx
mov esi, NOTE_SAFE
call note_get
jc 2f
mov rbp, rax
lea rsi, [rbp + SAFENOTE_pass]
AT rdi, digests
call safe_same
jz 1f
lea rsi, [rbp + SAFENOTE_answer]
AT rdi, digests + 32
call safe_same
jz 1f
BUBBLE safe_wrong
9: RET
2: cmp r12d, 2
jae 3f
BUBBLE safe_short
RET
3: KEYTEXT ask, ASK_MOST
mov rbp, rax
mov r12d, ecx
mov edi, ebx
mov esi, NOTE_SAFE
lea edx, [rcx + SAFENOTE_SIZE - NOTE_SIZE]
call note_put
jc 9b
mov rdi, rax
AT rsi, digests
mov ecx, 8
rep movsq
mov rsi, rbp
mov ecx, r12d
rep movsb
TOUCH r14
call keep_now
1: lea eax, [rbx + 1]
mov [r15 + PLAYER_opened], eax
mov edi, ebx
GO tile_wrench
END
