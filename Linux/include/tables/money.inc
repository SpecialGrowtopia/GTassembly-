.equ TOKEN_ITEM, 1486
.equ VAULT_MAX, 2147483647

TABLE lock_values, 2
.short 7188, 10000
.short 1796, 100
.short 242, 1
ENDTABLE

TABLE swaps, 4
.short 242, 100, 1796, 1
.short 1796, 1, 242, 100
.short 7188, 1, 1796, 100
.short 1486, 100, 6802, 1
.short 6802, 1, 1486, 100
ENDTABLE
