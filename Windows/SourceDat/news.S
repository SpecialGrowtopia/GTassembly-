#include "core.inc"

.equ NEWS_WAIT, 700

FN news_show
call news_fill
GO page_send
END

FN news_greet
call news_fill
mov edi, CRASH_DIALOG
call risk_mark
SAY me, dialog_later, big NEWS_WAIT, at page
RET
END

FN news_fill
call page_begin
AT rsi, news_date
call date_line
SHOW dlg_gazette, str [rip+season_image], str rax, at server_name
mov rax, [rip + season_words]
cmp byte ptr [rax], 0
je 1f
SHOW dlg_gazette_holiday, str rax
1: SHOW dlg_gazette_news
RET
END
