#include "actions.inc"

LOKAL susun_gazette
	SIMPAN	rbx
	RUANG	192
	PROLOG_SELESAI
#define TEMPAT 32
#define SPANDUK 96
#define SALAM 128
	mov	rbx, A1
	mov	ecx, A2d
	mov	eax, A3d
	lea	r9, [rsp + TEMPAT]
	call	d_tanggal
	lea	A1, [rsp + SPANDUK]
	mov	[rsp + TEMPAT + 40], A1
	PANGGIL	holiday_banner
	lea	A1, [rsp + SALAM]
	mov	[rsp + TEMPAT + 48], A1
	PANGGIL	holiday_greeting
	mov	A1, rbx
	lea	A2, [rip + isi]
	lea	A3, [rsp + TEMPAT]
	call	t_susun
	lea	rbx, [rsp + SPANDUK]
2:	mov	A1, rbx
	call	t_hapus
	add	rbx, STR_UKURAN
	lea	rax, [rsp + SALAM + STR_UKURAN * 2]
	cmp	rbx, rax
	jne	2b
	LEPAS	192
	PULIH	rbx
	ret
AKHIR susun_gazette

FUNGSI send_request_gazette
	SIMPAN	rbx
	SIMPAN	rbp
	RUANG	104
	PROLOG_SELESAI
	mov	rbx, [A1 + ENetEvent_peer]
	lea	A1, [rsp + 32]
	PANGGIL	local_time_now
	mov	A3d, [rsp + 32 + 12]
	mov	A2d, [rsp + 32 + 16]
	mov	ebp, A2d
	shl	ebp, 5
	add	ebp, A3d
	shl	ebp, 8
	LETAK	rax, holiday_now
	movzx	eax, byte ptr [rax]
	add	ebp, eax
	lea	A1, [rip + dialog]
	cmp	ebp, [rip + dibuat_untuk]
	je	1f
	mov	qword ptr [A1 + STR_panjang], 0
	call	susun_gazette
	mov	[rip + dibuat_untuk], ebp
1:	mov	A1, rbx
	lea	A2, [rip + kirim]
	lea	A3, [rip + tempat]
	LEPAS	104
	PULIH	rbp
	PULIH	rbx
	jmp	d_kirim_dengan
AKHIR send_request_gazette

DAFTAR kirim
	ARG_TETAP "OnDialogRequest"
	ARG_STR 0
RESEP_SELESAI
RESEP isi
	TEKS	"set_default_color|`o\nadd_label_with_icon|big|`wThe AssemblyTopia Gazette``|left|5016|\nadd_spacer|small|\nadd_image_button|banner|"
	TEKS_STR	5
	TEKS	"|bannerlayout||\nadd_spacer|small|\nadd_textbox|`w"
	TEKS_DARI	0
	TEKS	" "
	ANGKA_I32	2
	TEKS_DARI	3
	TEKS	": "
	TEKS_STR	6
	TEKS	"||left|\nadd_spacer|small|\n"
	TEKS	"add_textbox|The sun is shining, the beaches are calling, and `2SummerFest`` is making waves once again! Dive into a season packed with sizzling adventures, sunny surprises, and fire-y rewards! As we head into Day 2 and beyond, it's time to "
	TEKS	"unlock some of the biggest highlights of the event!|left|\nadd_spacer|small|\n"
	TEKS	"add_textbox|The Phoenix has officially risen! For a limited time, a select group of classic `4Phoenix Items`` will make their grand comeback! Whether you missed them the first time or are looking to complete your fiery collection, now's "
	TEKS	"your chance to grab them while they're still around! Check the store for more info on how to get your hands on these rare treasures!|left|\nadd_spacer|small|\n"
	TEKS	"add_textbox|We're also adding `8Summer Artifact Chests`` with selected `2Gem Packs``! That's right, keep an eye out for bonus rewards when purchasing selected `2Gem Packs`` throughout the rest of the `2Summerfest``! You never know what "
	TEKS	"summer treat might come your way!|left|\nadd_spacer|small|\nadd_textbox|Visit our Social Media pages for more Content!|left|\nadd_spacer|small|\n"
	TEKS	"add_image_button|gazette_DiscordServer|interface/large/gazette/gazette_5columns_social_btn01.rttex|7imageslayout|https://discord.com/invite/zzWHgzaF7J|\nadd_layout_spacer|7imageslayout|\nadd_layout_spacer|7imageslayout|\n"
	TEKS	"add_layout_spacer|7imageslayout|\nadd_layout_spacer|7imageslayout|\nadd_layout_spacer|7imageslayout|\nadd_layout_spacer|7imageslayout|\nadd_spacer|small|\n"
	TEKS	"add_image_button|gazette_PrivacyPolicy|interface/large/gazette/gazette_3columns_policy_btn02.rttex|3imageslayout|https://www.ubisoft.com/en-us/privacy-policy|\n"
	TEKS	"add_image_button|gazette_GrowtopianCode|interface/large/gazette/gazette_3columns_policy_btn01.rttex|3imageslayout|https://support.ubi.com/en-us/growtopia-faqs/the-growtopian-code/|\n"
	TEKS	"add_image_button|gazette_TermsofUse|interface/large/gazette/gazette_3columns_policy_btn03.rttex|3imageslayout|https://legal.ubi.com/termsofuse/|\nadd_quick_exit|\nadd_spacer|small|\nend_dialog|gazette||OK|"
	TEKS	"\n"
RESEP_SELESAI
	.data
	.p2align 3
dialog:	.quad	dialog + STR_lokal, 0, 0, 0
tempat:	.quad	dialog
dibuat_untuk:
	.long	-1
	.text
