CREATE TABLE outbox_events (
    id UUID PRIMARY KEY,
    aggregate_type VARCHAR(100) NOT NULL,
    aggregate_id VARCHAR(100) NOT NULL,
    event_type VARCHAR(100) NOT NULL,
    payload JSONB NOT NULL,

    status VARCHAR(20) NOT NULL DEFAULT 'PENDING',
    retry_count INTEGER NOT NULL DEFAULT 0,
    next_retry_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    last_error TEXT,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    published_at TIMESTAMPTZ,

    CONSTRAINT chk_outbox_status CHECK (
        status IN ('PENDING', 'PUBLISHED', 'FAILED')
    ),

    CONSTRAINT chk_outbox_retry
        CHECK (retry_count >= 0)
);

CREATE INDEX idx_outbox_pending
    ON outbox_events(next_retry_at, created_at)
    WHERE status = 'PENDING';
