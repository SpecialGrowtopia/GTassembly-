#include "actions.inc"

MASUK trash_item, 64, r12
	call	d_barang
	jz	9f
	mov	[T(0)], eax
	mov	[T(1)], r12
	neg	eax
	shl	eax, 16
	mov	ax, [r12 + item_id]
	mov	A1, rbx
	mov	A2d, eax
	PANGGIL	UBAH_TAS
	KIRIM	.Lbuang
KELUAR trash_item, 64, r12
KONSOL .Lbuang
	ANGKA_I32 0
	TEKS " `w"
	TEKS_SV 1
	TEKS "`` recycled, `w0`` gems earned."
RESEP_SELESAI
