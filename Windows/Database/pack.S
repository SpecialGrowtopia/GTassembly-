#include "core.inc"
#include "queries.inc"
#include "game.inc"
#include "play.inc"
#include "worm.inc"
#include "tables/table.inc"

CONST
#include "tables/backpack.inc"
#include "tables/starter.inc"
.equ STARTER_SIZE, . - starter_items

.balign 4
planes:
.long PLACE_tiles, 8
.long PLACE_tiles + 2, 8
.long PLACE_tiles + 4, 8
.long PLACE_tiles + 6, 8
.long PLACE_stamps, 4
.long PLACE_stamps + 2, 4
.long PLACE_values, 2
planes_end:

FN plane_pack
1: test ecx, ecx
jz 9f
movzx eax, word ptr [rsi]
mov r8, rsi
xor r9d, r9d
2: inc r9d
add r8, rdx
cmp r9d, ecx
je 3f
cmp r9d, 129
je 3f
cmp ax, [r8]
je 2b
3: cmp r9d, 1
je 4f
sub ecx, r9d
mov rsi, r8
add r9d, 126
mov [rdi], r9b
mov [rdi + 1], ax
add rdi, 3
jmp 1b
4: mov r8, rdi
inc rdi
xor r9d, r9d
5: stosw
add rsi, rdx
inc r9d
dec ecx
jz 6f
cmp r9d, 128
je 6f
mov ax, [rsi]
cmp ecx, 1
je 5b
cmp ax, [rsi + rdx]
jne 5b
6: dec r9d
mov [r8], r9b
jmp 1b
9: RET
END

FN plane_unpack
1: test ecx, ecx
jz 9f
lea r9, [rsi + 3]
cmp r9, r8
ja 8f
movzx r9d, byte ptr [rsi]
inc rsi
sub r9d, 126
cmp r9d, 1
jg 3f
add r9d, 127
sub ecx, r9d
jb 9f
lea rax, [rsi + r9 * 2]
cmp r8, rax
jb 9f
2: movsw
lea rdi, [rdi + rdx - 2]
dec r9d
jnz 2b
jmp 1b
3: sub ecx, r9d
jb 9f
lodsw
4: mov [rdi], ax
add rdi, rdx
dec r9d
jnz 4b
jmp 1b
8: stc
9: RET
END

FN account_pack, rbx
mov rbx, rdi
mov edx, [rbx + ACCOUNT_purse + PURSE_used]
lea edx, [rdx * 4 + 5 * 8 + 9 + PROFILE_SIZE + 4]
mov esi, SQL_account_save
call record_begin
jc 2f
mov rdi, rax
mov rax, [rbx + ACCOUNT_purse + PURSE_gems]
stosq
mov rax, [rbx + ACCOUNT_purse + PURSE_vault]
stosq
movzx eax, word ptr [rbx + ACCOUNT_level]
stosq
mov eax, [rbx + ACCOUNT_xp]
stosq
mov eax, PROFILE_SIZE + 1
stosd
mov al, PROFILE_VERSION
stosb
lea rsi, [rbx + ACCOUNT_profile]
mov ecx, PROFILE_SIZE
rep movsb
mov ecx, [rbx + ACCOUNT_purse + PURSE_used]
lea eax, [rcx * 4 + 4]
stosd
mov eax, [rbx + ACCOUNT_purse + PURSE_slots]
shl eax, 16
mov al, BAG_VERSION
stosd
lea rsi, [rbx + ACCOUNT_purse + PURSE_items]
rep movsd
mov eax, [rbx + ACCOUNT_id]
stosq
call record_end
call score_pack
jc 2f
cmp byte ptr [rbx + ACCOUNT_marked], 0
je 1f
mov rdi, rbx
mov esi, SQL_account_mark
mov edx, 28 + BAN_REASON
call record_begin
jc 2f
mov rdx, rax
movzx eax, byte ptr [rbx + ACCOUNT_role]
mov [rdx], rax
mov rax, [rbx + ACCOUNT_banned_until]
mov [rdx + 8], rax
lea rsi, [rbx + ACCOUNT_ban_reason]
lea rdi, [rdx + 20]
xor ecx, ecx
3: lodsb
stosb
inc ecx
test al, al
jnz 3b
dec ecx
mov [rdx + 16], ecx
dec rdi
mov eax, [rbx + ACCOUNT_id]
stosq
call record_end
1: cmp qword ptr [rbx + ACCOUNT_gift], 0
je 2f
mov rdi, rbx
mov esi, SQL_gift_done
mov edx, 16
call record_begin
jc 2f
mov ecx, [rbx + ACCOUNT_id]
mov [rax], rcx
mov rcx, [rbx + ACCOUNT_gift]
mov [rax + 8], rcx
lea rdi, [rax + 16]
call record_end
clc
2: RET
END

FN place_pack, rbx, rbp, r12
mov rbx, rdi
call owed_send
jc 2f
mov eax, [rbx + PLACE_count]
lea edx, [rax + rax]
shr eax, 6
add edx, eax
imul edx, edx, WORLD_PLANES
add edx, [rbx + PLACE_notes + BUF_used]
add edx, WORLD_DROPS * 16 + 256
mov esi, SQL_world_save
call record_begin
jc 2f
mov rdi, rax
mov ecx, [rbx + PLACE_name_size]
mov eax, ecx
stosd
lea rsi, [rbx + PLACE_name]
rep movsb
mov eax, [rbx + PLACE_owner]
stosq
mov rax, [rbx + PLACE_owned_at]
stosq
mov r12, rdi
movzx eax, byte ptr [rbx + PLACE_high]
shl eax, 8
mov al, [rbx + PLACE_wide]
shl eax, 8
or eax, WORLD_PLANES << 24 | WORLD_VERSION
mov [r12 + 4 + WORLDFILE_version], eax
mov eax, [rbx + PLACE_drop_count]
shl eax, 16
mov ax, WORLDHEAD_SIZE
mov [r12 + 4 + WORLDFILE_head_size], eax
mov eax, [rbx + PLACE_notes + BUF_used]
mov [r12 + 4 + WORLDFILE_note_size], eax
lea rdi, [r12 + 4 + WORLDFILE_SIZE]
lea rsi, [rbx + PLACE_head]
mov ecx, WORLDHEAD_SIZE
rep movsb
AT rbp, planes
1: mov esi, [rbp]
add rsi, rbx
mov edx, [rbp + 4]
mov ecx, [rbx + PLACE_count]
call plane_pack
add rbp, 8
AT rax, planes_end
cmp rbp, rax
jb 1b
mov rax, rdi
sub rax, r12
sub eax, 4 + WORLDFILE_SIZE + WORLDHEAD_SIZE
mov [r12 + 4 + WORLDFILE_plane_size], eax
mov rsi, [rbx + PLACE_notes + BUF_data]
mov ecx, [rbx + PLACE_notes + BUF_used]
rep movsb
lea rsi, [rbx + PLACE_drops]
mov ecx, [rbx + PLACE_drop_count]
shl ecx, 4
rep movsb
mov rax, rdi
sub rax, r12
sub eax, 4
mov [r12], eax
call record_end
clc
2: RET
END

FN place_unpack, rbx, rbp, r12, r13, r14
mov rbx, rdi
mov r12, rsi
cmp edx, WORLDFILE_SIZE
jb 9f
cmp byte ptr [r12 + WORLDFILE_version], WORLD_VERSION
jne 9f
mov r13b, [r12 + WORLDFILE_planes]
cmp r13b, WORLD_PLANES
ja 9f
mov r8d, edx
movzx esi, byte ptr [r12 + WORLDFILE_wide]
movzx edx, byte ptr [r12 + WORLDFILE_high]
lea eax, [rsi - 1]
cmp eax, WORLD_WIDE
jae 9f
lea eax, [rdx - 1]
cmp eax, WORLD_HIGH
jae 9f
call place_size
movzx eax, word ptr [r12 + WORLDFILE_head_size]
lea r14, [r12 + rax + WORLDFILE_SIZE]
mov ecx, [r12 + WORLDFILE_plane_size]
lea rbp, [r14 + rcx]
mov ecx, [r12 + WORLDFILE_note_size]
cmp ecx, NOTES_ROOM
ja 9f
lea rdi, [rbp + rcx]
movzx ecx, word ptr [r12 + WORLDFILE_drops]
cmp ecx, WORLD_DROPS
ja 9f
mov [rbx + PLACE_drop_count], ecx
shl ecx, 4
add rcx, rdi
lea rsi, [r12 + r8]
cmp rcx, rsi
jne 9f
mov rsi, rdi
lea rdi, [rbx + PLACE_drops]
mov ecx, [rbx + PLACE_drop_count]
add ecx, ecx
rep movsq
lea rsi, [r12 + WORLDFILE_SIZE]
lea rdi, [rbx + PLACE_head]
mov ecx, WORLDHEAD_SIZE
cmp eax, ecx
cmovb ecx, eax
rep movsb
mov ecx, [rbx + PLACE_count]
cmp [rbx + PLACE_head + WORLDHEAD_lock_tile], cx
jae 9f
cmp [rbx + PLACE_head + WORLDHEAD_weather_tile], cx
jae 9f
mov rsi, r14
AT r14, planes
1: test r13b, r13b
jz 2f
dec r13b
mov edi, [r14]
add rdi, rbx
mov edx, [r14 + 4]
add r14, 8
mov ecx, [rbx + PLACE_count]
mov r8, rbp
call plane_unpack
jnc 1b
jmp 9f
2: cmp rsi, rbp
jne 9f
mov edx, [r12 + WORLDFILE_note_size]
lea rdi, [rsi + rdx]
3: cmp rsi, rdi
je 4f
lea rax, [rsi + NOTE_SIZE]
cmp rdi, rax
jb 9f
movzx eax, word ptr [rsi + NOTE_tile]
cmp eax, [rbx + PLACE_count]
jae 9f
movzx eax, word ptr [rsi + NOTE_size]
cmp eax, NOTE_SIZE
jb 9f
call note_check
jc 9f
add rsi, rax
cmp rdi, rsi
jae 3b
jmp 9f
4: mov eax, [rip + item_count]
dec eax
movd xmm1, eax
pshuflw xmm1, xmm1, 0
mov eax, [rbx + PLACE_count]
dec eax
pinsrw xmm1, eax, 2
mov eax, 0xffff
pinsrw xmm1, eax, 3
punpcklqdq xmm1, xmm1
pxor xmm0, xmm0
lea rax, [rbx + PLACE_tiles]
mov ecx, [rbx + PLACE_count]
inc ecx
shr ecx, 1
5: movdqu xmm2, [rax]
psubusw xmm2, xmm1
por xmm0, xmm2
add rax, 16
loop 5b
pxor xmm2, xmm2
pcmpeqb xmm0, xmm2
pmovmskb eax, xmm0
cmp eax, 0xffff
jne 9f
mov ecx, [rbx + PLACE_count]
10: movzx eax, word ptr [rbx + rcx * 8 + PLACE_tiles - 8]
mov r8d, [rip + item_count]
cmp eax, WALLPAPER
je 11f
cmp eax, STUFF
je 11f
cmp eax, CRIME
jne 12f
mov r8d, [rip + rogue_count]
inc r8d
11: cmp [rbx + rcx * 2 + PLACE_values - 2], r8w
jb 12f
and word ptr [rbx + rcx * 2 + PLACE_values - 2], 0
12: dec ecx
jnz 10b
mov ecx, [rbx + PLACE_drop_count]
lea rax, [rbx + PLACE_drops]
mov r9d, [rip + item_count]
dec r9d
jecxz 7f
6: mov r8d, [rax + 12]
cmp r8d, [rbx + PLACE_head + WORLDHEAD_last_drop]
jbe 8f
mov [rbx + PLACE_head + WORLDHEAD_last_drop], r8d
8: movzx r8d, word ptr [rax]
dec r8d
cmp r8d, r9d
jae 9f
mov r8b, [rax + 10]
dec r8b
cmp r8b, STACK_MAX
jae 9f
add rax, 16
loop 6b
7: lea rdi, [rbx + PLACE_notes]
sub rsi, rdx
push rsi
mov esi, edx
mov r12d, edx
call buf_room
pop rsi
jc 9f
mov [rbx + PLACE_notes + BUF_used], r12
mov edx, r12d
mov r14, rbx
call note_order
clc
RET
9: stc
RET
END

.equ LIMIT, 0
.equ KNOWN, 1
.equ UPTO, 2
.equ FITS, 3
.equ ITEM, 4

.macro RULE test, kind, at, most=0
.byte \kind, \test
.short \at, \most
.endm

.macro SIZED kind, least, most=NOTE_LARGE
RULE LIMIT, \kind, \least, \most
.endm

CONST
note_rules:
#include "tables/notes.inc"
note_rules_end:

FN note_check, rdx, rdi
mov cl, [rsi + NOTE_kind]
AT rdx, note_rules
1: cmp [rdx], cl
jne 2f
movzx r8d, word ptr [rdx + 2]
movzx r9d, word ptr [rdx + 4]
movzx r10d, byte ptr [rdx + 1]
lea rdi, [rsi + r8]
cmp r10d, UPTO
ja 4f
je 3f
cmp r10d, KNOWN
je 5f
cmp eax, r8d
jb 9f
cmp r9d, eax
jb 9f
2: add rdx, 6
AT r8, note_rules_end
cmp rdx, r8
jb 1b
cmp cl, NOTE_DOOR
clc
jne 9f
movzx ecx, byte ptr [rsi + DOORNOTE_label]
movzx r8d, byte ptr [rsi + DOORNOTE_target]
add ecx, r8d
mov r8b, [rsi + DOORNOTE_id]
lea ecx, [rcx + r8 + DOORNOTE_SIZE]
cmp eax, ecx
9: RET
3: cmp r9b, [rdi]
jae 2b
mov byte ptr [rdi], 0
jmp 2b
4: cmp r10d, ITEM
je 5f
movzx r8d, word ptr [rdi]
add r8d, r9d
cmp eax, r8d
jb 9b
jmp 2b
5: movzx r8d, word ptr [rdi]
cmp r8d, [rip + item_count]
jb 2b
cmp r10d, KNOWN
stc
je 9b
mov word ptr [rdi], 0
jmp 2b
END

FN owed_send, rbx, r14
mov r14, rdi
mov rbx, [rdi + PLACE_notes + BUF_data]
1: mov rax, [r14 + PLACE_notes + BUF_data]
add rax, [r14 + PLACE_notes + BUF_used]
cmp rbx, rax
jae 3f
cmp byte ptr [rbx + NOTE_kind], NOTE_OWED
jne 2f
mov rdi, r14
mov esi, SQL_gift_add
mov edx, 24
call record_begin
jc 4f
mov ecx, [rbx + OWEDNOTE_uid]
mov [rax], rcx
movzx ecx, word ptr [rbx + OWEDNOTE_item]
mov [rax + 8], rcx
movzx ecx, word ptr [rbx + OWEDNOTE_count]
mov [rax + 16], rcx
lea rdi, [rax + 24]
call record_end
mov rdi, rbx
call note_cut
jmp 1b
2: movzx eax, word ptr [rbx + NOTE_size]
add rbx, rax
jmp 1b
3: clc
4: RET
END

FN row_blob
mov eax, [rsi]
lea rdx, [rsi + 4]
lea rsi, [rsi + rax + 4]
RET
END

.macro SPAN stat, count=0, least=0, mask=-1
.long STAT_\stat, \mask, \least, \count
.endm

CONST
.balign 4
spans:
#include "tables/spans.inc"
spans_end:

FN account_unpack, rbx, rbp, r12, r13
mov r12, rdi
lea rsi, [r12 + 8]
call row_blob
lea rsi, [rsi + 6 * 8]
call row_blob
mov r13d, BAG_LIMIT
cmp dword ptr [rsi], 4
jb 1f
movzx eax, word ptr [rsi + 6]
mov ecx, [rsi]
shr ecx, 2
cmp eax, ecx
cmovb eax, ecx
cmp eax, r13d
cmova r13d, eax
mov eax, BAG_HARD_LIMIT
cmp r13d, eax
cmova r13d, eax
1: lea esi, [r13 * 4 + ACCOUNT_SIZE]
mov edi, 1
C calloc
test rax, rax
jz 9f
mov rbx, rax
mov [rbx + ACCOUNT_room], r13d
AT rax, account_pack
mov [rbx + ACCOUNT_keep + KEEP_pack], rax
mov rsi, r12
lodsq
mov [rbx + ACCOUNT_id], eax
call row_blob
cmp eax, 72
ja 8f
mov [rbx + ACCOUNT_name_size], al
lea rdi, [rbx + ACCOUNT_name]
xchg rsi, rdx
mov ecx, eax
rep movsb
mov rsi, rdx
lodsq
xor ecx, ecx
cmp rax, role_count
cmovae eax, ecx
mov [rbx + ACCOUNT_role], al
lodsq
mov [rbx + ACCOUNT_born], rax
xor ecx, ecx
lodsq
test rax, rax
cmovs rax, rcx
mov [rbx + ACCOUNT_purse + PURSE_gems], rax
lodsq
test rax, rax
cmovs rax, rcx
mov [rbx + ACCOUNT_purse + PURSE_vault], rax
lodsq
mov ecx, 1
cmp rax, rcx
cmovl eax, ecx
mov ecx, LEVEL_MAX
cmp rax, rcx
cmovg eax, ecx
mov [rbx + ACCOUNT_level], ax
xor ecx, ecx
lodsq
test rax, rax
cmovs rax, rcx
mov [rbx + ACCOUNT_xp], eax
mov ax, [rbx + ACCOUNT_level]
mov [rbx + ACCOUNT_profile + PROFILE_rewarded], ax
mov dword ptr [rbx + ACCOUNT_profile + PROFILE_skin], SKIN_DEFAULT
mov dword ptr [rbx + ACCOUNT_profile + PROFILE_hair], -1
mov word ptr [rbx + ACCOUNT_profile + PROFILE_billboard_price], 1
call row_blob
sub eax, 1
jb 2f
cmp byte ptr [rdx], PROFILE_VERSION
jne 8f
mov ecx, PROFILE_SIZE
cmp eax, ecx
cmovb ecx, eax
lea rdi, [rbx + ACCOUNT_profile]
xchg rsi, rdx
inc rsi
rep movsb
mov rsi, rdx
2: cmp eax, PROFILE_score
jg 3f
mov rdi, rbx
call score_known
3: cmp word ptr [rbx + ACCOUNT_profile + PROFILE_rewarded], 0
jne 1f
mov ax, [rbx + ACCOUNT_level]
mov [rbx + ACCOUNT_profile + PROFILE_rewarded], ax
1: AT rcx, spans
4: mov edx, [rcx]
mov edi, [rbx + rdx]
and edi, [rcx + 4]
sub edi, [rcx + 8]
mov r8d, [rcx + 12]
test r8d, r8d
cmovz r8d, [rip + item_count]
cmp edi, r8d
jb 5f
and dword ptr [rbx + rdx], 0
5: add rcx, 16
AT r8, spans_end
cmp rcx, r8
jb 4b
call row_blob
push rax
push rdx
lodsq
mov [rbx + ACCOUNT_banned_until], rax
lodsd
mov ecx, eax
and ecx, BAN_REASON - 1
lea rdi, [rbx + ACCOUNT_ban_reason]
rep movsb
pop rdx
pop rax
mov ecx, BAG_START
lea ebp, [rax - 4]
lea r12, [rdx + 4]
test eax, eax
jz 3f
test al, 3
jnz 8f
cmp byte ptr [rdx], BAG_VERSION
jne 8f
movsx eax, word ptr [rdx + 2]
test eax, eax
cmovg ecx, eax
test ebp, ebp
jnz 4f
3: AT r12, starter_items
mov ebp, STARTER_SIZE
4: mov eax, BAG_HARD_LIMIT
cmp ecx, eax
cmova ecx, eax
mov [rbx + ACCOUNT_purse + PURSE_slots], ecx
5: sub ebp, 4
jb 7f
mov eax, [r12]
add r12, 4
movzx esi, ax
shr eax, 16
movzx r13d, al
test esi, esi
jz 5b
test r13d, r13d
jz 5b
cmp esi, [rip + item_count]
jae 5b
lea rdi, [rbx + ACCOUNT_purse]
call purse_find
jnc 6f
mov eax, [rbx + ACCOUNT_purse + PURSE_used]
cmp eax, [rbx + ACCOUNT_room]
jae 7f
inc dword ptr [rbx + ACCOUNT_purse + PURSE_used]
lea rax, [rbx + rax * 4 + ACCOUNT_purse + PURSE_items]
mov [rax], esi
6: movzx ecx, byte ptr [rax + 2]
add ecx, r13d
mov edx, STACK_MAX
cmp ecx, edx
cmova ecx, edx
mov [rax + 2], cl
jmp 5b
7: mov eax, [rbx + ACCOUNT_purse + PURSE_used]
cmp eax, [rbx + ACCOUNT_purse + PURSE_slots]
jbe 6f
mov [rbx + ACCOUNT_purse + PURSE_slots], eax
6: mov rax, rbx
clc
RET
8: mov rdi, rbx
C free
9: stc
RET
END
