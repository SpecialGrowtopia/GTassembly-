#include "core.inc"
#include "button.inc"

.equ IS_SEWER, 0x49
.equ IS_SPLICER, 0x5C
.equ SEW_STEPS, 5
.equ DNA_STEPS, 3
.equ MESS, 3358
.equ LEARN_IN, 10
.equ STITCHES, 7
.equ DINOS, 3952
.equ FLOWER, 4110

CONST
.balign 4
#include "tables/crafts.inc"
bolts: .short 3336, 3338, 3340, 3342, 3344, 3346, 3348, 3350, 3352, 4804, 3892, 0
strands: .short 4082, 4084, 4086, 4088, 4090, 4092, 4120, 4122, 0
stitches: .asciz "Straight Stitch"
.asciz "Zigzag Stitch"
.asciz "Overcasting Stitch"
.asciz "Locking Stitch"
.asciz "Triple Stretch Stitch"
.asciz "Saddle Stitch"
.asciz "Blind Stitch"

FN craft_kind
movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
ITEM_AT rax
movzx eax, byte ptr [rax + ITEM_kind]
mov ecx, SEW_STEPS
cmp eax, IS_SEWER
je 1f
mov ecx, DNA_STEPS
cmp eax, IS_SPLICER
je 1f
stc
1: RET
END

FN craft_part
call craft_kind
AT r8, strands
cmp ecx, DNA_STEPS
je 1f
AT r8, bolts
test esi, 1
jnz 4f
1: lea eax, [rdi - 1]
cmp eax, 15
jae 3f
2: movzx ecx, word ptr [r8]
add r8, 2
cmp ecx, 1
jb 3f
sub eax, 1
jnb 2b
mov eax, ecx
ITEM_NAME rcx
clc
RET
3: stc
RET
4: mov rax, [r15 + PLAYER_account]
mov eax, [rax + STAT_stitches]
or eax, 1
lea ecx, [rdi - 1]
cmp ecx, STITCHES
cmc
jc 6f
bt eax, ecx
cmc
jc 6f
call stitch_name
xor eax, eax
6: RET
END

FN stitch_name
AT rax, stitches
1: sub ecx, 1
jb 3f
2: inc rax
cmp byte ptr [rax - 1], 0
jne 2b
jmp 1b
3: mov rcx, rax
RET
END

FN use_lamb, rbx, rbp
1: mov edi, (crafts_end - crafts) / 8
call dice
AT rbx, crafts
lea rbx, [rbx + rax * 8]
cmp dword ptr [rbx], 1 << SEW_STEPS * 4
jb 1b
mov edi, SEW_STEPS
call dice
mov ebp, eax
mov ecx, SEW_STEPS - 1
sub ecx, eax
shl ecx, 2
mov edx, [rbx]
shr edx, cl
and edx, 15
lea ecx, [rdx - 1]
test ebp, 1
jnz 2f
AT rax, bolts
movzx ecx, word ptr [rax + rcx * 2]
ITEM_NAME rcx
jmp 3f
2: call stitch_name
3: movzx edx, word ptr [rbx + 4]
ITEM_NAME rdx
inc ebp
TELL lamb_hint, str rdx, num rbp, str rcx
clc
RET
END

FN craft_find
call craft_kind
AT rdx, strands
cmp ecx, DNA_STEPS
je 1f
AT rdx, bolts
1: xor eax, eax
2: cmp word ptr [rdx + rax * 2], 0
je 3f
inc eax
cmp [rdx + rax * 2 - 2], di
jne 2b
clc
RET
3: stc
RET
END

FN craft_steps
movzx eax, word ptr [r14 + rbx * 2 + PLACE_values]
cmp eax, 1
adc eax, 0
RET
END

FN craft_show, rbp, r12, r13
call craft_steps
mov r12d, eax
bsr ebp, eax
shr ebp, 2
xor r13d, r13d
1: cmp r13d, ebp
jae 3f
mov ecx, ebp
sub ecx, r13d
dec ecx
shl ecx, 2
mov edi, r12d
shr edi, cl
and edi, 15
mov esi, r13d
call craft_part
inc r13d
test eax, eax
jz 2f
SHOW dlg_craft_part, num rax, str rcx
jmp 1b
2: SHOW dlg_craft_stitch, str rcx
jmp 1b
3: RET
END

FN craft_page, rbp
call craft_kind
AT rsi, dlg_craft_dna
cmp ecx, DNA_STEPS
je 1f
AT rsi, dlg_craft_silk
1: SHOW
call craft_show
xor ebp, ebp
2: inc ebp
cmp ebp, 16
jae 4f
mov edi, ebp
xor esi, esi
call craft_part
jc 4f
push rcx
push rax
mov esi, eax
call bag_count
pop rdx
pop rcx
jc 2b
SHOW dlg_craft_pick, num rbp, str rcx, num rax
jmp 2b
4: cmp word ptr [r14 + rbx * 2 + PLACE_values], 0
je 5f
SHOW dlg_craft_undo
5: SHOW dlg_craft_end, num 0
RET
END

FN craft_ask, rbx, rbp, r12, r13
mov ebx, edi
mov r12d, esi
call tile_page
call craft_show
call craft_kind
mov ebp, ecx
call craft_steps
mov r13d, eax
mov rcx, r12
ITEM_NAME rcx
AT rsi, dlg_craft_insert
cmp ebp, DNA_STEPS
je 3f
AT rsi, dlg_craft_first
cmp r13d, 1
je 3f
SHOW dlg_craft_sew, str rcx
xor ebp, ebp
1: inc ebp
mov edi, ebp
mov esi, 1
call craft_part
jc 2f
SHOW dlg_button, num rbp, str rcx
2: cmp ebp, STITCHES
jb 1b
jmp 4f
3: SHOW , str rcx
4: SHOW dlg_craft_end, num r12
GO page_send
END

FN feed_craft
mov edi, r12d
call craft_find
jc 8f
call tile_mine
cmc
jnc 9f
mov edi, ebx
mov esi, r12d
call craft_ask
clc
9: RET
8: AT rsi, craft_silk_only
cmp ecx, DNA_STEPS
jne 7f
AT rsi, craft_dna_only
7: GO feed_refuse
END

FN craft_undo, rbx, rbp
mov ebx, edi
call craft_steps
mov ebp, eax
1: cmp ebp, 1
jbe 3f
mov edi, ebp
and edi, 15
bsr ecx, ebp
shr ecx, 2
lea esi, [rcx - 1]
call craft_part
jc 2f
test eax, eax
jz 2f
mov edi, eax
mov esi, 1
call row_put
2: shr ebp, 4
jmp 1b
3: cmp dword ptr [rip + rows_used], 0
je 9f
call rows_trade
jc 9f
mov edi, 1
call craft_keep
9: RET
END

FN craft_keep
xor eax, eax
cmp edi, 1
cmove edi, eax
mov [r14 + rbx * 2 + PLACE_values], di
TOUCH r14
mov edi, ebx
GO tile_send
END

FN craft_extra
movzx edx, word ptr [r14 + rbx * 2 + PLACE_values]
AT r8, bolts - 2
xor eax, eax
test edx, edx
jz 2f
mov ecx, edx
and ecx, 15
movzx ecx, word ptr [r8 + rcx * 2]
inc eax
cmp edx, 0x1000
jb 1f
mov eax, 3
stosd
mov eax, edx
shr eax, 8
and eax, 15
movzx eax, word ptr [r8 + rax * 2]
stosd
mov eax, edx
shr eax, 4
and eax, 15
dec eax
1: stosd
mov eax, ecx
2: stosd
RET
END

FN craft_busy
movzx eax, byte ptr [r13 + ITEM_kind]
cmp eax, IS_SEWER
je 1f
cmp eax, IS_SPLICER
jne 2f
1: cmp word ptr [r14 + rbx * 2 + PLACE_values], 0
je 2f
BUBBLE craft_holds
stc
RET
2: clc
RET
END

FN craft_result
AT rdx, crafts
1: cmp [rdx], edi
je 2f
add rdx, 8
AT rax, crafts_end
cmp rdx, rax
jb 1b
mov eax, edi
sub eax, 0x1111
test eax, 0xFFFFFCCC
jnz 3f
mov ecx, eax
shr ecx, 8
mov edx, eax
shr edx, 2
and edx, 12
or ecx, edx
and eax, 3
shl eax, 4
lea edi, [rcx + rax]
lea edi, [rdi * 2 + DINOS]
mov esi, 1
RET
3: lea edx, [rdi - 0x1000 + 0x111]
mov edi, FLOWER
mov esi, 1
test edx, 0xFFFFF888
jz 4f
stc
4: RET
2: movzx edi, word ptr [rdx + 4]
movzx esi, word ptr [rdx + 6]
RET
END

FN on_craft, rbx, rbp, r12, r13
mov ebx, edi
KEYNUM item
jc 9f
mov r12d, eax
KEYNUM button
jc 9f
mov ebp, eax
call tile_mine
jc 9f
test r12d, r12d
jnz 2f
test ebp, ebp
jnz 1f
mov edi, ebx
GO craft_undo
1: mov edi, ebp
xor esi, esi
call craft_part
jc 9f
mov r12d, eax
mov esi, eax
call bag_count
jc 9f
mov edi, ebx
mov esi, r12d
GO craft_ask
2: mov edi, r12d
call craft_find
jc 9f
mov r8d, eax
mov r13d, ecx
call craft_steps
cmp r13d, DNA_STEPS
je 3f
cmp eax, 1
je 3f
shl eax, 4
or eax, ebp
push rax
push r8
mov edi, ebp
mov esi, 1
call craft_part
pop r8
pop rax
jc 9f
3: shl eax, 4
or eax, r8d
mov ebp, eax
bsr ecx, eax
shr ecx, 2
mov edi, r12d
or esi, -1
cmp ecx, r13d
jae 4f
call bag_change
jc 9f
mov edi, ebp
call craft_keep
BUBBLE craft_added
cmp r13d, SEW_STEPS
jne 5f
HEAR seen, ratatat
RET
5: HEAR seen, blip_lock
RET
4: call row_put
mov edi, ebp
call craft_result
jnc 6f
cmp r13d, DNA_STEPS
je 7f
mov edi, MESS
mov esi, 1
6: call row_put
call rows_trade
jc 9f
mov edi, 1
call craft_keep
mov edi, 1
call xp_give
cmp r13d, SEW_STEPS
jne 8f
FX sewn
mov edi, LEARN_IN
call dice
test eax, eax
jnz 9f
mov rdx, [r15 + PLAYER_account]
mov eax, [rdx + STAT_stitches]
or eax, 1
lea ecx, [rax + 1]
bt eax, STITCHES - 1
jc 9f
or eax, ecx
mov [rdx + STAT_stitches], eax
TOUCH rdx
bsf edi, ecx
inc edi
mov esi, 1
call craft_part
jc 9f
NOTICE stitch_learned, str rcx
9: RET
8: FX spliced
RET
7: and dword ptr [rip + rows_used], 0
BUBBLE strands_wrong
RET
END
