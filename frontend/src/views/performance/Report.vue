<template>
  <div class="page-container">
    <div class="toolbar">
      <div class="toolbar-left">
        <h3 class="toolbar-title">测试报告</h3>
      </div>
    </div>

    <div class="table-card">
      <el-table :data="tableData" v-loading="loading" border stripe row-key="id">
        <el-table-column prop="name" label="报告名称" min-width="240" show-overflow-tooltip />
        <el-table-column label="类型" width="120" align="center">
          <template #default="{ row }">
            <el-tag :type="getTypeTagType(row.testType)" size="small" effect="light">{{ getTypeText(row.testType) }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="执行结果" width="280" align="center">
          <template #default="{ row }">
            <div class="result-bar">
              <div class="result-item pass">
                <span class="dot"></span>
                <span class="label">通过</span>
                <span class="value">{{ row.passCount || 0 }}</span>
              </div>
              <div class="result-item fail">
                <span class="dot"></span>
                <span class="label">失败</span>
                <span class="value">{{ row.failCount || 0 }}</span>
              </div>
              <div class="result-item total">
                <span class="label">合计</span>
                <span class="value">{{ row.totalCount || 0 }}</span>
              </div>
            </div>
          </template>
        </el-table-column>
        <el-table-column label="通过率" width="110" align="center">
          <template #default="{ row }">
            <div class="pass-rate" :class="getPassRateClass(row.passRate)">
              {{ row.passRate != null ? Number(row.passRate).toFixed(1) : '0.0' }}%
            </div>
          </template>
        </el-table-column>
        <el-table-column label="状态" width="80" align="center">
          <template #default="{ row }">
            <el-tag :type="row.status === 2 ? 'success' : row.status === 3 ? 'danger' : 'info'" size="small">
              {{ row.status === 2 ? '完成' : row.status === 3 ? '失败' : '执行中' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="createTime" label="创建时间" width="180" align="center" />
        <el-table-column label="操作" width="180" align="center" fixed="right">
          <template #default="{ row }">
            <el-button type="primary" link @click="handleDetail(row)">详情</el-button>
            <el-button type="success" link @click="handleExport(row)">
              <el-icon><Download /></el-icon>导出
            </el-button>
            <el-button type="danger" link @click="handleDelete(row.id)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>
      <div class="pagination-wrapper">
        <el-pagination
          v-model:current-page="queryParams.pageNum"
          v-model:page-size="queryParams.pageSize"
          :total="total"
          :page-sizes="[10, 20, 50]"
          @current-change="loadData"
          layout="total, sizes, prev, pager, next"
        />
      </div>
    </div>

    <!-- 报告详情 Drawer -->
    <el-drawer v-model="detailDrawerVisible" title="报告详情" :size="780" direction="rtl" class="custom-drawer">
      <template #header>
        <div class="drawer-header">
          <el-icon class="drawer-icon"><Document /></el-icon>
          <span>{{ detailReport?.name }}</span>
        </div>
      </template>
      <div class="drawer-body" v-if="detailReport">
        <div class="detail-stats">
          <div class="stat-card">
            <div class="stat-label">总用例数</div>
            <div class="stat-value">{{ detailReport.totalCount || 0 }}</div>
          </div>
          <div class="stat-card pass">
            <div class="stat-label">通过</div>
            <div class="stat-value">{{ detailReport.passCount || 0 }}</div>
          </div>
          <div class="stat-card fail">
            <div class="stat-label">失败</div>
            <div class="stat-value">{{ detailReport.failCount || 0 }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">通过率</div>
            <div class="stat-value" :class="getPassRateClass(detailReport.passRate)">
              {{ detailReport.passRate != null ? Number(detailReport.passRate).toFixed(1) : '0.0' }}%
            </div>
          </div>
          <div class="stat-card" v-if="detailReport.avgResponseTime != null">
            <div class="stat-label">平均响应</div>
            <div class="stat-value">{{ Number(detailReport.avgResponseTime).toFixed(0) }}ms</div>
          </div>
          <div class="stat-card" v-if="detailReport.tps != null">
            <div class="stat-label">TPS</div>
            <div class="stat-value">{{ Number(detailReport.tps).toFixed(2) }}</div>
          </div>
        </div>

        <div class="chart-section" v-if="reportChartData">
          <div class="chart-title">通过/失败分布</div>
          <div class="chart-bar">
            <div class="bar-pass" :style="{ width: (detailReport.passCount || 0) / (detailReport.totalCount || 1) * 100 + '%' }">
              <span v-if="detailReport.passCount > 0">{{ detailReport.passCount }}</span>
            </div>
            <div class="bar-fail" :style="{ width: (detailReport.failCount || 0) / (detailReport.totalCount || 1) * 100 + '%' }">
              <span v-if="detailReport.failCount > 0">{{ detailReport.failCount }}</span>
            </div>
          </div>
        </div>

        <div class="meta-info" v-if="detailReport.startTime || detailReport.endTime">
          <el-descriptions :column="2" border size="small">
            <el-descriptions-item label="开始时间">{{ detailReport.startTime }}</el-descriptions-item>
            <el-descriptions-item label="结束时间">{{ detailReport.endTime }}</el-descriptions-item>
            <el-descriptions-item label="报告类型">{{ getTypeText(detailReport.testType) }}</el-descriptions-item>
            <el-descriptions-item label="状态">
              <el-tag :type="detailReport.status === 2 ? 'success' : detailReport.status === 3 ? 'danger' : 'info'" size="small">
                {{ detailReport.status === 2 ? '完成' : detailReport.status === 3 ? '失败' : '执行中' }}
              </el-tag>
            </el-descriptions-item>
          </el-descriptions>
        </div>
      </div>
    </el-drawer>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Document, Download } from '@element-plus/icons-vue'
import request from '../../utils/request'

const loading = ref(false)
const tableData = ref([])
const total = ref(0)
const detailDrawerVisible = ref(false)
const detailReport = ref(null)
const reportChartData = ref(null)
const queryParams = reactive({ pageNum: 1, pageSize: 10 })

const getTypeText = (t) => ({ 'FUNCTIONAL': '功能测试', 'API': '接口测试', 'PERFORMANCE': '性能测试' }[t] || t || '')
const getTypeTagType = (t) => ({ 'FUNCTIONAL': '', 'API': 'warning', 'PERFORMANCE': 'success' }[t] || 'info')

const getPassRateClass = (rate) => {
  if (rate == null) return 'rate-zero'
  if (rate >= 90) return 'rate-high'
  if (rate >= 70) return 'rate-mid'
  return 'rate-low'
}

const loadData = async () => {
  loading.value = true
  try {
    const res = await request.get('/performance/report/list', { params: queryParams })
    tableData.value = res.data.rows || []
    total.value = res.data.total || 0
  } finally { loading.value = false }
}

const handleDetail = async (row) => {
  try {
    const res = await request.get(`/performance/report/${row.id}`)
    detailReport.value = res.data
    reportChartData.value = detailReport.value
    detailDrawerVisible.value = true
  } catch (e) {
    detailReport.value = row
    detailDrawerVisible.value = true
  }
}

const handleExport = async (row) => {
  try {
    const res = await request.get(`/performance/report/${row.id}/export/excel`, { responseType: 'blob' })
    const blob = new Blob([res], { type: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet' })
    const url = URL.createObjectURL(blob)
    const a = document.createElement('a')
    a.href = url
    a.download = `report_${row.id}.xlsx`
    a.click()
    URL.revokeObjectURL(url)
    ElMessage.success('导出成功')
  } catch (e) {
    ElMessage.error('导出失败')
  }
}

const handleDelete = async (id) => {
  await ElMessageBox.confirm('确认删除该报告？', '删除确认', { type: 'warning' })
  await request.delete(`/performance/report/${id}`)
  ElMessage.success('删除成功')
  loadData()
}

onMounted(() => loadData())
</script>

<style scoped>
.page-container { padding: 24px; min-height: 100%; }

.toolbar { display: flex; align-items: center; justify-content: space-between; margin-bottom: 20px; padding: 0 4px; }
.toolbar-title { margin: 0; font-size: 18px; font-weight: 600; color: var(--el-text-color-primary); }

.table-card { background: var(--el-bg-color); border-radius: 12px; padding: 4px; border: 1px solid var(--el-border-color-light); }

.result-bar { display: flex; align-items: center; justify-content: center; gap: 16px; }
.result-item { display: flex; align-items: center; gap: 4px; font-size: 13px; }
.result-item .dot { width: 8px; height: 8px; border-radius: 50%; }
.result-item.pass .dot { background: #67c23a; }
.result-item.fail .dot { background: #f56c6c; }
.result-item.pass { color: #67c23a; }
.result-item.fail { color: #f56c6c; }
.result-item .label { color: #909399; }
.result-item .value { font-weight: 600; }

.pass-rate {
  font-size: 15px;
  font-weight: 700;
  font-family: 'SF Mono', 'Monaco', monospace;
}
.rate-high { color: #67c23a; }
.rate-mid { color: #e6a23c; }
.rate-low { color: #f56c6c; }
.rate-zero { color: #909399; }

.pagination-wrapper { display: flex; justify-content: flex-end; padding: 16px 0 8px; }

.drawer-header { display: flex; align-items: center; gap: 10px; font-size: 16px; font-weight: 600; }
.drawer-icon { color: var(--el-color-primary); font-size: 20px; }
.drawer-body { padding: 0 4px; }

.detail-stats { display: grid; grid-template-columns: repeat(6, 1fr); gap: 12px; margin-bottom: 20px; }
.stat-card { background: var(--el-fill-color-light); border-radius: 8px; padding: 16px; text-align: center; }
.stat-card.pass { background: #f0f9eb; }
.stat-card.fail { background: #fef0f0; }
.stat-label { font-size: 12px; color: #909399; margin-bottom: 8px; }
.stat-value { font-size: 22px; font-weight: 700; font-family: 'SF Mono', 'Monaco', monospace; }
.stat-value.rate-high { color: #67c23a; }
.stat-value.rate-mid { color: #e6a23c; }
.stat-value.rate-low { color: #f56c6c; }

.chart-section { margin-bottom: 20px; }
.chart-title { font-size: 14px; font-weight: 600; color: var(--el-text-color-primary); margin-bottom: 12px; }
.chart-bar { display: flex; height: 36px; border-radius: 6px; overflow: hidden; }
.bar-pass { background: #67c23a; display: flex; align-items: center; justify-content: center; color: white; font-weight: 600; font-size: 13px; transition: width 0.5s; }
.bar-fail { background: #f56c6c; display: flex; align-items: center; justify-content: center; color: white; font-weight: 600; font-size: 13px; transition: width 0.5s; }

.meta-info { margin-top: 16px; }
</style>
