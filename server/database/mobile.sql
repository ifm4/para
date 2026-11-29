ALTER TABLE products ADD COLUMN IF NOT EXISTS cache_version BIGINT NOT NULL DEFAULT 1;

CREATE TABLE IF NOT EXISTS mobile_sessions (
token_hash TEXT PRIMARY KEY,
role TEXT NOT NULL CHECK (role IN ('guest', 'customer', 'staff')),
user_id BIGINT REFERENCES users(id),
guest_cart_id TEXT REFERENCES guest_carts(id) ON DELETE CASCADE,
expires_at TIMESTAMPTZ NOT NULL,
CHECK ((role = 'customer') = (user_id IS NOT NULL)),
CHECK ((role = 'guest') = (guest_cart_id IS NOT NULL))
);

CREATE TABLE IF NOT EXISTS mobile_auth_challenges (
token_hash TEXT PRIMARY KEY,
role TEXT NOT NULL CHECK (role IN ('customer', 'staff')),
phone TEXT NOT NULL,
session_hash TEXT,
code_hash TEXT NOT NULL,
expires_at TIMESTAMPTZ NOT NULL,
attempts INTEGER NOT NULL DEFAULT 0 CHECK (attempts >= 0)
);

CREATE TABLE IF NOT EXISTS mobile_auth_limits (
identity_hash TEXT PRIMARY KEY,
failures INTEGER NOT NULL DEFAULT 0 CHECK (failures >= 0),
blocked_until TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS mobile_session_expiry ON
mobile_sessions(expires_at);
CREATE INDEX IF NOT EXISTS mobile_challenge_expiry ON
mobile_auth_challenges(expires_at);