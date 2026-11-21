<script setup>
import { ref, watch } from 'vue'
import { useRoute } from 'vue-router'
import {
  moviesApi, movieImagesApi, factsApi, castApi, crewApi, soundtracksApi, tracksApi, mediaApi
} from '../api'
import { useCatalogStore } from '../stores/catalog'

const route = useRoute()
const catalog = useCatalogStore()

const movie = ref(null)
const poster = ref(null)
const backdrop = ref(null)
const gallery = ref([])
const facts = ref([])
const cast = ref([])
const crew = ref([])
const soundtracks = ref([]) // [{soundtrack, tracks}]
const loading = ref(true)
const error = ref('')

const STATUS_LABELS = {
  RELEASED: 'в прокате',
  ANNOUNCED: 'анонсирован',
  IN_PRODUCTION: 'в производстве',
  POST_PRODUCTION: 'пост-продакшн'
}

function formatDuration(seconds) {
  if (seconds == null) return ''
  const total = Math.round(Number(seconds))
  return `${Math.floor(total / 60)}:${String(total % 60).padStart(2, '0')}`
}

// переиспользуемый компонент: при смене slug перезагружаем данные
const load = async () => {
  loading.value = true
  error.value = ''
  window.scrollTo(0, 0)
  try {
    await Promise.all([
      catalog.ensurePeople(),
      catalog.ensureCharacters(),
      catalog.ensureCrewRoles(),
      catalog.ensurePhases()
    ])
    const slug = route.params.slug
    movie.value = await moviesApi.bySlug(slug)
    const id = movie.value.id

    const [images, primary, factsList, castList, crewList, stList] = await Promise.all([
      movieImagesApi.list(id).catch(() => []),
      movieImagesApi.primary(id),
      factsApi.byMovie(id).catch(() => []),
      castApi.byMovie(id).catch(() => []),
      crewApi.byMovie(id).catch(() => []),
      soundtracksApi.byMovie(id).catch(() => [])
    ])

    backdrop.value = images.find(i => i.role === 'BACKDROP')?.mediaObjectId || null
    poster.value = primary?.mediaObjectId
      || images.find(i => i.role === 'POSTER')?.mediaObjectId
      || images[0]?.mediaObjectId
      || null
    gallery.value = images.filter(i => i.mediaObjectId !== backdrop.value && i.mediaObjectId !== poster.value)

    facts.value = factsList
    cast.value = castList.sort((a, b) => (a.billingOrder ?? 0) - (b.billingOrder ?? 0))
    crew.value = crewList.sort((a, b) => (a.creditOrder ?? 0) - (b.creditOrder ?? 0))

    soundtracks.value = await Promise.all(stList.map(async (st) => ({
      soundtrack: st,
      tracks: await tracksApi.bySoundtrack(st.id).catch(() => [])
    })))
  } catch (e) {
    error.value = e.message
  } finally {
    loading.value = false
  }
}

watch(() => route.params.slug, load, { immediate: true })
</script>

<template>
  <main class="page">
    <div v-if="error" class="alert error">{{ error }}</div>
    <div v-if="loading" class="loading">Загрузка…</div>

    <template v-else-if="movie">
      <div class="hero">
        <div>
          <img v-if="poster" class="poster" :src="mediaApi.contentUrl(poster)" :alt="movie.title" />
          <div v-else class="thumb" style="aspect-ratio: 2/3; border-radius: 10px">
            <span class="muted">нет постера</span>
          </div>
        </div>
        <div>
          <h1>{{ movie.title }}</h1>
          <div v-if="movie.originalTitle" class="muted">{{ movie.originalTitle }}</div>
          <div v-if="movie.tagline" style="color: var(--accent); font-style: italic; margin-top: 6px">
            «{{ movie.tagline }}»
          </div>
          <div class="meta">
            <span v-if="movie.releaseDate" class="badge">{{ movie.releaseDate }}</span>
            <span v-if="movie.runtimeMinutes" class="badge">{{ movie.runtimeMinutes }} мин</span>
            <span v-if="movie.status" class="badge green">{{ STATUS_LABELS[movie.status] || movie.status }}</span>
            <span v-if="movie.phaseId && catalog.phaseName(movie.phaseId)" class="badge red">{{ catalog.phaseName(movie.phaseId) }}</span>
            <span v-if="movie.chronologyOrder" class="badge blue">№{{ movie.chronologyOrder }} в хронологии</span>
          </div>
          <p v-if="movie.synopsis" style="max-width: 640px">{{ movie.synopsis }}</p>
          <div class="row mt" v-if="movie.trailerUrl">
            <a :href="movie.trailerUrl" target="_blank" class="btn primary">▶ Трейлер</a>
          </div>
        </div>
      </div>

      <div v-if="facts.length" class="section-card mb">
        <h2>Интересные факты о съёмках</h2>
        <div v-for="(fact, i) in facts" :key="fact.id" class="fact-item">
          <span class="num">{{ i + 1 }}</span>
          <span>{{ fact.body }}</span>
        </div>
      </div>

      <div v-if="soundtracks.length" class="section-card mb">
        <h2>Саундтреки</h2>
        <div v-for="group in soundtracks" :key="group.soundtrack.id" class="mb" style="padding-bottom: 8px">
          <div class="row between wrap">
            <div>
              <h3 style="margin-bottom: 2px">{{ group.soundtrack.title }}</h3>
              <div class="muted" style="font-size: 13px">
                <template v-if="group.soundtrack.composerId">
                  композитор: {{ catalog.personName(group.soundtrack.composerId) }} ·
                </template>
                {{ group.soundtrack.releaseDate || '' }}
              </div>
            </div>
            <img
              v-if="group.soundtrack.coverMediaId"
              :src="mediaApi.contentUrl(group.soundtrack.coverMediaId)"
              style="width: 64px; height: 64px; object-fit: cover; border-radius: 8px"
              alt="обложка"
            />
          </div>
          <div class="mt">
            <div v-for="track in group.tracks" :key="track.id" class="track-row">
            <span class="no">{{ track.trackNumber }}</span>
            <div class="track-title-cell">
              <div class="track-title">{{ track.title }}</div>
              <div class="muted" style="font-size: 12px">
                {{ track.artistName || '' }} {{ formatDuration(track.durationSeconds) }}
              </div>
            </div>
              <audio v-if="track.audioMediaId" controls :src="mediaApi.contentUrl(track.audioMediaId)" preload="metadata" />
            </div>
          </div>
        </div>
      </div>

      <div class="grid cols-2 mb">
        <div v-if="cast.length" class="section-card">
          <h2>В главных ролях</h2>
          <div v-for="c in cast" :key="c.id" class="row between" style="padding: 6px 0; border-bottom: 1px dashed var(--border)">
            <router-link
              v-if="catalog.personSlug(c.personId)"
              :to="`/people/${catalog.personSlug(c.personId)}`"
            >{{ catalog.personName(c.personId) }}</router-link>
            <span v-else>{{ catalog.personName(c.personId) }}</span>
            <router-link
              v-if="c.characterId && catalog.characterSlug(c.characterId)"
              :to="`/characters/${catalog.characterSlug(c.characterId)}`"
              class="muted"
            >{{ catalog.characterName(c.characterId) }}</router-link>
            <span v-else class="muted">{{ c.characterId ? catalog.characterName(c.characterId) : '—' }}</span>
          </div>
        </div>
        <div v-if="crew.length" class="section-card">
          <h2>Съёмочная группа</h2>
          <div v-for="c in crew" :key="c.id" class="row between" style="padding: 6px 0; border-bottom: 1px dashed var(--border)">
            <router-link
              v-if="catalog.personSlug(c.personId)"
              :to="`/people/${catalog.personSlug(c.personId)}`"
            >{{ catalog.personName(c.personId) }}</router-link>
            <span v-else>{{ catalog.personName(c.personId) }}</span>
            <span class="muted">{{ catalog.crewRoleTitle(c.crewRoleId) }}</span>
          </div>
        </div>
      </div>

      <div v-if="gallery.length" class="section-card">
        <h2>Кадры из фильма</h2>
        <div class="gallery mt">
          <img v-for="img in gallery" :key="img.id" :src="mediaApi.contentUrl(img.mediaObjectId)" loading="lazy" :alt="img.altText || 'кадр'" />
        </div>
      </div>
    </template>
  </main>
</template>
