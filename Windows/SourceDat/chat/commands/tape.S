#include "actions.inc"

#define S_DUCT_TAPE 0x2000
#define SECONDS 600

FUNGSI duct_tape_put_on
	SIMPAN	rbx
	SIMPAN	rbp
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A1
	mov	rbp, [A1 + ENetPeer_data]
	or	dword ptr [rbp + player_state], S_DUCT_TAPE
	PANGGIL	ticks
	mov	[rbp + player_duct_taped_at], eax
	mov	A1, rbx
	LEPAS	40
	PULIH	rbp
	PULIH	rbx
	LOMPAT	send_set_clothing
AKHIR duct_tape_put_on

FUNGSI duct_tape_active
	SIMPAN	rbx
	SIMPAN	rbp
	RUANG	40
	PROLOG_SELESAI
	mov	rbp, [A1 + ENetPeer_data]
	xor	eax, eax
	test	dword ptr [rbp + player_state], S_DUCT_TAPE
	jz	1f
	mov	rbx, A1
	PANGGIL	ticks
	sub	eax, [rbp + player_duct_taped_at]
	cmp	eax, SECONDS
	mov	eax, 1
	jb	1f
	and	dword ptr [rbp + player_state], ~S_DUCT_TAPE
	xor	eax, eax
	cmp	dword ptr [rbp + player_netid], 0
	je	1f
	mov	A1, rbx
	PANGGIL	send_set_clothing
	xor	eax, eax
1:	LEPAS	40
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR duct_tape_active

FUNGSI duct_tape_muffle
	SIMPAN	rbx
	SIMPAN	rbp
	RUANG	40
	PROLOG_SELESAI
	mov	rbx, A2
	call	duct_tape_active
	test	al, al
	jz	3f
	mov	rbp, [rbx + STR_panjang]
	mov	rbx, [rbx]
	add	rbp, rbx
1:	cmp	rbx, rbp
	je	3f
	cmp	byte ptr [rbx], ' '
	je	2f
	mov	A1d, 1
	mov	A2d, 3
	PANGGIL	random_range
	cmp	eax, 1
	setne	al
	imul	eax, eax, 'f' - 'm'
	add	al, 'm'
	mov	[rbx], al
2:	inc	rbx
	jmp	1b
3:	LEPAS	40
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR duct_tape_muffle
