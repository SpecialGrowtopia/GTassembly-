.macro TABLE name, columns
.balign 2
\name:
.macro ENDTABLE
.if (. - \name) % (2 * \columns)
.error "\name: uneven row"
.endif
.set \name\()_rows, (. - \name) / (2 * \columns)
.purgem ENDTABLE
.endm
.endm
