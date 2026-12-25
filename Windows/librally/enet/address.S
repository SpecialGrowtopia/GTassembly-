#include "enet/macros.inc"

FUNGSI enet_address_equal_host
	PROLOG_SELESAI
	mov	r10d, [A1]
	xor	eax, eax
	cmp	r10d, [A2]
	jne	9f
	cmp	r10d, 1
	jne	2f
	mov	r10d, [A1 + 6]
	cmp	r10d, [A2 + 6]
	sete	al
	ret
2:	cmp	r10d, 2
	jne	8f
	mov	r10, [A1 + 6]
	mov	r11, [A1 + 14]
	xor	r10, [A2 + 6]
	xor	r11, [A2 + 14]
	or	r10, r11
	sete	al
	ret
8:	inc	eax
9:	ret
AKHIR enet_address_equal_host

FUNGSI enet_address_equal
	PROLOG_SELESAI
	mov	r10, [A1]
	xor	r10, [A2]
	shl	r10, 16
	jz	1f
	xor	eax, eax
	ret
1:	LOMPAT	enet_address_equal_host
AKHIR enet_address_equal

FUNGSI enet_address_is_any
	PROLOG_SELESAI
	mov	r10d, [A1]
	xor	eax, eax
	cmp	r10d, 1
	jne	1f
	cmp	[A1 + ALAMAT_host], eax
	setne	al
	ret
1:	cmp	r10d, 2
	jne	2f
	mov	r10, [A1 + ALAMAT_host]
	or	r10, [A1 + ALAMAT_host + 8]
	setne	al
2:	ret
AKHIR enet_address_is_any

FUNGSI enet_address_is_broadcast
	PROLOG_SELESAI
	xor	eax, eax
	cmp	dword ptr [A1], 1
	jne	1f
	cmp	dword ptr [A1 + ALAMAT_host], -1
	sete	al
1:	ret
AKHIR enet_address_is_broadcast

FUNGSI enet_address_is_loopback
	PROLOG_SELESAI
	mov	r10d, [A1]
	xor	eax, eax
	cmp	r10d, 1
	jne	1f
	cmp	byte ptr [A1 + ALAMAT_host], 127
	sete	al
	ret
1:	cmp	r10d, 2
	jne	2f
	mov	r10, [A1 + ALAMAT_host + 8]
	btc	r10, 48
	or	r10, [A1 + ALAMAT_host]
	setne	al
2:	ret
AKHIR enet_address_is_loopback

FUNGSI enet_address_build_any
	PROLOG_SELESAI
	mov	[A1], A2d
	xor	eax, eax
	cmp	A2d, 1
	jne	1f
	mov	[A1 + ALAMAT_host], eax
	ret
1:	cmp	A2d, 2
	jne	2f
	mov	[A1 + ALAMAT_host], rax
	mov	[A1 + ALAMAT_host + 8], rax
2:	ret
AKHIR enet_address_build_any

FUNGSI enet_address_build_loopback
	PROLOG_SELESAI
	mov	[A1], A2d
	xor	eax, eax
	cmp	A2d, 1
	jne	1f
	mov	[A1 + ALAMAT_port], ax
	mov	dword ptr [A1 + ALAMAT_host], 0x0100007f
	ret
1:	cmp	A2d, 2
	jne	2f
	mov	[A1 + ALAMAT_port], rax
	mov	[A1 + ALAMAT_port + 8], rax
	mov	dword ptr [A1 + ALAMAT_port + 14], 0x10000
2:	ret
AKHIR enet_address_build_loopback

FUNGSI enet_address_convert_ipv6
	PROLOG_SELESAI
	cmp	dword ptr [A1], 1
	jne	1f
	mov	r10d, [A1 + ALAMAT_host]
	bswap	r10d
	rol	r10d, 16
	mov	dword ptr [A1], 2
	xor	eax, eax
	mov	[A1 + ALAMAT_host], rax
	mov	dword ptr [A1 + ALAMAT_host + 8], 0xffff0000
	mov	[A1 + ALAMAT_host + 12], r10d
1:	ret
AKHIR enet_address_convert_ipv6

.macro DESIMAL_MUNDUR
	mov	ecx, 10
.Lulang\@:
	xor	edx, edx
	div	ecx
	add	edx, '0'
	dec	r10
	mov	[r10], dl
	test	eax, eax
	jnz	.Lulang\@
.endm

FUNGSI enet_address_get_host_ip
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	RUANG	56
	PROLOG_SELESAI
	mov	rbx, A1
	mov	rbp, A2
	mov	r12, A3
	xor	r13d, r13d
	lea	r10, [rsp + 55]
	mov	byte ptr [r10], 0
	mov	r11d, [rbx]
	lea	eax, [r11 - 1]
	cmp	eax, 1
	ja	.Lberes
	movzx	eax, word ptr [rbx + ALAMAT_port]
	test	eax, eax
	jz	1f
	DESIMAL_MUNDUR
	dec	r10
	mov	byte ptr [r10], ':'
1:	lea	r8, [rbx + ALAMAT_host]
	cmp	r11d, 1
	je	.Lempat
	cmp	word ptr [rbx + ALAMAT_port], 0
	je	2f
	dec	r10
	mov	byte ptr [r10], ']'
2:	cmp	qword ptr [r8], 0
	jne	.Lenam
	cmp	dword ptr [r8 + 8], 0xffff0000
	jne	.Lenam

	mov	eax, [r8 + 12]
	rol	eax, 16
	bswap	eax
	mov	[rsp], eax
	mov	r8, rsp
.Lempat:
	mov	r9d, 3
3:	movzx	eax, byte ptr [r8 + r9]
	DESIMAL_MUNDUR
	dec	r9d
	js	4f
	dec	r10
	mov	byte ptr [r10], '.'
	jmp	3b
4:	cmp	r11d, 1
	mov	r13d, 16
	mov	eax, 21
	je	5f
	sub	r10, 7
	mov	dword ptr [r10], 0x66663a3a
	mov	dword ptr [r10 + 3], 0x3a666666
	mov	r13d, 23
	mov	eax, 30
5:	cmp	word ptr [rbx + ALAMAT_port], 0
	cmovne	r13d, eax
	jmp	.Lkurung

.Lenam:
	xor	r9d, r9d
	xor	r11d, r11d
	xor	eax, eax
1:	mov	ecx, eax
2:	cmp	word ptr [r8 + rcx * 2], 0
	jne	3f
	inc	ecx
	cmp	ecx, 8
	jb	2b
3:	mov	edx, ecx
	sub	edx, eax
	mov	r13d, r11d
	sub	r13d, r9d
	cmp	edx, r13d
	jbe	4f
	mov	r9d, eax
	mov	r11d, ecx
4:	inc	eax
	cmp	eax, 8
	jb	1b
	xor	r13d, r13d

	mov	ecx, 8
5:	cmp	ecx, r11d
	jne	6f
	sub	r10, 2
	mov	word ptr [r10], 0x3a3a
	mov	ecx, r9d
	test	ecx, ecx
	jz	.Lkurung
6:	dec	ecx
	movzx	eax, word ptr [r8 + rcx * 2]
7:	mov	edx, eax
	and	edx, 15
	cmp	edx, 10
	jb	8f
	add	edx, 'a' - '0' - 10
8:	add	edx, '0'
	dec	r10
	mov	[r10], dl
	shr	eax, 4
	jnz	7b
	test	ecx, ecx
	jz	.Lkurung
	cmp	ecx, r11d
	je	5b
	dec	r10
	mov	byte ptr [r10], ':'
	jmp	6b

.Lkurung:
	cmp	word ptr [rbx + ALAMAT_port], 0
	je	1f
	cmp	dword ptr [rbx], 1
	je	1f
	dec	r10
	mov	byte ptr [r10], '['
1:	lea	rcx, [rsp + 56]
	sub	rcx, r10
	test	r13d, r13d
	cmovz	r13d, ecx
	or	eax, -1
	cmp	r12, r13
	jb	9f
2:	mov	al, [r10 + rcx - 1]
	mov	[rbp + rcx - 1], al
	dec	ecx
	jnz	2b
.Lberes:
	xor	eax, eax
9:	LEPAS	56
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR enet_address_get_host_ip

.macro BACA_DESIMAL gagal, terbesar
	mov	r9, r8
	xor	eax, eax
.Langka\@:
	movzx	ecx, byte ptr [r8]
	sub	ecx, '0'
	cmp	ecx, 9
	ja	.Lsudah\@
	lea	eax, [rax + rax * 4]
	lea	eax, [rcx + rax * 2]
	inc	r8
	jmp	.Langka\@
.Lsudah\@:
	cmp	r8, r9
	je	\gagal
	cmp	eax, \terbesar
	ja	\gagal
.endm

.macro BACA_IPV4 gagal
	mov	r13d, 4
.Lbyte\@:
	BACA_DESIMAL \gagal, 255
	shr	r12d, 8
	shl	eax, 24
	or	r12d, eax
	dec	r13d
	jz	.Llengkap\@
	cmp	byte ptr [r8], '.'
	jne	\gagal
	inc	r8
	jmp	.Lbyte\@
.Llengkap\@:
.endm

FUNGSI enet_address_set_host_ip
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r8, A2
	xor	eax, eax
	mov	[rsp], rax
	mov	[rsp + 8], rax
	mov	[rsp + 16], rax

	xor	r9d, r9d
	xor	r10d, r10d
	xor	r11d, r11d
	xor	ebp, ebp
	mov	rcx, r8
1:	movzx	eax, byte ptr [rcx]
	test	eax, eax
	jz	2f
	cmp	eax, ':'
	jne	3f
	test	r9, r9
	cmovz	r9, rcx
3:	cmp	eax, '.'
	jne	3f
	test	r10, r10
	cmovz	r10, rcx
3:	cmp	eax, '['
	jne	3f
	test	rbp, rbp
	cmovz	rbp, rcx
3:	cmp	eax, ']'
	jne	3f
	test	r11, r11
	cmovz	r11, rcx
3:	inc	rcx
	jmp	1b
2:	test	rbp, rbp
	jnz	4f
	test	r10, r10
	jz	.Lbaca_enam
	test	r9, r9
	jz	.Lbaca_empat
	cmp	r9, r10
	jb	.Lbaca_enam

.Lbaca_empat:
	BACA_IPV4 .Lbukan
	mov	r10d, 1
	jmp	.Lbaca_port

4:	cmp	r11, rbp
	jb	.Lbukan
	lea	r8, [rbp + 1]
.Lbaca_enam:
	xor	r10d, r10d
	or	r11d, -1
	xor	edx, edx
	xor	r13d, r13d
1:	mov	r9, r8
	xor	eax, eax
2:	movzx	ecx, byte ptr [r8]
	and	ecx, 0x5f
	sub	ecx, 0x10
	cmp	ecx, 9
	jbe	3f
	sub	ecx, 0x31
	cmp	ecx, 5
	ja	4f
	add	ecx, 10
3:	shl	eax, 4
	add	eax, ecx
	inc	r8
	jmp	2b
4:	cmp	r8, r9
	jne	6f

	test	r11d, r11d
	js	5f
	cmp	r11d, r10d
	jne	.Lbukan
	dec	edx
	jmp	.Lrapikan
5:	cmp	byte ptr [r8], ':'
	jne	.Lbukan
	test	edx, edx
	jnz	5f
	inc	r8
	cmp	byte ptr [r8], ':'
	jne	.Lbukan
5:	mov	r11d, r10d
	inc	r8
	jmp	8f

6:	cmp	byte ptr [r8], '.'
	je	.Lekor_empat
	cmp	eax, 0xffff
	ja	.Lbukan
	rol	ax, 8
	mov	[rsp + r10], ax
	add	r10d, 2
	cmp	byte ptr [r8], ':'
	jne	.Lrapikan
	inc	r8
8:	inc	edx
	cmp	edx, 8
	jb	1b
	jmp	.Lrapikan

.Lekor_empat:
	mov	r8, r9
7:	inc	r9
	cmp	byte ptr [r9], '['
	je	.Lbukan
	cmp	byte ptr [r9], 0
	jne	7b
	BACA_IPV4 .Lbukan
	mov	[rsp + r10], r12d
	inc	edx
	inc	r13d
.Lrapikan:
	test	r11d, r11d
	js	3f
	add	edx, edx
	mov	ecx, 16
1:	cmp	edx, r11d
	jbe	2f
	dec	edx
	dec	ecx
	mov	al, [rsp + rdx]
	mov	[rsp + rcx], al
	jmp	1b
2:	cmp	ecx, r11d
	jbe	3f
	dec	ecx
	mov	byte ptr [rsp + rcx], 0
	jmp	2b
3:	test	r13d, r13d
	jz	4f
	cmp	qword ptr [rsp], 0
	jne	.Lbukan
	cmp	dword ptr [rsp + 8], 0xffff0000
	jne	.Lbukan
4:
	mov	r10d, 2
	test	rbp, rbp
	jz	.Lbaca_port
	cmp	byte ptr [r8], ']'
	jne	.Lbukan
	inc	r8

.Lbaca_port:
	xor	eax, eax
	cmp	byte ptr [r8], ':'
	jne	1f
	inc	r8
	BACA_DESIMAL .Lbukan, 0xffff
1:	mov	[rbx], r10d
	cmp	r10d, 1
	je	2f
	mov	rcx, [rsp]
	mov	rdx, [rsp + 8]
	TUKAR_PASANGAN rcx, rdx, r8, r10
	mov	[rbx + ALAMAT_host], rcx
	mov	[rbx + ALAMAT_host + 8], rdx
	jmp	3f
2:	mov	[rbx + ALAMAT_host], r12d
3:	test	eax, eax
	jz	4f
	mov	[rbx + ALAMAT_port], ax
4:	xor	eax, eax
9:	LEPAS	40
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
.Lbukan:
	or	eax, -1
	jmp	9b
AKHIR enet_address_set_host_ip
