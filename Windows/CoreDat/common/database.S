#include "database.inc"

FUNGSI c_cari_world
	RUANG	56
	PROLOG_SELESAI
	movups	xmm0, [rcx]
	shufpd	xmm0, xmm0, 1
	movups	[rsp + 32], xmm0
	lea	rcx, [rsp + 32]
	PANGGIL	find_world
	LEPAS	56
	ret
AKHIR c_cari_world

FUNGSI c_hapus_dunia
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	test	A1, A1
	jz	1f
	PANGGIL	world_destroy
1:	mov	A1, rbx
	LEPAS	32
	PULIH	rbx
	LOMPAT	OPERATOR_DELETE
AKHIR c_hapus_dunia

FUNGSI c_tunggu
	SIMPAN	rbx
	RUANG	64
	PROLOG_SELESAI
	mov	A3, A2
	mov	A2, A1
	lea	A1, [rsp + 32]
	call	t_susun_baru
	mov	A1, rax
	PANGGIL	WAIT_KEY
	movzx	ebx, al
	lea	A1, [rsp + 32]
	call	t_hapus
	mov	eax, ebx
	LEPAS	64
	PULIH	rbx
	ret
AKHIR c_tunggu

FUNGSI c_ucap
	SIMPAN	rbx
	RUANG	64
	PROLOG_SELESAI
	mov	rbx, A1
	lea	A1, [rsp + 32]
	call	t_susun_baru
	mov	A1, rbx
	mov	A2, rax
	xor	A3d, A3d
	xor	A4d, A4d
	PANGGIL	ConsoleMessage
	lea	A1, [rsp + 32]
	call	t_hapus
	LEPAS	64
	PULIH	rbx
	ret
AKHIR c_ucap

FUNGSI_JAGA c_bersama
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	lea	A1, [rsp + 32]
	PANGGIL	save_queue_together_init
	mov	A1, r12
.Lb1:	call	rbx
	nop
.Lb2:	lea	A1, [rsp + 32]
	PANGGIL	save_queue_together_destroy
	INGAT
	LEPAS	40
	PULIH	r12
	PULIH	rbx
	ret
	LANJUT
.Lb3:	mov	rbx, rax
	lea	A1, [rsp + 32]
	PANGGIL	save_queue_together_destroy
	mov	A1, rbx
.Lb4:	PANGGIL	_Unwind_Resume
	nop
.Lb5:
TABEL_JAGA c_bersama
	LEWAT	c_bersama, c_bersama, .Lb1
	JAGA	c_bersama, .Lb1, .Lb2, .Lb3
	LEWAT	c_bersama, .Lb2, .Lb5
TABEL_SELESAI c_bersama

FUNGSI c_ikat
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	rbp, A2
	mov	r12, A3
	xor	r13d, r13d
	jmp	2f
1:	movzx	A2d, word ptr [rbp + 1]
	add	rbp, 3
	add	A2, r12
	cmp	A3d, 1
	je	3f
	mov	A1, rbx
	call	c_ikat_satu
	add	rbx, BIND_UKURAN
	inc	r13d
2:	movzx	A3d, byte ptr [rbp]
	test	A3d, A3d
	jnz	1b
	mov	eax, r13d
	INGAT
	LEPAS	40
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
	LANJUT
3:	mov	[rbx - BIND_UKURAN + BIND_length], A2
	jmp	2b
AKHIR c_ikat

FUNGSI c_ikat_satu
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	mov	eax, A3d
	pxor	xmm0, xmm0
	mov	ecx, BIND_UKURAN - 16
3:	movups	[rbx + rcx], xmm0
	sub	ecx, 16
	ja	3b
	movups	[rbx], xmm0
	cmp	eax, C_VEKTOR
	jae	4f
	mov	edx, eax
	shr	edx, 6
	mov	[rbx + BIND_is_unsigned], dl
	and	eax, 63
	jmp	7f
4:	mov	r10, [r12 + VEC_akhir]
	jne	5f
	mov	r12, [r12]
	sub	r10, r12
	mov	eax, BIND_BLOB
	jmp	6f
5:	cmp	eax, C_TEKS_KELUAR
	jne	5f
	mov	A1, r12
	mov	A2d, 1024
	xor	A3d, A3d
	PANGGIL	STRING_RESIZE
	mov	r10d, 1024
	mov	eax, BIND_STRING
5:	cmp	eax, C_TEKS
	mov	edx, BIND_STRING
	cmove	eax, edx
	mov	r12, [r12]
6:	mov	[rbx + BIND_buffer_length], r10d
7:	mov	[rbx + BIND_buffer], r12
	mov	[rbx + BIND_buffer_type], eax
	mov	rax, rbx
	LEPAS	40
	PULIH	r12
	PULIH	rbx
	ret
AKHIR c_ikat_satu

FUNGSI c_tanya
	PROLOG_SELESAI
	LETAK	rax, database_now
	mov	A4, [rax + database_login_conn]
	jmp	c_tanya_di
AKHIR c_tanya

FUNGSI_JAGA c_tanya_di
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	(40+statement_UKURAN)
	PROLOG_SELESAI
	mov	rbx, A2
	mov	r12, A3
	mov	r10, A1
	mov	A2, A4
	mov	A3, r10
	lea	A1, [rsp + 32]
	PANGGIL	statement_init_2
	lea	A1, [rsp + 32]
	mov	A2, r12
.Lt1:	call	rbx
	nop
.Lt2:	mov	ebx, eax
	lea	A1, [rsp + 32]
	PANGGIL	statement_destroy
	mov	eax, ebx
	INGAT
	LEPAS	(40+statement_UKURAN)
	PULIH	r12
	PULIH	rbx
	ret
	LANJUT
.Lt3:	mov	rbx, rax
	lea	A1, [rsp + 32]
	PANGGIL	statement_destroy
	mov	A1, rbx
	PANGGIL	_Unwind_Resume
	nop
.Lt4:
TABEL_JAGA c_tanya_di
	LEWAT	c_tanya_di, c_tanya_di, .Lt1
	JAGA	c_tanya_di, .Lt1, .Lt2, .Lt3
	LEWAT	c_tanya_di, .Lt2, .Lt4
TABEL_SELESAI c_tanya_di

FUNGSI c_jalan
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
	jz	3f
1:	test	r12, r12
	jz	2f
	mov	A1, rbx
	mov	A2, r12
	PANGGIL	statement_bind_result
	test	al, al
	jz	3f
2:	mov	A1, rbx
	PANGGIL	statement_execute
3:	LEPAS	40
	PULIH	r12
	PULIH	rbx
	ret
AKHIR c_jalan

FUNGSI c_satu_teks
	RUANG	72
	PROLOG_SELESAI
	mov	[rsp + 32], A1
	mov	[rsp + 40], A3
	mov	[rsp + 48], A4d
	mov	qword ptr [rsp + 56], 0
	mov	A1, A2
	lea	A2, [rip + satu_teks]
	lea	A3, [rsp + 32]
	call	c_tanya
	LEPAS	72
	ret
AKHIR c_satu_teks

LOKAL satu_teks
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	RUANG_BIND(2)
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	lea	A1, [rsp + 32]
	mov	A3d, [r12 + 16]
	mov	A2, [r12 + 8]
	call	c_ikat_satu
	lea	A1, [rsp + 32 + BIND_UKURAN]
	mov	A2, [r12]
	mov	A3d, C_TEKS_KELUAR
	call	c_ikat_satu
	lea	rcx, [r12 + 24]
	mov	[rax + BIND_length], rcx
	mov	A3, rax
	mov	A1, rbx
	lea	A2, [rsp + 32]
	call	c_jalan
	test	al, al
	jz	1f
	mov	A1, rbx
	PANGGIL	statement_fetch
1:	movzx	ebx, al
	mov	eax, 1024
	mov	A2, [r12 + 24]
	cmp	A2, rax
	cmova	A2, rax
	neg	ebx
	movsxd	rax, ebx
	and	A2, rax
	neg	ebx
	mov	A1, [r12]
	xor	A3d, A3d
	PANGGIL	STRING_RESIZE
	mov	eax, ebx
	LEPAS	RUANG_BIND(2)
	PULIH	r12
	PULIH	rbx
	ret
AKHIR satu_teks

FUNGSI c_serahkan
	RUANG	104
	PROLOG_SELESAI
	movups	xmm0, [A4]
	movups	[rsp + 80], xmm0
	mov	[rsp + 64], A3
	mov	A3, A2
	mov	A2, A1
	lea	A1, [rsp + 32]
	call	t_susun_baru
	lea	A1, [rsp + 32]
	lea	A2, [rsp + 64]
	PANGGIL	SUBMIT
	mov	rax, [rsp + 80]
	test	rax, rax
	jz	1f
	lea	A1, [rsp + 64]
	mov	A2, A1
	mov	A3d, 3
	call	rax
1:	lea	A1, [rsp + 32]
	call	t_hapus
	LEPAS	104
	ret
AKHIR c_serahkan

	DATA_ALAMAT
	.globl	c_pasangan_kerja
c_pasangan_kerja:
	.quad	c_buang_kerja, c_jalankan_kerja
	.text

FUNGSI c_buang_kerja
	PROLOG_SELESAI
	cmp	A3d, 3
	jne	1f
	mov	A1, [A1]
	LOMPAT	OPERATOR_DELETE
1:	xor	eax, eax
	ret
AKHIR c_buang_kerja

FUNGSI c_jalankan_kerja
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	RUANG_BIND(16)
	PROLOG_SELESAI
	mov	rbx, [A1]
	mov	r12, A2
	lea	A1, [rsp + 32]
	mov	A2, [rbx + KERJA_ikat]
	mov	A3, rbx
	call	c_ikat
	mov	A4d, eax
	mov	A1, r12
	mov	A2, [rbx + KERJA_sql]
	lea	A3, [rsp + 32]
	PANGGIL	DB_EXECUTE
	LEPAS	RUANG_BIND(16)
	PULIH	r12
	PULIH	rbx
	ret
AKHIR c_jalankan_kerja

FUNGSI c_sari
	PROLOG_SELESAI
	mov	A2, [A1 + STR_panjang]
	mov	A1, [A1]
	mov	A3d, 0xc70f6907
	LOMPAT	C_HASH
AKHIR c_sari

FUNGSI c_peta_cari
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	RUANG	40
	PROLOG_SELESAI
	mov	r12, A2
	mov	r13, A3
	mov	rbp, [A1 + PETA_banyak_ember]
	dec	rbp
	mov	rax, r12
	and	rax, rbp
	mov	r10, [A1]
	mov	rbx, [r10 + rax * 8]
	test	rbx, rbx
	jz	3f
	mov	rbx, [rbx]
1:	cmp	[rbx + SIMPUL_sari], r12
	jne	2f
	test	r13, r13
	jz	3f
	lea	A1, [rbx + SIMPUL_kunci]
	mov	A2, r13
	call	a_sama
	je	3f
2:	mov	rbx, [rbx]
	test	rbx, rbx
	jz	3f
	mov	rax, [rbx + SIMPUL_sari]
	xor	rax, r12
	test	rax, rbp
	jz	1b
	xor	ebx, ebx
3:	mov	rax, rbx
	LEPAS	40
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR c_peta_cari

LOKAL peta_sambung
	PROLOG_SELESAI
	mov	r10, [r11 + PETA_banyak_ember]
	dec	r10
	mov	rcx, [rax + SIMPUL_sari]
	and	rcx, r10
	shl	rcx, 3
	add	rcx, [r11]
	mov	rdx, [rcx]
	test	rdx, rdx
	jz	1f
	mov	r10, [rdx]
	mov	[rax], r10
	mov	[rdx], rax
	ret
1:	mov	rdx, [r11 + PETA_awal]
	mov	[rax], rdx
	mov	[r11 + PETA_awal], rax
	test	rdx, rdx
	jz	2f
	and	r10, [rdx + SIMPUL_sari]
	mov	rdx, [r11]
	mov	[rdx + r10 * 8], rax
2:	lea	rdx, [r11 + PETA_awal]
	mov	[rcx], rdx
	ret
AKHIR peta_sambung

FUNGSI c_peta_tambah
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	mov	r13, A3
	call	c_peta_cari
	test	rax, rax
	jnz	9f
	mov	A1d, SIMPUL_UKURAN
	PANGGIL	OPERATOR_NEW
	mov	r14, rax
	pxor	xmm0, xmm0
	movups	[rax + SIMPUL_nilai], xmm0
	mov	qword ptr [rax + SIMPUL_nilai + 16], 0
	mov	[rax + SIMPUL_sari], r12
	lea	A1, [rax + SIMPUL_kunci]
	STR_KOSONG A1
	test	r13, r13
	jz	1f
	mov	A2, r13
	PANGGIL	STRING_ASSIGN
1:	mov	r13, [rbx + PETA_banyak_ember]
	cmp	[rbx + PETA_isi], r13
	jb	4f
	lea	r13, [r13 * 8]
	lea	A1, [r13 * 8]
	PANGGIL	OPERATOR_NEW
	mov	rbp, rax
	mov	A1, rax
	xor	A2d, A2d
	lea	A3, [r13 * 8]
	PANGGIL	memset
	mov	A1, [rbx]
	mov	[rbx], rbp
	mov	[rbx + PETA_banyak_ember], r13
	lea	rax, [rbx + PETA_satu]
	cmp	A1, rax
	je	2f
	PANGGIL	OPERATOR_DELETE
2:	mov	rax, [rbx + PETA_awal]
	mov	qword ptr [rbx + PETA_awal], 0
	mov	r11, rbx
3:	test	rax, rax
	jz	4f
	mov	r12, [rax]
	call	peta_sambung
	mov	rax, r12
	jmp	3b
4:	inc	qword ptr [rbx + PETA_isi]
	mov	rax, r14
	mov	r11, rbx
	call	peta_sambung
9:	LEPAS	32
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR c_peta_tambah

FUNGSI c_peta_buang
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A2
	mov	r11, A1
	mov	r8, [A1 + PETA_banyak_ember]
	dec	r8
	mov	r10, [rbx + SIMPUL_sari]
	and	r10, r8
	shl	r10, 3
	add	r10, [r11]
	mov	rax, [r10]
1:	mov	rcx, rax
	mov	rax, [rax]
	cmp	rax, rbx
	jne	1b
	mov	rax, [rbx]
	mov	[rcx], rax
	xor	edx, edx
	test	rax, rax
	jz	2f
	mov	rdx, [rax + SIMPUL_sari]
	and	rdx, r8
	shl	rdx, 3
	add	rdx, [r11]
	cmp	rdx, r10
	je	3f
	mov	[rdx], rcx
2:	cmp	[r10], rcx
	jne	3f
	mov	qword ptr [r10], 0
3:	dec	qword ptr [r11 + PETA_isi]
	lea	A1, [rbx + SIMPUL_kunci]
	call	t_hapus
	mov	A1, rbx
	LEPAS	32
	PULIH	rbx
	LOMPAT	OPERATOR_DELETE
AKHIR c_peta_buang

FUNGSI c_peta_kosong
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	jmp	2f
1:	mov	A1, rbx
	call	c_peta_buang
2:	mov	A2, [rbx + PETA_awal]
	test	A2, A2
	jnz	1b
	LEPAS	32
	PULIH	rbx
	ret
AKHIR c_peta_kosong

FUNGSI c_cadang
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	mov	rax, [rbx]
	mov	rcx, [rbx + VEC_ujung]
	sub	rcx, rax
	cmp	r12, rcx
	jbe	1f
	mov	A1, r12
	PANGGIL	OPERATOR_NEW
	mov	A1, [rbx]
	mov	[rbx], rax
	add	r12, rax
	mov	[rbx + VEC_ujung], r12
	PANGGIL	OPERATOR_DELETE
	mov	rax, [rbx]
1:	mov	[rbx + VEC_akhir], rax
	LEPAS	40
	PULIH	r12
	PULIH	rbx
	ret
AKHIR c_cadang

FUNGSI c_galat_bersih
	PROLOG_SELESAI
	mov	rax, [A1 + database_link_text]
	mov	dword ptr [A1 + database_link_code], 0
	mov	qword ptr [A1 + database_link_text + STR_panjang], 0
	mov	byte ptr [rax], 0
	ret
AKHIR c_galat_bersih
