#include "actions.inc"

#define BLAST 1402
#define C_EVENT 0
#define C_WORLD 8
#define C_NAMA 16
#define C_JADI 24
#define C_GAGAL 25
#define NAMA 48
#define KONTEKS 80
MASUK create_world_blast, 112, r12
	mov	r12, A2
	JAGA_PEMAIN
	cmp	dword ptr [rbp + player_netid], 0
	je	9f
	ISIAN	r12, "id"
	call	d_int
	cmp	ecx, BLAST
	jne	9f
	mov	A1, rbp
	mov	A2d, BLAST
	call	check_owned
	test	eax, eax
	jz	9f
	ISIAN	r12, "name"
	lea	rcx, [rdx - 1]
	cmp	rcx, 24
	jae	9f
	lea	rcx, [rsp + NAMA]
	call	d_buat
	AMBIL_STR rax
	call	d_besar
	AMBIL_STR rsp, NAMA
	KUNCI	r11, "EXIT"
	call	d_sama
	je	8f
	call	d_alnum
	jz	8f
	AMBIL_STR rsp, NAMA
	KE_SV1	32
	PANGGIL	find_world
	test	rax, rax
	jnz	8f
	lea	A1, [rsp + NAMA]
	PANGGIL	world_exists
	test	al, al
	jnz	8f
	mov	[rsp + KONTEKS + C_EVENT], rbx
	lea	rax, [rsp + NAMA]
	mov	[rsp + KONTEKS + C_NAMA], rax
	xor	eax, eax
	mov	[rsp + KONTEKS + C_WORLD], rax
	mov	[rsp + KONTEKS + C_JADI], ax
	lea	rax, [rsp + KONTEKS]
	COBA	buat, rax, gagal
	cmp	byte ptr [rsp + KONTEKS + C_GAGAL], 0
	jne	8f
	PAMIT
	mov	A1, rbx
	KOSONG	A2
	lea	A3, [rsp + NAMA]
	PANGGIL	JOIN_REQUEST
8:	HAPUS	NAMA
KELUAR create_world_blast, 112, r12

LOKAL buat
	SIMPAN	rbx
	RUANG	32
	PROLOG_SELESAI
	mov	rbx, A1
	mov	A1d, world_UKURAN
	PANGGIL	OPERATOR_NEW
	mov	[rbx + C_WORLD], rax
	mov	A1, rax
	mov	A2, [rbx + C_NAMA]
	PANGGIL	world_init_2
	mov	byte ptr [rbx + C_JADI], 1
	mov	A1, [rbx + C_WORLD]
	PANGGIL	world_blast_thermonuclear
	mov	A1, [rbx + C_EVENT]
	mov	A2d, BLAST | -1 << 16
	PANGGIL	UBAH_TAS
	lea	A1, [rbx + C_WORLD]
	PANGGIL	world_store_put
	call	bereskan
	LEPAS	32
	PULIH	rbx
	ret
AKHIR buat
LOKAL bereskan
	RUANG	40
	PROLOG_SELESAI
	mov	A1, [rbx + C_WORLD]
	test	A1, A1
	jz	2f
	cmp	byte ptr [rbx + C_JADI], 0
	je	1f
	PANGGIL	world_destroy
1:	mov	A1, [rbx + C_WORLD]
	PANGGIL	OPERATOR_DELETE
2:	LEPAS	40
	ret
AKHIR bereskan
LOKAL gagal
	SIMPAN	rbx
	RUANG	48
	PROLOG_SELESAI
	mov	rbx, A1
	mov	[T(1)], A2
	call	bereskan
	mov	byte ptr [rbx + C_GAGAL], 1
	mov	rbx, [rbx + C_EVENT]
	mov	rax, [T(1)]
	call	d_panjang
	mov	[T(0)], rdx
	KIRIM	.Lsebab
	LEPAS	48
	PULIH	rbx
	ret
AKHIR gagal
KONSOL .Lsebab
	TEKS_DARI 0
RESEP_SELESAI
