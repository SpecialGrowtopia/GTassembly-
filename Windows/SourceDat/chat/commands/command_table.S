#include "actions.inc"

FUNGSI help_return
	PROLOG_SELESAI
	lea	A2, [rip + .Lbantuan]
	jmp	d_balas
AKHIR help_return

PESAN .Lbantuan
	TEKS "action|log\nmsg|>> Commands: /msg /friend /ignore /unignore /sb /time /who /me /find /warp /punch /skin /news /weather /ghost /ageworld /wave /dance /love /sleep /facepalm "
	TEKS "/fp /smh /yes /no /omg /idk /shrug /furious /rolleyes /foldarms /stubborn /fold /dab /sassy /dance2 /march /grumpy /shy"
RESEP_SELESAI

.macro ENTRI kunci, f
	SIMPUL	"\kunci"
	.quad	\f
	SIMPUL_SELESAI
.endm
.macro TINGKAH kunci:vararg
	.irp	k, \kunci
	ENTRI	\k, send_action
	.endr
.endm
PETA command_table, 41, 41, 8
	ENTRI	"/help", help_return
	ENTRI	"/?", help_return
	ENTRI	"/msg", command_msg
	ENTRI	"/friend", command_friend_cmd
	ENTRI	"/ignore", command_ignore
	ENTRI	"/unignore", command_unignore
	ENTRI	"/sb", command_sb
	ENTRI	"/time", command_time
	ENTRI	"/who", command_who
	ENTRI	"/me", command_me
	ENTRI	"/find", command_find
	ENTRI	"/warp", command_warp
	ENTRI	"/punch", command_punch
	ENTRI	"/skin", command_skin
	ENTRI	"/news", command_news
	ENTRI	"/weather", command_weather
	ENTRI	"/ghost", command_ghost
	TINGKAH	"/wave", "/dance", "/love", "/sleep", "/facepalm", "/fp", "/smh", "/yes", "/no", "/omg", "/idk", "/shrug"
	TINGKAH	"/furious", "/rolleyes", "/foldarms", "/fa", "/stubborn", "/fold", "/dab", "/sassy", "/dance2", "/march", "/grumpy", "/shy"
PETA_SELESAI command_table
