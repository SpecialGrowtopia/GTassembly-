#include "actions.inc"

FUNGSI get_punch_id
	PROLOG_SELESAI
	lea	r10, [rip + .Lefek]
	jmp	d_tabel_id
AKHIR get_punch_id
	.section TETAP
	.p2align 1
.Lefek:	.short	138, 1, 2976, 1, 366, 2, 472, 3, 594, 4, 768, 5, 900, 6
	.short	930, 8, 1204, 10, 1738, 11, 1484, 12
	.short	3066, 17, 5206, 17, 7504, 17, 10288, 17
	.short	2636, 29, 2908, 29, 3070, 29, 3108, 29, 3466, 29, 2952, 29
	.short	0, 0

MASUK command_punch, 40
	BOLEH_ARGUMEN "punch"
	jz	9f
	xor	r8d, r8d
	mov	r9d, 255
	call	d_angka_chat
	jne	1f
	mov	ebp, ecx
	JATAH	J_LOOK
	jz	9f
	mov	A1, [rbx + ENetEvent_peer]
	mov	rax, [A1 + ENetPeer_data]
	mov	[rax + player_punch_effect], bpl
	PANGGIL	send_set_clothing
	jmp	9f
1:	KIRIM	.Lcara
KELUAR command_punch, 40

KONSOL .Lcara
	TEKS "`6>> Usage: /punch <0-255>``"
RESEP_SELESAI
