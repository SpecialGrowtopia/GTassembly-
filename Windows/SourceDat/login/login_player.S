#include "actions.inc"

	.section TETAP
.Llarangan:
	.ascii	"cc.cz.madkite.freedom org.aqua.gg idv.aqua.bulldog com.cih.gamecih2 com.cih.gamecih com.cih.game_cih cn.maocai.gamekiller com.gmd.speedtime org.dax.attack com.x0.strai.frep com.x0.strai.free org.cheatengine.cegui org.sbtools.gamehack com.skgames.traffikrider org.sbtoods.gamehaca com.skype.ralder org.cheatengine.cegui.xx.multi1458919170111 com.prohiro.macro me.autotouch.autotouch com.cygery.repetit"
	.ascii	"ouch.free com.cygery.repetitouch.pro com.proziro.zacro com.slash.gamebuster"
.set PANJANG_LARANGAN, . - .Llarangan
	.text
.macro MEDAN kunci
	KUNCI	r11, "\kunci"
	call	d_medan
.endm
#define NEGARA 96
#define BENTUK 96
MASUK action_login_player, 168, r12, r13
	mov	r12, A2
	mov	rbp, [rbx + ENetEvent_peer]
	mov	rbp, [rbp + ENetPeer_data]
	cmp	byte ptr [rbp + player_logged_in], 0
	jne	9f
	mov	A1, rbp
	PANGGIL	auth_is_busy
	test	al, al
	jnz	9f
	AMBIL_STR r12
	add	rdx, rax
	xor	ecx, ecx
1:	cmp	rax, rdx
	je	2f
	inc	rax
	cmp	byte ptr [rax - 1], '|'
	jne	1b
	inc	ecx
	jmp	1b
2:	cmp	ecx, 9
	jae	3f
	mov	A1, [rbx + ENetEvent_peer]
	xor	A2d, A2d
	PANGGIL	enet_peer_disconnect_later
	jmp	9f
3:	MEDAN	"protocol"
	KE_SV1	32
	PANGGIL	auth_to_positive
	test	eax, eax
	jz	9f
	MEDAN	"country"
	KE_SV2	32
	lea	A1, [rsp + NEGARA]
	PANGGIL	auth_clean_country
	lea	A1, [rbp + player_country]
	lea	A2, [rsp + NEGARA]
	PANGGIL	_ZNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEE4swapERS4_
	HAPUS	NEGARA
	MEDAN	"game_version"
	KE_SV1	32
	PANGGIL	auth_to_version
	movss	[rbp + player_game_version], xmm0
	MEDAN	"user"
	KE_SV1	32
	PANGGIL	auth_to_positive
	mov	r13d, eax
	test	eax, eax
	jz	4f
	MEDAN	"UUIDToken"
	mov	[rsp + 48], rdx
	mov	[rsp + 56], rax
	MEDAN	"token"
	mov	[rsp + 32], rdx
	mov	[rsp + 40], rax
	lea	r9, [rsp + 32]
	lea	r8, [rsp + 48]
	mov	edx, r13d
	mov	rcx, [rbx + ENetEvent_peer]
	PANGGIL	auth_redeem_ticket
	test	al, al
	jz	4f
	mov	A1, rbx
	mov	A2d, r13d
	call	terima
	jmp	9f
4:	MEDAN	"tankIDName"
	test	rdx, rdx
	jz	5f
	lea	rcx, [rsp + BENTUK]
	call	d_buat
	MEDAN	"tankIDPass"
	mov	[rsp + 48], rax
	mov	r13, rdx
	test	rdx, rdx
	jz	6f
	mov	A1, rdx
	PANGGIL	OPERATOR_NEW
	mov	[rsp + BENTUK + auth_login_form_password], rax
	mov	A1, rax
	mov	A2, [rsp + 48]
	mov	A3, r13
	add	rax, r13
	mov	[rsp + BENTUK + auth_login_form_password + VEC_akhir], rax
	mov	[rsp + BENTUK + auth_login_form_password + VEC_ujung], rax
	PANGGIL	memcpy
	mov	byte ptr [rsp + BENTUK + auth_login_form_registering], 0
	mov	A1, rbx
	lea	A2, [rsp + BENTUK]
	lea	A3, [rip + sesudah_password]
	PANGGIL	auth_login
	lea	A1, [rsp + BENTUK + auth_login_form_password]
	PANGGIL	auth_secret_destroy
	HAPUS	BENTUK
	jmp	9f
6:	HAPUS	BENTUK
5:	call	tolak
KELUAR action_login_player, 168, r12, r13

LOKAL tolak
	RUANG	40
	PROLOG_SELESAI
	mov	A1, [rbx + ENetEvent_peer]
	KOSONG	A2
	PANGGIL	auth_refuse
	LEPAS	40
	ret
AKHIR tolak

LOKAL sesudah_password
	PROLOG_SELESAI
	mov	eax, [A2 + auth_login_result_uid]
	test	eax, eax
	jle	1f
	mov	A2d, eax
	jmp	terima
1:	mov	A1, [A1 + ENetEvent_peer]
	add	A2, auth_login_result_reason
	LOMPAT	auth_refuse
AKHIR sesudah_password

#define SESI_LAMA 72

MASUK_LOKAL terima, 104, r12, r13
	mov	r12d, A2d
	mov	rbp, [rbx + ENetEvent_peer]
	mov	rbp, [rbp + ENetPeer_data]
	mov	A1d, A2d
	PANGGIL	online_find_session
	mov	r13, rax
	test	rax, rax
	jz	1f
	xor	r13d, r13d
	cmp	rax, [rbx + ENetEvent_peer]
	je	1f
	mov	r13, rax
	mov	A1, rax
	KOSONG	A2
	PANGGIL	CANCEL_TRADE
	xorps	xmm0, xmm0
	movups	[rsp + SESI_LAMA], xmm0
	movups	[rsp + SESI_LAMA + 16], xmm0
	mov	[rsp + SESI_LAMA + ENetEvent_peer], r13
	lea	A1, [rsp + SESI_LAMA]
	call	d_pamit
	mov	A1, [r13 + ENetPeer_data]
	PANGGIL	player_save_all
	mov	A1, r13
	PANGGIL	online_displace
	mov	A1, r13
	xor	A2d, A2d
	PANGGIL	enet_peer_disconnect_later
1:	mov	A1, rbp
	mov	A2d, r12d
	PANGGIL	player_load_by_uid
	test	al, al
	jnz	2f
	call	tolak
	jmp	9f
2:	test	r13, r13
	setne	[rbp + player_kicked_existing]
	mov	A1, [rbx + ENetEvent_peer]
	PANGGIL	online_login
	KIRIM	.Lgdpr
	lea	A1, [rsp + SESI_LAMA]
	PANGGIL	game_theme_string
	lea	rax, [rsp + SESI_LAMA]
	mov	[T(0)], rax
	LETAK	rax, holiday_now
	movzx	eax, byte ptr [rax]
	mov	[T(1)], eax
	LETAK	rax, items_message_hash
	mov	eax, [rax]
	mov	[T(2)], eax
	mov	qword ptr [T(3)], PANJANG_LARANGAN
	lea	rax, [rip + .Llarangan]
	mov	[T(4)], rax
	KIRIM	.Lterima
	HAPUS	SESI_LAMA
KELUAR terima, 104, r12, r13

DAFTAR .Lgdpr
	ARG_TETAP "OnOverrideGDPRFromServer"
	ARG_TETAP_I32 18
	ARG_TETAP_I32 1
	ARG_TETAP_I32 0
	ARG_TETAP_I32 1
RESEP_SELESAI
DAFTAR .Lterima
	ARG_TETAP "OnSuperMainStartAcceptLogonHrdxs47254722215a"
	ARG_U32 2
	ARG_TETAP "ubistatic-a.akamaihd.net"
	ARG_TETAP "0098/181220260/cache/"
	ARG_SV 3
	ARG_SUSUN .Lsetelan
RESEP_SELESAI
RESEP .Lsetelan
	TEKS "proto=230|choosemusic=audio/mp3/about_theme.mp3|active_holiday="
	ANGKA_U8 1
	TEKS "|wing_week_day=0|ubi_week_day=0|server_tick=0|game_theme="
	TEKS_STR 0
	TEKS "|clash_active=0|drop_lavacheck_faster=1|isPayingUser=1|usingStoreNavigation=1|enableInventoryTab=1|bigBackpack=1|seed_diary_hash=3856714732|m_clientBits=|eventButtons={\"EventButtonData\":[{\"active\":false,\"buttonAction\":\"eventmenu\",\"buttonTem"
	TEKS "plate\":\"BaseEventButton\",\"counter\":0,\"counterMax\":0,\"itemIdIcon\":6244,\"name\":\"ClashEventButton\",\"order\":9,\"rcssClass\":\"clash-event\",\"text\":\"\"},{\"active\":false,\"buttonAction\":\"dailychallengemenu\",\"buttonTemplate\":\"BaseEventButton\",\"counter\":"
	TEKS "0,\"counterMax\":0,\"itemIdIcon\":23,\"name\":\"DailyChallenge\",\"order\":10,\"rcssClass\":\"daily_challenge\",\"text\":\"\"},{\"active\":false,\"buttonAction\":\"openPiggyBank\",\"buttonTemplate\":\"BaseEventButton\",\"counter\":0,\"counterMax\":0,\"name\":\"PiggyBankButto"
	TEKS "n\",\"order\":20,\"rcssClass\":\"piggybank\",\"text\":\"\"},{\"active\":false,\"buttonAction\":\"showdungeonsui\",\"buttonTemplate\":\"DungeonEventButton\",\"counter\":0,\"counterMax\":20,\"name\":\"ScrollsPurchaseButton\",\"order\":30,\"rcssClass\":\"scrollbank\",\"text\":\"\"}"
	TEKS ",{\"active\":false,\"buttonAction\":\"show_mailbox_ui\",\"buttonTemplate\":\"BaseEventButton\",\"counter\":0,\"counterMax\":0,\"name\":\"MailboxButton\",\"order\":30,\"rcssClass\":\"mailbox\",\"text\":\"\"},{\"active\":false,\"buttonAction\":\"show_auction_ui\",\"buttonTempl"
	TEKS "ate\":\"BaseEventButton\",\"counter\":0,\"counterMax\":0,\"name\":\"AuctionButton\",\"order\":30,\"rcssClass\":\"auction\",\"text\":\"\"},{\"active\":false,\"buttonTemplate\":\"ActiveAuctionEventButton\",\"counter\":0,\"counterMax\":20,\"name\":\"ActiveAuctionButton\",\"order"
	TEKS "\":30,\"rcssClass\":\"activeauction\",\"text\":\"\"},{\"active\":false,\"buttonAction\":\"eventmenu\",\"buttonTemplate\":\"BaseEventButton\",\"counter\":0,\"counterMax\":0,\"itemIdIcon\":6244,\"name\":\"ClashEventButton\",\"order\":21,\"rcssClass\":\"clash-event\",\"text\":\"\"}"
	TEKS ",{\"active\":false,\"buttonAction\":\"show_bingo_ui\",\"buttonTemplate\":\"BaseEventButton\",\"counter\":0,\"counterMax\":0,\"name\":\"WinterBingoButton\",\"order\":49,\"rcssClass\":\"wf-bingo\",\"text\":\"\"},{\"active\":false,\"buttonAction\":\"show_bingo_ui\",\"buttonTemp"
	TEKS "late\":\"BaseEventButton\",\"name\":\"UbiBingoButton\",\"order\":50,\"rcssClass\":\"ubi-bingo\",\"text\":\"\"},{\"active\":false,\"buttonAction\":\"winterrallymenu\",\"buttonTemplate\":\"BaseEventButton\",\"counter\":0,\"counterMax\":0,\"name\":\"WinterRallyButton\",\"order\":"
	TEKS "50,\"rcssClass\":\"winter-rally\",\"text\":\"\"},{\"active\":false,\"buttonAction\":\"leaderboardBtnClicked\",\"buttonTemplate\":\"BaseEventButton\",\"counter\":0,\"counterMax\":0,\"name\":\"AnniversaryLeaderboardButton\",\"order\":50,\"rcssClass\":\"anniversary-leaderbo"
	TEKS "ard\",\"text\":\"\"},{\"active\":false,\"buttonAction\":\"euphoriaBtnClicked\",\"buttonTemplate\":\"BaseEventButton\",\"counter\":0,\"counterMax\":0,\"name\":\"AnniversaryEuphoriaButton\",\"order\":50,\"rcssClass\":\"anniversary-euphoria\",\"text\":\"\"},{\"active\":false,\"b"
	TEKS "uttonAction\":\"openLnySparksPopup\",\"buttonTemplate\":\"BaseEventButton\",\"counter\":0,\"counterMax\":5,\"name\":\"LnyButton\",\"order\":50,\"rcssClass\":\"cny\",\"text\":\"\"},{\"active\":false,\"buttonAction\":\"ShowValentinesQuestDialog\",\"buttonTemplate\":\"EventBut"
	TEKS "tonWithCounter\",\"counter\":0,\"counterMax\":100,\"name\":\"ValentinesButton\",\"order\":50,\"rcssClass\":\"valentines_day\",\"text\":\"\"},{\"active\":false,\"buttonAction\":\"showegseeventui\",\"buttonTemplate\":\"EventButtonWithCounter\",\"counter\":0,\"counterMax\":20"
	TEKS ",\"name\":\"EasterButton\",\"order\":50,\"rcssClass\":\"easter_event\",\"text\":\"\"},{\"active\":false,\"buttonAction\":\"openStPatrickPiggyBank\",\"buttonTemplate\":\"BaseEventButton\",\"name\":\"StPatrickPBButton\",\"order\":50,\"rcssClass\":\"st_patrick_event\",\"text\":\""
	TEKS "\"},{\"active\":false,\"buttonAction\":\"dailyrewardmenu\",\"buttonTemplate\":\"BaseEventButton\",\"counter\":0,\"counterMax\":1,\"name\":\"CincoPinataButton\",\"order\":50,\"rcssClass\":\"cinco_pinata_event\",\"text\":\"\"},{\"active\":false,\"buttonAction\":\"show_fruit_m"
	TEKS "ixer_dialog\",\"buttonTemplate\":\"BaseEventButton\",\"counter\":0,\"counterMax\":0,\"name\":\"SPP_TropicalFruitsButton\",\"order\":50,\"rcssClass\":\"spp_tropical_fruits\",\"text\":\"\"},{\"active\":false,\"buttonAction\":\"claimprogressbar\",\"buttonTemplate\":\"EventBu"
	TEKS "ttonWithCounter\",\"counter\":0,\"counterMax\":0,\"name\":\"SummerfestButton\",\"order\":50,\"rcssClass\":\"summerfest\",\"text\":\"\"},{\"active\":false,\"buttonAction\":\"claimprogressbar\",\"buttonTemplate\":\"EventButtonWithCounter\",\"counter\":0,\"counterMax\":15,\"na"
	TEKS "me\":\"HalloweenButton\",\"order\":50,\"rcssClass\":\"halloween\",\"text\":\"\"}]}"
RESEP_SELESAI
