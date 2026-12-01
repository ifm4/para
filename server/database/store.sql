CREATE TABLE IF NOT EXISTS users (
id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
phone TEXT NOT NULL UNIQUE,
points_balance INTEGER NOT NULL DEFAULT 0
CHECK (points_balance >= 0)
);

CREATE TABLE IF NOT EXISTS products (
id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
name TEXT NOT NULL,
name_en TEXT NOT NULL DEFAULT '',
model TEXT NOT NULL UNIQUE,
brand TEXT NOT NULL,
description TEXT NOT NULL,
description_en TEXT NOT NULL DEFAULT '',
price NUMERIC(12, 2) NOT NULL CHECK (price > 0),
photo TEXT NOT NULL
DEFAULT '/static/products/photo-city.png',
is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS product_variants (
id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
product_id BIGINT NOT NULL REFERENCES products(id),
size INTEGER NOT NULL CHECK (size BETWEEN 36 AND 46),
stock INTEGER NOT NULL DEFAULT 0 CHECK (stock >= 0),
price NUMERIC(12, 2) CHECK (price > 0),
UNIQUE (product_id, size)
);

CREATE TABLE IF NOT EXISTS cart_items (
user_id BIGINT NOT NULL REFERENCES users(id),
variant_id BIGINT NOT NULL REFERENCES product_variants(id),
quantity INTEGER NOT NULL
CHECK (quantity BETWEEN 1 AND 99),
PRIMARY KEY (user_id, variant_id)
);

CREATE TABLE IF NOT EXISTS guest_carts (
id TEXT PRIMARY KEY CHECK (length(id) = 43),
expires_at TIMESTAMPTZ NOT NULL
DEFAULT CURRENT_TIMESTAMP + INTERVAL '8 hours',
merged_user_id BIGINT REFERENCES users(id)
);

CREATE INDEX IF NOT EXISTS guest_carts_expiry
ON guest_carts(expires_at);

CREATE TABLE IF NOT EXISTS guest_cart_items (
cart_id TEXT NOT NULL REFERENCES guest_carts(id) ON DELETE
CASCADE,
variant_id BIGINT NOT NULL REFERENCES product_variants(id),
quantity INTEGER NOT NULL CHECK (quantity BETWEEN 1 AND 99),
PRIMARY KEY (cart_id, variant_id)
);

CREATE TABLE IF NOT EXISTS orders (
id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
user_id BIGINT NOT NULL REFERENCES users(id),
checkout_token TEXT NOT NULL UNIQUE,
payment_required BOOLEAN NOT NULL DEFAULT FALSE,
created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
status TEXT NOT NULL DEFAULT 'new'
CHECK (status IN (
'new', 'accepted', 'rejected',
'completed', 'cancelled'
)),
recipient_name TEXT NOT NULL,
address TEXT NOT NULL,
subtotal NUMERIC(12, 2) NOT NULL CHECK (subtotal > 0),
points_spent INTEGER NOT NULL CHECK (points_spent >= 0),
total NUMERIC(12, 2) NOT NULL CHECK (total > 0),
points_earned INTEGER NOT NULL DEFAULT 0
CHECK (points_earned >= 0),
CHECK (total = subtotal - points_spent)
);

CREATE TABLE IF NOT EXISTS order_items (
id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
order_id BIGINT NOT NULL REFERENCES orders(id),
variant_id BIGINT NOT NULL REFERENCES product_variants(id),
name TEXT NOT NULL,
name_en TEXT NOT NULL DEFAULT '',
model TEXT NOT NULL,
size INTEGER NOT NULL,
quantity INTEGER NOT NULL
CHECK (quantity BETWEEN 1 AND 99),
unit_price NUMERIC(12, 2) NOT NULL CHECK (unit_price > 0),
photo TEXT NOT NULL
DEFAULT '/static/products/photo-city.png',
UNIQUE (order_id, variant_id)
);

CREATE TABLE IF NOT EXISTS points_ledger (
id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
user_id BIGINT NOT NULL REFERENCES users(id),
order_id BIGINT NOT NULL REFERENCES orders(id),
kind TEXT NOT NULL
CHECK (kind IN ('spend', 'refund', 'earn')),
amount INTEGER NOT NULL CHECK (amount <> 0),
created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
UNIQUE (order_id, kind)
);
