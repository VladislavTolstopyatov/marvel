<script setup>
import { ref } from 'vue'
import { mediaApi } from '../api'

const props = defineProps({
  accept: { type: String, default: 'image/*' },
  label: { type: String, default: 'Нажмите, чтобы выбрать файл' }
})

const emit = defineEmits(['uploaded'])

const uploading = ref(false)
const error = ref('')

async function onPick(event) {
  const file = event.target.files?.[0]
  event.target.value = ''
  if (!file) return
  error.value = ''
  uploading.value = true
  try {
    const media = await mediaApi.upload(file)
    emit('uploaded', media)
  } catch (e) {
    error.value = e.message
  } finally {
    uploading.value = false
  }
}
</script>

<template>
  <div>
    <label class="upload-zone" style="display: block">
      <input type="file" :accept="accept" style="display: none" @change="onPick" />
      <template v-if="uploading">Загрузка в MinIO…</template>
      <template v-else>{{ label }}</template>
    </label>
    <div v-if="error" class="alert error mt">{{ error }}</div>
  </div>
</template>
