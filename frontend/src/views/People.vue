<script setup>
import { computed, onMounted, ref } from 'vue'
import { peopleApi, personImagesApi, mediaApi } from '../api'

const people = ref([])
const portraits = ref({})
const search = ref('')
const loading = ref(true)
const error = ref('')

const filtered = computed(() => {
  const query = search.value.trim().toLowerCase()
  if (!query) return people.value
  return people.value.filter(p => p.fullName?.toLowerCase().includes(query))
})

onMounted(async () => {
  loading.value = true
  error.value = ''
  try {
    people.value = await peopleApi.list()
    const results = await Promise.allSettled(people.value.map(p => personImagesApi.primary(p.id)))
    const map = {}
    people.value.forEach((p, i) => {
      if (results[i].status === 'fulfilled' && results[i].value) {
        map[p.id] = results[i].value.mediaObjectId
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
      <h1>Актёры и съёмочная группа</h1>
      <input v-model="search" class="input" placeholder="Поиск по имени…" style="max-width: 300px" />
    </div>

    <div v-if="error" class="alert error">{{ error }}</div>
    <div v-if="loading" class="loading">Загрузка…</div>
    <div v-else-if="!filtered.length" class="empty">Ничего не найдено</div>

    <div v-else class="grid cols-4">
      <router-link v-for="p in filtered" :key="p.id" :to="`/people/${p.slug}`" class="card clickable">
        <div class="thumb">
          <img v-if="portraits[p.id]" :src="mediaApi.contentUrl(portraits[p.id])" :alt="p.fullName" loading="lazy" />
          <span v-else class="muted">нет фото</span>
        </div>
        <div class="body">
          <div class="title">{{ p.fullName }}</div>
          <div v-if="p.birthDate" class="sub">{{ p.birthDate.slice(0, 4) }}</div>
        </div>
      </router-link>
    </div>
  </main>
</template>
