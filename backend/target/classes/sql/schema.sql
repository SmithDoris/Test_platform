CREATE TABLE sys_organization (id BIGINT PRIMARY KEY, name VARCHAR(100) NOT NULL, parent_id BIGINT DEFAULT 0, leader VARCHAR(50), phone VARCHAR(20), email VARCHAR(100), sort INT DEFAULT 0, status INT DEFAULT 1, deleted INT DEFAULT 0, create_time TIMESTAMP, update_time TIMESTAMP, create_by VARCHAR(64), update_by VARCHAR(64));

CREATE TABLE sys_user (id BIGINT PRIMARY KEY, username VARCHAR(50) NOT NULL UNIQUE, password VARCHAR(200) NOT NULL, nick_name VARCHAR(50), email VARCHAR(100), phone VARCHAR(20), avatar VARCHAR(500), organization_id BIGINT, tenant_id BIGINT, status INT DEFAULT 1, deleted INT DEFAULT 0, create_time TIMESTAMP, update_time TIMESTAMP, create_by VARCHAR(64), update_by VARCHAR(64));

CREATE TABLE sys_role (id BIGINT PRIMARY KEY, name VARCHAR(50) NOT NULL, code VARCHAR(50) NOT NULL UNIQUE, description VARCHAR(200), status INT DEFAULT 1, deleted INT DEFAULT 0, create_time TIMESTAMP, update_time TIMESTAMP, create_by VARCHAR(64), update_by VARCHAR(64));

CREATE TABLE sys_menu (id BIGINT PRIMARY KEY, name VARCHAR(50) NOT NULL, parent_id BIGINT DEFAULT 0, path VARCHAR(200), component VARCHAR(255), menu_type INT DEFAULT 0, icon VARCHAR(100), order_num INT DEFAULT 0, perms VARCHAR(100), deleted INT DEFAULT 0, create_time TIMESTAMP, update_time TIMESTAMP, create_by VARCHAR(64), update_by VARCHAR(64));

CREATE TABLE sys_user_role (user_id BIGINT NOT NULL, role_id BIGINT NOT NULL, PRIMARY KEY (user_id, role_id));

CREATE TABLE sys_role_menu (role_id BIGINT NOT NULL, menu_id BIGINT NOT NULL, PRIMARY KEY (role_id, menu_id));

CREATE TABLE test_project (id BIGINT PRIMARY KEY, name VARCHAR(100) NOT NULL, code VARCHAR(50) NOT NULL UNIQUE, description VARCHAR(500), organization_id BIGINT, status INT DEFAULT 1, deleted INT DEFAULT 0, create_time TIMESTAMP, update_time TIMESTAMP, create_by VARCHAR(64), update_by VARCHAR(64));

CREATE TABLE test_module (id BIGINT PRIMARY KEY, name VARCHAR(100) NOT NULL, parent_id BIGINT DEFAULT 0, project_id BIGINT NOT NULL, description VARCHAR(500), sort INT DEFAULT 0, status INT DEFAULT 1, deleted INT DEFAULT 0, create_time TIMESTAMP, update_time TIMESTAMP, create_by VARCHAR(64), update_by VARCHAR(64));

CREATE TABLE test_case (id BIGINT PRIMARY KEY, name VARCHAR(200) NOT NULL, case_no VARCHAR(64), module_id BIGINT, project_id BIGINT NOT NULL, api_id BIGINT, priority INT DEFAULT 3, type INT DEFAULT 1, pre_condition VARCHAR(1000), test_step VARCHAR(2000), test_data TEXT, expected_result VARCHAR(1000), pre_script TEXT, post_script TEXT, variables TEXT, tags VARCHAR(200), status INT DEFAULT 1, deleted INT DEFAULT 0, create_time TIMESTAMP, update_time TIMESTAMP, create_by VARCHAR(64), update_by VARCHAR(64));

CREATE TABLE test_plan (id BIGINT PRIMARY KEY, name VARCHAR(200) NOT NULL, project_id BIGINT NOT NULL, env_id BIGINT, plan_type INT DEFAULT 1, executor VARCHAR(64), execution_id VARCHAR(64), start_time TIMESTAMP, end_time TIMESTAMP, description VARCHAR(500), status INT DEFAULT 1, deleted INT DEFAULT 0, create_time TIMESTAMP, update_time TIMESTAMP, create_by VARCHAR(64), update_by VARCHAR(64));

CREATE TABLE test_plan_case (id BIGINT PRIMARY KEY, plan_id BIGINT NOT NULL, case_id BIGINT NOT NULL, status INT DEFAULT 0, executor VARCHAR(64), execute_time TIMESTAMP, execute_result VARCHAR(1000), exec_result TEXT, result_detail TEXT, response_time_ms BIGINT, error_msg VARCHAR(2000), remark VARCHAR(500), deleted INT DEFAULT 0, create_time TIMESTAMP, update_time TIMESTAMP, create_by VARCHAR(64), update_by VARCHAR(64));

CREATE TABLE test_bug (id BIGINT PRIMARY KEY, title VARCHAR(200) NOT NULL, project_id BIGINT NOT NULL, case_id BIGINT, plan_case_id BIGINT, severity INT DEFAULT 3, priority INT DEFAULT 3, status VARCHAR(32) DEFAULT 'new', reporter VARCHAR(64), handler VARCHAR(64), bug_type VARCHAR(32), environment VARCHAR(64), version VARCHAR(64), steps_to_reproduce TEXT, description VARCHAR(2000), solution VARCHAR(2000), deleted INT DEFAULT 0, create_time TIMESTAMP, update_time TIMESTAMP, create_by VARCHAR(64), update_by VARCHAR(64));

CREATE TABLE test_bug_history (id BIGINT PRIMARY KEY, bug_id BIGINT NOT NULL, from_status VARCHAR(32), to_status VARCHAR(32) NOT NULL, action VARCHAR(64), operator VARCHAR(64), comment VARCHAR(1000), create_time TIMESTAMP);

CREATE TABLE schedule_task (id BIGINT PRIMARY KEY, name VARCHAR(200) NOT NULL, project_id BIGINT, task_type VARCHAR(50), target_id BIGINT, cron_expression VARCHAR(100), description VARCHAR(500), status INT DEFAULT 1, last_execute_time TIMESTAMP, next_execute_time TIMESTAMP, deleted INT DEFAULT 0, create_time TIMESTAMP, update_time TIMESTAMP, create_by VARCHAR(64), update_by VARCHAR(64));

CREATE TABLE api_definition (id BIGINT PRIMARY KEY, name VARCHAR(200) NOT NULL, path VARCHAR(500) NOT NULL, method VARCHAR(20) NOT NULL, module_id BIGINT, project_id BIGINT NOT NULL, protocol VARCHAR(20) DEFAULT 'HTTP', protocol_type VARCHAR(20) DEFAULT 'HTTP', content_type VARCHAR(50) DEFAULT 'application/json', description VARCHAR(500), request_header VARCHAR(2000), request_body VARCHAR(4000), request_params VARCHAR(2000), response_body VARCHAR(4000), status INT DEFAULT 1, deleted INT DEFAULT 0, create_time TIMESTAMP, update_time TIMESTAMP, create_by VARCHAR(64), update_by VARCHAR(64));

-- HTTP protocol detail table (sub-table of api_definition for protocol = HTTP)
CREATE TABLE api_http_definition (id BIGINT PRIMARY KEY, api_id BIGINT NOT NULL, base_url VARCHAR(500), full_url VARCHAR(1000), headers TEXT, query_params TEXT, body_type VARCHAR(32) DEFAULT 'json', body_template TEXT, auth_type VARCHAR(32) DEFAULT 'none', auth_config TEXT, timeout_ms INT DEFAULT 30000, follow_redirects INT DEFAULT 1, response_schema TEXT, deleted INT DEFAULT 0, create_time TIMESTAMP, update_time TIMESTAMP, create_by VARCHAR(64), update_by VARCHAR(64));

-- Assertion definition table (used by both api_case and test_case)
CREATE TABLE api_assertion (id BIGINT PRIMARY KEY, owner_type VARCHAR(32) NOT NULL, owner_id BIGINT NOT NULL, assertion_type VARCHAR(32) NOT NULL, expression VARCHAR(500), operator VARCHAR(32) NOT NULL, expected VARCHAR(2000), description VARCHAR(500), enabled INT DEFAULT 1, sort_order INT DEFAULT 0, deleted INT DEFAULT 0, create_time TIMESTAMP, update_time TIMESTAMP, create_by VARCHAR(64), update_by VARCHAR(64));

CREATE TABLE api_case (id BIGINT PRIMARY KEY, name VARCHAR(200) NOT NULL, case_no VARCHAR(64), api_id BIGINT NOT NULL, project_id BIGINT NOT NULL, request_header VARCHAR(2000), request_body VARCHAR(4000), request_params VARCHAR(2000), expected_response VARCHAR(4000), expected_status INT, status INT DEFAULT 1, deleted INT DEFAULT 0, create_time TIMESTAMP, update_time TIMESTAMP, create_by VARCHAR(64), update_by VARCHAR(64));

CREATE TABLE api_scenario (id BIGINT PRIMARY KEY, name VARCHAR(200) NOT NULL, project_id BIGINT NOT NULL, description VARCHAR(500), steps VARCHAR(4000), status INT DEFAULT 1, deleted INT DEFAULT 0, create_time TIMESTAMP, update_time TIMESTAMP, create_by VARCHAR(64), update_by VARCHAR(64));

CREATE TABLE env_config (id BIGINT PRIMARY KEY, name VARCHAR(100) NOT NULL, code VARCHAR(64), project_id BIGINT NOT NULL, base_url VARCHAR(500), variables VARCHAR(2000), headers VARCHAR(2000), is_default INT DEFAULT 0, description VARCHAR(500), status INT DEFAULT 1, deleted INT DEFAULT 0, create_time TIMESTAMP, update_time TIMESTAMP, create_by VARCHAR(64), update_by VARCHAR(64));

CREATE TABLE mock_config (id BIGINT PRIMARY KEY, name VARCHAR(200) NOT NULL, project_id BIGINT NOT NULL, path VARCHAR(500) NOT NULL, method VARCHAR(20), match_type INT DEFAULT 1, response_body VARCHAR(4000), response_status INT DEFAULT 200, delay INT DEFAULT 0, enabled INT DEFAULT 1, status INT DEFAULT 1, deleted INT DEFAULT 0, create_time TIMESTAMP, update_time TIMESTAMP, create_by VARCHAR(64), update_by VARCHAR(64));

CREATE TABLE performance_test (id BIGINT PRIMARY KEY, name VARCHAR(200) NOT NULL, project_id BIGINT NOT NULL, script_content TEXT, config TEXT, status INT DEFAULT 1, deleted INT DEFAULT 0, create_time TIMESTAMP, update_time TIMESTAMP, create_by VARCHAR(64), update_by VARCHAR(64));

CREATE TABLE test_report (id BIGINT PRIMARY KEY, name VARCHAR(200) NOT NULL, project_id BIGINT NOT NULL, plan_id BIGINT, test_type VARCHAR(20) NOT NULL, test_id BIGINT NOT NULL, report_type VARCHAR(32) DEFAULT 'HTML', file_path VARCHAR(1000), html_file_path VARCHAR(1000), excel_file_path VARCHAR(1000), execution_id VARCHAR(64), start_time TIMESTAMP, end_time TIMESTAMP, duration_ms BIGINT, total_count INT DEFAULT 0, pass_count INT DEFAULT 0, fail_count INT DEFAULT 0, skip_count INT DEFAULT 0, pass_rate DECIMAL(5,2), avg_response_time DECIMAL(10,2), tps DECIMAL(10,2), report_data LONGTEXT, status INT DEFAULT 1, deleted INT DEFAULT 0, create_time TIMESTAMP, update_time TIMESTAMP, create_by VARCHAR(64), update_by VARCHAR(64));

CREATE TABLE ai_conversation (id BIGINT PRIMARY KEY, user_id BIGINT NOT NULL, session_id VARCHAR(100), message_type VARCHAR(20) NOT NULL, content TEXT, response TEXT, model VARCHAR(100), token_count INT, status INT DEFAULT 1, deleted INT DEFAULT 0, create_time TIMESTAMP, update_time TIMESTAMP, create_by VARCHAR(64), update_by VARCHAR(64));

-- AI Model Configuration Table
CREATE TABLE ai_model_config (id BIGINT PRIMARY KEY, name VARCHAR(100) NOT NULL, provider VARCHAR(50) NOT NULL, model_name VARCHAR(100) NOT NULL, api_key VARCHAR(500), base_url VARCHAR(500), enabled INT DEFAULT 1, is_default INT DEFAULT 0, max_tokens INT DEFAULT 2048, temperature DECIMAL(3,2) DEFAULT 0.7, timeout_seconds INT DEFAULT 60, extra_config TEXT, description VARCHAR(500), tenant_id BIGINT, status INT DEFAULT 1, deleted INT DEFAULT 0, create_time TIMESTAMP, update_time TIMESTAMP, create_by VARCHAR(64), update_by VARCHAR(64));

-- AI Prompt Template Table
CREATE TABLE ai_prompt_template (id BIGINT PRIMARY KEY, name VARCHAR(100) NOT NULL, template_type VARCHAR(50) NOT NULL, system_prompt TEXT NOT NULL, user_prompt_template TEXT, description VARCHAR(500), variables TEXT, status INT DEFAULT 1, deleted INT DEFAULT 0, create_time TIMESTAMP, update_time TIMESTAMP, create_by VARCHAR(64), update_by VARCHAR(64));

-- System Audit Log Table
CREATE TABLE sys_audit_log (id BIGINT PRIMARY KEY, user_id BIGINT, username VARCHAR(64), module VARCHAR(50), operation VARCHAR(100), method VARCHAR(50), request_url VARCHAR(500), request_method VARCHAR(20), request_params TEXT, response_code INT, error_msg TEXT, ip_address VARCHAR(128), user_agent VARCHAR(500), execution_time_ms BIGINT, create_time TIMESTAMP);

-- API Import Task Table
CREATE TABLE api_import_task (id BIGINT PRIMARY KEY, name VARCHAR(200) NOT NULL, project_id BIGINT NOT NULL, import_type VARCHAR(20) NOT NULL, source_content TEXT, file_name VARCHAR(200), total_count INT DEFAULT 0, success_count INT DEFAULT 0, fail_count INT DEFAULT 0, error_detail TEXT, status INT DEFAULT 0, create_time TIMESTAMP, update_time TIMESTAMP, create_by VARCHAR(64), update_by VARCHAR(64));

-- Test Data Generation Record Table
CREATE TABLE ai_testdata_record (id BIGINT PRIMARY KEY, name VARCHAR(200) NOT NULL, project_id BIGINT NOT NULL, field_rules TEXT, generated_data TEXT, record_count INT DEFAULT 0, status INT DEFAULT 1, deleted INT DEFAULT 0, create_time TIMESTAMP, update_time TIMESTAMP, create_by VARCHAR(64), update_by VARCHAR(64));

-- AI Case Review Record Table
CREATE TABLE ai_case_review (id BIGINT PRIMARY KEY, project_id BIGINT NOT NULL, case_ids TEXT, review_score DECIMAL(5,2), coverage_score DECIMAL(5,2), redundancy_score DECIMAL(5,2), suggestion TEXT, review_result TEXT, status INT DEFAULT 1, deleted INT DEFAULT 0, create_time TIMESTAMP, update_time TIMESTAMP, create_by VARCHAR(64), update_by VARCHAR(64));

-- AI Assistant Session Table
CREATE TABLE ai_session (id BIGINT PRIMARY KEY, user_id BIGINT NOT NULL, session_uuid VARCHAR(100), session_name VARCHAR(200), model_config_id BIGINT, provider VARCHAR(50), model_name VARCHAR(100), context_window INT DEFAULT 4096, used_tokens INT DEFAULT 0, max_context_messages INT DEFAULT 50, system_prompt TEXT, last_message_id BIGINT, message_count INT DEFAULT 0, status INT DEFAULT 1, deleted INT DEFAULT 0, create_time TIMESTAMP, update_time TIMESTAMP, create_by VARCHAR(64), update_by VARCHAR(64));

-- AI Conversation Message Table
CREATE TABLE ai_message (id BIGINT PRIMARY KEY, session_id BIGINT NOT NULL, message_uuid VARCHAR(100), parent_message_uuid VARCHAR(100), role VARCHAR(20), content TEXT, model VARCHAR(100), token_count INT, finish_reason VARCHAR(50), citations TEXT, attachments TEXT, deleted INT DEFAULT 0, create_time TIMESTAMP, update_time TIMESTAMP, create_by VARCHAR(64), update_by VARCHAR(64));
