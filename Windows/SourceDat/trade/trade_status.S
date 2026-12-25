#include "actions.inc"

#define TAWARAN 96
FUNGSI send_trade_status
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	RUANG	128
	PROLOG_SELESAI
	mov	rbx, A1
	mov	rbp, [A3 + VEC_awal]
	mov	r12, [A3 + VEC_akhir]
	mov	eax, [A2 + player_netid]
	mov	[T(0)], eax
	add	A2, player_display_account_name
	mov	[T(1)], A2
	movzx	eax, A4b
	add	eax, '0'
	mov	[T(3)], eax
	AMBIL5D	eax, 152
	movzx	eax, al
	add	eax, '0'
	mov	[T(4)], eax
	lea	A1, [rsp + TAWARAN]
	mov	[T(2)], A1
	TEKS_KOSONG
	jmp	2f
1:	mov	eax, [rbp]
	add	rbp, slot_UKURAN
	mov	[T(5)], eax
	shr	eax, 16
	mov	[T(6)], eax
	lea	A2, [rip + tawaran]
	call	susun
2:	cmp	rbp, r12
	jne	1b
	lea	A2, [rip + keadaan]
	call	susun
	mov	A1, rbx
	lea	A2, [rip + isi]
	call	d_kirim_ke
	HAPUS	TAWARAN
	LEPAS	128
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR send_trade_status
LOKAL susun
	PROLOG_SELESAI
	lea	A1, [rsp + 8 + TAWARAN]
	lea	A3, [8 + T(0)]
	jmp	t_susun
AKHIR susun

RESEP tawaran
	TEKS "add_slot|"
	ANGKA_I16 5
	TEKS "|"
	ANGKA_I16 6
	TEKS "\n"
RESEP_SELESAI
RESEP keadaan
	TEKS "locked|"
	HURUF 3
	TEKS "\nreset_locks|"
	HURUF 4
	TEKS "\naccepted|"
	HURUF 3
	TEKS "\n"
RESEP_SELESAI
RESEP judul
	TEKS "`o"
	TEKS_STR 1
	TEKS "'s offer.``"
RESEP_SELESAI
DAFTAR isi
	ARG_TETAP "OnTradeStatus"
	ARG_I32 0
	ARG_TETAP ""
	ARG_SUSUN judul
	ARG_STR 2
RESEP_SELESAI
