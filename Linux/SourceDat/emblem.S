#include "core.inc"
#include "sql.inc"

.equ GUILD_LOCK, 5814
.equ FLAG_FIRST, 5822
.equ FLAG_LAST, 5932
.equ POLE, 5830
.equ POLE_WINGS, 5832
.equ OFFICIAL, 1
.equ IS_BLOCK, 0x11

FN flag_item
lea ecx, [rax - FLAG_FIRST]
cmp ecx, FLAG_LAST - FLAG_FIRST
ja 1f
test al, 1
jnz 1f
cmp eax, POLE
je 1f
cmp eax, POLE_WINGS
je 1f
clc
RET
1: stc
RET
END

FN emblem_extra
movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags]
and eax, TILE_LOCKED
neg rax
or byte ptr [rdi + rax - 2], TILE_EXTRA
xor eax, eax
stosw
GO emblem_body
END

FN emblem_body
push rdi
mov edi, ebx
mov esi, NOTE_GUILD
call note_get
pop rdi
AT rsi, nothing
jc 1f
lea rsi, [rax + NOTE_body]
1: movsq
movsd
mov eax, OFFICIAL
stosd
RET
END

FN emblem_put, rbx
mov ebx, edi
cmp dword ptr [r15 + PLAYER_guild], 0
je 1f
mov esi, NOTE_GUILD
mov edx, GUILDNOTE_SIZE - NOTE_SIZE
call note_add
jc 1f
mov edx, [r15 + PLAYER_guild]
mov [rax], edx
mov ecx, [r15 + PLAYER_guild_mascot]
mov [rax + 4], ecx
mov ecx, [r15 + PLAYER_guild_level]
mov [rax + 8], ecx
1: mov edi, ebx
GO tile_send
END

FN guild_lock_put, rbx, rbp
mov ebx, edi
mov ebp, esi
call guild_lead_only
jc 9f
mov edi, ebx
mov esi, ebp
call lock_put
cmp [r14 + rbx * 8 + PLACE_tiles], bp
jne 9f
mov edi, ebx
GO emblem_put
8: GO system_later
9: RET
END

FN emblem_fresh, rbx, rbp
cmp dword ptr [r15 + PLAYER_guild], 0
je 9f
mov rbx, [r14 + PLACE_notes + BUF_data]
mov rbp, [r14 + PLACE_notes + BUF_used]
add rbp, rbx
1: cmp rbx, rbp
jae 9f
cmp byte ptr [rbx + NOTE_kind], NOTE_GUILD
jne 2f
mov eax, [r15 + PLAYER_guild]
cmp [rbx + GUILDNOTE_id], eax
jne 2f
mov eax, [r15 + PLAYER_guild_mascot]
mov ecx, [r15 + PLAYER_guild_level]
cmp [rbx + GUILDNOTE_mascot], eax
jne 3f
cmp [rbx + GUILDNOTE_level], ecx
je 2f
3: mov [rbx + GUILDNOTE_mascot], eax
mov [rbx + GUILDNOTE_level], ecx
TOUCH r14
movzx edi, word ptr [rbx + NOTE_tile]
call tile_send
2: movzx eax, word ptr [rbx + NOTE_size]
add rbx, rax
jmp 1b
9: RET
END

FN emblem_show, rbx
mov rbx, rdi
mov ecx, [r15 + PLAYER_netid]
SAY_SET rbx, guild, big rcx, num [r15+PLAYER_guild], num [r15+PLAYER_guild_mascot], num [r15+PLAYER_guild_level], num OFFICIAL
1: RET
END

FN mascot_set, rbx
cmp eax, [rip + item_count]
jae 9f
mov ebx, eax
ITEM_AT rax
movzx ecx, byte ptr [rax + ITEM_kind]
mov edx, [r15 + PLAYER_guild_mascot]
cmp ecx, IS_BACK
je 1f
cmp ecx, IS_BLOCK
jne 9f
mov dx, bx
jmp 2f
1: movzx edx, dx
shl ebx, 16
or edx, ebx
2: call guild_lead_only
jc 9f
mov edi, SQL_guild_mascot + 1 | (SQL_guild_mine + 1) << 8 | (SQL_guild_list + 1) << 16
mov esi, 256 | 1
GO guild_ask
9: RET
END
