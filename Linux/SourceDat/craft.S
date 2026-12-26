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

FN craft_page
mov dword ptr [rip + craft_state], 1
GO craft_show
END

FN craft_show, rbx, rbp, r12, r13
mov r12d, [rip + craft_state]
bsr ebp, r12d
shr ebp, 2
xor r13d, r13d
1: cmp r13d, ebp
jae 2f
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
SHOW dlg_craft_step, num r13, str rcx
jmp 1b
2: mov r13d, 1
3: mov edi, r13d
mov esi, ebp
call craft_part
jc 5f
test eax, eax
jz 4f
mov esi, eax
push rcx
push rcx
call bag_count
pop rcx
pop rcx
jc 5f
4: SHOW dlg_button, num r13, str rcx
5: inc r13d
cmp r13d, 16
jb 3b
SHOW dlg_craft_end, num r12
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
call craft_kind
jc 9f
mov r13d, ecx
KEY button
jc 9f
mov rsi, rax
call number_read
jc 9f
lea ecx, [rax - 1]
cmp ecx, 15
jae 9f
mov ebp, eax
KEYNUM steps
jc 9f
mov r12d, eax
bsr ecx, eax
jz 9f
test ecx, 3
jnz 9f
shr ecx, 2
cmp ecx, r13d
jae 9f
shl r12d, 4
or r12d, ebp
inc ecx
mov ebp, ecx
and dword ptr [rip + rows_used], 0
1: dec ebp
js 2f
bsr esi, r12d
shr esi, 2
sub esi, ebp
dec esi
lea ecx, [rbp * 4]
mov edi, r12d
shr edi, cl
and edi, 15
call craft_part
jc 8f
test eax, eax
jz 1b
mov edi, eax
or esi, -1
call row_put
jmp 1b
2: lea ecx, [r13 * 4]
mov eax, r12d
shr eax, cl
jnz 3f
and dword ptr [rip + rows_used], 0
mov [rip + craft_state], r12d
call tile_page
call craft_show
GO page_send
3: mov edi, r12d
call craft_result
jnc 4f
cmp r13d, DNA_STEPS
je 7f
mov edi, MESS
mov esi, 1
4: call row_put
call rows_trade
jc 9f
mov edi, 1
call xp_give
cmp r13d, SEW_STEPS
jne 9f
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
7: BUBBLE strands_wrong
8: and dword ptr [rip + rows_used], 0
RET
END

ZERO
.balign 4
craft_state: .zero 4
