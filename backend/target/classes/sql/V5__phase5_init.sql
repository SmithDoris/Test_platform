-- ================================================================
-- Phase 5 Database Migration
-- V5__phase5_init.sql
-- ================================================================
-- This migration adds Phase 5 tables for:
--   - Multi-tenancy (E5): tenant isolation with tenant_id
--   - RBAC (E1): role-based access control
--   - Audit Log (E2): full-platform write operation audit
--   - Config Center (E9): system configuration management
--   - Quota Management (E6): resource quota control
--   - ALM Sync (D5): Jira/TAPD/禅道 integration
--   - TIA (D6): Test Impact Analysis
--   - Observability (D7): APM trace integration
--   - Canary Validator (D8): gray release validation
--   - Batch Operations (E7): batch import/export
--   - i18n (E8): internationalization
-- ================================================================

-- ================================================================
-- 0. Add tenant_id to all existing business tables (Phase 1-4)
-- ================================================================
-- Add tenant_id column to existing tables if not exists
ALTER TABLE sys_user ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE sys_role ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE sys_menu ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE sys_organization ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE test_project ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE test_module ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE test_case ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE test_plan ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE test_plan_case ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE test_bug ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE test_bug_history ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE api_definition ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE api_http_definition ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE api_case ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE api_scenario ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE api_assertion ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE env_config ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE mock_config ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE schedule_task ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE test_report ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE ai_model_config ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE ai_prompt_template ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE ai_session ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE ai_conversation ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE ai_usage_record ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE trigger_token ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE trigger_record ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE ci_build_record ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE quality_gate_rule ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE quality_gate_evaluation ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE notify_channel ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE notify_record ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE dashboard_aggregate ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE proto_file ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE api_grpc_definition ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE api_workflow ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE workflow_step ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE scenario_execution_log ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE scenario_execution_step ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE data_source ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE workflow_template ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE execution_variable_context ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE ai_generation_task ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE ai_quota_config ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE ai_prompt_template_version ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE ai_generated_case ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE ai_prompt_invocation_log ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE ai_conversation_message ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE api_import_task ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE ai_testdata_record ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE ai_case_review ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE data_template ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE data_generator_config ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE data_desensitization_rule ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE ai_data_generation_task ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE api_dependency ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE api_dependency_confirmed ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE ai_scenario_generation_task ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE ai_mock_template ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE ai_root_cause_analysis ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE ai_case_review_task ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE ai_case_review_result ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE contract_baseline ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE contract_check_result ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE response_diff_task ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE data_snapshot ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE param_combination_task ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE ai_report_summary ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;

-- Create indexes for tenant_id on all tables
CREATE INDEX IF NOT EXISTS idx_tenant_user ON sys_user(tenant_id);
CREATE INDEX IF NOT EXISTS idx_tenant_role ON sys_role(tenant_id);
CREATE INDEX IF NOT EXISTS idx_tenant_org ON sys_organization(tenant_id);
CREATE INDEX IF NOT EXISTS idx_tenant_project ON test_project(tenant_id);
CREATE INDEX IF NOT EXISTS idx_tenant_module ON test_module(tenant_id);
CREATE INDEX IF NOT EXISTS idx_tenant_case ON test_case(tenant_id);
CREATE INDEX IF NOT EXISTS idx_tenant_plan ON test_plan(tenant_id);
CREATE INDEX IF NOT EXISTS idx_tenant_bug ON test_bug(tenant_id);
CREATE INDEX IF NOT EXISTS idx_tenant_api ON api_definition(tenant_id);
CREATE INDEX IF NOT EXISTS idx_tenant_api_case ON api_case(tenant_id);
CREATE INDEX IF NOT EXISTS idx_tenant_api_scenario ON api_scenario(tenant_id);
CREATE INDEX IF NOT EXISTS idx_tenant_env ON env_config(tenant_id);
CREATE INDEX IF NOT EXISTS idx_tenant_mock ON mock_config(tenant_id);
CREATE INDEX IF NOT EXISTS idx_tenant_report ON test_report(tenant_id);
CREATE INDEX IF NOT EXISTS idx_tenant_trigger_token ON trigger_token(tenant_id);
CREATE INDEX IF NOT EXISTS idx_tenant_trigger_record ON trigger_record(tenant_id);
CREATE INDEX IF NOT EXISTS idx_tenant_ci_build ON ci_build_record(tenant_id);
CREATE INDEX IF NOT EXISTS idx_tenant_quality_gate ON quality_gate_rule(tenant_id);
CREATE INDEX IF NOT EXISTS idx_tenant_notify_channel ON notify_channel(tenant_id);
CREATE INDEX IF NOT EXISTS idx_tenant_notify_record ON notify_record(tenant_id);
CREATE INDEX IF NOT EXISTS idx_tenant_dashboard ON dashboard_aggregate(tenant_id);
CREATE INDEX IF NOT EXISTS idx_tenant_workflow ON api_workflow(tenant_id);
CREATE INDEX IF NOT EXISTS idx_tenant_scenario_log ON scenario_execution_log(tenant_id);
CREATE INDEX IF NOT EXISTS idx_tenant_data_source ON data_source(tenant_id);

-- ================================================================
-- 1. sys_tenant: Tenant management table
-- ================================================================
CREATE TABLE IF NOT EXISTS sys_tenant (
    id BIGINT PRIMARY KEY,
    tenant_code VARCHAR(50) NOT NULL UNIQUE COMMENT 'Tenant code for identification',
    tenant_name VARCHAR(200) NOT NULL COMMENT 'Tenant display name',
    tenant_type VARCHAR(32) DEFAULT 'standard' COMMENT 'standard, enterprise, trial',
    contact_name VARCHAR(100),
    contact_email VARCHAR(100),
    contact_phone VARCHAR(50),
    status INT DEFAULT 1 COMMENT '1=active, 0=inactive',
    logo_url VARCHAR(500),
    website VARCHAR(200),
    max_users INT DEFAULT 100 COMMENT 'Maximum users allowed',
    max_projects INT DEFAULT 10 COMMENT 'Maximum projects allowed',
    max_storage_mb BIGINT DEFAULT 1024 COMMENT 'Maximum storage in MB',
    expire_time TIMESTAMP COMMENT 'Subscription expiration time',
    created_by VARCHAR(64),
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uk_tenant_code (tenant_code),
    INDEX idx_tenant_status (status),
    INDEX idx_tenant_expire (expire_time)
);

-- ================================================================
-- 2. sys_permission: Permission definition table
-- ================================================================
CREATE TABLE IF NOT EXISTS sys_permission (
    id BIGINT PRIMARY KEY,
    permission_code VARCHAR(100) NOT NULL UNIQUE COMMENT 'Permission identifier',
    permission_name VARCHAR(100) NOT NULL COMMENT 'Permission display name',
    permission_type VARCHAR(32) DEFAULT 'menu' COMMENT 'menu, button, api, data',
    resource_type VARCHAR(50) COMMENT 'test_case, api, bug, report, etc.',
    description VARCHAR(500),
    parent_id BIGINT DEFAULT 0,
    sort_order INT DEFAULT 0,
    status INT DEFAULT 1 COMMENT '1=enabled, 0=disabled',
    is_system INT DEFAULT 0 COMMENT '1=system built-in, 0=user defined',
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_by VARCHAR(64),
    update_by VARCHAR(64),
    UNIQUE KEY uk_permission_code (permission_code),
    INDEX idx_permission_type (permission_type),
    INDEX idx_parent_id (parent_id),
    INDEX idx_status (status)
);

-- ================================================================
-- 3. sys_role: Enhanced role table with more fields
-- ================================================================
ALTER TABLE sys_role ADD COLUMN IF NOT EXISTS tenant_id BIGINT DEFAULT 1;
ALTER TABLE sys_role ADD COLUMN IF NOT EXISTS role_level INT DEFAULT 0 COMMENT 'Role level for hierarchy';
ALTER TABLE sys_role ADD COLUMN IF NOT EXISTS is_system INT DEFAULT 0 COMMENT '1=system role';
ALTER TABLE sys_role ADD COLUMN IF NOT EXISTS data_scope VARCHAR(50) DEFAULT 'own' COMMENT 'own, dept, all';

-- ================================================================
-- 4. sys_role_permission: Role-permission mapping
-- ================================================================
CREATE TABLE IF NOT EXISTS sys_role_permission (
    id BIGINT PRIMARY KEY,
    role_id BIGINT NOT NULL,
    permission_id BIGINT NOT NULL,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_role_permission (role_id, permission_id),
    INDEX idx_role_id (role_id),
    INDEX idx_permission_id (permission_id)
);

-- ================================================================
-- 5. audit_log_detail: Enhanced audit log with ClickHouse support
-- ================================================================
CREATE TABLE IF NOT EXISTS audit_log_detail (
    id BIGINT PRIMARY KEY,
    tenant_id BIGINT DEFAULT 1,
    trace_id VARCHAR(64) COMMENT 'Distributed trace ID',
    user_id BIGINT,
    username VARCHAR(64),
    module VARCHAR(50) NOT NULL COMMENT 'Module name',
    operation VARCHAR(100) NOT NULL COMMENT 'Operation name',
    operation_type VARCHAR(32) DEFAULT 'write' COMMENT 'write, read, delete',
    http_method VARCHAR(20),
    request_url VARCHAR(500),
    request_params TEXT COMMENT 'Request parameters',
    request_body TEXT COMMENT 'Request body (truncated)',
    response_code INT,
    response_body TEXT COMMENT 'Response body (truncated)',
    ip_address VARCHAR(128),
    user_agent VARCHAR(500),
    execution_time_ms BIGINT,
    method VARCHAR(200) COMMENT 'Java method name',
    sensitive_fields VARCHAR(500) COMMENT 'Fields that were masked',
    error_message VARCHAR(2000),
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_audit_tenant (tenant_id),
    INDEX idx_audit_user (user_id),
    INDEX idx_audit_module (module),
    INDEX idx_audit_operation (operation),
    INDEX idx_audit_time (create_time),
    INDEX idx_audit_trace (trace_id)
);

-- ================================================================
-- 6. sys_config: System configuration table
-- ================================================================
CREATE TABLE IF NOT EXISTS sys_config (
    id BIGINT PRIMARY KEY,
    config_key VARCHAR(100) NOT NULL UNIQUE COMMENT 'Configuration key',
    config_value TEXT NOT NULL COMMENT 'Configuration value',
    config_type VARCHAR(32) DEFAULT 'string' COMMENT 'string, number, boolean, json',
    config_group VARCHAR(50) DEFAULT 'system' COMMENT 'system, security, notification, etc.',
    config_name VARCHAR(100) COMMENT 'Display name',
    description VARCHAR(500),
    is_encrypted INT DEFAULT 0 COMMENT '1=encrypted, 0=plaintext',
    is_public INT DEFAULT 0 COMMENT '1=public, 0=private',
    is_system INT DEFAULT 0 COMMENT '1=system read-only',
    sort_order INT DEFAULT 0,
    status INT DEFAULT 1 COMMENT '1=enabled, 0=disabled',
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_by VARCHAR(64),
    update_by VARCHAR(64),
    UNIQUE KEY uk_config_key (config_key),
    INDEX idx_config_group (config_group),
    INDEX idx_config_type (config_type),
    INDEX idx_status (status)
);

-- ================================================================
-- 7. tenant_config: Tenant-specific configuration
-- ================================================================
CREATE TABLE IF NOT EXISTS tenant_config (
    id BIGINT PRIMARY KEY,
    tenant_id BIGINT NOT NULL,
    config_key VARCHAR(100) NOT NULL,
    config_value TEXT,
    config_type VARCHAR(32) DEFAULT 'string',
    is_encrypted INT DEFAULT 0,
    description VARCHAR(500),
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_by VARCHAR(64),
    update_by VARCHAR(64),
    UNIQUE KEY uk_tenant_config (tenant_id, config_key),
    INDEX idx_tenant_id (tenant_id)
);

-- ================================================================
-- 8. resource_quota: Resource quota configuration
-- ================================================================
CREATE TABLE IF NOT EXISTS resource_quota (
    id BIGINT PRIMARY KEY,
    tenant_id BIGINT NOT NULL,
    quota_type VARCHAR(50) NOT NULL COMMENT 'test_case, api, project, user, storage',
    quota_key VARCHAR(100) COMMENT 'Specific resource key',
    quota_limit BIGINT NOT NULL COMMENT 'Maximum allowed',
    quota_used BIGINT DEFAULT 0 COMMENT 'Current usage',
    warning_threshold DECIMAL(5,4) DEFAULT 0.8000 COMMENT 'Alert at X% usage',
    is_hard_limit INT DEFAULT 1 COMMENT '1=hard limit, 0=soft limit',
    reset_period VARCHAR(20) DEFAULT 'monthly' COMMENT 'monthly, daily, never',
    period_start TIMESTAMP,
    period_end TIMESTAMP,
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_by VARCHAR(64),
    update_by VARCHAR(64),
    UNIQUE KEY uk_tenant_quota (tenant_id, quota_type, quota_key),
    INDEX idx_tenant_id (tenant_id),
    INDEX idx_quota_type (quota_type)
);

-- ================================================================
-- 9. quota_usage_record: Quota usage history
-- ================================================================
CREATE TABLE IF NOT EXISTS quota_usage_record (
    id BIGINT PRIMARY KEY,
    tenant_id BIGINT NOT NULL,
    quota_type VARCHAR(50) NOT NULL,
    quota_key VARCHAR(100),
    used_amount BIGINT DEFAULT 1,
    operation_type VARCHAR(32) COMMENT 'create, delete, update',
    related_id BIGINT COMMENT 'Related resource ID',
    related_type VARCHAR(50) COMMENT 'Related resource type',
    operator VARCHAR(64),
    reason VARCHAR(500),
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_tenant_id (tenant_id),
    INDEX idx_quota_type (quota_type),
    INDEX idx_create_time (create_time)
);

-- ================================================================
-- 10. alm_connection: ALM connection configuration
-- ================================================================
CREATE TABLE IF NOT EXISTS alm_connection (
    id BIGINT PRIMARY KEY,
    tenant_id BIGINT DEFAULT 1,
    project_id BIGINT COMMENT 'Optional: project-specific connection',
    alm_type VARCHAR(32) NOT NULL COMMENT 'jira, tapd,禅道',
    connection_name VARCHAR(100) NOT NULL,
    base_url VARCHAR(500) NOT NULL,
    api_token VARCHAR(500) COMMENT 'Encrypted',
    username VARCHAR(100),
    password VARCHAR(200) COMMENT 'Encrypted',
    webhook_secret VARCHAR(200) COMMENT 'For incoming webhooks',
    is_enabled INT DEFAULT 1,
    sync_interval_minutes INT DEFAULT 30,
    last_sync_time TIMESTAMP,
    sync_direction VARCHAR(20) DEFAULT 'bidirectional' COMMENT 'bidirectional, push_only, pull_only',
    field_mapping TEXT COMMENT 'Field mapping configuration',
    auto_create_bug INT DEFAULT 1 COMMENT 'Auto create bug on failure',
    auto_update_status INT DEFAULT 1 COMMENT 'Auto update test status',
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_by VARCHAR(64),
    update_by VARCHAR(64),
    INDEX idx_alm_type (alm_type),
    INDEX idx_project_id (project_id),
    INDEX idx_enabled (is_enabled)
);

-- ================================================================
-- 11. alm_sync_log: ALM synchronization history
-- ================================================================
CREATE TABLE IF NOT EXISTS alm_sync_log (
    id BIGINT PRIMARY KEY,
    tenant_id BIGINT DEFAULT 1,
    connection_id BIGINT NOT NULL,
    sync_type VARCHAR(32) NOT NULL COMMENT 'bug_sync, requirement_sync, status_sync',
    direction VARCHAR(20) NOT NULL COMMENT 'push, pull',
    source_id VARCHAR(100),
    target_id VARCHAR(100),
    source_type VARCHAR(50),
    target_type VARCHAR(50),
    status VARCHAR(32) DEFAULT 'pending' COMMENT 'pending, success, failed',
    request_content TEXT,
    response_content TEXT,
    error_message VARCHAR(2000),
    trace_id VARCHAR(64),
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_connection (connection_id),
    INDEX idx_sync_type (sync_type),
    INDEX idx_status (status),
    INDEX idx_create_time (create_time)
);

-- ================================================================
-- 12. tia_code_mapping: Code-to-API mapping for TIA
-- ================================================================
CREATE TABLE IF NOT EXISTS tia_code_mapping (
    id BIGINT PRIMARY KEY,
    tenant_id BIGINT DEFAULT 1,
    project_id BIGINT NOT NULL,
    class_name VARCHAR(200) NOT NULL COMMENT 'Java class name',
    method_name VARCHAR(100) COMMENT 'Method name (optional)',
    http_method VARCHAR(20),
    api_path VARCHAR(500),
    api_id BIGINT COMMENT 'FK to api_definition.id',
    module_name VARCHAR(100),
    confidence DECIMAL(5,4) DEFAULT 0.8000,
    scan_time TIMESTAMP,
    is_verified INT DEFAULT 0 COMMENT '1=manually verified',
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_project_id (project_id),
    INDEX idx_class_name (class_name),
    INDEX idx_api_id (api_id),
    UNIQUE KEY uk_class_method (project_id, class_name, method_name)
);

-- ================================================================
-- 13. tia_change_record: Code change records for TIA
-- ================================================================
CREATE TABLE IF NOT EXISTS tia_change_record (
    id BIGINT PRIMARY KEY,
    tenant_id BIGINT DEFAULT 1,
    project_id BIGINT NOT NULL,
    commit_id VARCHAR(100),
    changed_class VARCHAR(200) NOT NULL,
    change_type VARCHAR(32) NOT NULL COMMENT 'added, modified, deleted',
    change_summary TEXT,
    changed_lines INT DEFAULT 0,
    commit_time TIMESTAMP,
    author VARCHAR(100),
    ci_build_id VARCHAR(100),
    related_api_ids TEXT COMMENT 'JSON array of affected API IDs',
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_project_id (project_id),
    INDEX idx_commit_id (commit_id),
    INDEX idx_change_class (changed_class),
    INDEX idx_create_time (create_time)
);

-- ================================================================
-- 14. trace_config: Distributed tracing configuration
-- ================================================================
CREATE TABLE IF NOT EXISTS trace_config (
    id BIGINT PRIMARY KEY,
    tenant_id BIGINT DEFAULT 1,
    project_id BIGINT COMMENT 'Optional: project-specific config',
    trace_type VARCHAR(50) NOT NULL COMMENT 'skywalking, jaeger, zipkin, otlp',
    collector_url VARCHAR(500),
    service_name VARCHAR(100),
    is_enabled INT DEFAULT 1,
    sample_rate DECIMAL(5,4) DEFAULT 1.0000 COMMENT 'Sampling rate 0-1',
    extra_config TEXT COMMENT 'Additional configuration',
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_by VARCHAR(64),
    update_by VARCHAR(64),
    INDEX idx_trace_type (trace_type),
    INDEX idx_project_id (project_id)
);

-- ================================================================
-- 15. canary_config: Canary release configuration
-- ================================================================
CREATE TABLE IF NOT EXISTS canary_config (
    id BIGINT PRIMARY KEY,
    tenant_id BIGINT DEFAULT 1,
    project_id BIGINT NOT NULL,
    config_name VARCHAR(100) NOT NULL,
    rule_type VARCHAR(32) NOT NULL COMMENT 'header, cookie, percentage, ip',
    rule_config TEXT NOT NULL COMMENT 'Rule configuration as JSON',
    target_scenario_ids TEXT COMMENT 'JSON array of scenario IDs',
    traffic_percentage INT DEFAULT 10 COMMENT 'Percentage of traffic to canary',
    is_enabled INT DEFAULT 1,
    priority INT DEFAULT 100 COMMENT 'Rule matching priority',
    description VARCHAR(500),
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_by VARCHAR(64),
    update_by VARCHAR(64),
    INDEX idx_project_id (project_id),
    INDEX idx_rule_type (rule_type),
    INDEX idx_enabled (is_enabled)
);

-- ================================================================
-- 16. canary_execution_record: Canary execution history
-- ================================================================
CREATE TABLE IF NOT EXISTS canary_execution_record (
    id BIGINT PRIMARY KEY,
    tenant_id BIGINT DEFAULT 1,
    canary_config_id BIGINT NOT NULL,
    project_id BIGINT NOT NULL,
    scenario_id BIGINT,
    execution_type VARCHAR(32) NOT NULL COMMENT 'baseline, canary',
    execution_id VARCHAR(64) NOT NULL,
    result_status VARCHAR(32),
    pass_count INT DEFAULT 0,
    fail_count INT DEFAULT 0,
    total_count INT DEFAULT 0,
    duration_ms BIGINT,
    comparison_result TEXT COMMENT 'Comparison with baseline',
    is_compliant INT DEFAULT 1 COMMENT '1=passed gate, 0=failed',
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_canary_config (canary_config_id),
    INDEX idx_project_id (project_id),
    INDEX idx_scenario_id (scenario_id),
    INDEX idx_create_time (create_time)
);

-- ================================================================
-- 17. batch_task: Batch operation task table
-- ================================================================
CREATE TABLE IF NOT EXISTS batch_task (
    id BIGINT PRIMARY KEY,
    tenant_id BIGINT DEFAULT 1,
    project_id BIGINT,
    user_id BIGINT NOT NULL,
    task_name VARCHAR(200) NOT NULL,
    task_type VARCHAR(50) NOT NULL COMMENT 'import, export, bulk_update, bulk_delete',
    target_entity VARCHAR(50) COMMENT 'test_case, api, bug, etc.',
    file_path VARCHAR(500),
    file_name VARCHAR(200),
    total_count INT DEFAULT 0,
    processed_count INT DEFAULT 0,
    success_count INT DEFAULT 0,
    fail_count INT DEFAULT 0,
    error_details TEXT,
    status VARCHAR(32) DEFAULT 'pending' COMMENT 'pending, running, completed, failed, cancelled',
    progress INT DEFAULT 0 COMMENT 'Progress percentage 0-100',
    started_at TIMESTAMP,
    completed_at TIMESTAMP,
    expired_at TIMESTAMP,
    delete_after_days INT DEFAULT 7 COMMENT 'Auto delete after X days',
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_by VARCHAR(64),
    update_by VARCHAR(64),
    INDEX idx_task_type (task_type),
    INDEX idx_project_id (project_id),
    INDEX idx_user_id (user_id),
    INDEX idx_status (status),
    INDEX idx_create_time (create_time)
);

-- ================================================================
-- 18. i18n_message: Internationalization messages
-- ================================================================
CREATE TABLE IF NOT EXISTS i18n_message (
    id BIGINT PRIMARY KEY,
    message_key VARCHAR(200) NOT NULL,
    locale VARCHAR(20) NOT NULL DEFAULT 'zh_CN',
    message_value TEXT NOT NULL,
    description VARCHAR(500),
    module VARCHAR(100) DEFAULT 'common',
    is_system INT DEFAULT 0 COMMENT '1=system message',
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_by VARCHAR(64),
    update_by VARCHAR(64),
    UNIQUE KEY uk_message_locale (message_key, locale),
    INDEX idx_locale (locale),
    INDEX idx_module (module)
);

-- ================================================================
-- 19. i18n_error_code: Error code internationalization
-- ================================================================
CREATE TABLE IF NOT EXISTS i18n_error_code (
    id BIGINT PRIMARY KEY,
    error_code VARCHAR(50) NOT NULL,
    locale VARCHAR(20) NOT NULL DEFAULT 'zh_CN',
    error_message TEXT NOT NULL,
    error_detail TEXT,
    suggestion TEXT,
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_by VARCHAR(64),
    update_by VARCHAR(64),
    UNIQUE KEY uk_error_locale (error_code, locale),
    INDEX idx_error_code (error_code),
    INDEX idx_locale (locale)
);

-- ================================================================
-- 20. Seed data: Default system permissions (30+ built-in permissions)
-- ================================================================
INSERT INTO sys_permission (id, permission_code, permission_name, permission_type, permission_level, resource_type, description, is_system, create_by, update_by) VALUES
-- Test Case Permissions
(1, 'test_case:view', 'View Test Cases', 'button', 1, 'test_case', 'View test case list', 1, 'system', 'system'),
(2, 'test_case:create', 'Create Test Cases', 'button', 2, 'test_case', 'Create new test cases', 1, 'system', 'system'),
(3, 'test_case:edit', 'Edit Test Cases', 'button', 2, 'test_case', 'Edit existing test cases', 1, 'system', 'system'),
(4, 'test_case:delete', 'Delete Test Cases', 'button', 3, 'test_case', 'Delete test cases', 1, 'system', 'system'),
(5, 'test_case:execute', 'Execute Test Cases', 'button', 2, 'test_case', 'Execute test cases', 1, 'system', 'system'),
(6, 'test_case:export', 'Export Test Cases', 'button', 2, 'test_case', 'Export test cases', 1, 'system', 'system'),

-- API Permissions
(7, 'api:view', 'View APIs', 'button', 1, 'api', 'View API definitions', 1, 'system', 'system'),
(8, 'api:create', 'Create APIs', 'button', 2, 'api', 'Create new APIs', 1, 'system', 'system'),
(9, 'api:edit', 'Edit APIs', 'button', 2, 'api', 'Edit API definitions', 1, 'system', 'system'),
(10, 'api:delete', 'Delete APIs', 'button', 3, 'api', 'Delete APIs', 1, 'system', 'system'),
(11, 'api:execute', 'Execute APIs', 'button', 2, 'api', 'Execute API tests', 1, 'system', 'system'),

-- Scenario Permissions
(12, 'scenario:view', 'View Scenarios', 'button', 1, 'scenario', 'View test scenarios', 1, 'system', 'system'),
(13, 'scenario:create', 'Create Scenarios', 'button', 2, 'scenario', 'Create new scenarios', 1, 'system', 'system'),
(14, 'scenario:edit', 'Edit Scenarios', 'button', 2, 'scenario', 'Edit scenarios', 1, 'system', 'system'),
(15, 'scenario:delete', 'Delete Scenarios', 'button', 3, 'scenario', 'Delete scenarios', 1, 'system', 'system'),
(16, 'scenario:execute', 'Execute Scenarios', 'button', 2, 'scenario', 'Execute scenarios', 1, 'system', 'system'),

-- Bug Permissions
(17, 'bug:view', 'View Bugs', 'button', 1, 'bug', 'View bug list', 1, 'system', 'system'),
(18, 'bug:create', 'Create Bugs', 'button', 2, 'bug', 'Create new bugs', 1, 'system', 'system'),
(19, 'bug:edit', 'Edit Bugs', 'button', 2, 'bug', 'Edit bug details', 1, 'system', 'system'),
(20, 'bug:delete', 'Delete Bugs', 'button', 3, 'bug', 'Delete bugs', 1, 'system', 'system'),
(21, 'bug:assign', 'Assign Bugs', 'button', 2, 'bug', 'Assign bugs to users', 1, 'system', 'system'),

-- Report Permissions
(22, 'report:view', 'View Reports', 'button', 1, 'report', 'View test reports', 1, 'system', 'system'),
(23, 'report:create', 'Create Reports', 'button', 2, 'report', 'Generate reports', 1, 'system', 'system'),
(24, 'report:export', 'Export Reports', 'button', 2, 'report', 'Export reports', 1, 'system', 'system'),

-- Project Permissions
(25, 'project:view', 'View Projects', 'button', 1, 'project', 'View project list', 1, 'system', 'system'),
(26, 'project:create', 'Create Projects', 'button', 3, 'project', 'Create new projects', 1, 'system', 'system'),
(27, 'project:edit', 'Edit Projects', 'button', 2, 'project', 'Edit project settings', 1, 'system', 'system'),
(28, 'project:delete', 'Delete Projects', 'button', 3, 'project', 'Delete projects', 1, 'system', 'system'),
(29, 'project:settings', 'Project Settings', 'button', 2, 'project', 'Configure project settings', 1, 'system', 'system'),

-- User Management Permissions
(30, 'user:view', 'View Users', 'button', 1, 'user', 'View user list', 1, 'system', 'system'),
(31, 'user:create', 'Create Users', 'button', 3, 'user', 'Create new users', 1, 'system', 'system'),
(32, 'user:edit', 'Edit Users', 'button', 3, 'user', 'Edit user information', 1, 'system', 'system'),
(33, 'user:delete', 'Delete Users', 'button', 3, 'user', 'Delete users', 1, 'system', 'system'),

-- System Permissions
(34, 'system:config', 'System Configuration', 'button', 3, 'system', 'Configure system settings', 1, 'system', 'system'),
(35, 'system:audit', 'View Audit Logs', 'button', 3, 'system', 'View audit logs', 1, 'system', 'system'),
(36, 'system:quota', 'Manage Quotas', 'button', 3, 'system', 'Configure resource quotas', 1, 'system', 'system')
ON DUPLICATE KEY UPDATE permission_name = VALUES(permission_name);

-- ================================================================
-- 21. Seed data: Default roles
-- ================================================================
INSERT INTO sys_role (id, name, code, description, role_level, is_system, data_scope, create_by, update_by) VALUES
(1, 'Administrator', 'admin', 'System administrator with full access', 0, 1, 'all', 'system', 'system'),
(2, 'Tester', 'tester', 'Test engineer with test execution permissions', 1, 1, 'own', 'system', 'system'),
(3, 'Viewer', 'viewer', 'Read-only access to test resources', 2, 1, 'own', 'system', 'system')
ON DUPLICATE KEY UPDATE name = VALUES(name);

-- ================================================================
-- 22. Seed data: Role-permission mapping (admin gets all permissions)
-- ================================================================
INSERT INTO sys_role_permission (role_id, permission_id)
SELECT 1, id FROM sys_permission WHERE is_system = 1
ON DUPLICATE KEY UPDATE role_id = VALUES(role_id);

-- Tester role permissions
INSERT INTO sys_role_permission (role_id, permission_id)
SELECT 2, id FROM sys_permission WHERE is_system = 1 AND permission_code LIKE 'test\_%' OR permission_code LIKE 'api:%' OR permission_code LIKE 'scenario:%' OR permission_code LIKE 'bug:view' OR permission_code LIKE 'bug:create' OR permission_code LIKE 'report:view' OR permission_code LIKE 'project:view'
ON DUPLICATE KEY UPDATE role_id = VALUES(role_id);

-- Viewer role permissions
INSERT INTO sys_role_permission (role_id, permission_id)
SELECT 3, id FROM sys_permission WHERE is_system = 1 AND (permission_code LIKE '%:view' OR permission_code = 'project:view')
ON DUPLICATE KEY UPDATE role_id = VALUES(role_id);

-- ================================================================
-- 23. Seed data: Default system configurations
-- ================================================================
INSERT INTO sys_config (id, config_key, config_value, config_type, config_group, config_name, description, is_system, create_by, update_by) VALUES
(1, 'system.name', 'TestFlow Platform', 'string', 'system', 'System Name', 'Platform display name', 1, 'system', 'system'),
(2, 'system.version', '1.0.0', 'string', 'system', 'System Version', 'Current version', 1, 'system', 'system'),
(3, 'security.jwt.secret', '', 'string', 'security', 'JWT Secret', 'JWT signing secret (encrypted)', 1, 'system', 'system'),
(4, 'security.jwt.expiration', '86400000', 'number', 'security', 'JWT Expiration', 'JWT token expiration in ms', 1, 'system', 'system'),
(5, 'security.password.min_length', '8', 'number', 'security', 'Password Min Length', 'Minimum password length', 1, 'system', 'system'),
(6, 'security.password.require_special', 'true', 'boolean', 'security', 'Require Special Char', 'Require special characters', 1, 'system', 'system'),
(7, 'notify.default_channel', 'webhook', 'string', 'notification', 'Default Channel', 'Default notification channel', 1, 'system', 'system'),
(8, 'notify.retry_times', '3', 'number', 'notification', 'Retry Times', 'Notification retry count', 1, 'system', 'system'),
(9, 'quota.default_project_limit', '10', 'number', 'quota', 'Default Project Limit', 'Default max projects per tenant', 1, 'system', 'system'),
(10, 'quota.default_user_limit', '100', 'number', 'quota', 'Default User Limit', 'Default max users per tenant', 1, 'system', 'system')
ON DUPLICATE KEY UPDATE config_value = VALUES(config_value);

-- ================================================================
-- 24. Seed data: Default i18n messages
-- ================================================================
INSERT INTO i18n_message (message_key, locale, message_value, module, is_system) VALUES
-- Common
('common.save', 'zh_CN', '保存', 'common', 1),
('common.save', 'en_US', 'Save', 'common', 1),
('common.cancel', 'zh_CN', '取消', 'common', 1),
('common.cancel', 'en_US', 'Cancel', 'common', 1),
('common.delete', 'zh_CN', '删除', 'common', 1),
('common.delete', 'en_US', 'Delete', 'common', 1),
('common.edit', 'zh_CN', '编辑', 'common', 1),
('common.edit', 'en_US', 'Edit', 'common', 1),
('common.search', 'zh_CN', '搜索', 'common', 1),
('common.search', 'en_US', 'Search', 'common', 1),
('common.success', 'zh_CN', '操作成功', 'common', 1),
('common.success', 'en_US', 'Operation successful', 'common', 1),
('common.error', 'zh_CN', '操作失败', 'common', 1),
('common.error', 'en_US', 'Operation failed', 'common', 1),

-- Test Case
('test_case.title', 'zh_CN', '测试用例', 'test_case', 1),
('test_case.title', 'en_US', 'Test Cases', 'test_case', 1),
('test_case.create', 'zh_CN', '创建用例', 'test_case', 1),
('test_case.create', 'en_US', 'Create Case', 'test_case', 1),
('test_case.name', 'zh_CN', '用例名称', 'test_case', 1),
('test_case.name', 'en_US', 'Case Name', 'test_case', 1),

-- API
('api.title', 'zh_CN', '接口管理', 'api', 1),
('api.title', 'en_US', 'API Management', 'api', 1),
('api.create', 'zh_CN', '创建接口', 'api', 1),
('api.create', 'en_US', 'Create API', 'api', 1),

-- Bug
('bug.title', 'zh_CN', '缺陷管理', 'bug', 1),
('bug.title', 'en_US', 'Bug Management', 'bug', 1),
('bug.create', 'zh_CN', '创建缺陷', 'bug', 1),
('bug.create', 'en_US', 'Create Bug', 'bug', 1),

-- Error Codes
('error.unauthorized', 'zh_CN', '未授权访问', 'error', 1),
('error.unauthorized', 'en_US', 'Unauthorized', 'error', 1),
('error.forbidden', 'zh_CN', '权限不足', 'error', 1),
('error.forbidden', 'en_US', 'Permission denied', 'error', 1),
('error.not_found', 'zh_CN', '资源不存在', 'error', 1),
('error.not_found', 'en_US', 'Resource not found', 'error', 1),
('error.quota_exceeded', 'zh_CN', '配额超限', 'error', 1),
('error.quota_exceeded', 'en_US', 'Quota exceeded', 'error', 1)
ON DUPLICATE KEY UPDATE message_value = VALUES(message_value);

-- ================================================================
-- End of Phase 5 Migration
-- ================================================================
