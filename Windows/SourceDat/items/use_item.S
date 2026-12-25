#include "tiles.inc"

#define TANPA_BAJU 10

FUNGSI b_item_activate
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	RUANG	88
	PROLOG_SELESAI
	mov	rbx, A1
	mov	rax, [A1 + ENetEvent_peer]
	mov	rbp, [rax + ENetPeer_data]
	movsxd	r12, dword ptr [A2 + move_packet_id]
	mov	rax, r12
	call	b_item
	movzx	r13d, byte ptr [rax + item_cloth_type]
	cmp	r13d, TANPA_BAJU
	je	.Ltukar

	lea	r13, [rbp + r13 * 4 + player_clothing]
	movzx	eax, word ptr [rax + item_id]
	cvtsi2ss xmm0, eax
	ucomiss	xmm0, [r13]
	je	1f
	mov	A1, rbp
	mov	A2d, eax
	PANGGIL	player_have_slot
	test	ax, ax
	jz	9f
1:	cvtsi2ss xmm0, r12d
	xorps	xmm1, xmm1
	ucomiss	xmm0, [r13]
	je	2f
	movaps	xmm1, xmm0
2:	movss	dword ptr [r13], xmm1
	mov	A1, rbp
	PANGGIL	player_update_effects
	cvttss2si rax, dword ptr [r13]
	test	eax, eax
	jz	3f
	mov	A1d, eax
	PANGGIL	get_punch_id
	test	al, al
	jz	3f
	mov	[rbp + player_punch_effect], al
3:	mov	[rsp + 32], r12
	mov	A1, [rbx + ENetEvent_peer]
	lea	A2, [rip + var_pakai]
	lea	A3, [rsp + 32]
	mov	A4d, [rbp + player_netid]
	call	b_var
	mov	A1, [rbx + ENetEvent_peer]
	PANGGIL	send_set_clothing
	jmp	9f

.Ltukar:
	lea	r13, [rip + tukaran]
1:	movzx	eax, word ptr [r13]
	test	eax, eax
	jz	9f
	cmp	eax, r12d
	je	2f
	add	r13, 16
	jmp	1b
2:	mov	A1, rbp
	mov	A2d, eax
	PANGGIL	player_have_slot
	movzx	r12d, ax
	movzx	eax, word ptr [r13 + slot_count]
	sub	r12d, eax
	js	9f
	mov	A1, rbp
	movzx	A2d, word ptr [r13 + 4]
	PANGGIL	player_room_for
	cmp	ax, [r13 + 4 + slot_count]
	jae	3f
	test	r12d, r12d
	jnz	9f
	mov	A1, rbp
	movzx	A2d, word ptr [r13 + 4]
	PANGGIL	player_have_slot
	test	ax, ax
	jnz	9f
3:	mov	eax, [r13]
	mov	ecx, eax
	and	eax, 0xffff0000
	neg	eax
	mov	ax, cx
	mov	A1, rbx
	mov	A2d, eax
	PANGGIL	change_backpack
	mov	A1, rbx
	mov	A2d, [r13 + 4]
	PANGGIL	change_backpack
	mov	A3d, [r13 + 12]
	test	A3d, A3d
	jz	9f
	movsxd	rax, dword ptr [r13 + 8]
	lea	A1, [rsp + 48]
	mov	[rsp + 40], A1
	lea	A2, [r13 + rax]
	call	t_buat
	mov	eax, [rbp + player_netid]
	mov	[rsp + 32], eax
	mov	A1, [rbx + ENetEvent_peer]
	lea	A2, [rip + var_tukar]
	lea	A3, [rsp + 32]
	or	A4d, -1
	call	b_var
	mov	A1, [rbx + ENetEvent_peer]
	lea	A2, [rsp + 48]
	xor	A3d, A3d
	xor	A4d, A4d
	PANGGIL	send_console_message
	lea	A1, [rsp + 48]
	call	t_hapus
9:	PULANG	88, 4
AKHIR b_item_activate

VAR var_pakai
	V_TEKS	"OnEquipNewItem"
	V_DARI	VIEW_INT32, 0
VAR_SELESAI
VAR var_tukar
	V_TEKS	"OnTalkBubble"
	V_DARI	VIEW_INT32, 0
	V_STR	1
	V_TETAP	VIEW_UINT32, 0
	V_TETAP	VIEW_UINT32, 1
VAR_SELESAI
	DATA_TETAP
	.p2align 2
.macro TUKAR dari, banyak, ke, jadi, pesan, panjang=0
1:	.short	\dari, \banyak, \ke, \jadi
	.long	\pesan - 1b, \panjang
.endm
tukaran:
	TUKAR	242, 100, 1796, 1, teks_padat, akhir_padat-teks_padat
	TUKAR	1796, 1, 242, 100, teks_pecah, akhir_pecah-teks_pecah
	TUKAR	1486, 100, 6802, 1, 1b
	TUKAR	6802, 1, 1486, 100, 1b
	.long	0
teks_padat: .ascii "You compressed 100 `2World Lock`` into a `2Diamond Lock``!"
akhir_padat:
teks_pecah: .ascii "You shattered a `2Diamond Lock`` into 100 `2World Lock``!"
akhir_pecah:
	.text
