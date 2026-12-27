#include "core.inc"
#include "tables/table.inc"

.equ ROCK, 10
.equ HEARTSTONE, 392
.equ BRUSH, 3494
.equ TAPE_SECONDS, 600
.equ POTION_XP, 10000
.equ CRACKER, 5402
.equ CROWNS, 5406
.equ TURNOVER, 4768

.macro USE item, handler
.long \item
LINK \handler
.endm

.macro USES handler, ids:vararg
.irp id, \ids
USE \id, \handler
.endr
.endm

.macro USED name, ids:vararg
.irp id, \ids
USE \id, fx_\name
.endr
.endm

.macro PAINT item, flags, color
.short \item, \flags
.long \color
.endm

CONST
.balign 4
uses:
#include "tables/uses.inc"
uses_end:
used:
#include "tables/used.inc"
used_end:
paints:
#include "tables/paints.inc"
.balign 2
candy_needs: .short 5216, 5218, 5220, 5214, 5232, 5222, 5238, 5240, 5244, 5246, 5236, 5224, 0
firework_colors: .byte 0xb3, 0xbe, 0x7c

FN link_find
mov rax, rsi
1: cmp [rax], edi
je 2f
add rax, 8
cmp rax, rdx
jb 1b
stc
2: RET
END

FN use_find
AT rsi, uses
AT rdx, uses_end
GO link_find
END

FN tile_use
mov esi, r12d
call bag_count
push rax
push rax
call item_use
mov esi, r12d
call bag_count
pop rcx
pop rcx
cmp eax, ecx
jae 1f
cmp [r15 + PLAYER_world], r14
jne 1f
AT rsi, used
AT rdx, used_end
mov edi, r12d
call link_find
jc 1f
lea rsi, [rax + 4]
FOLLOW rsi
mov rsi, rax
mov edi, ebx
GO fx_at
1: RET
END

FN item_use
cmp dword ptr [r14 + LIVE_rule], 8
jne 6f
BUBBLE dg_no_items
RET
6: call dry_check
jc 4f
test dword ptr [r14 + LIVE_jams], JAM_PINE
jz 5f
BUBBLE pine_off
RET
5: mov edi, r12d
call use_find
jnc 2f
mov edi, r12d
call goods_use
jnc 4f
mov edi, r12d
call blast_named
jc 3f
GO blast_open
3: GO system_later
2: lea rcx, [rax + 4]
FOLLOW rcx
call rax
jc 4f
mov edi, r12d
or esi, -1
call bag_change
mov edi, r12d
call hear_item
mov edi, ebx
call tile_send
call fest_used
mov edi, TURNOVER
call buff_has
mov edi, 1
jc 5f
mov edi, 3
5: GO xp_give
4: RET
END

FN blast_named
mov eax, edi
ITEM_NAME rax
1: inc rax
cmp byte ptr [rax], 0
jne 1b
cmp dword ptr [rax - 5], 'B' | 'l' << 8 | 'a' << 16 | 's' << 24
jne 2f
cmp byte ptr [rax - 6], ' '
je 3f
2: stc
3: RET
END

FN tile_mine
mov edi, ebx
xor esi, esi
GO tile_check
END

FN spark
mov esi, ebx
xor edx, edx
call particle
TOUCH r14
clc
RET
END

FN use_water
call tile_mine
jnc 2f
FX water
stc
RET
2: xor word ptr [rbp + TILE_flags], TILE_WET
TOUCH r14
test word ptr [rbp + TILE_flags], TILE_FIRE
jz 1f
xor word ptr [rbp + TILE_flags], TILE_WET | TILE_FIRE
mov edi, 0x95
GO spark
1: RET
END

FN use_glue
call tile_mine
jc 1f
xor word ptr [rbp + TILE_flags], TILE_GLUED
TOUCH r14
test word ptr [rbp + TILE_flags], TILE_GLUED
jnz 1f
mov edi, ebx
call tile_send
stc
1: RET
END

FN use_lighter
call tile_mine
jc 1f
call fire_set
jc 1f
HERALD tile_fire_started, str [r15+PLAYER_name]
clc
1: RET
END

FN use_love
cmp word ptr [rbp], ROCK
jne 2f
call tile_mine
jc 1f
mov word ptr [rbp], HEARTSTONE
and dword ptr [r14 + rbx * 4 + LIVE_hits], 0
mov edi, 0x2c
GO spark
2: stc
1: RET
END

FN use_food
mov rcx, r12
ITEM_NAME rcx
LINE tile_ate_item, str [r15+PLAYER_name], str rcx
mov ecx, [r15 + PLAYER_netid]
SAY seen, bubble, big rcx, str rax, big 0
clc
RET
END

FN use_potion
BUBBLE tile_experience_potion, big POTION_XP
mov edi, POTION_XP
call xp_give
clc
RET
END

FN use_fireworks, rbp
xor ebp, ebp
1: mov edi, 1940
call dice
lea r8d, [rax + 260]
push r8
mov edi, 3
call dice
lea edi, [rax + 0x25]
pop r8
AT rcx, firework_colors
movzx edx, byte ptr [rcx + rbp]
imul ecx, ebp, 200
mov esi, ebx
call particle_late
inc ebp
cmp ebp, 3
jb 1b
clc
RET
END

FN use_paint
cmp dword ptr [rbp], 0
je 2f
call hand_item
cmp eax, BRUSH
jne 2f
call tile_mine
jc 1f
AT rcx, paints - 8
3: add rcx, 8
cmp [rcx], r12w
jne 3b
movzx eax, word ptr [rcx + 2]
mov edx, [rcx + 4]
or [rbp + TILE_flags], ax
test eax, eax
jnz 4f
test word ptr [rbp + TILE_flags], TILE_PAINT
jz 2f
and word ptr [rbp + TILE_flags], ~TILE_PAINT & 0xffff
4: mov edi, 0xa8
mov esi, ebx
call particle
TOUCH r14
clc
RET
2: stc
1: RET
END

FN use_megaphone
call megaphone_open
stc
RET
END

FN trust_refuse
BUBBLE tile_owned_by_other
stc
RET
END

FN other_at, rbx, rbp, r12
mov ebx, edi
mov rbp, r15
xor r12d, r12d
EACH qword ptr [r14 + LIVE_present]
cmp r15, rbp
je 1f
mov rdi, rbp
call seen_by
jc 1f
call stand_tile
cmp eax, ebx
cmove r12, r15
1: ENDEACH
mov rax, r12
cmp r12, 1
RET
END

FN use_gift
mov edi, ebx
call other_at
jc 1f
push r15
mov r15, rax
mov edi, r12d
mov esi, 1
call bag_give
pop r15
clc
RET
1: mov edi, r12d
call box_open
stc
RET
END

FN use_cracker, r13
mov edi, ebx
call other_at
jc 1f
mov r13, rax
mov edi, r12d
call box_open
jc 2f
test eax, eax
jz 2f
mov edi, 2
call dice
lea edi, [rax * 2 + CROWNS]
cmp r12d, CRACKER
je 3f
add edi, 4
3: push r15
mov r15, r13
mov esi, 1
call bag_give
pop r15
mov edi, r12d
call hear_item
stc
RET
1: BUBBLE use_on_other
2: stc
RET
END

FN use_candy
AT rsi, candy_needs
1: lodsw
test eax, eax
jz 2f
push rsi
movzx esi, ax
call bag_count
pop rsi
jnc 1b
BUBBLE goods_short
stc
RET
2: mov edi, r12d
call swap_open
stc
RET
END

FN use_tape, r12, r13
call world_trust
jc 3f
mov edi, ebx
xor esi, esi
call tile_can
jc 3f
xor r13d, r13d
mov rax, [r15 + PLAYER_account]
mov r12b, [rax + ACCOUNT_role]
EACH qword ptr [r14 + LIVE_present]
call stand_tile
cmp eax, ebx
jne 1f
mov rcx, [r15 + PLAYER_account]
cmp [rcx + ACCOUNT_role], r12b
ja 1f
test dword ptr [r15 + PLAYER_status], STATUS_TAPED
jnz 1f
or dword ptr [r15 + PLAYER_status], STATUS_TAPED
inc r13d
mov rax, [rip + now_s]
add rax, TAPE_SECONDS
mov [rcx + ACCOUNT_profile + PROFILE_muted_until], rax
TOUCH rcx
call look_send
1: ENDEACH
cmp r13d, 1
jae 2f
BUBBLE tile_tape_nobody
stc
2: RET
3: GO trust_refuse
END

FN use_mover, r12, r13
mov eax, [r14 + PLACE_wide]
lea rcx, [rbx + rax]
cmp ecx, [r14 + PLACE_count]
jae 8f
mov cx, [rbp]
or cx, [rbp + rax * 8]
jnz 8f
call world_trust
jc 7f
call tile_mine
jc 9f
mov edi, [r14 + PLACE_wide]
add edi, ebx
xor esi, esi
call tile_check
jc 9f
call main_door
mov r12d, eax
lea r13, [r14 + rax * 8 + PLACE_tiles]
xor ecx, ecx
mov ax, [r13]
mov [r13], cx
mov [rbp], ax
mov eax, [r14 + PLACE_wide]
lea edx, [r12 + rax]
cmp edx, [r14 + PLACE_count]
jae 1f
cmp word ptr [r13 + rax * 8], BEDROCK
jne 1f
mov [r13 + rax * 8], cx
1: mov word ptr [rbp + rax * 8], BEDROCK
TOUCH r14
mov edi, r12d
mov esi, ebx
call notes_move
EACH qword ptr [r14 + LIVE_present]
mov rdi, r14
call world_enter
ENDEACH
clc
RET
7: GO trust_refuse
8: stc
9: RET
END
