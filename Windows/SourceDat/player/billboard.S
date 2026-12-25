#include "actions.inc"

FUNGSI send_billboard_change
	RUANG	88
	PROLOG_SELESAI
	mov	A1, [A1 + ENetEvent_peer]
	mov	r10, [A1 + ENetPeer_data]
	mov	eax, [r10 + player_netid]
	mov	[T(0)], eax
	movsx	eax, word ptr [r10 + player_billboard + Billboard_id]
	mov	[T(1)], eax
	movzx	eax, byte ptr [r10 + player_billboard + Billboard_show]
	add	eax, '0'
	mov	[T(2)], eax
	movzx	eax, byte ptr [r10 + player_billboard + Billboard_isBuying]
	add	eax, '0'
	mov	[T(3)], eax
	mov	eax, [r10 + player_billboard + Billboard_price]
	mov	[T(4)], eax
	movzx	eax, byte ptr [r10 + player_billboard + Billboard_perItem]
	mov	[T(5)], eax
	lea	A2, [rip + isi]
	call	d_kirim_ke
	LEPAS	88
	ret
AKHIR send_billboard_change

DAFTAR isi
	ARG_TETAP "OnBillboardChange"
	ARG_I32 0
	ARG_I32 1
	ARG_SUSUN tanda
	ARG_I32 4
	ARG_I32 5
RESEP_SELESAI
RESEP tanda
	HURUF 2
	TEKS ","
	HURUF 3
RESEP_SELESAI
