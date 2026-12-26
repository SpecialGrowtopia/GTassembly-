#include "queries.inc"

STRUCT BIND
F length, 8
F is_null, 8
F buffer, 8
F error, 40
F buffer_length, 20
F type, 5
F unsigned, 15
ENDS

.equ SQL_COLUMNS, 12
.equ SQL_INTEGER, 8
.equ SQL_BLOB, 252

STRUCT DB
F handle, 8
F retry_at, 8
F affected, 8
F insert_id, 8
F query, 8
F dial
F patience
F wait
F error
F rows
F refused
F statements, QUERIES*8
F binds, SQL_COLUMNS*BIND_SIZE
F cells, SQL_COLUMNS*8
F message, 264
ENDS

.equ ASK_AGE, 1000
.equ ASK_MOST, 4
STRUCT ASK, 64
F queries, ASK_MOST
F fill, 4
F rows, ASK_MOST*4
F answers, ASK_MOST*BUF_SIZE
F args, 0
ENDS

.equ KEEP_IDLE, 0
.equ KEEP_FLYING, 1
.equ KEEP_LANDED, 2
.equ KEEP_LOST, 3

.equ BOND_REQUEST, 0
.equ BOND_ACCEPT, 1
.equ BOND_DECLINE, 2
.equ BOND_REMOVE, 3
.equ BOND_IGNORE, 4
.equ BOND_HEAR, 5

.equ BOND_SENT, 1
.equ BOND_ADDED, 2
.equ BOND_DECLINED, 3
.equ BOND_REMOVED, 4
.equ BOND_IGNORED, 5
.equ BOND_HEARD, 6
.equ BOND_NOTHING, 7
.equ BOND_ALREADY, 7
.equ BOND_WAITING, 8
.equ BOND_UNASKED, 9
.equ BOND_UNLISTED, 10
.equ BOND_UNKNOWN, 11
.equ BOND_SELF, 12
.equ BOND_REFUSED, 13
.equ BOND_FULL, 14
.equ BOND_WAITING_FULL, 15
.equ BOND_IGNORE_FULL, 16

STRUCT BOND, 64
F me, 8
F other, 8
F act
F result
F row, 24
F mine, 2
F theirs, 2
F counts, 32
F name_size
F name, 72
F key_size
F key, 72
ENDS
