<script setup>
import { onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { moviesApi } from '../../api'
import { useCatalogStore } from '../../stores/catalog'
import DataTable from '../../components/DataTable.vue'
import FormDialog from '../../components/FormDialog.vue'

const router = useRouter()
const catalog = useCatalogStore()

const movies = ref([])
const loading = ref(false)
const dialogOpen = ref(false)
const editing = ref(null)
const error = ref('')

const columns = [
  { key: 'id', label: 'ID', width: '60px' },
  { key: 'title', label: 'Название' },
  { key: 'slug', label: 'Slug' },
  { key: 'releaseDate', label: 'Дата выхода', width: '120px' },
  { key: 'chronologyOrder', label: '№ хрон.', width: '80px' },
  { key: 'status', label: 'Статус', width: '140px' }
]

const fields = [
  { key: 'slug', label: 'Slug (URL)', required: true, placeholder: 'iron-man' },
  { key: 'title', label: 'Название', required: true },
  { key: 'originalTitle', label: 'Оригинальное название' },
  { key: 'tagline', label: 'Слоган' },
  { key: 'synopsis', label: 'Синопсис', type: 'textarea' },
  { key: 'releaseDate', label: 'Дата выхода', type: 'date' },
  { key: 'runtimeMinutes', label: 'Длительность (мин)', type: 'number' },
  {
    key: 'status',
    label: 'Статус',
    type: 'select',
    options: [
      { value: 'ANNOUNCED', label: 'Анонсирован' },
      { value: 'IN_PRODUCTION', label: 'В производстве' },
      { value: 'POST_PRODUCTION', label: 'Пост-продакшн' },
      { value: 'RELEASED', label: 'В прокате' }
    ]
  },
  { key: 'phaseId', label: 'Фаза (id)', type: 'number', placeholder: 'см. раздел Фазы' },
  { key: 'trailerUrl', label: 'Ссылка на трейлер' },
  { key: 'chronologyOrder', label: '№ в хронологии', type: 'number' },
  { key: 'posterFile', label: 'Постер — файл (пусто = оставить прежний)', type: 'file', accept: 'image/*' }
]

async function refresh() {
  loading.value = true
  error.value = ''
  try {
    movies.value = await moviesApi.list()
  } catch (e) {
    error.value = e.message
  } finally {
    loading.value = false
  }
}

function openCreate() {
  editing.value = null
  dialogOpen.value = true
}

function openEdit(movie) {
  editing.value = movie
  dialogOpen.value = true
}

async function save(form) {
  error.value = ''
  try {
    const { posterFile, ...rest } = form
    const payload = {
      ...rest,
      runtimeMinutes: rest.runtimeMinutes === '' ? null : Number(rest.runtimeMinutes),
      chronologyOrder: rest.chronologyOrder === '' ? null : Number(rest.chronologyOrder),
      phaseId: rest.phaseId === '' ? null : Number(rest.phaseId),
      releaseDate: rest.releaseDate || null,
      status: rest.status || 'ANNOUNCED'
    }
    if (editing.value) {
      await moviesApi.update(editing.value.id, payload, posterFile)
    } else {
      await moviesApi.create(payload, posterFile)
    }
    dialogOpen.value = false
    catalog.invalidate()
    await refresh()
  } catch (e) {
    error.value = e.message
    // не закрываем диалог — даём исправить
    dialogOpen.value = true
  }
}

async function remove(movie) {
  if (!confirm(`Удалить фильм «${movie.title}»? Вместе с ним удалятся его картинки, факты, саундтреки и каст.`)) return
  error.value = ''
  try {
    await moviesApi.remove(movie.id)
    catalog.invalidate()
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
      <h1>Фильмы</h1>
      <button class="btn primary" @click="openCreate">+ Добавить фильм</button>
    </div>

    <div v-if="error" class="alert error">{{ error }}</div>

    <DataTable :columns="columns" :rows="movies" :loading="loading" clickable @select="openEdit">
      <template #cell-title="{ row }">
        <router-link :to="`/admin/movies/${row.id}`" style="color: var(--accent)" @click.stop>
          {{ row.title }}
        </router-link>
      </template>
      <template #cell-status="{ row }">
        <span class="badge">{{ row.status }}</span>
      </template>
      <template #actions="{ row }">
        <router-link :to="`/admin/movies/${row.id}`" class="btn small">Подробнее</router-link>
        <button class="btn small danger" @click="remove(row)">Удалить</button>
      </template>
    </DataTable>

    <FormDialog
      v-model="dialogOpen"
      :title="editing ? `Изменить «${editing.title}»` : 'Новый фильм'"
      :fields="fields"
      :initial="editing || {}"
      @save="save"
    />
  </div>
</template>
