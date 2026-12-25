#include "actions.inc"

#define BE32 T(3)
FUNGSI send_world_lock_storage_response
	RUANG	72
	PROLOG_SELESAI
	mov	rax, [A1 + ENetPeer_data]
	mov	eax, [rax + player_wl_storage]
	mov	r10d, eax
	bswap	eax
	mov	[BE32], rax
	mov	r8d, 0xcc
	lea	r9, [BE32 + 3]
	cmp	r10d, 0x7f
	jbe	2f
	cmp	r10d, 0xff
	jbe	1f
	inc	r8d
	dec	r9
	cmp	r10d, 0xffff
	jbe	1f
	inc	r8d
	sub	r9, 2
1:	dec	r9
	mov	[r9], r8b
2:	sub	r9, 2
	mov	word ptr [r9], 0x9095
	mov	[T(1)], r9
	lea	rax, [BE32 + 7]
	sub	rax, r9
	mov	[T(0)], rax
	lea	A2, [rip + isi]
	call	d_kirim_ke
	LEPAS	72
	ret
AKHIR send_world_lock_storage_response

DAFTAR isi
	ARG_TETAP "OnWorldLockStorageResponse"
	ARG_SV 0
RESEP_SELESAI
