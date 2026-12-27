#include "core.inc"
#include "https.inc"
#include "login.inc"

.macro ROUTE path, flags, handler
.byte 2f - 1f
LINK \handler
.byte \flags
1: .ascii "\path"
2:
.endm

CONST
page: .incbin "Https/page.html"
.byte 0
.if . - page > REPLY_LIMIT - 256
.error "page.html is too big"
.endif
routes:
ROUTE "/growtopia/server_data.php", 0, answer_data
ROUTE "/player/login/dashboard", 0, answer_page
ROUTE "/player/growid/login/validate", ROUTE_BODY, answer_validate
ROUTE "/player/growid/checktoken", 0, answer_check
ROUTE "/player/growid/validate/checktoken", ROUTE_BODY, answer_renew
.byte 0

reply_form: .asciz "HTTP/1.1 \001\r\nContent-Type: \002\r\nContent-Length: \003\r\n\004Connection: close\r\n\r\n\005"
reply_token: .asciz "{\"status\":\"success\",\"message\":\"Account Validated.\",\"token\":\"\001\",\"url\":\"\",\"accountType\":\"growtopia\",\"accountAge\":2}"
reply_lost: .asciz "{\"status\":\"error\",\"message\":\"\001\"}"
status_ok: .asciz "200 OK"
status_moved: .asciz "307 Temporary Redirect"
status_bad: .asciz "400 Bad Request"
status_missing: .asciz "404 Not Found"
status_method: .asciz "405 Method Not Allowed"
status_large: .asciz "431 Request Header Fields Too Large"
type_text: .asciz "text/plain"
type_page: .asciz "text/html; charset=utf-8"
type_json: .asciz "application/json; charset=utf-8"
moved_to: .asciz "Location: /player/growid/validate/checktoken\r\n"
header_length: .asciz "content-length:"
header_expect: .asciz "expect:"
go_on: .ascii "HTTP/1.1 100 Continue\r\n\r\n"
go_on_end:
form_refresh: .asciz "refreshToken"
token_marks: .asciz "+/=-_"
running: .asciz "#"
nothing: .byte 0

ROOM https_text, REPLY_LIMIT+4
ROOM https_body, REPLY_LIMIT+4
ROOM https_data, 1024

FN answers_open
AT rax, running
AT rcx, nothing
cmp dword ptr [rip + settings + SET_maintenance], 0
cmovne rax, rcx
AT rdi, https_data
lea r8, [rdi + 1023]
FILL server_data, str [rip+settings+SET_address], num [rip+settings+SET_port], str rax, at login_maintenance, str [rip+settings+SET_login_host]
RET
END

FN reply, rbp, r12, r13, r14
mov rbp, rdi
mov r12, rsi
mov r13, rdx
mov r14, rcx
mov rdi, rcx
C strlen
lea rdi, [rbx + CONN_data]
lea r8, [rdi + REPLY_LIMIT - 1]
FILL reply_form, str rbp, str r12, num rax, str r13, str r14
lea rax, [rbx + CONN_data]
sub rdi, rax
mov [rbx + CONN_used], edi
clc
RET
END

FN reply_error
AT rsi, type_text
xor edx, edx
AT rcx, nothing
GO reply
END

FN header_find
lea r8, [rbx + CONN_data]
mov r9d, [rbx + CONN_place]
add r9, r8
1: cmp r8, r9
jae 4f
inc r8
cmp byte ptr [r8 - 1], 10
jne 1b
xor ecx, ecx
2: mov dl, [rsi + rcx]
test dl, dl
jz 3f
mov al, [r8 + rcx]
or al, 32
cmp al, dl
jne 1b
inc ecx
jmp 2b
3: lea rax, [r8 + rcx - 1]
5: inc rax
cmp byte ptr [rax], ' '
je 5b
cmp byte ptr [rax], 9
je 5b
clc
RET
4: stc
RET
END

FN request_read, rbp, r12, r13, r14
lea rsi, [rbx + CONN_data]
mov ecx, [rbx + CONN_used]
mov al, [rsi]
sub al, 'A'
cmp al, 26
jae 14f
mov edx, [rbx + CONN_place]
1: cmp edx, ecx
jae 3f
inc edx
cmp byte ptr [rsi + rdx - 1], 10
jne 1b
cmp edx, ecx
jae 2f
mov al, [rsi + rdx]
lea r12d, [rdx + 1]
cmp al, 10
je 4f
cmp al, 13
jne 1b
cmp r12d, ecx
jae 2f
inc r12d
cmp byte ptr [rsi + rdx + 1], 10
je 4f
jmp 1b
2: dec edx
3: mov [rbx + CONN_place], edx
cmp ecx, REQUEST_LIMIT
jae 18f
stc
RET
4: dec edx
mov [rbx + CONN_place], edx
mov r13, rsi
call word_end
jc 14f
mov r14, rsi
call word_end
jc 14f
cmp dword ptr [rsi], 'P' << 24 | 'T' << 16 | 'T' << 8 | 'H'
jne 14f
cmp word ptr [rsi + 4], '1' << 8 | '/'
jne 14f
cmp byte ptr [rsi + 6], '.'
jne 14f
mov eax, [r13]
cmp eax, ' ' << 24 | 'T' << 16 | 'E' << 8 | 'G'
je 5f
cmp eax, 'T' << 24 | 'S' << 16 | 'O' << 8 | 'P'
jne 15f
cmp byte ptr [r13 + 4], ' '
jne 15f
5: xor ebp, ebp
6: mov al, [r14 + rbp]
cmp al, '?'
je 7f
cmp al, ' '
je 7f
inc ebp
jmp 6b
7: AT r13, routes
8: movzx ecx, byte ptr [r13]
test ecx, ecx
jz 16f
cmp ecx, ebp
jne 9f
lea rdi, [r13 + 6]
mov rsi, r14
repe cmpsb
je 10f
9: movzx ecx, byte ptr [r13]
lea r13, [r13 + rcx + 6]
jmp 8b
10: lea rdi, [rbx + r12 + CONN_data]
test byte ptr [r13 + 5], ROUTE_BODY
jz 13f
xor ebp, ebp
AT rsi, header_length
call header_find
jc 12f
mov cl, [rax]
sub cl, '0'
cmp cl, 10
jae 14f
11: movzx ecx, byte ptr [rax]
inc rax
sub ecx, '0'
cmp ecx, 10
jae 12f
lea ebp, [rbp + rbp * 4]
lea ebp, [rcx + rbp * 2]
cmp ebp, REQUEST_LIMIT
jb 11b
jmp 18f
12: add ebp, r12d
cmp ebp, REQUEST_LIMIT
jae 18f
cmp ebp, [rbx + CONN_used]
ja 17f
mov byte ptr [rbx + rbp + CONN_data], 0
lea rdi, [rbx + r12 + CONN_data]
13: inc r13
FOLLOW r13
call rax
RET
14: AT rdi, status_bad
jmp 19f
15: AT rdi, status_method
jmp 19f
16: AT rdi, status_missing
jmp 19f
18: AT rdi, status_large
19: call reply_error
RET
17: cmp dword ptr [rbx + CONN_continued], 0
jne 20f
cmp r12d, [rbx + CONN_used]
jb 20f
AT rsi, header_expect
call header_find
jc 20f
cmp dword ptr [rax], '-' << 24 | '0' << 16 | '0' << 8 | '1'
jne 20f
inc dword ptr [rbx + CONN_continued]
mov rdi, [rbx + CONN_ssl]
AT rsi, go_on
mov edx, go_on_end - go_on
C SSL_write
20: stc
RET
END

FN word_end
1: mov al, [rsi]
inc rsi
cmp al, ' '
je 2f
cmp al, 10
jne 1b
stc
RET
2: clc
RET
END

FN answer_data
AT rdi, status_ok
AT rsi, type_text
xor edx, edx
AT rcx, https_data
GO reply
END

FN answer_page
AT rcx, page
GO reply_page
END

FN reply_page
AT rdi, status_ok
AT rsi, type_page
xor edx, edx
GO reply
END

FN answer_check
AT rdi, status_moved
AT rsi, type_text
AT rdx, moved_to
AT rcx, nothing
GO reply
END

FN answer_validate
mov rsi, rdi
AT rdi, https_text
xor edx, edx
call url_decode
AT rsi, https_text
mov rdx, rdi
sub rdx, rsi
AT rdi, https_body
cmp dword ptr [rip + settings + SET_plain_tokens], 0
je 1f
mov eax, edx
mov ecx, edx
rep movsb
jmp 2f
1: mov ecx, SEAL_TEXT
cmp edx, ecx
cmova edx, ecx
call seal
2: AT rdi, https_text
AT rsi, https_body
mov edx, eax
C EVP_EncodeBlock
GO reply_success
END

FN reply_success
AT rax, https_text
AT rdi, https_body
lea r8, [rdi + REPLY_LIMIT]
FILL reply_token, str rax
AT rcx, https_body
GO reply_page
END

FN answer_renew
AT rsi, form_refresh
call form_find
jc 6f
mov rsi, rax
AT rdi, https_text
mov edx, '&'
call url_decode
AT rsi, https_text
1: lodsb
AT rdi, token_marks
mov ecx, 5
repne scasb
je 1b
mov dl, al
sub dl, '0'
cmp dl, 10
jb 1b
or al, 32
sub al, 'a'
cmp al, 26
jb 1b
mov byte ptr [rsi - 1], 0
AT rsi, https_text
AT rdi, https_body
call base64_read
jc 6f
mov rsi, rdi
AT rdi, https_body
mov rdx, rdi
sub rsi, rdi
jz 6f
C SHA256
mov rax, [rip + https_body]
AT rdi, spoilt_tokens
mov ecx, SPOILT
repne scasq
jne reply_success
6: AT rdi, https_body
lea r8, [rdi + REPLY_LIMIT]
FILL reply_lost, at login_token_missing
AT rdi, status_ok
AT rsi, type_json
xor edx, edx
AT rcx, https_body
GO reply
END
