<script setup>
import { computed, onMounted, ref } from 'vue'
import { factsApi } from '../api'
import { useCatalogStore } from '../stores/catalog'

const catalog = useCatalogStore()
const facts = ref([])
const search = ref('')
const loading = ref(true)
const error = ref('')

// группировка по фильмам в порядке, который прислал бек (movieId asc, sortOrder asc)
const groups = computed(() => {
  const map = new Map()
  for (const fact of facts.value) {
    if (!map.has(fact.movieId)) {
      map.set(fact.movieId, {
        movieId: fact.movieId,
        movieTitle: catalog.movieTitle(fact.movieId),
        movieSlug: catalog.movies.find(m => m.id === fact.movieId)?.slug || '',
        items: []
      })
    }
    map.get(fact.movieId).items.push(fact)
  }
  const list = [...map.values()]
  const query = search.value.trim().toLowerCase()
  if (!query) return list
  return list.filter(g =>
    g.movieTitle.toLowerCase().includes(query)
    || g.items.some(i => i.body?.toLowerCase().includes(query))
  )
})

onMounted(async () => {
  loading.value = true
  error.value = ''
  try {
    await catalog.ensureMovies()
    facts.value = await factsApi.all()
  } catch (e) {
    error.value = e.message
  } finally {
    loading.value = false
  }
})
</script>

<template>
  <main class="page">
    <div class="row between mb wrap">
      <h1>Интересные факты о съёмках</h1>
      <input v-model="search" class="input" placeholder="Поиск…" style="max-width: 320px" />
    </div>

    <div v-if="error" class="alert error">{{ error }}</div>
    <div v-if="loading" class="loading">Загрузка…</div>
    <div v-else-if="!groups.length" class="empty">Фактов пока нет</div>

    <div v-else class="grid cols-2">
      <div v-for="g in groups" :key="g.movieId" class="section-card">
        <h3>
          <router-link :to="`/movies/${g.movieSlug}`" style="color: var(--accent)">{{ g.movieTitle }}</router-link>
        </h3>
        <div v-for="(fact, i) in g.items" :key="fact.id" class="fact-item">
          <span class="num">{{ i + 1 }}</span>
          <span>{{ fact.body }}</span>
        </div>
      </div>
    </div>
  </main>
</template>
