#include "actions.inc"

FUNGSI send_emoticon_data_changed
	PROLOG_SELESAI
	mov	A1, [A1 + ENetEvent_peer]
	lea	A2, [rip + isi]
	lea	A3, [rip + tempat]
	jmp	d_kirim_dengan
AKHIR send_emoticon_data_changed

DAFTAR isi
	ARG_TETAP "OnEmoticonDataChanged"
	ARG_I32 0
	ARG_SV 1
RESEP_SELESAI
A_DATA
tempat:	.quad	201560520, 2f - 1f, 1f
1:	.ascii	"(trophy)|ń|1&(skull)|Ń|1&(nerd)|ł|1&(lightbulb)|ŀ|1&(gtoken)|ę|1&(gems)|ė|1&"
	.ascii	"(heart)|ĕ|1&(ill)|ķ|1&(grow)|Ė|1&(nuke)|Į|1&(sleep)|Ċ|1&(dance)|Ē|1&"
	.ascii	"(cry)|ĝ|1&(mad)|Đ|1&(oops)|ą|1&(kiss)|Ę|1&(no)|ă|1&(party)|ĩ|1&"
	.ascii	"(punch)|ċ|1&(lol)|Ě|1&(shy)|Ć|1&(wink)|ć|1&(wow)|đ|1&(fire)|ľ|1&"
	.ascii	"(pizza)|Ī|1&(tongue)|Ĉ|1&(wilted)|Ņ|1&(gift)|ı|1&(troll)|Ĥ|1&(heartarrow)|ĳ|1&"
	.ascii	"(weary)|Ĺ|1&(moneymouth)|Ł|1&(agree)|ĉ|1&(cool)|Ĝ|1&(see-no-evil)|ē|1&(wl)|ā|1&"
	.ascii	"(cake)|Ĳ|1&(sigh)|ď|1&(vend)|Ğ|1&(football)|ħ|1&(megaphone)|Ď|1&(love)|Ą|1&"
	.ascii	"(bunny)|ğ|1&(smile)|Ā|1&(peace)|Ģ|1&(cactus)|Ġ|1&(pine)|ġ|1&(terror)|ģ|1&"
	.ascii	"(flirty)|Ŀ|1&(evil)|ĥ|1&(plead)|Ļ|1&(turkey)|İ|1&(fireworks)|Ħ|1&(yes)|Ă|1&"
	.ascii	"(music)|Č|1&(alien)|Ĩ|1&(clap)|ī|1&(song)|Ĭ|1&(build)|č|1&(halo)|į|1&"
	.ascii	"(shamrock)|ĵ|1&(ghost)|ĭ|1&(bheart)|Ĕ|1&(moyai)|ĺ|1&(lucky)|Ĵ|1&(grin)|Ķ|1&"
	.ascii	"(eyes)|ĸ|1&"
2:	.text
