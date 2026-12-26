#include "core.inc"

.equ NAME_MOST, 79

ROOM name_text, NAME_MOST+1

FN tile_lock
movzx eax, word ptr [r14 + rdi * 8 + PLACE_tiles + TILE_lock]
test eax, eax
jnz 1f
movzx ecx, word ptr [r14 + rdi * 8 + PLACE_tiles]
ITEM_AT rcx
mov eax, edi
cmp byte ptr [rcx + ITEM_kind], IS_LOCK
je 1f
movzx eax, word ptr [r14 + PLACE_head + WORLDHEAD_lock_tile]
1: RET
END

FN lock_owner
mov esi, NOTE_LOCK
call note_get
mov ecx, 0
cmovc rax, rcx
jc 1f
mov eax, [rax + LOCKNOTE_owner]
1: RET
END

FN lock_options
mov esi, NOTE_LOCK
call note_get
mov ecx, 0
cmovc rax, rcx
jc 1f
mov eax, [rax + LOCKNOTE_flags]
1: RET
END

FN lock_rank
test edi, edi
jz 1f
mov esi, edi
mov edi, CAN_LOCKS
call can
mov edi, esi
jc lock_place_of
1: mov eax, RANK_OWNER
RET
END

FN lock_place_of, rbx
mov ebx, edi
call lock_owner
mov rcx, [r15 + PLAYER_account]
mov esi, [rcx + ACCOUNT_id]
cmp eax, esi
mov eax, RANK_OWNER
je 1f
mov edi, ebx
call note_person
mov eax, RANK_ACCESS
jnc 1f
xor eax, eax
test byte ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], TILE_PUBLIC
setnz al
1: RET
END

FN tile_can, rbx, rbp
cmp r14, [rip + logs_place]
stc
je 1f
mov ebx, esi
call tile_lock
mov ebp, eax
mov edi, eax
call lock_rank
cmp eax, RANK_OWNER
je 1f
cmp eax, 1
jb 1f
cmp word ptr [r14 + rbp * 8 + PLACE_tiles], BUILDER_LOCK
jne 3f
push rax
mov edi, ebp
call lock_options
pop rcx
test al, LOCK_RESTRICTED
jnz 2f
cmp ecx, RANK_ACCESS
je 1f
2: shr eax, 2
and eax, 1
cmp eax, ebx
je 4f
3: clc
1: RET
4: stc
RET
END

FN world_trust
movzx edi, word ptr [r14 + PLACE_head + WORLDHEAD_lock_tile]
call lock_rank
cmp eax, RANK_ACCESS
RET
END

FN lock_name
movzx eax, word ptr [r14 + rdi * 8 + PLACE_tiles]
ITEM_NAME rax
RET
END

FN lock_owner_name
mov esi, NOTE_LOCK
call note_get
AT rdi, name_text
mov ecx, LOCKNOTE_SIZE
jnc note_name
AT rax, nothing
RET
END

FN note_name
movzx edx, word ptr [rax + NOTE_size]
lea rsi, [rax + rcx]
sub edx, ecx
mov ecx, NAME_MOST
cmp ecx, edx
cmova ecx, edx
mov rax, rdi
rep movsb
mov [rdi], cl
RET
END

FN build_refuse, rbx
cmp r14, [rip + logs_place]
jne 1f
GO place_check
1: call tile_lock
mov edi, eax
call lock_owner_name
BUBBLE tile_owned_by, str rax
SOUND sound_locked
stc
RET
END

FN tile_check, rbx
mov ebx, edi
call tile_can
jnc 1f
mov edi, ebx
GO build_refuse
1: RET
END
