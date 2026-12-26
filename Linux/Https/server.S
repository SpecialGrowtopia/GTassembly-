#include "core.inc"
#include "https.inc"

INBOX https_inbox, 1
WORKER https_worker, https_inbox, https_open, https_round, https_close

ROOM https_conns, HTTPS_MOST*8
ROOM https_watches, (HTTPS_MOST+2)*WATCH_SIZE
ROOM https_visitors, VISITORS*16
ROOM https_trash, 8192
ROOM https_now, 8, 8
ROOM https_socket, 8, 8
ROOM https_tls, 8, 8
ROOM https_count, 4, 4
ROOM https_dirty, 4, 4

CONST
.balign 4
tls_controls: .long 123, 0x303, 33, 0x13, 44, 0
tls_controls_end:

FN https_start
cmp qword ptr [rip + settings + SET_https_port], 0
je 1f
AT rdi, https_worker
GO worker_start
1: RET
END

FN https_stop
cmp qword ptr [rip + settings + SET_https_port], 0
je 1f
AT rdi, https_worker
mov esi, 3 * GRACE
call worker_stop
clc
1: RET
END

FN https_open, rbx, rbp
C TLS_server_method
mov rdi, rax
C SSL_CTX_new
mov [rip + https_tls], rax
mov rbx, rax
cmp rax, 1
jb 9f
AT rbp, tls_controls
1: mov rdi, rbx
mov esi, [rbp]
mov edx, [rbp + 4]
xor ecx, ecx
C SSL_CTX_ctrl
add rbp, 8
AT rax, tls_controls_end
cmp rbp, rax
jb 1b
mov rdi, rbx
mov esi, 0x40020080
C SSL_CTX_set_options
mov rdi, rbx
mov esi, 3600
C SSL_CTX_set_timeout
mov rdi, rbx
AT rsi, https_now
C SSL_CTX_set_default_passwd_cb_userdata
mov rdi, rbx
mov rsi, [rip + settings + SET_certificate]
C SSL_CTX_use_certificate_chain_file
cmp eax, 1
jne 8f
mov rdi, rbx
mov rsi, [rip + settings + SET_certificate_key]
mov edx, 1
C SSL_CTX_use_PrivateKey_file
cmp eax, 1
jne 8f
mov rdi, rbx
C SSL_CTX_check_private_key
cmp eax, 1
jne 8f
mov rdi, rbx
C SSL_CTX_get0_certificate
mov rdi, rax
C X509_get0_notAfter
push 0
mov rdi, rsp
lea rsi, [rsp + 4]
xor edx, edx
mov rcx, rax
C ASN1_TIME_diff
pop rax
cdqe
cmp eax, 14
jge 2f
LOG warn, https_old, num rax
2: call https_listen
jc 7f
call answers_open
LOG info, https_ready, num [rip+settings+SET_https_port]
clc
RET
7: LOG error, https_failed, num [rip+settings+SET_https_port]
stc
RET
8: C ERR_get_error
mov rdi, rax
AT rsi, https_trash
mov edx, 256
C ERR_error_string_n
LOG error, https_certificate, str [rip+settings+SET_certificate], str [rip+settings+SET_certificate_key], at https_trash
9: stc
RET
END

FN https_listen, rbx, rbp, r12
mov rbp, rsp
sub rsp, 32
mov r12d, FAMILY6
1: mov edi, r12d
SOCKET
mov rbx, rax
test rax, rax
js 4f
push 1
mov rdi, rbx
mov esi, OPTION_LEVEL
mov edx, OPTION_CLAIM
mov rcx, rsp
mov r8d, 4
C setsockopt
and dword ptr [rsp], 0
mov rdi, rbx
mov esi, 41
mov edx, OPTION_BOTH
mov rcx, rsp
mov r8d, 4
C setsockopt
pop rax
pxor xmm0, xmm0
movups [rsp], xmm0
movups [rsp + 16], xmm0
mov eax, [rip + settings + SET_https_port]
xchg al, ah
shl eax, 16
mov ax, r12w
mov [rsp], eax
mov rsi, [rip + settings + SET_https_address]
cmp byte ptr [rsi], 0
je 2f
mov edi, r12d
lea rdx, [rsp + 4]
lea rax, [rsp + 8]
cmp edi, 2
cmovne rdx, rax
C inet_pton
dec eax
jnz 3f
2: mov rdi, rbx
mov rsi, rsp
mov edx, 28
C bind
test eax, eax
jnz 3f
mov rdi, rbx
mov esi, 512
C listen
test eax, eax
jnz 3f
mov [rip + https_socket], rbx
mov rsp, rbp
clc
RET
3: mov rdi, rbx
HANG_UP
4: sub r12d, 2
mov r12d, 2
ja 1b
mov rsp, rbp
stc
RET
END

FN https_round, rbx, rbp, r12, r13
call time_ms
mov [rip + https_now], rax
mov r13d, 1000
mov ebp, [rip + https_count]
AT r12, https_watches
1: dec ebp
js 3f
call conn_at
mov rax, [rbx + CONN_deadline]
sub rax, [rip + https_now]
jg 2f
call conn_close
xor r13d, r13d
jmp 1b
2: cmp rax, r13
cmovb r13, rax
jmp 1b
3: call conn_victim
mov eax, READ_EVENT
jnc 10f
xor eax, eax
mov ecx, FULL_WAIT
cmp r13d, ecx
cmova r13d, ecx
10: mov rcx, [rip + https_socket]
mov [r12], rcx
mov [r12 + WATCH_events], eax
BELL_WATCH
mov [r12 + WATCH_SIZE], rax
mov dword ptr [r12 + WATCH_SIZE + WATCH_events], READ_EVENT
4: inc ebp
cmp ebp, [rip + https_count]
jae 5f
call conn_at
mov rax, [rbx + CONN_socket]
mov ecx, [rbx + CONN_events]
mov [rdx + WATCH_handle], rax
mov [rdx + WATCH_events], ecx
jmp 4b
5: mov rdi, r12
lea esi, [rbp + 2]
mov edx, r13d
POLL
test eax, eax
jle 12f
6: dec ebp
js 7f
call conn_at
movzx edi, word ptr [rdx + WATCH_found]
test edi, edi
jz 6b
call conn_step
jmp 6b
7: cmp word ptr [r12 + WATCH_found], 0
je 9f
mov r13d, 64
8: call conn_accept
jc 11f
dec r13d
jnz 8b
jmp 9f
11: cmp r13d, 64
jne 9f
mov edi, 10
call sleep_ms
jmp 9f
12: xor ecx, ecx
or ebp, ebp
jnz 9f
xchg ecx, [rip + https_dirty]
jecxz 9f
TRIM
9: xor eax, eax
RET
END

FN conn_at
AT rax, https_conns
mov rbx, [rax + rbp * 8]
lea edx, [rbp + 2]
imul edx, edx, WATCH_SIZE
AT rax, https_watches
add rdx, rax
RET
END

FN conn_victim
mov ecx, [rip + https_count]
cmp ecx, [rip + settings + SET_https_connections]
cmc
jnc 4f
AT rsi, https_conns
or r8, -1
1: dec ecx
js 3f
mov rdx, [rsi + rcx * 8]
mov rdx, [rdx + CONN_born]
cmp rdx, r8
jae 1b
mov r8, rdx
mov r9d, ecx
jmp 1b
3: mov rax, [rip + https_now]
sub rax, r8
cmp rax, SETTLED
mov eax, r9d
4: RET
END

FN conn_close
mov rdi, [rbx + CONN_ssl]
C SSL_free
mov rdi, [rbx + CONN_socket]
HANG_UP
mov rdi, rbx
C free
mov [rip + https_dirty], ebx
dec dword ptr [rip + https_count]
mov ecx, [rip + https_count]
AT rax, https_conns
mov rdx, [rax + rcx * 8]
mov [rax + rbp * 8], rdx
RET
END

FN visitor_take
mov rax, rdi
movabs rcx, 0x9E3779B97F4A7C15
imul rax, rcx
shr rax, 56
shl eax, 6
AT rsi, https_visitors
add rsi, rax
mov ecx, 4
mov rax, [rip + https_now]
or r8, -1
1: mov rdx, [rsi + 8]
cmp [rsi], rdi
je 3f
cmp rdx, r8
jae 2f
mov r8, rdx
mov r9, rsi
2: add rsi, 16
dec ecx
jnz 1b
mov rsi, r9
mov [rsi], rdi
xor edx, edx
3: cmp rdx, rax
cmovb rdx, rax
sub rax, rdx
add rax, BURST_MS
js 4f
add rdx, EACH_MS
mov [rsi + 8], rdx
clc
RET
4: stc
RET
END

FN conn_accept, rbx, rbp, r12, r13
mov rbp, rsp
sub rsp, 40
mov dword ptr [rsp + 32], 28
call conn_victim
jc 9f
mov rdi, [rip + https_socket]
mov rsi, rsp
lea rdx, [rsp + 32]
ACCEPT
mov r12, rax
add rax, 1
jc 9f
mov r13d, [rsp + 4]
cmp word ptr [rsp], 2
je 1f
mov r13, [rsp + 8]
test r13, r13
jnz 1f
cmp dword ptr [rsp + 16], 0xffff0000
jne 1f
mov r13d, [rsp + 20]
1: mov eax, [rip + settings + SET_https_per_address]
AT rsi, https_conns
mov ecx, [rip + https_count]
xor r9d, r9d
2: dec ecx
js 4f
mov rdx, [rsi + rcx * 8]
cmp [rdx + CONN_visitor], r13
jne 2b
inc r9d
jmp 2b
4: test eax, eax
jz 5f
cmp r9d, eax
jae 8f
mov rdi, r13
call visitor_take
jc 8f
5: mov eax, [rip + https_count]
cmp eax, [rip + settings + SET_https_connections]
jb 6f
push rbp
call conn_victim
mov ebp, eax
call conn_at
call conn_close
pop rbp
6: mov edi, CONN_SIZE
C malloc
mov rbx, rax
test rax, rax
jz 8f
mov rdi, rax
mov ecx, CONN_data / 8
xor eax, eax
rep stosq
mov rdi, [rip + https_tls]
C SSL_new
mov [rbx + CONN_ssl], rax
test rax, rax
jz 7f
mov rdi, rax
mov esi, r12d
C SSL_set_fd
mov rdi, [rbx + CONN_ssl]
C SSL_set_accept_state
mov [rbx + CONN_socket], r12
mov [rbx + CONN_visitor], r13
mov rax, [rip + https_now]
mov [rbx + CONN_born], rax
add rax, LIFE
mov [rbx + CONN_deadline], rax
mov ecx, [rip + https_count]
inc dword ptr [rip + https_count]
AT rax, https_conns
mov [rax + rcx * 8], rbx
push rbp
mov ebp, ecx
xor edi, edi
call conn_step
pop rbp
mov rsp, rbp
clc
RET
7: mov rdi, rbx
C free
8: push 1
mov rdi, r12
mov esi, OPTION_LEVEL
mov edx, OPTION_LINGER
mov rcx, rsp
mov r8d, 8
C setsockopt
mov rdi, r12
HANG_UP
mov rsp, rbp
clc
RET
9: mov rsp, rbp
stc
RET
END

FN conn_step
mov [rbx + CONN_found], edi
C ERR_clear_error
mov eax, [rbx + CONN_state]
cmp eax, CONN_READ
jb 1f
je 2f
cmp eax, CONN_SEND
je 3f
test dword ptr [rbx + CONN_found], READ_EVENT
jz conn_close
mov rdi, [rbx + CONN_socket]
AT rsi, https_trash
mov edx, 8192
xor ecx, ecx
C recv
test eax, eax
jle conn_close
add [rbx + CONN_place], eax
cmp dword ptr [rbx + CONN_place], LINGER_BYTES
ja conn_close
RET
1: mov rdi, [rbx + CONN_ssl]
C SSL_do_handshake
cmp eax, 1
jne 5f
mov dword ptr [rbx + CONN_state], CONN_READ
2: mov ecx, [rbx + CONN_used]
mov edx, REQUEST_LIMIT
sub edx, ecx
lea rsi, [rbx + rcx + CONN_data]
mov rdi, [rbx + CONN_ssl]
C SSL_read
test eax, eax
jle 5f
add [rbx + CONN_used], eax
call request_read
jc 2b
and dword ptr [rbx + CONN_place], 0
mov dword ptr [rbx + CONN_state], CONN_SEND
3: mov ecx, [rbx + CONN_place]
mov edx, [rbx + CONN_used]
sub edx, ecx
lea rsi, [rbx + rcx + CONN_data]
mov rdi, [rbx + CONN_ssl]
C SSL_write
test eax, eax
jle 5f
add [rbx + CONN_place], eax
mov eax, [rbx + CONN_place]
cmp eax, [rbx + CONN_used]
jb 3b
mov rdi, [rbx + CONN_ssl]
C SSL_shutdown
mov rdi, [rbx + CONN_socket]
mov esi, 1
C shutdown
and dword ptr [rbx + CONN_place], 0
mov dword ptr [rbx + CONN_state], CONN_LINGER
mov dword ptr [rbx + CONN_events], READ_EVENT
mov rax, [rip + https_now]
add rax, LINGER_LIFE
mov [rbx + CONN_deadline], rax
RET
5: mov rdi, [rbx + CONN_ssl]
mov esi, eax
C SSL_get_error
mov ecx, READ_EVENT
cmp eax, 2
je 6f
mov ecx, WRITE_EVENT
cmp eax, 3
jne conn_close
6: mov [rbx + CONN_events], ecx
RET
END

FN https_close, rbx, rbp
mov rdi, [rip + https_socket]
HANG_UP
or qword ptr [rip + https_socket], -1
call time_ms
lea rcx, [rax + GRACE]
mov ebp, [rip + https_count]
1: dec ebp
js 2f
call conn_at
cmp [rbx + CONN_deadline], rcx
jbe 1b
mov [rbx + CONN_deadline], rcx
jmp 1b
2: cmp dword ptr [rip + https_count], 0
je 3f
call https_round
jmp 2b
3: mov rdi, [rip + https_tls]
C SSL_CTX_free
RET
END
