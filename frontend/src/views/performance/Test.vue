<template>
  <div class="page-container">
    <div class="toolbar">
      <div class="toolbar-left">
        <h3 class="toolbar-title">性能测试</h3>
      </div>
      <div class="toolbar-right">
        <el-button type="primary" @click="openDrawer()">
          <el-icon><Plus /></el-icon>
          新建压测
        </el-button>
      </div>
    </div>

    <div class="table-card">
      <el-table :data="tableData" v-loading="loading" border stripe row-key="id">
        <el-table-column prop="name" label="压测名称" min-width="200" />
        <el-table-column label="状态" width="110" align="center">
          <template #default="{ row }">
            <el-tag :type="getStatusType(row.status)" effect="light">{{ getStatusText(row.status) }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="config" label="配置信息" min-width="200" show-overflow-tooltip>
          <template #default="{ row }">
            <code class="config-text">{{ row.config || '-' }}</code>
          </template>
        </el-table-column>
        <el-table-column prop="createTime" label="创建时间" width="180" align="center" />
        <el-table-column label="操作" width="220" align="center" fixed="right">
          <template #default="{ row }">
            <el-button v-if="row.status === 0" type="success" link @click="handleStart(row)">
              <el-icon><VideoPlay /></el-icon>
              启动
            </el-button>
            <el-button v-if="row.status === 1" type="warning" link @click="handleStop(row)">
              <el-icon><VideoPause /></el-icon>
              停止
            </el-button>
            <el-button type="primary" link @click="openDrawer(row)">编辑</el-button>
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

    <el-drawer v-model="drawerVisible" :title="drawerTitle" :size="540" direction="rtl" class="custom-drawer">
      <template #header>
        <div class="drawer-header">
          <el-icon class="drawer-icon"><TrendCharts /></el-icon>
          <span>{{ drawerTitle }}</span>
        </div>
      </template>
      <div class="drawer-body">
        <el-form :model="form" :rules="rules" ref="formRef" label-position="top">
          <el-form-item label="压测名称" prop="name">
            <el-input v-model="form.name" placeholder="请输入压测名称，如：登录接口压测" clearable />
          </el-form-item>
          <el-form-item label="压测配置 (JSON)">
            <el-input
              v-model="form.config"
              type="textarea"
              :rows="8"
              placeholder='{"threads": 100, "duration": 300, "rampUp": 10, "targetUrl": "https://api.example.com", "method": "GET", "body": ""}'
              class="code-textarea"
            />
          </el-form-item>
        </el-form>
      </div>
      <template #footer>
        <div class="drawer-footer">
          <el-button @click="drawerVisible = false">取消</el-button>
          <el-button type="primary" @click="handleSubmit">保存</el-button>
        </div>
      </template>
    </el-drawer>
  </div>
</template>

<script setup>
import { ref, reactive, computed, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Plus, VideoPlay, VideoPause, TrendCharts } from '@element-plus/icons-vue'
import request from '../../utils/request'

const loading = ref(false)
const tableData = ref([])
const total = ref(0)
const drawerVisible = ref(false)
const formRef = ref()

const queryParams = reactive({ pageNum: 1, pageSize: 10 })

const form = reactive({ id: null, name: '', config: '' })

const rules = {
  name: [{ required: true, message: '请输入压测名称', trigger: 'blur' }]
}

const drawerTitle = computed(() => form.id ? '编辑压测' : '新建压测')

const getStatusType = (s) => ({ 0: 'info', 1: 'warning', 2: 'success' }[s] || '')
const getStatusText = (s) => ({ 0: '未执行', 1: '执行中', 2: '已完成' }[s] || '')

const loadData = async () => {
  loading.value = true
  try {
    const res = await request.get('/performance/test/list', { params: queryParams })
    tableData.value = res.data.rows || []
    total.value = res.data.total || 0
  } finally { loading.value = false }
}

const openDrawer = (row) => {
  if (formRef.value) formRef.value.clearValidate()
  if (row) Object.assign(form, row)
  else Object.assign(form, { id: null, name: '', config: '{"threads": 100, "duration": 300, "rampUp": 10}' })
  drawerVisible.value = true
}

const handleSubmit = async () => {
  await formRef.value.validate()
  const method = form.id ? 'put' : 'post'
  await request[method]('/performance/test', form)
  ElMessage.success('操作成功')
  drawerVisible.value = false
  loadData()
}

const handleStart = async (row) => {
  await ElMessageBox.confirm(`确定启动压测 "${row.name}"？`, '启动确认', { type: 'info' })
  await request.post(`/performance/test/start/${row.id}`)
  ElMessage.success('压测已启动')
  loadData()
}

const handleStop = async (row) => {
  await request.post(`/performance/test/stop/${row.id}`)
  ElMessage.success('压测已停止')
  loadData()
}

const handleDelete = async (id) => {
  await ElMessageBox.confirm('确认删除该压测？', '删除确认', { type: 'warning' })
  await request.delete(`/performance/test/${id}`)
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

.config-text { font-family: 'SF Mono', 'Monaco', monospace; font-size: 12px; color: #909399; }

.pagination-wrapper { display: flex; justify-content: flex-end; padding: 16px 0 8px; }

.drawer-header { display: flex; align-items: center; gap: 10px; font-size: 16px; font-weight: 600; color: var(--el-text-color-primary); }
.drawer-icon { color: var(--el-color-primary); font-size: 20px; }
.drawer-body { padding: 0 4px; }

.code-textarea :deep(.el-textarea__inner) { font-family: 'SF Mono', 'Monaco', 'Menlo', monospace; font-size: 13px; resize: vertical; }

.drawer-footer { display: flex; justify-content: flex-end; gap: 12px; padding: 16px 20px; border-top: 1px solid var(--el-border-color-light); }
</style>
