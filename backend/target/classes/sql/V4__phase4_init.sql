-- ================================================================
-- Phase 4 Database Migration
-- V4__phase4_init.sql
-- ================================================================
-- This migration adds Phase 4 tables for:
--   - Data Factory (C5): Template, Generator, Desensitization
--   - AI Data Generator (B6): AI-powered test data generation
--   - Dependency Analyzer (C9): API dependency graph
--   - AI Scenario Generator (B4): Multi-API scenario generation
--   - AI Mock Generator (B5): AI-powered mock template generation
--   - AI Root Cause (B7): AI failure root cause analysis
--   - AI Case Reviewer (B8): AI test case review
--   - Contract Test (C7): OpenAPI/proto breaking change detection
--   - Response Diff (C8): API response comparison
--   - Data Snapshot (C6): Test data snapshot management
--   - Param Combinator (C10): Parameter combination strategies
--   - AI Report Summarizer (B10): AI-powered report summary
-- ================================================================

-- ================================================================
-- 1. Alter mock_config: Add AI-generated flag
-- ================================================================
ALTER TABLE mock_config ADD COLUMN IF NOT EXISTS is_ai_generated INT DEFAULT 0 COMMENT '0=manual, 1=ai_generated';
ALTER TABLE mock_config ADD COLUMN IF NOT EXISTS ai_template_id BIGINT COMMENT 'FK to ai_mock_template.id';
CREATE INDEX IF NOT EXISTS idx_mock_config_ai ON mock_config(is_ai_generated, ai_template_id);

-- ================================================================
-- 2. data_template: Data template CRUD for test data generation
-- ================================================================
CREATE TABLE IF NOT EXISTS data_template (
    id BIGINT PRIMARY KEY,
    project_id BIGINT NOT NULL COMMENT 'Project this template belongs to',
    template_name VARCHAR(200) NOT NULL COMMENT 'Template name',
    template_code VARCHAR(100) NOT NULL COMMENT 'Unique template code',
    template_type VARCHAR(32) NOT NULL COMMENT 'faker, regex, enum, range, reference',
    field_name VARCHAR(100) COMMENT 'Target field name',
    field_type VARCHAR(32) DEFAULT 'string' COMMENT 'string, number, boolean, array, object',
    template_config TEXT NOT NULL COMMENT 'Template configuration as JSON',
    description VARCHAR(500),
    tags TEXT COMMENT 'JSON array of tags for categorization',
    version INT DEFAULT 1 COMMENT 'Template version',
    is_active INT DEFAULT 1 COMMENT '1=active, 0=inactive',
    usage_count INT DEFAULT 0 COMMENT 'Times this template was used',
    last_used_at TIMESTAMP,
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_by VARCHAR(64),
    update_by VARCHAR(64),
    UNIQUE KEY uk_project_template_code (project_id, template_code),
    INDEX idx_project_id (project_id),
    INDEX idx_template_type (template_type),
    INDEX idx_field_type (field_type),
    INDEX idx_create_time (create_time)
);

-- ================================================================
-- 3. data_generator_config: Programmatic data generator configuration
-- ================================================================
CREATE TABLE IF NOT EXISTS data_generator_config (
    id BIGINT PRIMARY KEY,
    project_id BIGINT NOT NULL,
    generator_name VARCHAR(100) NOT NULL COMMENT 'Generator name',
    generator_type VARCHAR(32) NOT NULL COMMENT 'faker, regex, enum, range, reference',
    generator_config TEXT NOT NULL COMMENT 'Generator configuration as JSON',
    priority INT DEFAULT 100 COMMENT 'Priority for generation order',
    is_enabled INT DEFAULT 1 COMMENT '1=enabled, 0=disabled',
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_by VARCHAR(64),
    update_by VARCHAR(64),
    INDEX idx_project_id (project_id),
    INDEX idx_generator_type (generator_type),
    INDEX idx_is_enabled (is_enabled)
);

-- ================================================================
-- 4. data_desensitization_rule: Data desensitization rules
-- ================================================================
CREATE TABLE IF NOT EXISTS data_desensitization_rule (
    id BIGINT PRIMARY KEY,
    project_id BIGINT NOT NULL,
    rule_name VARCHAR(100) NOT NULL COMMENT 'Rule name',
    field_pattern VARCHAR(200) NOT NULL COMMENT 'Field name pattern (regex)',
    rule_type VARCHAR(32) NOT NULL COMMENT 'mask, hash, encrypt, random',
    rule_config TEXT COMMENT 'Rule configuration as JSON',
    priority INT DEFAULT 100 COMMENT 'Rule matching priority',
    is_enabled INT DEFAULT 1,
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_by VARCHAR(64),
    update_by VARCHAR(64),
    INDEX idx_project_id (project_id),
    INDEX idx_rule_type (rule_type),
    INDEX idx_field_pattern (field_pattern),
    INDEX idx_is_enabled (is_enabled)
);

-- ================================================================
-- 5. ai_data_generation_task: AI-powered test data generation tasks
-- ================================================================
CREATE TABLE IF NOT EXISTS ai_data_generation_task (
    id BIGINT PRIMARY KEY,
    task_uuid VARCHAR(100) NOT NULL UNIQUE,
    project_id BIGINT NOT NULL,
    user_id BIGINT NOT NULL,
    template_id BIGINT COMMENT 'Target data template',
    data_count INT NOT NULL DEFAULT 100 COMMENT 'Number of records to generate',
    generation_type VARCHAR(32) DEFAULT 'normal' COMMENT 'normal, boundary, error_injection',
    field_config TEXT COMMENT 'Field configuration as JSON',
    boundary_config TEXT COMMENT 'Boundary value configuration',
    error_injection_config TEXT COMMENT 'Error injection configuration',
    status VARCHAR(32) DEFAULT 'pending' COMMENT 'pending, running, completed, failed',
    progress INT DEFAULT 0,
    generated_data TEXT COMMENT 'Generated data as JSON array',
    generated_count INT DEFAULT 0,
    validation_pass_rate DECIMAL(5,4) DEFAULT 0 COMMENT 'Data validation pass rate',
    model_config_id BIGINT,
    total_tokens INT DEFAULT 0,
    total_cost DECIMAL(12,6) DEFAULT 0,
    error_message VARCHAR(2000),
    started_at TIMESTAMP,
    completed_at TIMESTAMP,
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_by VARCHAR(64),
    update_by VARCHAR(64),
    INDEX idx_task_uuid (task_uuid),
    INDEX idx_project_id (project_id),
    INDEX idx_user_id (user_id),
    INDEX idx_status (status),
    INDEX idx_create_time (create_time)
);

-- ================================================================
-- 6. api_dependency: API dependency relationships
-- ================================================================
CREATE TABLE IF NOT EXISTS api_dependency (
    id BIGINT PRIMARY KEY,
    project_id BIGINT NOT NULL,
    source_api_id BIGINT NOT NULL COMMENT 'Source API definition ID',
    target_api_id BIGINT NOT NULL COMMENT 'Target API definition ID',
    dependency_type VARCHAR(32) DEFAULT 'data_flow' COMMENT 'data_flow, sequence, conditional',
    confidence DECIMAL(5,4) DEFAULT 0 COMMENT 'Detection confidence score',
    detection_method VARCHAR(32) DEFAULT 'static' COMMENT 'static, dynamic, manual',
    field_mappings TEXT COMMENT 'Field mappings as JSON',
    evidence TEXT COMMENT 'Dependency evidence',
    is_confirmed INT DEFAULT 0 COMMENT '0=auto-detected, 1=manually confirmed',
    confirmed_by VARCHAR(64),
    confirmed_at TIMESTAMP,
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_project_id (project_id),
    INDEX idx_source_api (source_api_id),
    INDEX idx_target_api (target_api_id),
    INDEX idx_dependency_type (dependency_type),
    INDEX idx_is_confirmed (is_confirmed),
    UNIQUE KEY uk_dependency (project_id, source_api_id, target_api_id, dependency_type)
);

-- ================================================================
-- 7. api_dependency_confirmed: Manually confirmed API dependencies
-- ================================================================
CREATE TABLE IF NOT EXISTS api_dependency_confirmed (
    id BIGINT PRIMARY KEY,
    project_id BIGINT NOT NULL,
    source_api_id BIGINT NOT NULL,
    target_api_id BIGINT NOT NULL,
    dependency_type VARCHAR(32) DEFAULT 'data_flow',
    execution_order INT COMMENT 'Expected execution order',
    notes VARCHAR(500),
    confirmed_by VARCHAR(64) NOT NULL,
    confirmed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_project_id (project_id),
    INDEX idx_source_api (source_api_id),
    INDEX idx_target_api (target_api_id),
    UNIQUE KEY uk_confirmed_dependency (project_id, source_api_id, target_api_id, dependency_type)
);

-- ================================================================
-- 8. ai_scenario_generation_task: AI scenario generation tasks
-- ================================================================
CREATE TABLE IF NOT EXISTS ai_scenario_generation_task (
    id BIGINT PRIMARY KEY,
    task_uuid VARCHAR(100) NOT NULL UNIQUE,
    project_id BIGINT NOT NULL,
    user_id BIGINT NOT NULL,
    scenario_name VARCHAR(200) COMMENT 'Generated scenario name',
    input_api_ids TEXT COMMENT 'JSON array of input API definition IDs',
    input_api_details TEXT COMMENT 'JSON array of API details for context',
    generated_graph_json TEXT COMMENT 'Generated scenario graph as JSON',
    generated_dsl TEXT COMMENT 'Generated scenario DSL',
    variable_mappings TEXT COMMENT 'Variable passing mappings',
    status VARCHAR(32) DEFAULT 'pending' COMMENT 'pending, running, review, approved, rejected, completed, failed',
    progress INT DEFAULT 0,
    review_comment VARCHAR(1000),
    reviewed_by VARCHAR(64),
    reviewed_at TIMESTAMP,
    target_scenario_id BIGINT COMMENT 'Approved scenario ID in api_scenario table',
    model_config_id BIGINT,
    total_tokens INT DEFAULT 0,
    total_cost DECIMAL(12,6) DEFAULT 0,
    error_message VARCHAR(2000),
    started_at TIMESTAMP,
    completed_at TIMESTAMP,
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_by VARCHAR(64),
    update_by VARCHAR(64),
    INDEX idx_task_uuid (task_uuid),
    INDEX idx_project_id (project_id),
    INDEX idx_user_id (user_id),
    INDEX idx_status (status),
    INDEX idx_create_time (create_time)
);

-- ================================================================
-- 9. ai_mock_template: AI-generated mock templates
-- ================================================================
CREATE TABLE IF NOT EXISTS ai_mock_template (
    id BIGINT PRIMARY KEY,
    project_id BIGINT NOT NULL,
    api_definition_id BIGINT COMMENT 'Associated API definition',
    template_name VARCHAR(200) NOT NULL,
    template_code VARCHAR(100) NOT NULL,
    response_type VARCHAR(32) DEFAULT 'normal' COMMENT 'normal, empty, error',
    protocol_type VARCHAR(20) DEFAULT 'http' COMMENT 'http, grpc',
    mock_response TEXT COMMENT 'Mock response template',
    mock_config TEXT COMMENT 'Additional mock configuration',
    mock_delay_ms INT DEFAULT 0 COMMENT 'Response delay in milliseconds',
    status VARCHAR(32) DEFAULT 'active' COMMENT 'active, deprecated',
    confidence DECIMAL(5,4) COMMENT 'AI generation confidence',
    model_config_id BIGINT,
    total_tokens INT DEFAULT 0,
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_by VARCHAR(64),
    update_by VARCHAR(64),
    INDEX idx_project_id (project_id),
    INDEX idx_api_definition (api_definition_id),
    INDEX idx_template_code (template_code),
    INDEX idx_status (status)
);

-- ================================================================
-- 10. ai_root_cause_analysis: AI failure root cause analysis results
-- ================================================================
CREATE TABLE IF NOT EXISTS ai_root_cause_analysis (
    id BIGINT PRIMARY KEY,
    analysis_uuid VARCHAR(100) NOT NULL UNIQUE,
    project_id BIGINT NOT NULL,
    test_execution_id BIGINT NOT NULL COMMENT 'FK to test_execution.id',
    test_case_id BIGINT COMMENT 'FK to test_case.id',
    api_case_id BIGINT COMMENT 'FK to api_case.id',
    failure_type VARCHAR(50) COMMENT 'timeout, assertion_failed, network_error, etc.',
    request_info TEXT COMMENT 'Request details as JSON',
    response_info TEXT COMMENT 'Response details as JSON',
    assertion_details TEXT COMMENT 'Assertion failure details',
    category VARCHAR(100) COMMENT 'Root cause category',
    summary VARCHAR(500) COMMENT 'AI-generated summary',
    evidence TEXT COMMENT 'Supporting evidence',
    suggestions TEXT COMMENT 'AI suggestions as JSON array',
    confidence DECIMAL(5,4) COMMENT 'Analysis confidence score',
    model_config_id BIGINT,
    total_tokens INT DEFAULT 0,
    status VARCHAR(32) DEFAULT 'completed' COMMENT 'completed, failed',
    feedback VARCHAR(500) COMMENT 'User feedback on analysis accuracy',
    feedback_by VARCHAR(64),
    feedback_at TIMESTAMP,
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_analysis_uuid (analysis_uuid),
    INDEX idx_project_id (project_id),
    INDEX idx_test_execution (test_execution_id),
    INDEX idx_test_case (test_case_id),
    INDEX idx_api_case (api_case_id),
    INDEX idx_category (category),
    INDEX idx_create_time (create_time)
);

-- ================================================================
-- 11. ai_case_review_task: AI test case review batch tasks
-- ================================================================
CREATE TABLE IF NOT EXISTS ai_case_review_task (
    id BIGINT PRIMARY KEY,
    task_uuid VARCHAR(100) NOT NULL UNIQUE,
    project_id BIGINT NOT NULL,
    user_id BIGINT NOT NULL,
    task_name VARCHAR(200) COMMENT 'Batch task name',
    case_type VARCHAR(32) NOT NULL COMMENT 'test_case, api_case',
    case_ids TEXT COMMENT 'JSON array of case IDs to review',
    review_count INT DEFAULT 0 COMMENT 'Number of cases to review',
    reviewed_count INT DEFAULT 0 COMMENT 'Number of cases reviewed',
    status VARCHAR(32) DEFAULT 'pending' COMMENT 'pending, running, completed, failed',
    model_config_id BIGINT,
    total_tokens INT DEFAULT 0,
    total_cost DECIMAL(12,6) DEFAULT 0,
    started_at TIMESTAMP,
    completed_at TIMESTAMP,
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_by VARCHAR(64),
    update_by VARCHAR(64),
    INDEX idx_task_uuid (task_uuid),
    INDEX idx_project_id (project_id),
    INDEX idx_status (status),
    INDEX idx_create_time (create_time)
);

-- ================================================================
-- 12. ai_case_review_result: Individual case review results
-- ================================================================
CREATE TABLE IF NOT EXISTS ai_case_review_result (
    id BIGINT PRIMARY KEY,
    review_task_id BIGINT NOT NULL COMMENT 'FK to ai_case_review_task.id',
    case_id BIGINT NOT NULL COMMENT 'FK to test_case.id or api_case.id',
    case_type VARCHAR(32) NOT NULL COMMENT 'test_case, api_case',
    coverage_score DECIMAL(5,2) COMMENT 'Test coverage score 0-100',
    clarity_score DECIMAL(5,2) COMMENT 'Case clarity score 0-100',
    maintainability_score DECIMAL(5,2) COMMENT 'Maintainability score 0-100',
    completeness_score DECIMAL(5,2) COMMENT 'Completeness score 0-100',
    overall_score DECIMAL(5,2) COMMENT 'Overall score 0-100',
    is_redundant INT DEFAULT 0 COMMENT '0=no, 1=yes',
    similar_case_ids TEXT COMMENT 'JSON array of similar case IDs',
    similarity_scores TEXT COMMENT 'JSON array of similarity scores',
    suggestions TEXT COMMENT 'AI suggestions as JSON array',
    detailed_feedback TEXT COMMENT 'Detailed review feedback',
    model_config_id BIGINT,
    total_tokens INT DEFAULT 0,
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_review_task (review_task_id),
    INDEX idx_case_id (case_id),
    INDEX idx_case_type (case_type),
    INDEX idx_is_redundant (is_redundant),
    INDEX idx_overall_score (overall_score)
);

-- ================================================================
-- 13. contract_baseline: Contract baseline management
-- ================================================================
CREATE TABLE IF NOT EXISTS contract_baseline (
    id BIGINT PRIMARY KEY,
    project_id BIGINT NOT NULL,
    api_definition_id BIGINT COMMENT 'Associated API definition',
    baseline_name VARCHAR(200) NOT NULL,
    baseline_version VARCHAR(50) NOT NULL COMMENT 'Semantic version like 1.0.0',
    protocol_type VARCHAR(20) NOT NULL COMMENT 'openapi, grpc',
    baseline_content TEXT NOT NULL COMMENT 'Baseline spec content (OpenAPI JSON/YAML or proto)',
    baseline_hash VARCHAR(64) NOT NULL COMMENT 'Content hash for comparison',
    file_path VARCHAR(500) COMMENT 'Original file path if imported',
    is_active INT DEFAULT 1 COMMENT '1=active baseline, 0=archived',
    change_summary TEXT COMMENT 'Summary of changes from previous version',
    created_by VARCHAR(64),
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_project_id (project_id),
    INDEX idx_api_definition (api_definition_id),
    INDEX idx_baseline_version (baseline_version),
    INDEX idx_is_active (is_active),
    UNIQUE KEY uk_project_api_version (project_id, api_definition_id, baseline_version)
);

-- ================================================================
-- 14. contract_check_result: Contract breaking change check results
-- ================================================================
CREATE TABLE IF NOT EXISTS contract_check_result (
    id BIGINT PRIMARY KEY,
    check_uuid VARCHAR(100) NOT NULL UNIQUE,
    project_id BIGINT NOT NULL,
    baseline_id BIGINT NOT NULL COMMENT 'FK to contract_baseline.id',
    current_content TEXT COMMENT 'Current spec content',
    current_hash VARCHAR(64) COMMENT 'Current content hash',
    breaking_changes TEXT COMMENT 'JSON array of breaking changes',
    breaking_change_count INT DEFAULT 0,
    change_type_counts TEXT COMMENT 'JSON object with counts per change type',
    impact_apis TEXT COMMENT 'JSON array of affected API IDs',
    impact_scope VARCHAR(50) COMMENT 'breaking, non_breaking, unknown',
    false_positive_rules TEXT COMMENT 'JSON array of ignored false positives',
    is_acknowledged INT DEFAULT 0 COMMENT '1=acknowledged by user',
    acknowledged_by VARCHAR(64),
    acknowledged_at TIMESTAMP,
    model_config_id BIGINT COMMENT 'AI model used for impact analysis',
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_check_uuid (check_uuid),
    INDEX idx_project_id (project_id),
    INDEX idx_baseline (baseline_id),
    INDEX idx_impact_scope (impact_scope),
    INDEX idx_create_time (create_time)
);

-- ================================================================
-- 15. response_diff_task: API response comparison tasks
-- ================================================================
CREATE TABLE IF NOT EXISTS response_diff_task (
    id BIGINT PRIMARY KEY,
    task_uuid VARCHAR(100) NOT NULL UNIQUE,
    project_id BIGINT NOT NULL,
    user_id BIGINT NOT NULL,
    task_name VARCHAR(200),
    baseline_response TEXT COMMENT 'Baseline response JSON',
    current_response TEXT COMMENT 'Current response JSON',
    ignore_rules TEXT COMMENT 'JSON array of ignore rules',
    diff_result TEXT COMMENT 'Diff result as JSON',
    diff_summary TEXT COMMENT 'Summary of differences',
    changed_field_count INT DEFAULT 0,
    unchanged_field_count INT DEFAULT 0,
    status VARCHAR(32) DEFAULT 'pending' COMMENT 'pending, running, completed, failed',
    started_at TIMESTAMP,
    completed_at TIMESTAMP,
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_by VARCHAR(64),
    update_by VARCHAR(64),
    INDEX idx_task_uuid (task_uuid),
    INDEX idx_project_id (project_id),
    INDEX idx_status (status),
    INDEX idx_create_time (create_time)
);

-- ================================================================
-- 16. data_snapshot: Test data snapshot management
-- ================================================================
CREATE TABLE IF NOT EXISTS data_snapshot (
    id BIGINT PRIMARY KEY,
    snapshot_uuid VARCHAR(100) NOT NULL UNIQUE,
    project_id BIGINT NOT NULL,
    user_id BIGINT NOT NULL,
    snapshot_name VARCHAR(200) NOT NULL,
    snapshot_type VARCHAR(32) NOT NULL COMMENT 'dump, transaction, binlog',
    target_database VARCHAR(100) COMMENT 'Target database name',
    target_tables TEXT COMMENT 'JSON array of table names',
    snapshot_file_path VARCHAR(500) COMMENT 'Path to snapshot file',
    snapshot_size_bytes BIGINT COMMENT 'Snapshot file size',
    backup_file_path VARCHAR(500) COMMENT 'Backup file path before restore',
    metadata TEXT COMMENT 'Snapshot metadata as JSON',
    status VARCHAR(32) DEFAULT 'created' COMMENT 'created, restoring, restored, failed',
    retention_days INT DEFAULT 30 COMMENT 'Days to retain snapshot',
    expired_at TIMESTAMP COMMENT 'Expiration timestamp',
    restored_at TIMESTAMP,
    restored_by VARCHAR(64),
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_by VARCHAR(64),
    update_by VARCHAR(64),
    INDEX idx_snapshot_uuid (snapshot_uuid),
    INDEX idx_project_id (project_id),
    INDEX idx_snapshot_type (snapshot_type),
    INDEX idx_status (status),
    INDEX idx_expired_at (expired_at),
    INDEX idx_create_time (create_time)
);

-- ================================================================
-- 17. param_combination_task: Parameter combination generation tasks
-- ================================================================
CREATE TABLE IF NOT EXISTS param_combination_task (
    id BIGINT PRIMARY KEY,
    task_uuid VARCHAR(100) NOT NULL UNIQUE,
    project_id BIGINT NOT NULL,
    user_id BIGINT NOT NULL,
    api_definition_id BIGINT COMMENT 'Target API definition',
    strategy VARCHAR(32) NOT NULL COMMENT 'cartesian, pairwise, boundary, equivalence, error_guess',
    param_config TEXT NOT NULL COMMENT 'Parameter configuration as JSON',
    preview_count INT DEFAULT 0 COMMENT 'Number of combinations in preview',
    generated_count INT DEFAULT 0 COMMENT 'Number of combinations generated',
    generated_cases TEXT COMMENT 'JSON array of generated test cases',
    status VARCHAR(32) DEFAULT 'pending' COMMENT 'pending, preview, confirmed, generating, completed, failed',
    model_config_id BIGINT COMMENT 'AI model for intelligent combinations',
    total_tokens INT DEFAULT 0,
    total_cost DECIMAL(12,6) DEFAULT 0,
    error_message VARCHAR(2000),
    started_at TIMESTAMP,
    completed_at TIMESTAMP,
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_by VARCHAR(64),
    update_by VARCHAR(64),
    INDEX idx_task_uuid (task_uuid),
    INDEX idx_project_id (project_id),
    INDEX idx_api_definition (api_definition_id),
    INDEX idx_strategy (strategy),
    INDEX idx_status (status),
    INDEX idx_create_time (create_time)
);

-- ================================================================
-- 18. ai_report_summary: AI-generated test report summaries
-- ================================================================
CREATE TABLE IF NOT EXISTS ai_report_summary (
    id BIGINT PRIMARY KEY,
    summary_uuid VARCHAR(100) NOT NULL UNIQUE,
    project_id BIGINT NOT NULL,
    report_id BIGINT NOT NULL COMMENT 'FK to test_report.id',
    execution_summary TEXT COMMENT 'Test execution summary',
    failure_analysis TEXT COMMENT 'AI analysis of failures',
    failure_clusters TEXT COMMENT 'JSON array of failure clusters',
    risk_level VARCHAR(20) DEFAULT 'medium' COMMENT 'low, medium, high, critical',
    key_findings TEXT COMMENT 'Key findings as JSON array',
    recommendations TEXT COMMENT 'Recommendations as JSON array',
    summary_content TEXT COMMENT 'Full AI-generated summary (150-500 words)',
    model_config_id BIGINT,
    total_tokens INT DEFAULT 0,
    total_cost DECIMAL(12,6) DEFAULT 0,
    is_included_in_report INT DEFAULT 1 COMMENT '1=included in HTML report',
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_summary_uuid (summary_uuid),
    INDEX idx_project_id (project_id),
    INDEX idx_report_id (report_id),
    INDEX idx_risk_level (risk_level),
    INDEX idx_create_time (create_time)
);

-- ================================================================
-- End of Phase 4 Migration
-- ================================================================
