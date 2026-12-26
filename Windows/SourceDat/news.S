#include "core.inc"

FN news_show
call page_begin
AT rsi, news_date
call date_line
SHOW dlg_gazette, str [rip+season_image], str rax, at server_name
mov rax, [rip + season_words]
cmp byte ptr [rax], 0
je 1f
SHOW dlg_gazette_holiday, str rax
1: SHOW dlg_gazette_news
GO page_send
END
