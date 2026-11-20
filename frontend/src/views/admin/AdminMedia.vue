<script setup>
import { onMounted, ref } from 'vue'
import { mediaApi } from '../../api'

// Медиа-файлы попадают сюда через формы фильмов/персонажей/людей/саундтреков/треков.
const files = ref([])
const loading = ref(false)
const error = ref('')

function formatSize(bytes) {
  if (bytes == null) return '—'
  if (bytes < 1024) return `${bytes} Б`
  if (bytes < 1024 * 1024) return `${(bytes / 1024).toFixed(1)} КБ`
  return `${(bytes / (1024 * 1024)).toFixed(1)} МБ`
}

function isImage(mime) {
  return mime?.startsWith('image/')
}

async function refresh() {
  loading.value = true
  error.value = ''
  try {
    files.value = await mediaApi.list()
  } catch (e) {
    error.value = e.message
  } finally {
    loading.value = false
  }
}

async function remove(file) {
  if (!confirm('Удалить файл из хранилища и метаданные? Ссылки на него в сущностях сломаются.')) return
  error.value = ''
  try {
    await mediaApi.remove(file.id)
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
      <h1>Медиа-файлы (MinIO)</h1>
      <span class="muted">Всего: {{ files.length }}</span>
    </div>

    <div v-if="error" class="alert error">{{ error }}</div>

    <div v-if="loading" class="loading">Загрузка…</div>
    <div v-else-if="!files.length" class="empty">Файлов пока нет — загрузите постер или саундтрек в карточке фильма/персонажа</div>

    <div v-else class="img-grid">
      <div v-for="file in files" :key="file.id" class="img-item">
        <img v-if="isImage(file.mimeType)" :src="mediaApi.contentUrl(file.id)" loading="lazy" alt="" />
        <audio v-else-if="file.mimeType?.startsWith('audio/')" controls :src="mediaApi.contentUrl(file.id)" style="width: 100%; padding: 10px" preload="none" />
        <div v-else class="muted" style="padding: 16px; text-align: center">{{ file.mimeType }}</div>
        <div class="bar" style="flex-direction: column; align-items: flex-start; gap: 2px">
          <span class="muted" style="font-size: 11px; word-break: break-all">ID {{ file.id }} · {{ file.objectKey }}</span>
          <span class="row" style="width: 100%; justify-content: space-between">
            <span class="muted" style="font-size: 11px">{{ file.mimeType }} · {{ formatSize(file.sizeBytes) }}</span>
            <button class="btn small danger" @click="remove(file)">✕</button>
          </span>
        </div>
      </div>
    </div>
  </div>
</template>
