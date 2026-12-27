#include "core.inc"

.equ LEASH, 3552

.equ TRAIT_TAG, 0
.equ TRAIT_BEING, 1
.equ TRAIT_CYCLE, 2
.equ TRAIT_HIT, 3
.equ TRAIT_SHAPE, 4
.equ TRAIT_SIZE, 12
.equ OUTFIT_PARTS, 5
.equ OUTFIT_SIZE, 16
.equ SET_MINIMUS, 1
.equ ANGEL, 14416
.equ ANGEL_GEMS, 3 << (BOON_GEM * 8)
.equ ANGEL_BLOCKS, 3 << (BOON_BLOCK * 8)
.equ MODS_SIZE, 320
.equ BOON_NAMES, 16

.set flips, 0
.macro LOOKS id, kind, a=0, b=0
.short \id
.byte TRAIT_\kind
.ifc \a,TRAIT_FLIPS
.byte flips
.set flips, flips + 1
.long 0, 0
.else
.byte 0
.long \a, \b
.endif
.endm

.macro SHAPES ids:vararg
.irp id, \ids
LOOKS \id, SHAPE
.endr
.endm

.macro TAG id, one, two
.short \id
.byte TRAIT_TAG, flips
.set flips, flips + 1
.irp t, \one, \two
.ifc \t,none
.long 0
.else
LINK tag_\t
.endif
.endr
.endm

.macro OUTFIT name, ids:vararg
LINK outfit_\name
.set parts, 0
.irp id, \ids
.short \id
.set parts, parts + 1
.endr
.zero (OUTFIT_PARTS - parts) * 2 + 2
.endm

.macro NAMES list:vararg
.irp n, \list
LINK mod_\n
.endr
.endm

CONST
.balign 4
traits:
#include "tables/traits.inc"
traits_end:
outfits:
#include "tables/outfits.inc"
outfits_end:
mod_names:
NAMES hand, jump, build, hard, fast, high, fall, swim, push, cool, slow, reap, mute, safe, safe, star
NAMES xp, block, gem, grow, machine, crop, fuel, luck, tone
mod_hand: .asciz "Punch Range"
mod_jump: .asciz "Double Jump"
mod_build: .asciz "Build Range"
mod_hard: .asciz "Punch Damage"
mod_fast: .asciz "Speedy"
mod_high: .asciz "High Jump"
mod_fall: .asciz "Slow Fall"
mod_swim: .asciz "Speedy in Water"
mod_push: .asciz "Punch Power"
mod_cool: .asciz "Fireproof"
mod_slow: .asciz "Low Jump"
mod_reap: .asciz "Auto Harvest"
mod_mute: .asciz "Muffled"
mod_safe: .asciz "Protected"
mod_star: .asciz "Sparkles"
mod_xp: .asciz "XP Buff"
mod_block: .asciz "Extra Blocks"
mod_gem: .asciz "Extra Gems"
mod_grow: .asciz "Grow Effect"
mod_machine: .asciz "Fast Machines"
mod_crop: .asciz "Extra Harvest"
mod_fuel: .asciz "Fueled Harvest"
mod_luck: .asciz "Lucky"
mod_tone: .asciz "Skin Color"
tag_combined: .asciz "COMBINED_BLADE"
tag_hover: .asciz "Hovering_Cloak"
tag_hover_royal: .asciz "Hovering_Cloak_Royal"
tag_shoes: .asciz "BLACK_SHOES"
tag_tank: .asciz "TANK_MODE"
tag_hood: .asciz "SHOW_HOOD"
tag_crow: .asciz "STATIC_PET"
tag_gems: .asciz "MOD_TYPE_GEM"
tag_blocks: .asciz "MOD_TYPE_BLOCK"
tag_wingless: .asciz "HIDE_WINGS"
tag_bat: .asciz "SHOW_PET"

ROOM mods_text, MODS_SIZE

FN mod_join
AT rcx, mod_names
lea rcx, [rcx + rax * 4]
FOLLOW rcx
mov rsi, rax
AT rax, mods_text
cmp rdi, rax
je 1f
mov dword ptr [rdi], 0x202620
add rdi, 3
1: lodsb
stosb
test al, al
jnz 1b
dec rdi
RET
END

FN mods_told, rbx, rbp, r12
mov ebx, edi
push rsi
AT rdi, mods_text
mov ebp, ebx
ITEM_AT rbp
movzx ebp, word ptr [rbp + ITEM_mods]
1: bsf eax, ebp
jz 2f
btr ebp, eax
call mod_join
jmp 1b
2: AT rbp, boons
3: cmp [rbp], bx
jne 4f
movzx eax, byte ptr [rbp + 2]
shr eax, 3
cmp eax, BOON_NAMES
sbb ecx, ecx
and eax, ecx
not ecx
and ecx, 8
lea eax, [rax + rcx + BOON_NAMES]
call mod_join
4: add rbp, 8
AT rax, boons_end
cmp rbp, rax
jb 3b
pop rsi
AT rbp, mods_text
cmp rdi, rbp
je 5f
ITEM_NAME rbx
TELL , str rbx, str rbp
5: RET
END

FN outfits_worn, rbx, rbp, r12, r13
AT rbx, outfits
xor ebp, ebp
xor r12d, r12d
1: lea r13, [rbx + 4]
2: movzx edi, word ptr [r13]
test edi, edi
jz 3f
add r13, 2
call wearing
jnc 2b
jmp 4f
3: bts ebp, r12d
4: inc r12d
add rbx, OUTFIT_SIZE
AT rax, outfits_end
cmp rbx, rax
jb 1b
mov eax, ebp
RET
END

FN outfits_told, rbx, rbp
call outfits_worn
mov ebp, eax
mov ebx, eax
xchg eax, [r15 + PLAYER_outfits]
xor ebx, eax
1: bsf ecx, ebx
jz 9f
btr ebx, ecx
mov edx, ecx
shl edx, 4
AT rax, outfits
add rdx, rax
FOLLOW rdx
AT rsi, outfit_on
AT rdx, outfit_off
bt ebp, ecx
cmovnc rsi, rdx
TELL , str rax
jmp 1b
9: RET
END

FN worn_mark
call outfits_worn
mov [r15 + PLAYER_outfits], eax
mov rsi, [r15 + PLAYER_account]
add rsi, ACCOUNT_profile + PROFILE_clothes
lea rdi, [r15 + PLAYER_worn]
mov ecx, SLOTS_WORN
rep movsw
RET
END

FN trait_put, rbx, rbp
mov ebx, edi
AT rbp, traits
1: cmp [rbp], bx
jne 2f
cmp byte ptr [rbp + 2], TRAIT_BEING
ja 2f
movzx eax, byte ptr [rbp + 3]
btc [r15 + PLAYER_flips], eax
2: add rbp, TRAIT_SIZE
AT rax, traits_end
cmp rbp, rax
jb 1b
AT rsi, trait_on
mov edi, ebx
GO mods_told
END

FN trait_drop, rbx, rbp
mov ebx, edi
cmp edi, LEASH
jne 1f
call leash_off
1: AT rsi, trait_off
call mods_told
cmp [r15 + PLAYER_shape], ebx
jne 1f
and dword ptr [r15 + PLAYER_shape], 0
mov ecx, [r15 + PLAYER_netid]
SAY seen, shape_off, big rcx
1: AT rbp, traits
2: cmp [rbp], bx
jne 5f
mov al, [rbp + 2]
cmp al, TRAIT_HIT
je 4f
cmp al, TRAIT_CYCLE
jne 5f
mov edi, ebx
or esi, -1
call row_put
mov edi, [rbp + 4]
mov esi, 1
call row_put
call rows_trade
jmp 5f
4: mov ecx, [r15 + PLAYER_netid]
SAY seen, hit_look, big rcx, big 0
5: add rbp, TRAIT_SIZE
AT rax, traits_end
cmp rbp, rax
jb 2b
RET
END

FN dress_send, rbx, rbp, r12, r13
xor ebx, ebx
xor ebp, ebp
1: mov rax, [r15 + PLAYER_account]
movzx r12d, word ptr [rax + rbx * 2 + ACCOUNT_profile + PROFILE_clothes]
movzx r13d, word ptr [r15 + rbx * 2 + PLAYER_worn]
cmp r12d, r13d
je 3f
mov [r15 + rbx * 2 + PLAYER_worn], r12w
inc ebp
test r13d, r13d
jz 2f
mov edi, r13d
call trait_drop
2: test r12d, r12d
jz 3f
mov edi, r12d
call trait_put
3: inc ebx
cmp ebx, SLOTS_WORN
jb 1b
test ebp, ebp
jz 4f
call outfits_told
call mods_count
4: call look_send
call witnesses
mov rdi, rax
GO traits_show
END

FN tag_say, rbp
mov rbp, rsi
cmp dword ptr [rbp], 0
je 1f
FOLLOW rbp
push rdi
mov rbp, rax
mov ecx, [r15 + PLAYER_netid]
SAY_SET r12, tag, big rcx, big r13, str rbp, big 0
pop rdi
test edi, edi
jz 1f
mov ecx, [r15 + PLAYER_netid]
SAY_SET r12, tag, big rcx, big r13, str rbp, big 1
1: RET
END

FN traits_show, rbx, rbp, r12, r13
test rdi, rdi
jz 9f
mov r12, rdi
AT rbp, traits
1: movzx r13d, word ptr [rbp]
mov edi, r13d
call wearing
jc 5f
movzx eax, byte ptr [rbp + 3]
mov ecx, [r15 + PLAYER_flips]
bt ecx, eax
sbb ebx, ebx
neg ebx
mov ecx, [r15 + PLAYER_netid]
mov al, [rbp + 2]
cmp al, TRAIT_BEING
jb 2f
je 3f
cmp al, TRAIT_HIT
jb 5f
je 4f
cmp [r15 + PLAYER_shape], r13d
jne 5f
SAY_SET r12, shape, big rcx, big r13
jmp 5f
2: mov edi, ebx
xor edi, 1
lea rsi, [rbp + 4]
call tag_say
mov edi, ebx
lea rsi, [rbp + 8]
call tag_say
jmp 5f
3: SAY_SET r12, being, big rcx, big rbx
jmp 5f
4: SAY_SET r12, hit_look, big rcx, big r13
5: add rbp, TRAIT_SIZE
AT rax, traits_end
cmp rbp, rax
jb 1b
9: RET
END

FN angel_pick
mov edi, ANGEL
call wearing
jc 1f
mov eax, ANGEL_BLOCKS
mov ecx, ANGEL_GEMS
bt dword ptr [r15 + PLAYER_flips], 8
cmovc eax, ecx
sub [r15 + PLAYER_boons], rax
1: RET
END

FN shape_find, rbx, rbp
mov ebx, edi
AT rbp, traits
1: mov al, [rbp + 2]
cmp al, TRAIT_BEING
jb 2f
cmp al, TRAIT_SHAPE
jne 3f
cmp [rbp + 8], ebx
jne 3f
mov eax, [rbp + 4]
test eax, eax
jz 4f
test [r15 + PLAYER_outfits], eax
jz 3f
jmp 4f
2: test ebx, ebx
jnz 3f
4: movzx edi, word ptr [rbp]
call wearing
mov rax, rbp
jnc 5f
3: add rbp, TRAIT_SIZE
AT rax, traits_end
cmp rbp, rax
jb 1b
stc
5: RET
END

FN shape_turn, rbx, rbp
call shape_find
jc 9f
mov rbx, rax
mov edi, QUOTA_looks
call quota_check
jc 9f
movzx eax, word ptr [rbx]
cmp byte ptr [rbx + 2], TRAIT_SHAPE
jne 2f
xor ecx, ecx
cmp [r15 + PLAYER_shape], eax
cmove eax, ecx
mov [r15 + PLAYER_shape], eax
mov ecx, [r15 + PLAYER_netid]
test eax, eax
jz 1f
SAY seen, shape, big rcx, big rax
clc
RET
1: SAY seen, shape_off, big rcx
clc
RET
2: mov ebp, eax
AT rcx, traits
AT rdx, traits_end
3: cmp [rcx], bp
jne 4f
movzx eax, byte ptr [rcx + 3]
btc [r15 + PLAYER_flips], eax
4: add rcx, TRAIT_SIZE
cmp rcx, rdx
jb 3b
call mods_count
call witnesses
mov rdi, rax
call traits_show
clc
9: RET
END

FN shape_open
GO shape_turn
END

FN use_shape
mov edi, r12d
call shape_find
jc 1f
mov edi, r12d
call shape_turn
stc
RET
1: AT rsi, shape_none
BUBBLE
stc
RET
END
