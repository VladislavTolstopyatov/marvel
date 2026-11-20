<script setup>
import { onMounted, ref } from 'vue'
import { usersApi } from '../../api'
import { useAuthStore } from '../../stores/auth'
import DataTable from '../../components/DataTable.vue'
import FormDialog from '../../components/FormDialog.vue'

const auth = useAuthStore()

const users = ref([])
const loading = ref(false)
const dialogOpen = ref(false)
const editing = ref(null)
const error = ref('')

const columns = [
  { key: 'id', label: 'ID', width: '60px' },
  { key: 'login', label: 'Логин' },
  { key: 'role', label: 'Роль', width: '120px' }
]

const fields = [
  { key: 'login', label: 'Логин', required: true },
  {
    key: 'role',
    label: 'Роль',
    type: 'select',
    options: [
      { value: 'USER', label: 'USER — обычный пользователь' },
      { value: 'ADMIN', label: 'ADMIN — полный доступ' }
    ]
  },
  { key: 'password', label: 'Пароль (для нового обязателен, при изменении пусто = прежний)', type: 'password' }
]

async function refresh() {
  loading.value = true
  error.value = ''
  try {
    users.value = await usersApi.list()
  } catch (e) {
    error.value = e.message
  } finally {
    loading.value = false
  }
}

async function save(form) {
  error.value = ''
  try {
    const payload = { login: form.login, role: form.role || 'USER', password: form.password }
    if (editing.value) {
      await usersApi.update(editing.value.id, payload)
    } else if (!form.password) {
      error.value = 'Для нового пользователя пароль обязателен'
      dialogOpen.value = true
      return
    } else {
      await usersApi.create(payload)
    }
    dialogOpen.value = false
    await refresh()
  } catch (e) {
    error.value = e.message
    dialogOpen.value = true
  }
}

async function remove(user) {
  if (user.id === auth.user?.id) {
    error.value = 'Нельзя удалить собственную учётную запись'
    return
  }
  if (!confirm(`Удалить пользователя «${user.login}»?`)) return
  error.value = ''
  try {
    await usersApi.remove(user.id)
    await refresh()
  } catch (e) {
    error.value = e.message
  }
}

onMounted(refresh)
</script>

<template>
  <div>
    <div class="row between mb">
      <h1>Пользователи</h1>
      <button class="btn primary" @click="editing = null; dialogOpen = true">+ Добавить пользователя</button>
    </div>

    <div v-if="error" class="alert error">{{ error }}</div>

    <DataTable :columns="columns" :rows="users" :loading="loading" clickable @select="(u) => { editing = u; dialogOpen = true }">
      <template #cell-role="{ row }">
        <span class="badge" :class="row.role === 'ADMIN' ? 'red' : ''">{{ row.role }}</span>
      </template>
      <template #actions="{ row }">
        <button class="btn small" @click="editing = row; dialogOpen = true">Изменить</button>
        <button class="btn small danger" @click="remove(row)">Удалить</button>
      </template>
    </DataTable>

    <FormDialog
      v-model="dialogOpen"
      :title="editing ? `Изменить «${editing.login}»` : 'Новый пользователь'"
      :fields="fields"
      :initial="editing ? { login: editing.login, role: editing.role, password: '' } : { role: 'USER' }"
      @save="save"
    />
  </div>
</template>
