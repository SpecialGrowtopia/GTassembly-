#include "enet/structs.inc"

	.intel_syntax noprefix

#define A1 rcx
#define A2 rdx
#define A3 r8
#define A4 r9
#define A1d ecx
#define A2d edx
#define A3d r8d
#define A4d r9d
#define A2w dx
#define A3w r8w
#define A4w r9w
#define A1b cl
#define A2b dl
#define A3b r8b

#define BUF_LEN 0
#define BUF_DATA 8

.macro FUNGSI nama
	.text
	.p2align 4
	.def	\nama
	.scl	2
	.type	32
	.endef
	.globl	\nama
	.seh_proc	\nama
\nama:
.endm

.macro AKHIR nama
	.seh_endproc
.endm

.macro SIMPAN reg
	push	\reg
	.seh_pushreg	\reg
.endm

.macro PULIH reg
	pop	\reg
.endm

.macro RUANG n
	sub	rsp, \n
	.seh_stackalloc	\n
.endm

.macro LEPAS n
	add	rsp, \n
.endm

.macro PROLOG_SELESAI
	.seh_endprologue
.endm

.macro INGAT
.endm
.macro LANJUT
.endm

.macro PANGGIL f
	call	\f
.endm
.macro LOMPAT f
	jmp	\f
.endm

.macro ARG5 v
	mov	dword ptr [rsp + 32], \v
.endm
.macro ARG6 v
	mov	dword ptr [rsp + 40], \v
.endm
.macro ARG5Q v
	mov	[rsp + 32], \v
.endm
.macro ARG6Q v
	mov	[rsp + 40], \v
.endm

.macro AMBIL5D r, geser
	mov	\r, [rsp + \geser + 40]
.endm
.macro AMBIL6D r, geser
	mov	\r, [rsp + \geser + 48]
.endm
.macro AMBIL5Q r, geser
	mov	\r, [rsp + \geser + 40]
.endm

.macro SISIP posisi, simpul, s
	mov	\s, [\posisi + 8]
	mov	[\simpul], \posisi
	mov	[\simpul + 8], \s
	mov	[\s], \simpul
	mov	[\posisi + 8], \simpul
.endm
.macro COPOT simpul, s1, s2
	mov	\s1, [\simpul]
	mov	\s2, [\simpul + 8]
	mov	[\s2], \s1
	mov	[\s1 + 8], \s2
.endm
.macro KOSONGKAN daftar
	mov	[\daftar], \daftar
	mov	[\daftar + 8], \daftar
.endm

#define CMD 48

.macro ANTRE_PERINTAH
	lea	A2, [rsp + CMD]
	xor	A3d, A3d
	xor	A4d, A4d
	ARG5	0
	PANGGIL	enet_peer_queue_outgoing_command
.endm

.macro HARUS_AKTIF peer, s, lain
	mov	\s, [\peer + PEER_state]
	sub	\s, TERSAMBUNG
	cmp	\s, 1
	ja	\lain
.endm

.macro TUKAR_PASANGAN a, b, s, topeng
	mov	\topeng, 0x00ff00ff00ff00ff
	.irp r, \a, \b
	mov	\s, \r
	and	\r, \topeng
	shr	\s, 8
	shl	\r, 8
	and	\s, \topeng
	or	\r, \s
	.endr
.endm

.macro LETAK r, f
	lea	\r, [rip + \f]
.endm

.macro SOKET_KE_A1 host
	mov	A1, [\host + HOST_socket]
.endm

.macro SOKET_DARI_RAX host
	mov	[\host + HOST_socket], rax
	cmp	rax, -1
.endm

.macro SIAPKAN_CHANNEL r, n, s
	pxor	xmm0, xmm0
.Lchannel\@:
	movups	[\r], xmm0
	movups	[\r + 16], xmm0
	movups	[\r + 32], xmm0
	lea	\s, [\r + KANAL_incomingReliableCommands]
	KOSONGKAN \s
	add	\s, 16
	KOSONGKAN \s
	add	\r, KANAL_UKURAN
	dec	\n
	jnz	.Lchannel\@
.endm

.macro HITUNG_JENDELA
	mov	eax, r10d
	cmp	r11d, r10d
	cmovb	eax, r11d
	cmova	r10d, r11d
	test	eax, eax
	cmovz	eax, r10d
	mov	r10d, 0x10000
	test	eax, eax
	cmovz	eax, r10d
	jz	.Ltanpa_batas\@
	shr	eax, 16
	shl	eax, 12
	JEPIT	eax, 0x1000, 0x10000, r10d
.Ltanpa_batas\@:
.endm
.macro JEPIT r, bawah, atas, s
	mov	\s, \bawah
	cmp	\r, \s
	cmovb	\r, \s
	mov	\s, \atas
	cmp	\r, \s
	cmova	\r, \s
.endm

.macro SELISIH a, b
	sub	\a, \b
	cmp	\a, 86400000
	jb	.Lmaju\@
	neg	\a
.Lmaju\@:
.endm
