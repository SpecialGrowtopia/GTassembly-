#include "core.inc"
#include "button.inc"

.equ LIST_MOST, 26

ROOM guest_name, 36
ROOM vip_from, 8, 8

FN vip_page, rbp, r12, r13
mov edi, ebx
call note_seek
mov rbp, rax
mov r12, rdx
xor r13d, r13d
SHOW dlg_vip_head
1: cmp rbp, r12
jae 3f
cmp [rbp + NOTE_tile], bx
jne 3f
cmp byte ptr [rbp + NOTE_kind], NOTE_PERSON
jne 2f
inc r13d
mov rax, rbp
mov ecx, PERSONNOTE_SIZE
AT rdi, guest_name
call note_name
SHOW dlg_vip_row, num [rbp+PERSONNOTE_uid], str rax
2: movzx eax, word ptr [rbp + NOTE_size]
add rbp, rax
jmp 1b
3: test r13d, r13d
jnz 4f
SHOW dlg_vip_none
4: xor eax, eax
test word ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], TILE_PUBLIC
setnz al
SHOW dlg_vip, num rax
RET
END

FN vip_drop
call note_person
jc 1f
mov rdi, rax
call note_cut
1: RET
END

FN on_vip, rbx, rbp, r13
mov ebx, edi
call tile_mine
jc 9f
AT rdi, vip_drop
call people_off
KEYNUM checkbox_public
jc 1f
xor r13d, r13d
CHECK checkbox_public, TILE_PUBLIC
and word ptr [r14 + rbx * 8 + PLACE_tiles + TILE_flags], ~TILE_PUBLIC
or [r14 + rbx * 8 + PLACE_tiles + TILE_flags], r13w
1: KEYNUM guest
jc 8f
mov edi, eax
call player_here
jc 8f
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
jc 8f
mov edi, ebx
call tile_saved
call keep_now
mov edi, ebx
GO tile_wrench
6: BUBBLE vip_full, num LIST_MOST
jmp 8f
7: BUBBLE vip_listed
8: mov edi, ebx
call tile_saved
call keep_now
9: RET
END

FN vip_extra, r12
mov r12, rdi
mov eax, [r14 + PLACE_owner]
mov [r12 + 1], eax
add rdi, 9
mov rdx, [r14 + PLACE_notes + BUF_data]
add rdx, [r14 + PLACE_notes + BUF_used]
test rbp, rbp
cmovz rbp, rdx
mov rax, rbp
mov esi, ebx
call uids_at
mov rax, [rip + vip_from]
movzx esi, word ptr [r14 + PLACE_head + WORLDHEAD_lock_tile]
call uids_at
mov rax, rdi
sub rax, r12
sub eax, 9
shr eax, 2
mov [r12 + 5], eax
RET
END

FN vip_seek
movzx edi, word ptr [r14 + PLACE_head + WORLDHEAD_lock_tile]
call note_seek
mov [rip + vip_from], rax
RET
END

FN uids_at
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

FN pals_extra
mov eax, [r14 + PLACE_owner]
stosd
mov ecx, ebx
call tile_solid
setnc al
movzx eax, al
stosd
RET
END
