-- ================================================================
-- Phase 3 Database Migration
-- V3__phase3_init.sql
-- ================================================================
-- This migration adds Phase 3 tables for:
--   - AI conversation/session management enhancement
--   - AI generation task orchestration
--   - AI usage quota and cost tracking
--   - Prompt template versioning
--   - Test case AI generation support
-- ================================================================

-- ================================================================
-- 1. Alter ai_conversation: Add 4 new fields for enhanced AI chat
-- ================================================================
ALTER TABLE ai_conversation ADD COLUMN IF NOT EXISTS session_uuid VARCHAR(100);
ALTER TABLE ai_conversation ADD COLUMN IF NOT EXISTS parent_message_id BIGINT;
ALTER TABLE ai_conversation ADD COLUMN IF NOT EXISTS token_usage INT DEFAULT 0;
ALTER TABLE ai_conversation ADD COLUMN IF NOT EXISTS cost DECIMAL(12,6) DEFAULT 0.000000;
ALTER TABLE ai_conversation ADD COLUMN IF NOT EXISTS model_config_id BIGINT;
ALTER TABLE ai_conversation ADD COLUMN IF NOT EXISTS response_time_ms BIGINT DEFAULT 0;
ALTER TABLE ai_conversation ADD COLUMN IF NOT EXISTS finish_reason VARCHAR(50);
-- Add index for session query
CREATE INDEX IF NOT EXISTS idx_ai_conversation_session ON ai_conversation(session_uuid);
CREATE INDEX IF NOT EXISTS idx_ai_conversation_user ON ai_conversation(user_id);

-- ================================================================
-- 2. Alter test_case: Add AI generation support fields
-- ================================================================
ALTER TABLE test_case ADD COLUMN IF NOT EXISTS ai_generated INT DEFAULT 0 COMMENT '0=manual, 1=ai_generated';
ALTER TABLE test_case ADD COLUMN IF NOT EXISTS ai_generation_task_id BIGINT COMMENT 'FK to ai_generation_task.id';
ALTER TABLE test_case ADD COLUMN IF NOT EXISTS ai_generation_prompt TEXT COMMENT 'Prompt used for AI generation';
ALTER TABLE test_case ADD COLUMN IF NOT EXISTS ai_confidence DECIMAL(5,4) COMMENT 'AI generation confidence score';
-- Add index for AI-generated case query
CREATE INDEX IF NOT EXISTS idx_test_case_ai ON test_case(ai_generated, ai_generation_task_id);

-- ================================================================
-- 3. Alter api_case: Add AI generation support fields
-- ================================================================
ALTER TABLE api_case ADD COLUMN IF NOT EXISTS ai_generated INT DEFAULT 0 COMMENT '0=manual, 1=ai_generated';
ALTER TABLE api_case ADD COLUMN IF NOT EXISTS ai_generation_task_id BIGINT COMMENT 'FK to ai_generation_task.id';
ALTER TABLE api_case ADD COLUMN IF NOT EXISTS ai_generation_prompt TEXT;
ALTER TABLE api_case ADD COLUMN IF NOT EXISTS ai_confidence DECIMAL(5,4);
CREATE INDEX IF NOT EXISTS idx_api_case_ai ON api_case(ai_generated, ai_generation_task_id);

-- ================================================================
-- 4. ai_session: Enhanced AI conversation session management
-- ================================================================
CREATE TABLE IF NOT EXISTS ai_session (
    id BIGINT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    session_uuid VARCHAR(100) NOT NULL UNIQUE COMMENT 'UUID for session identification',
    session_name VARCHAR(200) COMMENT 'User-defined session name',
    model_config_id BIGINT COMMENT 'AI model configuration used',
    provider VARCHAR(50) COMMENT 'AI provider name: openai, deepseek, kimi, zhipu',
    model_name VARCHAR(100) COMMENT 'Model name used in this session',
    context_window INT DEFAULT 4096 COMMENT 'Maximum context window size',
    used_tokens INT DEFAULT 0 COMMENT 'Total tokens used in session',
    max_context_messages INT DEFAULT 20 COMMENT 'Max messages to keep in context',
    system_prompt TEXT COMMENT 'System prompt for this session',
    last_message_id BIGINT COMMENT 'Last message ID in session',
    message_count INT DEFAULT 0 COMMENT 'Total message count',
    status INT DEFAULT 1 COMMENT '1=active, 0=archived',
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_by VARCHAR(64),
    update_by VARCHAR(64),
    INDEX idx_user_id (user_id),
    INDEX idx_session_uuid (session_uuid),
    INDEX idx_status (status),
    INDEX idx_create_time (create_time)
);

-- ================================================================
-- 5. ai_generation_task: AI generation task orchestration
-- ================================================================
CREATE TABLE IF NOT EXISTS ai_generation_task (
    id BIGINT PRIMARY KEY,
    task_uuid VARCHAR(100) NOT NULL UNIQUE COMMENT 'Unique task identifier',
    user_id BIGINT NOT NULL,
    project_id BIGINT COMMENT 'Target project ID',
    task_type VARCHAR(50) NOT NULL COMMENT 'case_gen, api_case_gen, grpc_case_gen, test_data_gen',
    prompt_template_id BIGINT COMMENT 'Prompt template used',
    prompt_template_version INT DEFAULT 1,
    input_content TEXT COMMENT 'User input content (requirement text, file content, etc.)',
    input_metadata TEXT COMMENT 'Additional input metadata as JSON',
    target_module_id BIGINT COMMENT 'Target module for generated cases',
    target_api_id BIGINT COMMENT 'Target API for api case generation',
    target_proto_id BIGINT COMMENT 'Target proto file for grpc case generation',
    status VARCHAR(32) DEFAULT 'pending' COMMENT 'pending, running, completed, failed, cancelled',
    progress INT DEFAULT 0 COMMENT 'Progress percentage 0-100',
    total_items INT DEFAULT 0 COMMENT 'Total items to generate',
    generated_items INT DEFAULT 0 COMMENT 'Items generated so far',
    result_content TEXT COMMENT 'Generated content',
    result_metadata TEXT COMMENT 'Generation result metadata as JSON',
    error_message VARCHAR(2000),
    model_config_id BIGINT COMMENT 'AI model used',
    provider VARCHAR(50),
    model_name VARCHAR(100),
    total_tokens INT DEFAULT 0,
    total_cost DECIMAL(12,6) DEFAULT 0.000000,
    estimated_cost DECIMAL(12,6),
    started_at TIMESTAMP,
    completed_at TIMESTAMP,
    cancelled_at TIMESTAMP,
    cancelled_by VARCHAR(64),
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_by VARCHAR(64),
    update_by VARCHAR(64),
    INDEX idx_task_uuid (task_uuid),
    INDEX idx_user_id (user_id),
    INDEX idx_project_id (project_id),
    INDEX idx_task_type (task_type),
    INDEX idx_status (status),
    INDEX idx_create_time (create_time)
);

-- ================================================================
-- 6. ai_usage_record: AI usage quota and cost tracking
-- ================================================================
CREATE TABLE IF NOT EXISTS ai_usage_record (
    id BIGINT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    project_id BIGINT COMMENT 'Project scope for quota tracking',
    model_config_id BIGINT NOT NULL,
    provider VARCHAR(50) NOT NULL COMMENT 'openai, deepseek, kimi, zhipu',
    model_name VARCHAR(100) NOT NULL,
    request_type VARCHAR(32) NOT NULL COMMENT 'chat, chat_stream, embed, case_gen',
    session_id BIGINT COMMENT 'AI session ID if applicable',
    conversation_id BIGINT COMMENT 'AI conversation ID',
    task_id BIGINT COMMENT 'AI generation task ID if applicable',
    prompt_tokens INT DEFAULT 0,
    completion_tokens INT DEFAULT 0,
    total_tokens INT DEFAULT 0,
    input_cost DECIMAL(12,6) DEFAULT 0.000000,
    output_cost DECIMAL(12,6) DEFAULT 0.000000,
    total_cost DECIMAL(12,6) DEFAULT 0.000000,
    latency_ms BIGINT DEFAULT 0 COMMENT 'Request latency in milliseconds',
    response_time_ms BIGINT DEFAULT 0,
    status VARCHAR(20) DEFAULT 'success' COMMENT 'success, error, timeout',
    error_message VARCHAR(1000),
    request_id VARCHAR(200) COMMENT 'Provider request ID for tracing',
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_user_id (user_id),
    INDEX idx_project_id (project_id),
    INDEX idx_model_config_id (model_config_id),
    INDEX idx_create_time (create_time),
    INDEX idx_provider_model (provider, model_name)
);

-- ================================================================
-- 7. ai_quota_config: User/project quota configuration
-- ================================================================
CREATE TABLE IF NOT EXISTS ai_quota_config (
    id BIGINT PRIMARY KEY,
    scope_type VARCHAR(32) NOT NULL COMMENT 'user, project, organization',
    scope_id BIGINT NOT NULL COMMENT 'user_id, project_id, or org_id',
    provider VARCHAR(50) NOT NULL COMMENT 'openai, deepseek, kimi, zhipu, or * for all',
    model_name VARCHAR(100) COMMENT 'Specific model or * for all',
    quota_type VARCHAR(32) NOT NULL COMMENT 'tokens, requests, cost',
    quota_limit BIGINT NOT NULL COMMENT 'Maximum allowed',
    quota_used BIGINT DEFAULT 0 COMMENT 'Current usage in period',
    quota_period VARCHAR(20) DEFAULT 'monthly' COMMENT 'monthly, daily, total',
    period_start TIMESTAMP,
    period_end TIMESTAMP,
    warning_threshold DECIMAL(5,4) DEFAULT 0.800000 COMMENT 'Alert at 80% usage',
    cost_per_1k_input DECIMAL(10,6) DEFAULT 0.000000 COMMENT 'Cost per 1K input tokens',
    cost_per_1k_output DECIMAL(10,6) DEFAULT 0.000000 COMMENT 'Cost per 1K output tokens',
    enabled INT DEFAULT 1,
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_by VARCHAR(64),
    update_by VARCHAR(64),
    UNIQUE KEY uk_scope_provider_model (scope_type, scope_id, provider, model_name),
    INDEX idx_scope (scope_type, scope_id)
);

-- ================================================================
-- 8. ai_prompt_template_version: Prompt template versioning
-- ================================================================
CREATE TABLE IF NOT EXISTS ai_prompt_template_version (
    id BIGINT PRIMARY KEY,
    template_id BIGINT NOT NULL COMMENT 'FK to ai_prompt_template.id',
    version INT NOT NULL,
    system_prompt TEXT NOT NULL,
    user_prompt_template TEXT,
    variables_schema TEXT COMMENT 'JSON schema for variables',
    output_schema TEXT COMMENT 'Expected output JSON schema',
    change_log TEXT COMMENT 'Version change description',
    is_active INT DEFAULT 0 COMMENT '1=currently active, 0=inactive',
    ab_test_weight INT DEFAULT 100 COMMENT 'A/B test traffic weight 0-100',
    usage_count INT DEFAULT 0 COMMENT 'Times this version was used',
    success_rate DECIMAL(5,4) DEFAULT 0.0000 COMMENT 'Success rate of generations',
    avg_tokens DECIMAL(10,2) DEFAULT 0.00 COMMENT 'Average tokens used',
    avg_latency_ms BIGINT DEFAULT 0 COMMENT 'Average response latency',
    good_rating_count INT DEFAULT 0 COMMENT 'User-rated good count',
    bad_rating_count INT DEFAULT 0 COMMENT 'User-rated bad count',
    created_by VARCHAR(64),
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uk_template_version (template_id, version),
    INDEX idx_template_id (template_id),
    INDEX idx_is_active (is_active)
);

-- ================================================================
-- 9. ai_generated_case: AI generated case review and management
-- ================================================================
CREATE TABLE IF NOT EXISTS ai_generated_case (
    id BIGINT PRIMARY KEY,
    task_id BIGINT NOT NULL COMMENT 'FK to ai_generation_task.id',
    project_id BIGINT NOT NULL,
    case_type VARCHAR(32) NOT NULL COMMENT 'test_case, api_case, grpc_case',
    generated_name VARCHAR(500) COMMENT 'AI generated case name',
    generated_content TEXT COMMENT 'Full generated case content',
    generated_data TEXT COMMENT 'Generated test data as JSON',
    case_no VARCHAR(64) COMMENT 'Assigned case number after acceptance',
    target_case_id BIGINT COMMENT 'FK to target case table after acceptance',
    original_case_id BIGINT COMMENT 'Original case ID if this is an update',
    similarity_score DECIMAL(5,4) COMMENT 'Similarity to existing cases (0-1)',
    similar_case_ids TEXT COMMENT 'JSON array of similar existing case IDs',
    confidence DECIMAL(5,4) COMMENT 'AI confidence score (0-1)',
    status VARCHAR(32) DEFAULT 'pending' COMMENT 'pending, approved, rejected, modified, accepted',
    review_comment VARCHAR(1000) COMMENT 'Review comment',
    reviewed_by VARCHAR(64),
    reviewed_at TIMESTAMP,
    accepted_at TIMESTAMP,
    accepted_by VARCHAR(64),
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_by VARCHAR(64),
    update_by VARCHAR(64),
    INDEX idx_task_id (task_id),
    INDEX idx_project_id (project_id),
    INDEX idx_case_type (case_type),
    INDEX idx_status (status),
    INDEX idx_create_time (create_time)
);

-- ================================================================
-- 10. ai_prompt_invocation_log: Prompt template usage statistics
-- ================================================================
CREATE TABLE IF NOT EXISTS ai_prompt_invocation_log (
    id BIGINT PRIMARY KEY,
    template_id BIGINT NOT NULL,
    template_version INT NOT NULL,
    user_id BIGINT,
    project_id BIGINT,
    request_id VARCHAR(200),
    input_tokens INT DEFAULT 0,
    output_tokens INT DEFAULT 0,
    total_tokens INT DEFAULT 0,
    latency_ms BIGINT DEFAULT 0,
    success INT DEFAULT 1 COMMENT '1=success, 0=failed',
    rating INT COMMENT 'User rating 1-5, NULL=not rated',
    error_type VARCHAR(100),
    error_message VARCHAR(1000),
    model_config_id BIGINT,
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_template_id (template_id),
    INDEX idx_template_version (template_id, template_version),
    INDEX idx_user_id (user_id),
    INDEX idx_create_time (create_time)
);

-- ================================================================
-- 11. ai_conversation_message: Enhanced message storage
-- ================================================================
CREATE TABLE IF NOT EXISTS ai_conversation_message (
    id BIGINT PRIMARY KEY,
    session_id BIGINT NOT NULL COMMENT 'FK to ai_session.id',
    message_uuid VARCHAR(100) NOT NULL UNIQUE,
    parent_message_uuid VARCHAR(100) COMMENT 'Parent message UUID for threading',
    role VARCHAR(20) NOT NULL COMMENT 'system, user, assistant',
    content TEXT NOT NULL,
    token_count INT DEFAULT 0,
    model VARCHAR(100),
    finish_reason VARCHAR(50),
    citations TEXT COMMENT 'JSON array of citations if any',
    attachments TEXT COMMENT 'JSON array of attached files',
    metadata TEXT COMMENT 'Additional message metadata',
    status VARCHAR(20) DEFAULT 'active' COMMENT 'active, deleted',
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_session_id (session_id),
    INDEX idx_message_uuid (message_uuid),
    INDEX idx_parent_uuid (parent_message_uuid),
    INDEX idx_create_time (create_time)
);

-- ================================================================
-- 12. Seed data: Default quota configurations
-- ================================================================
INSERT INTO ai_quota_config (id, scope_type, scope_id, provider, model_name, quota_type, quota_limit, quota_period, cost_per_1k_input, cost_per_1k_output, enabled, create_by, update_by) VALUES
-- Default user quotas (for all users)
(1, 'user', 0, '*', '*', 'tokens', 1000000, 'monthly', 0.000000, 0.000000, 1, 'system', 'system'),
-- Default project quotas (for all projects)
(2, 'project', 0, '*', '*', 'tokens', 5000000, 'monthly', 0.000000, 0.000000, 1, 'system', 'system');

-- ================================================================
-- 13. Seed data: AI model price reference (for cost calculation)
-- ================================================================
-- Note: These are reference prices. Actual prices should be configured per model_config
-- Prices are in USD per 1M tokens
INSERT INTO ai_model_config (id, name, provider, model_name, base_url, max_tokens, temperature, timeout_seconds, description, enabled, is_default, status, create_by, update_by)
SELECT 1000, name, provider, model_name, base_url, max_tokens, temperature, timeout_seconds, description, enabled, is_default, status, 'system', 'system'
FROM ai_model_config WHERE 1=0;
