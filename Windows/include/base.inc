.intel_syntax noprefix

#include "windows.inc"

.macro CODE
.text
.endm
.macro DATA
.data
.endm
.macro ZERO
.bss
.endm

.macro ENTRY name
.globl \name
FUNCTION \name
\name:
.endm

.macro RESTORE first, rest:vararg
.ifnb \rest
RESTORE \rest
.endif
.ifnb \first
pop \first
.endif
.endm

.macro FN name, saved:vararg
CODE
ENTRY \name
.irp r, \saved
.ifnb \r
push \r
.endif
.endr
.macro RET
RESTORE \saved
.byte 0xc3
.endm
.macro GO target
RESTORE \saved
jmp \target
.endm
.macro END
.purgem RET
.purgem GO
.purgem END
.endm
.endm

.macro BACK
.byte 0xc3
.endm

.macro AT register, label:vararg
lea \register, [rip + \label]
.endm

.macro C name
call c_\name
.ifndef c_\name
BRIDGE \name
CODE
.endif
.endm

.macro STRUCT name, start=0
.set at, \start
.macro F field, size:vararg
.set \name\()_\field, at
.ifb \size
.set at, at + 4
.else
.set at, at + (\size)
.endif
.endm
.macro ENDS
.set \name\()_SIZE, at
.purgem F
.purgem ENDS
.endm
.endm

.macro ROOM name, size, align=16
ZERO
.balign \align
.globl \name
\name: .zero \size
CODE
.endm

.macro TEXT name, value:vararg
.globl \name
\name: .asciz \value
.endm

.macro LETTERS code, letters
.set letter, \code
.irpc c, \letters
.set letter_\c, letter
.set letter, letter + 1
.endr
.endm
LETTERS 48, 0123456789
LETTERS 65, ABCDEFGHIJKLMNOPQRSTUVWXYZ
LETTERS 95, _
LETTERS 97, abcdefghijklmnopqrstuvwxyz

.macro HASH text
.set hash, 0x811c9dc5
.irpc c, \text
.set hash, ((hash ^ letter_\c) * 0x01000193) & 0xffffffff
.endr
.long hash
.endm

.macro LINK target
.long \target - .
.endm

.macro FOLLOW register
.ifc \register,rax
.error "FOLLOW needs a register other than rax"
.endif
movsxd rax, dword ptr [\register]
add rax, \register
.endm
