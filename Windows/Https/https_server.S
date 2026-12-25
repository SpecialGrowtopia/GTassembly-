#include "macros.inc"
#include "offsets/https_server.inc"

#define MAKS_MINTA 8192
#define POTONG 2048
#define MAKS_KELUAR 14336
#define MAKS_BUANG 65536
#define MAKS_LANGKAH 64
#define SAMPAH 4096

#define SALAM 0
#define MINTA 1
#define JAWAB 2
#define PAMIT 3
#define SISA 4

#define S_ssl 0
#define S_tamu 8
#define S_dibuka 16
#define S_batas 24
#define S_jawab 32
#define S_kirim 40
#define S_tahap 48
#define S_langkah 52
#define S_alamat 56
#define S_n 88
#define S_balas 96
#define S_lanjut 112
#define S_isi 128
#define S_keluar (S_isi + MAKS_MINTA + POTONG)
#define S_UKURAN (S_keluar + MAKS_KELUAR)

#define T_penuh 16
#define T_aktif 24
#define T_UKURAN 32
#define T_JALUR 16
#define T_BANYAK 1024

#define DEBUG 0
#define INFO 1
#define WARN 2
#define ERROR 3

.macro CATAT tingkat, resep
	mov	A1d, \tingkat
	lea	A2, [rip + \resep]
	call	catat
.endm
.macro SEKARANG
	PANGGIL	now_ms
	mov	[rip + kini], rax
.endm

	.data
	.p2align 3
pendengar:	.quad	-1
saringan:	.quad	saringan + STR_lokal, 0, 0, 0
balas:		.quad	balas + STR_lokal, 0, 0, 0
jawab_ok:	.quad	jawab_ok + STR_lokal, 0, 0, 0
.macro LANGKAH f, dua=0, tiga=0, galat=0
	.quad	\f, \dua, \tiga, \galat
.endm
langkah:
	LANGKAH	0, galat=r_ctx
	LANGKAH	SSL_CTX_ctrl, CTX_MIN, TLS_12, r_tls12
	LANGKAH	SSL_CTX_ctrl, CTX_MODE, MODE
	LANGKAH	SSL_CTX_ctrl, CTX_TANPA_MODE, MODE_ULANG
	LANGKAH	SSL_CTX_ctrl, CTX_CACHE, CACHE_SERVER
	LANGKAH	SSL_CTX_ctrl, CTX_CACHE_N, 512
	LANGKAH	SSL_CTX_set_options, OPSI
	LANGKAH	SSL_CTX_set_session_id_context, sesi, 3
	LANGKAH	SSL_CTX_set_timeout, 3600
	LANGKAH	SSL_CTX_set_num_tickets, 1
	LANGKAH	SSL_CTX_set_default_passwd_cb, tanpa_sandi
	LANGKAH	SSL_CTX_use_certificate_chain_file, sertifikat, 0, r_sertifikat
	LANGKAH	SSL_CTX_use_PrivateKey_file, kunci_rsa, PEM, r_kunci
langkah_akhir:
	LANGKAH	SSL_CTX_check_private_key, 0, 0, r_pasangan
jawab:	.quad	0, 0, jawab_ok, 0, j400, j404 - j400, j404, j405 - j404, j405, j431 - j405, j431, jakhir - j431, jhalaman, jtanpa - jhalaman, jtanpa, jalih - jtanpa, jalih, jujung - jalih

	.bss
	.p2align 4
tamu:		.skip	T_BANYAK * T_JALUR * T_UKURAN
buangan:	.skip	SAMPAH
pesan:		.skip	512
alamat:		.skip	128
tempat:		.skip	80
ctx:		.quad	0
kolam:		.quad	0
urut:		.quad	0
soket:		.quad	0
kini:		.quad	0
dengar_pada:	.quad	0
henti_pada:	.quad	0
catat_sejak:	.quad	0
benang:		.quad	0
catat_n:	.long	0
panjang_alamat:	.long	0
jumlah:		.long	0
maks:		.long	0
per_tamu:	.long	0
jatah:		.long	0
berhenti:	.byte	0
jalan:		.byte	0
winsock:	.byte	0

RESEP j400
	.ascii	"HTTP/1.1 400 Bad Request\r\nContent-Type: text/plain\r\nContent-Length: 0\r\nConnection: close\r\n\r\n"
j404:	.ascii	"HTTP/1.1 404 Not Found\r\nContent-Type: text/plain\r\nContent-Length: 0\r\nConnection: close\r\n\r\n"
j405:	.ascii	"HTTP/1.1 405 Method Not Allowed\r\nContent-Type: text/plain\r\nContent-Length: 0\r\nConnection: close\r\n\r\n"
j431:	.ascii	"HTTP/1.1 431 Request Header Fields Too Large\r\nContent-Type: text/plain\r\nContent-Length: 0\r\nConnection: close\r\n\r\n"
jakhir:
jhalaman:
	.ascii	"HTTP/1.1 200 OK\r\nContent-Type: text/html; charset=utf-8\r\nContent-Length: 1003\r\nConnection: close\r\n\r\n"
	.ascii	"<!DOCTYPE html><html><head><meta charset=utf-8><meta name=viewport content=\"width=device-width,initial-scale=1\"><title>GrowID</title><style>html,body{height:100%;margin:0;background:transparent;font:18px sans-serif}body{display:fl"
	.ascii	"ex}form{margin:auto;width:320px;max-width:90vw;box-sizing:border-box;padding:20px;display:grid;gap:12px;background:#174f6bf0;border:3px solid #8fd3ee;border-radius:14px}h1{margin:0;color:#fff;font-size:24px;text-align:center}input"
	.ascii	",button{font:inherit;padding:11px;border:2px solid #8fd3ee;border-radius:9px}button{background:#3c9a33;color:#fff;font-weight:700}button+button{background:#2a7ba0}</style></head><body><form method=post action=/player/growid/login/"
	.ascii	"validate autocomplete=off><h1>GrowID</h1><input name=growId placeholder=GrowID pattern=[A-Za-z0-9]+ required autofocus><input name=password type=password placeholder=Password pattern=[A-Za-z0-9@._!-]+ required><button name=reg val"
	.ascii	"ue=0>Log in</button><button name=reg value=1>Register</button></form></body></html>"
jtanpa:	.ascii	"HTTP/1.1 200 OK\r\nContent-Type: application/json; charset=utf-8\r\nContent-Length: 65\r\nConnection: close\r\n\r\n{\"status\":\"error\",\"message\":\"Missing refreshToken or clientData\"}"
jalih:	.ascii	"HTTP/1.1 307 Temporary Redirect\r\nLocation: /player/growid/validate/checktoken\r\nContent-Type: text/plain; charset=utf-8\r\nContent-Length: 69\r\nConnection: close\r\n\r\nTemporary Redirect. Redirecting to /player/growid/validate/checktoken"
jujung:
lanjut:	.ascii	"HTTP/1.1 100 Continue\r\n\r\n"
#define LANJUT_N 25
abjad:	.ascii	"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
ekor:	.ascii	"ashboardvalidateecktoken"
	.p2align 4
kecil:		.fill	16, 1, 0x20
panjang_isi:	.ascii	"content-length: "
	.p2align 4
berkas:		.ascii	"/server_data.php"
sertifikat:	.asciz	"Https/server.crt"
kunci_rsa:	.asciz	"Https/server.key"
sesi:		.ascii	"tls"
env_port:	.asciz	"GT_HTTPS_PORT"
env_maks:	.asciz	"GT_HTTPS_MAX_CONN"
env_tamu:	.asciz	"GT_HTTPS_MAX_PER_IP"
env_bind:	.asciz	"GT_HTTPS_BIND"
bind_bawaan:	.asciz	"0.0.0.0"
gelap:		.asciz	"tanpa keterangan"
diputus:	.asciz	"koneksi diputus client"
kosong:		.asciz	"tidak ada"
langkah_soket:	.asciz	"membuat soket"
langkah_bind:	.asciz	"bind"
langkah_listen:	.asciz	"listen"
langkah_blok:	.asciz	"mode non-blocking"
tanpa_saran:	.byte	0
saran_dipakai:	.asciz	"port dipakai program lain (cek: netstat -ano | findstr LISTENING). "
#define saran_izin saran_dipakai
RESEP r_angka
	TEKS_DARI 0
	TEKS	" harus angka "
	ANGKA_I32 2
	TEKS	" sampai "
	ANGKA_I32 3
	TEKS	", dipakai "
	ANGKA_I32 4
	.byte	0
RESEP r_ctx
	TEKS	"HTTPS: SSL_CTX_new gagal: "
	TEKS_DARI 0
	.byte	0
RESEP r_tls12
	TEKS	"HTTPS: TLS 1.2 tidak didukung OpenSSL ini: "
	TEKS_DARI 0
	.byte	0
RESEP r_sertifikat
	TEKS	"HTTPS: sertifikat Https/server.crt tidak bisa dimuat: "
	TEKS_DARI 0
	TEKS	". buat dengan new_cert.ps1 atau openssl"
	.byte	0
RESEP r_kunci
	TEKS	"HTTPS: kunci Https/server.key tidak bisa dimuat atau bukan pasangan Https/server.crt: "
	TEKS_DARI 0
	.byte	0
RESEP r_pasangan
	TEKS	"HTTPS: kunci Https/server.key bukan pasangan Https/server.crt: "
	TEKS_DARI 0
	.byte	0
RESEP r_basi
	TEKS	"sertifikat Https/server.crt sudah kedaluwarsa "
	ANGKA_I32 0
	TEKS	" hari lalu"
	.byte	0
RESEP r_berlaku
	TEKS	"sertifikat berlaku "
	ANGKA_I32 0
	TEKS	" hari lagi"
	.byte	0
RESEP r_bind
	TEKS	"HTTPS: GT_HTTPS_BIND \""
	TEKS_STR 0
	TEKS	"\" bukan alamat IPv4 atau IPv6"
	.byte	0
RESEP r_port
	TEKS	"HTTPS: "
	TEKS_DARI 3
	TEKS	" "
	TEKS_DARI 5
	TEKS	":"
	ANGKA_I32 7
	TEKS	" gagal: "
	TEKS_DARI 0
	TEKS	" (kode "
	ANGKA_I32 2
	TEKS	"). "
	TEKS_DARI 8
	TEKS	"port lain bisa dipilih lewat GT_HTTPS_PORT"
	.byte	0
RESEP r_mati
	TEKS	"HTTPS dimatikan (GT_HTTPS_PORT=0); server_data.php harus dilayani program lain"
	.byte	0
RESEP r_dengar
	TEKS	"HTTPS mendengarkan di "
	TEKS_DARI 0
	TEKS	":"
	ANGKA_I32 2
	.byte	0
RESEP r_ok
	TEKS	"HTTP/1.1 200 OK\r\nContent-Type: text/plain\r\nContent-Length: "
	ANGKA_I64 1
	TEKS	"\r\nConnection: close\r\n\r\n"
	TEKS_STR 0
	.byte	0
RESEP r_token
	TEKS	"HTTP/1.1 200 OK\r\nContent-Type: text/html; charset=utf-8\r\nConnection: close\r\nContent-Length: "
	ANGKA_I64 2
	TEKS	"\r\n\r\n{\"status\":\"success\",\"message\":\"Account Validated.\",\"token\":\""
	TEKS_DARI 0
	TEKS	"\",\"url\":\"\",\"accountType\":\"growtopia\",\"accountAge\":2}"
	.byte	0
#define TOKEN_TETAP 112
RESEP r_accept
	TEKS	"HTTPS: accept gagal: "
	TEKS_DARI 0
	TEKS	" (kode "
	ANGKA_I32 2
	TEKS	")"
	.byte	0
RESEP r_poll
	TEKS	"HTTPS: poll gagal: "
	TEKS_DARI 0
	TEKS	" (kode "
	ANGKA_I32 2
	TEKS	")"
	.byte	0
RESEP r_batas
	TEKS	"HTTPS: "
	TEKS_DARI 0
	TEKS	" melewati batas koneksi per alamat"
	.byte	0
RESEP r_penuh
	TEKS	"HTTPS: penuh, "
	ANGKA_I32 0
	TEKS	" koneksi bersamaan"
	.byte	0
RESEP r_gagal
	TEKS	"HTTPS: "
	TEKS_DARI 0
	TEKS	" gagal: "
	TEKS_DARI 2
	TEKS	" (sni="
	TEKS_STR 4
	TEKS	")"
	.byte	0
RESEP r_minta
	TEKS	"HTTPS: "
	TEKS_DARI 0
	TEKS	" \""
	TEKS_STR 2
	TEKS	"\" -> "
	TEKS_DARI 3
	.byte	0
RESEP r_ulang
	TEKS	"HTTPS: "
	TEKS_DARI 0
	TEKS	", dicoba lagi"
	.byte	0
RESEP r_benang
	TEKS	"HTTPS: thread tidak bisa dibuat"
RESEP_SELESAI

FUNGSI https_classify
	PROLOG_SELESAI
	mov	r8, [rcx + SV_teks]
	mov	r9, [rcx + SV_panjang]
	xor	eax, eax
	test	r9, r9
	jz	9f
	add	r9, r8
	movzx	eax, byte ptr [r8]
	sub	eax, 'A'
	cmp	eax, 25
	ja	.Lsalah
	xor	r10d, r10d
	mov	rcx, r8
1:	movzx	eax, byte ptr [rcx]
	cmp	eax, 10
	je	3f
	cmp	eax, ' '
	jne	2f
	mov	r11, rcx
	test	r10, r10
	cmovz	r10, rcx
2:	inc	rcx
	cmp	rcx, r9
	jb	1b
.Lbelum:
	sub	r9, r8
	xor	eax, eax
	mov	edx, 5
	cmp	r9, MAKS_MINTA
	cmovae	eax, edx
9:	ret
3:	lea	rdx, [rcx - 1]
	cmp	byte ptr [rdx], 13
	cmovne	rdx, rcx
	test	r10, r10
	jz	.Lsalah
	cmp	r10, r11
	je	.Lsalah
	sub	rdx, r11
	cmp	rdx, 8
	jb	.Lsalah
	movabs	rax, 0x2e312f5054544820
	cmp	[r11], rax
	jne	.Lsalah
	cmp	dword ptr [r8], 0x20544547
	je	4f
	cmp	dword ptr [r8], 0x54534f50
	jne	.Lcara
	cmp	byte ptr [r8 + 4], ' '
	jne	.Lcara
4:	mov	rax, r10
5:	inc	rax
	cmp	rax, r11
	je	6f
	cmp	byte ptr [rax], '?'
	jne	5b
6:	mov	rdx, rax
	sub	rdx, r10
	cmp	rdx, 17
	jb	.Ltiada
	movups	xmm0, [rax - 16]
	pcmpeqb	xmm0, [rip + berkas]
	pmovmskb eax, xmm0
	cmp	eax, 0xffff
	jne	.Ltiada
7:	lea	rdx, [rcx + 1]
	cmp	rdx, r9
	jae	.Lbelum
	movzx	eax, byte ptr [rdx]
	cmp	eax, 10
	je	.Lutuh
	cmp	eax, 13
	jne	8f
	cmp	[rcx - 1], al
	jne	8f
	add	rdx, 1
	cmp	rdx, r9
	jae	.Lbelum
	cmp	byte ptr [rdx], 10
	je	.Lutuh
8:	inc	rcx
	cmp	rcx, r9
	jae	.Lbelum
	cmp	byte ptr [rcx], 10
	jne	8b
	jmp	7b
.Lutuh:	mov	eax, 1
	ret
.Lsalah:
	mov	eax, 2
	ret
.Ltiada:
	mov	eax, 3
	ret
.Lcara:	mov	eax, 4
	ret
AKHIR https_classify

LOKAL catat
	PROLOG_SELESAI
	lea	A3, [rip + tempat]
	jmp	t_ucap
AKHIR catat

LOKAL boleh
	PROLOG_SELESAI
	mov	rax, [rip + kini]
	mov	rcx, rax
	sub	rcx, [rip + catat_sejak]
	cmp	rcx, 1000
	jb	1f
	mov	[rip + catat_sejak], rax
	and	dword ptr [rip + catat_n], 0
1:	inc	dword ptr [rip + catat_n]
	cmp	dword ptr [rip + catat_n], 6
	ret
AKHIR boleh

LOKAL galat
	RUANG	40
	PROLOG_SELESAI
	PANGGIL_DLL WSAGetLastError
	LEPAS	40
	ret
AKHIR galat

LOKAL sebab
	RUANG	72
	PROLOG_SELESAI
	mov	[rip + tempat + 16], eax
	xor	r9d, r9d
	mov	r8d, eax
	xor	edx, edx
	mov	ecx, 0x1200
	lea	rax, [rip + pesan]
	mov	[rip + tempat + 8], rax
	mov	[rsp + 32], rax
	mov	qword ptr [rsp + 40], 256
	mov	[rsp + 48], r9
	PANGGIL_DLL FormatMessageA
	lea	rcx, [rip + pesan - 1]
1:	mov	[rip + tempat], rax
	test	eax, eax
	jz	2f
	cmp	byte ptr [rcx + rax], ' '
	lea	eax, [rax - 1]
	jbe	1b
2:
	LEPAS	72
	ret
AKHIR sebab

LOKAL sebab_ssl
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	r12, A2
	PANGGIL_DLL ERR_get_error
	mov	ebx, eax
	PANGGIL_DLL ERR_clear_error
	lea	A1, [rip + gelap]
	test	ebx, ebx
	jz	1f
	mov	A1d, ebx
	lea	A2, [rip + pesan]
	mov	A3d, 256
	PANGGIL_DLL ERR_error_string_n
	lea	A1, [rip + pesan]
1:	mov	A2, r12
	LEPAS	40
	PULIH	r12
	PULIH	rbx
	jmp	t_c
AKHIR sebab_ssl

LOKAL saring
	PROLOG_SELESAI
	lea	A1, [rip + saringan]
	jmp	t_saring
AKHIR saring

LOKAL teks_alamat
	RUANG	40
	PROLOG_SELESAI
	lea	A2, [A1 + 4]
	movzx	eax, word ptr [A1]
	lea	r10, [A1 + 8]
	cmp	eax, IP6
	cmove	A2, r10
	mov	A1d, eax
	lea	A3, [rip + pesan + 256]
	mov	byte ptr [A3], 0
	mov	A4d, 46
	PANGGIL_DLL inet_ntop
	lea	A1, [rip + pesan + 256]
	lea	A2, [rip + tempat]
	LEPAS	40
	jmp	t_c
AKHIR teks_alamat

LOKAL angka_env
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	ebp, A2d
	mov	r12d, A3d
	mov	r13d, A4d
	PANGGIL	getenv
	test	rax, rax
	jz	5f
	cmp	byte ptr [rax], 0
	je	5f
	xor	r9d, r9d
	cmp	byte ptr [rax], '-'
	sete	r9b
	add	rax, r9
	xor	ecx, ecx
	movzx	edx, byte ptr [rax]
1:	sub	edx, '0'
	cmp	edx, 9
	ja	4f
	imul	rcx, rcx, 10
	add	rcx, rdx
	bt	rcx, 31
	jc	4f
	inc	rax
	movzx	edx, byte ptr [rax]
	test	edx, edx
	jnz	1b
	mov	edx, ecx
	neg	edx
	test	r9d, r9d
	cmovnz	ecx, edx
	cmp	ecx, r12d
	jl	4f
	cmp	ecx, r13d
	jg	4f
	mov	ebp, ecx
	jmp	5f
4:	mov	A1, rbx
	lea	A2, [rip + tempat]
	call	t_c
	mov	[rip + tempat + 16], r12d
	mov	[rip + tempat + 24], r13d
	mov	[rip + tempat + 32], ebp
	CATAT	WARN, r_angka
5:	mov	eax, ebp
	LEPAS	40
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR angka_env

LOKAL setel
	RUANG	56
	PROLOG_SELESAI
	mov	[rsp + 48], r9d
	lea	r9, [rsp + 48]
	mov	dword ptr [rsp + 32], 4
	PANGGIL_DLL setsockopt
	LEPAS	56
	ret
AKHIR setel

LOKAL tutup_soket
	PROLOG_SELESAI
	jmp	[rip + __imp_closesocket]
AKHIR tutup_soket

LOKAL jatuhkan
	SIMPAN	rbx
	RUANG	48
	PROLOG_SELESAI
	mov	rbx, A1
	mov	A2d, SOL
	mov	A3d, SO_LINGER_
	mov	qword ptr [rsp + 40], 1
	lea	A4, [rsp + 40]
	mov	dword ptr [rsp + 32], 4
	PANGGIL_DLL setsockopt
	mov	A1, rbx
	call	tutup_soket
	LEPAS	48
	PULIH	rbx
	ret
AKHIR jatuhkan

LOKAL tanpa_sandi
	PROLOG_SELESAI
	xor	eax, eax
	ret
AKHIR tanpa_sandi

LOKAL muat_ctx
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	56
	PROLOG_SELESAI
	PANGGIL_DLL ERR_clear_error
	PANGGIL_DLL TLS_server_method
	mov	A1, rax
	PANGGIL_DLL SSL_CTX_new
	mov	[rip + ctx], rax
	mov	rbx, rax
	lea	r12, [rip + langkah]
	test	rax, rax
	jz	.Lctx_gagal
1:	add	r12, 32
	mov	A1, rbx
	mov	A2, [r12 + 8]
	mov	A3, [r12 + 16]
	xor	A4d, A4d
	call	[r12]
	cmp	qword ptr [r12 + 24], 0
	je	1b
	cmp	eax, 1
	jne	.Lctx_gagal
	lea	rax, [rip + langkah_akhir]
	cmp	r12, rax
	jne	1b
	mov	A1, rbx
	PANGGIL_DLL SSL_CTX_get0_certificate
	test	rax, rax
	jz	3f
	mov	A1, rax
	PANGGIL_DLL X509_get0_notAfter
	mov	A4, rax
	lea	A1, [rsp + 40]
	lea	A2, [rsp + 44]
	xor	A3d, A3d
	PANGGIL_DLL ASN1_TIME_diff
	cmp	eax, 1
	jne	3f
	mov	eax, [rsp + 40]
	lea	A2, [rip + r_berlaku]
	mov	r8d, eax
	or	r8d, [rsp + 44]
	jns	1f
	neg	eax
	lea	A2, [rip + r_basi]
	jmp	2f
1:	cmp	eax, 14
	mov	A1d, INFO
	jge	4f
2:	mov	A1d, WARN
4:	mov	[rip + tempat], eax
	call	catat
3:	mov	eax, 1
	jmp	5f
.Lctx_gagal:
	lea	A2, [rip + tempat]
	call	sebab_ssl
	mov	A1d, ERROR
	mov	A2, [r12 + 24]
	call	catat
	xor	eax, eax
5:	LEPAS	56
	PULIH	r12
	PULIH	rbx
	ret
AKHIR muat_ctx

LOKAL buka_port
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN_SIDI
	RUANG	(56 + AI_UKURAN)
	PROLOG_SELESAI
	mov	r12, A1
	mov	ebp, A2d
	lea	rdi, [rsp + 48]
	xor	eax, eax
	mov	ecx, AI_UKURAN / 8 + 1
	rep	stosq
	mov	dword ptr [rsp + 48 + AI_flags], AI_ANGKA
	mov	dword ptr [rsp + 48 + AI_socktype], 1
	mov	A1, r12
	xor	A2d, A2d
	lea	A3, [rsp + 48]
	lea	A4, [rsp + 40]
	PANGGIL_DLL getaddrinfo
	mov	rbx, [rsp + 40]
	test	eax, eax
	jnz	1f
	test	rbx, rbx
	jnz	2f
1:	mov	A1, r12
	PANGGIL	strlen
	mov	A2, r12
	mov	A3, rax
	mov	A4d, 64
	call	saring
	mov	[rip + tempat], rax
	CATAT	ERROR, r_bind
	xor	eax, eax
	jmp	.Lport_akhir
2:	mov	rax, [rbx + AI_addr]
	mov	ecx, ebp
	xchg	cl, ch
	mov	[rax + 2], cx
	mov	A1d, [rbx + AI_family]
	mov	A2d, ALIRAN
	mov	A3d, TCP
	PANGGIL_DLL socket
	mov	[rip + pendengar], rax
	lea	r13, [rip + langkah_soket]
	cmp	rax, -1
	je	.Lport_gagal
	mov	A1, rax
	mov	A2d, SOL
	mov	A3d, SO_REUSE
	mov	A4d, 1
	call	setel
	cmp	dword ptr [rbx + AI_family], IP6
	jne	3f
	mov	A1, [rip + pendengar]
	mov	A2d, IP6_LEVEL
	mov	A3d, IP6_SAJA
	xor	A4d, A4d
	call	setel
3:	mov	A1, [rip + pendengar]
	mov	A2, [rbx + AI_addr]
	mov	A3d, [rbx + AI_addrlen]
	PANGGIL_DLL bind
	lea	r13, [rip + langkah_bind]
	test	eax, eax
	jnz	.Lport_gagal
	mov	A1, [rip + pendengar]
	mov	A2d, ANTRE
	PANGGIL_DLL listen
	lea	r13, [rip + langkah_listen]
	test	eax, eax
	jnz	.Lport_gagal
	mov	A1, [rip + pendengar]
	call	tanpa_blok
	lea	r13, [rip + langkah_blok]
	test	eax, eax
	jnz	.Lport_gagal
	mov	ebp, 1
	jmp	4f
.Lport_gagal:
	call	galat
	call	sebab
	lea	A1, [rip + tanpa_saran]
	lea	rax, [rip + saran_dipakai]
	cmp	dword ptr [rip + tempat + 16], E_DIPAKAI
	cmove	A1, rax
	lea	rax, [rip + saran_izin]
	cmp	dword ptr [rip + tempat + 16], E_IZIN
	cmove	A1, rax
	lea	A2, [rip + tempat + 64]
	call	t_c
	mov	A1, r13
	lea	A2, [rip + tempat + 24]
	call	t_c
	mov	A1, r12
	lea	A2, [rip + tempat + 40]
	call	t_c
	mov	[rip + tempat + 56], ebp
	CATAT	ERROR, r_port
	xor	ebp, ebp
4:	mov	A1, rbx
	PANGGIL_DLL freeaddrinfo
	mov	eax, ebp
.Lport_akhir:
	LEPAS	(56 + AI_UKURAN)
	PULIH_SIDI
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR buka_port

LOKAL tanpa_blok
	RUANG	40
	PROLOG_SELESAI
	mov	dword ptr [rsp + 32], 1
	lea	r8, [rsp + 32]
	mov	edx, 0x8004667e
	PANGGIL_DLL ioctlsocket
	LEPAS	40
	ret
AKHIR tanpa_blok

LOKAL bereskan
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
1:	mov	ebx, [rip + jumlah]
	sub	ebx, 1
	js	2f
	mov	[rip + jumlah], ebx
	mov	rax, [rip + urut]
	mov	rax, [rax + rbx * 8]
	mov	A1, [rax + S_ssl]
	PANGGIL_DLL SSL_free
	imul	eax, ebx, POLL_UKURAN
	mov	rcx, [rip + soket]
	mov	A1, [rcx + rax + POLL_UKURAN]
	call	tutup_soket
	jmp	1b
2:	mov	A1, [rip + pendengar]
	cmp	A1, -1
	je	3f
	call	tutup_soket
	or	qword ptr [rip + pendengar], -1
3:	xor	ebx, ebx
	mov	A1, [rip + ctx]
	mov	[rip + ctx], rbx
	PANGGIL_DLL SSL_CTX_free
	mov	A1, [rip + kolam]
	mov	[rip + kolam], rbx
	PANGGIL	free
	xchg	[rip + winsock], bl
	test	bl, bl
	jz	4f
	PANGGIL_DLL WSACleanup
4:
	LEPAS	32
	PULIH	rbx
	ret
AKHIR bereskan

FUNGSI https_open
	SIMPAN	rbx
	SIMPAN	rbp
	RUANG	(8 + 32 + 416)
	PROLOG_SELESAI
	mov	byte ptr [rip + berhenti], 0
	mov	ecx, 0x202
	lea	rdx, [rsp + 32]
	PANGGIL_DLL WSAStartup
	test	eax, eax
	sete	byte ptr [rip + winsock]
	lea	A1, [rip + env_port]
	mov	A2d, 443
	xor	A3d, A3d
	mov	A4d, 65535
	call	angka_env
	mov	ebp, eax
	test	eax, eax
	jnz	1f
	CATAT	WARN, r_mati
	jmp	.Lbuka_ya
1:	lea	A1, [rip + env_maks]
	mov	A2d, 256
	mov	A3d, 1
	mov	A4d, 4096
	call	angka_env
	mov	[rip + maks], eax
	lea	A1, [rip + env_tamu]
	mov	A2d, 32
	xor	A3d, A3d
	mov	A4d, 4096
	call	angka_env
	mov	[rip + per_tamu], eax
	imul	eax, eax, 200
	sub	eax, 100
	mov	[rip + jatah], eax
	lea	A1, [rip + env_bind]
	PANGGIL	getenv
	lea	rbx, [rip + bind_bawaan]
	test	rax, rax
	jz	2f
	cmp	byte ptr [rax], 0
	cmovne	rbx, rax
2:	call	muat_ctx
	test	eax, eax
	jz	.Lbuka_gagal
	mov	A1, rbx
	mov	A2d, ebp
	call	buka_port
	test	eax, eax
	jz	.Lbuka_gagal

	mov	A1d, [rip + maks]
	mov	A2d, S_UKURAN + 8 + 2 * POLL_UKURAN
	PANGGIL	calloc
	test	rax, rax
	jz	.Lbuka_gagal
	mov	[rip + kolam], rax
	mov	r8d, [rip + maks]
	imul	rcx, r8, S_UKURAN
	add	rcx, rax
	mov	[rip + urut], rcx
	lea	rdx, [rcx + r8 * 8]
	mov	[rip + soket], rdx
3:	mov	[rcx], rax
	add	rax, S_UKURAN
	add	rcx, 8
	dec	r8d
	jnz	3b
	mov	rax, [rip + pendengar]
	mov	[rdx], eax
	mov	word ptr [rdx + POLL_events], POLL_BACA

	lea	A1, [rsp + 32]
	LETAK	A2, server_info_now
	PANGGIL	server_info_to_text
	lea	rax, [rsp + 32]
	mov	[rip + tempat], rax
	mov	rcx, [rax + STR_panjang]
	mov	[rip + tempat + 8], rcx
	lea	A1, [rip + jawab_ok]
	and	qword ptr [A1 + STR_panjang], 0
	lea	A2, [rip + r_ok]
	lea	A3, [rip + tempat]
	call	t_susun
	movups	xmm0, [rax]
	movups	[rip + jawab + 16], xmm0
	lea	A1, [rsp + 32]
	call	t_hapus
	mov	A1, rbx
	lea	A2, [rip + tempat]
	call	t_c
	mov	[rip + tempat + 16], ebp
	CATAT	INFO, r_dengar
.Lbuka_ya:
	mov	eax, 1
	jmp	4f
.Lbuka_gagal:
	call	bereskan
	xor	eax, eax
4:	LEPAS	(8 + 32 + 416)
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR https_open

FUNGSI https_start
	RUANG	40
	PROLOG_SELESAI
	cmp	qword ptr [rip + pendengar], -1
	je	1f
	cmp	byte ptr [rip + jalan], 0
	jne	1f
	lea	A1, [rip + benang]
	xor	A2d, A2d
	lea	A3, [rip + layani]
	xor	A4d, A4d
	PANGGIL	pthread_create
	test	eax, eax
	sete	byte ptr [rip + jalan]
	jz	1f
	CATAT	ERROR, r_benang
1:	LEPAS	40
	ret
AKHIR https_start

FUNGSI https_request_stop
	PROLOG_SELESAI
	mov	byte ptr [rip + berhenti], 1
	ret
AKHIR https_request_stop

FUNGSI https_stop
	RUANG	40
	PROLOG_SELESAI
	mov	byte ptr [rip + berhenti], 1
	cmp	byte ptr [rip + jalan], 0
	je	1f
	mov	A1, [rip + benang]
	xor	A2d, A2d
	PANGGIL	pthread_join
	mov	byte ptr [rip + jalan], 0
1:	call	bereskan
	LEPAS	40
	ret
AKHIR https_stop

LOKAL sambut
	PROLOG_SELESAI
	xor	eax, eax
	cmp	[rip + per_tamu], eax
	je	9f
	xor	r8d, r8d
	mov	ecx, 0xffff0000
	mov	r9d, [rip + alamat + 4]
	shl	r9, 32
	or	r9, rcx
	cmp	word ptr [rip + alamat], IP6
	jne	2f
	mov	r8, [rip + alamat + 8]
	mov	r9, [rip + alamat + 16]
	cmp	r9d, ecx
	jne	3f
	test	r8, r8
	jz	2f
3:	xor	r9d, r9d
2:	mov	rax, r8
	xor	rax, r9
	movabs	rcx, 0x9e3779b97f4a7c15
	imul	rax, rcx
	shr	rax, 64 - 10
	shl	eax, 9
	lea	rcx, [rip + tamu]
	add	rcx, rax
	mov	r11, [rip + kini]
	xor	r10d, r10d
	xor	eax, eax
4:	cmp	[rcx], r8
	jne	5f
	cmp	[rcx + 8], r9
	je	7f
5:	cmp	dword ptr [rcx + T_aktif], 0
	jne	6f
	cmp	[rcx + T_penuh], r11
	cmovbe	r10, rcx
6:	add	rcx, T_UKURAN
	inc	eax
	cmp	eax, T_JALUR
	jne	4b
	xor	eax, eax
	test	r10, r10
	jz	9f
	mov	rcx, r10
	mov	[rcx], r8
	mov	[rcx + 8], r9
7:	xor	eax, eax
	mov	edx, [rip + per_tamu]
	cmp	[rcx + T_aktif], edx
	jge	8f
	mov	rdx, [rcx + T_penuh]
	cmp	rdx, r11
	cmovb	rdx, r11
	mov	r8, rdx
	sub	r8, r11
	mov	r9d, [rip + jatah]
	cmp	r8, r9
	ja	8f
	add	rdx, 100
	mov	[rcx + T_penuh], rdx
	inc	dword ptr [rcx + T_aktif]
	mov	rax, rcx
9:	clc
	ret
8:	stc
	ret
AKHIR sambut

LOKAL tutup
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	32
	PROLOG_SELESAI
	mov	r12, [rip + urut]
	mov	rbx, [r12 + rbp * 8 - 8]
	imul	r13d, ebp, POLL_UKURAN
	add	r13, [rip + soket]
	mov	rax, [rbx + S_tamu]
	test	rax, rax
	jz	1f
	dec	dword ptr [rax + T_aktif]
1:	lea	A1, [rbx + S_isi]
	xor	A2d, A2d
	mov	A3, [rbx + S_n]
	PANGGIL	memset
	lea	A1, [rbx + S_keluar]
	xor	A2d, A2d
	mov	A3, [rbx + S_balas + 8]
	PANGGIL	memset
	mov	A1, [rbx + S_ssl]
	PANGGIL_DLL SSL_free
	mov	A1, [r13]
	cmp	dword ptr [rbx + S_tahap], SISA
	jne	2f
	call	tutup_soket
	jmp	3f
2:	LETAK	rax, metrics_https_failed
	lock inc qword ptr [rax]
	call	jatuhkan
3:	mov	eax, [rip + jumlah]
	mov	rcx, [r12 + rax * 8 - 8]
	mov	[r12 + rax * 8 - 8], rbx
	mov	[r12 + rbp * 8 - 8], rcx
	dec	dword ptr [rip + jumlah]
	imul	eax, eax, POLL_UKURAN
	add	rax, [rip + soket]
	movups	xmm0, [rax]
	movups	[r13], xmm0
	LEPAS	32
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR tutup

LOKAL longgarkan
	SIMPAN	rbp
	RUANG	32
	PROLOG_SELESAI
	mov	ecx, [rip + jumlah]
	mov	rdx, [rip + urut]
	mov	r8, [rip + kini]
	sub	r8, 999
	xor	ebp, ebp
	xor	eax, eax
1:	inc	eax
	cmp	eax, ecx
	ja	3f
	mov	r9, [rdx + rax * 8 - 8]
	cmp	dword ptr [r9 + S_tahap], SISA
	je	2f
	cmp	[r9 + S_dibuka], r8
	jae	1b
	mov	r8, [r9 + S_dibuka]
	mov	ebp, eax
	jmp	1b
2:	mov	ebp, eax
3:	xor	eax, eax
	test	ebp, ebp
	jz	4f
	call	tutup
	mov	eax, 1
4:	LEPAS	32
	PULIH	rbp
	ret
AKHIR longgarkan

LOKAL terima
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	40
	PROLOG_SELESAI
	mov	r14d, 128
.Lterima:
	mov	A1, [rip + pendengar]
	lea	A2, [rip + alamat]
	lea	A3, [rip + panjang_alamat]
	mov	dword ptr [A3], 128
	PANGGIL_DLL accept
	mov	r12, rax
	cmp	rax, -1
	jne	2f
	call	galat
	cmp	eax, E_NANTI
	je	.Lterima_selesai
	cmp	eax, E_HABIS1
	je	1f
	cmp	eax, E_HABIS2
	jne	.Lterima_lagi
1:	call	sebab
	mov	rax, [rip + kini]
	add	rax, 200
	mov	[rip + dengar_pada], rax
	call	boleh
	jnc	.Lterima_selesai
	CATAT	ERROR, r_accept
	jmp	.Lterima_selesai

2:	call	sambut
	mov	r13, rax
	jnc	3f
	mov	A1, r12
	call	jatuhkan
	LETAK	rax, metrics_https_rejected
	lock inc qword ptr [rax]
	call	boleh
	jnc	.Lterima_lagi
	lea	A1, [rip + alamat]
	call	teks_alamat
	CATAT	WARN, r_batas
	jmp	.Lterima_lagi

3:	mov	eax, [rip + jumlah]
	cmp	eax, [rip + maks]
	jb	4f
	call	longgarkan
	test	eax, eax
	jnz	4f
	xor	ebx, ebx
	call	tolak
	call	boleh
	jnc	.Lterima_lagi
	mov	eax, [rip + jumlah]
	mov	[rip + tempat], eax
	CATAT	WARN, r_penuh
	jmp	.Lterima_lagi

4:	PANGGIL_DLL ERR_clear_error
	mov	A1, [rip + ctx]
	PANGGIL_DLL SSL_new
	mov	rbx, rax
	test	rax, rax
	jz	.Ltolak
	mov	A1, r12
	call	tanpa_blok
	test	eax, eax
	jnz	.Ltolak
	mov	A1, rbx
	mov	A2d, r12d
	PANGGIL_DLL SSL_set_fd
	cmp	eax, 1
	jne	.Ltolak
	mov	A1, rbx
	PANGGIL_DLL SSL_set_accept_state
	mov	A1, r12
	mov	A2d, TCP
	mov	A3d, NODELAY
	mov	A4d, 1
	call	setel
	mov	eax, [rip + jumlah]
	mov	rcx, [rip + urut]
	mov	rcx, [rcx + rax * 8]
	inc	eax
	mov	[rip + jumlah], eax
	imul	eax, eax, POLL_UKURAN
	add	rax, [rip + soket]
	mov	[rax], r12
	mov	dword ptr [rax + POLL_events], POLL_BACA
	mov	[rcx + S_ssl], rbx
	mov	[rcx + S_tamu], r13
	mov	rax, [rip + kini]
	mov	[rcx + S_dibuka], rax
	add	rax, 10000
	mov	[rcx + S_batas], rax
	xor	eax, eax
	mov	[rcx + S_kirim], rax
	mov	[rcx + S_balas + 8], rax
	mov	[rcx + S_lanjut], rax
	mov	[rcx + S_tahap], rax
	mov	[rcx + S_n], rax
	movups	xmm0, [rip + alamat]
	movups	xmm1, [rip + alamat + 12]
	movups	[rcx + S_alamat], xmm0
	movups	[rcx + S_alamat + 12], xmm1
.Lterima_lagi:
	dec	r14d
	jnz	.Lterima
.Lterima_selesai:
	INGAT
	LEPAS	40
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
	LANJUT
.Ltolak:
	call	tolak
	jmp	.Lterima_lagi
AKHIR terima

LOKAL tolak
	RUANG	40
	PROLOG_SELESAI
	test	r13, r13
	jz	1f
	dec	dword ptr [r13 + T_aktif]
1:	mov	A1, rbx
	PANGGIL_DLL SSL_free
	LETAK	rax, metrics_https_rejected
	lock inc qword ptr [rax]
	mov	A1, r12
	call	jatuhkan
	LEPAS	40
	ret
AKHIR tolak

LOKAL tunggu
	SIMPAN	rbp
	RUANG	32
	PROLOG_SELESAI
	mov	A1, [rbx + S_ssl]
	PANGGIL_DLL SSL_get_error
	mov	ebp, eax
	mov	ecx, POLL_BACA
	cmp	eax, MAU_BACA
	je	1f
	mov	ecx, POLL_TULIS
	cmp	eax, MAU_TULIS
	jne	2f
1:	mov	[r12 + POLL_events], cx
	mov	eax, 1
	jmp	5f
2:	xor	A1d, A1d
	PANGGIL	logger_enabled
	test	al, al
	jz	4f
	call	boleh
	jnc	4f
	lea	A1, [rbx + S_alamat]
	call	teks_alamat
	cmp	ebp, GALAT_SSL
	jne	3f
	lea	A2, [rip + tempat + 16]
	call	sebab_ssl
	jmp	6f
3:	lea	A1, [rip + diputus]
	lea	A2, [rip + tempat + 16]
	call	t_c
6:	mov	A1, [rbx + S_ssl]
	xor	A2d, A2d
	PANGGIL_DLL SSL_get_servername
	lea	rbp, [rip + kosong]
	test	rax, rax
	cmovnz	rbp, rax
	mov	A1, rbp
	PANGGIL	strlen
	mov	A2, rbp
	mov	A3, rax
	mov	A4d, 64
	call	saring
	mov	[rip + tempat + 32], rax
	CATAT	DEBUG, r_gagal
4:	xor	eax, eax
5:	LEPAS	32
	PULIH	rbp
	ret
AKHIR tunggu

LOKAL pilih
	SIMPAN	rbp
	RUANG	32
	PROLOG_SELESAI
	mov	ebp, eax
	shl	eax, 4
	lea	rcx, [rip + jawab]
	add	rcx, rax
	lea	rax, [rbx + S_balas]
	cmp	ebp, 9
	cmove	rcx, rax
	mov	[rbx + S_jawab], rcx
	mov	dword ptr [rbx + S_tahap], JAWAB
	LETAK	rax, metrics_https_served
	LETAK	rcx, metrics_https_rejected
	lea	edx, [rbp - 2]
	cmp	edx, 4
	cmovb	rax, rcx
	setae	bpl
	lock inc qword ptr [rax]
	movzx	ebp, bpl
	mov	A1d, ebp
	PANGGIL	logger_enabled
	test	al, al
	jz	3f
	call	boleh
	jnc	3f
	lea	A1, [rbx + S_alamat]
	call	teks_alamat
	lea	A2, [rbx + S_isi]
	xor	A3d, A3d
1:	cmp	A3, [rbx + S_n]
	je	2f
	cmp	byte ptr [A2 + A3], 10
	je	2f
	cmp	byte ptr [A2 + A3], 13
	je	2f
	inc	A3
	jmp	1b
2:	mov	A4d, 80
	call	saring
	mov	[rip + tempat + 16], rax
	mov	rax, [rbx + S_jawab]
	mov	rax, [rax]
	add	rax, 9
	mov	qword ptr [rip + tempat + 24], 3
	mov	[rip + tempat + 32], rax
	mov	A1d, ebp
	lea	A2, [rip + r_minta]
	call	catat
3:	LEPAS	32
	PULIH	rbp
	ret
AKHIR pilih

LOKAL masuk
	RUANG	40
	PROLOG_SELESAI
	lea	r8, [rbx + S_isi]
	mov	r9, [rbx + S_n]
	add	r9, r8
1:	inc	r8
	cmp	byte ptr [r8], ' '
	jne	1b
2:	inc	r8
	cmp	byte ptr [r8], '?'
	je	3f
	cmp	byte ptr [r8], ' '
	jne	2b
3:	mov	rax, [r8 - 8]
	lea	rcx, [rip + ekor]
	mov	r11d, 3
1:	cmp	rax, [rcx + r11 * 8 - 8]
	je	.Lkepala
	dec	r11d
	jnz	1b
	mov	eax, 3
	jmp	.Lmasuk_selesai

.Lkepala:
	cmp	r11d, 3
	jne	1f
	cmp	byte ptr [r8 - 12], 'e'
	setne	al
	movzx	eax, al
	add	r11d, eax
1:	xor	r10d, r10d
1:	cmp	r8, r9
	jae	.Lkurang
	inc	r8
	cmp	byte ptr [r8 - 1], 10
	jne	1b
	cmp	r8, r9
	jae	.Lkurang
	mov	eax, [r8]
	cmp	al, 10
	je	3f
	cmp	ax, 0x0a0d
	je	2f
	or	eax, 0x20202020
	cmp	eax, 0x65707865
	jne	4f
	or	r11d, 0x100
4:	movups	xmm0, [r8]
	por	xmm0, [rip + kecil]
	pcmpeqb	xmm0, [rip + panjang_isi]
	pmovmskb eax, xmm0
	not	eax
	test	eax, 0x7fff
	jnz	1b
	lea	rcx, [r8 + 15]
	xor	r10d, r10d
5:	movzx	eax, byte ptr [rcx]
	inc	rcx
	cmp	eax, ' '
	je	5b
	sub	eax, '0'
	cmp	eax, 9
	ja	1b
	imul	r10d, r10d, 10
	add	r10d, eax
	jmp	5b
2:	inc	r8
3:	inc	r8
	lea	rax, [r8 + r10]
	cmp	rax, r9
	ja	.Llanjut
	mov	r9, rax
	movzx	r11d, r11b
	mov	eax, 8
	cmp	r11d, 4
	je	.Lmasuk_selesai
	mov	eax, 6
	dec	r11d
	jz	.Lmasuk_selesai

	mov	rcx, r8
	mov	rdx, r8
	jmp	3f
1:	movzx	eax, byte ptr [rdx]
	inc	rdx
	cmp	al, '%'
	jne	2f
	movzx	eax, word ptr [rdx]
	add	rdx, 2
	mov	r10d, eax
	shr	r10d, 6
	and	r10d, 0x0101
	and	eax, 0x0f0f
	lea	r10d, [r10 + r10 * 8]
	add	eax, r10d
	shl	al, 4
	or	al, ah
2:	mov	[rcx], al
	inc	rcx
3:	cmp	rdx, r9
	jb	1b

	lea	r10, [rbx + S_keluar]
	dec	r11d
	jnz	.Ltoken
	mov	word ptr [rcx], 0
	lea	r11, [rip + abjad]
1:	cmp	r8, rcx
	jae	3f
	mov	eax, [r8]
	add	r8, 3
	bswap	eax
	mov	r9d, 4
2:	rol	eax, 6
	mov	edx, eax
	and	edx, 63
	mov	dl, [r11 + rdx]
	mov	[r10], dl
	inc	r10
	dec	r9d
	jnz	2b
	jmp	1b
3:	mov	r9, r10
4:	cmp	r8, rcx
	je	5f
	dec	r8
	dec	r9
	mov	byte ptr [r9], '='
	jmp	4b
5:	lea	r8, [rbx + S_keluar]
	jmp	.Lbalas

.Ltoken:
	movabs	r9, 0x5468736572666572
	movabs	r10, 0x3d6e656b6f546873
1:	lea	rdx, [r8 + 13]
	mov	eax, 7
	cmp	rdx, rcx
	jae	.Lmasuk_selesai
	inc	r8
	cmp	[rdx - 13], r9
	jne	1b
	cmp	[rdx - 8], r10
	jne	1b
	mov	r8, rdx
	mov	r10, rdx
2:	movzx	eax, byte ptr [r10]
	inc	r10
	lea	edx, [rax - '+']
	cmp	edx, 15
	jb	3f
	cmp	eax, '='
	je	3f
	or	eax, 0x20
	sub	eax, 'a'
	cmp	eax, 26
	jae	4f
3:	cmp	r10, rcx
	jb	2b
	inc	r10
4:	dec	r10
.Lbalas:
	mov	eax, 7
	sub	r10, r8
	jz	.Lmasuk_selesai
	mov	[rip + tempat], r10
	mov	[rip + tempat + 8], r8
	add	r10, TOKEN_TETAP
	mov	[rip + tempat + 16], r10
	lea	A1, [rip + balas]
	lea	A2, [rip + r_token]
	lea	A3, [rip + tempat]
	call	t_susun
	lea	A1, [rbx + S_keluar]
	mov	A2, [rip + balas]
	mov	A3, [rip + balas + STR_panjang]
	mov	[rbx + S_balas], A1
	mov	[rbx + S_balas + 8], A3
	PANGGIL	memcpy
	mov	A1, [rip + balas]
	xor	A2d, A2d
	mov	A3, A2
	xchg	A3, [rip + balas + STR_panjang]
	PANGGIL	memset
	mov	eax, 9
	jmp	.Lmasuk_selesai

.Llanjut:
	test	r11d, 0x100
	jz	.Lkurang
	bts	dword ptr [rbx + S_lanjut], 0
	jc	.Lkurang
	mov	A1, [rbx + S_ssl]
	lea	A2, [rip + lanjut]
	mov	A3d, LANJUT_N
	PANGGIL_DLL SSL_write
.Lkurang:
	xor	eax, eax
	mov	ecx, 5
	cmp	qword ptr [rbx + S_n], MAKS_MINTA
	cmovae	eax, ecx
.Lmasuk_selesai:
	LEPAS	40
	ret
AKHIR masuk

LOKAL maju
	RUANG	56
	PROLOG_SELESAI
.Lmaju:
	inc	dword ptr [rbx + S_langkah]
	cmp	dword ptr [rbx + S_langkah], MAKS_LANGKAH
	ja	.Lputus
	mov	eax, [rbx + S_tahap]
	cmp	eax, MINTA
	je	.Lminta
	jb	.Lsalam
	cmp	eax, PAMIT
	jb	.Ljawab
	je	.Lpamit
	jmp	.Lsisa

.Lsalam:
	PANGGIL_DLL ERR_clear_error
	mov	A1, [rbx + S_ssl]
	PANGGIL_DLL SSL_accept
	cmp	eax, 1
	jne	.Ltunggu_ssl
	mov	dword ptr [rbx + S_tahap], MINTA

.Lminta:
	PANGGIL_DLL ERR_clear_error
	mov	A1, [rbx + S_ssl]
	mov	rax, [rbx + S_n]
	lea	A2, [rbx + S_isi + rax]
	mov	A3d, POTONG
	PANGGIL_DLL SSL_read
	test	eax, eax
	jg	1f
	mov	A2d, eax
	call	tunggu
	test	eax, eax
	jz	.Lakhir
	mov	A1, [rbx + S_ssl]
	PANGGIL_DLL SSL_has_pending
	test	eax, eax
	jnz	.Lmaju_sisa
	jmp	.Ltetap
1:	mov	eax, eax
	add	rax, [rbx + S_n]
	mov	[rbx + S_n], rax
	lea	rcx, [rbx + S_isi]
	mov	[rsp + 32 + SV_panjang], rax
	mov	[rsp + 32 + SV_teks], rcx
	lea	rcx, [rsp + 32]
	call	https_classify
	cmp	eax, 3
	jne	1f
	call	masuk
1:	test	eax, eax
	jz	.Lminta
	call	pilih

.Ljawab:
	PANGGIL_DLL ERR_clear_error
	mov	rax, [rbx + S_jawab]
	mov	rcx, [rbx + S_kirim]
	mov	r10, [rax + 8]
	add	rcx, [rax]
	sub	r10, [rbx + S_kirim]
	mov	A2, rcx
	mov	A3d, r10d
	mov	A1, [rbx + S_ssl]
	PANGGIL_DLL SSL_write
	test	eax, eax
	jle	.Ltunggu_ssl
	mov	eax, eax
	add	rax, [rbx + S_kirim]
	mov	[rbx + S_kirim], rax
	mov	rcx, [rbx + S_jawab]
	cmp	rax, [rcx + 8]
	jne	.Ljawab
	mov	dword ptr [rbx + S_tahap], PAMIT

.Lpamit:
	PANGGIL_DLL ERR_clear_error
	mov	A1, [rbx + S_ssl]
	PANGGIL_DLL SSL_shutdown
	test	eax, eax
	jns	1f
	mov	A1, [rbx + S_ssl]
	mov	A2d, eax
	PANGGIL_DLL SSL_get_error
	cmp	eax, MAU_TULIS
	jne	1f
	mov	word ptr [r12 + POLL_events], POLL_TULIS
	jmp	.Ltetap
1:
	mov	A1, [r12]
	mov	A2d, TUTUP_KIRIM_
	PANGGIL_DLL shutdown
	xor	eax, eax
	mov	A1, [rbx + S_ssl]
	mov	[rbx + S_ssl], rax
	mov	[rbx + S_kirim], rax
	PANGGIL_DLL SSL_free
	mov	dword ptr [rbx + S_tahap], SISA
	mov	word ptr [r12 + POLL_events], POLL_BACA
	mov	rax, [rip + kini]
	add	rax, 2000
	cmp	rax, [rbx + S_batas]
	cmova	rax, [rbx + S_batas]
	mov	[rbx + S_batas], rax

.Lsisa:
	mov	A1, [r12]
	lea	A2, [rip + buangan]
	mov	A3d, SAMPAH
	xor	A4d, A4d
	PANGGIL_DLL recv
	test	eax, eax
	jz	.Lputus
	js	1f
	mov	eax, eax
	add	rax, [rbx + S_kirim]
	mov	[rbx + S_kirim], rax
	cmp	rax, MAKS_BUANG
	jbe	.Lsisa
.Lputus:
	xor	eax, eax
	jmp	.Lakhir
1:	call	galat
	cmp	eax, E_NANTI
	jne	.Lputus
.Ltetap:
	mov	eax, 1
.Lakhir:
	INGAT
	LEPAS	56
	ret
	LANJUT
.Ltunggu_ssl:
	mov	A2d, eax
	call	tunggu
	jmp	.Lakhir
.Lmaju_sisa:
	inc	dword ptr [rbx + S_langkah]
	cmp	dword ptr [rbx + S_langkah], MAKS_LANGKAH
	jbe	.Lminta
	jmp	.Ltetap
AKHIR maju

FUNGSI_JAGA layani, 0
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	32
	PROLOG_SELESAI
.Llayani:
	SEKARANG
	cmp	byte ptr [rip + berhenti], 0
	je	1f
	mov	A1, [rip + pendengar]
	cmp	A1, -1
	je	2f
	or	qword ptr [rip + pendengar], -1
	add	rax, 1000
	mov	[rip + henti_pada], rax
	call	tutup_soket
2:	cmp	dword ptr [rip + jumlah], 0
	je	.Llayani_selesai
	mov	rax, [rip + kini]
	cmp	rax, [rip + henti_pada]
	jae	.Llayani_selesai

1:	mov	rax, [rip + kini]
	lea	r8, [rax + 250]
	mov	ecx, [rip + jumlah]
	mov	rdx, [rip + urut]
	jmp	2f
1:	mov	r9, [rdx + rcx * 8 - 8]
	cmp	[r9 + S_batas], r8
	cmovb	r8, [r9 + S_batas]
	dec	ecx
2:	test	ecx, ecx
	jnz	1b
	sub	r8, rax
	cmovb	r8, rcx
	xor	r13d, r13d
	cmp	qword ptr [rip + pendengar], -1
	je	1f
	cmp	rax, [rip + dengar_pada]
	setae	r13b
1:	mov	r14, [rip + soket]
	mov	word ptr [r14 + POLL_revents], 0
	mov	r10d, [rip + jumlah]
	add	r10d, r13d
	lea	r11, [r14 + POLL_UKURAN]
	test	r13d, r13d
	cmovnz	r11, r14
	mov	A3d, r8d
	mov	A1, r11
	mov	A2d, r10d
	PANGGIL_DLL WSAPoll
	test	eax, eax
	js	.Lpoll_gagal
	SEKARANG
	mov	ebp, [rip + jumlah]
	jmp	3f
1:	mov	rbx, [rip + urut]
	mov	rbx, [rbx + rbp * 8 - 8]
	imul	r12d, ebp, POLL_UKURAN
	add	r12, r14
	movzx	eax, word ptr [r12 + POLL_revents]
	test	eax, eax
	jz	4f
	test	eax, POLL_RUSAK
	jnz	5f
	call	maju
	test	eax, eax
	jnz	2f
5:	call	tutup
	jmp	2f
4:	mov	rax, [rip + kini]
	cmp	rax, [rbx + S_batas]
	jae	5b
2:	dec	ebp
3:	test	ebp, ebp
	jnz	1b
	test	r13d, r13d
	jz	.Llayani
	cmp	word ptr [r14 + POLL_revents], 0
	je	.Llayani
	call	terima
	jmp	.Llayani

.Lpoll_gagal:
	call	galat
	call	sebab
	SEKARANG
	call	boleh
	jnc	1f
	CATAT	ERROR, r_poll
1:	mov	A1d, 50
	call	t_tidur
	jmp	.Llayani
.Llayani_selesai:
	PANGGIL_DLL OPENSSL_thread_stop
	xor	eax, eax
.Llayani_jaga:
	INGAT
	LEPAS	32
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
	LANJUT
.Llayani_tangkap:
	lea	A2, [rip + tempat]
	call	t_tangkap
	CATAT	ERROR, r_ulang
	PANGGIL	__cxa_end_catch
	mov	A1d, 200
	call	t_tidur
	jmp	.Llayani
.Llayani_akhir:
TABEL_JAGA layani
	JAGA	layani, .Llayani, .Llayani_jaga, .Llayani_tangkap, 1
	LEWAT	layani, .Llayani_jaga, .Llayani_akhir
TABEL_SELESAI layani, _ZTISt9exception
