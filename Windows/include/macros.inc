#include "offsets/structs.inc"

	.intel_syntax noprefix

#define A1 rcx
#define A2 rdx
#define A3 r8
#define A4 r9
#define A1d ecx
#define A2d edx
#define A3d r8d
#define A4d r9d
#define A1w cx
#define A2w dx
#define A3w r8w
#define A4w r9w
#define A1b cl
#define A2b dl
#define A3b r8b
#define A4b r9b
#define SZ(depan, belakang) depan##y##belakang
#define HASH_BYTES _ZSt11_Hash_bytesPKvyy

#define OPERATOR_NEW SZ(_Znw,)
#define OPERATOR_DELETE _ZdlPv
#define STRING_APPEND SZ(_ZNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEE9_M_appendEPKc,)

#define STR_teks 0
#define STR_panjang 8
#define STR_lokal 16
#define STR_UKURAN 32
#define SV_panjang 0
#define SV_teks 8
#define VEC_awal 0
#define VEC_akhir 8
#define VEC_ujung 16

.macro FUNGSI nama, global=1
	.text
	.p2align 4
	.def	\nama
	.scl	3 - \global
	.type	32
	.endef
	.if \global
	.globl	\nama
	.endif
	.seh_proc	\nama
\nama:
.endm
.macro LOKAL nama
	FUNGSI \nama, 0
.endm

.macro AKHIR nama
	.seh_endproc
.endm

.macro SAMA_DENGAN baru, lama
	.globl	\baru
	.set	\baru, \lama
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

.macro SIMPAN_SIDI
	SIMPAN	rsi
	SIMPAN	rdi
.endm
.macro PULIH_SIDI
	PULIH	rdi
	PULIH	rsi
.endm

.macro SIMPAN_XMM reg, letak
	movaps	[rsp + \letak], \reg
	.seh_savexmm	\reg, \letak
.endm
.macro PULIH_XMM reg, letak
	movaps	\reg, [rsp + \letak]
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

.macro PANGGIL_DLL f
	call	[rip + __imp_\f]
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
.macro AMBIL6Q r, geser
	mov	\r, [rsp + \geser + 48]
.endm

.macro LETAK r, f
	lea	\r, [rip + \f]
.endm

.macro FUNGSI_JAGA nama, global=1
	FUNGSI \nama, \global
	.seh_handler	__gxx_personality_seh0, @unwind, @except
.endm
.macro TABEL_JAGA nama
	.seh_handlerdata
	.p2align 2
.LLSDA_\nama:
	.byte	0xff, 0x9b
	.uleb128 .LLSDATT_\nama - .LLSDATTD_\nama
.LLSDATTD_\nama:
	.byte	1
	.uleb128 .LLSDACSE_\nama - .LLSDACSB_\nama
.LLSDACSB_\nama:
.endm
.macro JAGA nama, dari, sampai, ke, aksi=0
	.uleb128 \dari - \nama
	.uleb128 \sampai - \dari
	.uleb128 \ke - \nama
	.uleb128 \aksi
.endm
.macro LEWAT nama, dari, sampai
	.uleb128 \dari - \nama
	.uleb128 \sampai - \dari
	.uleb128 0
	.uleb128 0
.endm
.macro TABEL_SELESAI nama, tipe
.LLSDACSE_\nama:
	.byte	1, 0
	.p2align 2
	.ifb \tipe
	.long	0
	.else
	.long	.LTIPE_\nama - .
	.endif
.LLSDATT_\nama:
	.ifnb \tipe
	.section .rdata$tipe_tangkap, "dr"
	.p2align 3
.LTIPE_\nama:
	.quad	\tipe
	.endif
	.text
	.seh_endproc
.endm

.macro RESEP nama
	.section .rdata, "dr"
\nama:
.endm
.macro RESEP_SELESAI
	.byte	0
	.text
.endm
.macro TEKS isi:vararg
	.byte	1, .Lte\@ - .Lta\@
.Lta\@:
	.ascii	\isi
.Lte\@:
.endm
.macro TEKS_DARI k
	.byte	3, \k
.endm
.macro TEKS_BERSIH_DARI k
	.byte	2, \k
.endm
.macro TEKS_SV k
	.byte	5, \k
.endm
.macro TEKS_BERSIH_SV k
	.byte	4, \k
.endm
.macro TEKS_STR k
	.byte	7, \k
.endm
.macro TEKS_BERSIH_STR k
	.byte	6, \k
.endm
.macro ANGKA_I16 k
	.byte	8, \k
.endm
.macro ANGKA_I32 k
	.byte	9, \k
.endm
.macro ANGKA_I64 k
	.byte	10, \k
.endm
.macro ANGKA_U8 k
	.byte	11, \k
.endm
.macro ANGKA_U16 k
	.byte	12, \k
.endm
.macro ANGKA_U32 k
	.byte	13, \k
.endm
.macro HURUF k
	.byte	14, \k
.endm

.macro KALIMAT nama, isi:vararg
\nama:	.quad	81f, 82f - 81f, 0, 0
	RESEP	81
	.ascii	\isi
82:	.byte	0
	.data
.endm
