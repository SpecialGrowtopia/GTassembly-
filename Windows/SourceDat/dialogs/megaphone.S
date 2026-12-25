#include "actions.inc"

#define MEGAPHONE 2480
#define PESANKU 40
MASUK megaphone, 72
	mov	[rsp + PESANKU], A2
	JAGA_PEMAIN
	cmp	dword ptr [rbp + player_netid], 0
	je	9f
	ISIAN	[rsp + PESANKU], "message"
	lea	rcx, [rsp + PESANKU]
	mov	r8d, 128
	call	d_bersih
	cmp	qword ptr [rsp + PESANKU + STR_panjang], 0
	je	8f
	mov	A1, rbp
	mov	A2d, MEGAPHONE
	call	check_owned
	test	eax, eax
	jz	8f
	BOLEH	"sb"
	jz	8f
	JATAH	J_BROADCAST
	jz	8f
	mov	A1, rbx
	mov	A2d, MEGAPHONE | -1 << 16
	PANGGIL	UBAH_TAS
	mov	A1, rbp
	mov	A2, rbx
	mov	A3d, 1
	PANGGIL	player_add_xp
	mov	A1, rbx
	lea	A2, [rsp + PESANKU]
	call	super_broadcast
8:	HAPUS	PESANKU
KELUAR megaphone, 72
