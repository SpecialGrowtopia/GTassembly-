.equ TOP_MOST, 50
.equ TOP_FEW, 5
.equ TOP_TEN, 10
.equ TOP_SHOWN, 20
.equ TOP_ALL, 0x100
.equ TOP_PAGES, TOP_MOST / TOP_TEN

STRUCT TOPROW
F value, 8
F rank
F uid
F item
F level
F name, 32
ENDS

STRUCT BOARD
F at, 8
F span
F asked
F count
F spare
F rows, TOP_MOST*TOPROW_SIZE
ENDS

STRUCT PLACING
F at
F rank
ENDS

STRUCT STAND
F uid
F want
F places, BOARDS*PLACING_SIZE
ENDS
