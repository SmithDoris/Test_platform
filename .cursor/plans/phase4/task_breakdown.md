---
phase: 4
doc_type: task_breakdown
---

# Phase 4 — 任务拆解

> Task 编号规则：`T4.{seq}`

## 依赖关系总图

```
T4.1  数据库迁移
   │
   ├──► T4.2  data-factory + 程序化数据生成（C5）
   │      │
   │      └──► T4.3  ai-data-generator（B6）
   │
   ├──► T4.4  dependency-analyzer（C9）
   │      │
   │      └──► T4.5  ai-scenario-generator（B4）
   │
   ├──► T4.6  ai-mock-generator（B5）
   │
   ├──► T4.7  ai-root-cause（B7，无 Trace 版）
   │
   ├──► T4.8  ai-case-reviewer（B8）
   │
   ├──► T4.9  contract-test（C7）
   │
   ├──► T4.10 response-diff（C8）
   │
   ├──► T4.11 data-snapshot（C6）
   │
   ├──► T4.12 param-combinator（C10）
   │
   └──► T4.13 ai-report-summarizer（B10）

T4.14 前端联调 + 集成测试 + 文档
```

---

## T4.1 数据库迁移

| Item | Value |
|------|-------|
| **任务目标** | 创建 Phase 4 全部新表，扩展 mock_config 字段 |
| **关联需求** | B4~B10, C5~C10 |
| **修改文件范围** | `db/migration/V4__phase4_init.sql` |
| **依赖关系** | T3.1 |
| **优先级** | P0 |
| **预估** | 2 d |
| **验收标准** | 1. 13 张新表全部创建<br>2. `mock_config` 增加 `is_ai_generated` 字段<br>3. JSON 字段索引按需创建 |

---

## T4.2 data-factory 核心（C5）✅ DONE

| Item | Value |
|------|-------|
| **任务目标** | 数据模板 CRUD、程序化生成器、脱敏规则与应用 |
| **关联需求** | C5 |
| **修改文件范围** | `com.testflow.data.factory/**` |
| **依赖关系** | T4.1 |
| **优先级** | P0 |
| **预估** | 6 d |
| **验收标准** | 1. 5 种 generator（Faker/Regex/Enum/Range/Reference）工作正常<br>2. 关联数据（外键）正确<br>3. 4 种脱敏规则（mask/hash/encrypt/random）工作正常<br>4. 模板预览接口 |

---

## T4.3 ai-data-generator（B6）✅ DONE

| Item | Value |
|------|-------|
| **任务目标** | AI 生成大批量测试数据（含边界/异常） |
| **关联需求** | B6 |
| **修改文件范围** | `com.testflow.ai.datagen/**` |
| **依赖关系** | T4.2, T3.5 |
| **优先级** | P1 |
| **预估** | 4 d |
| **验收标准** | 1. 单次生成 1000 条数据成功<br>2. 数据合理性抽检 ≥ 90%<br>3. 边界值生成器覆盖 number/string/array<br>4. 异常注入：SQL/XSS/特殊编码 |

---

## T4.4 dependency-analyzer（C9）✅ DONE

| Item | Value |
|------|-------|
| **任务目标** | 静态依赖发现、DAG 缓存、拓扑排序 |
| **关联需求** | C9 |
| **修改文件范围** | `com.testflow.dependency/**` |
| **依赖关系** | T4.1 |
| **优先级** | P0 |
| **预估** | 4 d |
| **验收标准** | 1. 100 接口项目依赖图秒级响应<br>2. 字段名匹配规则覆盖常见场景（token/Authorization/user_id 等）<br>3. 拓扑排序结果正确<br>4. 手动添加/确认依赖工作正常 |

---

## T4.5 ai-scenario-generator（B4）✅ DONE

| Item | Value |
|------|-------|
| **任务目标** | 多接口 → 场景生成（结合 C9 静态分析 + LLM） |
| **关联需求** | B4 |
| **修改文件范围** | `com.testflow.ai.scenariogen/**` |
| **依赖关系** | T4.4, T3.5 |
| **优先级** | P0 |
| **预估** | 6 d |
| **验收标准** | 1. 给定 5 个接口，能推导依赖并生成可执行 DSL<br>2. 生成的 graph_json 可视化展示<br>3. 包含变量传递（${var}）与断言<br>4. 用户审核后入库 api_scenario |

---

## T4.6 ai-mock-generator（B5）✅ DONE

| Item | Value |
|------|-------|
| **任务目标** | 基于 API 定义生成 Mock 模板 |
| **关联需求** | B5 |
| **修改文件范围** | `com.testflow.ai.mockgen/**` |
| **依赖关系** | T3.5, T2.11 |
| **优先级** | P1 |
| **预估** | 3 d |
| **验收标准** | 1. HTTP API：生成正常/空/错误三类响应<br>2. gRPC API：生成 unary 与 streaming 响应模板<br>3. 生成的 Mock 在 Mock Server 中能直接启动 |

---

## T4.7 ai-root-cause（B7）✅ DONE

| Item | Value |
|------|-------|
| **任务目标** | 失败用例 → 根因分析（基于请求/响应/断言） |
| **关联需求** | B7 |
| **修改文件范围** | `com.testflow.ai.rootcause/**` |
| **依赖关系** | T3.5 |
| **优先级** | P0 |
| **预估** | 5 d |
| **验收标准** | 1. 单失败用例分析准确率 ≥ 70%<br>2. 输出结构完整（category/summary/evidence/suggestions）<br>3. 批量分析队列工作<br>4. 反馈机制就绪<br>5. 预留 TraceLinker / LogSnippetFetcher 接口，Phase 5 接入 |

---

## T4.8 ai-case-reviewer（B8）✅ DONE

| Item | Value |
|------|-------|
| **任务目标** | 用例评审批次、4 维度评分、冗余检测、覆盖率热力图 |
| **关联需求** | B8 |
| **修改文件范围** | `com.testflow.ai.casereview/**` |
| **依赖关系** | T3.5, T3.2 |
| **优先级** | P1 |
| **预估** | 6 d |
| **验收标准** | 1. 100 用例评审完整流程<br>2. 冗余对识别 ≥ 5 对（embedding 相似度 ≥ 0.85）<br>3. 覆盖率热力图按 module/接口展示<br>4. 单用例评审结果可追溯（批次列表） |

---

## T4.9 contract-test（C7）✅ DONE

| Item | Value |
|------|-------|
| **任务目标** | OpenAPI / .proto 基线管理 + Breaking Changes 检测 |
| **关联需求** | C7 |
| **修改文件范围** | `com.testflow.contract/**` |
| **依赖关系** | T4.1 |
| **优先级** | P1 |
| **预估** | 5 d |
| **验收标准** | 1. OpenAPI 检测：删除 field、改类型等 7 种 breaking 全部识别<br>2. .proto 检测：使用 `buf breaking` 或自实现 descriptor 对比<br>3. 误报率 ≤ 5%<br>4. 检测结果包含差异详情与影响范围 |

---

## T4.10 response-diff（C8）✅ DONE

| Item | Value |
|------|-------|
| **任务目标** | 两次执行响应对比 + 忽略规则 |
| **关联需求** | C8 |
| **修改文件范围** | `com.testflow.diff/**` |
| **依赖关系** | T4.1 |
| **优先级** | P1 |
| **预估** | 4 d |
| **验收标准** | 1. 1MB JSON 对比秒级返回<br>2. 忽略规则：JSONPath / 正则 / 字段名 全部支持<br>3. Diff 树支持深层嵌套（≥ 10 层）<br>4. 前端可渲染（左右分栏 + 高亮） |

---

## T4.11 data-snapshot（C6）✅ DONE

| Item | Value |
|------|-------|
| **任务目标** | 三种快照引擎、恢复、生命周期管理 |
| **关联需求** | C6 |
| **修改文件范围** | `com.testflow.data.snapshot/**` |
| **依赖关系** | T4.1 |
| **优先级** | P1 |
| **预估** | 5 d |
| **验收标准** | 1. Dump 引擎（MySQL / PostgreSQL）创建快照<br>2. Transaction 引擎用于单接口测试<br>3. Binlog 引擎为高级特性（验证可用即可）<br>4. 恢复幂等：恢复前自动备份当前<br>5. 过期清理 schedule 工作 |

---

## T4.12 param-combinator（C10）✅ DONE

| Item | Value |
|------|-------|
| **任务目标** | 5 种组合策略 + 批量入库 |
| **关联需求** | C10 |
| **修改文件范围** | `com.testflow.combinator/**` |
| **依赖关系** | T4.1 |
| **优先级** | P1 |
| **预估** | 3 d |
| **验收标准** | 1. Cartesian：参数 ≤ 4 时全组合<br>2. Pairwise：10 参数 × 3 值 → ≤ 30 组合<br>3. 边界 / 等价类 / 错误猜测策略各有 2 个示例<br>4. 预览不入库，确认后批量生成用例 |

---

## T4.13 ai-report-summarizer（B10）✅ DONE

| Item | Value |
|------|-------|
| **任务目标** | 报告 AI 总结 + 失败聚类 + 风险等级 |
| **关联需求** | B10 |
| **修改文件范围** | `com.testflow.ai.reportsummary/**`、报告模板嵌入 enricher |
| **依赖关系** | T3.5 |
| **优先级** | P1 |
| **预估** | 4 d |
| **验收标准** | 1. 总结字数 150~500 字<br>2. 失败聚类按错误特征分组（≥ 3 簇时）<br>3. 风险等级 4 级判断合理<br>4. HTML 报告中插入 AI 总结章节 |

---

## T4.14 前端联调 + 集成测试 + 文档 ✅ DONE

| Item | Value |
|------|-------|
| **任务目标** | 12 个新模块的前端入口与详情页、e2e、用户文档 |
| **关联需求** | 全部 Phase 4 |
| **修改文件范围** | 前端各模块页面、`tests/e2e/phase4/**`、`docs/phase4-features.md` |
| **依赖关系** | T4.2 ~ T4.13 |
| **优先级** | P0 |
| **预估** | 8 d |
| **验收标准** | 1. 失败用例详情页有「AI 分析」按钮<br>2. 用例列表有「AI 评审」入口<br>3. 报告页面展示 AI 总结<br>4. 数据工厂、契约测试、Diff、快照各自有管理页<br>5. e2e 覆盖 6 个 AI 能力的主路径 |

---

## 阶段汇总

| 维度 | 数值 |
|------|------|
| 总任务数 | 14 |
| P0 任务数 | 6 |
| P1 任务数 | 8 |
| 预估总人天 | ~65 人天（8-10 周，3 人并行）|
| 关键路径 | T4.1 → T4.4 → T4.5 / T4.7 → T4.14 |

## 出口条件（Phase 5 准入）

- [ ] T4.1 ~ T4.14 全部 `done`
- [ ] 6 项 AI 能力（B4~B8, B10）在 3 个真实项目上验证有效
- [ ] 6 项治理能力（C5~C10）上线
- [ ] AI 调用成本月报上线，反馈率 ≥ 60%
- [ ] B7 留好 TraceLinker / LogSnippetFetcher 扩展点，等待 Phase 5 D7 接入
