#include "core.inc"

FN player_at
imul r15d, ecx, PLAYER_SIZE
AT rax, players
add r15, rax
mov r14, [r15 + PLAYER_world]
RET
END

FN peer_of
imul eax, [r15 + PLAYER_index], PEER_UKURAN
mov rcx, [rip + host]
add rax, [rcx + HOST_peers]
RET
END

FN packet_open
xor eax, eax
mov [rsi + PAKET_referenceCount], rax
mov dword ptr [rsi + PAKET_flags], 5
lea rcx, [rsi + PACKET_BLOCK]
mov [rsi + PAKET_data], rcx
mov [rsi + PAKET_dataLength], rdx
mov [rsi + PAKET_freeCallback], rax
RET
END

FN packet_close
cmp qword ptr [rdi + PAKET_referenceCount], 0
jne 1f
C enet_packet_destroy
1: RET
END

FN peer_send, rbx, rbp
mov rbx, rdi
mov rbp, [rdx + PAKET_dataLength]
mov rcx, [rdi + PEER_host]
mov [rcx + HOST_maximumPacketSize], rbp
xor esi, esi
C enet_peer_send
mov rcx, [rbx + PEER_host]
mov qword ptr [rcx + HOST_maximumPacketSize], PACKET_LIMIT
test eax, eax
jns 1f
cmp dword ptr [rbx + PEER_state], PEER_READY
jne 1f
movzx eax, word ptr [rbx + PEER_incomingPeerID]
LOG warn, packet_unsent, num rbp, num rax
1: RET
END

FN out_begin
AT rdi, out
call head_begin
add rdi, 60
RET
END

FN head_begin
pxor xmm0, xmm0
movdqu [rdi], xmm0
movdqu [rdi + 16], xmm0
movdqu [rdi + 32], xmm0
movdqu [rdi + 44], xmm0
mov dword ptr [rdi], 4
mov [rdi + 4], al
RET
END

FN post_to
mov ecx, [rsi + PLAYER_index]
xor esi, esi
bts rsi, rcx
GO post
END

FN post_me
mov rsi, r15
GO post_to
END

FN post_world
mov rsi, [r14 + LIVE_present]
GO post
END

FN post_others
mov rsi, [r14 + LIVE_present]
mov ecx, [r15 + PLAYER_index]
btr rsi, rcx
GO post
END

FN seen_by
xor eax, eax
test dword ptr [r15 + PLAYER_status], STATUS_HIDDEN
jz 1f
cmp rdi, r15
je 1f
mov rax, [rdi + PLAYER_account]
mov al, [rax + ACCOUNT_role]
mov rcx, [r15 + PLAYER_account]
cmp [rcx + ACCOUNT_role], al
cmc
1: RET
END

FN witnesses, rdi, rbx, rbp
xor eax, eax
test r14, r14
jz 3f
mov rax, [r14 + LIVE_present]
test dword ptr [r15 + PLAYER_status], STATUS_HIDDEN
jz 3f
mov rbx, rax
mov rbp, rax
1: bsf rcx, rbx
jz 2f
btr rbx, rcx
imul edi, ecx, PLAYER_SIZE
AT rax, players
add rdi, rax
push rcx
call seen_by
pop rcx
jnc 1b
btr rbp, rcx
jmp 1b
2: mov rax, rbp
3: RET
END

FN open_count
xor eax, eax
AT rdx, players
1: bsf rcx, rdi
jz 2f
btr rdi, rcx
imul ecx, ecx, PLAYER_SIZE
test dword ptr [rdx + rcx + PLAYER_status], STATUS_HIDDEN
setz cl
movzx ecx, cl
add eax, ecx
jmp 1b
2: RET
END

FN post_seen
call witnesses
mov rsi, rax
GO post
END

FN post_peers
call witnesses
mov rsi, rax
mov ecx, [r15 + PLAYER_index]
btr rsi, rcx
GO post
END

FN post_all
mov rsi, [rip + online]
GO post
END

FN post, rbx, rbp, r12, r13, r14
mov r12, [rip + connected]
and r12, rsi
AT rbx, out
sub rdi, rbx
mov rbp, rdi
cmp rdi, OUT_SIZE
ja 9f
cmp dword ptr [rbx], 4
jne 1f
movzx ecx, byte ptr [rbx + 4]
mov eax, ITEM_PACKETS
bt eax, ecx
jnc 1f
cmp ecx, 0x0E
jne 5f
cmp dword ptr [rbx + 60 + HEAD_netid], 0
jge 1f
5: mov eax, [rbx + 60 + HEAD_id]
cmp eax, [rip + item_count]
jae 9f
1: AT r13, clients
AT r14, client_players
2: test r12, r12
jz 9f
mov rcx, [r14]
and rcx, r12
jz 4f
xor r12, rcx
cmp dword ptr [rbx], 4
jne 3f
movzx edx, byte ptr [rbx + 4]
lea eax, [rbp - 60]
test eax, eax
jz 3f
or byte ptr [rbx + 60 + HEAD_flags], FLAG_DATA
xor r8d, r8d
bt dword ptr [r13 + CLIENT_unsized], edx
cmovc eax, r8d
mov [rbx + 60 + HEAD_length], eax
3: mov rsi, rcx
call post_copy
4: add r13, CLIENT_SIZE
add r14, 8
AT rax, connected
cmp r14, rax
jb 2b
9: RET
END

FN post_copy, r12, r13
mov r12, rsi
lea rdi, [rbp + PACKET_BLOCK + 15]
call mem_new
jc 3f
mov r13, rax
mov rsi, rax
mov rdx, rbp
call packet_open
xor eax, eax
4: movdqu xmm0, [rbx + rax]
movdqu [r13 + rax + PACKET_BLOCK], xmm0
add rax, 16
cmp rax, rbp
jb 4b
1: bsf rcx, r12
jz 2f
btr r12, rcx
imul edi, ecx, PEER_UKURAN
mov rax, [rip + host]
add rdi, [rax + HOST_peers]
mov rdx, r13
call peer_send
jmp 1b
2: mov rdi, r13
GO packet_close
3: RET
END

FN text_out
AT rdi, out
mov dword ptr [rdi], 3
add rdi, 4
lea r8, [rdi + LINE_SIZE]
call fill
inc rdi
RET
END

FN send_text
call text_out
GO post_me
END

FN send_text_world
call text_out
GO post_world
END

.macro SAYS who, target
FN say_\who
push rdi
call variant
pop rsi
jc 1f
GO \target
1: RET
END
.endm

SAYS to, post_to
SAYS me, post_me
SAYS world, post_world
SAYS others, post_others
SAYS seen, post_seen
SAYS peers, post_peers
SAYS all, post_all
SAYS set, post

FN tell_me
call line
SAY me, console, str rax, big 0
RET
END

FN variant, rbx, rbp, r12, r13
mov rbx, rcx
mov eax, 1
call out_begin
or dword ptr [rdi + HEAD_netid], -1
lea r12, [rdi + OUT_SIZE - 128]
mov dword ptr [rdi], 0x020001
add rdi, 3
movzx ecx, byte ptr [rsi]
inc rsi
mov [rdi], ecx
add rdi, 4
rep movsb
mov rbp, rsi
AT r13, out + 60
xor edx, edx
1: movzx eax, byte ptr [rbp]
inc rbp
test al, al
jz 9f
mov r8, [rbx]
add rbx, 8
cmp al, '@'
je 6f
cmp al, '!'
je 7f
movzx ecx, byte ptr [r13]
inc byte ptr [r13]
mov [rdi], cl
add rdi, 2
cmp al, 't'
je 3f
cmp al, 's'
je 11f
mov [rdi], r8
cmp al, 'v'
je 5f
AT rsi, variant_kinds
2: cmp [rsi], al
je 2f
add rsi, 3
jmp 2b
2: mov cx, [rsi + 1]
mov [rdi - 1], cl
movzx ecx, ch
add rdi, rcx
jmp 1b
3: mov byte ptr [rdi - 1], 2
mov rsi, rdi
add rdi, 4
4: mov al, [r8]
inc r8
test al, al
jz 8f
cmp rdi, r12
jae 10f
stosb
jmp 4b
8: mov ecx, edi
sub ecx, esi
sub ecx, 4
mov [rsi], ecx
jmp 1b
5: mov byte ptr [rdi - 1], 4
mov eax, [rbx]
add rbx, 8
mov [rdi + 8], eax
add rdi, 12
jmp 1b
6: mov [r13 + HEAD_netid], r8d
jmp 1b
7: mov [r13 + HEAD_id], r8d
jmp 1b
11: mov byte ptr [rdi - 1], 2
mov ecx, [r8]
lea rax, [rdi + rcx + 4]
cmp rax, r12
ja 10f
mov rsi, r8
add ecx, 4
rep movsb
jmp 1b
9: clc
RET
10: stc
RET
END

CONST
variant_kinds:
.byte 'i', 9, 4
.byte 'u', 5, 4
.byte 'f', 1, 4
.byte 'p', 3, 8
.byte 'l', 10, 8

.macro VARIANT name, text, kinds
.globl v_\name
v_\name: .byte 9f - 8f
8: .ascii "\text"
9: .asciz "\kinds"
.endm
#include "variants.inc"

.globl out, players, client_players, connected, online
ZERO
.balign 64
out: .zero OUT_SIZE
players: .zero SLOTS * PLAYER_SIZE
client_players: .zero CLIENTS * 8
connected: .quad 0
online: .quad 0
