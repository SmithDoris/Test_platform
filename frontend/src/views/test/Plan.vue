<template>
  <div class="page-container">
    <div class="toolbar">
      <div class="toolbar-left">
        <h3 class="toolbar-title">测试计划</h3>
      </div>
      <div class="toolbar-right">
        <el-button type="primary" @click="openDrawer()">
          <el-icon><Plus /></el-icon>
          新建计划
        </el-button>
      </div>
    </div>

    <div class="table-card">
      <el-table :data="tableData" v-loading="loading" border stripe row-key="id">
        <el-table-column prop="name" label="计划名称" min-width="200" />
        <el-table-column label="类型" width="130" align="center">
          <template #default="{ row }">
            <el-tag :type="row.planType === 1 ? '' : 'warning'" size="small" effect="light">
              {{ row.planType === 1 ? '手动测试' : '自动化测试' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="状态" width="110" align="center">
          <template #default="{ row }">
            <el-tag :type="getStatusType(row.status)" size="small" effect="light">{{ getStatusText(row.status) }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="时间范围" width="280" align="center">
          <template #default="{ row }">
            <span class="time-range">
              <el-icon><Calendar /></el-icon>
              {{ row.startTime || '-' }} ~ {{ row.endTime || '-' }}
            </span>
          </template>
        </el-table-column>
        <el-table-column prop="description" label="描述" min-width="200" show-overflow-tooltip />
        <el-table-column label="操作" width="220" align="center" fixed="right">
          <template #default="{ row }">
            <el-button type="primary" link @click="openDrawer(row)">编辑</el-button>
            <el-button v-if="row.status === 0" type="success" link @click="handleStart(row)">
              <el-icon><VideoPlay /></el-icon>
              开始
            </el-button>
            <el-button v-if="row.status === 1" type="warning" link @click="handleComplete(row)">
              <el-icon><CircleCheck /></el-icon>
              完成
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

    <el-drawer v-model="drawerVisible" :title="drawerTitle" :size="520" direction="rtl" class="custom-drawer">
      <template #header>
        <div class="drawer-header">
          <el-icon class="drawer-icon"><Calendar /></el-icon>
          <span>{{ drawerTitle }}</span>
        </div>
      </template>
      <div class="drawer-body">
        <el-form :model="form" :rules="rules" ref="formRef" label-position="top">
          <el-form-item label="计划名称" prop="name">
            <el-input v-model="form.name" placeholder="请输入计划名称" clearable />
          </el-form-item>
          <el-form-item label="所属项目" prop="projectId">
            <el-select v-model="form.projectId" placeholder="请选择项目" style="width: 100%">
              <el-option v-for="p in projects" :key="p.id" :label="p.name" :value="p.id" />
            </el-select>
          </el-form-item>
          <el-form-item label="计划类型">
            <el-radio-group v-model="form.planType" class="plan-type-group">
              <el-radio-button :value="1">手动测试</el-radio-button>
              <el-radio-button :value="2">自动化测试</el-radio-button>
            </el-radio-group>
          </el-form-item>
          <el-form-item label="时间范围">
            <el-date-picker
              v-model="dateRange"
              type="daterange"
              range-separator="至"
              start-placeholder="开始日期"
              end-placeholder="结束日期"
              style="width: 100%"
            />
          </el-form-item>
          <el-form-item label="描述">
            <el-input v-model="form.description" type="textarea" :rows="4" placeholder="请输入计划描述" />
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
import { Plus, Calendar, VideoPlay, CircleCheck } from '@element-plus/icons-vue'
import request from '../../utils/request'

const loading = ref(false)
const tableData = ref([])
const total = ref(0)
const drawerVisible = ref(false)
const projects = ref([])
const dateRange = ref([])
const formRef = ref()

const queryParams = reactive({ pageNum: 1, pageSize: 10 })

const form = reactive({
  id: null, name: '', projectId: null, planType: 1, startTime: null, endTime: null, description: ''
})

const rules = {
  name: [{ required: true, message: '请输入计划名称', trigger: 'blur' }],
  projectId: [{ required: true, message: '请选择项目', trigger: 'change' }]
}

const drawerTitle = computed(() => form.id ? '编辑计划' : '新建计划')

const getStatusType = (s) => ({ 0: 'info', 1: 'warning', 2: 'success', 3: '' }[s] || '')
const getStatusText = (s) => ({ 0: '未开始', 1: '进行中', 2: '已完成', 3: '已取消' }[s] || '')

const loadData = async () => {
  loading.value = true
  try {
    const res = await request.get('/test/plan/list', { params: queryParams })
    tableData.value = res.data.rows || []
    total.value = res.data.total || 0
  } finally { loading.value = false }
}

const loadProjects = async () => {
  const res = await request.get('/test/project/list', { params: { pageNum: 1, pageSize: 100 } })
  projects.value = res.data.rows || []
}

const openDrawer = (row) => {
  if (formRef.value) formRef.value.clearValidate()
  if (row) {
    Object.assign(form, row)
    if (row.startTime && row.endTime) dateRange.value = [row.startTime, row.endTime]
    else dateRange.value = []
  } else {
    Object.assign(form, { id: null, name: '', projectId: null, planType: 1, startTime: null, endTime: null, description: '' })
    dateRange.value = []
  }
  drawerVisible.value = true
}

const handleSubmit = async () => {
  await formRef.value.validate()
  if (dateRange.value.length === 2) {
    form.startTime = dateRange.value[0]
    form.endTime = dateRange.value[1]
  }
  const method = form.id ? 'put' : 'post'
  await request[method]('/test/plan', form)
  ElMessage.success('操作成功')
  drawerVisible.value = false
  loadData()
}

const handleStart = async (row) => {
  await ElMessageBox.confirm(`确定开始计划 "${row.name}"？`, '开始确认', { type: 'info' })
  await request.post(`/test/plan/start/${row.id}`)
  ElMessage.success('计划已开始')
  loadData()
}

const handleComplete = async (row) => {
  await request.post(`/test/plan/complete/${row.id}`)
  ElMessage.success('计划已完成')
  loadData()
}

const handleDelete = async (id) => {
  await ElMessageBox.confirm('确认删除该计划？', '删除确认', { type: 'warning' })
  await request.delete(`/test/plan/${id}`)
  ElMessage.success('删除成功')
  loadData()
}

onMounted(() => { loadData(); loadProjects() })
</script>

<style scoped>
.page-container { padding: 24px; min-height: 100%; }

.toolbar { display: flex; align-items: center; justify-content: space-between; margin-bottom: 20px; padding: 0 4px; }
.toolbar-title { margin: 0; font-size: 18px; font-weight: 600; color: var(--el-text-color-primary); }

.table-card { background: var(--el-bg-color); border-radius: 12px; padding: 4px; border: 1px solid var(--el-border-color-light); }

.time-range { display: flex; align-items: center; gap: 4px; font-size: 13px; color: #606266; }

.pagination-wrapper { display: flex; justify-content: flex-end; padding: 16px 0 8px; }

.drawer-header { display: flex; align-items: center; gap: 10px; font-size: 16px; font-weight: 600; color: var(--el-text-color-primary); }
.drawer-icon { color: var(--el-color-primary); font-size: 20px; }
.drawer-body { padding: 0 4px; }

.plan-type-group { width: 100%; }
.plan-type-group :deep(.el-radio-button__inner) { width: 120px; text-align: center; }

.drawer-footer { display: flex; justify-content: flex-end; gap: 12px; padding: 16px 20px; border-top: 1px solid var(--el-border-color-light); }
</style>
