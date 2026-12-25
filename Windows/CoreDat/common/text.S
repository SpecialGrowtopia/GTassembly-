#include "macros.inc"

FUNGSI t_susun
	SIMPAN	rbx
	SIMPAN	rsi
	SIMPAN	rdi
	SIMPAN	r12
	SIMPAN	r13
	RUANG	64
	PROLOG_SELESAI
	mov	r13, A3
	mov	r12, A2
	mov	rbx, A1

	mov	r10, [rbx + STR_panjang]
	mov	r11, r12
.Lhitung:
	movzx	eax, byte ptr [r11]
	movzx	ecx, byte ptr [r11 + 1]
	add	r11, 2
	sub	eax, 1
	jb	.Lpunya_ruang
	jz	.Lhitung_tetap
	cmp	eax, 7
	jae	.Lhitung_angka
	mov	rdx, [r13 + rcx * 8]
	cmp	eax, 3
	jb	1f
	lea	r8, [rdx + STR_panjang]
	cmp	eax, 5
	cmovae	rdx, r8
	mov	rdx, [rdx]
1:	add	r10, rdx
	jmp	.Lhitung
.Lhitung_angka:
	add	r10, 20
	jmp	.Lhitung
.Lhitung_tetap:
	add	r10, rcx
	add	r11, rcx
	jmp	.Lhitung

.Lpunya_ruang:
	mov	rdx, [rbx]
	lea	rax, [rbx + STR_lokal]
	mov	ecx, 15
	cmp	rdx, rax
	cmovne	rcx, [rbx + STR_lokal]
	cmp	r10, rcx
	jbe	.Ltulis
	add	rcx, rcx
	cmp	rcx, r10
	cmovb	rcx, r10
	mov	[rsp + 32], rcx
	lea	A1, [rcx + 1]
	PANGGIL	OPERATOR_NEW
	mov	[rsp + 40], rax
	mov	A1, rax
	mov	A2, [rbx]
	mov	A3, [rbx + STR_panjang]
	PANGGIL	memcpy
	mov	A1, rbx
	call	t_hapus
	mov	rax, [rsp + 40]
	mov	rcx, [rsp + 32]
	mov	[rbx], rax
	mov	[rbx + STR_lokal], rcx

.Ltulis:
	mov	rdi, [rbx]
	add	rdi, [rbx + STR_panjang]
.Lpotongan:
	movzx	eax, byte ptr [r12]
	movzx	ecx, byte ptr [r12 + 1]
	add	r12, 2
	sub	eax, 1
	jb	.Lselesai
	jnz	1f
	mov	rsi, r12
	add	r12, rcx
	jmp	.Lsalin
1:	mov	rdx, [r13 + rcx * 8]
	cmp	eax, 7
	jae	.Langka
	cmp	eax, 3
	jae	1f
	mov	rsi, [r13 + rcx * 8 + 8]
	mov	rcx, rdx
	jmp	.Lsalin
1:	mov	rcx, [rdx]
	mov	rsi, [rdx + 8]
	cmp	eax, 5
	jb	.Lsalin
	xchg	rcx, rsi
.Lsalin:
	mov	r8, rdi
	add	rdi, rcx
	cmp	rcx, 16
	jb	.Lpendek
	movups	xmm1, [rsi + rcx - 16]
	sub	rcx, 16
	jz	2f
	add	rsi, rcx
	neg	rcx
1:	movups	xmm0, [rsi + rcx]
	movups	[rdi + rcx - 16], xmm0
	add	rcx, 16
	js	1b
2:	movups	[rdi - 16], xmm1
	jmp	.Lbersih
.Lpendek:
	cmp	ecx, 8
	jb	1f
	mov	rdx, [rsi]
	mov	r9, [rsi + rcx - 8]
	mov	[r8], rdx
	mov	[rdi - 8], r9
	jmp	.Lbersih
1:	cmp	ecx, 4
	jb	2f
	mov	edx, [rsi]
	mov	r9d, [rsi + rcx - 4]
	mov	[r8], edx
	mov	[rdi - 4], r9d
	jmp	.Lbersih
2:	test	ecx, ecx
	jz	.Lpotongan
	movzx	edx, byte ptr [rsi]
	mov	r9d, ecx
	shr	r9d, 1
	movzx	r10d, byte ptr [rsi + r9]
	movzx	r11d, byte ptr [rsi + rcx - 1]
	mov	[r8], dl
	mov	[r8 + r9], r10b
	mov	[rdi - 1], r11b
.Lbersih:
	test	al, 1
	jz	.Lpotongan
	mov	edx, ' '
1:	movzx	ecx, byte ptr [r8]
	cmp	ecx, 10
	cmove	ecx, edx
	cmp	ecx, 13
	cmove	ecx, edx
	mov	[r8], cl
	inc	r8
	cmp	r8, rdi
	jb	1b
	jmp	.Lpotongan

.Langka:
	cmp	eax, 8
	jb	.Li16
	je	.Li32
	cmp	eax, 10
	jb	1f
	je	.Lu8
	cmp	eax, 12
	jb	.Lu16
	je	.Lu32
	mov	[rdi], dl
	inc	rdi
	jmp	.Lpotongan
.Li16:	movsx	rdx, dx
	jmp	1f
.Li32:	movsxd	rdx, edx
	jmp	1f
.Lu8:	movzx	edx, dl
	jmp	1f
.Lu16:	movzx	edx, dx
	jmp	1f
.Lu32:	mov	edx, edx
1:	mov	r9, rdx
	mov	r8, rdx
	neg	r8
	cmovs	r8, rdx
	movabs	r10, 0xcccccccccccccccd
	lea	rsi, [rsp + 64]
2:	mov	rax, r8
	mul	r10
	shr	rdx, 3
	lea	eax, [rdx + rdx * 4]
	add	eax, eax
	sub	r8d, eax
	add	r8d, '0'
	dec	rsi
	mov	[rsi], r8b
	mov	r8, rdx
	test	rdx, rdx
	jnz	2b
	test	r9, r9
	jns	3f
	dec	rsi
	mov	byte ptr [rsi], '-'
3:	lea	rcx, [rsp + 64]
	sub	rcx, rsi
	xor	eax, eax
	jmp	.Lsalin

.Lselesai:
	mov	byte ptr [rdi], 0
	sub	rdi, [rbx]
	mov	[rbx + STR_panjang], rdi
	mov	rax, rbx
	LEPAS	64
	PULIH	r13
	PULIH	r12
	PULIH	rdi
	PULIH	rsi
	PULIH	rbx
	ret
AKHIR t_susun

FUNGSI t_susun_baru
	PROLOG_SELESAI
	lea	rax, [A1 + STR_lokal]
	mov	[A1], rax
	mov	qword ptr [A1 + STR_panjang], 0
	jmp	t_susun
AKHIR t_susun_baru

FUNGSI t_buat
	PROLOG_SELESAI
	lea	rax, [A1 + STR_lokal]
	mov	[A1], rax
	mov	qword ptr [A1 + STR_panjang], 0
	mov	byte ptr [A1 + STR_lokal], 0
	LOMPAT	STRING_APPEND
AKHIR t_buat

FUNGSI t_hapus
	PROLOG_SELESAI
	mov	rax, A1
	mov	A1, [rax]
	add	rax, STR_lokal
	cmp	A1, rax
	je	1f
	LOMPAT	OPERATOR_DELETE
1:	ret
AKHIR t_hapus

FUNGSI t_ruang
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	mov	rax, [rbx + VEC_akhir]
	lea	rcx, [rax + r12]
	cmp	rcx, [rbx + VEC_ujung]
	ja	1f
	mov	[rbx + VEC_akhir], rcx
	jmp	2f
1:	mov	r13, rax
	sub	r13, [rbx]
	lea	r14, [r13 + r13]
	lea	rcx, [r13 + r12]
	cmp	r14, rcx
	cmovb	r14, rcx
	mov	A1, r14
	PANGGIL	OPERATOR_NEW
	add	r14, rax
	add	r12, r13
	add	r12, rax
	mov	r10, [rbx]
	mov	[rbx], rax
	mov	[rbx + VEC_akhir], r12
	mov	[rbx + VEC_ujung], r14
	mov	r14, r10
	mov	A3, r13
	add	r13, rax
	mov	A2, r10
	mov	A1, rax
	PANGGIL	memcpy
	mov	A1, r14
	PANGGIL	OPERATOR_DELETE
	mov	rax, r13
2:	LEPAS	40
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR t_ruang

FUNGSI t_tulis
	RUANG	56
	PROLOG_SELESAI
	mov	rax, [rdx]
	mov	r8, [rdx + STR_panjang]
	and	qword ptr [rdx + STR_panjang], 0
	mov	[rsp + 32 + SV_teks], rax
	mov	[rsp + 32 + SV_panjang], r8
	lea	rdx, [rsp + 32]
	PANGGIL	logger_write
	LEPAS	56
	ret
AKHIR t_tulis

FUNGSI t_saring
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	56
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	mov	r13, A3
	mov	r14d, A4d
	call	t_hapus
	lea	rax, [rbx + STR_lokal]
	mov	[rbx], rax
	mov	A1, rbx
	mov	[rsp + 32 + SV_teks], r12
	mov	[rsp + 32 + SV_panjang], r13
	lea	rdx, [rsp + 32]
	mov	r8d, r14d
	PANGGIL	logger_redact
	LEPAS	56
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR t_saring

FUNGSI t_ucap
	SIMPAN	rbx
	RUANG	80
	PROLOG_SELESAI
	mov	ebx, A1d
	lea	A1, [rsp + 48]
	call	t_susun_baru
	mov	A1d, ebx
	lea	A2, [rsp + 48]
	call	t_tulis
	lea	A1, [rsp + 48]
	call	t_hapus
	LEPAS	80
	PULIH	rbx
	ret
AKHIR t_ucap

FUNGSI t_c
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A2
	mov	[rbx + 8], A1
	PANGGIL	strlen
	mov	[rbx], rax
	LEPAS	32
	PULIH	rbx
	ret
AKHIR t_c

FUNGSI t_tangkap
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A2
	mov	A1, rax
	PANGGIL	__cxa_begin_catch
	mov	A1, rax
	mov	rax, [rax]
	call	[rax + 16]
	mov	A1, rax
	mov	A2, rbx
	LEPAS	32
	PULIH	rbx
	jmp	t_c
AKHIR t_tangkap

FUNGSI t_tanya
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A3
	test	A2, A2
	jz	1f
	PANGGIL	statement_bind_param
	test	al, al
	jz	2f
1:	mov	A1, rbx
	mov	A2, r12
	PANGGIL	statement_bind_result
	test	al, al
	jz	2f
	mov	A1, rbx
	PANGGIL	statement_execute
	test	al, al
	jz	2f
	mov	A1, rbx
	PANGGIL	statement_fetch
	inc	al
2:	movzx	eax, al
	LEPAS	40
	PULIH	r12
	PULIH	rbx
	ret
AKHIR t_tanya

FUNGSI t_dorong
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	rax, [rbx + VEC_akhir]
	cmp	rax, [rbx + VEC_ujung]
	jne	4f
	sub	rax, [rbx]
	lea	r12, [rax + rax + 4 * STR_UKURAN]
	mov	A1, r12
	PANGGIL	OPERATOR_NEW
	add	r12, rax
	mov	[rbx + VEC_ujung], r12
	mov	A1, [rbx]
	mov	[rbx], rax
	mov	r10, A1
	jmp	3f
1:	movups	xmm0, [r10]
	movups	xmm1, [r10 + STR_lokal]
	movups	[rax], xmm0
	movups	[rax + STR_lokal], xmm1
	add	r10, STR_lokal
	lea	r11, [rax + STR_lokal]
	cmp	[rax], r10
	jne	2f
	mov	[rax], r11
2:	add	r10, STR_UKURAN - STR_lokal
	add	rax, STR_UKURAN
3:	cmp	r10, [rbx + VEC_akhir]
	jne	1b
	mov	r12, rax
	PANGGIL	OPERATOR_DELETE
	mov	rax, r12
4:	lea	rcx, [rax + STR_lokal]
	mov	[rax], rcx
	and	qword ptr [rax + STR_panjang], 0
	mov	byte ptr [rcx], 0
	add	rcx, STR_UKURAN - STR_lokal
	mov	[rbx + VEC_akhir], rcx
	LEPAS	40
	PULIH	r12
	PULIH	rbx
	ret
AKHIR t_dorong

FUNGSI t_tidur
	PROLOG_SELESAI
	jmp	[rip + __imp_Sleep]
AKHIR t_tidur
