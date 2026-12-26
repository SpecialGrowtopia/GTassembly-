.equ READ_EVENT, 0x300
.equ WRITE_EVENT, 0x10
.equ OPTION_LEVEL, 0xffff
.equ OPTION_LINGER, 0x80
.equ OPTION_CLAIM, -5
.equ OPTION_BOTH, 27
.equ FAMILY6, 23
STRUCT WATCH
F handle, 8
F events, 2
F found, 2
F spare
ENDS
.macro POLL
C WSAPoll
.endm
.macro HANG_UP
C closesocket
.endm
.macro ACCEPT
C accept
.endm
.macro SOCKET
mov esi, 1
xor edx, edx
C socket
push rax
push 1
mov rdi, rax
mov esi, 0x8004667E
mov rdx, rsp
C ioctlsocket
pop rcx
pop rax
.endm
.macro BELL_WATCH
or rax, -1
.endm
.macro TRIM
.endm

.equ HTTPS_MOST, 4096
.equ REQUEST_LIMIT, 8192
.equ REPLY_LIMIT, 11264
.equ LIFE, 10000
.equ LINGER_LIFE, 2000
.equ LINGER_BYTES, 65536
.equ GRACE, 1000
.equ SETTLED, 1000
.equ FULL_WAIT, 50
.equ BURST_MS, 6300
.equ EACH_MS, 100
.equ VISITORS, 1024

.equ CONN_GREET, 0
.equ CONN_READ, 1
.equ CONN_SEND, 2
.equ CONN_LINGER, 3

.equ ROUTE_BODY, 1

STRUCT CONN
F ssl, 8
F socket, 8
F visitor, 8
F born, 8
F deadline, 8
F state
F events
F used
F place
F continued
F found
F data, REPLY_LIMIT
ENDS
