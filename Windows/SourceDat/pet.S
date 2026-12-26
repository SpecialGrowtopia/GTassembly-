#include "core.inc"
#include "button.inc"
#include "arena.inc"
#include "tables/table.inc"

.equ CAGE_LOCKS, 10
.equ CRISPR, 3668
.equ TURNER, 3670
.equ LOCKER, 3682
.equ LOCKER_REMOTE, 3684
.equ TRAINER_STAY, 86400
.equ TITLE, 32
.equ EFFECTS_TEXT, 512

.macro WORDS list:vararg
.irp w, \list
.ascii "\w"
.balign 8, 0
.endr
.endm

CONST
#include "tables/medals.inc"
.balign 8
names_first: WORDS Tor, Wiggle, Grip, Zero, Fuzz, Snack, Bolt, Mega, Soggy, Pixel, Turbo, Waffle, Grumble, Disco, Captain, Nacho
names_last: WORDS Laugh, Zero, Bob, Smile, Paw, Tooth, Sock, Boots, Snout, Noodle, Pants, Toes, Whisker, Bean, Fluff, Chomp
element_names: WORDS Water, Fire, Earth, Air
effect_names: WORDS Dodge, Block, Thorns, Regen, Power, Charge, Luck, Haste, Absorb, Ghost, Revive, Escape, Trap
.zero 24
WORDS Burn, Stun, Lock, Trauma, Slow, Chill, Fumble, Soft, Weak, Spores, Doom, Lockjaw, Toast, Haunted
.balign 4
arena_results:
.irp n, hit, dodged, blocked, absorbed, failed
LINK arena_\n
.endr
sky_names:
.irp n, toxic, haze, fire, mist
LINK sky_\n
.endr

ROOM pet_text, 2*TITLE
ROOM trainer_text, TITLE
ROOM effects_text, EFFECTS_TEXT
ROOM cage_rows, 24

FN words_add
1: lodsb
stosb
test al, al
jnz 1b
dec rdi
RET
END

FN name_make
mov ecx, eax
shr eax, 4
and ecx, 15
and eax, 15
AT rsi, names_first
lea rsi, [rsi + rcx * 8]
AT rdx, names_last
lea rdx, [rdx + rax * 8]
call words_add
mov rsi, rdx
GO words_add
END

FN pet_title, rbx, rbp
mov rbx, rsi
mov rbp, rdi
.irp n, 1, 2, 0
mov ax, [rbx + 2 * \n]
.set pet_part, 1 - (\n == 0)
mov ecx, pet_part
call pet_word
mov rsi, rax
call words_add
.endr
cmp byte ptr [rbp], 'a'
jb 1f
and byte ptr [rbp], ~32
1: RET
END

FN pets_ready
cmp qword ptr [rdi + PLAYER_side], 0
jne 9f
mov rsi, [rdi + PLAYER_account]
cmp word ptr [rsi + STAT_pets + 4], 0
je 9f
cmp word ptr [rsi + STAT_pets + 12], 0
je 9f
lea rdi, [rsi + ACCOUNT_profile + PROFILE_clothes]
mov ecx, SLOTS_WORN
mov eax, LEASH
repne scasw
jne 9f
clc
RET
9: stc
RET
END

FN cage_note
mov edi, ebx
mov esi, NOTE_CAGE
GO note_get
END

FN cage_page, rbp, r12, r13
call cage_note
jnc 3f
SHOW dlg_cage_empty
mov r12, [r15 + PLAYER_account]
add r12, STAT_pets
xor ebp, ebp
1: cmp word ptr [r12 + rbp * 8], 0
je 2f
AT rdi, pet_text
lea rsi, [r12 + rbp * 8]
call pet_title
SHOW dlg_cage_back, num rbp, at pet_text
2: inc ebp
cmp ebp, 2
jb 1b
SHOW dlg_cage_close
RET
3: mov rbp, rax
lea rcx, [rbp + CAGENOTE_name]
movzx eax, word ptr [rbp + CAGENOTE_items]
ITEM_NAME rax
SHOW dlg_cage, str rcx, str rax
xor r12d, r12d
4: movzx r13d, word ptr [rbp + r12 * 2 + CAGENOTE_items]
test r13d, r13d
jz 6f
call ability_show
test r12d, r12d
jz 5f
SHOW dlg_cage_swap, num r12
5: inc r12d
cmp r12d, 3
jb 4b
mov esi, TURNER
call bag_count
jc 5f
SHOW dlg_cage_turn
5: lea rcx, [rbp + CAGENOTE_name]
SHOW dlg_cage_leash, str rcx
jmp 7f
6: SHOW dlg_cage_new, num r12
7: lea rcx, [rbp + CAGENOTE_name]
SHOW dlg_cage_name, str rcx
RET
END

FN ability_show, rbx
mov eax, r13d
call pet_find
mov rbx, rdx
mov eax, r13d
xor ecx, ecx
call pet_word
mov rsi, rax
movzx edx, byte ptr [rbx + PETROW_kind]
AT rcx, element_names
lea rdx, [rcx + rdx * 8]
movzx ecx, byte ptr [rbx + PETROW_cool]
AT rax, cage_natural
AT rdi, cage_spliced
test r12d, r12d
cmovnz rax, rdi
SHOW dlg_ability, str rax, str rsi, str rdx, num rcx, num r13
RET
END

FN cage_fits
cmp r13d, 0xffff
ja 9f
mov eax, r13d
call pet_find
jc 9f
test r12d, r12d
jnz 1f
test rbp, rbp
jnz 9f
cmp dword ptr [r14 + PLACE_owner], 1
jnc 3f
BUBBLE cage_unlocked
stc
RET
1: test rbp, rbp
jz 9f
cmp word ptr [rbp + r12 * 2 + CAGENOTE_items - 2], 0
je 9f
xor ecx, ecx
2: cmp [rbp + rcx * 2 + CAGENOTE_items], r13w
je 9f
inc ecx
cmp ecx, 3
jb 2b
mov al, [rdx + PETROW_kind]
push rax
mov ax, [rbp + CAGENOTE_items]
call pet_find
pop rax
cmp al, [rdx + PETROW_kind]
setne al
movzx eax, al
clc
3: RET
9: BUBBLE cage_wrong
stc
RET
END

FN on_cage, rbx, rbp, r12, r13
mov ebx, edi
xor esi, esi
call tile_can
jc 9f
call cage_note
sbb rbp, rbp
not rbp
and rbp, rax
KEY button
jc 1f
movzx r12d, byte ptr [rax + 1]
movzx eax, byte ptr [rax]
cmp eax, 'y'
je cage_yes
cmp eax, 'b'
je cage_back
test rbp, rbp
jz 9f
cmp word ptr [rbp + CAGENOTE_items + 4], 0
je 9f
cmp eax, 't'
je cage_turn
cmp eax, 'l'
je cage_leash
9: RET
1: xor r12d, r12d
KEYNUM put
jnc 2f
inc r12d
KEYNUM s1
jnc 2f
inc r12d
KEYNUM s2
jnc 2f
test rbp, rbp
jz 9b
KEYTEXT name, 18
test ecx, ecx
jz 9b
lea rdi, [rbp + CAGENOTE_name]
mov rsi, rax
rep movsb
mov [rdi], cl
jmp cage_kept
2: mov r13d, eax
call cage_fits
jc 9b
AT r8, empty_text
test r12d, r12d
jz 3f
AT r8, cage_price
AT rcx, cage_price_far
test eax, eax
cmovnz r8, rcx
3: push r8
call tile_page
pop r8
mov ecx, r13d
ITEM_NAME rcx
SHOW dlg_cage_sure, num r12, num r13, str r8, str rcx
GO page_send

cage_yes: CLAMP slot, 0, 2
jc 9b
mov r12d, eax
KEYNUM pet
jc 9b
mov r13d, eax
call cage_fits
jc 9b
test r12d, r12d
jz 4f
AT rsi, cage_rows
mov [rsi], r13d
or dword ptr [rsi + 4], -1
mov dword ptr [rsi + 8], WORLD_LOCK
mov dword ptr [rsi + 12], -CAGE_LOCKS
mov dword ptr [rsi + 16], CRISPR
or dword ptr [rsi + 20], -1
lea edx, [rax + 2]
push rdx
call bag_plan
pop rdx
jc cage_poor
push rdx
call bag_take
pop rdx
AT rsi, cage_rows
call changes_tell
mov [rbp + r12 * 2 + CAGENOTE_items], r13w
jmp cage_kept
4: mov edx, CAGENOTE_SIZE - NOTE_SIZE
call note_room
jc 9b
mov edi, r13d
or esi, -1
call bag_change
jc cage_poor
mov r12d, r13d
jmp cage_fill

cage_back: sub r12d, '0'
cmp r12d, 2
jae 9b
test rbp, rbp
jnz 9b
mov edx, CAGENOTE_SIZE - NOTE_SIZE
call note_room
jc 9b
mov rcx, [r15 + PLAYER_account]
TOUCH rcx
xor eax, eax
xchg rax, [rcx + r12 * 8 + STAT_pets]
test rax, rax
jz 9b
mov r12, rax

cage_fill: mov edi, ebx
mov esi, NOTE_CAGE
mov edx, CAGENOTE_SIZE - NOTE_SIZE
call note_put
lea rbp, [rax - NOTE_SIZE]
call cage_write
jmp cage_kept

cage_turn: mov edi, TURNER
or esi, -1
call bag_change
jc cage_poor
mov eax, [rbp + CAGENOTE_items + 2]
mov cx, [rbp + CAGENOTE_items]
mov [rbp + CAGENOTE_items], eax
mov [rbp + CAGENOTE_items + 4], cx
jmp cage_kept

cage_leash: mov esi, LEASH
call bag_count
jnc 5f
BUBBLE cage_leashless
RET
5: mov rcx, [r15 + PLAYER_account]
TOUCH rcx
add rcx, STAT_pets
lea rdx, [rcx + 8]
cmp word ptr [rcx], 0
cmovne rcx, rdx
movzx r12d, word ptr [rbp + CAGENOTE_items + 4]
mov eax, [rbp + CAGENOTE_items]
shl r12, 32
or r12, rax
xchg r12, [rcx]
test r12, r12
jz 6f
call cage_write
jmp cage_kept
6: mov rdi, rbp
call note_cut

cage_kept: mov edi, ebx
call tile_saved
call keep_now
mov edi, ebx
GO tile_wrench
cage_poor: BUBBLE cage_short
RET
END

FN cage_write
mov [rbp + CAGENOTE_items], r12d
shr r12, 32
mov [rbp + CAGENOTE_items + 4], r12w
mov edi, 256
call dice
lea rdi, [rbp + CAGENOTE_name]
GO name_make
END

FN trainer_name
mov eax, [r14 + rax * 4 + PLACE_stamps]
AT rdi, trainer_text
push rdi
call name_make
pop rax
RET
END

FN trainer_gone, rbp
mov ecx, [r14 + rbx * 4 + PLACE_stamps]
test ecx, ecx
jz 1f
mov eax, [rip + now_s]
sub eax, ecx
cmp eax, TRAINER_STAY
cmc
jnc 1f
lea rbp, [r14 + rbx * 8 + PLACE_tiles]
call tile_gone
call keep_now
BUBBLE trainer_left
stc
1: RET
END

FN trainer_page
call trainer_gone
jc 9f
call tile_page
mov eax, ebx
call trainer_name
SHOW dlg_trainer, str rax
mov esi, MEDAL
call bag_count
jc 1f
SHOW dlg_trainer_shop
1: SHOW dlg_trainer_end
GO page_send
9: RET
END

FN on_trainer, rbx, rbp
mov ebx, edi
mov esi, 3
call tile_far_by
jc 9f
call trainer_gone
jc 9f
KEY button
jc 9f
movzx ecx, byte ptr [rax]
cmp ecx, 'g'
je 1f
cmp ecx, 'b'
je 3f
cmp ecx, 's'
je 4f
cmp ecx, 'h'
jne 9f
call tile_page
SHOW dlg_trainer_how
SHOW dlg_trainer_end
GO page_send
1: mov rdi, r15
call pets_ready
jc 2f
mov rdi, r15
xor esi, esi
mov edx, ebx
call arena_open
jnc 9f
BUBBLE arena_busy
9: RET
2: BUBBLE arena_unready
RET
3: lea rsi, [rax + 1]
call number_read
jc 9b
cmp eax, medals_rows
jae 9b
imul eax, eax, 6
AT rcx, medals
add rcx, rax
AT rsi, cage_rows
mov dword ptr [rsi], MEDAL
movzx eax, word ptr [rcx + 2]
neg eax
mov [rsi + 4], eax
movzx eax, word ptr [rcx]
mov [rsi + 8], eax
movzx eax, word ptr [rcx + 4]
mov [rsi + 12], eax
mov edx, 2
call bag_plan
jc 5f
call bag_take
AT rsi, cage_rows
mov edx, 2
call changes_tell
call keep_now
4: call tile_page
GO medals_show
5: BUBBLE sale_short
RET
END

FN medals_show, rbx, rbp
AT rbx, medals
xor ebp, ebp
1: movzx eax, word ptr [rbx]
mov ecx, eax
ITEM_NAME rcx
movzx edx, word ptr [rbx + 2]
movzx esi, word ptr [rbx + 4]
SHOW dlg_medal_row, num rbp, num rsi, str rcx, num rdx, num rax
add rbx, 6
inc ebp
cmp ebp, medals_rows
jb 1b
SHOW dlg_medal_end
GO page_send
END

FN cage_extra
test rbp, rbp
jz 3f
push rdi
stosw
lea rsi, [rbp + CAGENOTE_name]
1: lodsb
stosb
test al, al
jnz 1b
dec rdi
pop rcx
lea eax, [rdi - 2]
sub eax, ecx
mov [rcx], ax
lea rsi, [rbp + CAGENOTE_items]
mov ecx, 3
2: lodsw
movzx eax, ax
stosd
loop 2b
RET
3: add rdi, 14
RET
END

FN use_whistle
cmp word ptr [rbp], 0
jne 8f
mov edi, ebx
xor esi, esi
call tile_check
jc 9f
mov eax, TRAINER
mov ecx, LOCKER
cmp r12d, LOCKER_REMOTE
cmove eax, ecx
mov [rbp], ax
and word ptr [rbp + TILE_flags], TILE_STAYS
mov eax, [rip + now_s]
mov [r14 + rbx * 4 + PLACE_stamps], eax
and dword ptr [r14 + rbx * 4 + LIVE_hits], 0
TOUCH r14
clc
RET
8: BUBBLE trainer_room
stc
9: RET
END

FN pet_call, rbx, r15
mov rbx, rdi
call pets_ready
jc 8f
mov rdi, r15
call pets_ready
jc 8f
mov edi, QUOTA_request
call quota_check
jc 9f
mov rdi, rbx
call ignore_check
jc 9f
mov eax, [r15 + PLAYER_netid]
mov [rbx + PLAYER_pet_by], eax
BUBBLE arena_asked, str [rbx+PLAYER_name]
xchg r15, rbx
call page_begin
SHOW dlg_pet_ask, str [rbx+PLAYER_name]
call page_send
RET
8: BUBBLE arena_unready
9: RET
END

FN on_pet_ask, rbx
xor edi, edi
xchg edi, [r15 + PLAYER_pet_by]
test edi, edi
jz 9f
call player_here
jc 9f
mov rbx, rax
mov rdi, rax
call pets_ready
jc 8f
mov rdi, r15
call pets_ready
jc 8f
mov rdi, rbx
mov rsi, r15
xor edx, edx
call arena_open
jnc 9f
BUBBLE arena_busy
9: RET
8: BUBBLE arena_unready
RET
END

FN effects_fill, rbp
AT rdi, effects_text
mov byte ptr [rdi], 0
xor ebp, ebp
1: movzx eax, byte ptr [rbx + rbp]
test eax, eax
jz 2f
AT rcx, effect_names
lea rcx, [rcx + rbp * 8]
AT r8, effects_text + EFFECTS_TEXT - 1
FILL arena_effect, str rcx, num rax
2: inc ebp
cmp ebp, 32
jb 1b
RET
END

FN side_part, rbx, r12, r13
mov r12, rdi
call pet_active
mov rbx, rax
call effects_fill
AT rdi, pet_text
lea rsi, [rbx + PET_items]
call pet_title
mov rax, [r12 + SIDE_who]
test rax, rax
jz 1f
mov r13, [rax + PLAYER_name]
jmp 2f
1: mov rax, [r12 + SIDE_home]
mov eax, [rax + ARENA_tile]
call trainer_name
mov r13, rax
2: movzx eax, byte ptr [rbx + PET_kind]
AT rcx, element_names
lea rcx, [rcx + rax * 8]
movzx edx, word ptr [rbx + PET_items]
SHOW dlg_arena_pet, str r13, at pet_text, str rcx, num [rbx+PET_life], num [rbx+PET_most], num rdx, at effects_text
mov rdi, r12
call pet_resting
mov rbx, rax
AT rdi, pet_text
lea rsi, [rbx + PET_items]
call pet_title
SHOW dlg_arena_rest, at pet_text, num [rbx+PET_life], num [rbx+PET_most]
mov eax, [r12 + SIDE_last]
dec eax
js 3f
call row_word
mov ecx, [r12 + SIDE_result]
AT rdx, arena_results
lea rdx, [rdx + rcx * 4]
mov rcx, rax
FOLLOW rdx
SHOW dlg_arena_last, str rcx, num [r12+SIDE_dealt], str rax
3: RET
END

FN arena_side, rbx, rbp, r12
mov rbx, rdi
call page_begin
SHOW dlg_arena
mov rax, [rbx + SIDE_home]
mov ecx, [rax + ARENA_sky_left]
test ecx, ecx
jz 1f
mov eax, [rax + ARENA_sky]
AT rdx, sky_names
lea rdx, [rdx + rax * 4]
FOLLOW rdx
SHOW dlg_arena_sky, str rax, num rcx
1: mov rdi, [rbx + SIDE_foe]
call side_part
mov rdi, rbx
call side_part
mov rdi, rbx
call pet_active
mov rbp, rax
xor r12d, r12d
2: movzx eax, byte ptr [rbp + r12 + PET_rows]
call row_word
movzx ecx, byte ptr [rbp + r12 + PET_cool]
movzx edx, word ptr [rbp + r12 * 2 + PET_items]
AT rsi, arena_ready
AT rdi, arena_waits
test ecx, ecx
cmovnz rsi, rdi
SHOW dlg_arena_key, num r12, str rax, str rsi, num rdx, num rcx
inc r12d
cmp r12d, 3
jb 2b
SHOW dlg_arena_end, num [rbx+SIDE_swap]
GO page_send
END
