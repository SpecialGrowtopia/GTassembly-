#include "packets.inc"

FUNGSI convert_lock
	SIMPAN	rbx
	RUANG	64
	PROLOG_SELESAI
	mov	[rsp + 32], A4
	mov	[rsp + 40], A3
	mov	[rsp + 48], A2
	mov	ebx, A1d
	AMBIL5Q	r11, 72
	xor	r10d, r10d
1:	lea	rcx, [rip + nilai]
	mov	ecx, [rcx + r10 * 4]
	mov	eax, ebx
	cdq
	idiv	ecx
	mov	r9, [rsp + 32 + r10 * 8]
	movzx	edx, word ptr [r9]
	cmp	eax, edx
	cmovg	eax, edx
	mov	[r9], ax
	movzx	eax, ax
	mov	[rsp + 32 + r10 * 8], rax
	imul	eax, ecx
	sub	ebx, eax
	inc	r10d
	cmp	r10d, 3
	jb	1b
	lea	A2, [rip + isi_bgl]
	cmp	dword ptr [rsp + 32], 0
	jne	2f
	lea	A2, [rip + isi_dl]
	cmp	dword ptr [rsp + 40], 0
	jne	2f
	lea	A2, [rip + isi_wl]
	cmp	dword ptr [rsp + 48], 0
	je	3f
2:	mov	A1, r11
	mov	qword ptr [A1 + STR_panjang], 0
	lea	A3, [rsp + 32]
	call	t_susun
3:	mov	eax, ebx
	LEPAS	64
	PULIH	rbx
	ret
AKHIR convert_lock

RESEP isi_bgl
	ANGKA_U16	0
	TEKS	" `2Blue Gem Lock`` and "
isi_dl:	ANGKA_U16	1
	TEKS	" `2Diamond Lock`` and "
isi_wl:	ANGKA_U16	2
	TEKS	" `2World Lock``"
	.byte	0
	.p2align 2
nilai:	.long	1000, 100, 1
	.text
