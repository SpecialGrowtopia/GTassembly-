#include "actions.inc"

#define MAX_WORLD_NAME 24
#define NAMA 56
MASUK command_warp, 88
	BOLEH_ARGUMEN "warp"
	jz	9f
	lea	rcx, [rsp + NAMA]
	mov	r8d, 256
	call	d_bersih
	AMBIL_STR rax
	test	rdx, rdx
	jz	1f
	cmp	rdx, MAX_WORLD_NAME
	ja	3f
	call	d_alnum
	jz	3f
	JATAH	J_WARP
	jz	2f
	mov	A1, rbx
	lea	A2, [rsp + NAMA]
	call	warp_to
	jmp	2f
1:	KIRIM	.Lcara
	jmp	2f
3:	KIRIM	.Lkarakter
2:	HAPUS	NAMA
KELUAR command_warp, 88

MASUK warp_to, 40
	mov	rbp, A2
	mov	[T(0)], A2
	AMBIL_STR rbp
	call	d_besar
	KIRIM	.Lpamit
	KIRIM	.Lbeku
	KIRIM	.Lmenuju
	PAMIT
	mov	A1, rbx
	KOSONG	A2
	mov	A3, rbp
	PANGGIL	JOIN_REQUEST
KELUAR warp_to, 40

KONSOL .Lcara
	TEKS "`6>> Usage: /warp <world name>``"
RESEP_SELESAI
KONSOL .Lkarakter
	TEKS "`6>> Sorry, spaces and special characters are not allowed in world names.``"
RESEP_SELESAI
PESAN .Lpamit
	TEKS "action|log\nmsg| `6/warp "
	TEKS_STR 0
	TEKS "``"
RESEP_SELESAI
DAFTAR .Lbeku
	ARG_TETAP "OnSetFreezeState"
	ARG_TETAP_I32 1
RESEP_SELESAI
PESAN .Lmenuju
	TEKS "action|log\nmsg|Magically warping to world `5"
	TEKS_STR 0
	TEKS "``..."
RESEP_SELESAI
