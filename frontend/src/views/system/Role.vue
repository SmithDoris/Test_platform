<template>
  <div class="page-container">
    <div class="toolbar">
      <div class="toolbar-left">
        <h3 class="toolbar-title">角色管理</h3>
      </div>
      <div class="toolbar-right">
        <el-button type="primary" @click="openDrawer()">
          <el-icon><Plus /></el-icon>
          新增角色
        </el-button>
      </div>
    </div>

    <div class="table-card">
      <el-table :data="tableData" v-loading="loading" border stripe row-key="id">
        <el-table-column prop="id" label="ID" width="80" align="center" />
        <el-table-column prop="name" label="角色名称" min-width="180" />
        <el-table-column prop="code" label="角色编码" min-width="180">
          <template #default="{ row }">
            <el-tag type="info" effect="plain" class="code-tag">{{ row.code }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="description" label="描述" min-width="240" show-overflow-tooltip />
        <el-table-column prop="createTime" label="创建时间" width="180" align="center" />
        <el-table-column label="操作" width="140" align="center" fixed="right">
          <template #default="{ row }">
            <el-button type="primary" link @click="openDrawer(row)">编辑</el-button>
            <el-button type="danger" link @click="handleDelete(row)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>
      <div class="pagination-wrapper">
        <el-pagination
          v-model:current-page="pageNum"
          v-model:page-size="pageSize"
          :total="total"
          :page-sizes="[10, 20, 50]"
          @current-change="loadData"
          layout="total, sizes, prev, pager, next"
        />
      </div>
    </div>

    <el-drawer v-model="drawerVisible" :title="drawerTitle" :size="480" direction="rtl" class="custom-drawer">
      <template #header>
        <div class="drawer-header">
          <el-icon class="drawer-icon"><Avatar /></el-icon>
          <span>{{ drawerTitle }}</span>
        </div>
      </template>
      <div class="drawer-body">
        <el-form :model="form" :rules="rules" ref="formRef" label-position="top">
          <el-form-item label="角色名称" prop="name">
            <el-input v-model="form.name" placeholder="请输入角色名称，如：测试经理" clearable />
          </el-form-item>
          <el-form-item label="角色编码" prop="code">
            <el-input v-model="form.code" placeholder="请输入角色编码，如：TEST_MANAGER" :disabled="!!form.id" clearable />
          </el-form-item>
          <el-form-item label="描述">
            <el-input v-model="form.description" type="textarea" :rows="4" placeholder="请输入角色描述" />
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
import { Plus, Avatar } from '@element-plus/icons-vue'
import request from '../../utils/request'

const loading = ref(false)
const tableData = ref([])
const total = ref(0)
const pageNum = ref(1)
const pageSize = ref(10)
const drawerVisible = ref(false)
const formRef = ref()

const form = reactive({ id: null, name: '', code: '', description: '' })

const rules = {
  name: [{ required: true, message: '请输入角色名称', trigger: 'blur' }],
  code: [{ required: true, message: '请输入角色编码', trigger: 'blur' }]
}

const drawerTitle = computed(() => form.id ? '编辑角色' : '新增角色')

const loadData = async () => {
  loading.value = true
  try {
    const res = await request.get('/system/role/list', { params: { pageNum: pageNum.value, pageSize: pageSize.value } })
    tableData.value = res.data.rows || []
    total.value = res.data.total || 0
  } catch (e) { console.error(e) }
  finally { loading.value = false }
}

const openDrawer = (row) => {
  if (formRef.value) formRef.value.clearValidate()
  if (row) Object.assign(form, { ...row })
  else Object.assign(form, { id: null, name: '', code: '', description: '' })
  drawerVisible.value = true
}

const handleSubmit = async () => {
  await formRef.value.validate()
  const method = form.id ? 'put' : 'post'
  await request[method]('/system/role', form)
  ElMessage.success('操作成功')
  drawerVisible.value = false
  loadData()
}

const handleDelete = async (row) => {
  try {
    await ElMessageBox.confirm(`确认删除角色 "${row.name}"？`, '删除确认', { type: 'warning' })
    await request.delete(`/system/role/${row.id}`)
    ElMessage.success('删除成功')
    loadData()
  } catch (e) { if (e !== 'cancel') ElMessage.error(e.message || '删除失败') }
}

onMounted(() => loadData())
</script>

<style scoped>
.page-container { padding: 24px; min-height: 100%; }

.toolbar { display: flex; align-items: center; justify-content: space-between; margin-bottom: 20px; padding: 0 4px; }
.toolbar-title { margin: 0; font-size: 18px; font-weight: 600; color: var(--el-text-color-primary); }

.table-card { background: var(--el-bg-color); border-radius: 12px; padding: 4px; border: 1px solid var(--el-border-color-light); }

.code-tag { font-family: 'SF Mono', 'Monaco', monospace; font-size: 12px; }

.pagination-wrapper { display: flex; justify-content: flex-end; padding: 16px 0 8px; }

.drawer-header { display: flex; align-items: center; gap: 10px; font-size: 16px; font-weight: 600; color: var(--el-text-color-primary); }
.drawer-icon { color: var(--el-color-primary); font-size: 20px; }
.drawer-body { padding: 0 4px; }
.drawer-footer { display: flex; justify-content: flex-end; gap: 12px; padding: 16px 20px; border-top: 1px solid var(--el-border-color-light); }
</style>
