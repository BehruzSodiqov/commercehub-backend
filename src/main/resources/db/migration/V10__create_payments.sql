CREATE TABLE payments (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id BIGINT NOT NULL REFERENCES orders(id),

    provider VARCHAR(50) NOT NULL,
    provider_payment_id VARCHAR(255),
    payment_method VARCHAR(30) NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'PENDING',

    amount NUMERIC(14,2) NOT NULL,
    refunded_amount NUMERIC(14,2) NOT NULL DEFAULT 0,
    currency CHAR(3) NOT NULL DEFAULT 'USD',

    idempotency_key VARCHAR(100) NOT NULL UNIQUE,
    failure_reason TEXT,
    paid_at TIMESTAMPTZ,

    version BIGINT NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_payment_status CHECK (
        status IN (
            'PENDING', 'PROCESSING', 'SUCCEEDED',
            'FAILED', 'CANCELLED',
            'PARTIALLY_REFUNDED', 'REFUNDED'
        )
    ),

    CONSTRAINT chk_payment_amount CHECK (amount >= 0),

    CONSTRAINT chk_refunded_amount CHECK (
        refunded_amount >= 0 AND refunded_amount <= amount
    ),

    CONSTRAINT uq_provider_payment
        UNIQUE (provider, provider_payment_id)
);

CREATE INDEX idx_payments_order_id
    ON payments(order_id);

CREATE INDEX idx_payments_status
    ON payments(status);
