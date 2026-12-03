CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE TABLE IF NOT EXISTS sellers(id TEXT PRIMARY KEY, name TEXT NOT NULL, email TEXT UNIQUE NOT NULL, status TEXT NOT NULL DEFAULT 'PENDING' CHECK(status IN ('PENDING','ACTIVE','SUSPENDED')), created_at TIMESTAMPTZ DEFAULT now());
CREATE TABLE IF NOT EXISTS products(id TEXT PRIMARY KEY, seller_id TEXT REFERENCES sellers(id), name TEXT NOT NULL, description TEXT NOT NULL DEFAULT '', category TEXT NOT NULL, image_url TEXT NOT NULL DEFAULT '', active BOOLEAN NOT NULL DEFAULT true, created_at TIMESTAMPTZ DEFAULT now());
CREATE TABLE IF NOT EXISTS skus(id TEXT PRIMARY KEY, product_id TEXT NOT NULL REFERENCES products(id), code TEXT UNIQUE NOT NULL, variant JSONB NOT NULL DEFAULT '{}', price_cents INTEGER NOT NULL CHECK(price_cents>=0), stock INTEGER NOT NULL DEFAULT 0 CHECK(stock>=0));
CREATE TABLE IF NOT EXISTS customers(id TEXT PRIMARY KEY, email TEXT UNIQUE NOT NULL, name TEXT NOT NULL);
CREATE TABLE IF NOT EXISTS carts(id UUID PRIMARY KEY DEFAULT gen_random_uuid(), customer_id TEXT NOT NULL REFERENCES customers(id), updated_at TIMESTAMPTZ DEFAULT now());
CREATE TABLE IF NOT EXISTS cart_items(cart_id UUID REFERENCES carts(id) ON DELETE CASCADE, sku_id TEXT REFERENCES skus(id), quantity INTEGER NOT NULL CHECK(quantity>0), PRIMARY KEY(cart_id,sku_id));
CREATE TABLE IF NOT EXISTS orders(id UUID PRIMARY KEY DEFAULT gen_random_uuid(), customer_id TEXT NOT NULL REFERENCES customers(id), status TEXT NOT NULL DEFAULT 'PENDING_PAYMENT' CHECK(status IN ('PENDING_PAYMENT','PAID','PROCESSING','PARTIALLY_FULFILLED','SHIPPED','DELIVERED','CANCELLED','REFUND_PENDING','REFUNDED')), subtotal_cents INTEGER NOT NULL, total_cents INTEGER NOT NULL, created_at TIMESTAMPTZ DEFAULT now());
CREATE TABLE IF NOT EXISTS order_items(id UUID PRIMARY KEY DEFAULT gen_random_uuid(), order_id UUID REFERENCES orders(id) ON DELETE CASCADE, sku_id TEXT REFERENCES skus(id), seller_id TEXT REFERENCES sellers(id), quantity INTEGER NOT NULL, unit_price_cents INTEGER NOT NULL);
CREATE TABLE IF NOT EXISTS stock_ledger(id UUID PRIMARY KEY DEFAULT gen_random_uuid(), sku_id TEXT REFERENCES skus(id), order_id UUID REFERENCES orders(id), movement TEXT NOT NULL, quantity INTEGER NOT NULL, idempotency_key TEXT UNIQUE NOT NULL, created_at TIMESTAMPTZ DEFAULT now());
CREATE TABLE IF NOT EXISTS reservations(id UUID PRIMARY KEY DEFAULT gen_random_uuid(), order_id UUID REFERENCES orders(id), sku_id TEXT REFERENCES skus(id), quantity INTEGER NOT NULL, status TEXT NOT NULL DEFAULT 'RESERVED', expires_at TIMESTAMPTZ NOT NULL, UNIQUE(order_id,sku_id));
CREATE TABLE IF NOT EXISTS webhook_events(provider_event_id TEXT PRIMARY KEY, event_type TEXT NOT NULL, processed_at TIMESTAMPTZ DEFAULT now());
CREATE TABLE IF NOT EXISTS returns(id UUID PRIMARY KEY DEFAULT gen_random_uuid(), order_id UUID REFERENCES orders(id), customer_id TEXT NOT NULL, reason TEXT NOT NULL, status TEXT NOT NULL DEFAULT 'REQUESTED', created_at TIMESTAMPTZ DEFAULT now());
CREATE TABLE IF NOT EXISTS reviews(id UUID PRIMARY KEY DEFAULT gen_random_uuid(), product_id TEXT REFERENCES products(id), customer_id TEXT NOT NULL, rating INTEGER CHECK(rating BETWEEN 1 AND 5), body TEXT NOT NULL, created_at TIMESTAMPTZ DEFAULT now());
CREATE TABLE IF NOT EXISTS promotions(id TEXT PRIMARY KEY, code TEXT UNIQUE NOT NULL, discount_percent INTEGER CHECK(discount_percent BETWEEN 1 AND 90), active BOOLEAN DEFAULT true);
CREATE TABLE IF NOT EXISTS payments(id UUID PRIMARY KEY DEFAULT gen_random_uuid(), order_id UUID REFERENCES orders(id), provider TEXT NOT NULL DEFAULT 'sandbox', provider_payment_id TEXT UNIQUE, amount_cents INTEGER NOT NULL, status TEXT NOT NULL DEFAULT 'PENDING');
CREATE TABLE IF NOT EXISTS settlements(id UUID PRIMARY KEY DEFAULT gen_random_uuid(), seller_id TEXT REFERENCES sellers(id), order_id UUID REFERENCES orders(id), amount_cents INTEGER NOT NULL, status TEXT NOT NULL DEFAULT 'PENDING');
INSERT INTO sellers(id,name,email,status) VALUES ('seller-demo','Demo Seller','seller@example.test','ACTIVE') ON CONFLICT DO NOTHING;
INSERT INTO customers(id,email,name) VALUES ('customer-demo','customer@example.test','Demo Customer') ON CONFLICT DO NOTHING;
INSERT INTO products(id,seller_id,name,description,category,image_url) VALUES
('p-mug','seller-demo','Minimal Ceramic Mug','A durable everyday ceramic coffee mug.','Home','https://images.unsplash.com/photo-1514228742587-6b1558fcca3d?w=700'),
('p-bag','seller-demo','Canvas Everyday Tote','Reusable cotton canvas tote bag.','Accessories','https://images.unsplash.com/photo-1590879199780-4a7b4f5e7e1d?w=700'),
('p-lamp','seller-demo','Desk Ambient Lamp','Warm ambient lamp for your workspace.','Home','https://images.unsplash.com/photo-1507473885765-e6ed057f782c?w=700') ON CONFLICT DO NOTHING;
INSERT INTO skus(id,product_id,code,variant,price_cents,stock) VALUES ('sku-mug','p-mug','MUG-WHT-01','{"color":"White","size":"350ml"}',799,12),('sku-bag','p-bag','BAG-NAT-01','{"color":"Natural","size":"One size"}',1299,8),('sku-lamp','p-lamp','LAMP-BLK-01','{"color":"Black"}',2499,4) ON CONFLICT DO NOTHING;
CREATE INDEX IF NOT EXISTS idx_products_category ON products(category);
CREATE INDEX IF NOT EXISTS idx_skus_product ON skus(product_id);
CREATE INDEX IF NOT EXISTS idx_orders_customer ON orders(customer_id,created_at DESC);
CREATE INDEX IF NOT EXISTS idx_reservations_expiry ON reservations(expires_at) WHERE status='RESERVED';
