<template>
  <div class="page-container">
    <div class="toolbar">
      <div class="toolbar-left">
        <h3 class="toolbar-title">用户管理</h3>
      </div>
      <div class="toolbar-right">
        <el-input v-model="queryForm.username" placeholder="搜索用户名" style="width: 200px" clearable @keyup.enter="loadData">
          <template #prefix><el-icon><Search /></el-icon></template>
        </el-input>
        <el-button type="primary" @click="openDrawer()">
          <el-icon><Plus /></el-icon>
          新增用户
        </el-button>
      </div>
    </div>

    <div class="table-card">
      <el-table :data="tableData" v-loading="loading" border stripe row-key="id">
        <el-table-column prop="id" label="ID" width="80" align="center" />
        <el-table-column prop="username" label="用户名" min-width="140" />
        <el-table-column prop="nickName" label="昵称" min-width="140" />
        <el-table-column prop="email" label="邮箱" min-width="200" show-overflow-tooltip />
        <el-table-column prop="phone" label="手机号" width="140" align="center" />
        <el-table-column label="状态" width="90" align="center">
          <template #default="{ row }">
            <el-tag :type="row.status === 1 ? 'success' : 'danger'" size="small" effect="light">
              {{ row.status === 1 ? '正常' : '禁用' }}
            </el-tag>
          </template>
        </el-table-column>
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
          <el-icon class="drawer-icon"><User /></el-icon>
          <span>{{ drawerTitle }}</span>
        </div>
      </template>
      <div class="drawer-body">
        <el-form :model="form" :rules="rules" ref="formRef" label-position="top">
          <el-form-item label="用户名" prop="username">
            <el-input v-model="form.username" placeholder="请输入用户名" :disabled="!!form.id" clearable />
          </el-form-item>
          <el-form-item v-if="!form.id" label="密码" prop="password">
            <el-input v-model="form.password" type="password" placeholder="请输入密码" show-password />
          </el-form-item>
          <el-form-item label="昵称">
            <el-input v-model="form.nickName" placeholder="请输入昵称" clearable />
          </el-form-item>
          <el-row :gutter="16">
            <el-col :span="12">
              <el-form-item label="邮箱">
                <el-input v-model="form.email" placeholder="请输入邮箱" clearable />
              </el-form-item>
            </el-col>
            <el-col :span="12">
              <el-form-item label="手机号">
                <el-input v-model="form.phone" placeholder="请输入手机号" clearable />
              </el-form-item>
            </el-col>
          </el-row>
          <el-form-item label="状态">
            <el-radio-group v-model="form.status">
              <el-radio :label="1">正常</el-radio>
              <el-radio :label="0">禁用</el-radio>
            </el-radio-group>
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
import { Plus, User, Search } from '@element-plus/icons-vue'
import request from '../../utils/request'

const loading = ref(false)
const tableData = ref([])
const total = ref(0)
const pageNum = ref(1)
const pageSize = ref(10)
const drawerVisible = ref(false)
const formRef = ref()

const queryForm = reactive({ username: '' })

const form = reactive({
  id: null, username: '', password: '', nickName: '', email: '', phone: '', status: 1
})

const rules = {
  username: [{ required: true, message: '请输入用户名', trigger: 'blur' }],
  password: [{ required: true, message: '请输入密码', trigger: 'blur' }]
}

const drawerTitle = computed(() => form.id ? '编辑用户' : '新增用户')

const loadData = async () => {
  loading.value = true
  try {
    const res = await request.get('/system/user/list', { params: { pageNum: pageNum.value, pageSize: pageSize.value, username: queryForm.username } })
    tableData.value = res.data.rows || []
    total.value = res.data.total || 0
  } catch (e) { console.error(e) }
  finally { loading.value = false }
}

const openDrawer = (row) => {
  if (formRef.value) formRef.value.clearValidate()
  if (row) {
    const { password, ...rest } = row
    Object.assign(form, { ...rest, password: '' })
  } else {
    Object.assign(form, { id: null, username: '', password: '', nickName: '', email: '', phone: '', status: 1 })
  }
  drawerVisible.value = true
}

const handleSubmit = async () => {
  if (!form.id && !form.password) { ElMessage.warning('请输入密码'); return }
  try {
    const method = form.id ? 'put' : 'post'
    await request[method]('/system/user', form)
    ElMessage.success('操作成功')
    drawerVisible.value = false
    loadData()
  } catch (e) { ElMessage.error(e.message || '操作失败') }
}

const handleDelete = async (row) => {
  try {
    await ElMessageBox.confirm(`确认删除用户 "${row.username}"？`, '删除确认', { type: 'warning' })
    await request.delete(`/system/user/${row.id}`)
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
.toolbar-right { display: flex; gap: 10px; align-items: center; }

.table-card { background: var(--el-bg-color); border-radius: 12px; padding: 4px; border: 1px solid var(--el-border-color-light); }

.pagination-wrapper { display: flex; justify-content: flex-end; padding: 16px 0 8px; }

.drawer-header { display: flex; align-items: center; gap: 10px; font-size: 16px; font-weight: 600; color: var(--el-text-color-primary); }
.drawer-icon { color: var(--el-color-primary); font-size: 20px; }
.drawer-body { padding: 0 4px; }
.drawer-footer { display: flex; justify-content: flex-end; gap: 12px; padding: 16px 20px; border-top: 1px solid var(--el-border-color-light); }
</style>
