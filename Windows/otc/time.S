#include "macros.inc"

.macro JAM nama, m, s
FUNGSI \nama
	RUANG	40
	PROLOG_SELESAI
	PANGGIL	_ZNSt6chrono3_V212steady_clock3nowEv
	movabs	rdx, \m
	mul	rdx
	mov	rax, rdx
	shr	rax, \s
	LEPAS	40
	ret
AKHIR \nama
.endm

JAM ticks, 0x89705f4136b4a598, 29
JAM now_ms, 0x431bde82d7b634db, 18
JAM now_us, 0x83126e978d4fdf3c, 9
