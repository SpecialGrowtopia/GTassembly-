#include "macros.inc"

	.bss
	.p2align 3
alasan:	.quad	0
paksa:	.long	0
buru:	.byte	0

RESEP kosong
	.byte	0
	.text

FUNGSI stop_signal_requested
	PROLOG_SELESAI
	cmp	qword ptr [rip + alasan], 0
	setne	al
	ret
AKHIR stop_signal_requested

FUNGSI stop_signal_hurry
	PROLOG_SELESAI
	movzx	eax, byte ptr [rip + buru]
	ret
AKHIR stop_signal_hurry

FUNGSI stop_signal_reason
	PROLOG_SELESAI
	mov	rax, [rip + alasan]
	lea	rdx, [rip + kosong]
	test	rax, rax
	cmovz	rax, rdx
	ret
AKHIR stop_signal_reason

#define WARN 2
#define ACARA_TUTUP 2
#define ACARA_MATI 6
#define WM_QUERYENDSESSION 0x11
#define WM_ENDSESSION 0x16

	.data
	.p2align 3
acara:	.quad	n_c, n_break, n_tutup, 0, 0, n_logoff, n_mati
kelas:	.quad	0, pesan, 0, __ImageBase, 0, 0, 0, 0, n_kelas

RESEP n_c
	.asciz	"Ctrl+C"
n_break:	.asciz	"Ctrl+Break"
n_tutup:	.asciz	"jendela ditutup"
n_logoff:	.asciz	"logoff"
n_mati:		.asciz	"shutdown"
	.p2align 1
n_kelas:	.string16 "GTassemblySession"
n_simpan:	.string16 "Menyimpan data world dan pemain"
n_kosong:	.word	0
RESEP r_konsol
	TEKS	"SetConsoleCtrlHandler gagal: "
	ANGKA_U32 0
	TEKS	"; server tidak bisa dimatikan dengan rapi lewat Ctrl+C"
	.byte	0
RESEP r_jendela
	TEKS	"jendela pemantau logoff gagal dibuat: "
	ANGKA_U32 0
	TEKS	"; data tetap tersimpan lewat autosave"
	RESEP_SELESAI

LOKAL gagal
	SIMPAN	rbx
	RUANG	48
	PROLOG_SELESAI
	mov	rbx, rcx
	PANGGIL_DLL	GetLastError
	mov	[rsp + 40], rax
	mov	ecx, WARN
	mov	rdx, rbx
	lea	r8, [rsp + 40]
	call	t_ucap
	LEPAS	48
	PULIH	rbx
	ret
AKHIR gagal

LOKAL konsol
	PROLOG_SELESAI
	xor	eax, eax
	mov	ecx, ecx
	cmp	ecx, ACARA_MATI
	ja	1f
	lea	rdx, [rip + acara]
	mov	r8, [rdx + rcx * 8]
	test	r8, r8
	jz	1f
	cmp	ecx, ACARA_TUTUP
	jae	tunggu
	lock cmpxchg	[rip + alasan], r8
	mov	eax, 1
1:	ret
AKHIR konsol

LOKAL tunggu
	RUANG	40
	PROLOG_SELESAI
	mov	byte ptr [rip + buru], 1
	xor	eax, eax
	lock cmpxchg	[rip + alasan], r8
1:	mov	ecx, -1
	PANGGIL_DLL	Sleep
	jmp	1b
AKHIR tunggu

LOKAL pesan
	RUANG	40
	PROLOG_SELESAI
	cmp	edx, WM_ENDSESSION
	je	1f
	cmp	edx, WM_QUERYENDSESSION
	je	2f
	LEPAS	40
	jmp	[rip + __imp_DefWindowProcW]
1:	lea	rax, [rip + n_logoff]
	lea	rdx, [rip + n_mati]
	test	r9d, r9d
	cmovns	rax, rdx
	test	r8, r8
	jz	4f
	mov	r8, rax
	call	tunggu
4:	PANGGIL_DLL	ShutdownBlockReasonDestroy
	xor	eax, eax
	jmp	3f
2:	lea	rdx, [rip + n_simpan]
	PANGGIL_DLL	ShutdownBlockReasonCreate
	mov	eax, 1
3:	LEPAS	40
	ret
AKHIR pesan

LOKAL jaga_sesi
	RUANG	104
	PROLOG_SELESAI
	lea	rcx, [rip + kelas]
	PANGGIL_DLL	RegisterClassW
	test	eax, eax
	jz	2f
	pxor	xmm0, xmm0
	movups	[rsp + 32], xmm0
	movups	[rsp + 48], xmm0
	movups	[rsp + 64], xmm0
	lea	rax, [rip + __ImageBase]
	mov	[rsp + 80], rax
	and	qword ptr [rsp + 88], 0
	xor	ecx, ecx
	lea	rdx, [rip + n_kelas]
	lea	r8, [rip + n_kosong]
	xor	r9d, r9d
	PANGGIL_DLL	CreateWindowExW
	test	rax, rax
	jz	2f
	jmp	1f
3:	lea	rcx, [rsp + 48]
	PANGGIL_DLL	DispatchMessageW
1:	lea	rcx, [rsp + 48]
	xor	edx, edx
	xor	r8d, r8d
	xor	r9d, r9d
	PANGGIL_DLL	GetMessageW
	test	eax, eax
	jg	3b
	jmp	4f
2:	lea	rcx, [rip + r_jendela]
	call	gagal
4:	xor	eax, eax
	LEPAS	104
	ret
AKHIR jaga_sesi

FUNGSI stop_signal_install
	RUANG	56
	PROLOG_SELESAI
	lea	rcx, [rip + konsol]
	mov	edx, 1
	PANGGIL_DLL	SetConsoleCtrlHandler
	test	eax, eax
	jnz	1f
	lea	rcx, [rip + r_konsol]
	call	gagal
1:	xor	ecx, ecx
	xor	edx, edx
	lea	r8, [rip + jaga_sesi]
	xor	r9d, r9d
	mov	[rsp + 32], r9
	mov	[rsp + 40], r9
	PANGGIL_DLL	CreateThread
	mov	rcx, rax
	PANGGIL_DLL	CloseHandle
	LEPAS	56
	ret
AKHIR stop_signal_install
