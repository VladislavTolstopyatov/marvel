<script setup>
import { ref, watch } from 'vue'
import { useRoute } from 'vue-router'
import { peopleApi, personImagesApi, castApi, crewApi, mediaApi } from '../api'
import { useCatalogStore } from '../stores/catalog'

const route = useRoute()
const catalog = useCatalogStore()

const person = ref(null)
const portrait = ref(null)
const roles = ref([])   // каст: фильм -> персонаж
const jobs = ref([])    // крю: фильм -> должность
const loading = ref(true)
const error = ref('')

// переиспользуемый компонент: при смене slug перезагружаем данные
const load = async () => {
  loading.value = true
  error.value = ''
  window.scrollTo(0, 0)
  try {
    await Promise.all([catalog.ensureMovies(), catalog.ensurePeople(), catalog.ensureCharacters(), catalog.ensureCrewRoles()])
    const slug = route.params.slug
    person.value = await peopleApi.bySlug(slug)
    const id = person.value.id

    const [images, castList, crewList] = await Promise.all([
      personImagesApi.list(id).catch(() => []),
      castApi.byPerson(id).catch(() => []),
      crewApi.byPerson(id).catch(() => [])
    ])

    portrait.value = images.find(i => i.primary)?.mediaObjectId
      || images.find(i => i.role === 'PORTRAIT')?.mediaObjectId
      || images[0]?.mediaObjectId
      || null

    roles.value = castList.sort((a, b) => (a.billingOrder ?? 99) - (b.billingOrder ?? 99))
    jobs.value = crewList.sort((a, b) => (a.creditOrder ?? 99) - (b.creditOrder ?? 99))
  } catch (e) {
    error.value = e.message
  } finally {
    loading.value = false
  }
}

watch(() => route.params.slug, load, { immediate: true })

function movieLink(movieId) {
  const m = catalog.movies.find(x => x.id === movieId)
  return m ? `/movies/${m.slug}` : ''
}
</script>

<template>
  <main class="page">
    <div v-if="error" class="alert error">{{ error }}</div>
    <div v-if="loading" class="loading">Загрузка…</div>

    <template v-else-if="person">
      <div class="hero">
        <div>
          <img v-if="portrait" class="poster" :src="mediaApi.contentUrl(portrait)" :alt="person.fullName" />
          <div v-else class="thumb" style="aspect-ratio: 2/3; border-radius: 10px">
            <span class="muted">нет фото</span>
          </div>
        </div>
        <div>
          <h1>{{ person.fullName }}</h1>
          <div class="meta">
            <span v-if="person.birthDate" class="badge">Родился: {{ person.birthDate }}</span>
            <span v-if="person.deathDate" class="badge red">Ушёл из жизни: {{ person.deathDate }}</span>
            <span v-if="person.birthPlace" class="badge">{{ person.birthPlace }}</span>
          </div>
          <p v-if="person.biography" style="max-width: 640px; white-space: pre-line; font-size: 15px; line-height: 1.7">{{ person.biography }}</p>
        </div>
      </div>

      <div v-if="roles.length" class="section-card mb">
        <h2>Роли в фильмах</h2>
        <div v-for="r in roles" :key="r.id" class="row between" style="padding: 6px 0; border-bottom: 1px dashed var(--border)">
          <router-link :to="movieLink(r.movieId)" style="color: var(--accent)">
            {{ catalog.movieTitle(r.movieId) }}
          </router-link>
          <router-link
            v-if="r.characterId && catalog.characterSlug(r.characterId)"
            :to="`/characters/${catalog.characterSlug(r.characterId)}`"
            class="muted"
          >{{ catalog.characterName(r.characterId) }}</router-link>
          <span v-else class="muted">{{ r.characterId ? catalog.characterName(r.characterId) : '—' }}</span>
        </div>
      </div>

      <div v-if="jobs.length" class="section-card">
        <h2>Съёмочная группа</h2>
        <div v-for="j in jobs" :key="j.id" class="row between" style="padding: 6px 0; border-bottom: 1px dashed var(--border)">
          <router-link :to="movieLink(j.movieId)" style="color: var(--accent)">
            {{ catalog.movieTitle(j.movieId) }}
          </router-link>
          <span class="muted">{{ catalog.crewRoleTitle(j.crewRoleId) }}</span>
        </div>
      </div>
    </template>
  </main>
</template>
