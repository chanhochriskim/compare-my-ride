DROP TABLE IF EXISTS event_qna CASCADE;

CREATE TABLE event_qna (
    qna_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    event_id   UUID NOT NULL REFERENCES events(event_id) ON DELETE CASCADE,
    user_id    UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    parent_id  UUID REFERENCES event_qna(qna_id) ON DELETE CASCADE, -- For threading Q&A
    content    TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),
    is_deleted BOOLEAN DEFAULT FALSE
);

-- Indexes for performance
CREATE INDEX idx_event_qna_event_id ON event_qna(event_id);
CREATE INDEX idx_event_qna_user_id ON event_qna(user_id);
CREATE INDEX idx_event_qna_parent_id ON event_qna(parent_id);
CREATE INDEX idx_event_qna_not_deleted ON event_qna(event_id) WHERE is_deleted = FALSE;
