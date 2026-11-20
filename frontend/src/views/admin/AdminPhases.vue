<script setup>
import { onMounted, reactive, ref, watch } from 'vue'
import { phasesApi, moviesApi } from '../../api'

const phases = ref([])
const movies = ref([])
const loading = ref(false)
const dialogOpen = ref(false)
const editing = ref(null)
const error = ref('')
const openPhaseId = ref(null)
const form = reactive({ name: '', sortOrder: '' })

const fields = [
  { key: 'name', label: 'Название', required: true, placeholder: 'Фаза 7' },
  { key: 'sortOrder', label: 'Порядок', type: 'number' }
]

const moviesOfOpen = () => {
  if (openPhaseId.value == null) return []
  return movies.value
    .filter(m => m.phaseId === openPhaseId.value)
    .sort((a, b) => (a.releaseDate || '').localeCompare(b.releaseDate || ''))
}

async function refresh() {
  loading.value = true
  error.value = ''
  try {
    phases.value = (await phasesApi.list()).slice().sort((a, b) => (a.sortOrder ?? 0) - (b.sortOrder ?? 0))
    movies.value = await moviesApi.list()
  } catch (e) {
    error.value = e.message
  } finally {
    loading.value = false
  }
}

watch(dialogOpen, (open) => {
  if (open) {
    form.name = editing.value?.name ?? ''
    form.sortOrder = editing.value?.sortOrder ?? ''
  }
})

async function save() {
  error.value = ''
  try {
    const payload = { name: form.name, sortOrder: form.sortOrder === '' || form.sortOrder == null ? null : Number(form.sortOrder) }
    if (editing.value) {
      await phasesApi.update(editing.value.id, payload)
    } else {
      await phasesApi.create(payload)
    }
    dialogOpen.value = false
    await refresh()
  } catch (e) {
    error.value = e.message
    dialogOpen.value = true
  }
}

async function remove(row) {
  if (!confirm('Удалить фазу?')) return
  error.value = ''
  try {
    await phasesApi.remove(row.id)
    if (openPhaseId.value === row.id) openPhaseId.value = null
    await refresh()
  } catch (e) {
    error.value = e.message
  }
}

function toggleMovies(row) {
  openPhaseId.value = openPhaseId.value === row.id ? null : row.id
}

onMounted(refresh)
</script>

<template>
  <div>
    <div class="row between mb">
      <h1>Фазы</h1>
      <button class="btn primary" @click="editing = null; dialogOpen = true">+ Добавить фазу</button>
    </div>

    <div v-if="error" class="alert error">{{ error }}</div>

    <div class="table-wrap">
      <table class="data">
        <thead>
          <tr>
            <th>Фаза</th>
            <th style="width: 110px">Порядок</th>
            <th style="width: 110px">Фильмов</th>
            <th style="width: 240px">Действия</th>
          </tr>
        </thead>
        <tbody>
          <tr v-if="loading">
            <td colspan="4" class="muted">Загрузка…</td>
          </tr>
          <tr v-else-if="!phases.length">
            <td colspan="4" class="muted">Пока пусто</td>
          </tr>
          <tr v-for="row in phases" :key="row.id">
            <td>{{ row.name }}</td>
            <td>{{ row.sortOrder ?? '—' }}</td>
            <td>{{ movies.filter(m => m.phaseId === row.id).length }}</td>
            <td>
              <button class="btn small" @click="editing = row; dialogOpen = true">Изменить</button>
              <button class="btn small" @click="toggleMovies(row)">Фильмы</button>
              <button class="btn small danger" @click="remove(row)">Удалить</button>
            </td>
          </tr>
        </tbody>
      </table>
    </div>

    <!-- список фильмов выбранной фазы -->
    <div v-if="openPhaseId != null" class="section-card mt">
      <div class="row between mb" style="margin-bottom: 8px">
        <h3 style="margin: 0">Фильмы фазы «{{ phases.find(p => p.id === openPhaseId)?.name }}»</h3>
        <button class="btn small" @click="openPhaseId = null">✕</button>
      </div>
      <div v-if="!moviesOfOpen().length" class="empty">Фильмов в этой фазе нет</div>
      <div v-else class="table-wrap">
        <table class="data">
          <thead>
            <tr><th>Название</th><th style="width: 140px">Дата выхода</th><th style="width: 110px">№ хрон.</th><th style="width: 120px">Статус</th></tr>
          </thead>
          <tbody>
            <tr v-for="m in moviesOfOpen()" :key="m.id">
              <td>
                <router-link :to="`/admin/movies/${m.id}`" style="color: var(--accent)">{{ m.title }}</router-link>
              </td>
              <td>{{ m.releaseDate || '—' }}</td>
              <td>{{ m.chronologyOrder ?? '—' }}</td>
              <td><span class="badge">{{ m.status }}</span></td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>

    <div class="dialog-backdrop" v-if="dialogOpen" @click.self="dialogOpen = false">
      <div class="dialog">
        <h3>{{ editing ? 'Изменить фазу' : 'Новая фаза' }}</h3>
        <div v-for="field in fields" :key="field.key" class="field">
          <label>{{ field.label }}</label>
          <input
            v-model="form[field.key]"
            class="input"
            :type="field.type || 'text'"
            :placeholder="field.placeholder"
            :step="field.type === 'number' ? 'any' : null"
          />
        </div>
        <div class="actions">
          <button class="btn" @click="dialogOpen = false">Отмена</button>
          <button class="btn primary" @click="save">Сохранить</button>
        </div>
      </div>
    </div>
  </div>
</template>
