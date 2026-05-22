<template>
  <div class="page-container">
    <div class="toolbar">
      <div class="toolbar-left">
        <h3 class="toolbar-title">定时任务</h3>
      </div>
      <div class="toolbar-right">
        <el-select v-model="queryParams.projectId" placeholder="选择项目" clearable style="width: 180px" @change="loadData">
          <el-option v-for="p in projects" :key="p.id" :label="p.name" :value="p.id" />
        </el-select>
        <el-select v-model="queryParams.status" placeholder="状态" clearable style="width: 120px" @change="loadData">
          <el-option label="已禁用" :value="0" />
          <el-option label="已启用" :value="1" />
        </el-select>
        <el-button type="primary" @click="openDrawer()">
          <el-icon><Plus /></el-icon>
          新建任务
        </el-button>
      </div>
    </div>

    <div class="table-card">
      <el-table :data="tableData" v-loading="loading" border stripe row-key="id">
        <el-table-column prop="name" label="任务名称" min-width="160" />
        <el-table-column label="任务类型" width="130" align="center">
          <template #default="{ row }">
            <el-tag type="info" effect="light">{{ row.taskTypeText }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="Cron 表达式" width="170" align="center">
          <template #default="{ row }">
            <code class="cron-text">{{ row.cronExpression }}</code>
          </template>
        </el-table-column>
        <el-table-column label="状态" width="90" align="center">
          <template #default="{ row }">
            <el-switch
              :model-value="row.status === 1"
              @change="handleStatusChange(row)"
            />
          </template>
        </el-table-column>
        <el-table-column prop="description" label="描述" min-width="220" show-overflow-tooltip />
        <el-table-column prop="createTime" label="创建时间" width="180" align="center" />
        <el-table-column label="操作" width="200" align="center" fixed="right">
          <template #default="{ row }">
            <el-button type="primary" link @click="openDrawer(row)">编辑</el-button>
            <el-button type="success" link @click="handleRun(row)">立即执行</el-button>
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
          <el-icon class="drawer-icon"><Timer /></el-icon>
          <span>{{ drawerTitle }}</span>
        </div>
      </template>
      <div class="drawer-body">
        <el-form :model="form" :rules="rules" ref="formRef" label-position="top">
          <el-form-item label="任务名称" prop="name">
            <el-input v-model="form.name" placeholder="请输入任务名称" clearable />
          </el-form-item>
          <el-form-item label="所属项目" prop="projectId">
            <el-select v-model="form.projectId" placeholder="请选择项目" style="width: 100%">
              <el-option v-for="p in projects" :key="p.id" :label="p.name" :value="p.id" />
            </el-select>
          </el-form-item>
          <el-form-item label="任务类型" prop="taskType">
            <el-select v-model="form.taskType" placeholder="请选择任务类型" style="width: 100%">
              <el-option label="接口用例" value="API_CASE" />
              <el-option label="场景编排" value="SCENARIO" />
              <el-option label="测试计划" value="TEST_PLAN" />
            </el-select>
          </el-form-item>
          <el-form-item label="目标 ID" prop="targetId">
            <el-input-number v-model="form.targetId" :min="1" placeholder="关联的用例/场景/计划ID" style="width: 100%" />
          </el-form-item>
          <el-form-item label="Cron 表达式" prop="cronExpression">
            <el-input v-model="form.cronExpression" placeholder="如: 0 0 2 * * ? (每天凌晨2点)" clearable>
              <template #prefix><el-icon><Clock /></el-icon></template>
            </el-input>
            <div class="cron-helper">
              <el-tag size="small" @click="setCron('0 0 8 * * ?')" class="cron-tag">每天8点</el-tag>
              <el-tag size="small" @click="setCron('0 0/30 * * * ?')" class="cron-tag">每30分钟</el-tag>
              <el-tag size="small" @click="setCron('0 0 2 ? * MON-FRI')" class="cron-tag">工作日2点</el-tag>
            </div>
          </el-form-item>
          <el-form-item label="描述">
            <el-input v-model="form.description" type="textarea" :rows="3" placeholder="请输入任务描述" />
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
import { Plus, Timer, Clock } from '@element-plus/icons-vue'
import request from '../../utils/request'

const loading = ref(false)
const tableData = ref([])
const total = ref(0)
const drawerVisible = ref(false)
const projects = ref([])
const formRef = ref()

const queryParams = reactive({ pageNum: 1, pageSize: 10, projectId: null, status: null })

const form = reactive({
  id: null, name: '', projectId: null, taskType: '', targetId: null, cronExpression: '', description: ''
})

const rules = {
  name: [{ required: true, message: '请输入任务名称', trigger: 'blur' }],
  projectId: [{ required: true, message: '请选择项目', trigger: 'change' }],
  taskType: [{ required: true, message: '请选择任务类型', trigger: 'change' }],
  targetId: [{ required: true, message: '请输入目标ID', trigger: 'blur' }],
  cronExpression: [{ required: true, message: '请输入 Cron 表达式', trigger: 'blur' }]
}

const drawerTitle = computed(() => form.id ? '编辑任务' : '新建任务')

const taskTypeMap = { 'API_CASE': '接口用例', 'SCENARIO': '场景编排', 'TEST_PLAN': '测试计划' }

const loadData = async () => {
  loading.value = true
  try {
    const res = await request.get('/test/schedule/list', { params: queryParams })
    const records = res.data.rows || []
    records.forEach(r => {
      r.taskTypeText = taskTypeMap[r.taskType] || r.taskType
    })
    tableData.value = records
    total.value = res.data.total || 0
  } finally { loading.value = false }
}

const loadProjects = async () => {
  const res = await request.get('/test/project/list', { params: { pageNum: 1, pageSize: 100 } })
  projects.value = res.data.rows || []
}

const setCron = (cron) => { form.cronExpression = cron }

const openDrawer = (row) => {
  if (formRef.value) formRef.value.clearValidate()
  if (row) Object.assign(form, row)
  else Object.assign(form, { id: null, name: '', projectId: null, taskType: '', targetId: null, cronExpression: '', description: '' })
  drawerVisible.value = true
}

const handleSubmit = async () => {
  await formRef.value.validate()
  const method = form.id ? 'put' : 'post'
  await request[method]('/test/schedule', form)
  ElMessage.success('操作成功')
  drawerVisible.value = false
  loadData()
}

const handleDelete = async (id) => {
  await ElMessageBox.confirm('确认删除该任务？', '删除确认', { type: 'warning' })
  await request.delete(`/test/schedule/${id}`)
  ElMessage.success('删除成功')
  loadData()
}

const handleStatusChange = async (row) => {
  const newStatus = row.status === 1 ? 0 : 1
  await request.post(`/test/schedule/${row.id}/${newStatus === 1 ? 'enable' : 'disable'}`)
  ElMessage.success(newStatus === 1 ? '任务已启用' : '任务已禁用')
  loadData()
}

const handleRun = async (row) => {
  await ElMessageBox.confirm(`确定立即执行任务 "${row.name}"？`, '执行确认', { type: 'info' })
  try {
    await request.post(`/test/schedule/${row.id}/run`)
    ElMessage.success('任务已开始执行')
  } catch (e) { ElMessage.error(e.message || '执行失败') }
}

onMounted(() => { loadData(); loadProjects() })
</script>

<style scoped>
.page-container { padding: 24px; min-height: 100%; }

.toolbar { display: flex; align-items: center; justify-content: space-between; margin-bottom: 20px; padding: 0 4px; }
.toolbar-title { margin: 0; font-size: 18px; font-weight: 600; color: var(--el-text-color-primary); }
.toolbar-right { display: flex; gap: 10px; align-items: center; flex-wrap: wrap; }

.table-card { background: var(--el-bg-color); border-radius: 12px; padding: 4px; border: 1px solid var(--el-border-color-light); }

.cron-text { font-family: 'SF Mono', 'Monaco', monospace; font-size: 12px; padding: 2px 8px; background: #f5f7fa; border-radius: 4px; color: #409eff; }

.pagination-wrapper { display: flex; justify-content: flex-end; padding: 16px 0 8px; }

.drawer-header { display: flex; align-items: center; gap: 10px; font-size: 16px; font-weight: 600; color: var(--el-text-color-primary); }
.drawer-icon { color: var(--el-color-primary); font-size: 20px; }
.drawer-body { padding: 0 4px; }

.cron-helper { display: flex; gap: 8px; margin-top: 10px; }
.cron-tag { cursor: pointer; }

.drawer-footer { display: flex; justify-content: flex-end; gap: 12px; padding: 16px 20px; border-top: 1px solid var(--el-border-color-light); }
</style>
