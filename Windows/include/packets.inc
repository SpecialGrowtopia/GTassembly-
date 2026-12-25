#include "macros.inc"
#include "offsets/packets.inc"

#define player_world_terakhir (player_recent_worlds + 5 * STR_UKURAN)
#define TIPE_TEKS 2
#define TIPE_VEC2 3
#define TIPE_VEC3 4
#define TIPE_U32 5
#define TIPE_I32 9
#define TIPE_I64 10

.macro ARG_SV2 panjang, teks, letak
	mov	[rsp + \letak], \panjang
	mov	[rsp + \letak + 8], \teks
	lea	rdx, [rsp + \letak]
.endm

#define PRINT print_line
#define STRING_ASSIGN _ZNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEE9_M_assignERKS4_
#define STR _ZNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEEE

.macro SALIN60 ke, dari
	movups	xmm0, [\dari]
	movups	xmm1, [\dari + 16]
	movups	xmm2, [\dari + 32]
	movups	xmm3, [\dari + 44]
	movups	[\ke], xmm0
	movups	[\ke + 16], xmm1
	movups	[\ke + 32], xmm2
	movups	[\ke + 44], xmm3
.endm

#define STRING_RESIZE SZ(_ZNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEE6resizeE,c)

.macro A_DATA
	.section .rdata, "dr"
	.p2align 3
.endm
.macro A_PESAN nama, isi:vararg
	A_DATA
\nama:	.long	3, 0
	.quad	75f, 76f - 75f, 0, 0, 0
75:	.ascii	\isi
76:	.byte	0
	.text
.endm
.macro A_STRING nama, isi:vararg
	A_DATA
\nama:	.quad	75f, 76f - 75f, 0, 0
75:	.ascii	\isi
76:	.byte	0
	.text
.endm
.macro TEKS_KOSONG
	lea	rax, [A1 + STR_lokal]
	mov	[A1], rax
	mov	qword ptr [A1 + STR_panjang], 0
	mov	byte ptr [A1 + STR_lokal], 0
.endm

.macro GP_ARG r, win, geser
	mov	\r, \win
.endm

.macro GP_KOSONG letak
	xorps	xmm0, xmm0
	movups	[\letak], xmm0
	movups	[\letak + 16], xmm0
	movups	[\letak + 32], xmm0
	movups	[\letak + 44], xmm0
	mov	dword ptr [\letak], 4
.endm
#define tile_list_at 24
#define tile_list_stale 48
#define tile_list_unique 49
#define WORLD_TILES 6000
#define MAX_OBJEK 400
#define SIMPUL_isi 24
#define SIMPUL_hash (SIMPUL_isi + action_entry_UKURAN)

.macro TABEL_DUA nama, tipe
.LLSDACSE_\nama:
	.byte	1, 1, 2, 0
	.p2align 2
	.long	0
	.long	.LTIPE_\nama - .
.LLSDATT_\nama:
	A_DATA
.LTIPE_\nama:
	.quad	\tipe
	.text
	.seh_endproc
.endm
