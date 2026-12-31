-- Run after database/schema.sql. Safe to run more than once on skillbridge_v2.
ALTER TABLE user_profiles ADD COLUMN IF NOT EXISTS learning_goals TEXT;
ALTER TABLE user_profiles ADD COLUMN IF NOT EXISTS updated_at TIMESTAMP NOT NULL DEFAULT now();
ALTER TABLE learning_requests ADD COLUMN IF NOT EXISTS message VARCHAR(500);
ALTER TABLE sessions ADD COLUMN IF NOT EXISTS updated_at TIMESTAMP NOT NULL DEFAULT now();
ALTER TABLE transactions ADD COLUMN IF NOT EXISTS transaction_type VARCHAR(12) NOT NULL DEFAULT 'CREDIT';
ALTER TABLE transactions ADD COLUMN IF NOT EXISTS status VARCHAR(12) NOT NULL DEFAULT 'COMPLETED';
ALTER TABLE transactions ADD COLUMN IF NOT EXISTS reference_key VARCHAR(120);
CREATE UNIQUE INDEX IF NOT EXISTS transactions_reference_uq ON transactions(user_id,reference_key) WHERE reference_key IS NOT NULL;
CREATE INDEX IF NOT EXISTS learning_requests_receiver_status_idx ON learning_requests(receiver_id,status);
CREATE INDEX IF NOT EXISTS sessions_starts_at_idx ON sessions(starts_at);
CREATE INDEX IF NOT EXISTS notifications_user_read_idx ON notifications(user_id,is_read,created_at DESC);
CREATE INDEX IF NOT EXISTS posts_created_at_idx ON posts(created_at DESC);
CREATE INDEX IF NOT EXISTS user_skills_skill_type_idx ON user_skills(skill_id,type);

CREATE TABLE IF NOT EXISTS password_resets(
 id BIGSERIAL PRIMARY KEY,user_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 token_hash CHAR(64) NOT NULL UNIQUE,expires_at TIMESTAMP NOT NULL,used_at TIMESTAMP,created_at TIMESTAMP NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS password_resets_expiry_idx ON password_resets(expires_at);
CREATE TABLE IF NOT EXISTS certificates(
 id BIGSERIAL PRIMARY KEY,certificate_code VARCHAR(64) NOT NULL UNIQUE,user_id INT NOT NULL REFERENCES users(id),
 skill_id INT REFERENCES skills(id),session_id INT REFERENCES sessions(id),issued_at TIMESTAMP NOT NULL DEFAULT now(),
 status VARCHAR(12) NOT NULL DEFAULT 'VALID' CHECK(status IN('VALID','REVOKED')),pdf_path TEXT,
 CONSTRAINT certificate_session_uq UNIQUE(session_id)
);
CREATE TABLE IF NOT EXISTS certificate_events(
 id BIGSERIAL PRIMARY KEY,certificate_id BIGINT NOT NULL REFERENCES certificates(id) ON DELETE CASCADE,
 admin_id INT REFERENCES users(id),event VARCHAR(20) NOT NULL CHECK(event IN('ISSUED','REVOKED')),note VARCHAR(500),created_at TIMESTAMP NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS achievement_events(
 id BIGSERIAL PRIMARY KEY,user_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 badge_id INT NOT NULL REFERENCES badges(id) ON DELETE CASCADE,earned_at TIMESTAMP NOT NULL DEFAULT now(),UNIQUE(user_id,badge_id)
);
CREATE TABLE IF NOT EXISTS resource_uploads(
 id BIGSERIAL PRIMARY KEY,resource_id INT NOT NULL REFERENCES resources(id) ON DELETE CASCADE,
 original_name VARCHAR(255) NOT NULL,stored_name VARCHAR(255) NOT NULL UNIQUE,mime_type VARCHAR(120) NOT NULL,
 size_bytes BIGINT NOT NULL CHECK(size_bytes BETWEEN 1 AND 10485760),created_at TIMESTAMP NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS post_comments(
 id BIGSERIAL PRIMARY KEY,post_id INT NOT NULL REFERENCES posts(id) ON DELETE CASCADE,
 user_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,content VARCHAR(1000) NOT NULL,
 created_at TIMESTAMP NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS admin_audit_log(
 id BIGSERIAL PRIMARY KEY,admin_id INT NOT NULL REFERENCES users(id),action VARCHAR(100) NOT NULL,
 target_type VARCHAR(50),target_id VARCHAR(80),details TEXT,created_at TIMESTAMP NOT NULL DEFAULT now()
);

INSERT INTO badges(name,rule,target) VALUES
 ('First Steps','COMPLETED_SESSIONS',1),('Active Learner','COMPLETED_SESSIONS',5),
 ('Knowledge Sharer','TEACH_SKILLS',3),('Community Contributor','COMMUNITY_POSTS',5)
ON CONFLICT(name) DO NOTHING;
