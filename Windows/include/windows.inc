.set O_APPEND_LOG, 0x8109

.macro CONST
.section .rdata, "dr"
.endm

.macro FUNCTION name
.endm

.macro BRIDGE name
.section .text$c_\name, "xr"
.linkonce discard
.globl c_\name
c_\name:
lea r11, [rip + \name]
jmp bridge
.endm

.macro CALLBACK name
CODE
.globl cb_\name
cb_\name:
lea rax, [rip + \name]
jmp callback
.endm
