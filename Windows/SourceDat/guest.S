#include "core.inc"

.equ LIST_MOST, 26

ROOM guest_name, 36

FN vip_page, rbp, r12
mov edi, ebx
call note_seek
mov rbp, rax
mov r12, rdx
1: cmp rbp, r12
jae 3f
cmp [rbp + NOTE_tile], bx
jne 3f
cmp byte ptr [rbp + NOTE_kind], NOTE_PERSON
jne 2f
mov rax, rbp
mov ecx, PERSONNOTE_SIZE
AT rdi, guest_name
call note_name
SHOW dlg_vip_row, num [rbp+PERSONNOTE_uid], str rax
2: movzx eax, word ptr [rbp + NOTE_size]
add rbp, rax
jmp 1b
3: AT rax, vip_open
AT rcx, vip_close
test word ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], TILE_PUBLIC
cmovnz rax, rcx
SHOW dlg_vip, str rax
RET
END

FN on_vip, rbx, rbp
mov ebx, edi
call tile_mine
jc 9f
KEY button
jc 2f
cmp byte ptr [rax], 'o'
jne 1f
xor word ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], TILE_PUBLIC
jmp 8f
1: cmp byte ptr [rax], 'x'
jne 2f
lea rsi, [rax + 1]
call number_read
jc 9f
mov edi, ebx
mov esi, eax
call note_person
jc 9f
mov rdi, rax
call note_cut
jmp 8f
2: KEYNUM guest
jc 9f
mov edi, eax
call player_here
jc 9f
mov rbp, rax
mov rax, [rbp + PLAYER_account]
mov esi, [rax + ACCOUNT_id]
mov edi, ebx
call note_person
jnc 7f
mov edi, ebx
call note_people
cmp eax, LIST_MOST
jae 6f
push r15
mov r15, rbp
mov edi, ebx
mov esi, NOTE_PERSON
mov edx, PERSONNOTE_SIZE - NOTE_SIZE
call note_mine
pop r15
jc 9f
8: mov edi, ebx
call tile_saved
call keep_now
mov edi, ebx
GO tile_wrench
6: BUBBLE vip_full, num LIST_MOST
9: RET
7: BUBBLE vip_listed
RET
END

FN vip_extra, r12
mov r12, rdi
mov eax, [r14 + PLACE_owner]
mov [r12 + 1], eax
add rdi, 9
mov esi, ebx
call uids_at
movzx esi, word ptr [r14 + PLACE_head + WORLDHEAD_lock_tile]
call uids_at
mov rax, rdi
sub rax, r12
sub eax, 9
shr eax, 2
mov [r12 + 5], eax
RET
END

FN uids_at
push rdi
mov edi, esi
call note_seek
pop rdi
1: cmp rax, rdx
jae 3f
cmp [rax + NOTE_tile], si
jne 3f
cmp byte ptr [rax + NOTE_kind], NOTE_PERSON
jne 2f
mov ecx, [rax + PERSONNOTE_uid]
mov [rdi], ecx
add rdi, 4
2: movzx ecx, word ptr [rax + NOTE_size]
add rax, rcx
jmp 1b
3: RET
END

FN pals_extra, rbx, r12
mov r12, rdi
mov ebx, [r14 + PLACE_owner]
mov [r12], ebx
lea rbx, [rdi + 8]
EACH qword ptr [r14 + LIVE_present]
mov rdi, [r15 + PLAYER_account]
mov esi, [r14 + PLACE_owner]
call friend_is
jc 1f
mov rax, [r15 + PLAYER_account]
mov eax, [rax + ACCOUNT_id]
mov [rbx], eax
add rbx, 4
inc word ptr [r12 + 6]
1: ENDEACH
mov rdi, rbx
RET
END
