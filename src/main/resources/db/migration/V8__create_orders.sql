CREATE TABLE orders (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_number VARCHAR(50) NOT NULL UNIQUE,
    user_id BIGINT NOT NULL REFERENCES users(id),

    status VARCHAR(30) NOT NULL DEFAULT 'PENDING',

    subtotal NUMERIC(14,2) NOT NULL,
    shipping_fee NUMERIC(14,2) NOT NULL DEFAULT 0,
    discount NUMERIC(14,2) NOT NULL DEFAULT 0,
    total_amount NUMERIC(14,2) NOT NULL,
    currency CHAR(3) NOT NULL DEFAULT 'USD',

    shipping_address JSONB NOT NULL,
    tracking_number VARCHAR(100),

    idempotency_key VARCHAR(100) NOT NULL,
    version BIGINT NOT NULL DEFAULT 0,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_order_status CHECK (
        status IN (
            'PENDING', 'CONFIRMED', 'PROCESSING',
            'SHIPPED', 'DELIVERED', 'CANCELLED'
        )
    ),

    CONSTRAINT chk_order_amounts CHECK (
        subtotal >= 0 AND
        shipping_fee >= 0 AND
        discount >= 0 AND
        total_amount >= 0
    ),

    CONSTRAINT chk_order_total CHECK (
        total_amount = subtotal + shipping_fee - discount
    ),

    CONSTRAINT uq_order_idempotency
        UNIQUE (user_id, idempotency_key)
);

CREATE INDEX idx_orders_user_created
    ON orders(user_id, created_at DESC);

CREATE INDEX idx_orders_status
    ON orders(status);
