#include "tiles.inc"

#define VERSI_TERBARU 27
#define KEPALA move_packet_UKURAN
#if item_raw_name != 0 || item_cat != item_property + 1 || item_type != item_property + 2 || item_collision != item_property + 3 || KEPALA != 60
#error item, move_packet
#endif

	.bss
	.p2align 3
.macro GLOBAL_KOSONG nama, ukuran
	.globl	\nama
\nama:	.zero	\ukuran
.endm
	GLOBAL_KOSONG item_table, 24
	GLOBAL_KOSONG items_message, 24
	GLOBAL_KOSONG items_message_hash, 4
	.p2align 3
item_names: .zero 24
	.data
	.p2align 3
	.globl	empty_item
empty_item: .zero item_cloth_type
	.byte	10
	.zero	item_UKURAN - item_cloth_type - 1

LOKAL siapkan_items_message
	RUANG	40
	PROLOG_SELESAI
	LETAK	A1, items_message
	mov	A2d, KEPALA
	call	t_ruang
	mov	A1, rax
	xor	A2d, A2d
	mov	A3d, KEPALA
	PANGGIL	memset
	LEPAS	40
	ret
AKHIR siapkan_items_message
	.section .ctors, "dw"
	.p2align 3
	.quad	siapkan_items_message
	.text

#define HASH file_hash
#define PARSE parse_items
FUNGSI HASH
	PROLOG_SELESAI
	mov	rdx, [rcx + 8]
	mov	rcx, [rcx]
	mov	eax, 0x55555555
	add	A2, A1
	jmp	2f
1:	rol	eax, 5
	movzx	r8d, byte ptr [A1]
	inc	A1
	add	eax, r8d
2:	cmp	A1, A2
	jne	1b
	ret
AKHIR HASH

#define TEKS_ 0x80
#define STOP 0xc0
LOKAL lewat
	PROLOG_SELESAI
1:	movzx	eax, byte ptr [rdx]
	cmp	ebp, eax
	jb	2f
	movzx	ecx, byte ptr [rdx + 1]
	add	rdx, 2
	mov	eax, ecx
	and	eax, 63
	add	r10, rax
	test	cl, cl
	jns	1b
	lea	r9, [r10 + 2]
	cmp	r11, r10
	mov	r10, r9
	jb	2f
	movzx	eax, word ptr [r9 - 2]
	or	r8d, eax
	add	r10, rax
	test	cl, STOP - TEKS_
	jz	1b
2:	ret
AKHIR lewat
	DATA_TETAP
langkah: .byte	0, 8 | STOP
	.byte	0, TEKS_, 0, 23 | STOP
	.byte	0, 8 | TEKS_, 0, TEKS_, 0, TEKS_, 0, TEKS_, 0, 24 | STOP
	.byte	0, TEKS_, 0, TEKS_, 0, 40, 0, 40, 0x0b, TEKS_, 0x0c, 13, 0x0d, 4, 0x0e, 4, 0x0f, 25 | TEKS_
	.byte	0x10, TEKS_, 0x11, 4, 0x12, 4, 0x13, 9, 0x15, 2, 0x16, STOP
	.byte	0x17, 4, 0x18, 1, 0x19, STOP
	.text

FUNGSI PARSE
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	88
	PROLOG_SELESAI
	mov	r15, A1
	mov	rcx, r8
	mov	r8, [rdx + 8]
	mov	rdx, [rdx]
	mov	[rsp + 72], rcx
	lea	r11, [rdx + r8 - 2]
	mov	[rsp + 64], r11
	lea	r10, [rdx + 6]
	mov	[rsp + 56], r10
	lea	A2, [rip + terlalu_pendek]
	cmp	r8, 6
	jb	.Ltolak
	movzx	ebp, word ptr [r10 - 6]
	mov	[rsp + 32], rbp
	mov	r13d, [r10 - 4]
	mov	[rsp + 40], r13
	lea	rax, [r8 - 6]
	xor	edx, edx
	mov	ecx, 163
	div	rcx
	lea	ecx, [r13 - 1]
	cmp	ecx, 65536
	jae	.Ljumlah
	cmp	r13, rax
	ja	.Ljumlah

	mov	A1, [rsp + 72]
	mov	rax, [A1]
	mov	[A1 + VEC_akhir], rax
	mov	A2, r13
	shl	A2, 6
	call	t_ruang
	mov	rbx, rax
	xor	r12d, r12d
	xor	r14d, r14d
	mov	r10, [rsp + 56]
	mov	r11, [rsp + 64]
	xor	r8d, r8d
.Litem:	pxor	xmm0, xmm0
	movups	[rbx], xmm0
	movups	[rbx + 16], xmm0
	movups	[rbx + 32], xmm0
	movups	[rbx + 48], xmm0
	lea	rdx, [rip + langkah]
	call	lewat
	jb	.Lhabis
	mov	[rbx + item_raw_name + SV_panjang], rax
	mov	[rbx + item_raw_name + SV_teks], r9
	mov	ecx, [r9 - 10]
	mov	[rsp + 48], rcx
	mov	[rbx + item_id], cx
	mov	eax, [r9 - 6]
	mov	[rbx + item_property], eax
	call	lewat
	jb	.Lhabis
	mov	eax, [r9 - 20]
	mov	[rbx + item_ingredient], eax
	mov	al, [r9 - 12]
	mov	[rbx + item_collision], al
	movzx	eax, byte ptr [r9 - 11]
	imul	eax, eax, 171
	shr	eax, 10
	mov	[rbx + item_hits], al
	mov	eax, [r9 - 10]
	mov	[rbx + item_hit_reset], eax
	mov	eax, 10
	movzx	ecx, byte ptr [rbx + item_type]
	cmp	ecx, 0x14
	jne	1f
	movzx	ecx, byte ptr [r9 - 6]
	cmp	ecx, eax
	cmovb	eax, ecx
	jmp	2f
1:	cmp	ecx, 0x6b
	jne	2f
	dec	eax
2:	mov	[rbx + item_cloth_type], al
	mov	ax, [r9 - 5]
	mov	[rbx + item_rarity], ax
	lea	rax, [r10 + 2]
	cmp	rax, r11
	ja	.Lhabis
	cmp	dword ptr [r10 - 4], 0x33706d2e
	jne	3f
	and	dword ptr [r10], 0
3:	call	lewat
	jb	.Lhabis
	mov	eax, [r9 - 10]
	mov	[rbx + item_tick], eax
	call	lewat
	jb	.Lutuh
	mov	[rbx + item_info + SV_panjang], rax
	mov	[rbx + item_info + SV_teks], r9
	cmp	ebp, 0x17
	jb	.Lutuh
	lea	rax, [r10 + 2]
	cmp	rax, r11
	ja	.Lhabis
	mov	eax, [r10]
	mov	[rbx + item_splice], eax
	call	lewat
	jb	.Lutuh
	cmp	eax, 6
	cmovbe	r10, r9
	add	r10, 4
	cmp	ebp, 0x1a
	jb	.Lutuh
	inc	r10
	cmp	ebp, 0x1b
	jb	.Lutuh
	cmp	r10, r11
	ja	.Lhabis
	add	r10, 2
	cmp	word ptr [r10 - 2], 0
	jle	.Lutuh
	inc	r10
.Lutuh:	lea	rax, [r10 - 2]
	cmp	rax, r11
	ja	.Lhabis
	test	r8w, r8w
	js	.Lhabis
	cmp	[rsp + 48], r12d
	jne	.Lsalah_id
	add	r14, [rbx + item_raw_name + SV_panjang]
	add	rbx, item_UKURAN
	inc	r12d
	cmp	r12d, r13d
	jne	.Litem
	sub	r11, r10
	add	r11, 2
	mov	[rsp + 40], r11
	lea	rcx, [rip + ada_sisa]
	jne	.Lrusak

	mov	rbx, [rsp + 72]
	lea	A1, [rbx + items_table_names]
	mov	rax, [A1]
	mov	[A1 + VEC_akhir], rax
	lea	A2, [r14 + 16]
	call	t_ruang
	sub	qword ptr [rbx + items_table_names + VEC_akhir], 16
	mov	rbx, [rbx + items_table_items]
	lea	r11, [rip + kunci_nama]
5:	mov	r10, [rbx + item_raw_name + SV_teks]
	mov	r9, [rbx + item_raw_name + SV_panjang]
	mov	[rbx + item_raw_name + SV_teks], rax
	movzx	ecx, word ptr [rbx + item_id]
	and	ecx, 15
	movdqu	xmm1, [r11 + rcx]
	xor	ecx, ecx
6:	movdqu	xmm0, [r10 + rcx]
	pxor	xmm0, xmm1
	movdqu	[rax + rcx], xmm0
	add	rcx, 16
	cmp	rcx, r9
	jb	6b
	add	rax, r9
	add	rbx, item_UKURAN
	dec	r13d
	jnz	5b
	lea	rax, [r15 + STR_lokal]
	mov	[r15], rax
	mov	qword ptr [r15 + STR_panjang], r13
	mov	byte ptr [r15 + STR_lokal], 0
	jmp	9f

.Lsalah_id:
	mov	[rsp + 40], r12
	lea	rcx, [rip + id_lain]
	jmp	.Lrusak
.Lhabis:
	mov	[rsp + 40], r12
	mov	[rsp + 48], r13
	lea	rcx, [rip + data_habis]
	jmp	.Lrusak
.Ljumlah:
	lea	rcx, [rip + jumlah_aneh]
.Lrusak:
	mov	rbx, rcx
	lea	A2, [rip + berkas_rusak]
	cmp	ebp, VERSI_TERBARU
	jbe	7f
	lea	A2, [rip + versi_baru]
7:	mov	A1, r15
	lea	A3, [rsp + 32]
	call	t_susun_baru
	mov	A1, r15
	mov	A2, rbx
	lea	A3, [rsp + 32]
	call	t_susun
	jmp	9f
.Ltolak:
	mov	A1, r15
	mov	A3d, 21
	call	t_buat
9:	mov	rax, r15
	PULANG	88, 6
AKHIR PARSE
	DATA_TETAP
kunci_nama: .ascii "PBG892FXX982ABC*PBG892FXX982ABC*"
terlalu_pendek: .ascii "berkas terlalu pendek"
	.text
RESEP versi_baru
	TEKS	"versi "
	ANGKA_U16 0
	TEKS	" belum didukung (terbaru 27)"
RESEP_SELESAI
RESEP berkas_rusak
	TEKS	"berkas rusak atau terpotong (versi "
	ANGKA_U16 0
	TEKS	")"
RESEP_SELESAI
RESEP jumlah_aneh
	TEKS	": jumlah item "
	ANGKA_U32 1
	TEKS	" tidak masuk akal"
RESEP_SELESAI
RESEP data_habis
	TEKS	": data habis di item "
	ANGKA_U32 1
	TEKS	" dari "
	ANGKA_U32 2
RESEP_SELESAI
RESEP id_lain
	TEKS	": item ke-"
	ANGKA_U32 1
	TEKS	" memakai id "
	ANGKA_U32 2
RESEP_SELESAI
RESEP ada_sisa
	TEKS	": ada "
	ANGKA_I64 1
	TEKS	" byte sisa sesudah item terakhir"
RESEP_SELESAI

#define SEEK _fseeki64
#define TELL _ftelli64
#define ISI 32
#define MEJA 56
#define SEBAB 104
#define TEMPAT 136
FUNGSI decode_items_dat
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	192
	PROLOG_SELESAI
	mov	rbx, A1
	lea	A1, [rsp + ISI]
	xor	A2d, A2d
	mov	A3d, SEBAB - ISI
	PANGGIL	memset
	mov	A1, [rbx]
	lea	A2, [rip + mode_rb]
	PANGGIL	fopen
	lea	A2, [rip + tidak_ada]
	test	rax, rax
	jz	.Lsebab
	mov	r12, rax
	mov	A1, rax
	xor	A2d, A2d
	mov	A3d, 2
	PANGGIL	SEEK
	mov	A1, r12
	PANGGIL	TELL
	mov	r13, rax
	mov	[rsp + TEMPAT + 8], rax
	mov	A1, r12
	xor	A2d, A2d
	xor	A3d, A3d
	PANGGIL	SEEK
	lea	A2, [rip + ukuran_gelap]
	test	r13, r13
	js	.Ltutup
	lea	A2, [rip + terlalu_besar]
	cmp	r13, 32 * 1024 * 1024 - KEPALA
	ja	.Ltutup
	lea	A1, [rsp + ISI]
	lea	A2, [r13 + KEPALA]
	call	t_ruang
	PAKET_BARU rax
	mov	dword ptr [rax + move_packet_type], 0x10
	mov	dword ptr [rax + move_packet_state], 8
	mov	[rax + move_packet_size], r13d
	lea	A1, [rax + KEPALA]
	mov	A2d, 1
	mov	A3, r13
	mov	A4, r12
	PANGGIL	fread
	mov	[rsp + TEMPAT], rax
	lea	A2, [rip + kurang_baca]
	cmp	rax, r13
	jne	.Ltutup
	mov	A1, r12
	PANGGIL	fclose
	lea	A1, [rsp + SEBAB]
	mov	rax, [rsp + ISI]
	add	rax, KEPALA
	mov	[rsp + TEMPAT], rax
	mov	[rsp + TEMPAT + 8], r13
	lea	rdx, [rsp + TEMPAT]
	lea	r8, [rsp + MEJA]
	call	PARSE
	cmp	qword ptr [rsp + SEBAB + STR_panjang], 0
	jne	.Lgagal

	LETAK	A1, items_message
	lea	A2, [rsp + ISI]
	call	ganti
	lea	A1, [rip + item_names]
	lea	A2, [rsp + MEJA + items_table_names]
	call	ganti
	LETAK	A1, item_table
	lea	A2, [rsp + MEJA + items_table_items]
	call	ganti
	lea	rcx, [rsp + TEMPAT]
	call	HASH
	LETAK	rcx, items_message_hash
	mov	[rcx], eax
	LETAK	A1, empty_item
	mov	A2, [rsp + MEJA + items_table_items]
	mov	A3d, item_UKURAN
	PANGGIL	memcpy
	KATA	"items.dat terbaca"
	mov	A1d, 1
	call	catat
	mov	eax, 1
	jmp	9f

.Ltutup:
	mov	r13, A2
	mov	A1, r12
	PANGGIL	fclose
	mov	A2, r13
.Lsebab:
	lea	A1, [rsp + SEBAB]
	lea	A3, [rsp + TEMPAT]
	call	t_susun_baru
.Lgagal:
	mov	[rsp + TEMPAT], rbx
	lea	rax, [rsp + SEBAB]
	mov	[rsp + TEMPAT + 8], rax
	lea	A1, [rsp + TEMPAT + 16]
	lea	A2, [rip + tidak_dipakai]
	lea	A3, [rsp + TEMPAT]
	call	t_susun_baru
	mov	A2, [rsp + TEMPAT + 16]
	mov	A3, [rsp + TEMPAT + 16 + STR_panjang]
	mov	A1d, 3
	call	catat
	lea	A1, [rsp + TEMPAT + 16]
	call	t_hapus
	lea	A1, [rsp + SEBAB]
	call	t_hapus
	mov	A1, [rsp + ISI]
	PANGGIL	OPERATOR_DELETE
	mov	A1, [rsp + MEJA + items_table_items]
	PANGGIL	OPERATOR_DELETE
	mov	A1, [rsp + MEJA + items_table_names]
	PANGGIL	OPERATOR_DELETE
	xor	eax, eax
9:	LEPAS	192
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR decode_items_dat
LOKAL ganti
	PROLOG_SELESAI
	mov	r8, [A1]
	movups	xmm0, [A2]
	mov	rax, [A2 + VEC_ujung]
	movups	[A1], xmm0
	mov	[A1 + VEC_ujung], rax
	mov	A1, r8
	LOMPAT	OPERATOR_DELETE
AKHIR ganti

LOKAL catat
	RUANG	56
	PROLOG_SELESAI
	mov	[rsp + 32 + SV_panjang], A3
	mov	[rsp + 32 + SV_teks], A2
	lea	A2, [rsp + 32]
	PANGGIL	logger_write
	LEPAS	56
	ret
AKHIR catat
	DATA_TETAP
mode_rb: .asciz	"rb"
	.text
RESEP tidak_ada
	TEKS	"berkas tidak ada atau tidak bisa dibuka"
RESEP_SELESAI
RESEP ukuran_gelap
	TEKS	"ukuran berkas tidak bisa dibaca"
RESEP_SELESAI
RESEP terlalu_besar
	TEKS	"berkas terlalu besar ("
	ANGKA_I64 1
	TEKS	" byte)"
RESEP_SELESAI
RESEP kurang_baca
	TEKS	"hanya "
	ANGKA_I64 0
	TEKS	" dari "
	ANGKA_I64 1
	TEKS	" byte yang terbaca"
RESEP_SELESAI
RESEP tidak_dipakai
	TEKS_STR 0
	TEKS	" tidak bisa dipakai. "
	TEKS_STR 1
RESEP_SELESAI
