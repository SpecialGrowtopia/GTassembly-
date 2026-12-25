#include "actions.inc"

#define LTOKEN 48
#define BENTUK 72
MASUK action_protocol, 152, r12, r13
	mov	r12, A2
	mov	A1, [rbx + ENetEvent_peer]
	mov	A1, [A1 + ENetPeer_data]
	cmp	byte ptr [A1 + player_logged_in], 0
	jne	9f
	PANGGIL	auth_is_busy
	test	al, al
	jnz	9f
	mov	byte ptr [rsp + BENTUK + auth_login_form_UKURAN], 0
	KUNCI	r11, "ltoken"
	call	d_medan
	jz	1f
	KE_SV2	32
	lea	A1, [rsp + BENTUK]
	PANGGIL	auth_parse_login_token
1:	cmp	byte ptr [rsp + BENTUK + auth_login_form_UKURAN], 0
	jne	2f
	mov	A1, [rbx + ENetEvent_peer]
	KOSONG	A2
	PANGGIL	auth_refuse
	jmp	9f
2:	mov	A1, rbx
	lea	A2, [rsp + BENTUK]
	lea	A3, [rip + kirim_ke_server]
	PANGGIL	auth_login
	lea	A1, [rsp + BENTUK + auth_login_form_password]
	PANGGIL	auth_secret_destroy
	HAPUS	BENTUK
KELUAR action_protocol, 152, r12, r13

#define KARCIS 80
#define KARCIS_UUID 88
MASUK_LOKAL kirim_ke_server, 136
	mov	rbp, A2
	lea	A2, [rbp + auth_login_result_reason]
	mov	eax, [rbp + auth_login_result_uid]
	mov	[T(1)], eax
	test	eax, eax
	jle	1f
	lea	A1, [rsp + KARCIS]
	mov	A2, [rbx + ENetEvent_peer]
	mov	A3d, eax
	PANGGIL	auth_issue_ticket
	KOSONG	A2
	cmp	byte ptr [rsp + KARCIS + auth_ticket_box_issued_UKURAN], 0
	je	1f
	LETAK	rax, server_info_now
	movzx	ecx, word ptr [rax + server_info_port]
	mov	[T(2)], ecx
	mov	[T(3)], rax
	lea	rax, [rsp + KARCIS + auth_ticket_box_issued_uuid]
	mov	[T(4)], rax
	add	rbp, auth_login_result_account_name
	mov	[T(5)], rbp
	mov	eax, [rsp + KARCIS + auth_ticket_box_issued_token]
	mov	[T(0)], eax
	KIRIM	.Lpindah
	HAPUS	KARCIS_UUID
	jmp	9f
1:	mov	A1, [rbx + ENetEvent_peer]
	PANGGIL	auth_refuse
KELUAR kirim_ke_server, 136
DAFTAR .Lpindah
	ARG_TETAP "OnSendToServer"
	ARG_I32 2
	ARG_I32 0
	ARG_I32 1
	ARG_SUSUN .Lalamat
	ARG_TETAP_I32 1
	ARG_STR 5
RESEP_SELESAI
RESEP .Lalamat
	TEKS_STR 3
	TEKS "|0|"
	TEKS_STR 4
RESEP_SELESAI
