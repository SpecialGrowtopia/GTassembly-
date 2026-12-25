#include "actions.inc"

FUNGSI is_alnum
	PROLOG_SELESAI
	AMBIL_SV1
	jmp	d_alnum
AKHIR is_alnum

#define EMBER 4096

FUNGSI account_name_of
	SIMPAN	rbx
	SIMPAN	rbp
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	96
	PROLOG_SELESAI
	mov	rbx, A1
	mov	ebp, A2d
	TEKS_KOSONG
	test	ebp, ebp
	jle	.Laccount_name_selesai
	mov	A1d, ebp
	PANGGIL	online_find_uid
	test	rax, rax
	jz	1f
	mov	rax, [rax + PEER_data]
	mov	A2, [rax + player_account_name]
	mov	A3, [rax + player_account_name + STR_panjang]
	jmp	3f
1:	mov	eax, ebp
	and	eax, EMBER - 1
	lea	r12, [rip + ember]
	lea	r12, [r12 + rax * 8]
	mov	rax, r12
2:	mov	rax, [rax]
	test	rax, rax
	jz	4f
	cmp	[rax + 8], ebp
	jne	2b
	lea	A2, [rax + 16]
	mov	A3d, [rax + 12]
3:	mov	A1, rbx
	PANGGIL	STRING_APPEND
	jmp	.Laccount_name_selesai
4:	mov	[rsp + 48], ebp
	lea	A1, [rsp + 48 + player_account_name]
	TEKS_KOSONG
	mov	A1, rbx
	lea	A2, [rsp + 48]
	lea	A3, [rip + kolom]
	lea	A4, [rip + kosong]
	ARG5	1
	PANGGIL	player_load_one
	cmp	qword ptr [rbx + STR_panjang], 0
	je	.Laccount_name_selesai
	cmp	dword ptr [rip + banyak], EMBER
	jb	7f
	lea	r13, [rip + ember]
	mov	r14d, EMBER
	and	dword ptr [rip + banyak], 0
5:	mov	A1, [r13]
	test	A1, A1
	jz	6f
	mov	rax, [A1]
	mov	[r13], rax
	PANGGIL	OPERATOR_DELETE
	jmp	5b
6:	add	r13, 8
	dec	r14d
	jnz	5b
7:	mov	A1, [rbx + STR_panjang]
	add	A1, 16
	PANGGIL	OPERATOR_NEW
	mov	A3, [rbx + STR_panjang]
	mov	[rax + 8], ebp
	mov	[rax + 12], A3d
	mov	A2, [r12]
	mov	[rax], A2
	mov	[r12], rax
	inc	dword ptr [rip + banyak]
	lea	A1, [rax + 16]
	mov	A2, [rbx]
	PANGGIL	memcpy
.Laccount_name_selesai:
	mov	rax, rbx
	LEPAS	96
	PULIH	r14
	PULIH	r13
	PULIH	r12
	PULIH	rbp
	PULIH	rbx
	ret
AKHIR account_name_of

FUNGSI username_of
	SIMPAN	rbx
	RUANG	48
	PROLOG_SELESAI
	mov	rbx, A1
	mov	[rsp + 32], A2d
	call	account_name_of
	cmp	qword ptr [rbx + STR_panjang], 0
	jne	1f
	mov	A1, rbx
	lea	A2, [rip + dihapus]
	lea	A3, [rsp + 32]
	call	t_susun
1:	mov	rax, rbx
	LEPAS	48
	PULIH	rbx
	ret
AKHIR username_of

RESEP sambungan
	TEKS_STR	0
	TEKS_STR	1
RESEP_SELESAI
RESEP dihapus
	TEKS	"deleted_user"
	ANGKA_I32	0
RESEP_SELESAI
A_STRING kolom, "growid"
A_STRING kosong, ""
	.lcomm	ember, EMBER * 8
	.lcomm	banyak, 4
