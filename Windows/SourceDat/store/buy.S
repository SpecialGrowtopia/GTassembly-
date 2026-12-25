#include "actions.inc"

#define GROWTOKEN 1486
#define BACKPACK_ICON 9412
#define MAX_UPGRADES 38
#define TOKEN_TAB 5
#define STACK_MAX 200
#define SEED 0x13
#define CLOTHING 0x14
#define TOKO_UKURAN 168

#define TEKS_ISI 184
#define PILIHAN 216
MASUK BUY, 248, r12, r13, r14, r15
	mov	rax, [r8 + SV_teks]
	mov	r8, [r8 + SV_panjang]
	mov	[T(4)], r8
	mov	[T(5)], rax
	mov	r12, A2
	JAGA_PEMAIN
	ISIAN	r12, "item"
	test	rdx, rdx
	jz	9f
	mov	r12, rax
	mov	r13, rdx
	KUNCI	r11, "main"
	call	d_sama
	jne	1f
	mov	A1, rbx
	KOSONG	A2
	call	action_store
	jmp	9f
1:	mov	eax, [rbp + player_slot_size]
	sub	eax, 16
	cdq
	mov	ecx, 10
	idiv	ecx
	xor	edx, edx
	cmp	eax, MAX_UPGRADES
	setge	dl
	mov	[T(6)], edx
	imul	eax, eax
	inc	eax
	imul	eax, eax, 100
	dec	edx
	and	eax, edx
	mov	[T(0)], rax
	mov	rax, r12
	mov	rdx, r13
	lea	r11, [rip + .Ltab]
	xor	r14d, r14d
2:	inc	r14d
	call	d_sama
	movzx	ecx, byte ptr [r11]
	lea	r11, [r11 + rcx + 1]
	je	tab
	movzx	ecx, byte ptr [r11]
	lea	r11, [r11 + rcx + 1]
	cmp	byte ptr [r11], 0
	jne	2b
	LETAK	r15, product_list
	mov	r14, [r15]
3:	cmp	r14, [r15 + VEC_akhir]
	je	8f
	lea	r11, [r14 + 8 + product_btn]
	add	r14, TOKO_UKURAN
	call	d_sama_teks
	jne	3b
	sub	r14, product_UKURAN
	lea	rcx, [r14 + product_name]
	mov	[T(2)], rcx
	KUNCI	r11, "upgrade_backpack"
	call	d_sama
	jne	4f
	cmp	dword ptr [T(6)], 0
	je	5f
	KIRIM	.Lsudah_habis
	jmp	9f
8:	KIRIM	.Lbelum_ada
	jmp	9f
4:	movsxd	rax, dword ptr [r14 + product_cost]
	mov	[T(0)], rax
5:	mov	rax, [rbp + player_gems]
	xor	r15d, r15d
	cmp	word ptr [r14 - 8], TOKEN_TAB
	jne	6f
	inc	r15d
	mov	rax, [T(0)]
	cqo
	xor	rax, rdx
	sub	rax, rdx
	mov	[T(0)], rax
	mov	A1, rbp
	mov	A2d, GROWTOKEN
	call	check_owned
	cdqe
6:	sub	rax, [T(0)]
	mov	[T(1)], rax
	jge	7f
	neg	rax
	mov	[T(1)], rax
	lea	A2, [rip + .Lkurang_gem]
	test	r15d, r15d
	jz	6f
	lea	A2, [rip + .Lkurang_token]
6:	call	d_kirim
	jmp	9f

7:	mov	rax, [rip + tas]
	mov	[rip + tas + VEC_akhir], rax
	mov	rax, [rip + calon]
	mov	[rip + calon + VEC_akhir], rax
	mov	r12, [r14 + product_items]
1:	cmp	r12, [r14 + product_items + VEC_akhir]
	je	2f
	mov	r13d, [r12]
	call	tambah
	add	r12, 4
	jmp	1b
2:	mov	rax, [r14 + product_btn]
	mov	rdx, [r14 + product_btn + STR_panjang]
	lea	r11, [rip + .Lundian]
3:	call	d_sama
	movzx	ecx, byte ptr [r11]
	lea	r11, [r11 + rcx + 1]
	je	4f
	add	r11, 6
	cmp	byte ptr [r11], 0
	jne	3b
	xor	r13d, r13d
	lea	rax, [rip + tas]
	jmp	5f
4:	mov	r12, r11
	call	isi_calon
	movzx	r13d, byte ptr [r12]
	lea	rax, [rip + calon]
5:	mov	rcx, [rax]
	cmp	rcx, [rax + VEC_akhir]
	je	8b
	call	muat
	test	eax, eax
	jnz	9f
	mov	r12d, r13d
1:	dec	r12d
	js	2f
	xor	A1d, A1d
	mov	A2, [rip + calon + VEC_akhir]
	sub	A2, [rip + calon]
	shr	A2, 1
	PANGGIL	random_range
	cdqe
	mov	rcx, [rip + calon]
	movzx	r13d, word ptr [rcx + rax * 2]
	or	r13d, 1 << 16
	call	tambah
	jmp	1b
2:	mov	rax, [T(0)]
	test	r15d, r15d
	jnz	3f
	sub	[rbp + player_gems], rax
	jmp	4f
3:	neg	eax
	shl	eax, 16
	or	eax, GROWTOKEN
	mov	A1, rbx
	mov	A2d, eax
	PANGGIL	UBAH_TAS
4:	lea	rax, [rsp + TEKS_ISI + STR_lokal]
	mov	[rsp + TEKS_ISI], rax
	mov	qword ptr [rsp + TEKS_ISI + STR_panjang], 0
	mov	r12, [rip + tas]
5:	mov	r13d, [r12]
	mov	A1, rbx
	cmp	r13w, BACKPACK_ICON
	jne	6f
	add	dword ptr [rbp + player_slot_size], 10
	PANGGIL	send_inventory_state
	jmp	7f
6:	mov	A2d, r13d
	PANGGIL	UBAH_TAS
7:	movsx	rax, r13w
	call	a_item
	mov	[T(3)], rax
	lea	A2, [rip + .Lnama]
	call	susun
	add	r12, 4
	cmp	r12, [rip + tas + VEC_akhir]
	jne	5b
	lea	rax, [rsp + TEKS_ISI]
	mov	[T(3)], rax
	lea	A2, [rip + .Lterbeli_gem]
	test	r15d, r15d
	jz	8f
	lea	A2, [rip + .Lterbeli_token]
8:	call	d_kirim
	HAPUS	TEKS_ISI
	mov	byte ptr [rbp + player_dirty], 1
	mov	A1, rbp
	PANGGIL	player_save_all
	test	r15d, r15d
	jnz	9f
	mov	A1, rbx
	PANGGIL	send_set_bux
	jmp	9f

tab:	movzx	ecx, byte ptr [r11]
	inc	r11
	mov	[T(2)], rcx
	mov	[T(3)], r11
	mov	ecx, 5
1:	xor	eax, eax
	cmp	ecx, r14d
	sete	al
	add	eax, '0'
	mov	[T(6) + rcx * 8], eax
	dec	ecx
	jnz	1b
	mov	A1, rbp
	mov	A2d, GROWTOKEN
	call	check_owned
	mov	[T(1)], eax
	lea	rax, [rsp + TEKS_ISI + STR_lokal]
	mov	[rsp + TEKS_ISI], rax
	mov	qword ptr [rsp + TEKS_ISI + STR_panjang], 0
	lea	A2, [rip + .Ljudul]
	cmp	r14d, TOKEN_TAB
	jne	2f
	lea	A2, [rip + .Ljudul_token]
2:	call	susun
	lea	A2, [rip + .Ltab_toko]
	call	susun
	LETAK	r13, product_list
	mov	r12, [r13]
3:	cmp	r12, [r13 + VEC_akhir]
	je	6f
	cmp	r14w, [r12]
	jne	5f
	lea	rcx, [T(12)]
	lea	rax, [r12 + 8]
	mov	[rcx], rax
	add	rax, 32
	mov	[rcx + 8], rax
	add	rax, 32
	mov	[rcx + 16], rax
	add	rax, 32
	mov	[rcx + 24], rax
	mov	al, [r12 + 8 + product_tex1]
	mov	[rcx + 32], al
	mov	al, [r12 + 8 + product_tex2]
	mov	[rcx + 40], al
	mov	eax, [r12 + 8 + product_cost]
	mov	[rcx + 48], eax
	mov	rax, [r12 + 8 + product_btn]
	mov	rdx, [r12 + 8 + product_btn + STR_panjang]
	KUNCI	r11, "upgrade_backpack"
	call	d_sama
	jne	4f
	cmp	dword ptr [T(6)], 0
	jne	5f
	mov	eax, [T(0)]
	mov	[T(18)], eax
4:	lea	A2, [rip + .Ltombol]
	call	susun
5:	add	r12, TOKO_UKURAN
	jmp	3b
6:	mov	rdx, [T(4)]
	test	rdx, rdx
	jz	7f
	mov	rax, [T(5)]
	lea	rcx, [rsp + PILIHAN]
	mov	[T(2)], rcx
	mov	r8d, 64
	call	d_bersih
	lea	A2, [rip + .Lpilih]
	call	susun
	HAPUS	PILIHAN
7:	lea	rax, [rsp + TEKS_ISI]
	mov	[T(0)], rax
	KIRIM	.Ltoko
	HAPUS	TEKS_ISI
KELUAR BUY, 248, r12, r13, r14, r15

LOKAL susun
	PROLOG_SELESAI
	lea	A1, [rsp + 8 + TEKS_ISI]
	lea	A3, [rsp + 8 + 32]
	jmp	t_susun
AKHIR susun
LOKAL tambah
	RUANG	40
	PROLOG_SELESAI
	lea	A1, [rip + tas]
	mov	A2d, 4
	call	t_ruang
	mov	[rax], r13d
	LEPAS	40
	ret
AKHIR tambah

LOKAL isi_calon
	SIMPAN	r13
	SIMPAN	r14
	SIMPAN	r15
	RUANG	32
	PROLOG_SELESAI
	cmp	byte ptr [r12 + 1], 0
	jne	2f
	mov	r13d, 11 | 10 << 16
	call	tambah
	lea	r14, [rip + .Lsplice]
	lea	r15, [r14 + 18]
1:	movzx	r13d, word ptr [r14]
	call	coba_calon
	add	r14, 2
	cmp	r14, r15
	jne	1b
	jmp	5f
2:	LETAK	r15, item_table
	mov	r14, [r15]
3:	cmp	r14, [r15 + VEC_akhir]
	je	5f
	mov	al, [r14 + item_type]
	cmp	al, [r12 + 1]
	jne	4f
	mov	ax, [r14 + item_rarity]
	cmp	ax, [r12 + 2]
	jl	4f
	cmp	ax, [r12 + 4]
	jg	4f
	movzx	r13d, word ptr [r14 + item_id]
	call	coba_calon
4:	add	r14, item_UKURAN
	jmp	3b
5:	LEPAS	32
	PULIH	r15
	PULIH	r14
	PULIH	r13
	ret
AKHIR isi_calon
LOKAL coba_calon
	RUANG	40
	PROLOG_SELESAI
	mov	A1, rbp
	movsx	A2d, r13w
	call	check_owned
	movzx	ecx, byte ptr [r12]
	add	eax, ecx
	cmp	eax, STACK_MAX
	jg	1f
	lea	A1, [rip + calon]
	mov	A2d, 2
	call	t_ruang
	mov	[rax], r13w
1:	LEPAS	40
	ret
AKHIR coba_calon

LOKAL muat
	SIMPAN	r12
	SIMPAN	r13
	SIMPAN	r14
	RUANG	48
	PROLOG_SELESAI
	xor	r14d, r14d
	mov	r12, [rip + tas]
1:	cmp	r12, [rip + tas + VEC_akhir]
	je	5f
	movsx	A2d, word ptr [r12]
	cmp	A2d, BACKPACK_ICON
	je	4f
	mov	r10, [rip + tas]
	xor	r11d, r11d
2:	cmp	A2w, [r10]
	jne	3f
	cmp	r10, r12
	jb	4f
	add	r11w, [r10 + 2]
3:	add	r10, 4
	cmp	r10, [rip + tas + VEC_akhir]
	jne	2b
	movsx	r11d, r11w
	mov	[T(1)], r11d
	mov	A1, rbp
	call	check_owned
	mov	ecx, [T(1)]
	add	ecx, eax
	cmp	ecx, STACK_MAX
	jg	7f
	cmp	eax, 1
	adc	r14d, 0
4:	add	r12, 4
	jmp	1b
5:	mov	r12, [rip + calon]
6:	cmp	r12, [rip + calon + VEC_akhir]
	je	8f
	movsx	A2d, word ptr [r12]
	add	r12, 2
	mov	A1, rbp
	call	check_owned
	test	eax, eax
	jnz	6b
	dec	r13d
	js	8f
	inc	r14d
	jmp	6b
7:	movsx	rax, word ptr [r12]
	call	a_item
	mov	[T(0)], rax
	KIRIM	.Lpenuh
	jmp	7f
8:	mov	A1, rbp
	call	check_free_slots
	cmp	r14d, eax
	mov	eax, 0
	jle	8f
	mov	[T(0)], r14d
	KIRIM	.Lsempit
7:	mov	eax, 1
8:	LEPAS	48
	PULIH	r14
	PULIH	r13
	PULIH	r12
	ret
AKHIR muat

	.bss
	.p2align 3
tas:	.zero	24
calon:	.zero	24
	.section TETAP
.macro UNDI btn, picks, tipe, min, max
	.byte	78f - 77f
77:	.ascii	"\btn"
78:	.byte	\picks, \tipe
	.short	\min, \max
.endm
.Lundian:
	UNDI	"basic_splice", 10, 0, 0, 0
	UNDI	"rare_seed", 5, SEED, 13, 60
	UNDI	"clothes_pack", 3, CLOTHING, -32768, 10
	UNDI	"rare_clothes_pack", 3, CLOTHING, 11, 60
	.byte	0
.Lsplice:
	.short	3567, 2793, 57, 13, 17, 21, 101, 381, 1139
.macro JUDUL tab, isi
	.byte	78f - 77f
77:	.ascii	"\tab"
78:	.byte	80f - 79f
79:	.ascii	"\isi"
80:
.endm
.Ltab:	JUDUL	"locks", "Locks And Stuff!"
	JUDUL	"itempack", "Item Packs!"
	JUDUL	"bigitems", "Awesome Items!"
	JUDUL	"weather", "Weather Machines!"
	JUDUL	"token", ""
	.byte	0
	.text

.macro HASIL nama
DAFTAR \nama
	ARG_TETAP "OnStorePurchaseResult"
	ARG_SUSUN 97f
RESEP_SELESAI
RESEP 97
.endm
HASIL .Lbelum_ada
	TEKS "That isn't available right now."
RESEP_SELESAI
HASIL .Lsudah_habis
	TEKS "Your backpack can't be upgraded any further!"
RESEP_SELESAI
HASIL .Lkurang_gem
	TEKS "You can't afford `0"
	TEKS_STR 2
	TEKS "``!  You're `$"
	ANGKA_I64 1
	TEKS "`` Gems short."
RESEP_SELESAI
HASIL .Lkurang_token
	TEKS "You can't afford `0"
	TEKS_STR 2
	TEKS "``!  You're `$"
	ANGKA_I64 1
	TEKS "`` `2Growtokens`` short."
RESEP_SELESAI
HASIL .Lpenuh
	TEKS "You can't carry any more `0"
	TEKS_SV 0
	TEKS "``!"
RESEP_SELESAI
HASIL .Lsempit
	TEKS "You need `0"
	ANGKA_I32 0
	TEKS "`` free slots in your backpack to buy that!"
RESEP_SELESAI
.macro TERBELI nama, mata_uang
HASIL \nama
	TEKS "You've purchased `0"
	TEKS_STR 2
	TEKS "`` for `$"
	ANGKA_I64 0
	TEKS "`` \mata_uang\().\nYou have `$"
	ANGKA_I64 1
	TEKS "`` \mata_uang left.\n\n`5Received: ```0"
	TEKS_STR 3
	TEKS "``"
RESEP_SELESAI
.endm
TERBELI .Lterbeli_gem, "Gems"
TERBELI .Lterbeli_token, "`2Growtokens``"
RESEP .Lnama
	TEKS_SV 3
	TEKS ", "
RESEP_SELESAI

DAFTAR .Ltoko
	ARG_TETAP "OnStoreRequest"
	ARG_STR 0
RESEP_SELESAI
RESEP .Ljudul
	TEKS "set_description_text|`2"
	TEKS_DARI 2
	TEKS "``  Select the item you'd like more info on, or BACK to go back.\n"
RESEP_SELESAI
RESEP .Ljudul_token
	TEKS "set_description_text|`2Spend your Growtokens!`` (You have `5"
	ANGKA_I32 1
	TEKS "``) You earn Growtokens from Crazy Jim and Sales-Man. Select the item you'd like more info on, or BACK to go back.\n"
RESEP_SELESAI
#define EKOR "|0|0||||-1|-1|||0|0|CustomParams:|\n"
.macro TAB_TOKO kunci, nama, terpilih, nomor, ket
	TEKS "add_tab_button|\kunci\()_menu|\nama|interface/large/btn_shop.rttex|\ket|"
	HURUF \terpilih
	TEKS "|\nomor", EKOR
.endm
RESEP .Ltab_toko
	TEKS "enable_tabs|1\nadd_tab_button|main_menu|Home|interface/large/btn_shop.rttex||0|0", EKOR
	TAB_TOKO locks, "Locks And Stuff", 7, 1
	TAB_TOKO itempack, "Item Packs", 8, 3
	TAB_TOKO bigitems, "Awesome Items", 9, 4
	TAB_TOKO weather, "Weather Machines", 10, 5, "Tired of the same sunny sky?  We offer alternatives within..."
	TAB_TOKO token, "Growtoken Items", 11, 2
RESEP_SELESAI
RESEP .Ltombol
	TEKS "add_button|"
	TEKS_STR 12
	TEKS "|"
	TEKS_STR 13
	TEKS "|"
	TEKS_STR 14
	TEKS "|"
	TEKS_STR 15
	TEKS "|"
	HURUF 16
	TEKS "|"
	HURUF 17
	TEKS "|"
	ANGKA_I32 18
	TEKS "|0|||-1|-1||-1|-1||1||||||0|0|CustomParams:|\n"
RESEP_SELESAI
RESEP .Lpilih
	TEKS "select_item|"
	TEKS_STR 2
	TEKS "\n"
RESEP_SELESAI
