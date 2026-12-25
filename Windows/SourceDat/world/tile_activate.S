#include "tiles.inc"

#define MAIN_DOOR 0x0d
#define DOOR 2
#define PORTAL 0x1a
#define CHECKPOINT 0x1b
#define RATE_JOIN 5

FUNGSI b_tile_activate
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	144
	PROLOG_SELESAI
	mov	rbx, A1
	mov	r12, A2
	mov	rax, [A1 + ENetEvent_peer]
	mov	rbp, [rax + ENetPeer_data]
	mov	r13, [rbp + player_current_world]
	test	r13, r13
	jz	9f
	movq	xmm0, qword ptr [r12 + move_packet_punch]
	call	b_tile_of
	js	9f
	mov	[rsp + 32], eax
	lea	r14, [rax + rax * 4]
	add	r14, r14
	add	r14, [r13 + world_blocks]
	cmp	r14, [r13 + world_blocks + VEC_akhir]
	jae	9f
	mov	A1, rbp
	lea	A2, [r12 + move_packet_punch]
	PANGGIL	in_tile_reach
	test	al, al
	jz	9f

	mov	eax, [r12 + move_packet_netid]
	inc	eax
	cmp	eax, 1
	jbe	1f
	mov	eax, [rbp + player_netid]
	mov	[r12 + move_packet_netid], eax
1:	movzx	eax, byte ptr [r12 + move_packet_type]
	mov	[r12 + move_packet_type], eax
	movsx	rax, word ptr [r14 + tile_fg]
	call	b_item
	movzx	eax, byte ptr [rax + item_type]
	cmp	eax, MAIN_DOOR
	jne	1f
	mov	A1, rbx
	LETAK	A2, b_kosong
	xor	A3d, A3d
	PANGGIL	action_leave_world_to_menu
	jmp	8f
1:	mov	[rsp + 36], eax
	mov	A1, r13
	mov	A2, rbp
	lea	A3, [r12 + move_packet_punch]
	PANGGIL	collision_at_hand
	test	al, al
	jz	9f
	mov	eax, [rsp + 36]
	cmp	eax, CHECKPOINT
	je	.Lcheckpoint
	cmp	eax, DOOR
	je	2f
	cmp	eax, PORTAL
	jne	8f
2:	test	byte ptr [r14 + tile_state + 2], 0x10
	jz	3f
	mov	A1, r13
	mov	A2d, [rbp + player_user_id]
	lea	A3, [r12 + move_packet_punch]
	movzx	A4d, byte ptr [rbp + player_role]
	PANGGIL	world_can_break
	test	al, al
	jz	.Lterkunci

3:	lea	A1, [r13 + world_doors]
	mov	A2d, [rsp + 32]
	mov	A3d, J_PINTU
	call	b_data
	test	rax, rax
	jz	.Ltanpa_tujuan
	mov	r10, [rax + door_dest]
	mov	rcx, [rax + door_dest + STR_panjang]
	xor	eax, eax
	jmp	2f
1:	cmp	byte ptr [r10 + rax], ':'
	je	3f
	inc	rax
2:	cmp	rax, rcx
	jne	1b
3:	dec	rax
	cmp	rax, 24
	jae	.Ltanpa_tujuan
	inc	rax
	mov	[rsp + 48 + SV_teks], r10
	mov	[rsp + 48 + SV_panjang], rax
	lea	rcx, [rsp + 48]
	PANGGIL	is_alnum
	test	al, al
	jz	.Ltanpa_tujuan
	mov	A1, rbp
	mov	A2d, RATE_JOIN
	PANGGIL	rate_allows
	test	al, al
	jz	.Ltanpa_tujuan
	lea	A1, [rsp + 64]
	mov	A2, [rsp + 48 + SV_teks]
	mov	A3, [rsp + 48 + SV_panjang]
	call	t_buat
	mov	A1, rbx
	LETAK	A2, b_kosong
	mov	A3d, 1
	PANGGIL	action_leave_world_to_menu
	mov	A1, rbx
	LETAK	A2, b_kosong
	lea	A3, [rsp + 64]
	PANGGIL	action_join_world
	lea	A1, [rsp + 64]
	call	t_hapus
	jmp	8f

.Lterkunci:
	lea	A2, [rip + var_kamera_400]
	call	kirim
	lea	A2, [rip + var_beku_200]
	call	kirim_bernetid
	lea	A2, [rip + var_terkunci]
	call	kirim
	jmp	9f
.Ltanpa_tujuan:
	lea	A2, [rip + var_letak]
	call	kirim_bernetid
	lea	A2, [rip + var_kamera]
	call	kirim
	lea	A2, [rip + var_beku]
	call	kirim_bernetid
	jmp	8f

.Lcheckpoint:
	movq	xmm0, qword ptr [rbp + player_rest_pos]
	call	b_per32
	movq	qword ptr [rsp + 40], xmm0
	call	b_tile_of
	js	2f
	lea	r10, [rax + rax * 4]
	add	r10, r10
	add	r10, [r13 + world_blocks]
	movsx	rax, word ptr [r10 + tile_fg]
	call	b_item
	movzx	eax, byte ptr [rax + item_type]
	cmp	eax, MAIN_DOOR
	je	1f
	cmp	eax, CHECKPOINT
	jne	2f
	and	byte ptr [r10 + tile_state + 2], ~0x40
1:	mov	rax, [rsp + 40]
	call	siarkan
2:	movq	xmm0, qword ptr [r12 + move_packet_punch]
	mulps	xmm0, [rip + kali32]
	movq	qword ptr [rbp + player_rest_pos], xmm0
	or	byte ptr [r14 + tile_state + 2], 0x40
	mov	r10, r14
	mov	rax, [r12 + move_packet_punch]
	call	siarkan

8:	mov	A1, [rbx + ENetEvent_peer]
	mov	A2, r12
	PANGGIL	send_move_packet
9:	PULANG	144, 5
AKHIR b_tile_activate

LOKAL kirim_bernetid
	PROLOG_SELESAI
	mov	A4d, [rbp + player_netid]
	jmp	.Lkirim
AKHIR kirim_bernetid
LOKAL kirim
	PROLOG_SELESAI
	or	A4d, -1
.Lkirim:
	mov	A1, [rbx + ENetEvent_peer]
	mov	A3, rbp
	jmp	b_var
AKHIR kirim

LOKAL siarkan
	RUANG	104
	PROLOG_SELESAI
	PAKET_BARU rsp + 32
	mov	[rsp + 32 + move_packet_punch], rax
	movsx	eax, word ptr [r14 + tile_fg]
	mov	[rsp + 32 + move_packet_id], eax
	mov	A1, rbx
	lea	A2, [rsp + 32]
	mov	A3, r10
	mov	A4, r13
	PANGGIL	b_send_tile_update
	LEPAS	104
	ret
AKHIR siarkan

#define K_REST_POS (player_rest_pos/8)
#define K_NETID (player_netid/8)
VAR var_kamera_400, 400
	V_TEKS	"OnZoomCamera"
	V_TETAP	VIEW_FLOAT, 0x461c4000
	V_TETAP	VIEW_UINT32, 1000
VAR_SELESAI
VAR var_kamera
	V_TEKS	"OnZoomCamera"
	V_TETAP	VIEW_FLOAT, 0x461c4000
	V_TETAP	VIEW_UINT32, 1000
VAR_SELESAI
VAR var_beku_200, 200
	V_TEKS	"OnSetFreezeState"
	V_TETAP	VIEW_UINT32, 0
VAR_SELESAI
VAR var_beku
	V_TEKS	"OnSetFreezeState"
	V_TETAP	VIEW_UINT32, 0
VAR_SELESAI
VAR var_terkunci, 400
	V_TEKS	"OnTalkBubble"
	V_DARI	VIEW_INT32, K_NETID
	V_TEKS	"``The door is `4locked``!"
	V_TETAP	VIEW_UINT32, 1
VAR_SELESAI
VAR var_letak
	V_TEKS	"OnSetPos"
	V_DARI	VIEW_VECTOR2, K_REST_POS
VAR_SELESAI
	DATA_TETAP
	.p2align 4
kali32:	.float	32, 32, 0, 0
	.text
