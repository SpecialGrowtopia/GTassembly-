CREATE TABLE IF NOT EXISTS server_life (
  id TINYINT UNSIGNED NOT NULL PRIMARY KEY,
  layout SMALLINT UNSIGNED NOT NULL,
  items INT UNSIGNED NOT NULL,
  life BINARY(16) NOT NULL,
  batch BIGINT UNSIGNED NOT NULL
) ENGINE=InnoDB ROW_FORMAT=DYNAMIC;

INSERT IGNORE INTO server_life VALUES (1, 1, 0, REPEAT(CHAR(0), 16), 0);

CREATE TABLE IF NOT EXISTS account (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  name VARBINARY(72) NOT NULL,
  name_key VARBINARY(72) NOT NULL,
  password VARBINARY(96) NOT NULL,
  role TINYINT UNSIGNED NOT NULL DEFAULT 0,
  born BIGINT NOT NULL,
  gems BIGINT NOT NULL DEFAULT 0,
  vault BIGINT NOT NULL DEFAULT 0,
  level SMALLINT NOT NULL DEFAULT 1,
  xp INT NOT NULL DEFAULT 0,
  profile VARBINARY(1024) NOT NULL DEFAULT '',
  bag VARBINARY(16400) NOT NULL DEFAULT '',
  UNIQUE KEY account_name (name_key)
) ENGINE=InnoDB ROW_FORMAT=DYNAMIC;

UPDATE account, server_life SET account.role = IF(account.role = 1, 5, IF(account.role = 2, 7, account.role)) WHERE server_life.id = 1 AND server_life.layout < 2 AND account.role > 0;

CREATE TABLE IF NOT EXISTS world (
  name VARBINARY(24) NOT NULL PRIMARY KEY,
  owner_id INT UNSIGNED NOT NULL DEFAULT 0,
  owned_at BIGINT NOT NULL DEFAULT 0,
  data MEDIUMBLOB NOT NULL,
  KEY world_owner (owner_id, owned_at)
) ENGINE=InnoDB ROW_FORMAT=DYNAMIC;

CREATE TABLE IF NOT EXISTS bond (
  account_id INT UNSIGNED NOT NULL,
  other_id INT UNSIGNED NOT NULL,
  friend TINYINT UNSIGNED NOT NULL DEFAULT 0,
  ignored TINYINT UNSIGNED NOT NULL DEFAULT 0,
  since BIGINT NOT NULL,
  PRIMARY KEY (account_id, other_id)
) ENGINE=InnoDB ROW_FORMAT=DYNAMIC;

CREATE TABLE IF NOT EXISTS login_key (
  digest BINARY(32) NOT NULL PRIMARY KEY,
  account_id INT UNSIGNED NOT NULL,
  used_at BIGINT NOT NULL,
  KEY login_key_account (account_id, used_at)
) ENGINE=InnoDB ROW_FORMAT=DYNAMIC;

CREATE TABLE IF NOT EXISTS gift (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  account_id INT UNSIGNED NOT NULL,
  item_id SMALLINT UNSIGNED NOT NULL,
  amount INT NOT NULL,
  KEY gift_account (account_id)
) ENGINE=InnoDB ROW_FORMAT=DYNAMIC;

CREATE TABLE IF NOT EXISTS score (
  account_id INT UNSIGNED NOT NULL PRIMARY KEY,
  week INT NOT NULL DEFAULT 0,
  month INT NOT NULL DEFAULT 0,
  year INT NOT NULL DEFAULT 0,
  ever INT NOT NULL DEFAULT 0,
  xp_week BIGINT NOT NULL DEFAULT 0,
  xp_month BIGINT NOT NULL DEFAULT 0,
  xp_year BIGINT NOT NULL DEFAULT 0,
  xp_ever BIGINT NOT NULL DEFAULT 0,
  blocks_week BIGINT NOT NULL DEFAULT 0,
  blocks_month BIGINT NOT NULL DEFAULT 0,
  blocks_year BIGINT NOT NULL DEFAULT 0,
  blocks_ever BIGINT NOT NULL DEFAULT 0,
  gems_week BIGINT NOT NULL DEFAULT 0,
  gems_month BIGINT NOT NULL DEFAULT 0,
  gems_year BIGINT NOT NULL DEFAULT 0,
  gems_ever BIGINT NOT NULL DEFAULT 0,
  KEY xp_week (week, xp_week),
  KEY xp_month (month, xp_month),
  KEY xp_year (year, xp_year),
  KEY xp_ever (ever, xp_ever),
  KEY blocks_week (week, blocks_week),
  KEY blocks_month (month, blocks_month),
  KEY blocks_year (year, blocks_year),
  KEY blocks_ever (ever, blocks_ever),
  KEY gems_week (week, gems_week),
  KEY gems_month (month, gems_month),
  KEY gems_year (year, gems_year),
  KEY gems_ever (ever, gems_ever)
) ENGINE=InnoDB ROW_FORMAT=DYNAMIC;

INSERT INTO score (account_id, xp_ever) SELECT id, 50 * ((level - 1) * level * (2 * level - 1) DIV 6 + 2 * (level - 1)) + xp FROM account WHERE (level > 1 OR xp > 0) AND NOT EXISTS (SELECT 1 FROM score);

ALTER TABLE account
  ADD COLUMN IF NOT EXISTS banned_until BIGINT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS ban_reason VARBINARY(63) NOT NULL DEFAULT '';
CREATE TABLE IF NOT EXISTS guild (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  name VARBINARY(24) NOT NULL,
  name_key VARBINARY(24) NOT NULL,
  born BIGINT NOT NULL,
  buff SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  buff_until BIGINT NOT NULL DEFAULT 0,
  notice VARBINARY(128) NOT NULL DEFAULT '',
  UNIQUE KEY guild_name (name_key)
) ENGINE=InnoDB ROW_FORMAT=DYNAMIC;

CREATE TABLE IF NOT EXISTS guild_member (
  account_id INT UNSIGNED NOT NULL PRIMARY KEY,
  guild_id INT UNSIGNED NOT NULL,
  grade TINYINT UNSIGNED NOT NULL DEFAULT 0,
  xp_from BIGINT NOT NULL DEFAULT 0,
  KEY guild_grade (guild_id, grade),
  CONSTRAINT guild_gone FOREIGN KEY (guild_id) REFERENCES guild (id) ON DELETE CASCADE
) ENGINE=InnoDB ROW_FORMAT=DYNAMIC;

CREATE TABLE IF NOT EXISTS trail (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  at BIGINT NOT NULL,
  kind TINYINT UNSIGNED NOT NULL,
  icon SMALLINT UNSIGNED NOT NULL,
  account_id INT UNSIGNED NOT NULL,
  other_id INT UNSIGNED NOT NULL,
  text VARBINARY(400) NOT NULL,
  KEY trail_account (account_id, id),
  KEY trail_other (other_id, id),
  KEY trail_age (kind, at)
) ENGINE=InnoDB ROW_FORMAT=DYNAMIC;

DELETE FROM trail WHERE kind = 0 AND at < UNIX_TIMESTAMP() - 604800;

DELETE FROM trail WHERE kind > 0 AND at < UNIX_TIMESTAMP() - 7776000;

CREATE TABLE IF NOT EXISTS device (
  account_id INT UNSIGNED NOT NULL,
  digest BINARY(32) NOT NULL,
  used_at BIGINT NOT NULL,
  PRIMARY KEY (account_id, digest),
  KEY device_digest (digest)
) ENGINE=InnoDB ROW_FORMAT=DYNAMIC;

ALTER TABLE guild
  ADD COLUMN IF NOT EXISTS mascot INT UNSIGNED NOT NULL DEFAULT 0;
