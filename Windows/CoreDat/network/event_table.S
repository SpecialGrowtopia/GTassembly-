#include "packets.inc"

FUNGSI event_type_none
	PROLOG_SELESAI
	ret
AKHIR event_type_none

A_DATA
	.globl	event_table
event_table:
	.quad	event_type_none
	.quad	on_connect
	.quad	on_disconnect
	.quad	on_receive
	.text
