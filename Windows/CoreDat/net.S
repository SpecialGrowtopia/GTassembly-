#include "core.inc"

.equ ENET_VERSION, 0x10300
.equ HELLO, 1
.equ PACKETS_PER_SECOND, 120
.equ FLOODS_MOST, 5
.equ LOGIN_WAIT, 60000
.equ HELLO_WAIT, 15000
.equ IDLE_WAIT, 3000
.equ KNOCK_REST, 700
.equ LOOPBACK, 127
.equ WAIT_ANSWER, 10
.equ WAIT_PING, 250
.equ WAIT_NOBODY, 1000
.equ PEER_KNOCKING, 2

ROOM knock_at, SLOTS*8, 8

FN network_open, rbx, rbp
mov rbp, rsp
sub rsp, 64
mov edi, ENET_VERSION
mov rsi, rsp
AT rax, cb_mem_blank
mov [rsp], rax
AT rax, cb_mem_free
mov [rsp + 8], rax
and qword ptr [rsp + 16], 0
C enet_initialize_with_callbacks
neg eax
jc 8f
xor eax, eax
mov [rsp + 24], rax
mov [rsp + 32], rax
mov [rsp + 40], rax
inc dword ptr [rsp + 24]
mov eax, [rip + settings + SET_port]
mov [rsp + 28], ax
mov edi, 1
lea rsi, [rsp + 24]
mov edx, SLOTS
mov ecx, 2
xor r8d, r8d
xor r9d, r9d
C enet_host_create
mov rbx, rax
mov [rip + host], rax
cmp rax, 1
jb 8f
mov rax, [rip + enet_crc]
mov [rbx + HOST_checksum], rax
mov byte ptr [rbx + HOST_usingNewPacketForServer], 1
mov byte ptr [rbx + HOST_usingNewPacket], 0
mov qword ptr [rbx + HOST_maximumPacketSize], PACKET_LIMIT
mov qword ptr [rbx + HOST_maximumWaitingData], WAITING_LIMIT
AT rax, cb_on_datagram
mov [rbx + HOST_intercept], rax
mov rdi, rbx
C enet_host_compress_with_range_coder
mov rdi, [rbx + HOST_socket]
mov esi, 3
mov edx, 0x100000
C enet_socket_set_option
mov rdi, [rbx + HOST_socket]
mov esi, 4
mov edx, 0x100000
C enet_socket_set_option
AT rdi, game_inbox + INBOX_bell
mov rsi, [rbx + HOST_socket]
call bell_watch
jc 8f
LOG info, network_ready, str [rip+settings+SET_address], num [rip+settings+SET_port]
mov rsp, rbp
clc
RET
8: LOG error, network_failed, num [rip+settings+SET_port]
mov rsp, rbp
stc
RET
END

FN network_close, rbx, rbp
mov rbx, [rip + connected]
1: bsf rcx, rbx
jz 2f
btr rbx, rcx
call player_at
call player_drop
jmp 1b
2: call clock_us
mov ebx, [rip + stopping]
imul rbx, rbx, -1200000
lea rbx, [rbx + rax + 2700000]
3: call network_poll
call network_wait
cmp eax, WAIT_NOBODY
je 4f
mov edi, 5
call sleep_ms
call clock_us
cmp rax, rbx
jb 3b
4: mov rdi, [rip + host]
C enet_host_destroy
clc
RET
END

FN network_poll, rbx
mov ebx, 1024
1: mov rdi, [rip + host]
AT rsi, event
xor edx, edx
C enet_host_service
test eax, eax
jle 9f
mov rax, [rip + event + EVENT_peer]
movzx ecx, word ptr [rax + PEER_incomingPeerID]
call player_at
mov eax, [rip + event + EVENT_type]
cmp eax, 2
jb 2f
je 3f
mov rax, [rip + event + EVENT_packet]
mov rsi, [rax + PAKET_data]
mov edx, [rax + PAKET_dataLength]
cmp byte ptr [rip + event + EVENT_channelID], 0
jne 4f
call on_packet
4: mov rdi, [rip + event + EVENT_packet]
C enet_packet_destroy
jmp 5f
2: mov [r15 + PLAYER_index], ecx
call on_connect
jmp 5f
3: call on_leave
5: dec ebx
jnz 1b
9: RET
END

FN network_wait
mov rdx, [rip + host]
mov ecx, [rdx + HOST_peerCount]
mov rdx, [rdx + HOST_peers]
mov eax, WAIT_NOBODY
1: cmp dword ptr [rdx + PEER_state], 0
je 2f
mov eax, WAIT_PING
lea rsi, [rdx + PEER_sentReliableCommands]
cmp [rsi], rsi
jne 3f
2: add rdx, PEER_UKURAN
dec ecx
jnz 1b
RET
3: mov eax, WAIT_ANSWER
RET
END

CALLBACK on_datagram
FN on_datagram, rbx
mov rbx, rdi
xor eax, eax
cmp qword ptr [rbx + HOST_receivedDataLength], 8
jb 9f
mov rdx, [rbx + HOST_receivedData]
mov cx, [rdx + 6]
and cx, 0xff0f
cmp cx, 0xff0f
je 1f
#ifdef PEER_nonce
rol cx, 8
movzx edx, cx
cmp edx, [rbx + HOST_peerCount]
jae 9f
imul edx, edx, PEER_UKURAN
add rdx, [rbx + HOST_peers]
mov [rdx + PEER_nonce], ax
#endif
jmp 9f
1: inc eax
cmp dword ptr [rip + stopping], 0
jne 9f
dec eax
mov edi, [rbx + HOST_receivedAddress + ALAMAT_host]
call address_count
mov ecx, [rip + settings + SET_connections_per_address]
cmp ecx, eax
sbb eax, eax
neg eax
jnz 9f
call knock
xor eax, eax
9: RET
END

FN knock, rbx, rbp
mov rsi, [rip + host]
mov ecx, [rsi + HOST_peerCount]
mov rsi, [rsi + HOST_peers]
AT r8, knock_at
mov rdi, [rip + now_ms]
sub rdi, KNOCK_REST
xor ebx, ebx
xor edx, edx
1: mov eax, [rsi + PEER_state]
test eax, eax
jz 3f
cmp eax, PEER_KNOCKING
jne 2f
cmp [r8 + rdx * 8], rdi
jae 2f
mov rdi, [r8 + rdx * 8]
mov rbx, rsi
mov ebp, edx
2: add rsi, PEER_UKURAN
inc edx
dec ecx
jnz 1b
test rbx, rbx
jz 4f
mov rdi, rbx
C enet_peer_reset
AT r8, knock_at
mov edx, ebp
3: mov rax, [rip + now_ms]
mov [r8 + rdx * 8], rax
4: RET
END

FN address_count
cmp dil, LOOPBACK
mov eax, 0
je 9f
mov rsi, [rip + host]
mov ecx, [rsi + HOST_peerCount]
mov rsi, [rsi + HOST_peers]
1: cmp dword ptr [rsi + PEER_state], 0
je 2f
cmp [rsi + PEER_address + ALAMAT_host], edi
jne 2f
inc eax
2: add rsi, PEER_UKURAN
dec ecx
jnz 1b
9: RET
END

FN on_connect, rbx
mov ebx, [r15 + PLAYER_index]
mov rdi, r15
mov ecx, PLAYER_SIZE / 8
xor eax, eax
rep stosq
mov [r15 + PLAYER_index], ebx
xor r14d, r14d
call player_renew
mov rax, [rip + now_ms]
mov [r15 + PLAYER_since], rax
call peer_of
mov rbx, rax
mov eax, [rbx + PEER_address + ALAMAT_host]
mov [r15 + PLAYER_address], eax
mov rdi, rbx
mov esi, 32
mov edx, 8000
mov ecx, 20000
C enet_peer_timeout
mov ecx, [r15 + PLAYER_index]
bts qword ptr [rip + connected], rcx
bts qword ptr [rip + client_players], rcx
mov dword ptr [r15 + PLAYER_state], ON_REFUSED
AT rbx, login_server_full
popcnt rax, [rip + connected]
cmp rax, [rip + settings + SET_players]
jbe 2f
call idle_drop
test eax, eax
jz 1f
2: AT rbx, login_too_many_connections
mov edi, [r15 + PLAYER_address]
call address_count
cmp eax, [rip + settings + SET_connections_per_address]
ja 1f
mov dword ptr [r15 + PLAYER_state], ON_NEW
AT rdi, out
mov dword ptr [rdi], HELLO
add rdi, 4
GO post_me
1: call logon_refuse
GO player_disconnect
END

FN idle_drop, rbx
xor ebx, ebx
EACH qword ptr [rip + connected]
cmp dword ptr [r15 + PLAYER_state], ON_NEW
jne 1f
mov rax, [rip + now_ms]
sub rax, [r15 + PLAYER_since]
cmp rax, IDLE_WAIT
jb 1f
inc ebx
call player_drop
1: ENDEACH
mov eax, ebx
RET
END

FN logon_refuse
RAW raw_line, str rbx
RAW raw_fail
RET
END

FN player_disconnect
call peer_of
mov rdi, rax
xor esi, esi
C enet_peer_disconnect_later
RET
END

FN on_leave
call player_forget
mov ecx, [r15 + PLAYER_index]
btr qword ptr [rip + connected], rcx
mov eax, [r15 + PLAYER_client]
AT rdx, client_players
btr qword ptr [rdx + rax * 8], rcx
and dword ptr [r15 + PLAYER_state], 0
RET
END

FN player_renew
inc dword ptr [rip + serials]
mov eax, [rip + serials]
mov [r15 + PLAYER_serial], eax
RET
END

FN player_find
mov rdx, [rip + online]
1: bsf rcx, rdx
stc
jz 9f
btr rdx, rcx
imul eax, ecx, PLAYER_SIZE
AT rsi, players
add rax, rsi
mov rsi, [rax + PLAYER_account]
cmp [rsi + ACCOUNT_id], edi
jne 1b
9: RET
END

FN player_here
mov rdx, [r14 + LIVE_present]
1: bsf rcx, rdx
stc
jz 9f
btr rdx, rcx
imul eax, ecx, PLAYER_SIZE
AT rsi, players
add rax, rsi
cmp [rax + PLAYER_netid], edi
jne 1b
push rax
push r15
mov rdi, r15
mov r15, rax
call seen_by
pop r15
pop rax
9: RET
END

FN player_forget, rbx
call player_renew
call shelf_forget
mov ecx, [r15 + PLAYER_index]
btr qword ptr [rip + online], rcx
jnc 2f
AT rbx, leave_steps
1: cmp dword ptr [rbx], 0
je 2f
FOLLOW rbx
call guarded
add rbx, 4
jmp 1b
2: mov dword ptr [r15 + PLAYER_state], ON_REFUSED
RET
END

FN player_drop
call player_forget
GO player_disconnect
END

FN player_quit
GO player_drop
END

FN client_set
mov ecx, [r15 + PLAYER_index]
AT rdx, client_players
mov esi, [r15 + PLAYER_client]
btr qword ptr [rdx + rsi * 8], rcx
mov [r15 + PLAYER_client], eax
bts qword ptr [rdx + rax * 8], rcx
RET
END

FN client_of
imul eax, [r15 + PLAYER_client], CLIENT_SIZE
AT rcx, clients
add rax, rcx
RET
END

FN logon_accept, rbx
mov ecx, [r15 + PLAYER_index]
bts qword ptr [rip + online], rcx
mov dword ptr [r15 + PLAYER_state], ON_MENU
SAY me, privacy, big 18, big 1, big 0, big 1
call client_of
mov rbx, rax
mov rsi, [rbx + CLIENT_features]
LINE , big [rbx+CLIENT_protocol], num [rip+holiday_client], str [rip+holiday_theme], str [rbx+CLIENT_buttons]
mov rsi, [rbx + CLIENT_accept]
CALL_WITH say_me, , big [rip+items_hash], str [rbx+CLIENT_cache_host], str [rbx+CLIENT_cache_path], str [rbx+CLIENT_blocked], str rax
RET
END

FN flood_check
mov rax, [rip + now_ms]
sub rax, [r15 + PLAYER_second]
cmp rax, 1000
jb 1f
add [r15 + PLAYER_second], rax
and dword ptr [r15 + PLAYER_heard], 0
1: inc dword ptr [r15 + PLAYER_heard]
mov eax, [r15 + PLAYER_heard]
cmp eax, PACKETS_PER_SECOND + 1
cmc
jnc 2f
jne 3f
mov edi, CHEAT_flood
call suspect
inc dword ptr [r15 + PLAYER_floods]
cmp dword ptr [r15 + PLAYER_floods], FLOODS_MOST
jb 3f
TELL system_kicked_flood
call player_drop
3: stc
2: RET
END

FN players_check, rbx
mov rbx, [rip + connected]
1: bsf rcx, rbx
jz 9f
btr rbx, rcx
call player_at
test dword ptr [r15 + PLAYER_state], ON_IN
jz 2f
call alive_check
jmp 1b
2: mov rax, [rip + now_ms]
sub rax, [r15 + PLAYER_since]
mov ecx, LOGIN_WAIT
mov edx, HELLO_WAIT
cmp dword ptr [r15 + PLAYER_state], ON_NEW
cmove ecx, edx
cmp rax, rcx
jb 1b
call player_drop
jmp 1b
9: RET
END

CONST
.balign 4
leave_steps:
#include "tables/leave.inc"
.long 0

DATA
.balign 8
enet_crc: .quad enet_crc32
.globl host, event

ZERO
.balign 8
host: .quad 0
event: .zero 32
serials: .long 0
