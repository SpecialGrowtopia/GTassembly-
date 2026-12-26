#include "enet/structs.inc"

	.intel_syntax noprefix

#define A1 rdi
#define A2 rsi
#define A3 rdx
#define A4 rcx
#define A1d edi
#define A2d esi
#define A3d edx
#define A4d ecx
#define A2w si
#define A3w dx
#define A1b dil
#define A2b sil
#define A3b dl

#define BUF_DATA 0
#define BUF_LEN 8

.macro FUNGSI nama
	.text
	.p2align 4
	.type	\nama, @function
	.globl	\nama
\nama:
	.cfi_startproc
	endbr64
.endm

.macro AKHIR nama
	.cfi_endproc
	.size	\nama, . - \nama
.endm

.macro SIMPAN reg
	push	\reg
	.cfi_adjust_cfa_offset	8
	.cfi_rel_offset	\reg, 0
.endm

.macro PULIH reg
	pop	\reg
	.cfi_adjust_cfa_offset	-8
	.cfi_restore	\reg
.endm

.macro RUANG n
	sub	rsp, \n
	.cfi_adjust_cfa_offset	\n
.endm

.macro LEPAS n
	add	rsp, \n
	.cfi_adjust_cfa_offset	-(\n)
.endm

.macro INGAT
	.cfi_remember_state
.endm
.macro LANJUT
	.cfi_restore_state
.endm

.macro PANGGIL f
	call	\f@PLT
.endm
.macro LOMPAT f
	jmp	\f@PLT
.endm

.macro ARG5 v
	mov	r8d, \v
.endm
.macro ARG6 v
	mov	r9d, \v
.endm
.macro ARG5Q v
	mov	r8, \v
.endm
.macro ARG6Q v
	mov	r9, \v
.endm

.macro AMBIL5D r, geser
	mov	\r, r8d
.endm
.macro AMBIL6D r, geser
	mov	\r, r9d
.endm
.macro AMBIL5Q r, geser
	mov	\r, r8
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
	mov	\r, [rip + \f@GOTPCREL]
.endm

.macro SOKET_KE_A1 host
	mov	A1d, [\host + HOST_socket]
.endm

.macro SOKET_DARI_RAX host
	mov	[\host + HOST_socket], eax
	cmp	eax, -1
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

	.section .note.GNU-stack,"",@progbits
	.section .note.gnu.property,"a"
	.p2align 3
	.long	4, 16, 5, 0x554e47, 0xc0000002, 4, 3, 0
