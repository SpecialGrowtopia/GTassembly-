STRUCT JOB
F next, 8
F work, 8
F done, 8
F home, 8
F player, 8
F serial
F status
F size
F born
F note, 8
F data, 0
ENDS

STRUCT BELL
F handle, 8
F watch, 8
ENDS

STRUCT INBOX
F head, 8
F count
F limit
F bell, BELL_SIZE
ENDS

STRUCT WORKER
F inbox, 8
F open, 8
F idle, 8
F close, 8
F bell, BELL_SIZE
F failed
F stopping
ENDS

.macro INBOX name, limit
DATA
.balign 16
.globl \name
\name: .quad 0
.long 0, \limit
.zero BELL_SIZE
CODE
.endm

.macro WORKER name, inbox, open=0, idle=0, close=0
DATA
.balign 16
.globl \name
\name: .quad \inbox, \open, \idle, \close
.zero WORKER_SIZE - 32
CODE
.endm
