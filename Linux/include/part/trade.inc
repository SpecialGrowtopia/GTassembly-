.equ TRADE_SLOTS, 4

.macro PART_trade struct
.ifc \struct,PLAYER
F trade, 8
F offer, TRADE_SLOTS * 8
F agreed
F spare_trade
.endif
.endm
