#include "actions.inc"

MASUK social_portal, 40
	ISIAN	A2, "buttonClicked"
	test	rdx, rdx
	jz	9f
	KUNCI	r11, "showfriend"
	call	d_sama
	mov	A1, rbx
	mov	A2d, 0
	je	1f
	PANGGIL	missing_feature_reply
	jmp	9f
1:	PANGGIL	show_friends_dialog
KELUAR social_portal, 40
