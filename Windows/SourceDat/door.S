#include "core.inc"
#include "play.inc"

.equ GORILLA, 4712

ROOM door_text, 256

FN main_door
lea rcx, [r14 + PLACE_tiles]
xor eax, eax
1: movzx edx, word ptr [rcx + rax * 8]
ITEM_AT rdx
cmp byte ptr [rdx + ITEM_kind], IS_MAIN_DOOR
je 2f
inc eax
cmp eax, [r14 + PLACE_count]
jb 1b
mov eax, [r14 + PLACE_high]
or eax, 1
imul eax, [r14 + PLACE_wide]
shr eax, 1
2: RET
END

FN door_named
cmp byte ptr [rsi], 0
je 5f
mov rax, [r14 + PLACE_notes + BUF_data]
mov rdx, [r14 + PLACE_notes + BUF_used]
add rdx, rax
1: cmp rax, rdx
jae 5f
cmp byte ptr [rax + NOTE_kind], NOTE_DOOR
jne 4f
movzx ecx, byte ptr [rax + DOORNOTE_label]
movzx edi, byte ptr [rax + DOORNOTE_target]
add edi, ecx
lea rdi, [rax + rdi + DOORNOTE_texts]
movzx ecx, byte ptr [rax + DOORNOTE_id]
xor r8d, r8d
2: mov r9b, [rsi + r8]
cmp r8d, ecx
jae 3f
xor r9b, [rdi + r8]
inc r8d
test r9b, 0xDF
jz 2b
jmp 4f
3: test r9b, r9b
jnz 4f
movzx eax, word ptr [rax + NOTE_tile]
RET
4: movzx ecx, word ptr [rax + NOTE_size]
add rax, rcx
jmp 1b
5: stc
RET
END

FN spot_of
mov eax, edi
xor edx, edx
div dword ptr [r14 + PLACE_wide]
shl eax, 5
shl edx, 5
movd xmm0, edx
pinsrd xmm0, eax, 1
cvtdq2ps xmm0, xmm0
movq rax, xmm0
RET
END

FN place_at
call spot_of
mov [r15 + PLAYER_place_x], rax
mov ecx, [r15 + PLAYER_netid]
SAY me, set_pos, big rcx, big rax
mov ecx, [r15 + PLAYER_netid]
SAY me, freeze, big rcx, big 0
xor edi, edi
GO view_send
END

FN door_use, rbx
cmp word ptr [r14 + rdi * 8 + PLACE_tiles], 9358
jne 8f
GO mine_enter
8: cmp word ptr [r14 + rdi * 8 + PLACE_tiles], 1910
jne 9f
cmp dword ptr [r14 + LIVE_rule], 5
jne 9f
GO game_enter
9: mov esi, NOTE_DOOR
call note_get
jc 7f
movzx ecx, byte ptr [rax + DOORNOTE_target]
test ecx, ecx
jz 7f
movzx edx, byte ptr [rax + DOORNOTE_label]
lea rsi, [rax + rdx + DOORNOTE_texts]
AT rdi, door_text
rep movsb
mov [rdi], cl
GO door_go
7: mov edi, [r15 + PLAYER_spawn]
GO door_in
END

FN door_go, rbx
AT rbx, door_text
1: mov al, [rbx]
test al, al
jz 2f
inc rbx
cmp al, ':'
jne 1b
mov byte ptr [rbx - 1], 0
2: cmp byte ptr [rip + door_text], 0
jne 4f
mov rsi, rbx
call door_named
jnc 3f
call main_door
3: mov edi, eax
GO door_in
4: AT rsi, door_text
AT rdi, page
call world_name
jc 7f
mov dil, RATE_travel
call rate_take
jc 7f
AT rsi, door_text
mov rdi, rbx
GO world_go
7: mov edi, [r15 + PLAYER_spawn]
GO door_in
END

FN door_back
mov ecx, [r15 + PLAYER_netid]
SAY me, freeze_later, big rcx, big 200, big 0
mov edi, 400
GO view_send
END

FN door_tell, rbx
mov rbx, rax
call door_back
mov ecx, [r15 + PLAYER_netid]
SAY me, bubble_later, big 400, big rcx, str rbx, big 1
RET
END

FN door_seen
mov esi, edi
mov eax, 7
push rsi
call out_begin
pop rsi
call head_mine
GO post_world
END

FN spawn_move, rbx
mov ebx, edi
xchg edi, [r15 + PLAYER_spawn]
mov ecx, [r15 + PLAYER_netid]
SAY seen, spawn_at, big rcx, big rbx
RET
2: cmp edi, ebx
je 1f
call tile_show
xor word ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], TILE_ON
mov edi, ebx
call tile_show
xor word ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], TILE_ON
1: RET
END

FN on_activate, rbx, r12
mov ebx, [rsi + HEAD_tile_y]
imul ebx, [r14 + PLACE_wide]
add ebx, [rsi + HEAD_tile_x]
movzx eax, word ptr [r14 + rbx * 8 + PLACE_tiles]
ITEM_AT rax
movzx r12d, byte ptr [rax + ITEM_kind]
mov edi, ebx
cmp r12d, IS_MAIN_DOOR
jne 1f
xor esi, esi
call tile_far
jmp 2f
1: call tile_reach
2: jc 12f
cmp word ptr [r14 + rbx * 8 + PLACE_tiles], GORILLA
je 13f
mov edi, ebx
call steam_touch
jnc 9f
cmp r12d, IS_DOOR
je 3f
cmp r12d, IS_PORTAL
jne 4f
3: cmp word ptr [r14 + rbx * 8 + PLACE_tiles], PASS_DOOR
jne 11f
mov edi, ebx
GO pass_ask
11: test word ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], TILE_CLOSED
jz 4f
mov edi, ebx
xor esi, esi
call tile_can
jnc 4f
AT rax, world_door_locked
GO door_tell
4: mov edi, ebx
call door_seen
mov edi, ebx
cmp r12d, IS_MAIN_DOOR
jne 5f
GO on_quit_to_exit
5: cmp r12d, IS_DOOR
je 6f
cmp r12d, IS_PORTAL
je 6f
cmp r12d, IS_SUNGATE
jne 7f
call lamps_lit
jc 9f
mov edi, ebx
6: xor eax, eax
cmp r12d, IS_PORTAL
sete al
cmp r12d, IS_SUNGATE
jne 10f
mov eax, 2
10: mov [rip + door_noise], eax
cmp word ptr [r14 + rdi * 8 + PLACE_tiles], GATEWAY
jne 8f
call story_open
jnc 9f
mov edi, ebx
8: GO door_use
7: cmp r12d, IS_CHECKPOINT
jne 9f
GO spawn_move
9: RET
12: mov edi, ebx
GO launch_touch
13: GO gorilla_poke
END
