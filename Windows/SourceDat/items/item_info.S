#include "actions.inc"

#define ISI 72
MASUK action_info, 104, r12, r13
	mov	r12, A2
	JAGA_PEMAIN
	ISIAN	r12, "itemID"
	call	d_item
	jz	9f
	mov	r12, rax
	movzx	ecx, word ptr [rax + item_id]
	mov	[T(0)], ecx
	mov	[T(1)], rax
	add	rax, item_info
	mov	[T(2)], rax
	movsx	ecx, word ptr [r12 + item_rarity]
	mov	[T(3)], ecx
	lea	A1, [rsp + ISI]
	lea	A2, [rip + .Lawal]
	lea	A3, [T(0)]
	call	t_susun_baru
	cmp	dword ptr [T(3)], 999
	jge	1f
	lea	A2, [rip + .Llangka]
	call	tambah
1:	movzx	ebp, byte ptr [r12 + item_property]
	cmp	ebp, 0xe
	jne	2f
	lea	A2, [rip + .Lgembok]
	call	tambah
2:	lea	r13, [rip + .Lsifat]
3:	test	byte ptr [r13], bpl
	jz	4f
	movsxd	A2, dword ptr [r13 + 1]
	lea	A2, [r13 + A2 + 1]
	call	tambah
4:	add	r13, 5
	cmp	byte ptr [r13], 0
	jne	3b
	lea	A2, [rip + .Lakhir]
	call	tambah
	lea	rax, [rsp + ISI]
	mov	[T(0)], rax
	KIRIM	.Ldialog
	HAPUS	ISI
KELUAR action_info, 104, r12, r13
LOKAL tambah
	PROLOG_SELESAI
	lea	A1, [rsp + 8 + ISI]
	lea	A3, [rsp + 8 + 32]
	jmp	t_susun
AKHIR tambah

DAFTAR .Ldialog
	ARG_TETAP "OnDialogRequest"
	ARG_STR 0
RESEP_SELESAI
RESEP .Lawal
	TEKS D_WARNA, "add_label_with_ele_icon|big|`wAbout "
	TEKS_BERSIH_SV 1
	TEKS "``|left|"
	ANGKA_I32 0
	TEKS "|0|\n", D_SPASI, "add_textbox|"
	TEKS_BERSIH_SV 2
	TEKS "|left|\n", D_SPASI
RESEP_SELESAI
RESEP .Llangka
	TEKS "add_textbox|Rarity: `w"
	ANGKA_I32 3
	TEKS "``|left|\n", D_SPASI
RESEP_SELESAI
RESEP .Lakhir
	TEKS D_SPASI, "embed_data|itemID|"
	ANGKA_I32 0
	TEKS "\nend_dialog|continue||OK|\n"
RESEP_SELESAI
RESEP .Lgembok
	TEKS "add_textbox|`oA lock makes it so only you (and designated friends) can edit an area.``|left|\n"
RESEP_SELESAI
.macro SIFAT tanda, isi
RESEP .Lsifat_\tanda
	TEKS "add_textbox|`1This item \isi``|left|\n"
RESEP_SELESAI
.endm
SIFAT 0x01, "can be placed in two directions, depending on the direction you're facing."
SIFAT 0x02, "has special properties you can adjust with the Wrench."
SIFAT 0x04, "never drops any seeds."
SIFAT 0x08, "can't be destroyed - smashing it will return it to your backpack if you have room!"
SIFAT 0x10, "can be transmuted."
SIFAT 0x20, "can kill zombies during a Pandemic!"
SIFAT 0x90, "can only be used in World-Locked worlds."
	.section TETAP
.Lsifat:
	.irp	t, 0x01, 0x02, 0x04, 0x08, 0x10, 0x20, 0x90
	.byte	\t
	.long	.Lsifat_\t - .
	.endr
	.byte	0
	.text
