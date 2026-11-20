<script setup>
/**
 * Универсальная страница админки для простых справочников: фазы, жанры, роли съёмочной группы.
 * Конфигурация приходит через проп entity из роутера.
 */
import { computed, onMounted, ref } from 'vue'
import { phasesApi, genresApi, crewRolesApi } from '../../api'
import DataTable from '../../components/DataTable.vue'
import FormDialog from '../../components/FormDialog.vue'

const props = defineProps({
  entity: { type: String, required: true } // 'phases' | 'genres' | 'crewRoles'
})

const CONFIG = {
  phases: {
    title: 'Фазы MCU',
    api: phasesApi,
    columns: [
      { key: 'id', label: 'ID', width: '60px' },
      { key: 'name', label: 'Название' },
      { key: 'sortOrder', label: 'Порядок', width: '100px' }
    ],
    fields: [
      { key: 'name', label: 'Название', required: true, placeholder: 'Фаза 1' },
      { key: 'sortOrder', label: 'Порядок', type: 'number' }
    ]
  },
  genres: {
    title: 'Жанры',
    api: genresApi,
    columns: [
      { key: 'id', label: 'ID', width: '60px' },
      { key: 'name', label: 'Название' },
      { key: 'slug', label: 'Slug' }
    ],
    fields: [
      { key: 'slug', label: 'Slug', required: true },
      { key: 'name', label: 'Название', required: true }
    ]
  },
  crewRoles: {
    title: 'Роли съёмочной группы',
    api: crewRolesApi,
    columns: [
      { key: 'id', label: 'ID', width: '60px' },
      { key: 'code', label: 'Код' },
      { key: 'title', label: 'Название' }
    ],
    fields: [
      { key: 'code', label: 'Код (director, composer…)', required: true },
      { key: 'title', label: 'Название', required: true }
    ]
  }
}

const config = computed(() => CONFIG[props.entity])

const rows = ref([])
const loading = ref(false)
const dialogOpen = ref(false)
const editing = ref(null)
const error = ref('')

async function refresh() {
  loading.value = true
  error.value = ''
  try {
    rows.value = await config.value.api.list()
  } catch (e) {
    error.value = e.message
  } finally {
    loading.value = false
  }
}

async function save(form) {
  error.value = ''
  try {
    const payload = { ...form, sortOrder: form.sortOrder === '' || form.sortOrder == null ? null : Number(form.sortOrder) }
    if (editing.value) {
      await config.value.api.update(editing.value.id, payload)
    } else {
      await config.value.api.create(payload)
    }
    dialogOpen.value = false
    await refresh()
  } catch (e) {
    error.value = e.message
    dialogOpen.value = true
  }
}

async function remove(row) {
  if (!confirm('Удалить запись?')) return
  error.value = ''
  try {
    await config.value.api.remove(row.id)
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
      <h1>{{ config.title }}</h1>
      <button class="btn primary" @click="editing = null; dialogOpen = true">+ Добавить</button>
    </div>

    <div v-if="error" class="alert error">{{ error }}</div>

    <DataTable :columns="config.columns" :rows="rows" :loading="loading" clickable @select="(r) => { editing = r; dialogOpen = true }">
      <template #actions="{ row }">
        <button class="btn small" @click="editing = row; dialogOpen = true">Изменить</button>
        <button class="btn small danger" @click="remove(row)">Удалить</button>
      </template>
    </DataTable>

    <FormDialog
      v-model="dialogOpen"
      :title="editing ? 'Изменить запись' : 'Новая запись'"
      :fields="config.fields"
      :initial="editing || {}"
      @save="save"
    />
  </div>
</template>
