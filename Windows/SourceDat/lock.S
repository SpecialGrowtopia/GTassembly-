#include "core.inc"
#include "tables/table.inc"

.equ PEOPLE_MOST, 200
.equ AREA_MOST, 200

CONST
TABLE lock_sizes, 2
.short 202, 10
.short 204, 48
.short 206, 200
.short BUILDER_LOCK, 200
ENDTABLE

ROOM area_new, AREA_MOST*2
ROOM area_old, AREA_MOST*2
ROOM area_edge, AREA_MOST*16+16
ROOM area_x, 4, 4
ROOM area_y, 4, 4
ROOM area_options, 4, 4
ROOM cut_name, 80

FN lock_size
mov edi, esi
AT rdx, lock_sizes
mov ecx, lock_sizes_rows
call pair_find
jnc 1f
xor eax, eax
1: RET
END

FN area_free
xor eax, eax
xor ecx, ecx
AT rdx, area_old
lea rsi, [r14 + PLACE_tiles]
1: cmp [rsi + rcx * 8 + TILE_lock], di
jne 2f
and dword ptr [rsi + rcx * 8 + TILE_lock], ~TILE_LOCKED << 16
mov [rdx + rax * 2], cx
inc eax
cmp eax, AREA_MOST
je 3f
2: inc ecx
cmp ecx, [r14 + PLACE_count]
jb 1b
3: RET
END

FN area_edge_add, rax, rdx, rsi
cmp [r10 + rcx * 4], r11d
je 9f
mov [r10 + rcx * 4], r11d
lea rsi, [r14 + rcx * 8 + PLACE_tiles]
cmp word ptr [rsi + TILE_lock], 0
jne 9f
mov edx, [rip + area_options]
movzx eax, word ptr [rsi]
test eax, eax
jnz 1f
movzx eax, word ptr [rsi + TILE_back]
test eax, eax
jnz 1f
test dl, LOCK_SKIP_EMPTY
jnz 9f
jmp 2f
1: test dl, LOCK_ONLY_EMPTY
jnz 9f
cmp eax, BEDROCK
je 9f
ITEM_AT rax
mov al, [rax + ITEM_kind]
cmp al, IS_MAIN_DOOR
je 9f
cmp al, IS_LOCK
je 9f
2: mov eax, ecx
xor edx, edx
div dword ptr [r14 + PLACE_wide]
mov r8d, edx
sub r8d, [rip + area_x]
mov r9d, r8d
neg r9d
cmovns r8d, r9d
mov r9d, eax
sub r9d, [rip + area_y]
mov esi, r9d
neg esi
cmovns r9d, esi
mov esi, r8d
cmp esi, r9d
cmovb esi, r9d
add r8d, r9d
shl esi, 8
or esi, r8d
shl esi, 8
or esi, edx
shl esi, 8
or esi, eax
mov [rdi + rbp * 4], esi
inc ebp
9: clc
RET
END

FN lock_measure, rbx, rbp, r12, r13
mov ebx, edi
call lock_options
test al, LOCK_SKIP_EMPTY
jz 1f
and eax, ~LOCK_ONLY_EMPTY
1: mov [rip + area_options], eax
movzx esi, word ptr [r14 + rbx * 8 + PLACE_tiles]
call lock_size
push rax
mov eax, ebx
xor edx, edx
div dword ptr [r14 + PLACE_wide]
mov [rip + area_x], edx
mov [rip + area_y], eax
xor ebp, ebp
xor r12d, r12d
xor r13d, r13d
call marks_new
AT rdi, area_edge
AT rdx, area_edge_add
mov esi, ebx
call around
2: inc r13d
push r12
3: or r8d, -1
xor ecx, ecx
4: cmp ecx, ebp
jae 5f
mov eax, [rdi + rcx * 4]
inc ecx
mov edx, eax
shr edx, 24
and eax, 0xffffff
cmp edx, r13d
ja 4b
cmp eax, r8d
jae 4b
mov r8d, eax
mov r9d, ecx
jmp 4b
5: cmp r8d, -1
je 6f
dec ebp
mov eax, [rdi + rbp * 4]
mov [rdi + r9 * 4 - 4], eax
movzx esi, r8b
imul esi, [r14 + PLACE_wide]
shr r8d, 8
movzx eax, r8b
add esi, eax
mov [r14 + rsi * 8 + PLACE_tiles + TILE_lock], bx
or word ptr [r14 + rsi * 8 + PLACE_tiles + TILE_flags], TILE_LOCKED
AT rax, area_new
mov [rax + r12 * 2], si
inc r12d
cmp r12d, [rsp + 8]
je 6f
AT rdx, area_edge_add
call around
jmp 3b
6: pop rax
cmp r12d, [rsp]
je 7f
cmp eax, r12d
jne 2b
7: pop rax
test r12d, r12d
jz 8f
mov eax, 0x0F
call out_begin
mov esi, ebx
call head_tile
movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
mov [rdi + HEAD_id], eax
mov [rdi + HEAD_uid], r12d
mov rbp, rdi
mov edi, ebx
call lock_owner
mov rdi, rbp
mov [rdi + HEAD_netid], eax
AT rsi, area_new
mov ecx, r12d
rep movsw
GO post_world
8: RET
END

FN lock_renew, rbx, rbp
mov ebx, edi
call area_free
push rax
mov edi, ebx
call lock_measure
pop rbp
1: dec ebp
js 2f
AT rax, area_old
movzx edi, word ptr [rax + rbp * 2]
cmp [r14 + rdi * 8 + PLACE_tiles + TILE_lock], bx
je 1b
call tile_send
jmp 1b
2: SOUND sound_used
TOUCH r14
RET
END

FN lock_refuse
call bubble_me
SOUND sound_locked
RET
END

.macro REFUSE text
AT rsi, \text
xor edx, edx
call lock_refuse
.endm

FN lock_put, rbx, rbp, r12
mov ebx, edi
mov r12d, esi
test edi, edi
jnz 1f
REFUSE lock_bad_corner
RET
1: call lock_size
mov ebp, eax
test eax, eax
jnz 3f
cmp word ptr [r14 + PLACE_head + WORLDHEAD_lock_tile], 0
je 2f
REFUSE lock_world_has_one
RET
2: call area_foreign
jnc 3f
REFUSE lock_areas_in_the_way
RET
3: mov edi, ebx
call tile_lock
mov edi, eax
call lock_rank
cmp eax, RANK_OWNER
je 4f
REFUSE lock_not_your_land
9: RET
4: mov edi, ebx
mov esi, NOTE_LOCK
mov edx, LOCKNOTE_SIZE - NOTE_SIZE
call note_mine
jc 9b
mov edi, r12d
or esi, -1
call bag_change
lea rax, [r14 + rbx * 8 + PLACE_tiles]
mov [rax], r12w
and dword ptr [rax + TILE_lock], (TILE_STAYS & ~TILE_LOCKED) << 16
TOUCH r14
test ebp, ebp
jz 6f
mov edi, ebx
call lock_measure
mov edi, r12d
ITEM_NAME rdi
BUBBLE lock_area_placed, str rdi
jmp 7f
6: mov rcx, [r15 + PLAYER_account]
mov eax, [rcx + ACCOUNT_id]
mov [r14 + PLACE_owner], eax
mov rax, [rip + now_s]
mov [r14 + PLACE_owned_at], rax
mov [r14 + PLACE_head + WORLDHEAD_lock_tile], bx
call land_add
call name_send
mov edi, r12d
ITEM_NAME rdi
lea rsi, [r14 + PLACE_name]
HERALD lock_world_placed, str [r15+PLAYER_name], str rsi, str rdi
mov edi, r12d
call buzz_lock
7: SOUND sound_used
mov edi, ebx
call tile_send
GO keep_now
END

FN area_foreign
mov rax, [r14 + PLACE_notes + BUF_data]
mov rdx, [r14 + PLACE_notes + BUF_used]
add rdx, rax
mov rsi, [r15 + PLAYER_account]
mov esi, [rsi + ACCOUNT_id]
1: cmp rax, rdx
jae 3f
cmp byte ptr [rax + NOTE_kind], NOTE_LOCK
jne 2f
cmp [rax + LOCKNOTE_owner], esi
jne 4f
2: movzx ecx, word ptr [rax + NOTE_size]
add rax, rcx
jmp 1b
3: clc
RET
4: stc
RET
END

FN lock_break, rbx, rbp, r12
mov ebx, edi
call offers_drop
cmp bx, [r14 + PLACE_head + WORLDHEAD_lock_tile]
je 2f
mov edi, ebx
call area_free
mov ebp, eax
mov edi, ebx
call note_clear
1: dec ebp
js 9f
AT rax, area_old
movzx edi, word ptr [rax + rbp * 2]
call tile_send
jmp 1b
2: xor ebp, ebp
EACH qword ptr [r14 + LIVE_present]
movzx edi, word ptr [r14 + PLACE_head + WORLDHEAD_lock_tile]
call lock_place_of
cmp eax, RANK_ACCESS
jb 3f
mov ecx, [r15 + PLAYER_index]
bts rbp, rcx
3: ENDEACH
mov edi, [r14 + PLACE_owner]
call account_near
jc 4f
mov rdi, rax
call land_drop
4: mov edi, ebx
call note_clear
xor eax, eax
mov [r14 + PLACE_owner], eax
mov [r14 + PLACE_owned_at], rax
mov [r14 + PLACE_head + WORLDHEAD_lock_tile], ax
mov [r14 + PLACE_head], eax
mov dword ptr [r14 + PLACE_head + WORLDHEAD_tempo], 100
mov byte ptr [r14 + PLACE_head + WORLDHEAD_entry_level], 1
EACH rbp
call name_send
ENDEACH
lea rax, [r14 + PLACE_name]
TELL_WORLD lock_world_broken, str [r15+PLAYER_name], str rax
9: RET
END

FN offers_drop, rbx
mov ebx, edi
EACH qword ptr [r14 + LIVE_present]
lea rsi, [r15 + PLAYER_offers]
mov ecx, [r15 + PLAYER_offer_count]
1: dec ecx
js 2f
cmp [rsi + rcx * 2], bx
jne 1b
mov eax, [r15 + PLAYER_offer_count]
dec eax
mov [r15 + PLAYER_offer_count], eax
mov ax, [rsi + rax * 2]
mov [rsi + rcx * 2], ax
2: ENDEACH
RET
END

FN lock_offer, rbx, rbp, r12
mov ebx, edi
mov edi, esi
call player_here
jnc 1f
BUBBLE player_not_here
RET
1: mov rbp, rax
mov rax, [rax + PLAYER_account]
mov r12d, [rax + ACCOUNT_id]
mov edi, ebx
call lock_owner
cmp eax, r12d
jne 2f
BUBBLE lock_offer_self
RET
2: mov edi, ebx
mov esi, r12d
call note_person
jc 3f
BUBBLE lock_offer_has_access, str [rbp+PLAYER_name]
RET
3: mov edi, ebx
call note_people
cmp eax, PEOPLE_MOST
jb 4f
BUBBLE lock_offer_full
RET
4: mov ecx, [rbp + PLAYER_offer_count]
lea rdi, [rbp + PLAYER_offers]
mov eax, ebx
mov edx, ecx
test ecx, ecx
jz 5f
repne scasw
je 6f
5: cmp edx, OFFERS
jb 7f
BUBBLE lock_offer_full
RET
7: mov [rbp + rdx * 2 + PLAYER_offers], bx
inc edx
mov [rbp + PLAYER_offer_count], edx
6: mov edi, ebx
call lock_name
LINE lock_offer_received, str [r15+PLAYER_name], str rax
SAY_TO rbp, console, str rax, big 0
push r15
mov r15, rbp
RAW raw_sound, at sound_secret
pop r15
BUBBLE lock_offer_sent, str [rbp+PLAYER_name]
RET
END

FN lock_accept, rbx, rbp, r12, r13
xor r13d, r13d
1: mov ecx, [r15 + PLAYER_offer_count]
sub ecx, 1
jb 5f
mov [r15 + PLAYER_offer_count], ecx
movzx ebx, word ptr [r15 + rcx * 2 + PLAYER_offers]
movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
ITEM_AT rax
cmp byte ptr [rax + ITEM_kind], IS_LOCK
jne 1b
mov rax, [r15 + PLAYER_account]
mov r12d, [rax + ACCOUNT_id]
mov edi, ebx
call lock_owner
test eax, eax
jz 1b
cmp eax, r12d
je 1b
mov edi, ebx
mov esi, r12d
call note_person
jnc 1b
mov edi, ebx
call note_people
cmp eax, PEOPLE_MOST
jae 1b
mov edi, ebx
xor esi, esi
mov edx, PERSONNOTE_SIZE - NOTE_SIZE
call note_mine
jc 1b
inc r13d
TOUCH r14
mov edi, ebx
call lock_name
mov rbp, rax
mov edi, ebx
call lock_owner_name
TELL_WORLD lock_access_joined, str [r15+PLAYER_name], str rax, str rbp
mov edi, ebx
call tile_send
jmp 1b
5: test r13d, r13d
jnz 6f
BUBBLE lock_offer_none
RET
6: RAW raw_sound, at sound_secret
call name_send
GO keep_now
END

FN lock_cut, rbx
mov ebx, edi
call note_person
jc 1f
push rax
mov ecx, PERSONNOTE_SIZE
AT rdi, cut_name
call note_name
pop rdi
call note_cut
TOUCH r14
mov edi, ebx
call tile_send
mov edi, ebx
call lock_name
push rax
mov edi, ebx
call lock_owner_name
pop rdi
clc
1: RET
END

FN lock_leave
mov rsi, [r15 + PLAYER_account]
mov esi, [rsi + ACCOUNT_id]
call lock_cut
jc 1f
TELL_WORLD lock_access_left, str [r15+PLAYER_name], str rax, str rdi
BUBBLE lock_access_left_you
call name_send
GO keep_now
1: RET
END

FN lock_revoke, rbx, r12
mov ebx, esi
call lock_cut
jc 2f
mov r12, rdi
TELL_WORLD lock_access_removed, at cut_name, str rax, str r12
mov edi, ebx
call player_find
jc 1f
cmp [rax + PLAYER_world], r14
jne 1f
push r15
mov r15, rax
BUBBLE lock_access_removed_you, str r12
RAW raw_sound, at sound_cancel
call name_send
pop r15
1: GO keep_now
2: RET
END

FN land_row
lea rax, [rdi + ACCOUNT_worlds]
mov rdx, [rax + BUF_used]
mov rax, [rax + BUF_data]
add rdx, rax
1: cmp rax, rdx
jae 3f
mov ecx, [rax]
cmp ecx, [r14 + PLACE_name_size]
jne 2f
lea rsi, [r14 + PLACE_name]
lea rdi, [rax + 4]
repe cmpsb
je 4f
2: mov ecx, [rax]
lea rax, [rax + rcx + 4]
jmp 1b
3: stc
4: RET
END

FN land_drop, rbx
mov rbx, rdi
call land_row
jc 1f
mov ecx, [rax]
add ecx, 4
sub [rbx + ACCOUNT_worlds + BUF_used], rcx
mov rdi, rax
lea rsi, [rax + rcx]
sub rdx, rsi
mov rcx, rdx
rep movsb
1: RET
END

FN land_add, rbx, rbp
mov rbx, [r15 + PLAYER_account]
mov rdi, rbx
call land_drop
mov ebp, [r14 + PLACE_name_size]
add ebp, 4
lea rdi, [rbx + ACCOUNT_worlds]
mov esi, ebp
call buf_room
jc 1f
mov rsi, [rbx + ACCOUNT_worlds + BUF_data]
mov rdx, [rbx + ACCOUNT_worlds + BUF_used]
lea rdi, [rsi + rbp]
C memmove
add [rbx + ACCOUNT_worlds + BUF_used], rbp
mov rdi, [rbx + ACCOUNT_worlds + BUF_data]
lea rsi, [r14 + PLACE_name_size]
mov ecx, ebp
rep movsb
1: RET
END
