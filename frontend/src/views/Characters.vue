<script setup>
import { computed, onMounted, ref } from 'vue'
import { charactersApi, characterImagesApi, mediaApi } from '../api'

const characters = ref([])
const portraits = ref({})
const search = ref('')
const loading = ref(true)
const error = ref('')

const filtered = computed(() => {
  const query = search.value.trim().toLowerCase()
  if (!query) return characters.value
  return characters.value.filter(c =>
    c.name?.toLowerCase().includes(query) || c.realName?.toLowerCase().includes(query)
  )
})

onMounted(async () => {
  loading.value = true
  error.value = ''
  try {
    characters.value = await charactersApi.list()
    const results = await Promise.allSettled(characters.value.map(c => characterImagesApi.primary(c.id)))
    const map = {}
    characters.value.forEach((c, i) => {
      if (results[i].status === 'fulfilled' && results[i].value) {
        map[c.id] = results[i].value.mediaObjectId
      }
    })
    portraits.value = map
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
      <h1>Персонажи</h1>
      <input v-model="search" class="input" placeholder="Поиск по имени…" style="max-width: 300px" />
    </div>

    <div v-if="error" class="alert error">{{ error }}</div>
    <div v-if="loading" class="loading">Загрузка…</div>
    <div v-else-if="!filtered.length" class="empty">Ничего не найдено</div>

    <div v-else class="grid cols-4">
      <router-link v-for="c in filtered" :key="c.id" :to="`/characters/${c.slug}`" class="card clickable">
        <div class="thumb">
          <img v-if="portraits[c.id]" :src="mediaApi.contentUrl(portraits[c.id])" :alt="c.name" loading="lazy" />
          <span v-else class="muted">нет фото</span>
        </div>
        <div class="body">
          <div class="title">{{ c.name }}</div>
          <div v-if="c.realName" class="sub">{{ c.realName }}</div>
          <div v-if="c.species" class="mt"><span class="badge">{{ c.species }}</span></div>
        </div>
      </router-link>
    </div>
  </main>
</template>
