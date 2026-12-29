-- Yarr! 07 accounts (Cloudflare D1, SQLite). Run once on a new database; safe to run again.
-- Nothing here names a person: an account is an id the player made up, hashes, and the game's progress.

-- one row per account. pw and rc are HMAC-SHA256 hashes keyed with the worker's secret (PEPPER): of the key the game
-- stretches from the password (PBKDF2, in the game, so the password itself never comes here), and of the recovery code
CREATE TABLE IF NOT EXISTS users (
  id TEXT PRIMARY KEY,               -- the sign-in id, lower case: a-z 0-9 _ (3 to 16)
  salt TEXT NOT NULL,                -- 16 random bytes, hex
  pw TEXT NOT NULL,                  -- HMAC(PEPPER, "pw|" salt "|" key), hex
  rc TEXT NOT NULL,                  -- HMAC(PEPPER, "rc|" salt "|" recovery code), hex
  kdf INTEGER NOT NULL DEFAULT 1,    -- which stretching the game used for the key (1: PBKDF2-HMAC-SHA256, 100,000 rounds)
  created INTEGER NOT NULL,          -- seconds since 1970
  seen INTEGER NOT NULL              -- the last sign-in
) STRICT;

-- a device signed in: the SHA-256 of its token (the token itself is only on the device)
CREATE TABLE IF NOT EXISTS sessions (
  tok TEXT PRIMARY KEY,
  user TEXT NOT NULL,
  created INTEGER NOT NULL,
  seen INTEGER NOT NULL
) STRICT;
CREATE INDEX IF NOT EXISTS sessions_user ON sessions (user);
CREATE INDEX IF NOT EXISTS sessions_seen ON sessions (seen);

-- the progress: the game's save as JSON, and how many times it has been written (rev), so two devices do not
-- overwrite each other without the player being asked
CREATE TABLE IF NOT EXISTS saves (
  user TEXT PRIMARY KEY,
  data TEXT NOT NULL,
  rev INTEGER NOT NULL,
  updated INTEGER NOT NULL
) STRICT;

-- wrong tries, counted for a while: by id and by a hash of the caller's address (never the address itself)
CREATE TABLE IF NOT EXISTS tries (
  k TEXT PRIMARY KEY,
  n INTEGER NOT NULL,
  until INTEGER NOT NULL
) STRICT;
CREATE INDEX IF NOT EXISTS tries_until ON tries (until);

-- coins bought (1.86.0, the coin shop: src/shop.js): an order the game made, and how it went. The payment is Toss Payments': here
-- only its key, never a card or anything else of the buyer's. kept: the coins the account holds from it (0 till paid, all of them
-- once paid, fewer after a refund); an account deleted leaves its orders under a name no new account can have. Since 1.118.0 the
-- game's own money is sold as well (kind 'cash': coins and kept are then won of the game's), and an order can be a gift (payer)
CREATE TABLE IF NOT EXISTS orders (
  id TEXT PRIMARY KEY,               -- the game's new id: y7 and 24 hex digits
  user TEXT NOT NULL,                -- the account that gets it
  coins INTEGER NOT NULL,            -- the pack: 1, 3, 10, 30 or 100 coins; of the game's money 50000, 150000, 500000, 1500000 or 5000000
  kept INTEGER NOT NULL,             -- the coins the account holds from it
  cur TEXT NOT NULL,                 -- KRW or USD
  amount TEXT NOT NULL,              -- as Toss is asked for it: '500', '0.33'
  mode TEXT NOT NULL,                -- test or live: the keys it was made with
  state TEXT NOT NULL,               -- new, paying, paid, failed, refunded, expired, check
  pkey TEXT,                         -- Toss's paymentKey, once its window is through
  method TEXT,                       -- how it was paid, as Toss names it
  note TEXT,                         -- why it did not go through (Toss's code)
  created INTEGER NOT NULL,
  updated INTEGER NOT NULL,
  paid INTEGER,                      -- when it was paid (1.91.0, the coin history: kept through a refund, which sets updated)
  kind TEXT NOT NULL DEFAULT 'coin', -- coin, or cash: the game's money (1.118.0)
  payer TEXT                         -- a gift: the account that pays for it (1.118.0; NULL: the one that gets it)
) STRICT;
-- (a database made before 1.91.0 has no paid: put it in once, before the server of 1.91.0 goes up:
--  ALTER TABLE orders ADD COLUMN paid INTEGER;
--  UPDATE orders SET paid = updated WHERE paid IS NULL AND state = 'paid';)
-- (a database made before 1.118.0 has no kind and no payer: put them in once, before the server of 1.118.0 goes up:
--  ALTER TABLE orders ADD COLUMN kind TEXT NOT NULL DEFAULT 'coin';
--  ALTER TABLE orders ADD COLUMN payer TEXT;
--  and then this file again, for the index below)
CREATE INDEX IF NOT EXISTS orders_user ON orders (user, created);
CREATE INDEX IF NOT EXISTS orders_payer ON orders (payer, created);
CREATE INDEX IF NOT EXISTS orders_state ON orders (state, updated);

-- money and coins handed to a friend (1.120.0, src/give.js): one row, one hand-over, written once and never changed; what it moved, by
-- the giver's pocket it came out of. won and free are the friend's as wgot and got, the rest as what it was. The first four have a
-- day's limit. An account deleted leaves its rows, for others' coins hang on them, under a name no new account can have. (Put this
-- table in before the server of 1.120.0 goes up: this file again, it is safe to run)
CREATE TABLE IF NOT EXISTS gives (
  id TEXT PRIMARY KEY,               -- the game's new name for it: y791fe and 20 hex digits
  giver TEXT NOT NULL,
  taker TEXT NOT NULL,
  day INTEGER NOT NULL,              -- the day in Korea, counted from 1970-01-01 (the limits are a day's)
  at INTEGER NOT NULL,               -- when: milliseconds since 1970
  won INTEGER NOT NULL,              -- of the money the game paid him
  free INTEGER NOT NULL,             -- of the free coins: five at first and one a day
  wgot INTEGER NOT NULL,             -- of the money friends had handed over to him (their won and wgot)
  got INTEGER NOT NULL,              -- of the coins friends had handed over to him (their free and got)
  cash INTEGER NOT NULL,             -- of the game's money bought
  tcash INTEGER NOT NULL,            -- ...bought in a test
  buy INTEGER NOT NULL,              -- of the coins bought
  tbuy INTEGER NOT NULL              -- ...bought in a test
) STRICT;
CREATE INDEX IF NOT EXISTS gives_giver ON gives (giver, day);
CREATE INDEX IF NOT EXISTS gives_taker ON gives (taker, day);
