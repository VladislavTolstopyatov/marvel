<script setup>
/**
 * Универсальный менеджер картинок для админки.
 * Работает с movie-images / character-images / person-images через пропсы-эндпоинты.
 */
import { onMounted, ref } from 'vue'
import { mediaApi } from '../api'
import FileUpload from './FileUpload.vue'

const props = defineProps({
  endpoints: { type: Object, required: true }, // {list(ownerId), create(body), update(id, body), remove(id)}
  ownerKey: { type: String, required: true },  // 'movieId' | 'characterId' | 'personId'
  ownerId: { type: [Number, String], required: true },
  roles: { type: Array, required: true }       // [{value, label}]
})

const images = ref([])
const loading = ref(false)
const error = ref('')

async function refresh() {
  loading.value = true
  error.value = ''
  try {
    images.value = await props.endpoints.list(props.ownerId)
  } catch (e) {
    error.value = e.message
  } finally {
    loading.value = false
  }
}

function roleLabel(value) {
  return props.roles.find(r => r.value === value)?.label || value
}

async function onUploaded(media) {
  try {
    const nextSort = images.value.reduce((max, i) => Math.max(max, i.sortOrder || 0), 0) + 1
    await props.endpoints.create({
      [props.ownerKey]: props.ownerId,
      mediaObjectId: media.id,
      role: props.roles[0]?.value,
      altText: '',
      sortOrder: nextSort,
      primary: images.value.length === 0
    })
    await refresh()
  } catch (e) {
    error.value = e.message
  }
}

async function togglePrimary(image) {
  try {
    for (const img of images.value) {
      const wantPrimary = img.id === image.id ? !image.primary : false
      if (wantPrimary !== img.primary) {
        await props.endpoints.update(img.id, {
          [props.ownerKey]: props.ownerId,
          mediaObjectId: img.mediaObjectId,
          role: img.role,
          altText: img.altText,
          sortOrder: img.sortOrder,
          primary: wantPrimary
        })
      }
    }
    await refresh()
  } catch (e) {
    error.value = e.message
  }
}

async function remove(image) {
  if (!confirm('Удалить картинку?')) return
  try {
    await props.endpoints.remove(image.id)
    await refresh()
  } catch (e) {
    error.value = e.message
  }
}

onMounted(refresh)
</script>

<template>
  <div>
    <div v-if="error" class="alert error">{{ error }}</div>
    <FileUpload accept="image/*" label="+ Загрузить картинку в MinIO" @uploaded="onUploaded" />
    <div v-if="loading" class="loading">Загрузка…</div>
    <div v-else-if="!images.length" class="empty mt">Картинок пока нет</div>
    <div v-else class="img-grid mt">
      <div v-for="img in images" :key="img.id" class="img-item">
        <img :src="mediaApi.contentUrl(img.mediaObjectId)" :alt="img.altText || ''" loading="lazy" />
        <div class="bar">
          <span class="role">{{ roleLabel(img.role) }}{{ img.primary ? ' · главная' : '' }}</span>
          <button class="btn small" @click="togglePrimary(img)">{{ img.primary ? 'Снять' : 'Главная' }}</button>
          <button class="btn small danger" @click="remove(img)">✕</button>
        </div>
      </div>
    </div>
  </div>
</template>
