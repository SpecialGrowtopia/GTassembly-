#include "core.inc"

.macro MODS bits, ids:vararg
.irp id, \ids
.short \id, \bits
.endr
.endm

.macro JAM bits, id
.short \id, JAM_\bits
.endm

.macro BOON id, kind, percent
.short \id, BOON_\kind * 8
.long \percent
.endm

.macro TONE id, r, g, b, a=255
.short \id, 255
.long \b << 24 | \g << 16 | \r << 8 | \a
.endm

.macro TUNE bits, field, change
.long \bits
.short HEAD_\field, \change
.endm

.equ STAR, 32768
.equ JUMP, MOD_JUMP
.equ HAND, MOD_HAND
.equ BUILD, MOD_BUILD
.equ HARD, MOD_HARD
.equ FAST, MOD_FAST
.equ HIGH, MOD_HIGH
.equ FALL, MOD_FALL
.equ SWIM, MOD_SWIM
.equ PUSH, MOD_PUSH
.equ COOL, MOD_COOL
.equ SLOW, MOD_SLOW
.equ REAP, MOD_REAP
.equ MUTE, MOD_MUTE
.equ SAFE, MOD_SAFE
.equ SCYTHE, 1068
.equ SCYTHE_LIFE, 20
.equ PURITY, 7058

CONST
.balign 4
mods:
#include "tables/mods.inc"
#include "tables/jams.inc"
mods_end:
.balign 4
.globl boons, boons_end
boons:
#include "tables/boons.inc"
boons_end:
tunes:
#include "tables/tunes.inc"
tunes_end:

FN mods_open
AT rsi, mods
AT rdx, mods_end
mov rdi, [rip + items]
1: lodsd
movzx ecx, ax
shr eax, 16
cmp ecx, [rip + item_count]
jae 2f
shl ecx, ITEM_SHIFT
mov [rdi + rcx + ITEM_mods], ax
2: cmp rsi, rdx
jb 1b
clc
RET
END

FN mods_of
test esi, esi
jz 5f
mov r8, [rip + items]
mov ecx, esi
shl ecx, ITEM_SHIFT
or ax, [r8 + rcx + ITEM_mods]
AT r8, boons
AT r9, boons_end
1: cmp [r8], si
jne 3f
mov edx, [r8 + 4]
movzx ecx, byte ptr [r8 + 2]
cmp ecx, 255
cmove r11d, edx
je 3f
shl rdx, cl
add r10, rdx
3: add r8, 8
cmp r8, r9
jb 1b
5: RET
END

FN mods_count, rbx, rbp
mov rbx, [r15 + PLAYER_account]
xor eax, eax
xor r10d, r10d
xor r11d, r11d
mov ebp, SLOTS_WORN
1: movzx esi, word ptr [rbx + rbp * 2 + ACCOUNT_profile + PROFILE_clothes - 2]
call mods_of
dec ebp
jnz 1b
mov ebp, STAT_buffs
2: mov esi, [rbx + rbp]
call mods_of
add ebp, 8
cmp ebp, STAT_buffs + 64
jb 2b
mov ecx, [rip + now_s]
cmp ecx, [r15 + PLAYER_guild_until]
jae 4f
mov esi, [r15 + PLAYER_guild_buff]
call mods_of
4: test r14, r14
jz 3f
or eax, [r14 + LIVE_give]
mov ecx, [r14 + LIVE_deny]
not ecx
and eax, ecx
3: mov [r15 + PLAYER_mods], eax
mov [r15 + PLAYER_tone], r11d
mov [r15 + PLAYER_boons], r10
call angel_pick
mov eax, [r15 + PLAYER_mods]
and dword ptr [r15 + PLAYER_status], ~(STATUS_JUMP | STAR | STATUS_BARE)
and eax, STATUS_JUMP | STAR
or [r15 + PLAYER_status], eax
call form_back
GO buff_looks
END

FN mods_tune
mov eax, [r15 + PLAYER_mods]
AT rcx, tunes
AT rdx, tunes_end
1: test [rcx], eax
jz 2f
movsx rsi, word ptr [rcx + 4]
movsx r8d, word ptr [rcx + 6]
cvtsi2ss xmm0, r8d
addss xmm0, [rdi + rsi]
movss [rdi + rsi], xmm0
2: add rcx, 8
cmp rcx, rdx
jb 1b
bt eax, 0
adc byte ptr [rdi + HEAD_more], 0
bt eax, 2
adc byte ptr [rdi + HEAD_less], 0
RET
END

FN boon_roll
movzx esi, byte ptr [r15 + rdi + PLAYER_boons]
test esi, esi
jz 1f
push rsi
mov edi, 100
call dice
pop rsi
cmp eax, esi
1: RET
END

FN gems_more, rbx
mov ebx, edi
mov edi, BOON_GEM
call boon_roll
jnc 1f
add ebx, ebx
1: mov edi, BOON_LUCK
call boon_roll
jnc 2f
mov edi, 4
call dice
add eax, 2
imul ebx, eax
2: mov eax, ebx
RET
END

FN stamp_new
movzx eax, byte ptr [r15 + rdi + PLAYER_boons]
mov ecx, r12d
ITEM_AT rcx
mul dword ptr [rcx + ITEM_grow]
mov ecx, 100
div ecx
mov ecx, [rip + now_s]
sub ecx, eax
mov [r14 + rbx * 4 + PLACE_stamps], ecx
RET
END

FN crop_more, rbx
mov ebx, edi
call cookie_luck
jc 2f
add ebx, ebx
jmp 9f
2: cmp word ptr [r13 + ITEM_rarity], 100
jae 9f
mov edi, BOON_CROP
call boon_roll
jc 1f
mov edi, BOON_FUEL
call boon_roll
jnc 9f
call fuel_burn
jc 9f
1: add ebx, ebx
call hand_item
cmp eax, SCYTHE
jne 9f
mov edi, PURITY
call buff_has
jnc 9f
mov edi, SCYTHE_LIFE
call dice
test eax, eax
jnz 9f
mov edi, SCYTHE
or esi, -1
call bag_change
9: mov eax, ebx
RET
END

FN reap, rbx, rbp, r12, r13
call body_tile
cmp eax, [r15 + PLAYER_reaped]
je 9f
mov [r15 + PLAYER_reaped], eax
mov ebx, eax
lea rbp, [r14 + rbx * 8 + PLACE_tiles]
movzx r12d, word ptr [rbp]
mov r13, r12
ITEM_AT r13
cmp byte ptr [r13 + ITEM_kind], IS_SEED
jne 9f
mov ecx, [rip + now_s]
sub ecx, [r14 + rbx * 4 + PLACE_stamps]
cmp ecx, [r13 + ITEM_grow]
jb 9f
mov edi, ebx
mov esi, TO_BREAK
call tile_can
jc 9f
call tile_ripe
9: RET
END
