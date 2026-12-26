#include "core.inc"
#include "tables/table.inc"

.equ ROCK, 10
.equ HEARTSTONE, 392
.equ FUEL_BOX, 3090
.equ FUEL_BOX_LIT, 3128
.equ BRUSH, 3494
.equ TAPE_SECONDS, 600
.equ POTION_XP, 10000

.macro USE item, handler
.long \item
LINK \handler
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
paints:
#include "tables/paints.inc"
firework_colors: .byte 0xb3, 0xbe, 0x7c

FN tile_use
AT rcx, uses
1: cmp [rcx], r12d
je 2f
add rcx, 8
AT rax, uses_end
cmp rcx, rax
jb 1b
mov edi, r12d
call blast_named
jc 3f
GO blast_open
3: GO system_later
2: add rcx, 4
FOLLOW rcx
call rax
jc 4f
mov edi, r12d
or esi, -1
call bag_change
mov edi, ebx
call tile_send
mov edi, 1
GO xp_give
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
jc 1f
xor word ptr [rbp + TILE_flags], TILE_WET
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
clc
1: RET
END

FN use_lighter
cmp dword ptr [rbp], 0
je 2f
test word ptr [rbp + TILE_flags], TILE_WET | TILE_FIRE
jnz 2f
call tile_mine
jc 1f
or word ptr [rbp + TILE_flags], TILE_FIRE
cmp word ptr [rbp], FUEL_BOX
jne 3f
mov word ptr [rbp], FUEL_BOX_LIT
3: HERALD tile_fire_started, str [r15+PLAYER_name]
mov edi, 0x96
GO spark
2: stc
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
SAY world, bubble, big rcx, str rax, big 0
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
cmp ebx, WORLD_TILES - WORLD_WIDE
jae 8f
mov ax, [rbp]
or ax, [rbp + WORLD_WIDE * 8]
jnz 8f
call world_trust
jc 7f
call tile_mine
jc 9f
lea edi, [rbx + WORLD_WIDE]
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
cmp r12d, WORLD_TILES - WORLD_WIDE
jae 1f
cmp word ptr [r13 + WORLD_WIDE * 8], BEDROCK
jne 1f
mov [r13 + WORLD_WIDE * 8], cx
1: mov word ptr [rbp + WORLD_WIDE * 8], BEDROCK
TOUCH r14
mov edi, r12d
mov esi, NOTE_DOOR
call note_get
jc 2f
movzx r13d, word ptr [rax + NOTE_size]
sub rsp, 1024
mov rsi, rax
mov rdi, rsp
mov ecx, r13d
rep movsb
mov rdi, rax
call note_cut
mov edi, ebx
mov esi, NOTE_DOOR
lea edx, [r13 - NOTE_SIZE]
call note_add
jc 3f
mov rdi, rax
lea rsi, [rsp + NOTE_SIZE]
lea ecx, [r13 - NOTE_SIZE]
rep movsb
3: add rsp, 1024
2: EACH qword ptr [r14 + LIVE_present]
mov rdi, r14
call world_enter
ENDEACH
clc
RET
7: GO trust_refuse
8: stc
9: RET
END
