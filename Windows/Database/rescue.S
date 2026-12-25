#include "macros.inc"
#include "offsets/rescue.inc"

#define INFO 1
#define BERKAS "Database/simpanan_darurat.bin"

#define K_tanda 9
#define K_banyak 41
#define K_UKURAN 45
#define N_TANDA 32
#define MAKS_PARAM 64
#define MAKS_COBA 5
#define JEDA_MS 500

#define EXECUTE database_link_execute
#define QUERY database_link_query
#define HSTMT statement_init_2

.macro UCAP resep
	mov	A1d, INFO
	lea	A2, [rip + \resep]
	lea	A3, [rip + tempat]
	call	t_ucap
.endm
.macro TEMPAT k, r
	mov	[rip + tempat + 8 * \k], \r
.endm

	.data
	.p2align 3
	.globl	rescue_path
rescue_path:	.quad	n_berkas
	KALIMAT	k_sesi, "SELECT token FROM server_session WHERE id = 1"
	KALIMAT	k_baru, "INSERT INTO server_session (id, token) VALUES (1, ?) ON DUPLICATE KEY UPDATE token = VALUES(token)"
	KALIMAT	k_titik, "SAVEPOINT pekerjaan"
	KALIMAT	k_mundur, "ROLLBACK TO SAVEPOINT pekerjaan"
tulisan:	.quad	tulisan + STR_lokal, 0, 0, 0
alasan:		.quad	alasan + STR_lokal, 0, 0, 0
perekam:	.skip	database_link_text
		.quad	perekam + database_link_text + STR_lokal, 0, 0, 0
		.skip	database_link_recording - database_link_text - STR_UKURAN
		.quad	0, 0, catat, catat
		.skip	database_link_UKURAN - database_link_recording - 32
kepala:		.ascii	"GTSIMPAN1"
sesi:		.skip	N_TANDA
banyak:		.long	0

	.bss
	.p2align 4
ikat:		.skip	MAKS_PARAM * BIND_UKURAN
tanda_lalu:	.skip	N_TANDA
n_lalu:		.quad	0
tanda_baru:	.skip	N_TANDA
acak:		.skip	16
kalimat:	.skip	STR_UKURAN
tempat:		.skip	16
awal:		.quad	0
akhir:		.quad	0
jumlah:		.long	0
ditolak:	.long	0

RESEP n_berkas
	.asciz	BERKAS
n_draf:		.asciz	BERKAS ".tmp"
n_rusak:	.asciz	BERKAS ".rusak"
n_basi:		.asciz	BERKAS ".basi"
n_rb:		.asciz	"rb"
n_wb:		.asciz	"wb"
digit:		.ascii	"0123456789abcdef"
RESEP r_draf
	TEKS	"[db] " BERKAS ".tmp tidak bisa ditulis"
	.byte	0
RESEP r_pindah
	TEKS	"[db] " BERKAS " tidak bisa ditulis: kode "
	ANGKA_U32 0
	.byte	0
RESEP r_rusak
	TEKS	"[db] " BERKAS " TIDAK dijalankan: isinya rusak. berkasnya dipindah ke " BERKAS ".rusak"
	.byte	0
RESEP r_basi
	TEKS	"[db] " BERKAS " TIDAK dijalankan: database sudah dipakai sesudah berkas ini dibuat, atau ini database lain. berkasnya dipindah ke " BERKAS ".basi"
	.byte	0
RESEP r_tetap
	TEKS	"[db] " BERKAS " TIDAK dijalankan karena rusak atau basi, dan tetap di tempatnya: kode "
	ANGKA_U32 0
	.byte	0
RESEP r_tolak
	TEKS	"[db] satu simpanan darurat ditolak dan dilewati: "
	TEKS_STR 0
	.byte	0
RESEP r_gagal
	TEKS	"[db] sesi baru tidak bisa dimulai: "
	TEKS_STR 0
	.byte	0
RESEP r_gagal_simpan
	TEKS	"[db] sesi baru tidak bisa dimulai, " BERKAS " belum dijalankan dan tetap disimpan: "
	TEKS_STR 0
	.byte	0
RESEP r_jadi
	TEKS	"[db] "
	ANGKA_U32 0
	TEKS	" simpanan darurat dari sesi sebelumnya sudah ditulis ke database"
	.byte	0
RESEP r_jadi_tolak
	TEKS	"[db] "
	ANGKA_U32 0
	TEKS	" simpanan darurat dari sesi sebelumnya sudah ditulis ke database, "
	ANGKA_U32 1
	TEKS	" ditolak"
	RESEP_SELESAI

LOKAL tambah
	PROLOG_SELESAI
	mov	A3, A2
	mov	A2, A1
	lea	A1, [rip + tulisan]
	LOMPAT	STRING_APPEND
AKHIR tambah

LOKAL fnv
	PROLOG_SELESAI
	add	A2, A1
	movabs	rax, 0xcbf29ce484222325
	movabs	r10, 0x100000001b3
	jmp	2f
1:	movzx	r11d, byte ptr [A1]
	inc	A1
	xor	rax, r11
	imul	rax, r10
2:	cmp	A1, A2
	jne	1b
	ret
AKHIR fnv

LOKAL pindah
	RUANG	40
	PROLOG_SELESAI
	mov	r8d, 9
	PANGGIL_DLL	MoveFileExA
	test	eax, eax
	mov	eax, 0
	jnz	1f
	PANGGIL_DLL	GetLastError
1:	LEPAS	40
	ret
AKHIR pindah

LOKAL catat
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	RUANG	56
	PROLOG_SELESAI
	mov	r13, A2
	mov	rbx, [A3]
	mov	r12, [A4]
	inc	dword ptr [rip + banyak]
	mov	eax, [r13 + STR_panjang]
	mov	[rsp + 32], eax
	lea	A1, [rsp + 32]
	mov	A2d, 4
	call	tambah
	mov	A1, [r13]
	mov	A2, [r13 + STR_panjang]
	call	tambah
	mov	[rsp + 32], r12d
	lea	A1, [rsp + 32]
	mov	A2d, 4
	call	tambah
	jmp	2f
1:	mov	A1, rbx
	PANGGIL	bind_size
	mov	rbp, rax
	mov	edx, [rbx + BIND_buffer_type]
	mov	[rsp + 32], edx
	cmp	byte ptr [rbx + BIND_is_unsigned], 0
	setne	byte ptr [rsp + 36]
	mov	[rsp + 37], eax
	lea	A1, [rsp + 32]
	mov	A2d, 9
	call	tambah
	mov	A1, [rbx + BIND_buffer]
	mov	A2, rbp
	call	tambah
	add	rbx, BIND_UKURAN
	dec	r12
2:	test	r12, r12
	jnz	1b
	LEPAS	56
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR catat

FUNGSI rescue_store
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, [A1]
	mov	r12, [A1 + VEC_akhir]
	and	dword ptr [rip + banyak], 0
	cmp	byte ptr [rip + sesi], 0
	je	5f
	and	qword ptr [rip + tulisan + STR_panjang], 0
	lea	A1, [rip + kepala]
	mov	A2d, K_UKURAN
	call	tambah
	jmp	2f
1:	mov	A1, [rbx]
	add	rbx, 8
	lea	A2, [rip + perekam]
	call	[A1 + 24]
2:	cmp	rbx, r12
	jne	1b
	mov	eax, [rip + banyak]
	test	eax, eax
	jz	5f
	mov	A1, [rip + tulisan]
	mov	[A1 + K_banyak], eax
	mov	A2, [rip + tulisan + STR_panjang]
	call	fnv
	mov	[rsp + 32], rax
	lea	A1, [rsp + 32]
	mov	A2d, 8
	call	tambah

	lea	A1, [rip + n_draf]
	lea	A2, [rip + n_wb]
	PANGGIL	fopen
	mov	rbx, rax
	test	rax, rax
	jz	3f
	mov	A1, [rip + tulisan]
	mov	A2d, 1
	mov	A3, [rip + tulisan + STR_panjang]
	mov	A4, rbx
	PANGGIL	fwrite
	mov	r12, rax
	mov	A1, rbx
	PANGGIL	fclose
	test	eax, eax
	jnz	3f
	cmp	r12, [rip + tulisan + STR_panjang]
	jne	3f
	lea	A1, [rip + n_draf]
	lea	A2, [rip + n_berkas]
	call	pindah
	test	eax, eax
	jz	5f
	TEMPAT	0, rax
	UCAP	r_pindah
	jmp	4f
3:	UCAP	r_draf
4:	and	dword ptr [rip + banyak], 0
5:	mov	eax, [rip + banyak]
	LEPAS	40
	PULIH	r12
	PULIH	rbx
	ret
AKHIR rescue_store

FUNGSI rescue_discard
	PROLOG_SELESAI
	lea	A1, [rip + n_berkas]
	LOMPAT	remove
AKHIR rescue_discard

LOKAL isi_ikat
	PROLOG_SELESAI
	pxor	xmm0, xmm0
	mov	eax, BIND_UKURAN - 16
1:	movups	[A1 + rax], xmm0
	sub	eax, 16
	jns	1b
	movups	[A1], xmm0
	mov	[A1 + BIND_buffer], A2
	mov	[A1 + BIND_buffer_length], A3d
	mov	[A1 + BIND_buffer_type], A4d
	ret
AKHIR isi_ikat

LOKAL sesi_lalu
	SIMPAN	rbx
	RUANG	((32 + statement_UKURAN + BIND_UKURAN + 15) & -16)
	PROLOG_SELESAI
	mov	A2, A1
	lea	A1, [rsp + 32]
	lea	A3, [rip + k_sesi]
	PANGGIL	HSTMT
	lea	A1, [rsp + 32 + statement_UKURAN]
	lea	A2, [rip + tanda_lalu]
	mov	A3d, N_TANDA
	mov	A4d, BIND_STRING
	call	isi_ikat
	xor	ebx, ebx
	lea	rax, [rip + n_lalu]
	mov	[rax], rbx
	mov	[rsp + 32 + statement_UKURAN + BIND_length], rax
	lea	A1, [rsp + 32]
	xor	A2d, A2d
	lea	A3, [rsp + 32 + statement_UKURAN]
	call	t_tanya
	dec	eax
	js	2f
	jnz	1f
	mov	[rip + n_lalu], rbx
1:	mov	A1, [rsp + 32 + statement_pStmt]
	PANGGIL	mysql_stmt_errno
	test	eax, eax
	sete	bl
2:	lea	A1, [rsp + 32]
	PANGGIL	statement_destroy
	mov	eax, ebx
	LEPAS	((32 + statement_UKURAN + BIND_UKURAN + 15) & -16)
	PULIH	rbx
	ret
AKHIR sesi_lalu

LOKAL ambil
	PROLOG_SELESAI
	mov	rdx, r12
	mov	rcx, r13
	sub	rcx, r12
	cmp	rcx, rax
	jb	1f
	add	r12, rax
1:	ret
AKHIR ambil

LOKAL susuri
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	56
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, [rip + awal]
	mov	r13, [rip + akhir]
	mov	r14d, [rip + jumlah]
.Lsatu:	sub	r14d, 1
	jb	.Lhabis
	mov	eax, 4
	call	ambil
	jb	.Lcacat
	mov	eax, [rdx]
	mov	r15d, eax
	call	ambil
	jb	.Lcacat
	mov	rbp, rdx
	cmp	r15d, 7
	jb	.Lcacat
	mov	eax, [rdx]
	cmp	eax, 0x41445055
	mov	ecx, 0x20455441
	je	1f
	cmp	eax, 0x45534e49
	mov	ecx, 0x20545245
	jne	.Lcacat
1:	cmp	[rdx + 3], ecx
	jne	.Lcacat
	mov	eax, 4
	call	ambil
	jb	.Lcacat
	mov	eax, [rdx]
	cmp	eax, MAKS_PARAM
	ja	.Lcacat
	mov	[rsp + 32], eax
	mov	[rsp + 36], eax
	lea	rax, [rip + ikat]
	jmp	3f
2:	mov	eax, 9
	call	ambil
	jb	.Lcacat
	mov	r11, rdx
	mov	eax, [r11 + 5]
	call	ambil
	jb	.Lcacat
	mov	A2, rdx
	xor	A1d, A1d
	mov	A3d, [r11 + 5]
	test	A3d, A3d
	cmovz	A2, A1
	mov	A1, [rsp + 40]
	mov	A4d, [r11]
	call	isi_ikat
	cmp	byte ptr [r11 + 4], 0
	setne	byte ptr [A1 + BIND_is_unsigned]
	lea	rax, [A1 + BIND_UKURAN]
3:	mov	[rsp + 40], rax
	sub	dword ptr [rsp + 36], 1
	jae	2b
	test	rbx, rbx
	jz	.Lsatu

	mov	A1, rbx
	lea	A2, [rip + k_titik]
	PANGGIL	QUERY
	test	al, al
	jz	.Lcacat
	lea	A1, [rip + kalimat]
	mov	A2, rbp
	mov	A3d, r15d
	call	t_buat
	mov	A1, rbx
	lea	A2, [rip + kalimat]
	lea	A3, [rip + ikat]
	mov	A4d, [rsp + 32]
	PANGGIL	EXECUTE
	movzx	ebp, al
	lea	A1, [rip + kalimat]
	call	t_hapus
	test	ebp, ebp
	jnz	.Lsatu
	mov	A1d, [rbx + database_link_code]
	PANGGIL	classify_db_error
	cmp	al, GALAT_TETAP
	jne	.Lcacat
	inc	dword ptr [rip + ditolak]
	lea	rax, [rbx + database_link_text]
	TEMPAT	0, rax
	UCAP	r_tolak
	mov	A1, rbx
	lea	A2, [rip + k_mundur]
	PANGGIL	QUERY
	test	al, al
	jnz	.Lsatu
.Lcacat:
	xor	eax, eax
	jmp	1f
.Lhabis:
	xor	eax, eax
	cmp	r12, r13
	sete	al
1:	LEPAS	56
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR susuri

LOKAL mulai_sesi
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	and	dword ptr [rip + ditolak], 0
	PANGGIL	database_link_begin
	test	al, al
	jz	1f
	mov	A1, rbx
	call	susuri
	test	al, al
	jz	1f
	lea	A1, [rip + ikat]
	lea	A2, [rip + tanda_baru]
	mov	A3d, N_TANDA
	mov	A4d, BIND_STRING
	call	isi_ikat
	mov	A1, rbx
	lea	A2, [rip + k_baru]
	lea	A3, [rip + ikat]
	mov	A4d, 1
	PANGGIL	EXECUTE
	test	al, al
	jz	1f
	mov	A1, rbx
	PANGGIL	database_link_commit
1:	LEPAS	32
	PULIH	rbx
	ret
AKHIR mulai_sesi

FUNGSI rescue_resume
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	xor	r13d, r13d
	call	sesi_lalu
	test	eax, eax
	jz	.Lgagal
	mov	[rip + jumlah], r13d
	mov	[rip + awal], r13
	mov	[rip + akhir], r13
	lea	A1, [rip + n_berkas]
	xor	A2d, A2d
	PANGGIL	access
	test	eax, eax
	jnz	.Ltanda

	lea	A1, [rip + n_berkas]
	lea	A2, [rip + n_rb]
	PANGGIL	fopen
	test	rax, rax
	jz	.Lrusak
	mov	r12, rax
	mov	A1, rax
	xor	A2d, A2d
	mov	A3d, 2
	PANGGIL	fseek
	mov	A1, r12
	PANGGIL	ftell
	xor	r14d, r14d
	test	eax, eax
	cmovns	r14d, eax
	mov	A1, r12
	PANGGIL	rewind
	lea	A1, [r14 + 1]
	PANGGIL	OPERATOR_NEW
	mov	r13, rax
	mov	A1, rax
	mov	A2d, 1
	mov	A3, r14
	mov	A4, r12
	PANGGIL	fread
	mov	[rsp + 32], rax
	mov	A1, r12
	PANGGIL	fclose
	cmp	[rsp + 32], r14
	jne	.Lrusak
	sub	r14, 8
	cmp	r14, K_UKURAN
	jl	.Lrusak
	mov	A1, r13
	mov	A2, r14
	call	fnv
	cmp	rax, [r13 + r14]
	jne	.Lrusak
	mov	rax, [rip + kepala]
	cmp	rax, [r13]
	jne	.Lrusak
	cmp	byte ptr [r13 + 8], '1'
	jne	.Lrusak
	mov	eax, [r13 + K_banyak]
	mov	[rip + jumlah], eax
	lea	rax, [r13 + K_UKURAN]
	mov	[rip + awal], rax
	add	r14, r13
	mov	[rip + akhir], r14
	xor	A1d, A1d
	call	susuri
	test	al, al
	jz	.Lrusak
	cmp	dword ptr [rip + n_lalu], N_TANDA
	jne	.Lbasi
	movdqu	xmm0, [r13 + K_tanda]
	movdqu	xmm1, [r13 + K_tanda + 16]
	pcmpeqb	xmm0, [rip + tanda_lalu]
	pcmpeqb	xmm1, [rip + tanda_lalu + 16]
	pand	xmm0, xmm1
	pmovmskb eax, xmm0
	cmp	eax, 0xffff
	je	.Ltanda
.Lbasi:	lea	A2, [rip + n_basi]
	lea	r12, [rip + r_basi]
	jmp	1f
.Lrusak:
	lea	A2, [rip + n_rusak]
	lea	r12, [rip + r_rusak]
1:	and	dword ptr [rip + jumlah], 0
	mov	rax, [rip + awal]
	mov	[rip + akhir], rax
	lea	A1, [rip + n_berkas]
	call	pindah
	TEMPAT	0, rax
	test	eax, eax
	lea	rax, [rip + r_tetap]
	cmovnz	r12, rax
	mov	A1d, INFO
	mov	A2, r12
	lea	A3, [rip + tempat]
	call	t_ucap

.Ltanda:
	lea	A1, [rip + acak]
	mov	A2d, 16
	PANGGIL	RAND_bytes
	cmp	eax, 1
	jne	.Lgagal
	lea	r8, [rip + acak]
	lea	r9, [rip + tanda_baru]
	lea	r10, [rip + digit]
	xor	ecx, ecx
1:	movzx	eax, byte ptr [r8 + rcx]
	mov	edx, eax
	shr	edx, 4
	and	eax, 15
	mov	dl, [r10 + rdx]
	mov	al, [r10 + rax]
	mov	[r9 + rcx * 2], dl
	mov	[r9 + rcx * 2 + 1], al
	inc	ecx
	cmp	ecx, 16
	jne	1b

	mov	r14d, MAKS_COBA
2:	mov	A1, rbx
	call	mulai_sesi
	test	al, al
	jnz	4f
	lea	A1, [rip + alasan]
	lea	A2, [rbx + database_link_text]
	PANGGIL	_ZNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEE9_M_assignERKS4_
	mov	A1d, [rbx + database_link_code]
	PANGGIL	classify_db_error
	movzx	r12d, al
	mov	A1, rbx
	PANGGIL	database_link_rollback
	cmp	r12d, GALAT_TETAP
	je	3f
	dec	r14d
	jz	3f
	mov	A1d, JEDA_MS
	call	t_tidur
	jmp	2b
3:	lea	rax, [rip + alasan]
	TEMPAT	0, rax
	lea	A2, [rip + r_gagal]
	lea	rax, [rip + r_gagal_simpan]
	cmp	dword ptr [rip + jumlah], 0
	cmovne	A2, rax
	mov	A1d, INFO
	lea	A3, [rip + tempat]
	call	t_ucap
.Lgagal:
	xor	ebx, ebx
	jmp	5f

4:	mov	ebx, 1
	movups	xmm0, [rip + tanda_baru]
	movups	xmm1, [rip + tanda_baru + 16]
	movups	[rip + sesi], xmm0
	movups	[rip + sesi + 16], xmm1
	mov	eax, [rip + jumlah]
	test	eax, eax
	jz	5f
	mov	r12d, [rip + ditolak]
	sub	eax, r12d
	TEMPAT	0, rax
	TEMPAT	1, r12
	call	rescue_discard
	lea	A2, [rip + r_jadi]
	lea	rax, [rip + r_jadi_tolak]
	test	r12d, r12d
	cmovnz	A2, rax
	mov	A1d, INFO
	lea	A3, [rip + tempat]
	call	t_ucap
5:	mov	A1, r13
	PANGGIL	OPERATOR_DELETE
	mov	eax, ebx
	LEPAS	40
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR rescue_resume
