.equ READ_EVENT, 1
.equ WRITE_EVENT, 4
.equ OPTION_LEVEL, 1
.equ OPTION_LINGER, 13
.equ OPTION_CLAIM, 2
.equ OPTION_BOTH, 26
.equ FAMILY6, 10
STRUCT WATCH
F handle
F events, 2
F found, 2
ENDS
.macro POLL
C poll
.endm
.macro HANG_UP
C close
.endm
.macro ACCEPT
mov ecx, 0x80800
C accept4
cdqe
.endm
.macro SOCKET
mov esi, 0x80801
xor edx, edx
C socket
cdqe
.endm
.macro TRIM
xor edi, edi
C malloc_trim
.endm
.macro BELL_WATCH
mov eax, [rip + https_inbox + INBOX_bell + BELL_handle]
.endm

.equ HTTPS_MOST, 4096
.equ REQUEST_LIMIT, 8192
.equ REPLY_LIMIT, 16384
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
