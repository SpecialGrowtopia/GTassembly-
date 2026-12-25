#include "actions.inc"

.macro ISI_TANDA anggota, kunci
	TANDA	r12, "\kunci"
	mov	[rbp + player_billboard + \anggota], al
.endm
MASUK billboard_edit, 40, r12, r13
	mov	r12, A2
	JAGA_PEMAIN
	cmp	dword ptr [rbp + player_netid], 0
	je	9f
	ISIAN	r12, "billboard_item"
	mov	r13, rax
	mov	[rsp + 32], rdx
	call	d_int
	mov	rax, r13
	mov	rdx, [rsp + 32]
	mov	r13d, ecx
	test	ecx, ecx
	jz	2f
	call	d_item
	jz	9f
	cmp	byte ptr [rax + item_type], WRENCH
	jbe	1f
	cmp	byte ptr [rax + item_cat], 0
	jns	2f
1:	KIRIM	.Ltidak_boleh
	jmp	9f
2:	mov	[rbp + player_billboard], r13w
	ISI_TANDA Billboard_show, "billboard_toggle"
	ISI_TANDA Billboard_isBuying, "billboard_buying_toggle"
	ISI_TANDA Billboard_perItem, "chk_peritem"
	ISIAN	r12, "setprice"
	mov	r8d, 1
	mov	r9d, 200
	call	d_angka
	cmp	edx, 1
	adc	eax, 0
	mov	[rbp + player_billboard + Billboard_price], eax
	mov	A1, rbx
	PANGGIL	send_billboard_change
KELUAR billboard_edit, 40, r12, r13
DAFTAR .Ltidak_boleh
	ARG_TETAP "OnTextOverlay"
	ARG_TETAP "You can't trade that."
RESEP_SELESAI
