#include "actions.inc"

.macro PECAHAN letak, teks, tempat
	lea	rcx, [rsp + 32]
	lea	rdx, [rsp + \teks]
	lea	r8, [rsp + \teks + 24]
	movss	xmm3, [rsp + \letak]
	call	_ZSt8to_charsPcS_f
	mov	rax, [rax]
	lea	rcx, [rsp + \teks]
	sub	rax, rcx
	mov	[rsp + \tempat], rax
	mov	[rsp + \tempat + 8], rcx
.endm

FUNGSI send_spawn
	SIMPAN	rbx
	RUANG	240
	PROLOG_SELESAI
#define TEMPAT 64
#define ANGKA_X 168
#define ANGKA_Y 192
	mov	rbx, A1
	or	qword ptr [rsp + TEMPAT], -1
	mov	[rsp + TEMPAT + 8], A2d
	mov	[rsp + TEMPAT + 16], A3d
	mov	[rsp + 56], r9
	mov	rax, [rsp + 248 + 40]
	mov	r8, [rsp + 248 + 48]
	movzx	r9d, byte ptr [rsp + 248 + 56]
	movzx	r10d, byte ptr [rsp + 248 + 64]
	movzx	r11d, byte ptr [rsp + 248 + 72]
	mov	[rsp + TEMPAT + 56], rax
	mov	[rsp + TEMPAT + 64], r8
	add	r9d, '0'
	add	r10d, '0'
	mov	[rsp + TEMPAT + 72], r9d
	mov	[rsp + TEMPAT + 80], r10d
	imul	r11d, r11d, 11
	lea	rax, [rip + lokal]
	mov	[rsp + TEMPAT + 88], r11
	mov	[rsp + TEMPAT + 96], rax
	PECAHAN	56, ANGKA_X, TEMPAT + 24
	PECAHAN	60, ANGKA_Y, TEMPAT + 40
	mov	A1, rbx
	lea	A2, [rip + isi]
	lea	A3, [rsp + TEMPAT]
	call	d_kirim_dengan
	LEPAS	240
	PULIH	rbx
	ret
AKHIR send_spawn

DAFTAR isi
	ARG_TETAP "OnSpawn"
	ARG_SUSUN muncul
	DARI_NETID 0
RESEP_SELESAI
RESEP muncul
	TEKS	"spawn|avatar\nnetID|"
	ANGKA_I32	1
	TEKS	"\nuserID|"
	ANGKA_I32	2
	TEKS	"\ncolrect|0|0|20|30\nposXY|"
	TEKS_DARI	3
	TEKS	"|"
	TEKS_DARI	5
	TEKS	"\nname|"
	TEKS_STR	7
	TEKS	"``\ncountry|"
	TEKS_STR	8
	TEKS	"\ninvis|0\nmstate|"
	HURUF	9
	TEKS	"\nsmstate|"
	HURUF	10
	TEKS	"\nonlineID|\n"
	TEKS_DARI	11
	.byte	0
lokal:	.ascii	"type|local\n"
	.text
