#include "actions.inc"

MASUK command_skin, 40
	BOLEH_ARGUMEN "skin"
	jz	9f
	xor	r8d, r8d
	mov	r9d, 0xffffffff
	call	d_angka_chat
	jne	1f
	mov	ebp, ecx
	JATAH	J_LOOK
	jz	9f
	mov	A2d, ebp
	call	d_kulit
	jmp	9f
1:	KIRIM	.Lcara
KELUAR command_skin, 40

KONSOL .Lcara
	TEKS "`6>> Usage: /skin <number>``"
RESEP_SELESAI
