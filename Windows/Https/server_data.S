#include "macros.inc"

#define INFO 1
#define WARN 2
#define ERROR 3

#define BERKAS "Https/server_data.php"
#define MAKS_BERKAS 65536

#define B_server 0
#define B_port 1
#define B_type 2
#define B_type2 3
#define B_maint 4
#define B_loginurl 5
#define B_meta 6

#define M_panjang 8
#define M_bit 9
#define M_letak 10
#define M_min 12
#define M_maks 14
#define M_UKURAN 16

#define F_nilai 32
#define F_soal 144

.macro MEDAN kunci, bit, letak, min=0, maks=0
81:	.ascii	"\kunci"
82:	.p2align 3, 0
	.byte	82b - 81b, \bit, \letak, 0
	.word	\min, \maks
.endm
.macro CATAT daftar, resep
	mov	A1, \daftar
	lea	A2, [rip + \resep]
	call	catat
.endm
.macro UCAP level, resep
	mov	A1d, \level
	lea	A2, [rip + \resep]
	lea	A3, [rip + tempat]
	call	t_ucap
.endm

	.data
	.p2align 3
tempat:		.quad	0, 0, 0, 0, 0, saringan
saringan:	.quad	saringan + STR_lokal, 0, 0, 0

	.bss
	.p2align 5
	.globl	server_info_now
server_info_now:	.skip	server_info_UKURAN
	.p2align 3
soal:		.skip	24
catatan:	.skip	24

RESEP penutup
	.ascii	"RTENDMARKERBS1001"
	.p2align 3
medan:
	MEDAN	"server", B_server, server_info_server
	MEDAN	"port", B_port, server_info_port, 1, 65535
	MEDAN	"type", B_type, server_info_type, 0, 255
	MEDAN	"type2", B_type2, server_info_type2, 0, 255
	MEDAN	"#maint", B_maint, server_info_maint
	MEDAN	"loginurl", B_loginurl, server_info_loginurl
	MEDAN	"meta", B_meta, server_info_meta
	MEDAN	"maint", B_maint, server_info_maint
medan_akhir:
bawaan:	.byte	server_info_server, 9
	.ascii	"127.0.0.1"
	.byte	server_info_maint, 49
	.ascii	"Server under maintenance. Please try again later."
	.byte	server_info_loginurl, 18
	.ascii	"www.growtopia1.com"
	.byte	server_info_meta, 10
	.ascii	"gtassembly"
bawaan_akhir:
n_berkas:	.asciz	BERKAS
n_rb:		.asciz	"rb"
n_w:		.asciz	"w"
RESEP r_teks
	TEKS	"server|"
	TEKS_STR 0
	TEKS	"\nport|"
	ANGKA_U16 1
	TEKS	"\ntype|"
	ANGKA_U8 2
	TEKS	"\ntype2|"
	ANGKA_U8 3
	TEKS	"\n#maint|"
	TEKS_STR 4
	TEKS	"\nloginurl|"
	TEKS_STR 5
	TEKS	"\nmeta|"
	TEKS_STR 6
	TEKS	"\nRTENDMARKERBS1001"
	.byte	0
RESEP r_bentuk
	TEKS	"baris "
	ANGKA_I32 0
	TEKS	" dilewati, bentuknya bukan kunci|nilai"
	.byte	0
RESEP r_kendali
	TEKS	"baris "
	ANGKA_I32 0
	TEKS	": nilai "
	TEKS_DARI 1
	TEKS	" berisi karakter kendali"
	.byte	0
RESEP r_ulang
	TEKS	"baris "
	ANGKA_I32 0
	TEKS	": "
	TEKS_DARI 1
	TEKS	" ditulis lebih dari sekali, yang terakhir dipakai"
	.byte	0
RESEP r_angka
	TEKS	"baris "
	ANGKA_I32 0
	TEKS	": "
	TEKS_DARI 1
	TEKS	" harus angka "
	ANGKA_U16 3
	TEKS	" sampai "
	ANGKA_U16 4
	TEKS	", bukan \""
	TEKS_STR 5
	TEKS	"\""
	.byte	0
RESEP r_asing
	TEKS	"baris "
	ANGKA_I32 0
	TEKS	": kunci \""
	TEKS_STR 5
	TEKS	"\" tidak dikenal, dilewati"
	.byte	0
RESEP r_tanpa_server
	TEKS	"server|<alamat IP atau nama host> tidak ada atau kosong"
	.byte	0
RESEP r_tanpa_port
	TEKS	"port|<angka> tidak ada"
	.byte	0
RESEP r_tanpa_login
	TEKS	"loginurl|<alamat login> tidak ada"
	.byte	0
RESEP r_bawaan_angka
	TEKS_DARI 1
	TEKS	" tidak ada, dipakai \""
	ANGKA_U8 3
	TEKS	"\""
	.byte	0
RESEP r_bawaan_teks
	TEKS_DARI 1
	TEKS	" tidak ada, dipakai \""
	TEKS_STR 3
	TEKS	"\""
	.byte	0
RESEP r_lapor
	TEKS	BERKAS ": "
	TEKS_STR 0
	.byte	0
RESEP r_dibuat
	TEKS	BERKAS " dibuat dengan nilai bawaan"
	.byte	0
RESEP r_tak_dibuat
	TEKS	BERKAS " tidak bisa dibuat, nilai bawaan tetap dipakai"
	.byte	0
RESEP r_besar
	TEKS	BERKAS " tidak bisa dibaca atau lebih dari 65536 byte"
	.byte	0
RESEP r_perbaiki
	TEKS	"perbaiki " BERKAS ", atau hapus file itu supaya dibuat ulang dengan nilai bawaan"
	RESEP_SELESAI

LOKAL isi_bawaan
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	lea	rbx, [rip + bawaan]
1:	movzx	eax, byte ptr [rbx]
	lea	A1, [rip + server_info_now]
	add	A1, rax
	movzx	A3d, byte ptr [rbx + 1]
	lea	A2, [rbx + 2]
	lea	rbx, [A2 + A3]
	call	t_buat
	lea	rax, [rip + bawaan_akhir]
	cmp	rbx, rax
	jne	1b
	mov	dword ptr [rip + server_info_now + server_info_port], 17091 + (1 << 16) + (1 << 24)
	LEPAS	32
	PULIH	rbx
	ret
AKHIR isi_bawaan
	.section .ctors, "w"
	.p2align 3
	.quad	isi_bawaan
	.text

FUNGSI server_info_to_text
	RUANG	88
	PROLOG_SELESAI
	mov	[rsp + 32], A2
	mov	eax, [A2 + server_info_port]
	mov	[rsp + 40], rax
	shr	eax, 16
	mov	[rsp + 48], rax
	shr	eax, 8
	mov	[rsp + 56], rax
	lea	rax, [A2 + server_info_maint]
	mov	[rsp + 64], rax
	add	rax, server_info_loginurl - server_info_maint
	mov	[rsp + 72], rax
	add	rax, server_info_meta - server_info_loginurl
	mov	[rsp + 80], rax
	lea	A2, [rip + r_teks]
	lea	A3, [rsp + 32]
	call	t_susun_baru
	LEPAS	88
	ret
AKHIR server_info_to_text

LOKAL catat
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A2
	call	t_dorong
	mov	A1, rax
	mov	A2, rbx
	lea	A3, [rip + tempat]
	LEPAS	32
	PULIH	rbx
	jmp	t_susun
AKHIR catat

LOKAL rapikan
	PROLOG_SELESAI
1:	cmp	rsi, rdi
	jae	3f
	mov	al, [rsi]
	inc	rsi
	cmp	al, ' '
	je	1b
	cmp	al, 9
	je	1b
	dec	rsi
2:	mov	al, [rdi - 1]
	dec	rdi
	cmp	al, ' '
	je	2b
	cmp	al, 9
	je	2b
	inc	rdi
3:	ret
AKHIR rapikan

FUNGSI server_info_parse
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	SIMPAN_SIDI
	RUANG	168
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, [rdx + SV_teks]
	mov	r13, [rdx + SV_panjang]
	mov	rbp, r8
	mov	r14, r9
	xor	r15d, r15d
	mov	[rip + tempat], r15
	mov	rax, [rbp + VEC_akhir]
	sub	rax, [rbp]
	mov	[rsp + F_soal], rax
	add	r13, r12
	lea	rax, [r12 + 3]
	cmp	rax, r13
	ja	.Lbaris
	cmp	word ptr [r12], 0xbbef
	jne	.Lbaris
	cmp	byte ptr [r12 + 2], 0xbf
	cmove	r12, rax

.Lbaris:
	cmp	r12, r13
	jae	.Lselesai
	inc	dword ptr [rip + tempat]
	mov	rsi, r12
1:	cmp	r12, r13
	je	2f
	cmp	byte ptr [r12], 10
	je	2f
	inc	r12
	jmp	1b
2:	mov	rdi, r12
	inc	r12
	cmp	rdi, rsi
	je	.Lbaris
	cmp	byte ptr [rdi - 1], 13
	jne	3f
	dec	rdi
3:	lea	rax, [rsi + 17]
	cmp	rax, rdi
	ja	4f
	movdqu	xmm0, [rsi]
	movdqu	xmm1, [rip + penutup]
	pcmpeqb	xmm0, xmm1
	pmovmskb eax, xmm0
	cmp	eax, 0xffff
	jne	4f
	cmp	byte ptr [rsi + 16], '1'
	je	.Lselesai
4:	mov	rdx, rsi
5:	cmp	rdx, rdi
	je	.Ltanpa_nilai
	cmp	byte ptr [rdx], '|'
	je	6f
	inc	rdx
	jmp	5b
6:	mov	[rsp + F_soal + 8], rdi
	mov	rdi, rdx
	inc	rdx
	mov	[rsp + F_soal + 16], rdx
	call	rapikan
	sub	rdi, rsi
	mov	[rip + tempat + 8], rdi
	mov	[rip + tempat + 16], rsi
	lea	r10, [rip + medan]
	lea	r11, [rip + medan_akhir]
	cmp	rdi, 8
	ja	.Lasing
	xor	eax, eax
	mov	rcx, rdi
	jmp	8f
7:	shl	rax, 8
	mov	al, [rsi + rcx]
8:	dec	rcx
	jns	7b
9:	cmp	[r10], rax
	jne	1f
	cmp	[r10 + M_panjang], dil
	je	.Lkenal
1:	add	r10, M_UKURAN
	cmp	r10, r11
	jne	9b
.Lasing:
	mov	A3, rdi
	mov	A2, rsi
	lea	A1, [rip + saringan]
	mov	A4d, 40
	call	t_saring
	CATAT	r14, r_asing
	jmp	.Lbaris
.Ltanpa_nilai:
	call	rapikan
	cmp	rsi, rdi
	je	.Lbaris
	CATAT	r14, r_bentuk
	jmp	.Lbaris

.Lkenal:
	mov	rsi, [rsp + F_soal + 16]
	mov	rdi, [rsp + F_soal + 8]
	movzx	r9d, byte ptr [r10 + M_bit]
	mov	r8d, r9d
	shl	r8d, 4
	lea	r8, [rsp + r8 + F_nilai]
	movzx	r11d, word ptr [r10 + M_maks]
	test	r11d, r11d
	jz	.Lteks
	movzx	r10d, word ptr [r10 + M_min]
	mov	[rip + tempat + 24], r10
	mov	[rip + tempat + 32], r11
	call	rapikan
	xor	edx, edx
	xor	ecx, ecx
	cmp	rsi, rdi
	je	.Lbukan_angka
	cmp	byte ptr [rsi], '-'
	sete	cl
	add	rsi, rcx
	cmp	rsi, rdi
	je	.Lbukan_angka
1:	movzx	eax, byte ptr [rsi]
	sub	eax, '0'
	cmp	eax, 9
	ja	.Lbukan_angka
	lea	edx, [rdx + rdx * 4]
	lea	edx, [rax + rdx * 2]
	cmp	edx, 65535
	ja	.Lbukan_angka
	inc	rsi
	cmp	rsi, rdi
	jne	1b
	neg	ecx
	xor	edx, ecx
	sub	edx, ecx
	cmp	edx, r10d
	jl	.Lbukan_angka
	cmp	edx, r11d
	jg	.Lbukan_angka
	mov	[r8], rdx
	jmp	.Ltercatat
.Lbukan_angka:
	bts	r15d, r9d
	lea	A1, [rip + saringan]
	mov	A2, [rsp + F_soal + 16]
	mov	A3, [rsp + F_soal + 8]
	sub	A3, A2
	mov	A4d, 40
	call	t_saring
	CATAT	rbp, r_angka
	jmp	.Lbaris

.Lteks:
1:	cmp	rsi, rdi
	je	3f
	movzx	eax, byte ptr [rsi]
	inc	rsi
	cmp	eax, 127
	je	2f
	cmp	eax, ' '
	jae	1b
2:	CATAT	rbp, r_kendali
	jmp	.Lbaris
3:	mov	rax, [rsp + F_soal + 16]
	sub	rdi, rax
	mov	[r8], rax
	mov	[r8 + 8], rdi
.Ltercatat:
	bts	r15d, r9d
	jnc	.Lbaris
	CATAT	r14, r_ulang
	jmp	.Lbaris

.Lselesai:
	bt	r15d, B_server
	jnc	1f
	mov	rsi, [rsp + F_nilai]
	mov	rdi, [rsp + F_nilai + 8]
	add	rdi, rsi
	call	rapikan
	cmp	rsi, rdi
	jne	2f
1:	CATAT	rbp, r_tanpa_server
2:	bt	r15d, B_port
	jc	3f
	CATAT	rbp, r_tanpa_port
3:	bt	r15d, B_loginurl
	jc	4f
	CATAT	rbp, r_tanpa_login
4:	lea	r12, [rip + medan + 2 * M_UKURAN]
5:	movzx	eax, byte ptr [r12 + M_bit]
	bt	r15d, eax
	jc	7f
	cmp	eax, B_loginurl
	je	7f
	movzx	eax, byte ptr [r12 + M_panjang]
	mov	[rip + tempat + 8], rax
	mov	[rip + tempat + 16], r12
	movzx	eax, byte ptr [r12 + M_letak]
	add	rax, rbx
	lea	A2, [rip + r_bawaan_teks]
	cmp	word ptr [r12 + M_maks], 0
	je	6f
	mov	al, [rax]
	lea	A2, [rip + r_bawaan_angka]
6:	mov	[rip + tempat + 24], rax
	mov	A1, r14
	call	catat
7:	add	r12, M_UKURAN
	lea	rax, [rip + medan_akhir - M_UKURAN]
	cmp	r12, rax
	jne	5b

	mov	rcx, [rbp + VEC_akhir]
	sub	rcx, [rbp]
	xor	eax, eax
	cmp	rcx, [rsp + F_soal]
	jne	.Lpulang
	lea	r12, [rip + medan]
	lea	r13, [rsp + F_nilai]
1:	movzx	eax, byte ptr [r12 + M_bit]
	bt	r15d, eax
	jnc	4f
	movzx	ebp, byte ptr [r12 + M_letak]
	add	rbp, rbx
	mov	rdx, [r13]
	movzx	eax, word ptr [r12 + M_maks]
	test	eax, eax
	jz	3f
	mov	[rbp], dl
	cmp	eax, 255
	je	4f
	mov	[rbp + 1], dh
	jmp	4f
3:	mov	A1, rbp
	call	t_hapus
	mov	A1, rbp
	mov	A2, [r13]
	mov	A3, [r13 + 8]
	call	t_buat
4:	add	r12, M_UKURAN
	add	r13, 16
	lea	rax, [rip + medan_akhir - M_UKURAN]
	cmp	r12, rax
	jne	1b
	mov	eax, 1
.Lpulang:
	LEPAS	168
	PULIH_SIDI
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR server_info_parse

LOKAL laporkan
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	32
	PROLOG_SELESAI
	mov	r13d, A1d
	mov	r12, A2
	mov	rbx, [r12]
	jmp	2f
1:	mov	[rip + tempat], rbx
	UCAP	r13d, r_lapor
	mov	A1, rbx
	call	t_hapus
	add	rbx, STR_UKURAN
2:	cmp	rbx, [r12 + VEC_akhir]
	jne	1b
	mov	A1, [r12]
	pxor	xmm0, xmm0
	movups	[r12], xmm0
	and	qword ptr [r12 + VEC_ujung], 0
	PANGGIL	OPERATOR_DELETE
	LEPAS	32
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR laporkan

FUNGSI server_info_init
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	72
	PROLOG_SELESAI
	mov	r12, A1
	lea	A1, [rip + n_berkas]
	lea	A2, [rip + n_rb]
	PANGGIL	fopen
	test	rax, rax
	jz	.Lbuat
	mov	rbx, rax
	mov	A1d, MAKS_BERKAS + 1
	PANGGIL	OPERATOR_NEW
	mov	r13, rax
	mov	A1, rax
	mov	A2d, 1
	mov	A3d, MAKS_BERKAS + 1
	mov	A4, rbx
	PANGGIL	fread
	mov	r14, rax
	mov	A1, rbx
	PANGGIL	ferror
	mov	[rsp + 32], eax
	mov	A1, rbx
	PANGGIL	fclose
	xor	ebx, ebx
	cmp	dword ptr [rsp + 32], 0
	jne	1f
	cmp	r14, MAKS_BERKAS
	ja	1f
	mov	A1, r12
	mov	[rsp + 32 + SV_teks], r13
	mov	[rsp + 32 + SV_panjang], r14
	lea	rdx, [rsp + 32]
	lea	r8, [rip + soal]
	lea	r9, [rip + catatan]
	call	server_info_parse
	mov	ebx, eax
	mov	A1d, WARN
	lea	A2, [rip + catatan]
	call	laporkan
	mov	A1d, ERROR
	lea	A2, [rip + soal]
	call	laporkan
	test	ebx, ebx
	jnz	3f
	UCAP	ERROR, r_perbaiki
	jmp	3f
1:	UCAP	ERROR, r_besar
3:	mov	A1, r13
	PANGGIL	OPERATOR_DELETE
	mov	eax, ebx
	jmp	.Lusai

.Lbuat:
	lea	A1, [rsp + 32]
	mov	A2, r12
	call	server_info_to_text
	xor	r13d, r13d
	lea	A1, [rip + n_berkas]
	lea	A2, [rip + n_w]
	PANGGIL	fopen
	mov	rbx, rax
	test	rax, rax
	jz	1f
	mov	A1, [rsp + 32]
	mov	A2d, 1
	mov	A3, [rsp + 32 + STR_panjang]
	mov	A4, rax
	PANGGIL	fwrite
	cmp	rax, [rsp + 32 + STR_panjang]
	sete	r13b
	mov	A1, rbx
	PANGGIL	fclose
	test	eax, eax
	jz	1f
	xor	r13d, r13d
1:	lea	A1, [rsp + 32]
	call	t_hapus
	mov	A1d, WARN
	sub	A1d, r13d
	lea	A2, [rip + r_tak_dibuat]
	lea	rax, [rip + r_dibuat]
	test	r13d, r13d
	cmovnz	A2, rax
	call	t_ucap
	mov	eax, 1
.Lusai:
	LEPAS	72
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR server_info_init
