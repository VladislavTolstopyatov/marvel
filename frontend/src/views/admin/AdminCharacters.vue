<script setup>
import { onMounted, ref } from 'vue'
import { charactersApi } from '../../api'
import DataTable from '../../components/DataTable.vue'
import FormDialog from '../../components/FormDialog.vue'

const characters = ref([])
const loading = ref(false)
const dialogOpen = ref(false)
const editing = ref(null)
const error = ref('')

const columns = [
  { key: 'id', label: 'ID', width: '60px' },
  { key: 'name', label: 'Имя' },
  { key: 'realName', label: 'Настоящее имя' },
  { key: 'slug', label: 'Slug' },
  { key: 'species', label: 'Вид', width: '140px' }
]

const fields = [
  { key: 'slug', label: 'Slug (URL)', required: true, placeholder: 'iron-man' },
  { key: 'name', label: 'Имя персонажа', required: true },
  { key: 'realName', label: 'Настоящее имя' },
  { key: 'biography', label: 'Биография', type: 'textarea' },
  { key: 'species', label: 'Вид (человек, мутант…)' },
  { key: 'firstAppearance', label: 'Первое появление' },
  { key: 'portraitFile', label: 'Портрет — файл (пусто = оставить прежний)', type: 'file', accept: 'image/*' }
]

async function refresh() {
  loading.value = true
  error.value = ''
  try {
    characters.value = await charactersApi.list()
  } catch (e) {
    error.value = e.message
  } finally {
    loading.value = false
  }
}

function openCreate() {
  editing.value = null
  dialogOpen.value = true
}

function openEdit(character) {
  editing.value = character
  dialogOpen.value = true
}

async function save(form) {
  error.value = ''
  try {
    const { portraitFile, ...payload } = form
    if (editing.value) {
      await charactersApi.update(editing.value.id, payload, portraitFile)
    } else {
      await charactersApi.create(payload, portraitFile)
    }
    dialogOpen.value = false
    await refresh()
  } catch (e) {
    error.value = e.message
    dialogOpen.value = true
  }
}

async function remove(character) {
  if (!confirm(`Удалить персонажа «${character.name}»?`)) return
  error.value = ''
  try {
    await charactersApi.remove(character.id)
    await refresh()
  } catch (e) {
    error.value = e.message
  }
}

onMounted(refresh)
</script>

<template>
  <div>
    <div class="row between mb">
      <h1>Персонажи</h1>
      <button class="btn primary" @click="openCreate">+ Добавить персонажа</button>
    </div>

    <div v-if="error" class="alert error">{{ error }}</div>

    <DataTable :columns="columns" :rows="characters" :loading="loading" clickable @select="openEdit">
      <template #cell-name="{ row }">
        <router-link :to="`/admin/characters/${row.id}`" style="color: var(--accent)" @click.stop>
          {{ row.name }}
        </router-link>
      </template>
      <template #actions="{ row }">
        <router-link :to="`/admin/characters/${row.id}`" class="btn small">Подробнее</router-link>
        <button class="btn small danger" @click="remove(row)">Удалить</button>
      </template>
    </DataTable>

    <FormDialog
      v-model="dialogOpen"
      :title="editing ? `Изменить «${editing.name}»` : 'Новый персонаж'"
      :fields="fields"
      :initial="editing || {}"
      @save="save"
    />
  </div>
</template>
