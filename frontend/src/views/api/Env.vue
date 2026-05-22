<template>
  <div class="page-container">
    <div class="toolbar">
      <div class="toolbar-left">
        <h3 class="toolbar-title">环境配置</h3>
      </div>
      <div class="toolbar-right">
        <el-button type="primary" @click="openDrawer()">
          <el-icon><Plus /></el-icon>
          新建环境
        </el-button>
      </div>
    </div>

    <div class="table-card">
      <el-table :data="tableData" v-loading="loading" border stripe row-key="id">
        <el-table-column prop="name" label="环境名称" min-width="140" show-overflow-tooltip />
        <el-table-column prop="projectName" label="所属项目" width="150" show-overflow-tooltip />
        <el-table-column prop="baseUrl" label="Base URL" min-width="240" show-overflow-tooltip>
          <template #default="{ row }">
            <span class="url-text">{{ row.baseUrl }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="description" label="描述" min-width="180" show-overflow-tooltip />
        <el-table-column prop="createTime" label="创建时间" width="180" align="center" />
        <el-table-column label="操作" width="140" align="center" fixed="right">
          <template #default="{ row }">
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

    <el-drawer v-model="drawerVisible" :title="drawerTitle" :size="580" direction="rtl" class="custom-drawer">
      <template #header>
        <div class="drawer-header">
          <el-icon class="drawer-icon"><Setting /></el-icon>
          <span>{{ drawerTitle }}</span>
        </div>
      </template>
      <div class="drawer-body">
        <el-form :model="form" :rules="rules" ref="formRef" label-position="top">
          <el-form-item label="环境名称" prop="name">
            <el-input v-model="form.name" placeholder="如：开发环境、测试环境" clearable />
          </el-form-item>
          <el-form-item label="所属项目" prop="projectId">
            <el-select v-model="form.projectId" placeholder="请选择所属项目" style="width: 100%">
              <el-option v-for="p in projects" :key="p.id" :label="p.name" :value="p.id" />
            </el-select>
          </el-form-item>
          <el-form-item label="Base URL" prop="baseUrl">
            <el-input v-model="form.baseUrl" placeholder="如：https://api.example.com" clearable>
              <template #prefix><el-icon><Link /></el-icon></template>
            </el-input>
          </el-form-item>
          <el-divider content-position="left">全局配置</el-divider>
          <el-form-item label="全局变量 (JSON)">
            <el-input v-model="form.variables" type="textarea" :rows="4" placeholder='{"token": "xxx", "version": "v1"}' class="code-textarea" />
          </el-form-item>
          <el-form-item label="全局请求头 (JSON)">
            <el-input v-model="form.headers" type="textarea" :rows="3" placeholder='{"Content-Type": "application/json", "Authorization": "Bearer xxx"}' class="code-textarea" />
          </el-form-item>
          <el-form-item label="描述">
            <el-input v-model="form.description" type="textarea" :rows="2" placeholder="请输入环境描述" />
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
import { Plus, Setting, Link } from '@element-plus/icons-vue'
import request from '../../utils/request'

const loading = ref(false)
const tableData = ref([])
const total = ref(0)
const drawerVisible = ref(false)
const projects = ref([])
const formRef = ref()

const queryParams = reactive({ pageNum: 1, pageSize: 10, projectId: null })

const form = reactive({
  id: null,
  name: '',
  projectId: null,
  baseUrl: '',
  variables: '',
  headers: '',
  description: ''
})

const rules = {
  name: [{ required: true, message: '请输入环境名称', trigger: 'blur' }],
  projectId: [{ required: true, message: '请选择项目', trigger: 'change' }],
  baseUrl: [{ required: true, message: '请输入 Base URL', trigger: 'blur' }]
}

const drawerTitle = computed(() => form.id ? '编辑环境' : '新建环境')

const loadData = async () => {
  loading.value = true
  try {
    const res = await request.get('/env/list', { params: queryParams })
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
  if (row) Object.assign(form, row)
  else Object.assign(form, { id: null, name: '', projectId: null, baseUrl: '', variables: '', headers: '', description: '' })
  drawerVisible.value = true
}

const handleSubmit = async () => {
  await formRef.value.validate()
  const method = form.id ? 'put' : 'post'
  await request[method]('/env', form)
  ElMessage.success('操作成功')
  drawerVisible.value = false
  loadData()
}

const handleDelete = async (id) => {
  await ElMessageBox.confirm('确认删除该环境？', '删除确认', { type: 'warning' })
  await request.delete(`/env/${id}`)
  ElMessage.success('删除成功')
  loadData()
}

onMounted(() => { loadData(); loadProjects() })
</script>

<style scoped>
.page-container { padding: 24px; min-height: 100%; }

.toolbar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 20px;
  padding: 0 4px;
}
.toolbar-title {
  margin: 0;
  font-size: 18px;
  font-weight: 600;
  color: var(--el-text-color-primary);
}

.table-card {
  background: var(--el-bg-color);
  border-radius: 12px;
  padding: 4px;
  border: 1px solid var(--el-border-color-light);
}

.url-text {
  font-family: 'SF Mono', 'Monaco', monospace;
  font-size: 13px;
  color: #67c23a;
}

.pagination-wrapper {
  display: flex;
  justify-content: flex-end;
  padding: 16px 0 8px;
}

.drawer-header {
  display: flex;
  align-items: center;
  gap: 10px;
  font-size: 16px;
  font-weight: 600;
  color: var(--el-text-color-primary);
}
.drawer-icon { color: var(--el-color-primary); font-size: 20px; }

.drawer-body { padding: 0 4px; }

.code-textarea :deep(.el-textarea__inner) {
  font-family: 'SF Mono', 'Monaco', 'Menlo', monospace;
  font-size: 13px;
  resize: vertical;
}

.drawer-footer {
  display: flex;
  justify-content: flex-end;
  gap: 12px;
  padding: 16px 20px;
  border-top: 1px solid var(--el-border-color-light);
}
</style>
