<script setup>
import { computed, onMounted, ref } from 'vue'
import { soundtracksApi, tracksApi, mediaApi } from '../api'
import { useCatalogStore } from '../stores/catalog'

const catalog = useCatalogStore()
const groups = ref([])
const search = ref('')
const loading = ref(true)
const error = ref('')

const filtered = computed(() => {
  const query = search.value.trim().toLowerCase()
  if (!query) return groups.value
  return groups.value.filter(g =>
    g.movieTitle.toLowerCase().includes(query)
    || g.soundtrack.title.toLowerCase().includes(query)
    || g.tracks.some(t => t.title?.toLowerCase().includes(query))
  )
})

function formatDuration(seconds) {
  if (seconds == null) return ''
  const total = Math.round(Number(seconds))
  return `${Math.floor(total / 60)}:${String(total % 60).padStart(2, '0')}`
}

onMounted(async () => {
  loading.value = true
  error.value = ''
  try {
    await Promise.all([catalog.ensureMovies(), catalog.ensurePeople()])
    const list = await soundtracksApi.all()
    groups.value = await Promise.all(list.map(async (st) => ({
      soundtrack: st,
      movieTitle: catalog.movieTitle(st.movieId),
      movieSlug: catalog.movies.find(m => m.id === st.movieId)?.slug || '',
      tracks: await tracksApi.bySoundtrack(st.id).catch(() => [])
    })))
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
      <h1>Саундтреки к фильмам</h1>
      <input v-model="search" class="input" placeholder="Поиск по фильму или треку…" style="max-width: 320px" />
    </div>

    <div v-if="error" class="alert error">{{ error }}</div>
    <div v-if="loading" class="loading">Загрузка…</div>
    <div v-else-if="!filtered.length" class="empty">Саундтреков пока нет</div>

    <div v-else class="grid cols-2">
      <div v-for="g in filtered" :key="g.soundtrack.id" class="section-card">
        <div class="row" style="align-items: flex-start; gap: 14px">
          <img
            v-if="g.soundtrack.coverMediaId"
            :src="mediaApi.contentUrl(g.soundtrack.coverMediaId)"
            style="width: 84px; height: 84px; object-fit: cover; border-radius: 10px; flex-shrink: 0"
            alt="обложка"
          />
          <div style="min-width: 0">
            <h3 style="margin-bottom: 2px">{{ g.soundtrack.title }}</h3>
            <div class="muted" style="font-size: 13px">
              <router-link :to="`/movies/${g.movieSlug}`" style="color: var(--accent)">
                {{ g.movieTitle }}
              </router-link>
              <template v-if="g.soundtrack.composerId">
                · композитор: {{ catalog.personName(g.soundtrack.composerId) }}
              </template>
              <template v-if="g.soundtrack.releaseDate"> · {{ g.soundtrack.releaseDate }}</template>
            </div>
          </div>
        </div>
        <div class="mt">
          <div v-for="track in g.tracks" :key="track.id" class="track-row">
            <span class="no">{{ track.trackNumber }}</span>
            <div class="track-title-cell">
              <div class="track-title">{{ track.title }}</div>
              <div class="muted" style="font-size: 12px">
                {{ track.artistName || '' }} {{ formatDuration(track.durationSeconds) }}
              </div>
            </div>
            <audio v-if="track.audioMediaId" controls :src="mediaApi.contentUrl(track.audioMediaId)" preload="metadata" />
          </div>
          <div v-if="!g.tracks.length" class="muted" style="font-size: 13px; padding: 8px 0">
            Треклист пока не заполнен
          </div>
        </div>
      </div>
    </div>
  </main>
</template>
