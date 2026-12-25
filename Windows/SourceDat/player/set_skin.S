#include "actions.inc"

MASUK action_set_skin, 32, r12
	mov	r12, A2
	JAGA_PEMAIN
	mov	A1, r12
	mov	A2d, 3
	call	d_bidang
	mov	r8, -0x80000000
	mov	r9d, 0xffffffff
	call	d_angka
	jne	9f
	mov	A2d, ecx
	call	d_kulit
KELUAR action_set_skin, 32, r12
