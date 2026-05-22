-- ================================================================
-- Phase 2 Database Migration
-- V2__phase2_init.sql
-- ================================================================
-- This migration adds Phase 2 tables for:
--   - Proto file management
--   - gRPC protocol definition
--   - Workflow/Scenario DSL
--   - Scenario execution logs
--   - Data sources (CSV/Excel/JSON/DB)
--   - Mock server configurations & hit logs
-- ================================================================

-- ================================================================
-- 1. proto_file: Proto file storage & metadata
-- ================================================================
CREATE TABLE proto_file (
    id BIGINT PRIMARY KEY,
    project_id BIGINT NOT NULL,
    name VARCHAR(200) NOT NULL,
    file_path VARCHAR(500),
    package_name VARCHAR(200),
    version VARCHAR(50),
    proto_content TEXT,
    parsed_meta TEXT,
    dependencies TEXT COMMENT 'JSON array of dependent proto file IDs',
    status INT DEFAULT 1 COMMENT '1=parsed, 0=parsing failed',
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_by VARCHAR(64),
    update_by VARCHAR(64),
    INDEX idx_project_id (project_id),
    INDEX idx_package_name (package_name)
);

-- ================================================================
-- 2. api_grpc_definition: gRPC protocol sub-table
-- ================================================================
CREATE TABLE api_grpc_definition (
    id BIGINT PRIMARY KEY,
    api_id BIGINT NOT NULL COMMENT 'FK to api_definition.id',
    proto_id BIGINT COMMENT 'FK to proto_file.id',
    service_name VARCHAR(200),
    method_name VARCHAR(200),
    full_method_name VARCHAR(400) COMMENT 'e.g. /helloworld.Greeter/SayHello',
    method_type VARCHAR(32) COMMENT 'UNARY, SERVER_STREAMING, CLIENT_STREAMING, BIDI_STREAMING',
    request_message VARCHAR(200),
    response_message VARCHAR(200),
    request_schema TEXT COMMENT 'protobuf JSON schema',
    response_schema TEXT,
    grpc_host VARCHAR(255),
    grpc_port INT DEFAULT 50051,
    use_tls INT DEFAULT 0,
    tls_config TEXT COMMENT 'JSON: {ca_cert, client_cert, client_key}',
    timeout_ms INT DEFAULT 30000,
    metadata TEXT COMMENT 'JSON map of gRPC metadata headers',
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_by VARCHAR(64),
    update_by VARCHAR(64),
    INDEX idx_api_id (api_id),
    INDEX idx_proto_id (proto_id)
);

-- ================================================================
-- 3. api_workflow: Workflow / Scenario DSL definitions
-- ================================================================
CREATE TABLE api_workflow (
    id BIGINT PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    project_id BIGINT NOT NULL,
    description VARCHAR(500),
    dsl_content TEXT COMMENT 'Full YAML DSL content',
    graph_json TEXT COMMENT 'Serialized graph for visual editor',
    version INT DEFAULT 1,
    status INT DEFAULT 1 COMMENT '1=draft, 2=published, 0=archived',
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_by VARCHAR(64),
    update_by VARCHAR(64),
    INDEX idx_project_id (project_id),
    INDEX idx_status (status)
);

-- ================================================================
-- 4. workflow_step: Workflow step definitions
-- ================================================================
CREATE TABLE workflow_step (
    id BIGINT PRIMARY KEY,
    workflow_id BIGINT NOT NULL COMMENT 'FK to api_workflow.id',
    step_id VARCHAR(64) NOT NULL COMMENT 'Unique step ID within workflow, e.g. step_1, step_2',
    step_name VARCHAR(200),
    step_order INT NOT NULL COMMENT 'Execution order, 0-based',
    step_type VARCHAR(32) NOT NULL COMMENT 'API, CONDITION, LOOP, PARALLEL, SCRIPT, WAIT, GRPC',
    protocol VARCHAR(20) DEFAULT 'HTTP' COMMENT 'HTTP or GRPC',
    api_id BIGINT COMMENT 'FK to api_definition.id (if step_type=API or GRPC)',
    case_id BIGINT COMMENT 'FK to api_case.id',
    request_override TEXT COMMENT 'JSON to override API request config',
    condition_expression VARCHAR(500) COMMENT 'SpEL expression for CONDITION step',
    loop_config TEXT COMMENT 'JSON: {type: count/while/for, count/expression}',
    parallel_config TEXT COMMENT 'JSON array of step_ids to run in parallel',
    script_content TEXT COMMENT 'Groovy script for SCRIPT step',
    wait_ms INT DEFAULT 0 COMMENT 'Wait time in milliseconds for WAIT step',
    assertions TEXT COMMENT 'JSON array of assertions',
    extractors TEXT COMMENT 'JSON array of variable extractors',
    on_error VARCHAR(32) DEFAULT 'abort' COMMENT 'abort, continue, rollback',
    retry_config TEXT COMMENT 'JSON: {max_attempts, interval_ms}',
    enabled INT DEFAULT 1,
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_by VARCHAR(64),
    update_by VARCHAR(64),
    INDEX idx_workflow_id (workflow_id),
    INDEX idx_step_order (workflow_id, step_order),
    UNIQUE KEY uk_workflow_step (workflow_id, step_id)
);

-- ================================================================
-- 5. scenario_execution_log: Scenario execution history
-- ================================================================
CREATE TABLE scenario_execution_log (
    id BIGINT PRIMARY KEY,
    execution_id VARCHAR(64) NOT NULL COMMENT 'Unique execution ID (UUID)',
    workflow_id BIGINT NOT NULL COMMENT 'FK to api_workflow.id',
    project_id BIGINT NOT NULL,
    trigger_type VARCHAR(32) DEFAULT 'manual' COMMENT 'manual, schedule, api, data_driven',
    trigger_user VARCHAR(64),
    env_id BIGINT COMMENT 'FK to env_config.id',
    data_source_id BIGINT COMMENT 'FK to data_source.id (if data-driven)',
    data_row_index INT COMMENT 'Current row index in data-driven run',
    total_steps INT DEFAULT 0,
    executed_steps INT DEFAULT 0,
    passed_steps INT DEFAULT 0,
    failed_steps INT DEFAULT 0,
    skipped_steps INT DEFAULT 0,
    status VARCHAR(32) DEFAULT 'pending' COMMENT 'pending, running, passed, failed, stopped',
    start_time TIMESTAMP,
    end_time TIMESTAMP,
    duration_ms BIGINT,
    context_snapshot TEXT COMMENT 'Serialized variable context at end',
    error_message VARCHAR(2000),
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_by VARCHAR(64),
    update_by VARCHAR(64),
    INDEX idx_execution_id (execution_id),
    INDEX idx_workflow_id (workflow_id),
    INDEX idx_project_id (project_id),
    INDEX idx_status (status),
    INDEX idx_create_time (create_time)
);

-- ================================================================
-- 6. scenario_execution_step: Per-step execution details
-- ================================================================
CREATE TABLE scenario_execution_step (
    id BIGINT PRIMARY KEY,
    execution_log_id BIGINT NOT NULL COMMENT 'FK to scenario_execution_log.id',
    step_id VARCHAR(64) NOT NULL COMMENT 'FK to workflow_step.step_id',
    step_order INT NOT NULL,
    step_name VARCHAR(200),
    step_type VARCHAR(32),
    protocol VARCHAR(20),
    api_id BIGINT,
    status VARCHAR(32) DEFAULT 'pending' COMMENT 'pending, running, passed, failed, skipped',
    request_body TEXT COMMENT 'Actual request sent (with variables replaced)',
    response_body TEXT COMMENT 'Actual response received',
    response_status INT,
    response_time_ms BIGINT,
    assertion_results TEXT COMMENT 'JSON array of assertion results',
    extracted_variables TEXT COMMENT 'JSON map of extracted variables',
    error_message VARCHAR(2000),
    start_time TIMESTAMP,
    end_time TIMESTAMP,
    retry_count INT DEFAULT 0,
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_by VARCHAR(64),
    update_by VARCHAR(64),
    INDEX idx_execution_log_id (execution_log_id),
    INDEX idx_step_order (execution_log_id, step_order)
);

-- ================================================================
-- 7. data_source: Data source configurations
-- ================================================================
CREATE TABLE data_source (
    id BIGINT PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    project_id BIGINT NOT NULL,
    source_type VARCHAR(20) NOT NULL COMMENT 'CSV, EXCEL, JSON, DB_QUERY',
    config TEXT NOT NULL COMMENT 'JSON config based on source_type',
    column_mapping TEXT COMMENT 'JSON: {column_name: var_name}',
    preview_data TEXT COMMENT 'JSON array of first 10 rows',
    row_count INT DEFAULT 0,
    enabled INT DEFAULT 1,
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_by VARCHAR(64),
    update_by VARCHAR(64),
    INDEX idx_project_id (project_id),
    INDEX idx_source_type (source_type)
);

-- ================================================================
-- 8. mock_config: Mock server configurations
-- ================================================================
CREATE TABLE mock_config (
    id BIGINT PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    project_id BIGINT NOT NULL,
    description VARCHAR(500),
    protocol VARCHAR(20) DEFAULT 'HTTP' COMMENT 'HTTP or GRPC',
    mock_type VARCHAR(32) DEFAULT 'STATIC' COMMENT 'STATIC, DYNAMIC, RANDOM',
    enabled INT DEFAULT 1,
    port INT DEFAULT 0 COMMENT '0 = auto-assign',
    status VARCHAR(20) DEFAULT 'stopped' COMMENT 'stopped, running, error',
    match_rules TEXT COMMENT 'JSON array of matching rules',
    response_template TEXT COMMENT 'Default response when no rule matches',
    delay_ms INT DEFAULT 0 COMMENT 'Simulated delay',
    http_method VARCHAR(20),
    http_path VARCHAR(500),
    header_conditions TEXT COMMENT 'JSON: header name -> expected value',
    body_conditions TEXT COMMENT 'JSON: JSONPath -> expected value',
    grpc_service VARCHAR(200),
    grpc_method VARCHAR(200),
    grpc_host VARCHAR(255),
    grpc_port INT DEFAULT 50051,
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_by VARCHAR(64),
    update_by VARCHAR(64),
    INDEX idx_project_id (project_id),
    INDEX idx_status (status)
);

-- ================================================================
-- 9. mock_hit_log: Mock request hit records
-- ================================================================
CREATE TABLE mock_hit_log (
    id BIGINT PRIMARY KEY,
    mock_id BIGINT NOT NULL COMMENT 'FK to mock_config.id',
    project_id BIGINT,
    hit_time TIMESTAMP NOT NULL,
    request_method VARCHAR(20),
    request_path VARCHAR(500),
    request_headers TEXT,
    request_body TEXT,
    matched_rule VARCHAR(200),
    response_status INT,
    response_body TEXT,
    delay_ms INT,
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_by VARCHAR(64),
    update_by VARCHAR(64),
    INDEX idx_mock_id (mock_id),
    INDEX idx_project_id (project_id),
    INDEX idx_hit_time (hit_time)
);

-- ================================================================
-- 10. workflow_template: Built-in DSL template library
-- ================================================================
CREATE TABLE workflow_template (
    id BIGINT PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    category VARCHAR(50) COMMENT 'login, crud, payment, loop, mixed_protocol',
    description VARCHAR(500),
    dsl_content TEXT NOT NULL,
    tags VARCHAR(200),
    use_count INT DEFAULT 0,
    isbuiltin INT DEFAULT 0 COMMENT '1=system builtin, 0=user created',
    status INT DEFAULT 1,
    deleted INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    create_by VARCHAR(64),
    update_by VARCHAR(64)
);

-- ================================================================
-- 11. execution_variable_context: Variable context snapshots
-- ================================================================
CREATE TABLE execution_variable_context (
    id BIGINT PRIMARY KEY,
    execution_log_id BIGINT NOT NULL COMMENT 'FK to scenario_execution_log.id',
    variable_name VARCHAR(200) NOT NULL,
    variable_value TEXT,
    variable_type VARCHAR(32) COMMENT 'string, number, boolean, object, array',
    scope_level INT COMMENT '1=global, 2=workflow, 3=scenario, 4=step',
    step_id VARCHAR(64) COMMENT 'Origin step that created this variable',
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_execution_log_id (execution_log_id),
    INDEX idx_variable_name (execution_log_id, variable_name)
);

-- ================================================================
-- Seed: Built-in workflow templates (5 templates as required)
-- ================================================================
INSERT INTO workflow_template (id, name, category, description, dsl_content, tags, isbuiltin, create_by, update_by) VALUES
(1, '登录认证流程', 'login', '标准的用户登录流程，包含获取Token并保存为全局变量', 'name: Login Flow
version: "1.0"
description: 标准用户登录流程

steps:
  - id: step_1
    name: 用户登录
    type: API
    protocol: HTTP
    api_id: ${api_id_login}
    assertions:
      - expression: $.code
        operator: eq
        expected: 200
      - expression: $.data.token
        operator: not_null
    extractors:
      - variable: access_token
        expression: $.data.token
        scope: global
      - variable: user_id
        expression: $.data.userId
        scope: global
  - id: step_2
    name: 验证Token
    type: API
    protocol: HTTP
    api_id: ${api_id_validate}
    headers:
      Authorization: Bearer ${access_token}
    assertions:
      - expression: $.code
        operator: eq
        expected: 200', 'login,auth,token', 1, 'system', 'system'),

(2, 'CRUD完整流程', 'crud', '完整的增删改查测试流程', 'name: CRUD Flow
version: "1.0"
description: 完整的增删改查测试流程

steps:
  - id: step_1
    name: 创建资源
    type: API
    protocol: HTTP
    api_id: ${api_id_create}
    request_body:
      name: Test Item
      description: Auto generated
    assertions:
      - expression: $.code
        operator: eq
        expected: 200
    extractors:
      - variable: created_id
        expression: $.data.id
        scope: global
  - id: step_2
    name: 查询资源
    type: API
    protocol: HTTP
    api_id: ${api_id_get}
    request_params:
      id: ${created_id}
    assertions:
      - expression: $.code
        operator: eq
        expected: 200
  - id: step_3
    name: 更新资源
    type: API
    protocol: HTTP
    api_id: ${api_id_update}
    request_body:
      id: ${created_id}
      name: Updated Name
    assertions:
      - expression: $.code
        operator: eq
        expected: 200
  - id: step_4
    name: 删除资源
    type: API
    protocol: HTTP
    api_id: ${api_id_delete}
    request_params:
      id: ${created_id}
    assertions:
      - expression: $.code
        operator: eq
        expected: 200', 'crud,api,flow', 1, 'system', 'system'),

(3, '带循环的数据驱动', 'loop', '演示如何在场景中使用循环和数据驱动', 'name: Data Driven Loop
version: "1.0"
description: 使用循环步骤遍历数据

steps:
  - id: step_1
    name: 初始化数据
    type: SCRIPT
    script_content: |
      vars.put("counter", 0);
    extractors:
      - variable: counter
        expression: "${counter}"
        scope: step
  - id: step_2
    name: 批量提交数据
    type: LOOP
    loop_config:
      type: count
      count: 5
    steps:
      - id: step_2_1
        name: 单次提交
        type: API
        protocol: HTTP
        api_id: ${api_id_submit}
        request_body:
          index: ${counter}
        assertions:
          - expression: $.code
            operator: eq
            expected: 200
    extractors:
      - variable: counter
        expression: "${counter + 1}"
        scope: step', 'loop,data,iteration', 1, 'system', 'system'),

(4, 'HTTP+gRPC混合协议', 'mixed_protocol', '演示在同一场景中混排HTTP和gRPC调用', 'name: Mixed Protocol Flow
version: "1.0"
description: HTTP和gRPC协议混合测试场景

steps:
  - id: step_1
    name: HTTP登录
    type: API
    protocol: HTTP
    api_id: ${api_id_login}
    assertions:
      - expression: $.code
        operator: eq
        expected: 200
    extractors:
      - variable: auth_token
        expression: $.data.token
        scope: global
  - id: step_2
    name: 获取gRPC服务地址
    type: API
    protocol: HTTP
    api_id: ${api_id_grpc_config}
    assertions:
      - expression: $.code
        operator: eq
        expected: 200
    extractors:
      - variable: grpc_host
        expression: $.data.host
        scope: global
      - variable: grpc_port
        expression: $.data.port
        scope: global
  - id: step_3
    name: gRPC调用用户服务
    type: GRPC
    protocol: GRPC
    api_id: ${api_id_grpc_user}
    host: ${grpc_host}
    port: ${grpc_port}
    metadata:
      authorization: ${auth_token}
    request_body:
      user_id: "10001"
      action: getUserInfo
    assertions:
      - expression: $.message
        operator: not_null', 'grpc,http,mixed,protocol', 1, 'system', 'system'),

(5, '条件分支流程', 'conditional', '演示条件判断和分支执行', 'name: Conditional Flow
version: "1.0"
description: 条件分支测试流程

steps:
  - id: step_1
    name: 查询用户状态
    type: API
    protocol: HTTP
    api_id: ${api_id_user_status}
    extractors:
      - variable: user_status
        expression: $.data.status
        scope: global
  - id: step_2
    name: 条件分支
    type: CONDITION
    condition_expression: "${user_status} == ''active''"
    steps:
      - id: step_2_1
        name: 状态正常处理
        type: API
        protocol: HTTP
        api_id: ${api_id_normal_flow}
        assertions:
          - expression: $.code
            operator: eq
            expected: 200
    else_steps:
      - id: step_2_else
        name: 状态异常处理
        type: API
        protocol: HTTP
        api_id: ${api_id_error_handling}
        assertions:
          - expression: $.code
            operator: eq
            expected: 400', 'condition,branch,if_else', 1, 'system', 'system');
