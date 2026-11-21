<script setup>
import { ref, watch } from 'vue'
import { useRoute } from 'vue-router'
import {
  charactersApi, characterImagesApi, aliasesApi, characterRelationsApi, castApi, mediaApi
} from '../api'
import { useCatalogStore } from '../stores/catalog'
import RelationsDiagram from '../components/RelationsDiagram.vue'

const route = useRoute()
const catalog = useCatalogStore()

const character = ref(null)
const portrait = ref(null)
const gallery = ref([])
const aliases = ref([])
const edges = ref([])
const appearances = ref([])
const loading = ref(true)
const error = ref('')

// переиспользуемый компонент: при смене slug перезагружаем данные
const load = async () => {
  loading.value = true
  error.value = ''
  window.scrollTo(0, 0)
  try {
    await Promise.all([catalog.ensureMovies(), catalog.ensureCharacters()])
    const slug = route.params.slug
    character.value = await charactersApi.bySlug(slug)
    const id = character.value.id

    const [images, aliasList, diagram, castList] = await Promise.all([
      characterImagesApi.list(id).catch(() => []),
      aliasesApi.list(id).catch(() => []),
      characterRelationsApi.diagram(id).catch(() => []),
      castApi.byCharacter(id).catch(() => [])
    ])

    portrait.value = images.find(i => i.primary)?.mediaObjectId
      || images.find(i => i.role === 'PORTRAIT')?.mediaObjectId
      || images[0]?.mediaObjectId
      || null
    gallery.value = images.filter(i => i.mediaObjectId !== portrait.value)
    aliases.value = aliasList
    edges.value = diagram
    appearances.value = castList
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

    <template v-else-if="character">
      <div class="hero">
        <div>
          <img v-if="portrait" class="poster" :src="mediaApi.contentUrl(portrait)" :alt="character.name" />
          <div v-else class="thumb" style="aspect-ratio: 2/3; border-radius: 10px">
            <span class="muted">нет фото</span>
          </div>
        </div>
        <div>
          <h1>{{ character.name }}</h1>
          <div v-if="character.realName" class="muted">Настоящее имя: {{ character.realName }}</div>
          <div v-if="character.species" class="meta">
            <span class="badge">{{ character.species }}</span>
          </div>
          <p v-if="character.biography" style="max-width: 640px">{{ character.biography }}</p>
          <div v-if="character.firstAppearance" class="muted" style="font-size: 14px">
            Первое появление: {{ character.firstAppearance }}
          </div>
          <div v-if="aliases.length" class="mt">
            <h3>Также известен как</h3>
            <div class="row wrap" style="gap: 6px">
              <span v-for="a in aliases" :key="a.id" class="badge">{{ a.alias }}</span>
            </div>
          </div>
        </div>
      </div>

      <div v-if="edges.length" class="section-card mb">
        <h2>Схема связей</h2>
        <RelationsDiagram
          :center-id="character.id"
          :center-name="character.name"
          :edges="edges"
          :name-of="(id) => catalog.characterName(id)"
          :slug-of="(id) => catalog.characterSlug(id)"
        />
      </div>

      <div v-if="appearances.length" class="section-card mb">
        <h2>Появления в фильмах</h2>
        <div class="row wrap" style="gap: 8px; margin-top: 10px">
          <router-link
            v-for="a in appearances"
            :key="a.id"
            :to="`/movies/${catalog.movies.find(m => m.id === a.movieId)?.slug || ''}`"
            class="btn small"
          >
            {{ catalog.movieTitle(a.movieId) }}
          </router-link>
        </div>
      </div>

      <div v-if="gallery.length" class="section-card">
        <h2>Галерея</h2>
        <div class="gallery mt">
          <img v-for="img in gallery" :key="img.id" :src="mediaApi.contentUrl(img.mediaObjectId)" loading="lazy" :alt="img.altText || 'фото'" />
        </div>
      </div>
    </template>
  </main>
</template>
