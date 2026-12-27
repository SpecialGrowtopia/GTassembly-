QUERY life_lock, "", "biii", "SELECT life,batch,layout,items FROM server_life WHERE id=1 FOR UPDATE"
QUERY life_step, "i", "", "UPDATE server_life SET batch=? WHERE id=1"
QUERY life_take, "bii", "", "UPDATE server_life SET life=?,batch=0,layout=?,items=? WHERE id=1"

QUERY account_save, "iiiibbi", "", "UPDATE account SET gems=?,vault=?,level=?,xp=?,profile=?,bag=? WHERE id=?"
QUERY world_save, "biib", "", "REPLACE INTO world (name,owner_id,owned_at,data) VALUES (?,?,?,?)"
QUERY gift_done, "ii", "", "DELETE FROM gift WHERE account_id=? AND id<=?"

QUERY account_load, "i", "ibiiiiiibbib", "SELECT id,name,role,born,gems,vault,level,xp,profile,bag,banned_until,ban_reason FROM account WHERE id=?"
QUERY gift_load, "i", "iii", "SELECT id,item_id,amount FROM gift WHERE account_id=? ORDER BY id LIMIT 200"
QUERY bond_load, "i", "iiib", "SELECT b.other_id,b.friend,b.ignored,a.name FROM bond b JOIN account a ON a.id=b.other_id WHERE b.account_id=?"
QUERY world_list, "i", "b", "SELECT name FROM world WHERE owner_id=? ORDER BY owned_at DESC LIMIT 200"
QUERY world_load, "b", "iib", "SELECT owner_id,owned_at,data FROM world WHERE name=?"

QUERY account_find, "b", "ibb", "SELECT id,name,password FROM account WHERE name_key=?"
QUERY account_by_key, "b", "ib", "SELECT a.id,a.name FROM login_key k JOIN account a ON a.id=k.account_id WHERE k.digest=?"
QUERY account_name, "b", "ib", "SELECT id,name FROM account WHERE name_key=?"
QUERY account_seek, "i", "ib", "SELECT id,name FROM account WHERE id=?"
QUERY account_add, "bbbi", "", "INSERT INTO account (name,name_key,password,born) VALUES (?,?,?,?)"
QUERY account_rehash, "bib", "", "UPDATE account SET password=? WHERE id=? AND password=?"
QUERY login_key_add, "bii", "", "REPLACE INTO login_key (digest,account_id,used_at) VALUES (?,?,?)"
QUERY login_key_trim, "ii", "", "DELETE FROM login_key WHERE account_id=? AND used_at<(SELECT used_at FROM (SELECT used_at FROM login_key WHERE account_id=? ORDER BY used_at DESC LIMIT 1 OFFSET 7) newest)"

QUERY bond_pair, "iiii", "iii", "SELECT account_id,friend,ignored FROM bond WHERE (account_id=? AND other_id=?) OR (account_id=? AND other_id=?)"
QUERY bond_count, "ii", "iiiii", "SELECT account_id,COUNT(IF(friend=3,1,NULL)),COUNT(IF(friend=1,1,NULL)),COUNT(IF(friend=2,1,NULL)),COUNT(IF(ignored,1,NULL)) FROM bond WHERE account_id IN (?,?) GROUP BY account_id"
QUERY bond_put, "iiiiiiiiii", "", "REPLACE INTO bond (account_id,other_id,friend,ignored,since) VALUES (?,?,?,?,?),(?,?,?,?,?)"
QUERY bond_clean, "ii", "", "DELETE FROM bond WHERE account_id IN (?,?) AND friend=0 AND ignored=0"
QUERY login_key_used, "ibi", "", "UPDATE login_key SET used_at=? WHERE digest=? AND used_at<?"

QUERY score_save, "iiiiiiiiiiiiiiii", "", "REPLACE INTO score (account_id,week,month,year,xp_week,xp_month,xp_year,xp_ever,blocks_week,blocks_month,blocks_year,blocks_ever,gems_week,gems_month,gems_year,gems_ever) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)"
.irp what, xp, blocks, gems
.irp span, week, month, year, ever
QUERY top_\what\()_\span, "ii", "iiibb", "SELECT s.account_id,s.\what\()_\span,a.level,a.name,a.profile FROM score s FORCE INDEX (\what\()_\span) STRAIGHT_JOIN account a ON a.id=s.account_id WHERE s.\span=? AND a.role<? AND s.\what\()_\span>0 ORDER BY s.\what\()_\span DESC LIMIT 50"
.endr
.endr
.irp what, xp, blocks, gems
.irp span, week, month, year, ever
QUERY ahead_\what\()_\span, "iii", "i", "SELECT COUNT(*) FROM (SELECT 1 FROM score s FORCE INDEX (\what\()_\span) STRAIGHT_JOIN account a ON a.id=s.account_id WHERE s.\span=? AND a.role<? AND s.\what\()_\span>? LIMIT 10000) ahead"
.endr
.endr
QUERY account_mark, "iibi", "", "UPDATE account SET role=?,banned_until=?,ban_reason=? WHERE id=?"
QUERY account_rename, "bbi", "", "UPDATE account SET name=?,name_key=? WHERE id=?"
QUERY gift_add, "iii", "", "INSERT INTO gift (account_id,item_id,amount) VALUES (?,?,?)"
QUERY guild_mine, "i", "iiiiiiiibb", "SELECT g.id,m.grade,g.buff,g.buff_until,CAST(LEAST(20,1+FLOOR(SQRT(SUM(GREATEST(0,IFNULL(s.xp_ever,0)-c.xp_from))/25000))) AS SIGNED),COUNT(*),CAST(SUM(GREATEST(0,IFNULL(s.xp_ever,0)-c.xp_from)) AS SIGNED),g.mascot,g.name,g.notice FROM guild_member m JOIN guild g ON g.id=m.guild_id JOIN guild_member c ON c.guild_id=g.id LEFT JOIN score s ON s.account_id=c.account_id WHERE m.account_id=? GROUP BY g.id"
QUERY guild_list, "i", "iiib", "SELECT o.account_id,o.grade,a.level,a.name FROM guild_member m JOIN guild_member o ON o.guild_id=m.guild_id JOIN account a ON a.id=o.account_id WHERE m.account_id=? ORDER BY o.grade DESC,a.name LIMIT 100"
QUERY guild_who, "ii", "iiib", "SELECT o.account_id,o.grade,a.level,a.name FROM guild_member m JOIN guild_member o ON o.guild_id=m.guild_id JOIN account a ON a.id=o.account_id WHERE m.account_id=? AND o.account_id=?"
QUERY guild_add, "ibbii", "", "INSERT INTO guild (id,name,name_key,born) SELECT ?*0,?,?,? FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM guild_member WHERE account_id=?)"
QUERY guild_lead, "i", "", "INSERT INTO guild_member (account_id,guild_id,grade,xp_from) SELECT a.id,LAST_INSERT_ID(),3,IFNULL(s.xp_ever,0) FROM account a LEFT JOIN score s ON s.account_id=a.id WHERE a.id=?"
QUERY guild_join, "ii", "", "INSERT INTO guild_member (account_id,guild_id,xp_from) SELECT a.id,o.guild_id,IFNULL(e.xp_ever,0) FROM account a LEFT JOIN score e ON e.account_id=a.id JOIN guild_member o ON o.grade>1 WHERE a.id=? AND o.account_id=? AND (SELECT COUNT(*)<5*LEAST(20,1+FLOOR(SQRT(SUM(GREATEST(0,IFNULL(s.xp_ever,0)-c.xp_from))/25000))) FROM guild_member c LEFT JOIN score s ON s.account_id=c.account_id WHERE c.guild_id=o.guild_id)"
QUERY guild_leave, "i", "", "DELETE FROM guild_member WHERE account_id=? AND grade<3"
QUERY guild_kick, "ii", "", "DELETE t FROM guild_member t JOIN guild_member o ON o.guild_id=t.guild_id WHERE o.account_id=? AND t.account_id=? AND o.grade>1 AND t.grade<o.grade"
QUERY guild_grade, "iii", "", "UPDATE guild_member o JOIN guild_member t ON o.account_id=? AND t.guild_id=o.guild_id AND t.account_id=? SET t.grade=? WHERE o.grade=3 AND t.grade<3"
QUERY guild_hand, "ii", "", "UPDATE guild_member t JOIN (SELECT l.account_id,n.account_id heir FROM guild_member l JOIN guild_member n ON n.guild_id=l.guild_id WHERE l.account_id=? AND n.account_id=? AND l.grade=3 AND n.grade<3) o ON t.account_id IN (o.account_id,o.heir) SET t.grade=IF(t.account_id=o.heir,3,2)"
QUERY guild_end, "i", "", "DELETE FROM guild WHERE id=(SELECT guild_id FROM guild_member WHERE account_id=? AND grade=3)"
QUERY guild_note, "ib", "", "UPDATE guild g JOIN guild_member m ON m.guild_id=g.id AND m.account_id=? AND m.grade>1 SET g.notice=?"
QUERY guild_name, "ibb", "", "UPDATE guild g JOIN guild_member m ON m.guild_id=g.id AND m.account_id=? AND m.grade=3 SET g.name=?,g.name_key=?"
QUERY guild_buff, "iii", "", "UPDATE guild g JOIN guild_member m ON m.guild_id=g.id AND m.account_id=? AND m.grade=3 SET g.buff=?,g.buff_until=?"
QUERY trail_add, "iiiiib", "", "INSERT INTO trail (at,kind,icon,account_id,other_id,text) VALUES (?,?,?,?,?,?)"
QUERY trail_load, "", "iib", "SELECT at,icon,text FROM (SELECT id,at,icon,text FROM trail WHERE kind<2 ORDER BY id DESC LIMIT 64) rows_new ORDER BY id"
QUERY trail_list, "ii", "iib", "SELECT at,icon,text FROM ((SELECT id,at,icon,text FROM trail WHERE account_id=? ORDER BY id DESC LIMIT 60) UNION (SELECT id,at,icon,text FROM trail WHERE other_id=? ORDER BY id DESC LIMIT 60)) rows_both ORDER BY id DESC LIMIT 60"
QUERY device_put, "iib", "", "INSERT INTO device (account_id,used_at,digest) VALUES (?,?,?) ON DUPLICATE KEY UPDATE used_at=VALUES(used_at)"
QUERY device_trim, "i", "", "DELETE d FROM device d JOIN (SELECT account_id,used_at FROM device WHERE account_id=? ORDER BY used_at DESC LIMIT 1 OFFSET 7) newest ON d.account_id=newest.account_id AND d.used_at<newest.used_at"
QUERY device_banned, "iib", "ii", "SELECT a.id,a.banned_until FROM (SELECT ? me,? moment,? mark) x JOIN device d ON d.digest=x.mark AND d.account_id<>x.me JOIN account a ON a.id=d.account_id AND a.banned_until>x.moment ORDER BY a.banned_until DESC LIMIT 1"
QUERY device_mates, "i", "b", "SELECT a.name FROM device d JOIN device e ON e.digest=d.digest AND e.account_id<>d.account_id JOIN account a ON a.id=e.account_id WHERE d.account_id=? GROUP BY a.id,a.name LIMIT 12"
QUERY guild_mascot, "ii", "", "UPDATE guild g JOIN guild_member m ON m.guild_id=g.id AND m.account_id=? AND m.grade=3 SET g.mascot=?"
