.section .note.GNU-stack, "", @progbits
.set O_APPEND_LOG, 0x80441

.macro CONST
.section .rodata
.endm

.macro FUNCTION name
.type \name, @function
.endm

.macro BRIDGE name
.section .text.c_\name, "axG", @progbits, c_\name, comdat
.globl c_\name
FUNCTION c_\name
c_\name:
mov r11, [rip + \name@GOTPCREL]
jmp bridge
.endm

.macro CALLBACK name
.globl cb_\name
.set cb_\name, \name
.endm
