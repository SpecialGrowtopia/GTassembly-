.equ NAME_LIMIT, 72
.equ PASSWORD_LIMIT, 128
.equ SECRET_LIMIT, 96
.equ DIGEST_SIZE, 32
.equ SPOILT, 64

.equ SEAL_MARK, 0x81
.equ SEAL_NONCE, 12
.equ SEAL_TAG, 16
.equ SEAL_EXTRA, 1 + SEAL_NONCE + SEAL_TAG
.equ SEAL_TEXT, 1024

.equ LOGIN_OK, 0
.equ LOGIN_WRONG, 1
.equ LOGIN_TAKEN, 2
.equ LOGIN_BUSY, 3
.equ LOGIN_DOWN, 4

STRUCT LOGIN, JOB_data
F id, 8
F signup, 1
F spare, 7
F name_size
F name, NAME_LIMIT+4
F key_size
F key, NAME_LIMIT
F digest_size
F digest, DIGEST_SIZE
F stored_size
F stored, SECRET_LIMIT
F fresh_size
F fresh, SECRET_LIMIT
F password_size
F password, PASSWORD_LIMIT+4
F row, BUF_SIZE
ENDS

STRUCT TICKET
F uuid, 16
F uid
F token
F address
F wrong
F born, 8
ENDS
.equ TICKETS, 512
.equ TICKETS_EACH, 4
.equ TICKET_LIFE, 60000
.equ TICKET_TOKEN_LIFE, 30000

STRUCT GUESS
F key, 8
F until, 8
F seen, 8
F fails
F known
ENDS
.equ GUESSES, 4096
