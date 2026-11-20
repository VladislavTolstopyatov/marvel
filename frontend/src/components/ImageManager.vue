<script setup>
/**
 * Универсальный менеджер картинок для админки.
 * Загружает файл в MinIO через create-эндпоинт соответствующей сущности
 * (multipart: request + file), управляет ролями/порядком/главной картинкой.
 */
import { onMounted, ref } from 'vue'
import { mediaApi } from '../api'

const props = defineProps({
  endpoints: { type: Object, required: true }, // {list(ownerId), create(body, file), update(id, body, file), remove(id)}
  ownerKey: { type: String, required: true },  // 'movieId' | 'characterId' | 'personId'
  ownerId: { type: [Number, String], required: true },
  roles: { type: Array, required: true }       // [{value, label}]
})

const images = ref([])
const loading = ref(false)
const error = ref('')
const newFile = ref(null)
const newRole = ref('')
const newAlt = ref('')
const uploading = ref(false)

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

function pickFile(event) {
  newFile.value = event.target.files[0] || null
}

async function uploadNew() {
  if (!newFile.value) {
    error.value = 'Сначала выберите файл'
    return
  }
  error.value = ''
  uploading.value = true
  try {
    const nextSort = images.value.reduce((max, i) => Math.max(max, i.sortOrder || 0), 0) + 1
    await props.endpoints.create({
      [props.ownerKey]: props.ownerId,
      mediaObjectId: null,
      role: newRole.value || props.roles[0]?.value,
      altText: newAlt.value,
      sortOrder: nextSort,
      primary: images.value.length === 0
    }, newFile.value)
    newFile.value = null
    newAlt.value = ''
    await refresh()
  } catch (e) {
    error.value = e.message
  } finally {
    uploading.value = false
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
        }, null)
      }
    }
    await refresh()
  } catch (e) {
    error.value = e.message
  }
}

async function remove(image) {
  if (!confirm('Удалить картинку вместе с файлом из хранилища?')) return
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

    <div class="section-card mb">
      <div class="row wrap" style="align-items: flex-end; gap: 12px">
        <div class="field" style="margin: 0; flex: 1; min-width: 200px">
          <label>Файл (картинка)</label>
          <input class="input" type="file" accept="image/*" @change="pickFile" />
        </div>
        <div class="field" style="margin: 0; width: 180px">
          <label>Роль</label>
          <select v-model="newRole" class="input">
            <option v-for="r in roles" :key="r.value" :value="r.value">{{ r.label }}</option>
          </select>
        </div>
        <div class="field" style="margin: 0; flex: 1; min-width: 160px">
          <label>Подпись (alt)</label>
          <input v-model="newAlt" class="input" placeholder="необязательно" />
        </div>
        <button class="btn primary" :disabled="uploading" @click="uploadNew">
          {{ uploading ? 'Загрузка в MinIO…' : 'Загрузить' }}
        </button>
      </div>
    </div>

    <div v-if="loading" class="loading">Загрузка…</div>
    <div v-else-if="!images.length" class="empty">Картинок пока нет</div>
    <div v-else class="img-grid">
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
