#include "actions.inc"

FUNGSI d_sama
	PROLOG_SELESAI
	movzx	ecx, byte ptr [r11]
	cmp	rdx, rcx
	jne	2f
1:	test	ecx, ecx
	jz	2f
	movzx	r10d, byte ptr [r11 + rcx]
	cmp	r10b, [rax + rcx - 1]
	lea	ecx, [rcx - 1]
	je	1b
2:	ret
AKHIR d_sama

FUNGSI d_sama_nocase
	PROLOG_SELESAI
	movzx	ecx, byte ptr [r11]
	cmp	rdx, rcx
	jne	2f
1:	test	ecx, ecx
	jz	2f
	movzx	r10d, byte ptr [rax + rcx - 1]
	lea	r8d, [r10 - 'A']
	cmp	r8d, 26
	sbb	r8d, r8d
	and	r8d, 32
	add	r10d, r8d
	cmp	r10b, [r11 + rcx]
	lea	ecx, [rcx - 1]
	je	1b
2:	ret
AKHIR d_sama_nocase

FUNGSI d_pilih_nocase
	PROLOG_SELESAI
	lea	r9, [rip + d_sama_nocase]
	jmp	.Lpilih
AKHIR d_pilih_nocase
FUNGSI d_pilih
	PROLOG_SELESAI
	lea	r9, [rip + d_sama]
.Lpilih:
	call	r9
	movzx	ecx, byte ptr [r11]
	lea	r11, [r11 + rcx + 1]
	je	1f
	test	ecx, ecx
	jz	1f
	add	r11, 4
	jmp	.Lpilih
1:	movsxd	rcx, dword ptr [r11]
	add	r11, rcx
	jmp	r11
AKHIR d_pilih

FUNGSI d_sama_teks
	PROLOG_SELESAI
	mov	rcx, [r11 + STR_panjang]
	mov	r11, [r11]
	cmp	rdx, rcx
	jne	2f
1:	test	rcx, rcx
	jz	2f
	movzx	r10d, byte ptr [r11 + rcx - 1]
	cmp	r10b, [rax + rcx - 1]
	lea	rcx, [rcx - 1]
	je	1b
2:	ret
AKHIR d_sama_teks

FUNGSI d_besar
	PROLOG_SELESAI
1:	dec	rdx
	js	2f
	movzx	ecx, byte ptr [rax + rdx]
	sub	ecx, 'a'
	cmp	ecx, 26
	jae	1b
	and	byte ptr [rax + rdx], 0xdf
	jmp	1b
2:	ret
AKHIR d_besar

FUNGSI d_bagian
	PROLOG_SELESAI
	mov	rax, r8
1:	mov	rdx, r8
	cmp	r8, r9
	je	2f
	inc	r8
	cmp	byte ptr [rdx], '|'
	jne	1b
2:	sub	rdx, rax
	ret
AKHIR d_bagian

FUNGSI d_isian
	PROLOG_SELESAI
	mov	r11, A2
	mov	r8, [A1]
	mov	r9, [A1 + STR_panjang]
	add	r9, r8
1:	call	d_bagian
	cmp	r8, r9
	je	2f
	call	d_sama
	jne	1b
	jmp	d_bagian
2:	xor	eax, eax
	xor	edx, edx
	ret
AKHIR d_isian

FUNGSI d_isian_r12
	PROLOG_SELESAI
	mov	A1, r12
	jmp	d_isian
AKHIR d_isian_r12
FUNGSI d_isian_r13
	PROLOG_SELESAI
	mov	A1, r13
	jmp	d_isian
AKHIR d_isian_r13
FUNGSI d_tanda_r13
	PROLOG_SELESAI
	call	d_isian_r13
	jmp	d_tanda
AKHIR d_tanda_r13

FUNGSI d_bidang
	PROLOG_SELESAI
	mov	r11d, A2d
	mov	r8, [A1]
	mov	r9, [A1 + STR_panjang]
	add	r9, r8
1:	call	d_bagian
	dec	r11d
	jns	1b
	ret
AKHIR d_bidang

FUNGSI d_argumen
	PROLOG_SELESAI
	AMBIL_SV2
	jmp	d_kata
AKHIR d_argumen
FUNGSI d_kata
	PROLOG_SELESAI
	call	d_rapi_chat
	mov	rcx, rax
1:	mov	r8, rax
	sub	r8, rcx
	test	rdx, rdx
	jz	d_rapi_chat
	cmp	byte ptr [rax], ' '
	je	d_rapi_chat
	inc	rax
	dec	rdx
	jmp	1b
AKHIR d_kata
FUNGSI d_rapi_chat
	PROLOG_SELESAI
1:	test	rdx, rdx
	jz	3f
	cmp	byte ptr [rax], ' '
	ja	2f
	inc	rax
	dec	rdx
	jmp	1b
2:	cmp	byte ptr [rax + rdx - 1], ' '
	ja	3f
	dec	rdx
	jmp	2b
3:	ret
AKHIR d_rapi_chat

FUNGSI d_rapi
	PROLOG_SELESAI
	movabs	r11, 0x100003e00
1:	test	rdx, rdx
	jz	3f
	movzx	ecx, byte ptr [rax]
	cmp	ecx, ' '
	ja	2f
	bt	r11, rcx
	jnc	2f
	inc	rax
	dec	rdx
	jmp	1b
2:	movzx	ecx, byte ptr [rax + rdx - 1]
	cmp	ecx, ' '
	ja	3f
	bt	r11, rcx
	jnc	3f
	dec	rdx
	jmp	2b
3:	ret
AKHIR d_rapi

FUNGSI d_angka
	PROLOG_SELESAI
	call	d_rapi
	test	rdx, rdx
	jz	.Lbukan
	lea	r11, [rax + rdx]
	cmp	byte ptr [rax], '+'
	jne	4f
	cmp	rdx, 1
	je	.Lbukan
	inc	rax
	cmp	byte ptr [rax], '-'
	je	.Lbukan
4:	mov	r10, rax
	cmp	byte ptr [rax], '-'
	jne	5f
	inc	r10
5:	xor	ecx, ecx
	cmp	r10, r11
	je	.Lbukan
6:	movzx	edx, byte ptr [r10]
	sub	edx, '0'
	cmp	edx, 9
	ja	.Lbukan
	imul	rcx, rcx, 10
	jo	7f
	sub	rcx, rdx
	jno	8f
7:	movabs	rcx, 0x8000000000000000
8:	inc	r10
	cmp	r10, r11
	jne	6b
	cmp	byte ptr [rax], '-'
	je	9f
	neg	rcx
	jno	9f
	dec	rcx
9:	mov	rax, rcx
	cmp	rcx, r9
	cmovg	rax, r9
	cmp	rcx, r8
	cmovle	rax, r8
	mov	edx, 1
	xor	r10d, r10d
	cmp	rax, rcx
	cmovne	rcx, r10
	ret
.Lbukan:
	xor	eax, eax
	xor	ecx, ecx
	xor	edx, edx
	cmp	edx, 1
	ret
AKHIR d_angka

FUNGSI d_angka_chat
	PROLOG_SELESAI
	call	d_rapi_chat
	jmp	d_angka
AKHIR d_angka_chat
FUNGSI d_nomor_chat
	PROLOG_SELESAI
	call	d_rapi_chat
	jmp	d_nomor
AKHIR d_nomor_chat
FUNGSI d_nomor
	PROLOG_SELESAI
	mov	r8d, 1
	mov	r9d, 0x7fffffff
	jmp	d_angka
AKHIR d_nomor
FUNGSI d_int
	PROLOG_SELESAI
	mov	r9d, 0x7fffffff
	mov	r8, r9
	not	r8
	jmp	d_angka
AKHIR d_int

FUNGSI d_tanggal
	PROLOG_SELESAI
	imul	ecx, ecx, 10
	lea	r8, [rip + .Lbulan + 1]
	add	r8, rcx
	movzx	ecx, byte ptr [r8 - 1]
	mov	[r9], rcx
	mov	[r9 + 8], r8
	mov	[r9 + 16], eax
	lea	r8d, [rax - 11]
	mov	ecx, 10
	cdq
	idiv	ecx
	xor	eax, eax
	cmp	edx, 4
	cmovae	edx, eax
	cmp	r8d, 3
	cmovb	edx, eax
	lea	rax, [rip + .Lakhiran]
	lea	rax, [rax + rdx * 2]
	mov	qword ptr [r9 + 24], 2
	mov	[r9 + 32], rax
	ret
AKHIR d_tanggal
	.section TETAP
.Lakhiran:
	.ascii	"thstndrd"
.Lbulan:
	.irp	b, January, February, March, April, May, June, July, August, September, October, November, December
77:	.byte	78f - 77b - 1
	.ascii	"\b"
78:	.fill	10 - (78b - 77b), 1, 0
	.endr
	.text

FUNGSI d_alnum
	PROLOG_SELESAI
1:	dec	rdx
	js	2f
	movzx	ecx, byte ptr [rax + rdx]
	lea	r8d, [rcx - '0']
	cmp	r8d, 10
	jb	1b
	or	ecx, 0x20
	sub	ecx, 'a'
	cmp	ecx, 26
	jb	1b
	xor	eax, eax
	ret
2:	mov	eax, 1
	test	eax, eax
	ret
AKHIR d_alnum

FUNGSI d_tanda
	PROLOG_SELESAI
	call	d_int
	xor	eax, eax
	neg	rcx
	adc	eax, eax
	ret
AKHIR d_tanda

FUNGSI d_bersih_nama
	PROLOG_SELESAI
	mov	r8, rdx
	mov	r9d, 1
	jmp	.Lbersih
AKHIR d_bersih_nama
FUNGSI d_bersih
	PROLOG_SELESAI
	xor	r9d, r9d
	jmp	.Lbersih
AKHIR d_bersih
LOKAL d_bersih_inti
.Lbersih:
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, rcx
	mov	r14, rax
	lea	r12, [rax + rdx]
	mov	r13, r8
	mov	ebp, r9d
	lea	rcx, [rbx + STR_lokal]
	mov	[rbx], rcx
	cmp	rdx, r8
	cmova	rdx, r8
	cmp	rdx, 15
	jbe	1f
	mov	[rcx], rdx
	lea	A1, [rdx + 1]
	PANGGIL	OPERATOR_NEW
	mov	[rbx], rax
1:	mov	rax, [rbx]
	add	r13, rax
2:	cmp	r14, r12
	je	4f
	cmp	rax, r13
	je	4f
	movzx	ecx, byte ptr [r14]
	inc	r14
	cmp	ecx, ' '
	jb	2b
	cmp	ecx, 0x7f
	je	2b
	cmp	ecx, '|'
	je	2b
	cmp	ecx, '`'
	jne	3f
	test	ebp, ebp
	jnz	2b
	cmp	r14, r12
	je	4f
	movzx	edx, byte ptr [r14]
	cmp	edx, '|'
	je	2b
	lea	r8d, [rdx - 0x21]
	cmp	r8d, 0x7f - 0x21
	jae	2b
	lea	r8, [rax + 1]
	cmp	r8, r13
	je	4f
	mov	[rax], cl
	mov	rax, r8
	mov	ecx, edx
	inc	r14
3:	mov	[rax], cl
	inc	rax
	jmp	2b
4:	mov	byte ptr [rax], 0
	sub	rax, [rbx]
	mov	[rbx + STR_panjang], rax
	mov	rax, rbx
	LEPAS	32
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR d_bersih_inti

FUNGSI d_kirim
	PROLOG_SELESAI
	mov	A1, [rbx + ENetEvent_peer]
	jmp	d_kirim_ke
AKHIR d_kirim
FUNGSI d_balas
	PROLOG_SELESAI
	mov	A1, [A1 + ENetEvent_peer]
	jmp	d_kirim_ke
AKHIR d_balas
FUNGSI d_kirim_ke
	PROLOG_SELESAI
	lea	rax, [rip + a_kirim]
	jmp	.Lkirim
AKHIR d_kirim_ke
FUNGSI d_kirim_dengan
	PROLOG_SELESAI
	lea	rax, [rip + a_kirim]
	mov	r11, A3
	jmp	.Lkirim_dengan
AKHIR d_kirim_dengan
FUNGSI d_siar
	PROLOG_SELESAI
	lea	rax, [rip + a_siar]
	jmp	.Lkirim
AKHIR d_siar
FUNGSI d_semua
	PROLOG_SELESAI
	lea	rax, [rip + semua]
	jmp	.Lkirim
AKHIR d_semua
LOKAL semua
	RUANG	56
	PROLOG_SELESAI
	test	A2, A2
	jz	1f
	inc	qword ptr [A2 + PAKET_referenceCount]
	mov	[rsp + 40], A2
	lea	A1, [rsp + 40]
	xor	A2d, A2d
	call	net_broadcast_all
	mov	A1, [rsp + 40]
	call	a_lepas
1:	LEPAS	56
	ret
AKHIR semua

#define K_NETID 32
#define K_TUNDA 36
#define K_PESAN 40
#define K_ISI (K_PESAN + text_packet_message)
#define K_VIEW 88
#define K_UKURAN (K_VIEW + 8 * VariantView_UKURAN)
LOKAL d_kirim_inti
.Lkirim:
	lea	r11, [rsp + 40]
.Lkirim_dengan:
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	K_UKURAN
	PROLOG_SELESAI
	mov	rbx, A1
	mov	rbp, A2
	mov	r12, r11
	mov	r13, rax
	lea	r14, [rsp + K_VIEW]
	mov	eax, -1
	mov	[rsp + K_NETID], rax
	mov	dword ptr [rsp + K_PESAN], 3
	mov	byte ptr [rsp + K_PESAN + text_packet_terminator], 0
	lea	rax, [rsp + K_ISI + STR_lokal]
	mov	[rsp + K_ISI], rax
	mov	qword ptr [rsp + K_ISI + STR_panjang], 0
	movzx	eax, byte ptr [rbp]
	inc	rbp
	cmp	eax, 2
	je	.Larg
	mov	r15, rbp
	lea	rbp, [rip + .Lkonsol]
	jb	1f
	lea	rbp, [rip + .Ldialog]
1:	dec	eax
	jne	.Larg
	call	.Lsusun
	lea	A1, [rsp + K_PESAN]
	call	a_paket_pesan
	jmp	.Lantar

.Lsusun_arg:
	movsxd	r15, dword ptr [rbp]
	add	r15, rbp
	add	rbp, 4
.Lsusun_r15:
	call	.Lsusun
	mov	rdx, rax
.Lstr:	mov	rcx, [rdx]
	mov	edx, [rdx + STR_panjang]
.Lteks:	mov	[r14 + VariantView_mSize], edx
	mov	eax, 2
	mov	rdx, rcx
	jmp	.Lpasang
.Ltetap:
	movsx	edx, dl
	and	eax, 0x7f
.Lisi:	lea	r8, [rip + a_ukuran]
	movzx	r8d, byte ptr [r8 + rax]
	mov	[r14 + VariantView_mSize], r8d
.Lpasang:
	mov	[r14 + VariantView_mType], eax
	mov	[r14 + VariantView_mValue], rdx
	mov	[r14 + VariantView_mValue + 8], rcx
	add	r14, VariantView_UKURAN
.Larg:	movzx	eax, byte ptr [rbp]
	movzx	edx, byte ptr [rbp + 1]
	add	rbp, 2
	test	eax, eax
	jz	.Lterkumpul
	test	al, al
	js	.Ltetap
	cmp	eax, 12
	je	.Lsusun_arg
	ja	2f
	cmp	eax, 11
	jne	1f
	mov	rcx, rbp
	add	rbp, rdx
	jmp	.Lteks
1:	mov	rcx, [r12 + rdx * 8 + 8]
	mov	rdx, [r12 + rdx * 8]
	cmp	eax, 2
	je	.Lstr
	jmp	.Lisi
2:	cmp	eax, 14
	jb	3f
	je	4f
	cmp	eax, 15
	jne	.Lsusun_r15
	imul	edx, edx, 20
	mov	[rsp + K_TUNDA], edx
	jmp	.Larg
3:	mov	rcx, [r12 + rdx * 8 + 8]
	mov	edx, [r12 + rdx * 8]
	jmp	.Lteks
4:	mov	rax, [r12 + rdx * 8]
	mov	[rsp + K_NETID], rax
	jmp	.Larg

.Lterkumpul:
	lea	A1, [rsp + K_VIEW]
	mov	A2, r14
	sub	A2, A1
	shr	A2d, 3
	imul	A2d, A2d, 0xaaaaaaab
	mov	A3d, [rsp + K_NETID]
	mov	A4d, [rsp + K_TUNDA]
	call	a_variant_list
.Lantar:
	mov	A1, rbx
	mov	A2, rax
	xor	A3d, A3d
	xor	A4d, A4d
	call	r13
	lea	A1, [rsp + K_ISI]
	call	t_hapus
	LEPAS	K_UKURAN
	PULIH	r15
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
.Lsusun:
	lea	A1, [rsp + 8 + K_ISI]
	mov	A2, r15
	mov	A3, r12
	jmp	t_susun
AKHIR d_kirim_inti

RESEP .Lkonsol
	ARG_TETAP "OnConsoleMessage"
	.byte	16, 0
	ARG_TETAP_I32 0
RESEP_SELESAI
RESEP .Ldialog
	ARG_TETAP "OnDialogRequest"
	.byte	16, 0
RESEP_SELESAI

FUNGSI d_pemain
	PROLOG_SELESAI
	mov	rbp, [rbx + ENetEvent_peer]
	mov	rbp, [rbp + ENetPeer_data]
	test	rbp, rbp
	jz	1f
	cmp	byte ptr [rbp + player_logged_in], 0
	jne	1f
	xor	ebp, ebp
1:	ret
AKHIR d_pemain

FUNGSI d_penjaga
	PROLOG_SELESAI
	mov	A1, rbx
	call	check_player
	mov	rbp, rax
	test	rax, rax
	ret
AKHIR d_penjaga

FUNGSI d_lantai
	PROLOG_SELESAI
	cvttss2si eax, xmm0
	cvtsi2ss xmm1, eax
	comiss	xmm1, xmm0
	jbe	1f
	cmp	eax, 0x80000000
	je	1f
	dec	eax
1:	ret
AKHIR d_lantai

FUNGSI d_indeks
	PROLOG_SELESAI
	movss	xmm0, [r11 + 4]
	call	d_lantai
	imul	r10d, eax, 100
	movss	xmm0, [r11]
	call	d_lantai
	add	eax, r10d
	ret
AKHIR d_indeks

FUNGSI d_nama_baru
	RUANG	40
	PROLOG_SELESAI
	mov	r11, r12
	call	d_warna_world
	mov	A1, rbx
	LEPAS	40
	jmp	send_name_changed
AKHIR d_nama_baru

FUNGSI d_warna_world
	PROLOG_SELESAI
	mov	ecx, [rbp + player_user_id]
	mov	eax, '2'
	cmp	ecx, [r11 + world_owner]
	je	d_beri_warna
	add	r11, world_access
	call	d_ada_int
	mov	eax, '^'
	mov	ecx, 'w'
	cmovne	eax, ecx
	jmp	d_beri_warna
AKHIR d_warna_world

FUNGSI d_beri_warna
	RUANG	56
	PROLOG_SELESAI
	mov	[T(0)], rax
	lea	rax, [rbp + player_account_name]
	mov	[T(1)], rax
	lea	A1, [rbp + player_display_account_name]
	mov	qword ptr [A1 + STR_panjang], 0
	lea	A2, [rip + .Lwarna]
	lea	A3, [T(0)]
	call	t_susun
	LEPAS	56
	ret
AKHIR d_beri_warna
RESEP .Lwarna
	TEKS "`"
	HURUF 0
	TEKS_STR 1
	TEKS "``"
RESEP_SELESAI

FUNGSI d_ada_int
	PROLOG_SELESAI
	mov	r10, [r11 + VEC_akhir]
	mov	r11, [r11]
1:	cmp	r11, r10
	je	2f
	add	r11, 4
	cmp	ecx, [r11 - 4]
	jne	1b
	ret
2:	test	rsp, rsp
	ret
AKHIR d_ada_int

FUNGSI d_item
	PROLOG_SELESAI
	call	d_nomor
	mov	eax, 0
	jne	1f
	LETAK	rdx, item_table
	shl	rcx, 6
	add	rcx, [rdx]
	cmp	rcx, [rdx + VEC_akhir]
	cmovb	rax, rcx
1:	test	rax, rax
	ret
AKHIR d_item

FUNGSI_JAGA d_coba
	SIMPAN	rbx
	SIMPAN	rbp
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A2
	mov	rbp, A3
	mov	rax, A1
	mov	A1, A2
.Lcoba1:
	call	rax
.Lcoba2:
	nop
1:	INGAT
	LEPAS	40
	PULIH	rbp
	PULIH	rbx
	ret
	LANJUT
.Lcoba_tangkap:
	mov	[rsp + 32], edx
	mov	A1, rax
	PANGGIL	__cxa_begin_catch
	cmp	dword ptr [rsp + 32], 1
	lea	A2, [rip + .Ltak_dikenal]
	jne	2f
	mov	A1, rax
	mov	rax, [rax]
	call	[rax + 16]
	mov	A2, rax
2:	mov	A1, rbx
.Lcoba3:
	call	rbp
.Lcoba4:
	PANGGIL	__cxa_end_catch
	jmp	1b
.Lcoba_lagi:
	mov	rbx, rax
	PANGGIL	__cxa_end_catch
	mov	A1, rbx
	PANGGIL	_Unwind_Resume
	nop
.Lcoba_ujung:
TABEL_JAGA d_coba
	JAGA	d_coba, .Lcoba1, .Lcoba2, .Lcoba_tangkap, 1
	LEWAT	d_coba, .Lcoba2, .Lcoba3
	JAGA	d_coba, .Lcoba3, .Lcoba4, .Lcoba_lagi
	LEWAT	d_coba, .Lcoba4, .Lcoba_ujung
.LLSDACSE_d_coba:
	.byte	1, 1, 2, 0
	.p2align 2
	.long	0
	.long	.LTIPE_d_coba - .
.LLSDATT_d_coba:
	.section .rdata$tipe_tangkap, "dr"
	.p2align 3
.LTIPE_d_coba:
	.quad	_ZTISt9exception
	.text
	.seh_endproc
	.section TETAP
.Ltak_dikenal:
	.asciz	"kegagalan tidak dikenal"
	.text

FUNGSI d_panjang
	PROLOG_SELESAI
	mov	rdx, -1
1:	inc	rdx
	cmp	byte ptr [rax + rdx], 0
	jne	1b
	ret
AKHIR d_panjang

FUNGSI d_medan
	RUANG	88
	PROLOG_SELESAI
	mov	rax, [r12]
	mov	rdx, [r12 + STR_panjang]
	movzx	r9d, byte ptr [r11]
	inc	r11
	mov	[rsp + 32], rdx
	mov	[rsp + 40], rax
	mov	[rsp + 48], r9
	mov	[rsp + 56], r11
	lea	rcx, [rsp + 64]
	lea	rdx, [rsp + 32]
	lea	r8, [rsp + 48]
	PANGGIL	auth_find_field
	xor	edx, edx
	mov	rax, [rsp + 72]
	cmp	byte ptr [rsp + 80], 0
	cmovne	rdx, [rsp + 64]
	LEPAS_ZF 88
	ret
AKHIR d_medan

FUNGSI d_kabari_teman
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	64
	PROLOG_SELESAI
	mov	r12, A2
	xor	r13d, r13d
	lea	rax, [rbp + player_account_name]
	mov	[T(0)], rax
	mov	A2d, [rbp + player_user_id]
	test	A2d, A2d
	jle	4f
	lea	A1, [T(1)]
	PANGGIL	social_get_friends
	mov	r14, [T(1)]
1:	cmp	r14, [T(2)]
	je	3f
	mov	A1d, [r14 + social_social_entry_uid]
	add	r14, social_social_entry_UKURAN
	PANGGIL	social_find_online_player_by_uid
	test	rax, rax
	jz	1b
	cmp	rax, [rbx + ENetEvent_peer]
	je	1b
	inc	r13d
	test	r12, r12
	jz	1b
	mov	A1, rax
	mov	A2, r12
	call	d_kirim_ke
	jmp	1b
3:	lea	A1, [T(1)]
	mov	A2d, social_social_entry_UKURAN
	mov	A3d, social_social_entry_account_name
	call	d_hapus_daftar
4:	mov	eax, r13d
	LEPAS	64
	PULIH	r14
	PULIH	r13
	PULIH	r12
	ret
AKHIR d_kabari_teman

FUNGSI d_tiap
	SIMPAN	rbx
	SIMPAN	r12
	SIMPAN	r13
	RUANG	112
	PROLOG_SELESAI
	mov	rbx, A2
	mov	r12, A3
	AMBIL_STR A1
	lea	A1, [rsp + 48]
	KE_SV2	32
	PANGGIL	online_member_cursor_init
	jmp	2f
1:	mov	A1, rax
	mov	A2, r12
	call	rbx
2:	lea	A1, [rsp + 48]
	PANGGIL	online_member_cursor_next
	test	rax, rax
	jnz	1b
	lea	A1, [rsp + 48]
	call	t_hapus
	LEPAS	112
	PULIH	r13
	PULIH	r12
	PULIH	rbx
	ret
AKHIR d_tiap

FUNGSI d_cari_netid
	PROLOG_SELESAI
	mov	rax, [A1 + ENetPeer_data]
	mov	eax, [rax + player_netid]
	cmp	eax, [A2]
	jne	1f
	mov	[A2 + 8], A1
1:	ret
AKHIR d_cari_netid

FUNGSI d_boleh
	RUANG	56
	PROLOG_SELESAI
	movzx	edx, byte ptr [r11]
	lea	rax, [r11 + 1]
	mov	A1, rbx
	KE_SV2	32
	PANGGIL	command_allowed
	LEPAS	56
	test	al, al
	ret
AKHIR d_boleh

FUNGSI d_boleh_argumen
	SIMPAN	r12
	SIMPAN	r13
	RUANG	40
	PROLOG_SELESAI
	call	d_argumen
	mov	r12, rax
	mov	r13, rdx
	call	d_boleh
	mov	rax, r12
	mov	rdx, r13
	LEPAS_ZF 40
	PULIH	r13
	PULIH	r12
	ret
AKHIR d_boleh_argumen

FUNGSI d_jatah
	RUANG	40
	PROLOG_SELESAI
	mov	A1, [rbx + ENetEvent_peer]
	PANGGIL	limits_allow
	LEPAS	40
	test	al, al
	ret
AKHIR d_jatah

FUNGSI d_pamit
	PROLOG_SELESAI
	KOSONG	A2
	mov	A3d, 1
	LOMPAT	QUIT_TO_EXIT
AKHIR d_pamit

FUNGSI d_cari
	RUANG	56
	PROLOG_SELESAI
	mov	[T(0)], rcx
	mov	qword ptr [T(1)], 0
	lea	A1, [rbp + player_dunia]
	lea	A2, [rip + d_cari_netid]
	lea	A3, [T(0)]
	call	d_tiap
	mov	rax, [T(1)]
	LEPAS	56
	test	rax, rax
	ret
AKHIR d_cari

FUNGSI d_kulit
	RUANG	40
	PROLOG_SELESAI
	mov	A1, [rbx + ENetEvent_peer]
	mov	rax, [A1 + ENetPeer_data]
	mov	[rax + player_skin_color], A2d
	mov	byte ptr [rax + player_dirty], 1
	PANGGIL	send_set_clothing
	mov	A1, [rbx + ENetEvent_peer]
	LEPAS	40
	LOMPAT	send_change_skin
AKHIR d_kulit

MASUK d_tanya, 80, r12
	mov	[T(2)], r9d
	mov	[T(3)], r10
	mov	[T(4)], r11
	PEMAIN_DAN_ITEM
	mov	A2, [T(4)]
	cmp	byte ptr [r12 + item_type], 1
	jbe	1f
	mov	al, [T(2)]
	test	[r12 + item_cat], al
	jnz	1f
	movzx	A2d, word ptr [r12 + item_id]
	mov	[T(0)], A2d
	mov	A1, rbp
	call	check_owned
	mov	[T(1)], eax
	mov	[T(2)], r12
	test	eax, eax
	jz	9f
	mov	A2, [T(3)]
1:	call	d_kirim
KELUAR d_tanya, 80, r12

MASUK d_lahir, 48, r12
	mov	r12d, A3d
	JAGA_PEMAIN
	mov	eax, [rbp + player_netid]
	mov	[T(0)], rax
	test	eax, eax
	jz	9f
	test	r12d, r12d
	jz	1f
	mov	A1, [rbx + ENetEvent_peer]
	KOSONG	A2
	PANGGIL	CANCEL_TRADE
	KIRIM	.Lbeku
	KIRIM	.Lmati
1:	mov	rax, [rbp + player_rest_pos]
	mov	[T(1)], rax
	KIRIM	.Lletak
	test	r12d, r12d
	lea	A2, [rip + .Lcair]
	lea	rax, [rip + .Lcair_lambat]
	cmovnz	A2, rax
	call	d_kirim
KELUAR d_lahir, 48, r12
DAFTAR .Lbeku
	ARG_TETAP "OnSetFreezeState"
	ARG_TETAP_U32 2
	DARI_NETID 0
RESEP_SELESAI
DAFTAR .Lmati
	ARG_TETAP "OnKilled"
	DARI_NETID 0
RESEP_SELESAI
DAFTAR .Lletak
	ARG_TETAP "OnSetPos"
	ARG_VEC2 1
	DARI_NETID 0
	TUNDA 2000
RESEP_SELESAI
.macro CAIR nama, ms
DAFTAR \nama
	ARG_TETAP "OnSetFreezeState"
	ARG_TETAP_U32 0
	DARI_NETID 0
	TUNDA \ms
RESEP_SELESAI
.endm
CAIR .Lcair, 2000
CAIR .Lcair_lambat, 2020

FUNGSI d_buat
	PROLOG_SELESAI
	mov	r8, rdx
	mov	rdx, rax
	jmp	t_buat
AKHIR d_buat

FUNGSI d_target
	SIMPAN	rbp
	SIMPAN	r12
	RUANG	72
	PROLOG_SELESAI
	mov	rbp, rcx
	call	d_buat
	mov	A1, rbp
	PANGGIL	social_resolve_uid_by_account_name
	mov	r12d, eax
	test	eax, eax
	jg	1f
	xor	r12d, r12d
	mov	[T(0)], rbp
	KIRIM	.Ltidak_ada
	jmp	3f
1:	lea	A1, [rsp + 40]
	mov	A2d, eax
	PANGGIL	social_resolve_account_name_by_uid
	cmp	qword ptr [rsp + 40 + STR_panjang], 0
	je	2f
	mov	A1, rbp
	lea	A2, [rsp + 40]
	PANGGIL	_ZNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEE4swapERS4_
2:	HAPUS	40
3:	mov	eax, r12d
	LEPAS	72
	PULIH	r12
	PULIH	rbp
	ret
AKHIR d_target
KONSOL .Ltidak_ada
	TEKS "`6>> Player `$"
	TEKS_STR 0
	TEKS "`` was not found.``"
RESEP_SELESAI

FUNGSI d_hapus_daftar
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	ebp, A2d
	mov	r12d, A3d
	add	r12, [A1]
1:	mov	rax, r12
	sub	rax, [rbx + VEC_akhir]
	jge	2f
	mov	A1, r12
	call	t_hapus
	add	r12, rbp
	jmp	1b
2:	mov	A1, [rbx]
	PANGGIL	OPERATOR_DELETE
	LEPAS	32
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR d_hapus_daftar

FUNGSI d_ruang_teks
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12d, A2d
	mov	r13d, A3d
	mov	rbp, [rbx]
	call	t_ruang
	mov	r8, [rbx]
	sub	rbp, r8
	jz	4f
1:	cmp	r8, rax
	je	4f
	mov	ecx, r13d
	mov	r9, r8
2:	lea	r10, [r9 + rbp + STR_lokal]
	cmp	[r9], r10
	jne	3f
	lea	r10, [r9 + STR_lokal]
	mov	[r9], r10
3:	add	r9, STR_UKURAN
	dec	ecx
	jnz	2b
	add	r8, r12
	jmp	1b
4:	LEPAS	40
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR d_ruang_teks

FUNGSI d_ubin
	PROLOG_SELESAI
	LETAK	rax, send_tile_update
	mov	A1, rbx
	jmp	.Lubin
AKHIR d_ubin

FUNGSI d_ubin_siar
	PROLOG_SELESAI
	LETAK	rax, broadcast_tile_update
	mov	A1, A3
	jmp	.Lubin
AKHIR d_ubin_siar
#define U_PAKET 32
LOKAL d_ubin_inti
.Lubin:
	RUANG	(U_PAKET + 72)
	PROLOG_SELESAI
	mov	r10, A4
	movsx	r11d, word ptr [A2 + tile_fg]
	xorps	xmm0, xmm0
	movups	[rsp + U_PAKET], xmm0
	movups	[rsp + U_PAKET + 16], xmm0
	movups	[rsp + U_PAKET + 32], xmm0
	mov	byte ptr [rsp + U_PAKET + move_packet_packet_create], 4
	mov	[rsp + U_PAKET + move_packet_id], r11d
	mov	[rsp + U_PAKET + move_packet_punch], r10
	mov	dword ptr [rsp + U_PAKET + move_packet_size], 0
	mov	r9, r8
	mov	r8, rdx
	lea	rdx, [rsp + U_PAKET]
	call	rax
	LEPAS	(U_PAKET + 72)
	ret
AKHIR d_ubin_inti

FUNGSI d_pos
	PROLOG_SELESAI
	xor	edx, edx
	mov	ecx, 100
	div	ecx
	movd	xmm0, edx
	movd	xmm1, eax
	punpckldq xmm0, xmm1
	cvtdq2ps xmm0, xmm0
	movq	rax, xmm0
	ret
AKHIR d_pos

FUNGSI d_barang
	SIMPAN	r13
	RUANG	32
	PROLOG_SELESAI
	mov	r13, A2
	call	d_penjaga
	jz	1f
	mov	A1d, [rbp + player_user_id]
	PANGGIL	trade_is_trading
	test	al, al
	jnz	1f
	ISIAN	r13, "itemID"
	call	d_item
	jz	1f
	cmp	byte ptr [rax + item_type], WRENCH
	jbe	1f
	mov	r12, rax
	movzx	A2d, word ptr [rax + item_id]
	mov	A1, rbp
	call	check_owned
	mov	[rsp + 24], eax
	ISIAN	r13, "count"
	xor	r8d, r8d
	mov	r9d, [rsp + 24]
	call	d_angka
	jmp	2f
1:	xor	eax, eax
2:	test	eax, eax
	LEPAS_ZF 32
	PULIH	r13
	ret
AKHIR d_barang

FUNGSI d_tabel_id
	PROLOG_SELESAI
1:	movzx	eax, word ptr [r10]
	add	r10, 4
	cmp	eax, A1d
	je	2f
	test	eax, eax
	jnz	1b
	ret
2:	movzx	eax, word ptr [r10 - 2]
	ret
AKHIR d_tabel_id

FUNGSI d_peta
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	rbp, A2
	mov	r13d, A3d
	mov	r12d, [rbx + 24]
1:	mov	A1, [rbp + 16]
	mov	A2, [rbp + 8]
	mov	A3d, 0xc70f6907
	PANGGIL	D_HASH
	mov	[rbp + r13 - 8], rax
	xor	edx, edx
	div	qword ptr [rbx + 8]
	mov	rcx, [rbx]
	lea	r8, [rbx + 16]
	cmp	qword ptr [rcx + rdx * 8], 0
	jne	2f
	mov	[rcx + rdx * 8], r8
	mov	rax, [r8]
	test	rax, rax
	jz	3f
	mov	rax, [rax + r13 - 8]
	xor	edx, edx
	div	qword ptr [rbx + 8]
	mov	[rcx + rdx * 8], rbp
	jmp	3f
2:	mov	r8, [rcx + rdx * 8]
3:	mov	rax, [r8]
	mov	[rbp], rax
	mov	[r8], rbp
	add	rbp, r13
	dec	r12d
	jnz	1b
	LEPAS	40
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR d_peta

FUNGSI d_cari_peta
	PROLOG_SELESAI
	add	r9, 16
1:	mov	r9, [r9]
	test	r9, r9
	jz	3f
	mov	rcx, [r9 + 8]
	cmp	rcx, rdx
	jne	1b
	mov	r11, [r9 + 16]
2:	movzx	r10d, byte ptr [r11 + rcx - 1]
	cmp	r10b, [rax + rcx - 1]
	jne	1b
	dec	rcx
	jnz	2b
	add	r9, 24
3:	ret
AKHIR d_cari_peta

	.data
	.p2align 3
	.globl	d_kosong
d_kosong:
	.quad	d_kosong + STR_lokal, 0, 0, 0
	.text
