#include "macros.inc"
#include "offsets/auth.inc"

#define KONEKSI 5
#define TIPE_LONG 3
#define TIPE_LONGLONG 8
#define TIPE_STRING 254
#define DB_ok 0
#define DB_not_found 1
#define DB_duplicate 3
#define DB_error 4

#define PANJANG_HASH 90
#define MAKS_PASSWORD 128
#define MAKS_TOKEN 8192
#define MAKS_POLOS 6144

#define SH_ln 0
#define SH_r 4
#define SH_p 8
#define SH_garam 16
#define SH_hash 32
#define SH_UKURAN 64

#define MAP_kepala 8
#define MAP_akar 16
#define MAP_kiri 24
#define MAP_jumlah 40
#define MAP_UKURAN 48
#define S_kunci 32
#define S_nilai 64
#define S_UKURAN 88
#define MAKS_CATATAN 4096

#define S_gagal 64
#define S_terakhir 72
#define S_sampai 80
#define S_waktu 64
#define S_kali 72

#define L_id 0
#define L_player 8
#define L_jawab 16
#define L_uid 24
#define L_daftar 28
#define L_polos 29
#define L_hasil 30
#define L_account_name 32
#define L_kunci 144
#define L_alamat 256
#define L_baru 320
#define L_password_n 488
#define L_pilihan_n 496
#define L_simpan_n 504
#define L_password 512
#define L_pilihan 640
#define L_simpan 768
#define L_UKURAN 1792
#define L_rahasia L_baru
#define MAKS_ANTRE 64
#define LOKET_BANYAK (MAKS_ANTRE + 2)

#define STR _ZNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEEE
#define SV St17basic_string_viewIcSt11char_traitsIcEE

.macro AMBIL_SV teks, ujung, win, panjang, isi
	mov	\ujung, [\win + SV_panjang]
	mov	\teks, [\win + SV_teks]
	add	\ujung, \teks
.endm

.macro STR_TETAP nama, isi:vararg
	.p2align 3
\nama:	.quad	771f, 772f - 771f, 772f - 771f, 0
771:	.ascii	\isi
772:	.byte	0
.endm

.macro STR_SIAP letak
	lea	rax, [\letak + STR_UKURAN]
	mov	[\letak], rax
	mov	qword ptr [\letak + STR_panjang], 0
	mov	qword ptr [\letak + STR_lokal], 4096
.endm

.macro BERI_SV panjang, teks, letak
	mov	[rsp + \letak], \panjang
	mov	[rsp + \letak + 8], \teks
	lea	rcx, [rsp + \letak]
.endm
.macro KOSONG nama, byte
	.p2align 3
\nama:	.skip	\byte
.endm

	.data
STR_TETAP teks_kosong, ""
STR_TETAP teks_sibuk, "`4Server sedang sibuk.`` Coba lagi sebentar lagi."
STR_TETAP teks_dipakai, "`4GrowID itu sudah dipakai."
STR_TETAP teks_jaringan, "`4Terlalu banyak akun baru dari jaringan ini.`` Coba lagi nanti."
STR_TETAP sql_akun, "SELECT uid, growid, password FROM peer WHERE growid = ? LIMIT 1"
STR_TETAP sql_ganti, "UPDATE peer SET password = ? WHERE uid = ? AND password = ?"
STR_TETAP sql_hitung, "SELECT COUNT(*) FROM peer WHERE password LIKE 'scrypt$%'"
	.p2align 3
percobaan:
	.quad	0, 0, 0, percobaan + 8, percobaan + 8, 0
	.quad	0, 0, 0, percobaan + 56, percobaan + 56, 0
pendaftaran:
	.quad	0
	.quad	0, 0, 0, pendaftaran + 16, pendaftaran + 16, 0
hasil_kosong:
	.quad	0, teks_kosong + 24, 0, 0, 0, teks_kosong + 24, 0, 0, 0
pesan_gagal:
	.quad	3, 1f, 2f - 1f, 2f - 1f, 0, 0
1:	.ascii	"action|logon_fail\n"
2:	.byte	0
	.p2align 3
loket_tulis:	.quad	loket
loket_ambil:	.quad	loket

	.bss
KOSONG tempat_tetap, 24
KOSONG tiket, 24
KOSONG catat_sejak, 8
KOSONG catat_baris, 4
KOSONG catat_lewat, 4
KOSONG putus_berikut, 8
KOSONG masuk, 8
KOSONG dijawab, 4
KOSONG dihitung, 4
KOSONG berhenti, 1
KOSONG menyala, 1
KOSONG diumumkan, 1
KOSONG benang, 8
KOSONG isyarat, 64
KOSONG token_polos, 6160
loket:	.skip	LOKET_BANYAK * L_UKURAN

RESEP r_p
	TEKS	"p:"
	TEKS_STR 1
	TEKS	"|"
	TEKS_STR 0
	.byte	0
r_i:	TEKS	"i:"
	TEKS_STR 1
	.byte	0
r_a:	TEKS	"a:"
	TEKS_STR 0
	.byte	0
r_ipv4:	ANGKA_U16 0
	TEKS	"."
	ANGKA_U16 1
	TEKS	"."
	ANGKA_U16 2
	TEKS	"."
	ANGKA_U16 3
	.byte	0
r_ipv6:	ANGKA_U16 0
	TEKS	":"
	ANGKA_U16 1
	TEKS	":"
	ANGKA_U16 2
	TEKS	":"
	ANGKA_U16 3
	.byte	0
r_lewat:
	TEKS	"[auth] "
	ANGKA_I32 0
	TEKS	" catatan lain tidak ditampilkan"
	.byte	0
r_akun_baru:
	TEKS	"[auth] akun baru "
	TEKS_STR 0
	TEKS	" (uid "
	ANGKA_I32 1
	TEKS	") dari "
	TEKS_STR 2
	.byte	0
r_salah:
	TEKS	"[auth] password salah atau akun tidak ada: "
	TEKS_STR 0
	TEKS	" dari "
	TEKS_STR 1
	.byte	0
r_jadi_hash:
	TEKS	"[auth] password "
	TEKS_STR 0
	TEKS	" (uid "
	ANGKA_I32 1
	TEKS	") sekarang disimpan sebagai hash"
	.byte	0
r_diputus:
	TEKS	"[auth] koneksi dari "
	TEKS_STR 0
	TEKS	" diputus: tidak login dalam 60 detik"
	.byte	0
r_daftar_ditolak:
	TEKS	"[auth] pendaftaran dari "
	TEKS_STR 0
	TEKS	" ditolak: batas per jam tercapai"
	.byte	0
r_ditahan:
	TEKS	"[auth] login "
	TEKS_STR 0
	TEKS	" dari "
	TEKS_STR 1
	TEKS	" ditahan "
	ANGKA_I64 2
	TEKS	" detik: terlalu banyak percobaan"
	.byte	0
r_tunggu:
	TEKS	"`4Terlalu banyak percobaan.`` Tunggu "
	ANGKA_I64 2
	TEKS	" detik."
	.byte	0
r_masalah:
	TEKS	"`4"
	TEKS_DARI 0
	.byte	0
r_penuh:
	TEKS	"[auth] antrean login penuh"
	.byte	0
r_galat:
	TEKS	"[auth] login dari "
	TEKS_STR 0
	TEKS	" gagal: "
	TEKS_DARI 1
	.byte	0
r_password:
	TEKS	"password:"
	ANGKA_I32 0
	.byte	0
r_sudah_hash:
	TEKS	"[auth] PERINGATAN: password "
	ANGKA_I64 0
	TEKS	" akun sudah berupa hash. akun itu akan ditolak oleh halaman login luar"
	.byte	0
r_tiket:
	TEKS	"[auth] tiket uid "
	ANGKA_I32 0
	TEKS	" dari "
	TEKS_STR 1
	TEKS	" "
	TEKS_DARI 2
	TEKS	": "
	TEKS_DARI 4
	TEKS	" (UUIDToken "
	TEKS_STR 6
	TEKS	", token "
	TEKS_STR 7
	TEKS	")"
	.byte	0
r_karakter:
	ANGKA_I64 0
	TEKS	" karakter"
	.byte	0
r_tidak_ada:
	TEKS	"tidak ada"
	.byte	0
r_tolak:
	TEKS	"action|log\nmsg|"
	TEKS_STR 0
	.byte	0

.macro SEBAB isi
	.byte	782f - 781f
781:	.ascii	"\isi"
782:
.endm
sebab:	SEBAB	"UUIDToken cocok"
	SEBAB	"token dan alamat cocok, tanpa UUIDToken"
	SEBAB	"hanya uid dan alamat (GT_TICKET_RELAXED)"
	SEBAB	"tidak ada tiket untuk uid ini; client harus login dari awal"
	SEBAB	"UUIDToken atau token salah"
	SEBAB	"tiket kedaluwarsa"
	SEBAB	"tiket sudah dipakai"
	SEBAB	"alamat berbeda dari saat password diperiksa, dan UUIDToken tidak ada"
	SEBAB	"terlalu banyak token salah"
	SEBAB	"UUIDToken dan token tidak dikirim balik; bila ini client asli, jalankan server dengan GT_TICKET_RELAXED=1"
t_ditolak:	.ascii	"DITOLAK"
t_diterima:	.ascii	"diterima"

r_umum_hash:
	TEKS	"[auth] password disimpan sebagai hash scrypt. halaman login yang membaca tabel peer sendiri tidak bisa dipakai; "
	TEKS	"untuk itu jalankan dengan GT_PASSWORD_HASH=0 sebelum ada pemain yang login"
	.byte	0
r_umum_polos:
	TEKS	"[auth] PERINGATAN: password disimpan sebagai teks biasa, karena halaman login luar membandingkannya sendiri"
	.byte	0

env_daftar:	.asciz	"GT_MAX_REGISTER_PER_HOUR"
env_hash:	.asciz	"GT_PASSWORD_HASH"
env_longgar:	.asciz	"GT_TICKET_RELAXED"
alamat_luar:	.ascii	"www.growtopia1.com:8443"
#define PANJANG_LUAR 23

m_panjang:	.asciz	"GrowID harus 3 sampai 18 karakter."
m_huruf:	.asciz	"GrowID hanya boleh huruf dan angka."
m_pengelola:	.asciz	"GrowID itu tidak boleh dipakai."
m_pendek:	.asciz	"Password paling sedikit 6 karakter."
m_kepanjangan:	.asciz	"Password paling banyak 64 karakter."
m_karakter:	.asciz	"Password tidak boleh berisi spasi atau salah satu dari | ` & % + ;"

digit:		.ascii	"0123456789ABCDEF"
digit_mirip:	.ascii	"oi2eas6t89"

pengelola:
.irp nama, admin, admins, administrator, mod, mods, moderator, dev, deveioper, owner, staff, support, heiper, system, sistem, server, consoie, officiai, resmi, growtopia, gtassembly, assembiytopia, ubisoft, hamumu
	SEBAB	"\nama"
.endr
	.byte	0

bentuk_hash:	.ascii	"scrypt$ln="
		.byte	17
		.ascii	",r="
		.byte	8
		.ascii	",p="
		.byte	16
awal_hash:	.ascii	"scrypt$ln=15,r=8,p=1$"

.macro URUT dari, banyak
	.set	n_, \dari
	.rept	\banyak
	.byte	n_
	.set	n_, n_ + 1
	.endr
.endm
arti64:	.fill	9, 1, 66
	.byte	64
	.fill	3, 1, 66
	.byte	64
	.fill	18, 1, 66
	.byte	64
	.fill	4, 1, 66
	.byte	67
	.fill	5, 1, 66
	.byte	62, 66, 62, 66, 63
	URUT	52, 10
	.byte	66, 66, 66, 65, 66, 66, 66
	URUT	0, 26
	.byte	66, 66, 66, 66, 63, 66
	URUT	26, 26
	.fill	133, 1, 66

	.p2align 3

huruf_password:
	.quad	0xfffffffe00000000 - (1 << 0x25) - (1 << 0x26) - (1 << 0x2b) - (1 << 0x3b)
	.quad	0x7fffffffffffffff - (1 << 0x20) - (1 << 0x3c), 0, 0
seribu:	.float	1000.0
RESEP_SELESAI

LOKAL heksa
	PROLOG_SELESAI
	lea	r9d, [rcx - '0']
	cmp	r9d, 10
	jb	1f
	or	ecx, 0x20
	sub	ecx, 'a'
	lea	r9d, [rcx + 10]
	cmp	ecx, 6
1:	ret
AKHIR heksa

LOKAL huruf_url
	PROLOG_SELESAI
	movzx	eax, byte ptr [rsi]
	inc	rsi
	cmp	al, '%'
	jne	1f
	lea	rcx, [rsi + 1]
	cmp	rcx, r11
	jae	1f
	movzx	ecx, byte ptr [rsi]
	call	heksa
	jnc	1f
	mov	r10d, r9d
	movzx	ecx, byte ptr [rsi + 1]
	call	heksa
	jnc	1f
	shl	r10d, 4
	lea	eax, [r10 + r9]
	add	rsi, 2
	stc
	ret
1:	clc
	ret
AKHIR huruf_url

LOKAL dekode_url
	PROLOG_SELESAI
	xor	r8d, r8d
	jmp	2f
1:	call	huruf_url
	adc	r8d, 0
	stosb
2:	cmp	rsi, r11
	jb	1b
	ret
AKHIR dekode_url

LOKAL basis64
	SIMPAN	rbx
	SIMPAN	rbp
	PROLOG_SELESAI
	xor	ebx, ebx
	xor	ebp, ebp
1:	cmp	rsi, r11
	jae	3f
	movzx	eax, byte ptr [rsi]
	inc	rsi
6:	lea	rcx, [rip + arti64]
	movzx	eax, byte ptr [rcx + rax]
	cmp	eax, 64
	jb	2f
	je	1b
	cmp	eax, 66
	je	.Lbukan64
	ja	7f
	mov	ebp, eax
	jmp	1b
7:	dec	rsi
	call	huruf_url
	jc	6b
	jmp	.Lbukan64
2:	test	ebp, ebp
	jnz	.Lbukan64
	shl	edx, 6
	or	edx, eax
	inc	rbx
	lea	ecx, [rbx + rbx]
	neg	ecx
	and	ecx, 6
	cmp	ecx, 6
	je	1b
	dec	r8
	js	.Lbukan64
	mov	eax, edx
	shr	eax, cl
	stosb
	jmp	1b
3:	test	rbx, rbx
	jz	.Lbukan64
	and	ebx, 3
	xor	eax, eax
	cmp	ebx, 1
	setne	al
	jmp	4f
.Lbukan64:
	xor	eax, eax
4:	PULIH	rbp
	PULIH	rbx
	ret
AKHIR basis64

LOKAL angka
	PROLOG_SELESAI
	xor	eax, eax
	mov	r10d, 0x80000000
1:	cmp	rsi, r11
	jae	2f
	movzx	ecx, byte ptr [rsi]
	sub	ecx, '0'
	cmp	ecx, 9
	ja	2f
	inc	rsi
	lea	rax, [rax + rax * 4]
	lea	rax, [rcx + rax * 2]
	cmp	rax, r10
	cmova	rax, r10
	jmp	1b
2:	ret
AKHIR angka

LOKAL angka_utuh
	PROLOG_SELESAI
	call	angka
	xor	ecx, ecx
	cmp	rsi, r11
	cmovne	eax, ecx
	test	eax, eax
	cmovs	eax, ecx
	ret
AKHIR angka_utuh

FUNGSI auth_find_field
	SIMPAN_SIDI
	PROLOG_SELESAI
	mov	rax, A1
	mov	r9, [r8 + SV_panjang]
	mov	r8, [r8 + SV_teks]
	AMBIL_SV rsi, r11, rdx, rsi, rdx
	mov	byte ptr [rax + 16], 0
	xor	edx, edx
.Lpotongan:
	mov	rcx, rsi
1:	cmp	rcx, r11
	je	2f
	cmp	byte ptr [rcx], '|'
	je	2f
	cmp	byte ptr [rcx], 10
	je	2f
	inc	rcx
	jmp	1b
2:	mov	r10, rcx
	sub	rcx, rsi
	jz	3f
	cmp	byte ptr [r10 - 1], 13
	jne	3f
	dec	rcx
3:	test	dl, 2
	jz	5f
	test	dl, 1
	jnz	4f
	cmp	byte ptr [rax + 16], 0
	jne	5f
4:	mov	[rax + SV_panjang], rcx
	mov	[rax + SV_teks], rsi
	mov	byte ptr [rax + 16], 1
	test	dl, 1
	jnz	.Lketemu
5:	and	edx, 1
	xor	edx, 1
	cmp	rcx, r9
	jne	6f
	mov	rdi, r8
	repe	cmpsb
	jne	6f
	or	edx, 2
6:	lea	rsi, [r10 + 1]
	cmp	r10, r11
	jne	.Lpotongan
.Lketemu:
	PULIH_SIDI
	ret
AKHIR auth_find_field

FUNGSI auth_to_positive
	SIMPAN_SIDI
	PROLOG_SELESAI
	AMBIL_SV rsi, r11, rcx, rdi, rsi
	call	angka_utuh
	PULIH_SIDI
	ret
AKHIR auth_to_positive

FUNGSI auth_clean_country
	PROLOG_SELESAI
	mov	rax, A1
	AMBIL_SV r8, r9, rdx, rsi, rdx
	xor	ecx, ecx
	sub	r9, r8
	cmp	r9, 2
	jne	1f
	movzx	r9d, word ptr [r8]
	or	r9d, 0x2020
	movzx	r8d, r9b
	sub	r8d, 'a'
	cmp	r8d, 25
	ja	1f
	mov	r8d, r9d
	shr	r8d, 8
	sub	r8d, 'a'
	cmp	r8d, 25
	cmovbe	ecx, r9d
1:	mov	[rax + STR_lokal], ecx
	neg	ecx
	sbb	rcx, rcx
	and	ecx, 2
	mov	[rax + STR_panjang], rcx
	lea	rcx, [rax + STR_lokal]
	mov	[rax], rcx
	ret
AKHIR auth_clean_country

FUNGSI auth_to_version
	RUANG	72
	PROLOG_SELESAI
	AMBIL_SV r8, rax, rcx, rdi, rsi
	mov	dword ptr [rsp + 64], 0
	lea	rcx, [rsp + 48]
	mov	rdx, r8
	mov	r8, rax
	lea	r9, [rsp + 64]
	mov	dword ptr [rsp + 32], 2
	PANGGIL	_ZSt10from_charsPKcS0_RfSt12chars_format
	mov	edx, [rsp + 56]
	movss	xmm0, [rsp + 64]
	xorps	xmm1, xmm1
	test	edx, edx
	jnz	1f
	ucomiss	xmm0, xmm1
	jbe	1f
	movss	xmm2, [rip + seribu]
	ucomiss	xmm2, xmm0
	ja	2f
1:	xorps	xmm0, xmm0
2:	LEPAS	72
	ret
AKHIR auth_to_version

FUNGSI auth_secret_destroy_base
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, [A1]
	mov	A2, [A1 + VEC_akhir]
	sub	A2, rbx
	jz	1f
	mov	A1, rbx
	PANGGIL_DLL OPENSSL_cleanse
1:	mov	A1, rbx
	LEPAS	32
	PULIH	rbx
	LOMPAT	OPERATOR_DELETE
AKHIR auth_secret_destroy_base
SAMA_DENGAN auth_secret_destroy, auth_secret_destroy_base

FUNGSI auth_parse_login_token
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	SIMPAN_SIDI
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	byte ptr [rbx + auth_login_form_UKURAN], 0
	AMBIL_SV rsi, r11, rdx, rsi, rdx
	mov	rax, r11
	sub	rax, rsi
	cmp	rax, MAKS_TOKEN
	ja	.Ltanpa_form
	lea	rdi, [rip + token_polos]
	mov	r8d, MAKS_POLOS
	call	basis64
	xor	r12d, r12d
	xor	r13d, r13d
	xor	r14d, r14d
	xor	r15d, r15d
	xor	ebp, ebp
	test	eax, eax
	jz	.Lform_habis
	lea	rsi, [rip + token_polos]
.Lpasangan:
	cmp	rsi, rdi
	jae	.Lform_habis
	mov	rcx, rsi
	xor	edx, edx
1:	cmp	rcx, rdi
	je	3f
	movzx	eax, byte ptr [rcx]
	cmp	al, '&'
	je	3f
	inc	rcx
	cmp	al, '='
	jne	1b
	test	rdx, rdx
	cmovz	rdx, rcx
	jmp	1b
3:	mov	r8, [rsi]
	mov	eax, r8d
	sub	rsi, rdx
	cmp	rsi, -7
	jne	4f
	shl	r8, 16
	movabs	r9, 0x6449776f72670000
	cmp	r8, r9
	jne	6f
	test	r12, r12
	jnz	6f
	mov	r12, rdx
	mov	r13, rcx
	jmp	6f
4:	cmp	rsi, -9
	jne	5f
	movabs	r9, 0x64726f7773736170
	cmp	r8, r9
	jne	6f
	test	r14, r14
	jnz	6f
	mov	r14, rdx
	mov	r15, rcx
	jmp	6f
5:	cmp	rsi, -4
	jne	6f
	and	eax, 0xffffff
	cmp	eax, 0x676572
	jne	6f
	test	ebp, ebp
	jnz	6f
	mov	rax, rcx
	sub	rax, rdx
	mov	ebp, 2
	cmp	rax, 1
	jne	6f
	cmp	byte ptr [rdx], '1'
	jne	6f
	inc	ebp
6:	lea	rsi, [rcx + 1]
	jmp	.Lpasangan

.Lform_habis:
	sub	r13, r12
	jz	.Lform_bersih
	sub	r15, r14
	jz	.Lform_bersih
	mov	A1, r15
	PANGGIL	OPERATOR_NEW
	mov	[rbx + auth_login_form_password], rax
	mov	rdi, rax
	mov	rsi, r14
	mov	rcx, r15
	rep	movsb
	mov	[rbx + auth_login_form_password + VEC_akhir], rdi
	mov	[rbx + auth_login_form_password + VEC_ujung], rdi
	mov	A1, rbx
	mov	A2, r12
	mov	A3, r13
	call	t_buat
	and	ebp, 1
	mov	[rbx + auth_login_form_registering], bpl
	mov	byte ptr [rbx + auth_login_form_UKURAN], 1
.Lform_bersih:
	lea	A1, [rip + token_polos]
	mov	A2d, MAKS_POLOS
	PANGGIL_DLL OPENSSL_cleanse
.Ltanpa_form:
	mov	rax, rbx
	LEPAS	40
	PULIH_SIDI
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR auth_parse_login_token

FUNGSI auth_account_name_problem
	SIMPAN_SIDI
	RUANG	24
	PROLOG_SELESAI
	AMBIL_SV rsi, r8, rcx, rdi, rsi
	sub	r8, rsi
	lea	rax, [rip + m_panjang]
	lea	rcx, [r8 - 3]
	cmp	rcx, 15
	ja	.Laccount_name_jawab

	lea	rax, [rip + m_huruf]
	lea	r11, [rip + digit_mirip]
	xor	ecx, ecx
	xor	r9d, r9d
1:	movzx	edx, byte ptr [rsi + rcx]
	lea	r10d, [rdx - '0']
	cmp	r10d, 9
	ja	2f
	movzx	edx, byte ptr [r11 + r10]
	jmp	3f
2:	or	edx, 0x20
	lea	r10d, [rdx - 'a']
	cmp	r10d, 25
	ja	.Laccount_name_jawab
	lea	r9d, [rcx + 1]
	cmp	edx, 'l'
	jne	3f
	mov	edx, 'i'
3:	mov	[rsp + rcx], dl
	inc	ecx
	cmp	ecx, r8d
	jb	1b

	lea	rdx, [rip + pengelola]
1:	mov	rsi, rdx
	xor	eax, eax
	lodsb
	test	eax, eax
	jz	.Laccount_name_jawab
	lea	rdx, [rsi + rax]
	cmp	eax, r8d
	je	2f
	cmp	eax, r9d
	jne	1b
2:	mov	ecx, eax
	mov	rdi, rsp
	repe	cmpsb
	jne	1b
	lea	rax, [rip + m_pengelola]
.Laccount_name_jawab:
	LEPAS	24
	PULIH_SIDI
	ret
AKHIR auth_account_name_problem

FUNGSI auth_password_problem
	PROLOG_SELESAI
	AMBIL_SV r8, r9, rcx, rdi, rsi
	mov	rdx, r9
	sub	rdx, r8
	lea	rax, [rip + m_pendek]
	cmp	rdx, 6
	jb	2f
	lea	rax, [rip + m_kepanjangan]
	cmp	rdx, 64
	ja	2f
	lea	rax, [rip + m_karakter]
	lea	rdx, [rip + huruf_password]
1:	movzx	ecx, byte ptr [r8]
	bt	[rdx], rcx
	jnc	2f
	inc	r8
	cmp	r8, r9
	jb	1b
	xor	eax, eax
2:	ret
AKHIR auth_password_problem

LOKAL turunkan
	RUANG	88
	PROLOG_SELESAI
	xor	r10d, r10d
	mov	r11d, [A3 + SH_r]
	mov	eax, [A3 + SH_ln]
	bts	r10, rax
	mov	eax, [A3 + SH_p]
	mov	[rsp + 32], r10
	mov	[rsp + 40], r11
	mov	[rsp + 48], rax
	mov	qword ptr [rsp + 56], 256 << 20
	mov	[rsp + 64], r9
	mov	qword ptr [rsp + 72], 32
	add	r8, SH_garam
	mov	r9d, 16
	PANGGIL_DLL EVP_PBE_scrypt
	LEPAS	88
	ret
AKHIR turunkan

LOKAL hash_baru
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	96
	PROLOG_SELESAI
	mov	rbx, A3
	mov	r12, A1
	mov	r13, A2
	mov	dword ptr [rsp + 32 + SH_ln], 15
	mov	dword ptr [rsp + 32 + SH_r], 8
	mov	dword ptr [rsp + 32 + SH_p], 1
	lea	A1, [rsp + 32 + SH_garam]
	mov	A2d, 16
	PANGGIL_DLL RAND_bytes
	cmp	eax, 1
	jne	1f
	mov	A1, r12
	mov	A2, r13
	lea	A3, [rsp + 32]
	lea	A4, [rsp + 32 + SH_hash]
	call	turunkan
	cmp	eax, 1
	jne	1f
	movups	xmm0, [rip + awal_hash]
	movups	[rbx], xmm0
	mov	rax, [rip + awal_hash + 13]
	mov	[rbx + 13], rax
	lea	A1, [rbx + 21]
	lea	A2, [rsp + 32 + SH_garam]
	mov	A3d, 16
	PANGGIL_DLL EVP_EncodeBlock
	mov	byte ptr [rbx + 45], '$'
	lea	A1, [rbx + 46]
	lea	A2, [rsp + 32 + SH_hash]
	mov	A3d, 32
	PANGGIL_DLL EVP_EncodeBlock
	mov	eax, PANJANG_HASH
	jmp	2f
1:	xor	eax, eax
2:	LEPAS	96
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR hash_baru

LOKAL cocokkan
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	152
	PROLOG_SELESAI
	AMBIL5Q	r14, 200
	mov	r12, A3
	mov	r13, A4
	mov	r15, A1
	mov	rbp, A2

	mov	rsi, r15
	lea	r11, [rsi + rbp]
	lea	rdi, [rip + bentuk_hash]
	xor	ebx, ebx
	mov	ecx, 10
1:	lea	rax, [rsi + rcx]
	cmp	rax, r11
	ja	.Lteks_biasa
	repe	cmpsb
	jne	.Lteks_biasa
	call	angka
	movzx	ecx, byte ptr [rdi]
	inc	rdi
	mov	[rsp + 48 + rbx * 4], eax
	dec	eax
	cmp	eax, ecx
	jae	.Lteks_biasa
	mov	ecx, 3
	inc	ebx
	cmp	ebx, 3
	jb	1b
	mov	rbx, r11
	cmp	rsi, rbx
	jae	.Lteks_biasa
	cmp	byte ptr [rsi], '$'
	jne	.Lteks_biasa
	inc	rsi
	mov	r11, rsi
2:	cmp	r11, rbx
	jae	.Lteks_biasa
	inc	r11
	cmp	byte ptr [r11 - 1], '$'
	jne	2b
	mov	[rsp + 40], r11
	dec	r11
	lea	rdi, [rsp + 48 + SH_garam]
	mov	r8d, 16
	call	basis64
	dec	eax
	or	rax, r8
	jnz	.Lteks_biasa
	mov	rsi, [rsp + 40]
	mov	r11, rbx
	lea	rdi, [rsp + 48 + SH_hash]
	mov	r8d, 32
	call	basis64
	dec	eax
	or	rax, r8
	jnz	.Lteks_biasa

	mov	A1, r12
	mov	A2, r13
	lea	A3, [rsp + 48]
	lea	A4, [rsp + 48 + SH_UKURAN]
	call	turunkan
	cmp	eax, 1
	mov	eax, 2
	jne	.Lcocok_jawab
	lea	A1, [rsp + 48 + SH_UKURAN]
	lea	A2, [rsp + 48 + SH_hash]
	mov	A3d, 32
	PANGGIL_DLL CRYPTO_memcmp
	mov	ecx, eax
	xor	eax, eax
	test	ecx, ecx
	jnz	.Lcocok_jawab
	test	r13, r13
	jz	.Lcocok_jawab
	inc	eax
	mov	rcx, [rsp + 48]
	movabs	rdx, 15 + (8 << 32)
	xor	rcx, rdx
	mov	edx, [rsp + 48 + SH_p]
	dec	edx
	or	rcx, rdx
	jz	.Lcocok_jawab
	mov	A1, r12
	mov	A2, r13
	mov	A3, r14
	call	hash_baru
	neg	eax
	sbb	eax, eax
	and	eax, 4
	or	eax, 1
	jmp	.Lcocok_jawab

.Lteks_biasa:
	mov	A1, r12
	mov	A2, r13
	mov	A3, r14
	call	hash_baru
	mov	ebx, 4
	mov	ecx, 2
	test	eax, eax
	cmovz	ebx, ecx
	xor	eax, eax
	test	rbp, rbp
	jz	3f
	cmp	rbp, r13
	jne	3f
	cmp	rbp, 18
	jbe	1f
	mov	rcx, [r15]
	shl	rcx, 8
	movabs	rdx, 0x2474707972637300
	cmp	rcx, rdx
	je	3f
1:	mov	A1, r15
	mov	A2, r12
	mov	A3, r13
	PANGGIL_DLL CRYPTO_memcmp
	neg	eax
	sbb	eax, eax
	inc	eax
3:	mov	ecx, ebx
	and	ecx, 2
	test	eax, eax
	cmovz	ebx, ecx
	or	eax, ebx
.Lcocok_jawab:
	LEPAS	152
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR cocokkan

#define T_uid auth_ticket_box_entry_uid
#define T_token auth_ticket_box_entry_token
#define T_uuid auth_ticket_box_entry_uuid
#define T_alamat auth_ticket_box_entry_address
#define T_terbit auth_ticket_box_entry_issued_at
#define T_salah auth_ticket_box_entry_tries
#define T_dipakai auth_ticket_box_entry_used
#define T_UKURAN auth_ticket_box_entry_UKURAN
#define MAKS_TIKET 512
#define PER_AKUN 4
#define UMUR_TIKET 60000
#define UMUR_TOKEN 30000
#define UMUR_CATATAN 600000

LOKAL buang_tiket
	SIMPAN	r12
	RUANG	32
	PROLOG_SELESAI
	mov	r12, A1
	lea	A1, [r12 + T_alamat]
	call	t_hapus
	mov	rdx, [rbx + VEC_akhir]
	sub	rdx, T_UKURAN
	mov	[rbx + VEC_akhir], rdx
1:	cmp	r12, rdx
	jae	3f
	mov	rdi, r12
	lea	rsi, [r12 + T_UKURAN]
	mov	ecx, T_UKURAN / 8
	rep	movsq
	lea	rax, [r12 + T_UKURAN + T_alamat + STR_lokal]
	cmp	[r12 + T_alamat], rax
	jne	2f
	sub	rax, T_UKURAN
	mov	[r12 + T_alamat], rax
2:	add	r12, T_UKURAN
	jmp	1b
3:	LEPAS	32
	PULIH	r12
	ret
AKHIR buang_tiket

LOKAL beri_tempat
	SIMPAN	r12
	SIMPAN	r14
	SIMPAN	r15
	RUANG	32
	PROLOG_SELESAI
	mov	r12, [rbx]
	xor	r14d, r14d
	xor	r15d, r15d
1:	cmp	r12, [rbx + VEC_akhir]
	jae	3f
	mov	rax, r13
	sub	rax, [r12 + T_terbit]
	cmp	rax, UMUR_CATATAN
	jbe	2f
	mov	A1, r12
	call	buang_tiket
	jmp	1b
2:	mov	rax, r12
	add	r12, T_UKURAN
	cmp	[rax + T_uid], ebp
	jne	1b
	inc	r15d
	test	r14, r14
	cmovz	r14, rax
	jmp	1b
3:	cmp	r15d, PER_AKUN
	jb	4f
	mov	A1, r14
	call	buang_tiket
4:	mov	A1, [rbx]
	mov	rdx, [rbx + VEC_akhir]
	mov	rax, rdx
	sub	rax, A1
	cmp	rax, MAKS_TIKET * T_UKURAN
	jb	7f
5:	cmp	byte ptr [A1 + T_dipakai], 0
	jne	6f
	mov	rax, r13
	sub	rax, [A1 + T_terbit]
	cmp	rax, UMUR_TIKET
	ja	6f
	add	A1, T_UKURAN
	cmp	A1, rdx
	jb	5b
	mov	A1, [rbx]
6:	call	buang_tiket
7:	LEPAS	32
	PULIH	r15
	PULIH	r14
	PULIH	r12
	ret
AKHIR beri_tempat

LOKAL terbitkan
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	104
	PROLOG_SELESAI
	mov	r12, A1
	mov	rbx, A2
	mov	ebp, A3d
	mov	r13, rax
	mov	r14, r10
	mov	r15, r11
	mov	byte ptr [r12 + auth_ticket_box_issued_UKURAN], 0
	lea	A1, [rsp + 32]
	mov	A2d, 20
	PANGGIL_DLL RAND_bytes
	cmp	eax, 1
	jne	3f
	lea	rsi, [rsp + 32]
	lea	rdi, [rsp + 64]
	lea	r8, [rip + digit]
	mov	ecx, 16
1:	movzx	eax, byte ptr [rsi]
	inc	rsi
	mov	edx, eax
	and	eax, 15
	shr	edx, 4
	movzx	eax, byte ptr [r8 + rax]
	shl	eax, 8
	or	al, [r8 + rdx]
	stosw
	dec	ecx
	jnz	1b
	mov	eax, [rsp + 48]
	and	eax, 0x7fffffff
	cmp	eax, 1
	adc	eax, 0
	mov	[rsp + 48], eax
	mov	[r12 + auth_ticket_box_issued_token], eax
	lea	A1, [r12 + auth_ticket_box_issued_uuid]
	lea	A2, [rsp + 64]
	mov	A3d, 32
	call	t_buat
	mov	byte ptr [r12 + auth_ticket_box_issued_UKURAN], 1

	cmp	qword ptr [rbx], 0
	jne	2f
	mov	A1d, MAKS_TIKET * T_UKURAN
	PANGGIL	OPERATOR_NEW
	mov	[rbx], rax
	mov	[rbx + VEC_akhir], rax
	add	rax, MAKS_TIKET * T_UKURAN
	mov	[rbx + VEC_ujung], rax
2:	call	beri_tempat
	mov	rax, [rbx + VEC_akhir]
	mov	[rax + T_uid], ebp
	mov	ecx, [rsp + 48]
	mov	[rax + T_token], ecx
	movups	xmm0, [rsp + 32]
	movups	[rax + T_uuid], xmm0
	mov	[rax + T_terbit], r13
	mov	qword ptr [rax + T_salah], 0
	lea	A1, [rax + T_alamat]
	mov	A2, r14
	mov	A3, r15
	call	t_buat
	add	qword ptr [rbx + VEC_akhir], T_UKURAN
3:	mov	rax, r12
	LEPAS	104
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR terbitkan

#define P_uuid_n 0
#define P_uuid 8
#define P_token_n 16
#define P_token 24
#define P_alamat 32
#define P_alamat_n 40
#define P_sekarang 48
#define P_uid 56
#define P_longgar 60
#define P_UKURAN 64
#define DITERIMA 0
#define DITERIMA_TOKEN 1
#define DITERIMA_LONGGAR 2
#define TIDAK_DIKENAL 3
#define TIDAK_COCOK 4
#define KEDALUWARSA 5
#define SUDAH_DIPAKAI 6
#define ALAMAT_LAIN 7
#define HABIS_JATAH 8
#define TIDAK_DIKIRIM 9

LOKAL tukar
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	24
	PROLOG_SELESAI
	mov	r12, [A1]
	mov	r13, [A1 + VEC_akhir]
	mov	rbx, A2
	xor	r14d, r14d
	cmp	qword ptr [rbx + P_uuid_n], 32
	jne	2f
	mov	rsi, [rbx + P_uuid]
	mov	rdi, rsp
1:	movzx	ecx, byte ptr [rsi]
	call	heksa
	jnc	2f
	mov	eax, r9d
	shl	eax, 4
	movzx	ecx, byte ptr [rsi + 1]
	call	heksa
	jnc	2f
	or	eax, r9d
	stosb
	add	rsi, 2
	lea	rcx, [rsp + 16]
	cmp	rdi, rcx
	jne	1b
	inc	r14d
2:	mov	rsi, [rbx + P_token]
	mov	r11, [rbx + P_token_n]
	add	r11, rsi
	call	angka_utuh
	mov	r15d, eax
	mov	ebp, TIDAK_DIKENAL

.Ltiket:
	mov	eax, ebp
	cmp	r13, r12
	je	.Ltukar_jawab
	sub	r13, T_UKURAN
	mov	eax, [rbx + P_uid]
	cmp	[r13 + T_uid], eax
	jne	.Ltiket
	mov	rdx, [rbx + P_sekarang]
	sub	rdx, [r13 + T_terbit]
	test	r14d, r14d
	jz	3f
	movdqu	xmm0, [r13 + T_uuid]
	movdqu	xmm1, [rsp]
	pcmpeqb	xmm0, xmm1
	pmovmskb ecx, xmm0
	mov	eax, TIDAK_COCOK
	cmp	ecx, 0xffff
	jne	5f
	mov	eax, SUDAH_DIPAKAI
	cmp	byte ptr [r13 + T_dipakai], 0
	jne	5f
	xor	eax, eax
	mov	ecx, KEDALUWARSA
	cmp	rdx, UMUR_TIKET
	cmova	eax, ecx
	jmp	5f
3:	mov	eax, SUDAH_DIPAKAI
	cmp	byte ptr [r13 + T_dipakai], 0
	jne	5f
	mov	eax, KEDALUWARSA
	cmp	rdx, UMUR_TOKEN
	ja	5f
	mov	eax, ALAMAT_LAIN
	mov	rcx, [r13 + T_alamat + STR_panjang]
	cmp	rcx, [rbx + P_alamat_n]
	jne	5f
	mov	rsi, [r13 + T_alamat]
	mov	rdi, [rbx + P_alamat]
	repe	cmpsb
	jne	5f
	mov	eax, HABIS_JATAH
	cmp	dword ptr [r13 + T_salah], 3
	jge	5f
	test	r15d, r15d
	jnz	4f
	mov	eax, TIDAK_DIKIRIM
	mov	ecx, DITERIMA_LONGGAR
	cmp	byte ptr [rbx + P_longgar], 0
	cmovne	eax, ecx
	jmp	5f
4:	mov	eax, DITERIMA_TOKEN
	cmp	r15d, [r13 + T_token]
	je	5f
	inc	dword ptr [r13 + T_salah]
	mov	eax, TIDAK_COCOK
5:	cmp	eax, DITERIMA_LONGGAR
	ja	6f
	mov	byte ptr [r13 + T_dipakai], 1
	jmp	.Ltukar_jawab
6:	test	r14d, r14d
	jz	7f
	cmp	eax, TIDAK_COCOK
	jne	.Ltukar_jawab
7:	cmp	ebp, TIDAK_DIKENAL
	cmove	ebp, eax
	jmp	.Ltiket
.Ltukar_jawab:
	LEPAS	24
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR tukar

LOKAL cari
	PROLOG_SELESAI
	lea	r10, [A1 + MAP_kepala]
	mov	rax, [A1 + MAP_akar]
	mov	r8, [A2]
	mov	r9, [A2 + STR_panjang]
	mov	r11d, 1
1:	test	rax, rax
	jz	3f
	mov	r10, rax
	mov	rsi, r8
	mov	rdi, [rax + S_kunci]
	mov	rdx, [rax + S_kunci + STR_panjang]
	mov	rcx, r9
	cmp	rcx, rdx
	cmova	rcx, rdx
	cmp	eax, eax
	repe	cmpsb
	jne	2f
	cmp	r9, rdx
	je	3f
2:	setb	r11b
	mov	rcx, [rax + 16]
	mov	rax, [rax + 24]
	cmovb	rax, rcx
	jmp	1b
3:	ret
AKHIR cari

LOKAL taruh
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	call	cari
	test	rax, rax
	jnz	1f
	mov	r13, r10
	mov	r14d, r11d
	mov	A1d, S_UKURAN
	PANGGIL	OPERATOR_NEW
	mov	[rsp + 32], rax
	xorps	xmm0, xmm0
	movups	[rax + S_nilai], xmm0
	movq	[rax + S_nilai + 16], xmm0
	lea	A1, [rax + S_kunci]
	mov	A2, [r12]
	mov	A3, [r12 + STR_panjang]
	call	t_buat
	mov	A1d, r14d
	mov	A2, [rsp + 32]
	mov	A3, r13
	lea	A4, [rbx + MAP_kepala]
	PANGGIL	_ZSt29_Rb_tree_insert_and_rebalancebPSt18_Rb_tree_node_baseS0_RS_
	inc	qword ptr [rbx + MAP_jumlah]
	mov	rax, [rsp + 32]
1:	LEPAS	40
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR taruh

LOKAL buang
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	dec	qword ptr [A1 + MAP_jumlah]
	lea	rax, [A1 + MAP_kepala]
	mov	A1, A2
	mov	A2, rax
	PANGGIL	_ZSt28_Rb_tree_rebalance_for_erasePSt18_Rb_tree_node_baseRS_
	mov	rbx, rax
	lea	A1, [rax + S_kunci]
	call	t_hapus
	mov	A1, rbx
	LEPAS	32
	PULIH	rbx
	LOMPAT	OPERATOR_DELETE
AKHIR buang

LOKAL desak
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	cmp	qword ptr [rbx + MAP_jumlah], MAKS_CATATAN
	jb	.Lmuat
	mov	r12, A2
	mov	r13, A3
	mov	r15, A4
	mov	r14, [rbx + MAP_kiri]
	xor	ebp, ebp
1:	lea	rax, [rbx + MAP_kepala]
	cmp	r14, rax
	je	5f
	mov	rax, r12
	sub	rax, [r14 + r15]
	cmp	rax, r13
	ja	4f
	test	rbp, rbp
	jz	2f
	mov	rax, r15
	xor	rax, 8
	mov	ecx, [r14 + rax]
	cmp	ecx, [rbp + rax]
	jg	3f
	jl	2f
	mov	rcx, [r14 + r15]
	cmp	rcx, [rbp + r15]
	jae	3f
2:	mov	rbp, r14
3:	mov	A1, r14
	PANGGIL	_ZSt18_Rb_tree_incrementPSt18_Rb_tree_node_base
	mov	r14, rax
	jmp	1b
4:	mov	A1, r14
	PANGGIL	_ZSt18_Rb_tree_incrementPSt18_Rb_tree_node_base
	mov	A2, r14
	mov	r14, rax
	mov	A1, rbx
	call	buang
	jmp	1b
5:	cmp	qword ptr [rbx + MAP_jumlah], MAKS_CATATAN
	jb	.Lmuat
	mov	A1, rbx
	mov	A2, rbp
	call	buang
.Lmuat:
	LEPAS	40
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR desak

#define BEBAS_PASANGAN 5
#define BEBAS_ALAMAT 20
#define SERANGAN 20
#define JEDA_AWAL 5000
#define JEDA_AKHIR 60000
#define LUPA 900000
#define SEJAM 3600000

#define K_pasangan 0
#define K_alamat 32
#define K_akun 64
#define K_UKURAN 96

LOKAL susun_kunci
	SIMPAN	rbx
	RUANG	48
	PROLOG_SELESAI
	mov	rbx, A1
	mov	[rsp + 32], A2
	mov	[rsp + 40], A3
	lea	A2, [rip + r_p]
	lea	A3, [rsp + 32]
	call	t_susun_baru
	lea	A1, [rbx + K_alamat]
	lea	A2, [rip + r_i]
	lea	A3, [rsp + 32]
	call	t_susun_baru
	lea	A1, [rbx + K_akun]
	lea	A2, [rip + r_a]
	lea	A3, [rsp + 32]
	call	t_susun_baru
	LEPAS	48
	PULIH	rbx
	ret
AKHIR susun_kunci

LOKAL hapus_kunci
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	call	t_hapus
	lea	A1, [rbx + K_alamat]
	call	t_hapus
	lea	A1, [rbx + K_akun]
	LEPAS	32
	PULIH	rbx
	jmp	t_hapus
AKHIR hapus_kunci

LOKAL intip
	PROLOG_SELESAI
	mov	A1, rbx
	call	cari
	test	rax, rax
	jz	1f
	mov	rcx, r12
	sub	rcx, [rax + S_terakhir]
	cmp	rcx, LUPA
	jbe	1f
	xor	eax, eax
1:	ret
AKHIR intip

LOKAL tambah_gagal
	RUANG	40
	PROLOG_SELESAI
	mov	[rsp + 32], A2
	mov	A1, rbx
	call	cari
	test	rax, rax
	jnz	1f
	mov	A1, rbx
	mov	A2, r12
	mov	A3d, LUPA
	mov	A4d, S_terakhir
	call	desak
	mov	A1, rbx
	mov	A2, [rsp + 32]
	call	taruh
1:	mov	rcx, r12
	sub	rcx, [rax + S_terakhir]
	mov	[rax + S_terakhir], r12
	cmp	rcx, LUPA
	jbe	2f
	and	dword ptr [rax + S_gagal], 0
	and	qword ptr [rax + S_sampai], 0
2:	mov	ecx, [rax + S_gagal]
	inc	ecx
	mov	[rax + S_gagal], ecx
	sub	ecx, r14d
	js	3f
	mov	edx, 8
	cmp	ecx, edx
	cmova	ecx, edx
	mov	edx, JEDA_AWAL
	shl	rdx, cl
	cmp	rdx, r13
	cmova	rdx, r13
	add	rdx, r12
	mov	[rax + S_sampai], rdx
3:	LEPAS	40
	ret
AKHIR tambah_gagal

FUNGSI auth_throttle_begin
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN_SIDI
	RUANG	K_UKURAN + 32
	PROLOG_SELESAI
	AMBIL5Q	r12, (K_UKURAN + 88)
	movzx	ebp, A4b
	mov	rbx, A1
	lea	A1, [rsp + 32]
	call	susun_kunci
	xor	r13d, r13d
	lea	A2, [rsp + 32 + K_pasangan]
	call	intip
	test	rax, rax
	jz	1f
	mov	r14, rax
	mov	r13, [rax + S_sampai]
	test	ebp, ebp
	jnz	2f
	lea	A1, [rbx + MAP_UKURAN]
	lea	A2, [rsp + 32 + K_pasangan]
	call	cari
	test	rax, rax
	jnz	1f
	lea	A2, [rsp + 32 + K_akun]
	call	intip
	test	rax, rax
	jz	1f
	cmp	dword ptr [rax + S_gagal], SERANGAN
	jl	1f
	mov	rax, [r14 + S_terakhir]
	add	rax, JEDA_AKHIR
	cmp	r13, rax
	cmovb	r13, rax
1:	test	ebp, ebp
	jnz	2f
	lea	A2, [rsp + 32 + K_alamat]
	call	intip
	test	rax, rax
	jz	2f
	mov	rax, [rax + S_sampai]
	cmp	r13, rax
	cmovb	r13, rax
2:	sub	r13, r12
	ja	3f
	mov	r13d, JEDA_AKHIR
	mov	eax, JEDA_AWAL
	test	ebp, ebp
	cmovnz	r13d, eax
	mov	r14d, BEBAS_PASANGAN
	lea	A2, [rsp + 32 + K_pasangan]
	call	tambah_gagal
	xor	r13d, r13d
	xor	r14d, r14d
	lea	A2, [rsp + 32 + K_akun]
	call	tambah_gagal
	test	ebp, ebp
	jnz	3f
	mov	r13d, JEDA_AKHIR
	mov	r14d, BEBAS_ALAMAT
	lea	A2, [rsp + 32 + K_alamat]
	call	tambah_gagal
	xor	r13d, r13d
3:	lea	A1, [rsp + 32]
	call	hapus_kunci
	mov	rax, r13
	LEPAS	K_UKURAN + 32
	PULIH_SIDI
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR auth_throttle_begin

LOKAL kembalikan
	SIMPAN	r12
	RUANG	32
	PROLOG_SELESAI
	mov	r12d, A3d
	mov	A1, rbx
	call	cari
	test	rax, rax
	jz	2f
	dec	dword ptr [rax + S_gagal]
	jg	1f
	mov	A1, rbx
	mov	A2, rax
	call	buang
	jmp	2f
1:	cmp	[rax + S_gagal], r12d
	jge	2f
	and	qword ptr [rax + S_sampai], 0
2:	LEPAS	32
	PULIH	r12
	ret
AKHIR kembalikan

FUNGSI auth_throttle_undo
	PROLOG_SELESAI
	xor	r10d, r10d
	jmp	.Lbatal
AKHIR auth_throttle_undo

FUNGSI auth_throttle_success
	mov	r10d, 1
.Lbatal:
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN_SIDI
	RUANG	K_UKURAN + 32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A4
	mov	r13d, r10d
	lea	A1, [rsp + 32]
	call	susun_kunci
	lea	A2, [rsp + 32]
	mov	A3d, BEBAS_PASANGAN
	call	kembalikan
	lea	A2, [rsp + 32 + K_alamat]
	mov	A3d, BEBAS_ALAMAT
	call	kembalikan
	lea	A2, [rsp + 32 + K_akun]
	xor	A3d, A3d
	call	kembalikan
	dec	r13d
	js	3f
	mov	A1, rbx
	lea	A2, [rsp + 32]
	call	cari
	test	rax, rax
	jz	1f
	mov	A1, rbx
	mov	A2, rax
	call	buang
1:	lea	r13, [rbx + MAP_UKURAN]
	mov	A1, r13
	lea	A2, [rsp + 32]
	call	cari
	test	rax, rax
	jnz	2f
	mov	A1, r13
	mov	A2, r12
	mov	A3, -1
	mov	A4d, S_waktu
	call	desak
	mov	A1, r13
	lea	A2, [rsp + 32]
	call	taruh
2:	mov	[rax + S_waktu], r12
3:	lea	A1, [rsp + 32]
	call	hapus_kunci
	LEPAS	K_UKURAN + 32
	PULIH_SIDI
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR auth_throttle_success

FUNGSI auth_hourly_limit_allows
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN_SIDI
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A3
	lea	A1, [rbx + auth_hourly_limit_windows]
	call	cari
	mov	ecx, 1
	test	rax, rax
	jz	1f
	sub	r12, [rax + S_waktu]
	cmp	r12, SEJAM
	ja	1f
	mov	edx, [rax + S_kali]
	xor	ecx, ecx
	cmp	edx, [rbx + auth_hourly_limit_limit]
	setl	cl
1:	mov	eax, ecx
	LEPAS	40
	PULIH_SIDI
	PULIH	r12
	PULIH	rbx
	ret
AKHIR auth_hourly_limit_allows

FUNGSI auth_hourly_limit_count
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN_SIDI
	RUANG	32
	PROLOG_SELESAI
	lea	rbx, [A1 + auth_hourly_limit_windows]
	mov	r13, A2
	mov	r12, A3
	mov	A1, rbx
	mov	A2, r12
	mov	A3d, SEJAM
	mov	A4d, S_waktu
	call	desak
	mov	A1, rbx
	mov	A2, r13
	call	taruh
	mov	ecx, [rax + S_kali]
	test	ecx, ecx
	jz	1f
	mov	rdx, r12
	sub	rdx, [rax + S_waktu]
	cmp	rdx, SEJAM
	jbe	2f
1:	xor	ecx, ecx
	mov	[rax + S_waktu], r12
2:	inc	ecx
	mov	[rax + S_kali], ecx
	LEPAS	32
	PULIH_SIDI
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR auth_hourly_limit_count

LOKAL catat
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	call	now_ms
	mov	rcx, rax
	sub	rcx, [rip + catat_sejak]
	cmp	rcx, 10000
	jbe	1f
	mov	[rip + catat_sejak], rax
	xor	eax, eax
	mov	[rip + catat_baris], eax
	xchg	[rip + catat_lewat], eax
	test	eax, eax
	jz	1f
	mov	[rsp + 32], rax
	mov	A1d, 1
	lea	A2, [rip + r_lewat]
	lea	A3, [rsp + 32]
	call	t_ucap
1:	inc	dword ptr [rip + catat_baris]
	cmp	dword ptr [rip + catat_baris], 20
	ja	2f
	mov	A1d, 1
	mov	A2, rbx
	mov	A3, r12
	call	t_ucap
	jmp	3f
2:	inc	dword ptr [rip + catat_lewat]
3:	LEPAS	40
	PULIH	r12
	PULIH	rbx
	ret
AKHIR catat

LOKAL siap_daftar
	RUANG	40
	PROLOG_SELESAI
	cmp	dword ptr [rip + pendaftaran], 0
	jne	3f
	lea	A1, [rip + env_daftar]
	PANGGIL	getenv
	mov	rsi, rax
	mov	r11, rax
	test	rax, rax
	jz	2f
1:	inc	r11
	cmp	byte ptr [r11 - 1], 0
	jne	1b
	dec	r11
	call	angka_utuh
2:	mov	ecx, 10
	test	eax, eax
	cmovz	eax, ecx
	mov	[rip + pendaftaran], eax
3:	lea	rax, [rip + pendaftaran]
	LEPAS	40
	ret
AKHIR siap_daftar

LOKAL polos
	RUANG	40
	PROLOG_SELESAI
	lea	A1, [rip + env_hash]
	PANGGIL	getenv
	test	rax, rax
	jz	1f
	movzx	eax, byte ptr [rax]
	xor	eax, '1'
	cmp	eax, 1
	jbe	2f
1:	LETAK	rdx, server_info_now
	xor	eax, eax
	cmp	qword ptr [rdx + server_info_loginurl + STR_panjang], PANJANG_LUAR
	jb	2f
	mov	rsi, [rdx + server_info_loginurl]
	lea	rdi, [rip + alamat_luar]
	mov	ecx, PANJANG_LUAR
	repe	cmpsb
	sete	al
2:	LEPAS	40
	ret
AKHIR polos

LOKAL salin
	PROLOG_SELESAI
	STR_SIAP rdi
	mov	[rdi + STR_panjang], rcx
	add	rdi, STR_UKURAN
	rep	movsb
	mov	byte ptr [rdi], 0
	ret
AKHIR salin

LOKAL salin_cetak
	PROLOG_SELESAI
	mov	rcx, [rsi + STR_panjang]
	mov	rsi, [rsi]
	mov	eax, 32
	cmp	rcx, rax
	cmova	rcx, rax
	call	salin
	mov	ecx, '?'
1:	cmp	rdi, rax
	je	2f
	dec	rdi
	movzx	edx, byte ptr [rdi]
	sub	edx, 0x20
	cmp	edx, 0x5e
	jbe	1b
	mov	[rdi], cl
	jmp	1b
2:	ret
AKHIR salin_cetak

LOKAL asal
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	72
	PROLOG_SELESAI
	mov	r12, A1
	lea	rbx, [A2 + ENET_address]
	STR_SIAP r12
	mov	ecx, 3
	cmp	dword ptr [rbx], 2
	je	2f
1:	movzx	eax, byte ptr [rbx + ENET_ADDRESS_host + rcx]
	mov	[rsp + 32 + rcx * 8], rax
	dec	ecx
	jns	1b
	lea	A2, [rip + r_ipv4]
	jmp	3f
2:	movzx	eax, word ptr [rbx + ENET_ADDRESS_host + rcx * 2]
	mov	[rsp + 32 + rcx * 8], rax
	dec	ecx
	jns	2b
	lea	A2, [rip + r_ipv6]
3:	mov	A1, r12
	lea	A3, [rsp + 32]
	call	t_susun
	xor	eax, eax
	cmp	dword ptr [rbx], 2
	je	4f
	mov	A1, rbx
	PANGGIL	net_is_loopback
	movzx	eax, al
4:	LEPAS	72
	PULIH	r12
	PULIH	rbx
	ret
AKHIR asal

.macro IKAT letak, tipe, panjang
	mov	[\letak + IKAT_buffer], rax
	mov	dword ptr [\letak + IKAT_buffer_length], \panjang
	mov	dword ptr [\letak + IKAT_buffer_type], \tipe
.endm

	.set	AK_ikat, 32 + statement_UKURAN
	.set	AK_uid, AK_ikat + IKAT_UKURAN
	.set	AK_account_name, AK_uid + IKAT_UKURAN
	.set	AK_password, AK_account_name + IKAT_UKURAN
	.set	AK_panjang, AK_password + IKAT_UKURAN
	.set	AK_UKURAN, (AK_panjang + 31) / 16 * 16 + 8

LOKAL cari_akun
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	AK_UKURAN
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	lea	A1, [rsp + 32]
	lea	A2, [rip + sql_akun]
	PANGGIL	statement_init
	lea	rdi, [rsp + AK_ikat]
	mov	ecx, 4 * IKAT_UKURAN / 8 + 2
	xor	eax, eax
	rep	stosq
	mov	rcx, [r12 + STR_panjang]
	mov	rax, [r12]
	IKAT	rsp + AK_ikat, TIPE_STRING, ecx
	lea	rax, [rbx + L_uid]
	IKAT	rsp + AK_uid, TIPE_LONG, 0
	lea	rax, [rbx + L_account_name + STR_UKURAN]
	IKAT	rsp + AK_account_name, TIPE_STRING, 79
	lea	rax, [rbx + L_simpan]
	IKAT	rsp + AK_password, TIPE_STRING, 1024
	lea	rax, [rsp + AK_panjang]
	mov	[rsp + AK_account_name + IKAT_length], rax
	add	rax, 8
	mov	[rsp + AK_password + IKAT_length], rax
	lea	A1, [rsp + 32]
	lea	A2, [rsp + AK_ikat]
	lea	A3, [rsp + AK_uid]
	call	t_tanya
	mov	r12d, DB_error
	dec	eax
	js	1f
	jnz	2f
	mov	A1, [rsp + 32 + statement_pStmt]
	PANGGIL	mysql_stmt_errno
	test	eax, eax
	jnz	1f
	mov	r12d, DB_not_found
	jmp	1f
2:	xor	r12d, r12d
	STR_SIAP rbx + L_account_name
	mov	rcx, [rsp + AK_panjang]
	mov	[rbx + L_account_name + STR_panjang], rcx
	mov	byte ptr [rax + rcx], 0
	mov	rcx, [rsp + AK_panjang + 8]
	mov	[rbx + L_simpan_n], rcx
1:	lea	A1, [rsp + 32]
	PANGGIL	statement_destroy
	mov	eax, r12d
	LEPAS	AK_UKURAN
	PULIH	r12
	PULIH	rbx
	ret
AKHIR cari_akun

#define H_uid 4
#define H_n 8
#define H_hash 16
#define H_lama 112

LOKAL atur_ganti
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	cmp	A3d, 2
	ja	1f
	mov	rax, [A2]
	mov	[A1], rax
	jb	2f
	lock inc dword ptr [rax]
	jmp	2f
1:	mov	rbx, [A1]
	lock dec dword ptr [rbx]
	jnz	2f
	mov	A1, rbx
	mov	A2, [rbx + H_n]
	add	A2, H_lama
	PANGGIL_DLL OPENSSL_cleanse
	mov	A1, rbx
	PANGGIL	OPERATOR_DELETE
2:	xor	eax, eax
	LEPAS	32
	PULIH	rbx
	ret
AKHIR atur_ganti

LOKAL ganti
	.set	G_uid, 32 + IKAT_UKURAN
	.set	G_lama, G_uid + IKAT_UKURAN
	.set	G_UKURAN, (G_lama + IKAT_UKURAN + 15) / 16 * 16 + 8
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN_SIDI
	RUANG	G_UKURAN
	PROLOG_SELESAI
	mov	rbx, [A1]
	mov	r12, A2
	lea	rdi, [rsp + 32]
	mov	ecx, 3 * IKAT_UKURAN / 8
	xor	eax, eax
	rep	stosq
	lea	rax, [rbx + H_hash]
	IKAT	rsp + 32, TIPE_STRING, PANJANG_HASH
	lea	rax, [rbx + H_uid]
	IKAT	rsp + G_uid, TIPE_LONG, 0
	mov	rcx, [rbx + H_n]
	lea	rax, [rbx + H_lama]
	IKAT	rsp + G_lama, TIPE_STRING, ecx
	mov	A1, r12
	lea	A2, [rip + sql_ganti]
	lea	A3, [rsp + 32]
	mov	A4d, 3
	PANGGIL	database_link_execute
	LEPAS	G_UKURAN
	PULIH_SIDI
	PULIH	r12
	PULIH	rbx
	ret
AKHIR ganti

LOKAL simpan_hash
	SIMPAN	r12
	RUANG	112
	PROLOG_SELESAI
	mov	A1, [rbx + L_simpan_n]
	add	A1, H_lama
	PANGGIL	OPERATOR_NEW
	mov	r12, rax
	mov	dword ptr [rax], 1
	mov	ecx, [rbx + L_uid]
	mov	[rax + H_uid], ecx
	mov	[rsp + 96], rcx
	mov	rcx, [rbx + L_simpan_n]
	mov	[rax + H_n], rcx
	lea	rdi, [rax + H_lama]
	lea	rsi, [rbx + L_simpan]
	rep	movsb
	lea	rdi, [r12 + H_hash]
	lea	rsi, [rbx + L_baru + STR_UKURAN]
	mov	ecx, PANJANG_HASH
	rep	movsb
	lea	A1, [rsp + 32]
	lea	A2, [rip + r_password]
	lea	A3, [rsp + 96]
	call	t_susun_baru
	mov	[rsp + 64], r12
	lea	rax, [rip + atur_ganti]
	mov	[rsp + 80], rax
	lea	rax, [rip + ganti]
	mov	[rsp + 88], rax
	lea	A1, [rsp + 32]
	lea	A2, [rsp + 64]
	PANGGIL	save_queue_submit
	cmp	qword ptr [rsp + 80], 0
	je	1f
	lea	A1, [rsp + 64]
	mov	A3d, 3
	call	atur_ganti
1:	lea	A1, [rsp + 32]
	call	t_hapus
	LEPAS	112
	PULIH	r12
	ret
AKHIR simpan_hash

LOKAL mesin_mati
	RUANG	40
	PROLOG_SELESAI
	mov	byte ptr [rip + berhenti], 1
	lea	A1, [rip + isyarat]
	PANGGIL	sem_post
	mov	A1, [rip + benang]
	xor	A2d, A2d
	PANGGIL	pthread_join
	LEPAS	40
	ret
AKHIR mesin_mati

LOKAL pekerja
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN_SIDI
	RUANG	56
	PROLOG_SELESAI
	lea	rbx, [rip + loket]
.Ltunggu:
	lea	A1, [rip + isyarat]
	PANGGIL	sem_wait
	test	eax, eax
	jnz	.Ltunggu
	cmp	byte ptr [rip + berhenti], 0
	jne	.Lpekerja_selesai
	STR_SIAP rbx + L_baru
	lea	r10, [rbx + L_pilihan]
	mov	r11, [rbx + L_pilihan_n]
	cmp	byte ptr [rbx + L_daftar], 0
	je	3f
	cmp	dword ptr [rbx + L_uid], 0
	jne	3f
	test	r11, r11
	jnz	1f
	lea	r10, [rbx + L_password]
	mov	r11, [rbx + L_password_n]
1:	cmp	byte ptr [rbx + L_polos], 0
	je	2f
	lea	rdi, [rbx + L_baru]
	mov	rsi, r10
	mov	rcx, r11
	call	salin
	jmp	5f
2:	mov	A1, r10
	mov	A2, r11
	lea	A3, [rbx + L_baru + STR_UKURAN]
	call	hash_baru
	mov	[rbx + L_baru + STR_panjang], rax
	jmp	5f
3:	lea	r10, [rbx + L_password]
	mov	r11, [rbx + L_password_n]
	xor	ebp, ebp
4:	lea	rax, [rbx + L_baru + STR_UKURAN]
	ARG5Q	rax
	lea	A1, [rbx + L_simpan]
	mov	A2, [rbx + L_simpan_n]
	mov	A3, r10
	mov	A4, r11
	call	cocokkan
	mov	[rbx + L_hasil], al
	mov	qword ptr [rbx + L_baru + STR_panjang], PANJANG_HASH
	test	al, 1
	jnz	5f
	lea	r10, [rbx + L_pilihan]
	mov	r11, [rbx + L_pilihan_n]
	test	r11, r11
	jz	5f
	xor	ebp, 1
	jnz	4b
5:	inc	dword ptr [rip + dihitung]
	add	rbx, L_UKURAN
	lea	rax, [rip + loket + LOKET_BANYAK * L_UKURAN]
	cmp	rbx, rax
	jne	.Ltunggu
	lea	rbx, [rip + loket]
	jmp	.Ltunggu
.Lpekerja_selesai:
	xor	eax, eax
	LEPAS	56
	PULIH_SIDI
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR pekerja

LOKAL mesin
	RUANG	40
	PROLOG_SELESAI
	mov	eax, 1
	cmp	byte ptr [rip + menyala], 0
	jne	1f
	xor	A1d, A1d
	xor	A2d, A2d
	PANGGIL_DLL OPENSSL_init_crypto
	lea	A1, [rip + isyarat]
	xor	A2d, A2d
	xor	A3d, A3d
	PANGGIL	sem_init
	lea	A1, [rip + benang]
	xor	A2d, A2d
	lea	A3, [rip + pekerja]
	xor	A4d, A4d
	PANGGIL	pthread_create
	mov	ecx, eax
	xor	eax, eax
	test	ecx, ecx
	jnz	1f
	mov	byte ptr [rip + menyala], 1
	lea	A1, [rip + mesin_mati]
	PANGGIL	atexit
	mov	eax, 1
1:	LEPAS	40
	ret
AKHIR mesin

.macro HASIL_KOSONG letak
	lea	rdi, [\letak]
	lea	rsi, [rip + hasil_kosong]
	mov	ecx, auth_login_result_UKURAN / 8
	rep	movsq
.endm
.macro PINDAH_STR ke, dari
	movups	xmm0, [\dari]
	movups	[\ke], xmm0
.endm

#define M_tempat 32
#define M_hasil 64
#define M_alasan (M_hasil + auth_login_result_UKURAN)
#define M_nama M_alasan
#define M_UKURAN (M_alasan + 128)

FUNGSI auth_login
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	SIMPAN_SIDI
	RUANG	M_UKURAN
	PROLOG_SELESAI
	mov	r12, A1
	mov	r13, A2
	mov	r14, A3
	mov	rbx, [rip + loket_tulis]
	mov	rsi, [r13 + auth_login_form_password]
	mov	rcx, [r13 + auth_login_form_password + VEC_akhir]
	sub	rcx, rsi
	mov	rdx, [r13 + auth_login_form_account_name + STR_panjang]
	lea	rax, [rip + teks_kosong]
	dec	rdx
	cmp	rdx, 71
	ja	.Ltolak
	lea	rdx, [rcx - 1]
	cmp	rdx, MAKS_PASSWORD - 1
	ja	.Ltolak
	mov	[rbx + L_password_n], rcx
	lea	rdi, [rbx + L_password]
	rep	movsb
	mov	r11, rdi
	lea	rsi, [rbx + L_password]
	lea	rdi, [rbx + L_pilihan]
	call	dekode_url
	lea	rax, [rbx + L_pilihan]
	sub	rdi, rax
	test	r8d, r8d
	cmovz	rdi, r8
	mov	[rbx + L_pilihan_n], rdi
	xor	eax, eax
	mov	[rbx + L_uid], eax
	mov	[rbx + L_simpan_n], rax
	mov	al, [r13 + auth_login_form_registering]
	mov	[rbx + L_daftar], al
	test	al, al
	jz	.Lboleh

	mov	r10, [r13 + auth_login_form_account_name]
	mov	r11, [r13 + auth_login_form_account_name + STR_panjang]
	BERI_SV	r11, r10, M_tempat
	call	auth_account_name_problem
	test	rax, rax
	jnz	1f
	lea	r10, [rbx + L_pilihan]
	mov	r11, [rbx + L_pilihan_n]
	test	r11, r11
	jnz	2f
	lea	r10, [rbx + L_password]
	mov	r11, [rbx + L_password_n]
2:	BERI_SV	r11, r10, M_tempat
	call	auth_password_problem
	test	rax, rax
	jz	.Lboleh
1:	mov	A1, rax
	lea	A2, [rsp + M_tempat]
	call	t_c
	lea	A2, [rip + r_masalah]
	jmp	.Ltolak_resep

.Lboleh:
	lea	A1, [rbx + L_alamat]
	mov	A2, [r12 + ENET_EVENT_peer]
	call	asal
	mov	r15d, eax
	call	now_ms
	mov	rbp, rax
	mov	A1, rbx
	mov	A2, r13
	call	cari_akun
	mov	ecx, eax
	lea	rax, [rip + teks_sibuk]
	cmp	ecx, DB_error
	je	.Ltolak
	test	ecx, ecx
	jz	1f
	lea	rdi, [rbx + L_account_name]
	mov	rsi, [r13 + auth_login_form_account_name]
	mov	rcx, [r13 + auth_login_form_account_name + STR_panjang]
	call	salin
	mov	al, [rbx + L_daftar]
	xor	al, 1
	jmp	2f
1:	mov	al, 1
2:	movzx	eax, al
	lea	r15d, [r15 + rax * 2]
	test	r15d, r15d
	jnz	3f
	call	siap_daftar
	mov	A1, rax
	lea	A2, [rbx + L_alamat]
	mov	A3, rbp
	call	auth_hourly_limit_allows
	test	al, al
	jnz	3f
	lea	rax, [rbx + L_alamat]
	mov	[rsp + M_tempat], rax
	lea	A1, [rip + r_daftar_ditolak]
	lea	A2, [rsp + M_tempat]
	call	catat
	lea	rax, [rip + teks_jaringan]
	jmp	.Ltolak

3:	lea	rdi, [rbx + L_kunci]
	mov	rsi, [rbx + L_account_name]
	mov	rcx, [rbx + L_account_name + STR_panjang]
	call	salin
1:	dec	rdi
	cmp	rdi, rax
	jb	2f
	movzx	ecx, byte ptr [rdi]
	sub	ecx, 'A'
	cmp	ecx, 25
	ja	1b
	or	byte ptr [rdi], 0x20
	jmp	1b
2:	ARG5Q	rbp
	lea	A1, [rip + percobaan]
	lea	A2, [rbx + L_kunci]
	lea	A3, [rbx + L_alamat]
	mov	A4d, r15d
	and	A4d, 1
	call	auth_throttle_begin
	test	rax, rax
	jz	3f
	xor	edx, edx
	mov	ecx, 1000
	div	rcx
	inc	rax
	mov	[rsp + M_tempat + 16], rax
	lea	rdi, [rsp + M_nama]
	mov	[rsp + M_tempat], rdi
	lea	rax, [rbx + L_alamat]
	mov	[rsp + M_tempat + 8], rax
	lea	rsi, [r13 + auth_login_form_account_name]
	call	salin_cetak
	lea	A1, [rip + r_ditahan]
	lea	A2, [rsp + M_tempat]
	call	catat
	lea	A2, [rip + r_tunggu]
	jmp	.Ltolak_resep

3:	call	polos
	mov	[rbx + L_polos], al
	mov	eax, [rip + masuk]
	sub	eax, [rip + dijawab]
	cmp	eax, MAKS_ANTRE
	jae	.Lpenuh
	call	mesin
	test	eax, eax
	jz	.Lpenuh
	test	r15d, r15d
	jnz	1f
	lea	A1, [rip + pendaftaran]
	lea	A2, [rbx + L_alamat]
	mov	A3, rbp
	call	auth_hourly_limit_count
1:	mov	rax, [rip + masuk]
	inc	rax
	mov	[rip + masuk], rax
	mov	[rbx + L_id], rax
	mov	rcx, [r12 + ENET_EVENT_peer]
	mov	[rbx + L_player], rcx
	mov	rcx, [rcx + ENET_data]
	mov	[rcx + player_auth_request], rax
	mov	[rbx + L_jawab], r14
	mov	byte ptr [rbx + L_hasil], 0
	mov	rax, rbx
	call	loket_lanjut
	mov	[rip + loket_tulis], rax
	lea	A1, [rip + isyarat]
	PANGGIL	sem_post
	jmp	.Llogin_selesai

.Lpenuh:
	call	batalkan
	lea	A1, [rip + r_penuh]
	call	catat
	lea	rax, [rip + teks_sibuk]
	jmp	.Ltolak

.Ltolak_resep:
	STR_SIAP rsp + M_alasan
	lea	A1, [rsp + M_alasan]
	lea	A3, [rsp + M_tempat]
	call	t_susun
.Ltolak:
	HASIL_KOSONG rsp + M_hasil
	PINDAH_STR rsp + M_hasil + auth_login_result_reason, rax
	lea	A1, [rbx + L_rahasia]
	mov	A2d, L_UKURAN - L_rahasia
	PANGGIL_DLL OPENSSL_cleanse
	mov	A1, r12
	lea	A2, [rsp + M_hasil]
	call	r14
.Llogin_selesai:
	LEPAS	M_UKURAN
	PULIH_SIDI
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR auth_login

LOKAL loket_lanjut
	PROLOG_SELESAI
	add	rax, L_UKURAN
	lea	rcx, [rip + loket + LOKET_BANYAK * L_UKURAN]
	lea	rdx, [rip + loket]
	cmp	rax, rcx
	cmove	rax, rdx
	ret
AKHIR loket_lanjut

FUNGSI auth_is_busy
	PROLOG_SELESAI
	xor	eax, eax
	cmp	[A1 + player_auth_request], rax
	setne	al
	ret
AKHIR auth_is_busy

LOKAL jawab
	SIMPAN	r12
	RUANG	(32 + 24 + 72)
	PROLOG_SELESAI
	HASIL_KOSONG r13
	cmp	byte ptr [rbx + L_daftar], 0
	je	.Lperiksa
	cmp	dword ptr [rbx + L_uid], 0
	jne	.Lperiksa
	lea	rax, [rip + teks_sibuk]
	cmp	qword ptr [rbx + L_baru + STR_panjang], 0
	je	.Lalasan
	test	ebp, ebp
	jz	.Ljawab_selesai
	call	a_player_baru
	mov	r12, rax
	mov	A1, rax
	lea	A2, [rbx + L_account_name]
	lea	A3, [rbx + L_baru]
	PANGGIL	player_create_account
	test	al, al
	jz	1f
	call	berhasil
	mov	eax, [r12 + player_user_id]
	mov	[rbx + L_uid], eax
	lea	rdi, [rbx + L_account_name]
	mov	rsi, [r12 + player_account_name]
	mov	rcx, [r12 + player_account_name + STR_panjang]
	mov	eax, 79
	cmp	rcx, rax
	cmova	rcx, rax
	call	salin
	call	isi_tempat
	lea	A1, [rip + r_akun_baru]
	call	catat
	call	terima
	jmp	2f
1:	lea	rax, [rip + teks_dipakai]
	cmp	byte ptr [r12 + player_db_status], DB_duplicate
	je	3f
	call	batalkan
	lea	rax, [rip + teks_sibuk]
3:	PINDAH_STR r13 + auth_login_result_reason, rax
2:	mov	A1, r12
	PANGGIL	player_destroy
	mov	A1, r12
	PANGGIL	OPERATOR_DELETE
	jmp	.Ljawab_selesai

.Lperiksa:
	test	byte ptr [rbx + L_hasil], 1
	jnz	5f
	test	byte ptr [rbx + L_hasil], 2
	jz	4f
	call	batalkan
	lea	rax, [rip + teks_sibuk]
	jmp	.Lalasan
4:	lea	rdi, [rsp + 56]
	mov	[rsp + 32], rdi
	lea	rsi, [rbx + L_account_name]
	call	salin_cetak
	lea	rax, [rbx + L_alamat]
	mov	[rsp + 40], rax
	lea	A1, [rip + r_salah]
	lea	A2, [rsp + 32]
	call	catat
	cmp	byte ptr [rbx + L_daftar], 0
	je	.Ljawab_selesai
	lea	rax, [rip + teks_dipakai]
.Lalasan:
	PINDAH_STR r13 + auth_login_result_reason, rax
	jmp	.Ljawab_selesai

5:	call	berhasil
	cmp	byte ptr [rbx + L_polos], 0
	jne	6f
	test	byte ptr [rbx + L_hasil], 4
	jz	6f
	call	simpan_hash
	call	isi_tempat
	lea	A1, [rip + r_jadi_hash]
	call	catat
6:	call	terima
.Ljawab_selesai:
	LEPAS	(32 + 24 + 72)
	PULIH	r12
	ret
AKHIR jawab

LOKAL isi_tempat
	PROLOG_SELESAI
	lea	A2, [rip + tempat_tetap]
	lea	rax, [rbx + L_account_name]
	mov	[A2], rax
	mov	eax, [rbx + L_uid]
	mov	[A2 + 8], rax
	lea	rax, [rbx + L_alamat]
	mov	[A2 + 16], rax
	ret
AKHIR isi_tempat

LOKAL terima
	PROLOG_SELESAI
	mov	eax, [rbx + L_uid]
	mov	[r13 + auth_login_result_uid], eax
	PINDAH_STR r13 + auth_login_result_account_name, rbx + L_account_name
	ret
AKHIR terima

LOKAL berhasil
	RUANG	40
	PROLOG_SELESAI
	call	now_ms
	mov	A4, rax
	lea	A1, [rip + percobaan]
	lea	A2, [rbx + L_kunci]
	lea	A3, [rbx + L_alamat]
	LEPAS	40
	jmp	auth_throttle_success
AKHIR berhasil

LOKAL batalkan
	PROLOG_SELESAI
	lea	A1, [rip + percobaan]
	lea	A2, [rbx + L_kunci]
	lea	A3, [rbx + L_alamat]
	jmp	auth_throttle_undo
AKHIR batalkan

LOKAL umumkan
	.set	U_ikat, 32 + statement_UKURAN
	.set	U_jumlah, U_ikat + IKAT_UKURAN
	.set	U_UKURAN, (U_jumlah + 23) / 16 * 16 + 8
	RUANG	U_UKURAN
	PROLOG_SELESAI
	call	polos
	lea	A2, [rip + r_umum_hash]
	mov	A1d, 1
	test	eax, eax
	jz	2f
	lea	A2, [rip + r_umum_polos]
	call	t_ucap
	lea	A1, [rsp + 32]
	lea	A2, [rip + sql_hitung]
	PANGGIL	statement_init
	lea	rdi, [rsp + U_ikat]
	mov	ecx, IKAT_UKURAN / 8 + 1
	xor	eax, eax
	rep	stosq
	lea	rax, [rsp + U_jumlah]
	IKAT	rsp + U_ikat, TIPE_LONGLONG, 0
	lea	A1, [rsp + 32]
	xor	A2d, A2d
	lea	A3, [rsp + U_ikat]
	call	t_tanya
	cmp	eax, 2
	jne	1f
	lea	A3, [rsp + U_jumlah]
	cmp	qword ptr [A3], 0
	jle	1f
	mov	A1d, 1
	lea	A2, [rip + r_sudah_hash]
	call	t_ucap
1:	lea	A1, [rsp + 32]
	PANGGIL	statement_destroy
	jmp	3f
2:	call	t_ucap
3:	LEPAS	U_UKURAN
	ret
AKHIR umumkan

LOKAL putus_diam
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	112
	PROLOG_SELESAI
	call	now_ms
	mov	r12, rax
	LETAK	rcx, net_host
	mov	rcx, [rcx]
	test	rcx, rcx
	jz	4f
	cmp	rax, [rip + putus_berikut]
	jb	4f
	add	rax, 5000
	mov	[rip + putus_berikut], rax
	mov	rbx, [rcx + ENET_peers]
	mov	r13, [rcx + ENET_peerCount]
	jmp	3f
1:	cmp	dword ptr [rbx + ENET_state], KONEKSI
	jne	2f
	mov	rax, [rbx + ENET_data]
	test	rax, rax
	jz	2f
	mov	cl, [rax + player_logged_in]
	or	cl, [rax + player_displaced]
	jnz	2f
	mov	rcx, [rax + player_login_deadline]
	test	rcx, rcx
	jz	5f
	cmp	r12, rcx
	jb	2f
	lea	A1, [rsp + 48]
	mov	[rsp + 32], A1
	mov	A2, rbx
	call	asal
	lea	A1, [rip + r_diputus]
	lea	A2, [rsp + 32]
	call	catat
	mov	A1, rbx
	xor	A2d, A2d
	PANGGIL	enet_peer_disconnect_later
	jmp	2f
5:	lea	rcx, [r12 + 60000]
	mov	[rax + player_login_deadline], rcx
2:	add	rbx, ENET_PEER_UKURAN
	dec	r13
3:	test	r13, r13
	jnz	1b
4:	LEPAS	112
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR putus_diam

#define J_event 32
#define J_hasil (J_event + ENET_EVENT_UKURAN)
#define J_UKURAN (J_hasil + auth_login_result_UKURAN)

FUNGSI_JAGA auth_poll
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN_SIDI
	RUANG	J_UKURAN
	PROLOG_SELESAI
	cmp	byte ptr [rip + diumumkan], 0
	jne	.Lputaran
	mov	byte ptr [rip + diumumkan], 1
	call	umumkan
.Lputaran:
	mov	eax, [rip + dijawab]
	cmp	eax, [rip + dihitung]
	je	.Lpoll_habis
	inc	eax
	mov	[rip + dijawab], eax
	mov	rbx, [rip + loket_ambil]
	mov	rax, rbx
	call	loket_lanjut
	mov	[rip + loket_ambil], rax
	xor	ebp, ebp
	mov	r12, [rbx + L_player]
	cmp	dword ptr [r12 + ENET_state], KONEKSI
	jne	.Ljaga1
	mov	rax, [r12 + ENET_data]
	test	rax, rax
	jz	.Ljaga1
	mov	rcx, [rbx + L_id]
	cmp	[rax + player_auth_request], rcx
	jne	.Ljaga1
	and	qword ptr [rax + player_auth_request], 0
	inc	ebp
.Ljaga1:
	lea	r13, [rsp + J_hasil]
	call	jawab
	test	ebp, ebp
	jz	.Ljaga2
	lea	rdi, [rsp + J_event]
	xor	eax, eax
	mov	ecx, ENET_EVENT_UKURAN / 8
	rep	stosq
	mov	[rsp + J_event + ENET_EVENT_peer], r12
	lea	A1, [rsp + J_event]
	mov	A2, r13
	call	[rbx + L_jawab]
	nop
.Ljaga2:
	lea	A1, [rbx + L_rahasia]
	mov	A2d, L_UKURAN - L_rahasia
	PANGGIL_DLL OPENSSL_cleanse
	jmp	.Lputaran
.Lpoll_habis:
	call	putus_diam
	INGAT
	LEPAS	J_UKURAN
	PULIH_SIDI
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
	LANJUT
.Lgagal:
	lea	A2, [rsp + J_event + 8]
	call	t_tangkap
	lea	rax, [rbx + L_alamat]
	mov	[rsp + J_event], rax
	lea	A1, [rip + r_galat]
	lea	A2, [rsp + J_event]
	call	catat
	test	ebp, ebp
	jz	1f
	mov	A1, r12
	xor	A2d, A2d
	PANGGIL	enet_peer_disconnect_later
1:	PANGGIL	__cxa_end_catch
	jmp	.Ljaga2
.Lpoll_akhir:
TABEL_JAGA auth_poll
	LEWAT	auth_poll, auth_poll, .Ljaga1
	JAGA	auth_poll, .Ljaga1, .Ljaga2, .Lgagal, 1
	LEWAT	auth_poll, .Ljaga2, .Lpoll_akhir
TABEL_SELESAI auth_poll, _ZTISt9exception

FUNGSI auth_issue_ticket
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN_SIDI
	RUANG	104
	PROLOG_SELESAI
	mov	rbx, A1
	mov	ebp, A3d
	lea	A1, [rsp + 32]
	call	asal
	call	now_ms
	mov	r10, [rsp + 32]
	mov	r11, [rsp + 32 + STR_panjang]
	mov	A1, rbx
	lea	A2, [rip + tiket]
	mov	A3d, ebp
	call	terbitkan
	LEPAS	104
	PULIH_SIDI
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR auth_issue_ticket

LOKAL uraikan
	RUANG	40
	PROLOG_SELESAI
	mov	[rsp + 32], A2
	STR_SIAP A1
	lea	r10, [rip + r_karakter]
	lea	r11, [rip + r_tidak_ada]
	test	A2, A2
	cmovz	r10, r11
	mov	A2, r10
	lea	A3, [rsp + 32]
	call	t_susun
	LEPAS	40
	ret
AKHIR uraikan

#define R_permintaan 32
#define R_alamat (R_permintaan + P_UKURAN)
#define R_uuid (R_alamat + 64)
#define R_token (R_uuid + 64)
#define R_tempat (R_token + 64)
#define R_UKURAN (R_tempat + 64)

FUNGSI auth_redeem_ticket
	SIMPAN	rbx
	SIMPAN_SIDI
	RUANG	R_UKURAN
	PROLOG_SELESAI
	mov	[rsp + R_permintaan + P_uid], A2d
	movups	xmm0, [r8]
	movups	xmm1, [r9]
	movups	[rsp + R_permintaan + P_uuid_n], xmm0
	movups	[rsp + R_permintaan + P_token_n], xmm1
	mov	A2, A1
	lea	A1, [rsp + R_alamat]
	call	asal
	PINDAH_STR rsp + R_permintaan + P_alamat, rsp + R_alamat
	call	now_ms
	mov	[rsp + R_permintaan + P_sekarang], rax
	lea	A1, [rip + env_longgar]
	PANGGIL	getenv
	test	rax, rax
	jz	1f
	cmp	byte ptr [rax], '1'
	sete	al
1:	mov	[rsp + R_permintaan + P_longgar], al
	lea	A1, [rip + tiket]
	lea	A2, [rsp + R_permintaan]
	call	tukar
	mov	ebx, eax
	test	eax, eax
	jz	4f
	lea	rdx, [rip + sebab]
	xor	ecx, ecx
2:	add	rdx, rcx
	movzx	ecx, byte ptr [rdx]
	inc	rdx
	dec	eax
	jns	2b
	mov	[rsp + R_tempat + 32], rcx
	mov	[rsp + R_tempat + 40], rdx
	mov	eax, [rsp + R_permintaan + P_uid]
	mov	[rsp + R_tempat], rax
	lea	rax, [rsp + R_alamat]
	mov	[rsp + R_tempat + 8], rax
	lea	rax, [rip + t_ditolak]
	lea	rcx, [rip + t_diterima]
	mov	edx, 7
	cmp	ebx, DITERIMA_LONGGAR
	ja	3f
	mov	rax, rcx
	inc	edx
3:	mov	[rsp + R_tempat + 16], rdx
	mov	[rsp + R_tempat + 24], rax
	lea	A1, [rsp + R_uuid]
	mov	[rsp + R_tempat + 48], A1
	mov	A2, [rsp + R_permintaan + P_uuid_n]
	call	uraikan
	lea	A1, [rsp + R_token]
	mov	[rsp + R_tempat + 56], A1
	mov	A2, [rsp + R_permintaan + P_token_n]
	call	uraikan
	lea	A1, [rip + r_tiket]
	lea	A2, [rsp + R_tempat]
	call	catat
4:	xor	eax, eax
	cmp	ebx, DITERIMA_LONGGAR
	setbe	al
	LEPAS	R_UKURAN
	PULIH_SIDI
	PULIH	rbx
	ret
AKHIR auth_redeem_ticket

FUNGSI auth_refuse
	SIMPAN	rbx
	RUANG	96
	PROLOG_SELESAI
	mov	rbx, A1
	cmp	qword ptr [A2 + STR_panjang], 0
	je	1f
	mov	[rsp + 32], A2
	mov	dword ptr [rsp + 40], 3
	mov	byte ptr [rsp + 40 + text_packet_terminator], 0
	lea	A1, [rsp + 40 + text_packet_message]
	lea	A2, [rip + r_tolak]
	lea	A3, [rsp + 32]
	call	t_susun_baru
	mov	A1, rbx
	lea	A2, [rsp + 40]
	PANGGIL	send_text_packet
	lea	A1, [rsp + 40 + text_packet_message]
	call	t_hapus
1:	mov	A1, rbx
	lea	A2, [rip + pesan_gagal]
	LEPAS	96
	PULIH	rbx
	LOMPAT	send_text_packet
AKHIR auth_refuse
