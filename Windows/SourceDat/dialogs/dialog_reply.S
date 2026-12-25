#include "actions.inc"

MASUK action_dialog_reply, 64, r12
	mov	r12, A2
	ISIAN	r12, "dialog_name"
	mov	[T(2)], rdx
	mov	[T(3)], rax
	LETAK	r9, dialog_table
	call	d_cari_peta
	jnz	1f
	CATAT_BELUM "dialog"
	ISIAN	r12, "buttonClicked"
	test	rdx, rdx
	jz	9f
	mov	A1, rbx
	PANGGIL	missing_feature_reply
	jmp	9f
1:	mov	rbp, r9
	mov	A1, [rbx + ENetEvent_peer]
	mov	A1, [A1 + ENetPeer_data]
	movzx	A2d, byte ptr [rbp + dialog_entry_need]
	PANGGIL	session_allows
	test	al, al
	jz	2f
	mov	A1, rbx
	mov	A2, r12
	call	[rbp + dialog_entry_handler]
	jmp	9f
2:
	lea	rcx, [T(2)]
	lea	rdx, [rip + .Lditolak]
	PANGGIL	log_packet
KELUAR action_dialog_reply, 64, r12
	.section TETAP
	.p2align 3
.Lditolak:
	.quad	.Lujung - .Lsebab, .Lsebab
.Lsebab:
	.ascii	"ditolak: keadaan sesi tidak cocok"
.Lujung:
	.text
