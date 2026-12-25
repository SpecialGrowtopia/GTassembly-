#include "actions.inc"

#define DOOR 2
#define ENTRANCE 9
#define SIGN 10
#define PORTAL 0x1a
#define S_PUBLIC 0x80
#define S_LOCKED 0x10
#define PETAK 40
#define PETAK_BLOCK [rsp + PETAK + check_dialog_tile_tile]
.macro ISI letak, kunci, n
	KUNCI	A2, "\kunci"
	mov	r8d, \n
	lea	r15, [r14 + \letak]
	call	isi
.endm
MASUK gateway_edit, 72, r12, r13, r14, r15
	PETAK_DIALOG PETAK
	mov	A1, r12
	mov	A2d, [rbp + player_user_id]
	lea	A3, [rsp + PETAK]
	movzx	A4d, byte ptr [rbp + player_role]
	PANGGIL	world_can_place
	test	al, al
	jz	9f
	ISIAN	r13, "dialog_name"
	mov	rcx, [rsp + PETAK + check_dialog_tile_item]
	movzx	r15d, byte ptr [rcx + item_type]
	lea	r11, [rip + .Ldialog]
	jmp	d_pilih
.Lsign:	cmp	r15d, SIGN
	jne	9f
	mov	r15d, 1
	lea	r14, [r12 + world_signs]
	mov	r9d, sign_UKURAN
	mov	ebp, sign_pos
	jmp	1f
.Ldoor:	cmp	r15d, DOOR
	je	2f
	cmp	r15d, PORTAL
	jne	9f
2:	mov	r15d, 3
	lea	r14, [r12 + world_doors]
	mov	r9d, door_UKURAN
	mov	ebp, door_pos
1:	mov	byte ptr [r14 + tile_list_stale], 1
	mov	rcx, [rsp + PETAK]
	mov	rax, [r14]
2:	cmp	rax, [r14 + VEC_akhir]
	je	3f
	cmp	[rax + rbp], rcx
	je	5f
	add	rax, r9
	jmp	2b
3:	mov	A1, r14
	mov	A2d, r9d
	mov	A3d, r15d
	call	d_ruang_teks
	mov	rcx, [rsp + PETAK]
	mov	[rax + rbp], rcx
	mov	dword ptr [rax + rbp - 4], -1
	mov	r8, rax
	mov	ecx, r15d
4:	lea	rdx, [r8 + STR_lokal]
	mov	[r8], rdx
	mov	qword ptr [r8 + STR_panjang], 0
	add	r8, STR_UKURAN
	dec	ecx
	jnz	4b
5:	mov	r14, rax
	dec	r15d
	jnz	6f
	ISI	sign_label, "sign_text", 128
	jmp	8f
6:	ISI	door_label, "door_name", 100
	ISI	door_dest, "door_target", 24
	ISI	door_id, "door_id", 11
	jmp	8f
.Lgateway:
	cmp	r15d, ENTRANCE
	jne	9f
	TANDA	r13, "checkbox_public"
	neg	eax
	and	eax, S_PUBLIC ^ S_LOCKED
	xor	eax, S_LOCKED
	mov	rcx, PETAK_BLOCK
	and	byte ptr [rcx + tile_state + 2], ~(S_PUBLIC | S_LOCKED) & 0xff
	or	[rcx + tile_state + 2], al
8:	mov	byte ptr [r12 + world_dirty], 1
	mov	A2, PETAK_BLOCK
	mov	A3, r12
	mov	A4, [rsp + PETAK]
	call	d_ubin
.Llain:
KELUAR gateway_edit, 72, r12, r13, r14, r15
LOKAL isi
	RUANG	56
	PROLOG_SELESAI
	mov	[T(0)], r8
	mov	A1, r13
	call	d_isian
	mov	[T(1)], rax
	mov	[T(2)], rdx
	mov	A1, r15
	call	t_hapus
	mov	rcx, r15
	mov	rax, [T(1)]
	mov	rdx, [T(2)]
	mov	r8, [T(0)]
	call	d_bersih
	LEPAS	56
	ret
AKHIR isi
TABEL .Ldialog
	CABANG .Lsign, "sign_edit"
	CABANG .Ldoor, "door_edit"
	CABANG .Lgateway, "gateway_edit"
	CABANG .Llain, ""
TABEL_TUTUP
