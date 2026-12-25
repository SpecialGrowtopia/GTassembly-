#include "macros.inc"

#define INFO 1
#define WARN 2
#define ERROR 3

#define LUNAK 0x100000
#define KERAS 0x140000
#define MAKS_PESAN 16384
#define KELUAR 262144
#define MAKS_BARIS 131072
#define KUMPUL_MS 50

#define P_ms 0
#define P_n 8
#define P_level 12
#define P_teks 16

.macro KUNCI
	lea	A1, [rip + kunci]
	PANGGIL_DLL	AcquireSRWLockExclusive
.endm
.macro BUKA
	lea	A1, [rip + kunci]
	PANGGIL_DLL	ReleaseSRWLockExclusive
.endm
.macro BANGUNKAN isyarat
	lea	A1, [rip + \isyarat]
	PANGGIL_DLL	WakeAllConditionVariable
.endm

	.bss
	.p2align 6
kunci:		.skip	64
bangun:		.skip	64
surut:		.skip	64
antre:		.skip	2 * KERAS
keluar:		.skip	KELUAR
isi:		.quad	0
terisi:		.quad	0
masuk:		.quad	0
tertulis:	.quad	0
dibuang:	.quad	0
dilaporkan:	.quad	0
benang:		.quad	0
waktu:		.skip	32
jalan:		.byte	0
macet:		.byte	0
berhenti:	.byte	0
mendesak:	.byte	0
sekali:		.byte	0
jatuh:		.byte	0
salah:		.byte	0

	.data
	.p2align 3
detik:		.quad	-1
tipe:		.quad	_ZTISt9exception
tingkat:	.byte	INFO

RESEP tetap
	.p2align 4, 0
spasi:	.fill	16, 1, 0x1f
hapus:	.fill	16, 1, 0x7f
.irp k, "tankidpass", "password", "pass", "token", "ltoken", "uuidtoken", "refreshtoken", "rid", "mac", "wk", "hash", "hash2", "sid", "vid", "gid", "aat", "steamtoken"
	.ascii	"\k"
	.p2align 4, 0
.endr
rahasia_akhir:
nama:	.ascii	"debug \0\0info  \0\0warn  \0\0error \0\0"
lanjutan:	.asciz	"\n    | "
baris_baru:	.asciz	"\\n     "
terkecil:	.long	0x80, 0x800, 0x10000
digit:		.ascii	"0123456789abcdef"
format:		.asciz	"%Y-%m-%d %H:%M:%S"
n_env:		.asciz	"GT_LOG"
n_sinyal:	.ascii	"SERVER CRASH: sinyal 0x"
n_seh:		.ascii	"SERVER CRASH: exception 0x"
n_akhir:
RESEP r_potong
	TEKS	"... (dipotong, aslinya "
	ANGKA_I64 0
	TEKS	" byte)"
	.byte	0
RESEP r_buang
	ANGKA_I64 0
	TEKS	" pesan log dibuang karena antrean penuh"
	.byte	0
RESEP r_salah
	TEKS	"GT_LOG tidak dikenal, dipakai info. pilihan: debug, info, warn, error"
	.byte	0
RESEP r_lolos
	TEKS	"exception tidak tertangkap: "
	TEKS_DARI 0
	.byte	0
RESEP r_lolos_lain
	TEKS	"exception tidak tertangkap (bukan std::exception)"
	RESEP_SELESAI

LOKAL pilih_tingkat
	RUANG	40
	PROLOG_SELESAI
	lea	A1, [rip + n_env]
	PANGGIL	getenv
	test	rax, rax
	jz	5f
	cmp	byte ptr [rax], 0
	je	5f
	movabs	rdx, 0x202020202020
	mov	[rsp + 32], rdx
	xor	ecx, ecx
1:	mov	dl, [rax + rcx]
	test	dl, dl
	jz	2f
	cmp	dl, ' '
	je	4f
	cmp	ecx, 5
	je	4f
	mov	[rsp + rcx + 32], dl
	inc	ecx
	jmp	1b
2:	mov	rdx, [rsp + 32]
	lea	rax, [rip + nama]
	mov	ecx, ERROR
3:	cmp	[rax + rcx * 8], rdx
	je	6f
	dec	ecx
	jns	3b
4:	mov	byte ptr [rip + salah], 1
	jmp	5f
6:	mov	[rip + tingkat], cl
5:	LEPAS	40
	ret
AKHIR pilih_tingkat
	.section .ctors, "w"
	.p2align 3
	.quad	pilih_tingkat
	.text

LOKAL jernih
	PROLOG_SELESAI
.Lj:	lea	rax, [rsi + 16]
	cmp	rax, r9
	ja	1f
	movdqu	xmm0, [rsi]
	movdqu	[rdi], xmm0
	movdqa	xmm1, [rip + hapus]
	pcmpeqb	xmm1, xmm0
	pcmpgtb	xmm0, [rip + spasi]
	pandn	xmm1, xmm0
	pmovmskb eax, xmm1
	xor	eax, 0xffff
	mov	ecx, 16
	bsf	eax, eax
	cmovz	eax, ecx
	add	rsi, rax
	add	rdi, rax
	cmp	eax, ecx
	je	.Lj
1:	cmp	rsi, r9
	jae	.Lj_usai
	movzx	eax, byte ptr [rsi]
	lea	ecx, [rax - ' ']
	cmp	ecx, 0x7f - ' '
	jb	2f
	cmp	eax, 9
	je	2f
	mov	ecx, 1
	cmp	eax, 10
	je	3f
	cmp	eax, 13
	jne	4f
	lea	rdx, [rsi + 1]
	cmp	rdx, r9
	jae	.Lhex
	cmp	byte ptr [rdx], 10
	jne	.Lhex
	mov	rsi, rdx
	jmp	3f
2:	mov	[rdi], al
	inc	rdi
	inc	rsi
	jmp	.Lj
3:	inc	rsi
	mov	rax, [r8]
	mov	[rdi], rax
	add	rdi, r11
	jmp	.Lj

4:	cmp	eax, 0xc0
	jb	.Lhex
	cmp	eax, 0xf8
	jae	.Lhex
	mov	edx, eax
	xor	edx, 0xff
	bsr	edx, edx
	mov	ecx, 7
	sub	ecx, edx
	mov	r10, r9
	sub	r10, rsi
	cmp	rcx, r10
	ja	.Lrusak
	mov	edx, 0x7f
	shr	edx, cl
	and	edx, eax
	mov	r10d, 1
5:	movzx	eax, byte ptr [rsi + r10]
	xor	eax, 0x80
	cmp	eax, 0x40
	jae	.Lrusak
	shl	edx, 6
	or	edx, eax
	inc	r10d
	cmp	r10d, ecx
	jb	5b
	lea	rax, [rip + terkecil]
	cmp	edx, [rax + rcx * 4 - 8]
	jb	.Lrusak
	cmp	edx, 0x10ffff
	ja	.Lrusak
	lea	eax, [rdx - 0xd800]
	cmp	eax, 0x800
	jb	.Lrusak
	cmp	edx, 0x9f
	jbe	.Lhex
	lea	eax, [rdx - 0x200e]
	cmp	eax, 2
	jb	.Lhex
	lea	eax, [rdx - 0x2028]
	cmp	eax, 7
	jb	.Lhex
	lea	eax, [rdx - 0x2066]
	cmp	eax, 4
	jb	.Lhex
6:	mov	al, [rsi]
	mov	[rdi], al
	inc	rsi
	inc	rdi
	dec	ecx
	jnz	6b
	jmp	.Lj
.Lrusak:
	mov	ecx, 1
.Lhex:	movzx	eax, byte ptr [rsi]
	inc	rsi
	mov	word ptr [rdi], 0x785c
	mov	edx, eax
	shr	edx, 4
	and	eax, 15
	lea	r10, [rip + digit]
	mov	dl, [r10 + rdx]
	mov	al, [r10 + rax]
	mov	[rdi + 2], dl
	mov	[rdi + 3], al
	add	rdi, 4
	dec	ecx
	jnz	.Lhex
	jmp	.Lj
.Lj_usai:
	ret
AKHIR jernih

LOKAL mentah
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
1:	test	r12, r12
	jz	2f
	mov	A2, rbx
	mov	A3, r12
	mov	A1d, 1
	PANGGIL_DLL	_write
	cdqe
	test	rax, rax
	jle	2f
3:	add	rbx, rax
	sub	r12, rax
	jmp	1b
2:	LEPAS	40
	PULIH	r12
	PULIH	rbx
	ret
AKHIR mentah

LOKAL tuang
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN_SIDI
	RUANG	104
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	lea	r13, [rip + keluar]
1:	cmp	rbx, r12
	jae	6f
	lea	rax, [rip + keluar + KELUAR - MAKS_BARIS]
	cmp	r13, rax
	jb	2f
	lea	A1, [rip + keluar]
	mov	A2, r13
	sub	A2, A1
	mov	r13, A1
	call	mentah
2:	mov	rax, [rbx + P_ms]
	xor	edx, edx
	mov	ecx, 1000
	div	rcx
	mov	r14d, edx
	cmp	rax, [rip + detik]
	je	3f
	mov	[rip + detik], rax
	lea	rcx, [rsp + 32]
	lea	rdx, [rip + detik]
	call	_localtime64_s
	lea	A1, [rip + waktu]
	mov	A2d, 32
	lea	A3, [rip + format]
	lea	A4, [rsp + 32]
	PANGGIL	strftime
3:	movups	xmm0, [rip + waktu]
	mov	eax, [rip + waktu + 15]
	movups	[r13], xmm0
	mov	[r13 + 15], eax
	imul	eax, r14d, 41
	shr	eax, 12
	imul	ecx, eax, 100
	sub	r14d, ecx
	imul	ecx, r14d, 103
	shr	ecx, 10
	lea	edx, [rcx + rcx * 4]
	add	edx, edx
	sub	r14d, edx
	shl	eax, 8
	shl	ecx, 16
	shl	r14d, 24
	add	eax, ecx
	lea	eax, [rax + r14 + 0x3030302e]
	mov	[r13 + 19], eax
	mov	byte ptr [r13 + 23], ' '
	mov	eax, [rbx + P_level]
	lea	rcx, [rip + nama]
	mov	rax, [rcx + rax * 8]
	mov	[r13 + 24], rax
	lea	rsi, [rbx + P_teks]
	mov	r9d, [rbx + P_n]
	add	r9, rsi
	mov	rbx, r9
4:	cmp	r9, rsi
	je	5f
	mov	al, [r9 - 1]
	cmp	al, 10
	sete	cl
	cmp	al, 13
	sete	al
	or	al, cl
	jz	5f
	dec	r9
	jmp	4b
5:	lea	rdi, [r13 + 30]
	lea	r8, [rip + lanjutan]
	mov	r11d, 7
	call	jernih
	mov	byte ptr [rdi], 10
	lea	r13, [rdi + 1]
	jmp	1b
6:	lea	A1, [rip + keluar]
	mov	A2, r13
	sub	A2, A1
	call	mentah
	LEPAS	104
	PULIH_SIDI
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR tuang

LOKAL tunggu
	PROLOG_SELESAI
	mov	r8d, edx
	lea	rdx, [rip + kunci]
	xor	r9d, r9d
	jmp	[rip + __imp_SleepConditionVariableSRW]
AKHIR tunggu

LOKAL nanti
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	call	now_ms
	sub	rbx, rax
	mov	eax, 0
	jle	1f
	lea	A1, [rip + surut]
	mov	A2d, ebx
	call	tunggu
	mov	eax, 1
1:	LEPAS	32
	PULIH	rbx
	ret
AKHIR nanti

LOKAL penulis
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	48
	PROLOG_SELESAI
	KUNCI
1:	cmp	byte ptr [rip + berhenti], 0
	jne	3f
	cmp	qword ptr [rip + terisi], 0
	jne	2f
	lea	A1, [rip + bangun]
	mov	A2d, -1
	call	tunggu
	jmp	1b
2:	cmp	byte ptr [rip + mendesak], 0
	jne	3f
	lea	A1, [rip + bangun]
	mov	A2d, KUMPUL_MS
	call	tunggu
3:	lea	rbx, [rip + antre]
	add	rbx, [rip + isi]
	mov	r12, [rip + terisi]
	add	r12, rbx
	mov	r13, [rip + masuk]
	xor	qword ptr [rip + isi], KERAS
	and	qword ptr [rip + terisi], 0
	mov	byte ptr [rip + mendesak], 0
	BUKA
	mov	A1, rbx
	mov	A2, r12
	call	tuang
	mov	rax, [rip + dibuang]
	sub	rax, [rip + dilaporkan]
	jz	4f
	add	[rip + dilaporkan], rax
	mov	[rsp + 32], rax
	mov	A1d, WARN
	lea	A2, [rip + r_buang]
	lea	A3, [rsp + 32]
	call	t_ucap
4:	KUNCI
	mov	[rip + tertulis], r13
	BANGUNKAN surut
	cmp	byte ptr [rip + berhenti], 0
	je	1b
	cmp	qword ptr [rip + terisi], 0
	jne	3b
	mov	byte ptr [rip + jalan], 0
	BUKA
	xor	eax, eax
	LEPAS	48
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR penulis

FUNGSI logger_write
	cmp	A1b, [rip + tingkat]
	jb	.Lw_pulang
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	80
	PROLOG_SELESAI
	movzx	r14d, A1b
	mov	r12, [rdx + SV_teks]
	mov	r13, [rdx + SV_panjang]
	xor	r15d, r15d
	cmp	r13, MAKS_PESAN
	jbe	1f
	mov	[rsp + 64], r13
	mov	r13d, MAKS_PESAN
	lea	A1, [rsp + 32]
	lea	A2, [rip + r_potong]
	lea	A3, [rsp + 64]
	call	t_susun_baru
	mov	r15, [rsp + 32 + STR_panjang]
1:	PANGGIL	_ZNSt6chrono3_V212system_clock3nowEv
	movabs	rdx, 0x431bde82d7b634db
	mul	rdx
	shr	rdx, 18
	mov	rbx, rdx
	KUNCI
	cmp	byte ptr [rip + macet], 0
	jne	.Lw_diam
	mov	rax, [rip + terisi]
	lea	rdx, [rax + r13 + P_teks]
	add	rdx, r15
	mov	ecx, LUNAK
	mov	r8d, KERAS
	cmp	r14d, WARN
	cmovae	ecx, r8d
	cmp	rdx, rcx
	ja	.Lw_buang
	mov	[rip + terisi], rdx
	lea	rcx, [rip + antre]
	add	rcx, [rip + isi]
	add	rax, rcx
	mov	[rax + P_ms], rbx
	lea	edx, [r13 + r15]
	mov	[rax + P_n], edx
	mov	[rax + P_level], r14d
	lea	rbx, [rax + P_teks]
	mov	A1, rbx
	mov	A2, r12
	mov	A3, r13
	PANGGIL	memcpy
	test	r15d, r15d
	jz	2f
	lea	A1, [rbx + r13]
	mov	A2, [rsp + 32]
	mov	A3, r15
	PANGGIL	memcpy
2:	inc	qword ptr [rip + masuk]
	mov	rax, [rip + terisi]
	cmp	byte ptr [rip + jalan], 0
	je	.Lw_langsung
	lea	rdx, [r13 + r15 + P_teks]
	cmp	rax, rdx
	sete	bl
	cmp	byte ptr [rip + mendesak], 0
	jne	3f
	cmp	r14d, ERROR
	je	4f
	cmp	rax, LUNAK / 2
	jbe	3f
4:	mov	bl, 1
	mov	[rip + mendesak], bl
3:	BUKA
	test	bl, bl
	jz	5f
	BANGUNKAN bangun
5:	test	r15d, r15d
	jz	6f
	lea	A1, [rsp + 32]
	call	t_hapus
6:	INGAT
	LEPAS	80
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbx
.Lw_pulang:
	ret
	LANJUT
.Lw_langsung:
	lea	A1, [rbx - P_teks]
	lea	A2, [A1 + rax]
	call	tuang
	and	qword ptr [rip + terisi], 0
	inc	qword ptr [rip + tertulis]
	jmp	.Lw_diam
.Lw_buang:
	inc	qword ptr [rip + dibuang]
.Lw_diam:
	xor	ebx, ebx
	jmp	3b
AKHIR logger_write

FUNGSI logger_start
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	KUNCI
	cmp	word ptr [rip + jalan], 0
	jne	2f
	mov	byte ptr [rip + berhenti], 0
	lea	A1, [rip + benang]
	xor	A2d, A2d
	lea	A3, [rip + penulis]
	xor	A4d, A4d
	PANGGIL	pthread_create
	test	eax, eax
	jnz	1f
	mov	byte ptr [rip + jalan], 1
	mov	A1, [rip + benang]
	PANGGIL	pthread_detach
1:	BUKA
	mov	bl, 1
	xchg	bl, [rip + sekali]
	test	bl, bl
	jnz	3f
	call	jaga_mati
	lea	A1, [rip + tutup]
	PANGGIL	atexit
3:	cmp	byte ptr [rip + salah], 0
	je	4f
	mov	A1d, WARN
	lea	A2, [rip + r_salah]
	call	t_ucap
	jmp	4f
2:	BUKA
4:	LEPAS	32
	PULIH	rbx
	ret
AKHIR logger_start

LOKAL tutup
	PROLOG_SELESAI
	mov	A1d, 500
	jmp	logger_stop
AKHIR tutup

FUNGSI logger_stop
	SIMPAN	rbx
	SIMPAN	r12
	RUANG	40
	PROLOG_SELESAI
	movsxd	rbx, A1d
	call	now_ms
	add	rbx, rax
	KUNCI
	xor	r12d, r12d
	cmp	byte ptr [rip + macet], 0
	jne	3f
	cmp	byte ptr [rip + jalan], 0
	je	2f
	mov	byte ptr [rip + berhenti], 1
	BANGUNKAN bangun
1:	cmp	byte ptr [rip + jalan], 0
	je	2f
	mov	A1, rbx
	call	nanti
	test	eax, eax
	jnz	1b
	mov	byte ptr [rip + macet], 1
	jmp	3f
2:	mov	r12d, 1
3:	BUKA
	mov	eax, r12d
	LEPAS	40
	PULIH	r12
	PULIH	rbx
	ret
AKHIR logger_stop

FUNGSI logger_enabled
	PROLOG_SELESAI
	cmp	A1b, [rip + tingkat]
	setae	al
	ret
AKHIR logger_enabled

FUNGSI logger_dropped
	PROLOG_SELESAI
	mov	rax, [rip + dibuang]
	ret
AKHIR logger_dropped

LOKAL wadah
	SIMPAN	r12
	RUANG	32
	PROLOG_SELESAI
	mov	r12, A2
	lea	A1, [A2 + 1]
	PANGGIL	OPERATOR_NEW
	mov	[rbx], rax
	mov	[rbx + STR_lokal], r12
	mov	rdi, rax
	LEPAS	32
	PULIH	r12
	ret
AKHIR wadah

LOKAL rahasia
	RUANG	24
	PROLOG_SELESAI
	xor	eax, eax
	mov	rcx, r15
	sub	rcx, r12
	cmp	rcx, 16
	ja	4f
	pxor	xmm0, xmm0
	movups	[rsp], xmm0
	jmp	2f
1:	movzx	edx, byte ptr [r12 + rcx]
	test	edx, edx
	jz	4f
	lea	r8d, [rdx - 'A']
	lea	r9d, [rdx + 32]
	cmp	r8d, 26
	cmovb	edx, r9d
	mov	[rsp + rcx], dl
2:	dec	rcx
	jns	1b
	movups	xmm0, [rsp]
	lea	rcx, [rip + hapus + 16]
	lea	r8, [rip + rahasia_akhir]
3:	movdqa	xmm1, [rcx]
	pcmpeqb	xmm1, xmm0
	pmovmskb edx, xmm1
	add	rcx, 16
	cmp	edx, 0xffff
	sete	al
	je	4f
	cmp	rcx, r8
	jne	3b
4:	LEPAS	24
	ret
AKHIR rahasia

#define redact logger_redact
FUNGSI redact
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	SIMPAN_SIDI
	RUANG	56
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, [rdx + SV_teks]
	mov	r13, [rdx + SV_panjang]
	mov	r14, r8
	add	r13, r12
	jmp	2f
1:	mov	al, [r13 - 1]
	cmp	al, 10
	je	3f
	test	al, al
	jnz	4f
3:	dec	r13
2:	cmp	r13, r12
	jne	1b
4:	mov	rax, r13
	sub	rax, r12
	cmp	rax, r14
	cmova	rax, r14
	lea	A2, [rax + rax * 4 + 64]
	call	wadah
	mov	rbp, rdi

.Lpotong:
	cmp	r12, r13
	je	.Lhabis
	mov	rax, rdi
	sub	rax, rbp
	cmp	rax, r14
	jae	.Lhabis
	mov	rcx, r13
	sub	rcx, r12
	cmp	rcx, r14
	cmova	rcx, r14
	add	rcx, r12
	mov	[rsp + 32], rcx
	mov	r15, r12
1:	cmp	r15, rcx
	je	2f
	mov	al, [r15]
	cmp	al, '|'
	je	2f
	cmp	al, 10
	je	2f
	cmp	al, '='
	je	2f
	cmp	al, '&'
	je	2f
	inc	r15
	jmp	1b
2:	lea	r8, [rip + baris_baru]
	mov	r11d, 2
	mov	rsi, r12
	mov	r9, r15
	call	jernih
	mov	dword ptr [rsp + 40], 0
	cmp	r15, r13
	je	7f
	mov	al, [r15]
	cmp	al, '|'
	je	3f
	cmp	al, '='
	jne	4f
3:	call	rahasia
	mov	[rsp + 40], eax
4:	cmp	r15, [rsp + 32]
	je	5f
	lea	r8, [rip + baris_baru]
	mov	rsi, r15
	inc	r15
	mov	r9, r15
	call	jernih
5:	cmp	dword ptr [rsp + 40], 0
	je	7f
	cmp	r15, r13
	je	7f
	mov	rsi, r15
6:	mov	al, [r15]
	cmp	al, '|'
	je	8f
	cmp	al, 10
	je	8f
	cmp	al, '&'
	je	8f
	inc	r15
	cmp	r15, r13
	jne	6b
8:	cmp	rsi, r15
	je	7f
	mov	dword ptr [rdi], 0x2a2a2a
	add	rdi, 3
7:	mov	r12, r15
	jmp	.Lpotong

.Lhabis:
	mov	rax, rdi
	sub	rax, rbp
	cmp	rax, r14
	jbe	2f
	lea	rdi, [rbp + r14]
1:	cmp	rdi, rbp
	je	3f
	mov	al, [rdi]
	and	al, 0xc0
	cmp	al, 0x80
	jne	3f
	dec	rdi
	jmp	1b
2:	cmp	r12, r13
	je	4f
3:	mov	dword ptr [rdi], 0x2e2e2e
	add	rdi, 3
4:	mov	byte ptr [rdi], 0
	sub	rdi, rbp
	mov	[rbx + STR_panjang], rdi
	mov	rax, rbx
	LEPAS	56
	PULIH_SIDI
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR redact

LOKAL kabar_mati
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	72
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12d, A2d
	mov	r13, A3
	mov	al, 1
	xchg	al, [rip + jatuh]
	test	al, al
	jnz	2f
	mov	r14d, 40
1:	mov	rax, [rip + tertulis]
	cmp	rax, [rip + masuk]
	jae	2f
	cmp	byte ptr [rip + jalan], 0
	je	2f
	mov	A1d, 10
	call	t_tidur
	dec	r14d
	jnz	1b
2:	mov	A1, rbx
	mov	A2, r12
	call	mentah
	lea	r8, [rip + digit]
	mov	ecx, 8
	lea	r9d, [rcx + 1]
	mov	byte ptr [rsp + rcx + 32], 10
3:	mov	eax, r13d
	and	eax, 15
	shr	r13, 4
	mov	al, [r8 + rax]
	mov	[rsp + rcx + 31], al
	dec	ecx
	jnz	3b
	mov	A2d, r9d
	lea	A1, [rsp + 32]
	call	mentah
	LEPAS	72
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR kabar_mati

LOKAL sinyal
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	ebx, A1d
	mov	A3d, ebx
	lea	A1, [rip + n_sinyal]
	mov	A2d, n_seh - n_sinyal
	call	kabar_mati
	mov	A1d, ebx
	LEPAS	32
	PULIH	rbx
	ret
AKHIR sinyal

LOKAL seh
	RUANG	40
	PROLOG_SELESAI
	mov	rax, [rcx]
	mov	r8d, [rax]
	lea	rcx, [rip + n_seh]
	mov	edx, n_akhir - n_seh
	call	kabar_mati
	xor	eax, eax
	LEPAS	40
	ret
AKHIR seh

LOKAL tamat
	RUANG	72
	PROLOG_SELESAI
	lea	A1, [rsp + 56]
	PANGGIL	_ZSt17current_exceptionv
	cmp	qword ptr [rsp + 56], 0
	je	3f
	PANGGIL	__cxa_current_exception_type
	mov	A2, rax
	mov	A1, [rip + tipe]
	lea	A3, [rsp + 56]
	mov	A4d, 1
	mov	rax, [A1]
	call	[rax + 32]
	lea	A2, [rip + r_lolos_lain]
	test	al, al
	jz	2f
	mov	A1, [rsp + 56]
	mov	rax, [A1]
	call	[rax + 16]
	mov	[rsp + 48], rax
	mov	A1, rax
	PANGGIL	strlen
	mov	[rsp + 40], rax
	lea	A2, [rip + r_lolos]
2:	mov	A1d, ERROR
	lea	A3, [rsp + 40]
	call	t_ucap
3:	PANGGIL	abort
AKHIR tamat

LOKAL jaga_mati
	RUANG	40
	PROLOG_SELESAI
	lea	rcx, [rip + tamat]
	call	_ZSt13set_terminatePFvvE
	lea	rcx, [rip + seh]
	PANGGIL_DLL	SetUnhandledExceptionFilter
	mov	ecx, 22
	lea	rdx, [rip + sinyal]
	call	signal
	LEPAS	40
	ret
AKHIR jaga_mati
