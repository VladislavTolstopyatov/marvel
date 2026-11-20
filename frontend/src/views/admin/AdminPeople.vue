<script setup>
import { onMounted, ref } from 'vue'
import { peopleApi } from '../../api'
import DataTable from '../../components/DataTable.vue'
import FormDialog from '../../components/FormDialog.vue'

const people = ref([])
const loading = ref(false)
const dialogOpen = ref(false)
const editing = ref(null)
const error = ref('')

const columns = [
  { key: 'fullName', label: 'Полное имя' },
  { key: 'slug', label: 'Slug' },
  { key: 'birthDate', label: 'Дата рождения', width: '140px' },
  { key: 'deathDate', label: 'Ушёл из жизни', width: '140px' },
  { key: 'birthPlace', label: 'Место рождения' }
]

const fields = [
  { key: 'slug', label: 'Slug (URL)', required: true, placeholder: 'robert-downey-jr' },
  { key: 'fullName', label: 'Полное имя', required: true },
  { key: 'biography', label: 'Биография', type: 'textarea' },
  { key: 'birthDate', label: 'Дата рождения', type: 'date' },
  { key: 'deathDate', label: 'Дата смерти', type: 'date' },
  { key: 'birthPlace', label: 'Место рождения' },
  { key: 'photoFile', label: 'Портрет — файл (пусто = оставить прежний)', type: 'file', accept: 'image/*' }
]

async function refresh() {
  loading.value = true
  error.value = ''
  try {
    people.value = await peopleApi.list()
  } catch (e) {
    error.value = e.message
  } finally {
    loading.value = false
  }
}

async function save(form) {
  error.value = ''
  try {
    const { photoFile, ...payload } = form
    payload.birthDate = payload.birthDate || null
    payload.deathDate = payload.deathDate || null
    if (editing.value) {
      await peopleApi.update(editing.value.id, payload, photoFile)
    } else {
      await peopleApi.create(payload, photoFile)
    }
    dialogOpen.value = false
    await refresh()
  } catch (e) {
    error.value = e.message
    dialogOpen.value = true
  }
}

async function remove(person) {
  if (!confirm(`Удалить «${person.fullName}»?`)) return
  error.value = ''
  try {
    await peopleApi.remove(person.id)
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
      <h1>Люди</h1>
      <button class="btn primary" @click="editing = null; dialogOpen = true">+ Добавить человека</button>
    </div>

    <div v-if="error" class="alert error">{{ error }}</div>

    <DataTable :columns="columns" :rows="people" :loading="loading" clickable @select="(p) => { editing = p; dialogOpen = true }">
      <template #actions="{ row }">
        <button class="btn small" @click="editing = row; dialogOpen = true">Изменить</button>
        <button class="btn small danger" @click="remove(row)">Удалить</button>
      </template>
    </DataTable>

    <FormDialog
      v-model="dialogOpen"
      :title="editing ? `Изменить «${editing.fullName}»` : 'Новый человек'"
      :fields="fields"
      :initial="editing || {}"
      @save="save"
    />
  </div>
</template>
