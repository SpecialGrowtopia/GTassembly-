#include "actions.inc"

#define STACK_MAX 200
#define KUNCI_WL 40
#define SLOT_BARU 48
#define TEKS_KUNCI 56

MASUK action_worldlock_storage_change_amount, 88, r12, r13, r14, r15
	mov	r14, A2
	JAGA_PEMAIN
	ISIAN	r14, "amount"
	call	d_nomor
	jne	9f
	mov	r12d, ecx
	ISIAN	r14, "type"
	mov	r8, -1
	mov	r9d, 1
	call	d_angka
	jne	9f
	mov	r13d, ecx
	test	ecx, ecx
	jz	9f
	js	1f
	mov	eax, 0x7fffffff
	sub	eax, [rbp + player_wl_storage]
	cmp	r12d, eax
	jg	9f
	lea	r15, [rip + .Ltidak_punya]
	jmp	2f
1:	lea	r15, [rip + .Ltidak_ada]
	cmp	r12d, [rbp + player_wl_storage]
	jg	8f
	lea	r15, [rip + .Ltidak_muat]
2:	mov	r14d, 2
3:	call	punya
	test	r13d, r13d
	jns	4f
	mov	ecx, STACK_MAX
	sub	ecx, eax
	mov	eax, 0
	cmovns	eax, ecx
4:	mov	[rsp + KUNCI_WL + r14 * 2], ax
	dec	r14d
	jns	3b
	lea	rax, [rsp + TEKS_KUNCI + STR_lokal]
	mov	[rsp + TEKS_KUNCI], rax
	mov	qword ptr [rsp + TEKS_KUNCI + STR_panjang], 0
	mov	byte ptr [rax], 0
	lea	rax, [rsp + TEKS_KUNCI]
	ARG5Q	rax
	mov	A1d, r12d
	lea	A2, [rsp + KUNCI_WL + 4]
	lea	A3, [rsp + KUNCI_WL + 2]
	lea	A4, [rsp + KUNCI_WL]
	PANGGIL	convert_lock
	test	eax, eax
	jnz	7f
	test	r13d, r13d
	jns	6f
	mov	dword ptr [rsp + SLOT_BARU], 0
	mov	r14d, 2
5:	cmp	word ptr [rsp + KUNCI_WL + r14 * 2], 0
	jle	4f
	call	punya
	cmp	eax, 1
	adc	dword ptr [rsp + SLOT_BARU], 0
4:	dec	r14d
	jns	5b
	mov	A1, rbp
	call	check_free_slots
	cmp	[rsp + SLOT_BARU], eax
	jg	7f
	sub	[rbp + player_wl_storage], r12d
6:	xor	r14d, r14d
5:	movzx	eax, word ptr [rsp + KUNCI_WL + r14 * 2]
	test	eax, eax
	jz	4f
	imul	eax, r13d
	neg	eax
	shl	eax, 16
	lea	rdx, [rip + .Lkunci]
	movzx	A2d, word ptr [rdx + r14 * 2]
	or	A2d, eax
	mov	A1, rbx
	PANGGIL	UBAH_TAS
4:	inc	r14d
	cmp	r14d, 3
	jb	5b
	test	r13d, r13d
	js	5f
	add	[rbp + player_wl_storage], r12d
5:	mov	byte ptr [rbp + player_dirty], 1
	test	r13d, r13d
	jns	5f
	mov	eax, [rbp + player_netid]
	mov	[T(0)], eax
	lea	rax, [rsp + TEKS_KUNCI]
	mov	[T(1)], rax
	KIRIM	.Lterkumpul
	KIRIM	.Lterkumpul_konsol
5:	HAPUS	TEKS_KUNCI
	mov	A1, rbx
	mov	A2d, 1
	PANGGIL	send_event_button_data_set
	mov	A1, rbx
	xor	A2d, A2d
	PANGGIL	send_event_button_data_set
	KIRIM	.Llelang
	jmp	5f
7:	HAPUS	TEKS_KUNCI
8:	mov	eax, [rbp + player_netid]
	mov	[T(0)], eax
	mov	A2, r15
	call	d_kirim
5:	mov	A1, [rbx + ENetEvent_peer]
	PANGGIL	send_world_lock_storage_response
KELUAR action_worldlock_storage_change_amount, 88, r12, r13, r14, r15
LOKAL punya
	PROLOG_SELESAI
	lea	rax, [rip + .Lkunci]
	movzx	A2d, word ptr [rax + r14 * 2]
	mov	A1, rbp
	jmp	check_owned
AKHIR punya
	.section TETAP
	.p2align 1
.Lkunci:
	.short	7188, 1796, 242
	.text

.macro BALON nama, isi
DAFTAR \nama
	ARG_TETAP "OnTalkBubble"
	ARG_I32 0
	ARG_TETAP "\isi"
	ARG_TETAP_U32 0
	ARG_TETAP_U32 1
RESEP_SELESAI
.endm
BALON .Ltidak_punya, "`wYou don't have the right locks to deposit that amount!``"
BALON .Ltidak_ada, "`wYou don't have that many World Locks in storage!``"
BALON .Ltidak_muat, "`wYou don't have enough room in your backpack!``"
DAFTAR .Lterkumpul
	ARG_TETAP "OnTalkBubble"
	ARG_I32 0
	ARG_SUSUN .Lisi
	ARG_TETAP_U32 0
	ARG_TETAP_U32 1
RESEP_SELESAI
KONSOL .Lterkumpul_konsol
	TEKS "You collected "
	TEKS_STR 1
	TEKS "."
RESEP_SELESAI
RESEP .Lisi
	TEKS "You collected "
	TEKS_STR 1
	TEKS "."
RESEP_SELESAI
DAFTAR .Llelang
	ARG_TETAP "OnActiveAuctionUpdate"
	ARG_TETAP "{\"Active\":false}"
RESEP_SELESAI
