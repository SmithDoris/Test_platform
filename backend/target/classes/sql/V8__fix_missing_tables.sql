-- Add tenant_id column to ai_model_config if not exists
ALTER TABLE ai_model_config ADD COLUMN IF NOT EXISTS tenant_id BIGINT;

-- Create ai_session table for AI conversation sessions
CREATE TABLE IF NOT EXISTS ai_session (
    id BIGINT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    session_uuid VARCHAR(64) NOT NULL,
    session_name VARCHAR(200),
    model_config_id BIGINT,
    provider VARCHAR(50),
    model_name VARCHAR(100),
    context_window INT DEFAULT 4096,
    used_tokens INT DEFAULT 0,
    max_context_messages INT DEFAULT 50,
    system_prompt TEXT,
    last_message_id BIGINT,
    message_count INT DEFAULT 0,
    status INT DEFAULT 1,
    deleted INT DEFAULT 0,
    create_time TIMESTAMP,
    update_time TIMESTAMP,
    create_by VARCHAR(64),
    update_by VARCHAR(64)
);

-- Create ai_message table for conversation messages
CREATE TABLE IF NOT EXISTS ai_message (
    id BIGINT PRIMARY KEY,
    session_id BIGINT NOT NULL,
    message_type VARCHAR(20) NOT NULL,
    role VARCHAR(20) NOT NULL,
    content TEXT,
    token_count INT DEFAULT 0,
    model VARCHAR(100),
    finish_reason VARCHAR(50),
    status INT DEFAULT 1,
    deleted INT DEFAULT 0,
    create_time TIMESTAMP,
    update_time TIMESTAMP,
    create_by VARCHAR(64),
    update_by VARCHAR(64)
);

-- Create sys_role table data if not exists
MERGE INTO sys_role (id, name, code, description, deleted, create_time, update_time, create_by, update_by)
KEY(id) VALUES(1, 'Administrator', 'ADMIN', 'System Administrator', 0, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'system', 'system');

MERGE INTO sys_role (id, name, code, description, deleted, create_time, update_time, create_by, update_by)
KEY(id) VALUES(2, 'Developer', 'DEV', 'Developer Role', 0, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'system', 'system');

MERGE INTO sys_role (id, name, code, description, deleted, create_time, update_time, create_by, update_by)
KEY(id) VALUES(3, 'Tester', 'TEST', 'Tester Role', 0, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'system', 'system');
