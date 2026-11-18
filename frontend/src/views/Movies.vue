<script setup>
import { computed, onMounted, ref } from 'vue'
import { moviesApi, movieImagesApi, mediaApi } from '../api'
import { useCatalogStore } from '../stores/catalog'

const catalog = useCatalogStore()
const mode = ref('release') // release | chronology
const movies = ref([])
const posters = ref({}) // movieId -> mediaObjectId
const loading = ref(true)
const error = ref('')

const sorted = computed(() => {
  if (mode.value === 'chronology') {
    return [...movies.value].sort((a, b) => (a.chronologyOrder ?? 999) - (b.chronologyOrder ?? 999))
  }
  return [...movies.value].sort((a, b) => (a.releaseDate || '').localeCompare(b.releaseDate || ''))
})

async function load() {
  loading.value = true
  error.value = ''
  try {
    await catalog.ensureMovies()
    await catalog.ensurePhases()
    movies.value = await moviesApi.list()
    // постеры подгружаем параллельно — отсутствие картинки не ошибка
    const results = await Promise.allSettled(movies.value.map(m => movieImagesApi.primary(m.id)))
    const map = {}
    movies.value.forEach((m, i) => {
      if (results[i].status === 'fulfilled' && results[i].value) {
        map[m.id] = results[i].value.mediaObjectId
      }
    })
    posters.value = map
  } catch (e) {
    error.value = e.message
  } finally {
    loading.value = false
  }
}

function year(date) {
  return date ? date.slice(0, 4) : '—'
}

function phaseName(movie) {
  return movie.phaseId ? catalog.phaseName(movie.phaseId) : null
}

const STATUS_LABELS = {
  RELEASED: 'в прокате',
  ANNOUNCED: 'анонсирован',
  IN_PRODUCTION: 'в производстве',
  POST_PRODUCTION: 'пост-продакшн'
}

onMounted(load)
</script>

<template>
  <main class="page">
    <div class="row between mb">
      <h1>Фильмы</h1>
      <div class="row" style="gap: 8px">
        <button class="btn" :class="{ primary: mode === 'release' }" @click="mode = 'release'">По дате выхода</button>
        <button class="btn" :class="{ primary: mode === 'chronology' }" @click="mode = 'chronology'">По хронологии</button>
      </div>
    </div>

    <div v-if="error" class="alert error">{{ error }}</div>
    <div v-if="loading" class="loading">Загрузка…</div>
    <div v-else-if="!sorted.length" class="empty">Фильмов пока нет</div>

    <div v-else class="grid cols-4">
      <router-link v-for="m in sorted" :key="m.id" :to="`/movies/${m.slug}`" class="card clickable">
        <div class="thumb">
          <img v-if="posters[m.id]" :src="mediaApi.contentUrl(posters[m.id])" :alt="m.title" loading="lazy" />
          <span v-else class="muted">нет постера</span>
        </div>
        <div class="body">
          <div class="title">{{ m.title }}</div>
          <div class="sub">
            {{ year(m.releaseDate) }}
            <template v-if="mode === 'chronology' && m.chronologyOrder"> · №{{ m.chronologyOrder }} в хронологии</template>
          </div>
          <div v-if="phaseName(m) || m.status" class="mt row wrap" style="gap: 6px">
            <span v-if="phaseName(m)" class="badge red">{{ phaseName(m) }}</span>
            <span v-if="m.status" class="badge">{{ STATUS_LABELS[m.status] || m.status }}</span>
          </div>
        </div>
      </router-link>
    </div>
  </main>
</template>
