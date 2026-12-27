#include "core.inc"

FN note_seek
mov rax, [r14 + PLACE_notes + BUF_data]
mov rdx, [r14 + PLACE_notes + BUF_used]
add rdx, rax
1: cmp rax, rdx
jae 2f
cmp [rax + NOTE_tile], di
jae 2f
movzx ecx, word ptr [rax + NOTE_size]
add rax, rcx
jmp 1b
2: RET
END

FN note_own, rax, rcx, rsi, rdi
mov esi, edx
mov edi, ebx
mov rdx, [r14 + PLACE_notes + BUF_data]
add rdx, [r14 + PLACE_notes + BUF_used]
mov rax, rbp
call note_same
mov ebp, 0
cmovnc rbp, rax
test rbp, rbp
RET
END

FN note_get
call note_seek
GO note_same
END

FN note_same
1: cmp rax, rdx
jae 3f
cmp [rax + NOTE_tile], di
jne 3f
cmp [rax + NOTE_kind], sil
je 2f
movzx ecx, word ptr [rax + NOTE_size]
add rax, rcx
jmp 1b
3: stc
2: RET
END

FN note_person
call note_seek
1: cmp rax, rdx
jae 3f
cmp [rax + NOTE_tile], di
jne 3f
cmp byte ptr [rax + NOTE_kind], NOTE_PERSON
jne 2f
cmp [rax + PERSONNOTE_uid], esi
je 4f
2: movzx ecx, word ptr [rax + NOTE_size]
add rax, rcx
jmp 1b
3: stc
4: RET
END

FN note_people
call note_seek
xor r8d, r8d
1: cmp rax, rdx
jae 3f
cmp [rax + NOTE_tile], di
jne 3f
cmp byte ptr [rax + NOTE_kind], NOTE_PERSON
jne 2f
inc r8d
2: movzx ecx, word ptr [rax + NOTE_size]
add rax, rcx
jmp 1b
3: mov eax, r8d
RET
END

FN note_room
lea esi, [rdx + NOTE_SIZE]
lea rdi, [r14 + PLACE_notes]
mov eax, NOTES_MOST
cmp rax, [rdi + BUF_used]
jb 1f
GO buf_room
1: RET
END

FN note_add, rbx, rbp, r12, r13
mov ebp, edi
mov r12d, esi
lea ebx, [rdx + NOTE_SIZE]
call note_room
jc 1f
lea edi, [rbp + 1]
call note_seek
mov r13, rax
lea rdi, [rax + rbx]
mov rsi, rax
sub rdx, rax
C memmove
add [r14 + PLACE_notes + BUF_used], rbx
mov [r13 + NOTE_tile], bp
mov [r13 + NOTE_size], bx
mov [r13 + NOTE_kind], r12d
lea rdi, [r13 + NOTE_SIZE]
mov rdx, rdi
lea ecx, [rbx - NOTE_SIZE]
xor eax, eax
rep stosb
mov rax, rdx
clc
1: RET
END

FN note_mine, rbx, rbp
mov rbx, [r15 + PLAYER_account]
mov ebp, edx
movzx eax, byte ptr [rbx + ACCOUNT_name_size]
add edx, eax
call note_add
jc 1f
mov ecx, [rbx + ACCOUNT_id]
mov [rax], ecx
lea rdi, [rax + rbp]
lea rsi, [rbx + ACCOUNT_name]
movzx ecx, byte ptr [rbx + ACCOUNT_name_size]
rep movsb
clc
1: RET
END

FN note_cut
movzx eax, word ptr [rdi + NOTE_size]
lea rsi, [rdi + rax]
mov rdx, [r14 + PLACE_notes + BUF_data]
add rdx, [r14 + PLACE_notes + BUF_used]
sub rdx, rsi
sub [r14 + PLACE_notes + BUF_used], rax
C memmove
RET
END

FN note_put, rbx, rbp, r12
mov ebx, edi
mov ebp, esi
mov r12d, edx
call note_room
jc 2f
mov edi, ebx
mov esi, ebp
call note_get
jc 1f
mov rdi, rax
call note_cut
1: mov edi, ebx
mov esi, ebp
mov edx, r12d
GO note_add
2: RET
END

FN note_clear, rbx, rbp
mov ebx, edi
call note_seek
mov rbp, rax
1: mov rdx, [r14 + PLACE_notes + BUF_data]
add rdx, [r14 + PLACE_notes + BUF_used]
cmp rbp, rdx
jae 3f
cmp [rbp + NOTE_tile], bx
jne 3f
cmp byte ptr [rbp + NOTE_kind], NOTE_OWED
jne 2f
movzx eax, word ptr [rbp + NOTE_size]
add rbp, rax
jmp 1b
2: mov rdi, rbp
call note_cut
jmp 1b
3: RET
END

FN note_order, rbx
mov rbx, rsi
lea r9, [r14 + LIVE_hits]
mov r8, rsi
add r8, rdx
1: cmp rsi, r8
jae 2f
movzx ecx, word ptr [rsi + NOTE_tile]
movzx eax, word ptr [rsi + NOTE_size]
add [r9 + rcx * 4], eax
add rsi, rax
jmp 1b
2: xor ecx, ecx
xor eax, eax
3: mov edx, [r9 + rcx * 4]
mov [r9 + rcx * 4], eax
add eax, edx
inc ecx
cmp ecx, [r14 + PLACE_count]
jb 3b
mov r10, [r14 + PLACE_notes + BUF_data]
mov rsi, rbx
4: cmp rsi, r8
jae 5f
movzx edx, word ptr [rsi + NOTE_tile]
mov edi, [r9 + rdx * 4]
movzx ecx, word ptr [rsi + NOTE_size]
add [r9 + rdx * 4], ecx
add rdi, r10
rep movsb
jmp 4b
5: mov rdi, r9
mov ecx, [r14 + PLACE_count]
xor eax, eax
rep stosd
RET
END
