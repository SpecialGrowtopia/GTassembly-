#include "core.inc"
#include "button.inc"

.equ PART_SIZE, 128
.equ GATE_BITS, TILE_PUBLIC | TILE_CLOSED
.equ PERSON_PREFIX, 10
.equ AREA_OPTIONS, LOCK_SKIP_EMPTY | LOCK_ONLY_EMPTY | LOCK_BUILDING_ONLY | LOCK_RESTRICTED

.equ PAGE_BY_ITEM, 0x8000

.macro PAGE kind, handler, free=0
.short \kind, \free
LINK \handler
.endm

.macro PAGE_ITEM item, handler, free=0
PAGE PAGE_BY_ITEM + \item, \handler, \free
.endm

CONST
person_key: .ascii "LockAdmin#"
reapply: .asciz "Reapply"
.balign 4
wrenches:
#include "tables/wrenches.inc"
wrenches_end:

ROOM note_parts, PART_SIZE*3

FN edit_page
AT rsi, dlg_tile_edit
jmp tile_page_as
END

FN tile_page
AT rsi, dlg_tile
tile_page_as:
push rsi
call page_begin
pop rsi
mov eax, ebx
xor edx, edx
div dword ptr [r14 + PLACE_wide]
movzx ecx, word ptr [r14 + rbx * 8 + PLACE_tiles]
mov r8, rcx
ITEM_NAME r8
SHOW , str r8, num rcx, num rdx, num rax
RET
END

FN page_row
movzx edx, word ptr [r14 + rbx * 8 + PLACE_tiles]
lea ecx, [rdx + PAGE_BY_ITEM]
ITEM_AT rdx
movzx edx, byte ptr [rdx + ITEM_kind]
AT rsi, wrenches
AT r8, wrenches_end
1: movzx eax, word ptr [rsi]
cmp eax, edx
je 2f
cmp eax, ecx
je 2f
add rsi, 8
cmp rsi, r8
jb 1b
stc
2: RET
END

FN tile_wrench, rbx, rbp
mov ebx, edi
movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
ITEM_AT rax
cmp byte ptr [rax + ITEM_kind], IS_LOCK
jne 1f
GO lock_wrench
1: call page_row
sbb rbp, rbp
not rbp
and rbp, rsi
jz 2f
cmp byte ptr [rbp + 2], 0
jne 3f
2: mov edi, ebx
xor esi, esi
call tile_can
jnc 4f
SOUND sound_refused
9: RET
4: test rbp, rbp
jz 9b
3: cmp byte ptr [rbp + 2], 2
je 5f
call tile_page
add rbp, 4
FOLLOW rbp
call rax
GO page_send
5: add rbp, 4
FOLLOW rbp
GO rax
END

FN door_page
call edit_page
call door_parts
SHOW dlg_door, at note_parts, at note_parts+PART_SIZE, at note_parts+PART_SIZE*2, num rax
RET
END

FN door_parts
mov edi, ebx
mov esi, NOTE_DOOR
call note_get
sbb r8d, r8d
AT rdi, note_parts
lea rsi, [rax + DOORNOTE_texts]
xor edx, edx
1: xor ecx, ecx
test r8d, r8d
jnz 2f
movzx ecx, byte ptr [rax + rdx + DOORNOTE_label]
2: lea r9, [rsi + rcx]
mov r10d, PART_SIZE - 1
cmp ecx, r10d
cmova ecx, r10d
push rdi
rep movsb
mov [rdi], cl
pop rdi
mov rsi, r9
add rdi, PART_SIZE
inc edx
cmp edx, 3
jb 1b
xor eax, eax
test word ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], TILE_CLOSED
setz al
RET
END

FN sign_page
call edit_page
mov edi, ebx
mov esi, NOTE_SIGN
call note_get
AT rdi, note_parts
jc 1f
movzx ecx, word ptr [rax + NOTE_size]
sub ecx, NOTE_SIZE
mov edx, PART_SIZE
cmp ecx, edx
cmova ecx, edx
lea rsi, [rax + NOTE_body]
rep movsb
1: mov byte ptr [rdi], 0
SHOW dlg_sign, at note_parts
RET
END

FN gate_page
call edit_page
xor eax, eax
test word ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], TILE_PUBLIC
setnz al
SHOW dlg_gateway, num rax
RET
END

FN lock_wrench, rbx, rbp, r12, r13
mov ebx, edi
call lock_rank
cmp eax, RANK_ACCESS
ja 2f
je 1f
RAW raw_sound, at sound_refused
BUBBLE lock_cannot_open
RET
1: call tile_page
mov edi, ebx
call lock_owner_name
SHOW dlg_lock_leave, str rax
GO page_send
2: call edit_page
SHOW dlg_lock
mov edi, ebx
call note_people
test eax, eax
jnz 3f
SHOW dlg_lock_nobody
3: mov edi, ebx
call note_seek
mov rbp, rax
mov r12, rdx
4: cmp rbp, r12
jae 6f
cmp [rbp + NOTE_tile], bx
jne 6f
cmp byte ptr [rbp + NOTE_kind], NOTE_PERSON
jne 5f
mov rax, rbp
mov ecx, PERSONNOTE_SIZE
AT rdi, note_parts
call note_name
SHOW dlg_lock_person, num [rbp+PERSONNOTE_uid], str rax
5: movzx eax, word ptr [rbp + NOTE_size]
add rbp, rax
jmp 4b
6: SHOW dlg_lock_invite
lea rax, [r14 + PLACE_head]
cmp [rax + WORLDHEAD_lock_tile], bx
jne 7f
mov ecx, [rax]
mov edx, ecx
mov edi, ecx
and ecx, WORLD_PUBLIC
shr edx, 1
and edx, 1
shr edi, 2
and edi, 1
movzx r8d, byte ptr [rax + WORLDHEAD_entry_level]
movzx r9d, word ptr [rax + WORLDHEAD_timer]
movzx eax, word ptr [rax + WORLDHEAD_tempo]
SHOW dlg_lock_world, num rcx, num r8, num r9, num rdx, num rdi, num rax
GO page_send
7: mov edi, ebx
call lock_options
mov r12d, eax
cmp word ptr [r14 + rbx * 8 + PLACE_tiles], BUILDER_LOCK
jne 8f
shr eax, 2
mov ecx, eax
and eax, 1
shr ecx, 1
SHOW dlg_lock_builder, num rax, num rcx
8: xor eax, eax
test word ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], TILE_PUBLIC
setnz al
mov ecx, r12d
and ecx, LOCK_SKIP_EMPTY
shr r12d, 1
and r12d, 1
SHOW dlg_lock_area, num rax, num rcx, num r12
GO page_send
END

FN tile_saved
TOUCH r14
GO tile_send
END

FN part_add
mov [r13], cl
inc r13
mov rsi, rax
mov rdi, r12
rep movsb
mov r12, rdi
RET
END

FN world_caps
mov rsi, rax
1: mov dl, [rsi]
test dl, dl
jz 3f
cmp dl, ':'
je 3f
sub dl, 'a'
cmp dl, 26
jae 2f
xor byte ptr [rsi], 32
2: inc rsi
jmp 1b
3: RET
END

FN on_door_edit, rbx, r12, r13
mov ebx, edi
xor esi, esi
call tile_can
jc 9f
AT r13, note_parts
lea r12, [r13 + 3]
KEYTEXT door_name, 100
call part_add
KEYTEXT door_target, WORLD_NAME
call world_caps
call part_add
KEYTEXT door_id, DOOR_ID
call part_add
xor r13d, r13d
cmp word ptr [r14 + rbx * 8 + PLACE_tiles], PASS_DOOR
jne 1f
KEYTEXT pass, DOOR_PASS
mov rsi, rax
mov rdi, r12
rep movsb
mov r12, rdi
jmp 2f
1: CHECK checkbox_locked, TILE_CLOSED
xor r13d, TILE_CLOSED
2: and word ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], ~TILE_CLOSED & 0xffff
or [r14 + rbx * 8 + PLACE_tiles + TILE_flags], r13w
AT rax, note_parts
sub r12d, eax
mov edi, ebx
mov esi, NOTE_DOOR
mov edx, r12d
call note_put
jc 8f
mov rdi, rax
AT rsi, note_parts
mov ecx, r12d
rep movsb
8: mov edi, ebx
GO tile_saved
9: RET
END

FN on_sign_edit, rbx, rbp, r12
mov ebx, edi
xor esi, esi
call tile_can
jc 9f
KEYTEXT sign_text, PART_SIZE
mov rbp, rax
mov r12d, ecx
mov edi, ebx
mov esi, NOTE_SIGN
mov edx, ecx
call note_put
jc 8f
mov rdi, rax
mov rsi, rbp
mov ecx, r12d
rep movsb
8: mov edi, ebx
GO tile_saved
9: RET
END

FN on_gateway_edit, rbx, r13
mov ebx, edi
call page_row
jc 9f
add rsi, 4
FOLLOW rsi
AT rcx, gate_page
cmp rax, rcx
jne 9f
mov edi, ebx
xor esi, esi
call tile_can
jc 9f
xor r13d, r13d
CHECK checkbox_public, GATE_BITS
xor r13d, TILE_CLOSED
and word ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], ~(GATE_BITS) & 0xffff
or [r14 + rbx * 8 + PLACE_tiles + TILE_flags], r13w
mov edi, ebx
GO tile_saved
9: RET
END

FN on_lock_leave
GO lock_leave
END

FN on_lock_edit, rbx, rbp, r12, r13
mov ebx, edi
call lock_rank
cmp eax, RANK_OWNER
je 1f
RET
1: lea rbp, [r14 + rbx * 8 + PLACE_tiles]
lea r12, [r14 + PLACE_head]
xor r13d, r13d
cmp [r12 + WORLDHEAD_lock_tile], bx
jne 5f
CHECK WorldPublic, WORLD_PUBLIC
CHECK NoMusic, WORLD_NO_MUSIC
CHECK InvisibleMusic, WORLD_HIDDEN_MUSIC
CLAMP EntryLevel, 1, LEVEL_MAX
jc 2f
mov [r12 + WORLDHEAD_entry_level], al
2: CLAMP WorldTimer, 0, 999
jc 2f
mov [r12 + WORLDHEAD_timer], ax
2: CLAMP Tempo, 1, 999
jc 2f
mov [r12 + WORLDHEAD_tempo], ax
2: mov eax, [r12]
mov [r12], r13d
xor eax, r13d
test al, WORLD_PUBLIC
jz 3f
mov ecx, r13d
and ecx, WORLD_PUBLIC
shl ecx, 7
and word ptr [rbp + TILE_flags], ~TILE_PUBLIC & 0xffff
or [rbp + TILE_flags], cx
AT rsi, lock_world_closed
AT rax, lock_world_opened
test r13b, WORLD_PUBLIC
cmovnz rsi, rax
TELL_WORLD , str [r15+PLAYER_name]
3: jmp 7f
5: CHECK AreaPublic, TILE_PUBLIC
CHECK IgnoreEmptyAir, LOCK_SKIP_EMPTY
CHECK AirOnly, LOCK_ONLY_EMPTY
cmp word ptr [rbp], BUILDER_LOCK
jne 6f
CHECK BuildingOnly, LOCK_BUILDING_ONLY
CHECK RestrictAdmins, LOCK_RESTRICTED
6: mov edi, ebx
mov esi, NOTE_LOCK
call note_get
jc 7f
mov ecx, r13d
and ecx, AREA_OPTIONS
mov edx, ecx
and edx, ~LOCK_ONLY_EMPTY
test cl, LOCK_SKIP_EMPTY
cmovnz ecx, edx
mov [rax + LOCKNOTE_flags], ecx
and r13d, TILE_PUBLIC
and word ptr [rbp + TILE_flags], ~TILE_PUBLIC & 0xffff
or [rbp + TILE_flags], r13w
7: TOUCH r14
call people_revoke
KEYNUM NewAdminNetID
jc 8f
test eax, eax
jz 8f
mov edi, ebx
mov esi, eax
call lock_offer
8: KEY button
jc 8f
mov rsi, rax
AT rdi, reapply
call text_same
jne 9f
cmp [r12 + WORLDHEAD_lock_tile], bx
je 8f
mov edi, ebx
call lock_renew
jmp 8f
9: cmp byte ptr [rsi], 'w'
jne 8f
call key_give
8: mov edi, ebx
call tile_send
GO keep_now
9: RET
END

FN people_revoke, rbp
mov ebp, 1
1: cmp ebp, [rip + piece_count]
jae 2f
AT rax, pieces
AT rcx, heard_text
movzx esi, word ptr [rax + rbp * 2 - 2]
movzx edx, word ptr [rax + rbp * 2]
inc ebp
cmp word ptr [rcx + rdx], '0'
jne 1b
add rsi, rcx
AT rdi, person_key
mov ecx, PERSON_PREFIX
repe cmpsb
jne 1b
call number_read
jc 1b
mov esi, eax
mov edi, ebx
call lock_revoke
jmp 1b
2: RET
END

FN blast_open, rbx
mov ebx, edi
call blast_row
jnc 1f
GO system_later
1: call page_begin
mov eax, ebx
ITEM_NAME rax
SHOW dlg_blast, str rax, num rbx
GO page_send
END

FN on_create_blast, rbx
KEYNUM id
jc 1f
mov ebx, eax
KEY name
jc 1f
mov rsi, rax
mov edi, ebx
GO world_blast
1: RET
END
