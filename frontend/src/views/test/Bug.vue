<template>
  <div class="page-container">
    <div class="toolbar">
      <div class="toolbar-left">
        <h3 class="toolbar-title">缺陷管理</h3>
      </div>
      <div class="toolbar-right">
        <el-button type="primary" @click="openDrawer()">
          <el-icon><Plus /></el-icon>
          新建缺陷
        </el-button>
      </div>
    </div>

    <div class="table-card">
      <el-table :data="tableData" v-loading="loading" border stripe row-key="id">
        <el-table-column prop="bugNo" label="缺陷编号" width="160" />
        <el-table-column prop="title" label="缺陷标题" min-width="240" show-overflow-tooltip />
        <el-table-column label="严重程度" width="100" align="center">
          <template #default="{ row }">
            <el-tag :type="getSeverityType(row.severity)" size="small" effect="light">{{ getSeverityText(row.severity) }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="状态" width="110" align="center">
          <template #default="{ row }">
            <el-tag :type="getStatusType(row.status)" size="small" effect="light">{{ getStatusText(row.status) }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="description" label="描述" min-width="220" show-overflow-tooltip />
        <el-table-column prop="createTime" label="创建时间" width="180" align="center" />
        <el-table-column label="操作" width="200" align="center" fixed="right">
          <template #default="{ row }">
            <el-button type="primary" link @click="openDrawer(row)">编辑</el-button>
            <el-button v-if="row.status === 0" type="success" link @click="handleAssign(row)">分配</el-button>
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

    <el-drawer v-model="drawerVisible" :title="drawerTitle" :size="560" direction="rtl" class="custom-drawer">
      <template #header>
        <div class="drawer-header">
          <el-icon class="drawer-icon"><Warning /></el-icon>
          <span>{{ drawerTitle }}</span>
        </div>
      </template>
      <div class="drawer-body">
        <el-form :model="form" :rules="rules" ref="formRef" label-position="top">
          <el-form-item label="缺陷标题" prop="title">
            <el-input v-model="form.title" placeholder="请输入缺陷标题" clearable />
          </el-form-item>
          <el-form-item label="所属项目" prop="projectId">
            <el-select v-model="form.projectId" placeholder="请选择项目" style="width: 100%">
              <el-option v-for="p in projects" :key="p.id" :label="p.name" :value="p.id" />
            </el-select>
          </el-form-item>
          <el-row :gutter="16">
            <el-col :span="12">
              <el-form-item label="严重程度">
                <el-select v-model="form.severity" style="width: 100%">
                  <el-option label="致命" :value="1" />
                  <el-option label="严重" :value="2" />
                  <el-option label="一般" :value="3" />
                  <el-option label="轻微" :value="4" />
                </el-select>
              </el-form-item>
            </el-col>
            <el-col :span="12">
              <el-form-item label="优先级">
                <el-select v-model="form.priority" style="width: 100%">
                  <el-option label="高" :value="1" />
                  <el-option label="中" :value="2" />
                  <el-option label="低" :value="3" />
                </el-select>
              </el-form-item>
            </el-col>
          </el-row>
          <el-form-item label="缺陷描述">
            <el-input v-model="form.description" type="textarea" :rows="6" placeholder="请详细描述缺陷内容" />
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
import { Plus, Warning } from '@element-plus/icons-vue'
import request from '../../utils/request'

const loading = ref(false)
const tableData = ref([])
const total = ref(0)
const drawerVisible = ref(false)
const projects = ref([])
const formRef = ref()

const queryParams = reactive({ pageNum: 1, pageSize: 10 })

const form = reactive({
  id: null, title: '', projectId: null, severity: 2, priority: 2, description: ''
})

const rules = {
  title: [{ required: true, message: '请输入缺陷标题', trigger: 'blur' }],
  projectId: [{ required: true, message: '请选择项目', trigger: 'change' }]
}

const drawerTitle = computed(() => form.id ? '编辑缺陷' : '新建缺陷')

const getSeverityType = (s) => ({ 1: 'danger', 2: 'warning', 3: 'info', 4: '' }[s] || '')
const getSeverityText = (s) => ({ 1: '致命', 2: '严重', 3: '一般', 4: '轻微' }[s] || '')
const getStatusType = (s) => ({ 0: 'info', 1: 'warning', 2: 'primary', 3: 'success', 4: 'success', 5: '' }[s] || '')
const getStatusText = (s) => ({ 0: '新建', 1: '待分配', 2: '待重现', 3: '待修复', 4: '待验证', 5: '已关闭', 6: '已拒绝' }[s] || '')

const loadData = async () => {
  loading.value = true
  try {
    const res = await request.get('/test/bug/list', { params: queryParams })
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
  else Object.assign(form, { id: null, title: '', projectId: null, severity: 2, priority: 2, description: '' })
  drawerVisible.value = true
}

const handleSubmit = async () => {
  await formRef.value.validate()
  const method = form.id ? 'put' : 'post'
  await request[method]('/test/bug', form)
  ElMessage.success('操作成功')
  drawerVisible.value = false
  loadData()
}

const handleAssign = async (row) => {
  await ElMessageBox.confirm(`确定分配缺陷 "${row.title}"？`, '分配确认', { type: 'info' })
  await request.post(`/test/bug/${row.id}/assign`, null, { params: { handler: 'admin' } })
  ElMessage.success('已分配')
  loadData()
}

const handleDelete = async (id) => {
  await ElMessageBox.confirm('确认删除该缺陷？', '删除确认', { type: 'warning' })
  await request.delete(`/test/bug/${id}`)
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

.pagination-wrapper { display: flex; justify-content: flex-end; padding: 16px 0 8px; }

.drawer-header { display: flex; align-items: center; gap: 10px; font-size: 16px; font-weight: 600; color: var(--el-text-color-primary); }
.drawer-icon { color: var(--el-color-primary); font-size: 20px; }
.drawer-body { padding: 0 4px; }

.drawer-footer { display: flex; justify-content: flex-end; gap: 12px; padding: 16px 20px; border-top: 1px solid var(--el-border-color-light); }
</style>
