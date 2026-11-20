<script setup>
import { onMounted, ref } from 'vue'
import { useRoute } from 'vue-router'
import {
  charactersApi, characterImagesApi, aliasesApi, characterRelationsApi, mediaApi
} from '../../api'
import { useCatalogStore } from '../../stores/catalog'
import ImageManager from '../../components/ImageManager.vue'
import FormDialog from '../../components/FormDialog.vue'

const route = useRoute()
const catalog = useCatalogStore()

const characterId = Number(route.params.id)
const character = ref(null)
const tab = ref('main')
const error = ref('')

const IMAGE_ROLES = [
  { value: 'PORTRAIT', label: 'Портрет' },
  { value: 'GALLERY', label: 'Галерея' }
]

// ---------- основное ----------
const editOpen = ref(false)
const mainFields = [
  { key: 'slug', label: 'Slug', required: true },
  { key: 'name', label: 'Имя', required: true },
  { key: 'realName', label: 'Настоящее имя' },
  { key: 'biography', label: 'Биография', type: 'textarea' },
  { key: 'species', label: 'Вид' },
  { key: 'firstAppearance', label: 'Первое появление' },
  { key: 'portraitFile', label: 'Новый портрет — файл (пусто = прежний)', type: 'file', accept: 'image/*' }
]

async function saveMain(form) {
  error.value = ''
  try {
    const { portraitFile, ...payload } = form
    await charactersApi.update(characterId, payload, portraitFile)
    character.value = await charactersApi.byId(characterId)
    catalog.invalidate()
    editOpen.value = false
  } catch (e) {
    error.value = e.message
    editOpen.value = true
  }
}

// ---------- алиасы ----------
const aliases = ref([])
const aliasDialog = ref(false)
const editingAlias = ref(null)
const aliasFields = [{ key: 'alias', label: 'Алиас (другое имя)', required: true }]

async function refreshAliases() {
  aliases.value = await aliasesApi.list(characterId)
}

async function saveAlias(form) {
  try {
    const payload = { characterId, alias: form.alias }
    if (editingAlias.value) {
      await aliasesApi.update(editingAlias.value.id, payload)
    } else {
      await aliasesApi.create(payload)
    }
    aliasDialog.value = false
    await refreshAliases()
  } catch (e) {
    error.value = e.message
    aliasDialog.value = true
  }
}

async function removeAlias(alias) {
  if (!confirm('Удалить алиас?')) return
  await aliasesApi.remove(alias.id)
  await refreshAliases()
}

// ---------- связи ----------
const relations = ref([])
const relationDialog = ref(false)
const editingRelation = ref(null)
const relationFields = [
  {
    key: 'relatedCharacterId', label: 'Связанный персонаж', type: 'select', required: true,
    options: [] // заполняется после загрузки справочника
  },
  {
    key: 'relation', label: 'Тип связи', type: 'select', required: true,
    options: [
      { value: 'ALLY', label: 'Союзник' },
      { value: 'ENEMY', label: 'Враг' },
      { value: 'FAMILY', label: 'Семья' },
      { value: 'ROMANTIC', label: 'Романтика' },
      { value: 'MENTOR', label: 'Наставник' }
    ]
  }
]

async function refreshRelations() {
  relations.value = await characterRelationsApi.byCharacter(characterId)
}

function openRelationDialog(relation) {
  editingRelation.value = relation
  relationDialog.value = true
}

async function saveRelation(form) {
  try {
    const payload = {
      characterId,
      relatedCharacterId: Number(form.relatedCharacterId),
      relation: form.relation
    }
    if (editingRelation.value) {
      await characterRelationsApi.update(editingRelation.value.id, payload)
    } else {
      await characterRelationsApi.create(payload)
    }
    relationDialog.value = false
    await refreshRelations()
  } catch (e) {
    error.value = e.message
    relationDialog.value = true
  }
}

async function removeRelation(relation) {
  if (!confirm('Удалить связь?')) return
  await characterRelationsApi.remove(relation.id)
  await refreshRelations()
}

onMounted(async () => {
  error.value = ''
  try {
    await catalog.ensureCharacters()
    relationFields[0].options = catalog.characters
      .filter(c => c.id !== characterId)
      .map(c => ({ value: c.id, label: c.name }))
    character.value = await charactersApi.byId(characterId)
    await Promise.all([refreshAliases(), refreshRelations()])
  } catch (e) {
    error.value = e.message
  }
})
</script>

<template>
  <div>
    <div v-if="error" class="alert error">{{ error }}</div>
    <div v-if="!character" class="loading">Загрузка…</div>

    <template v-else>
      <div class="row between mb">
        <div>
          <h1>{{ character.name }}</h1>
          <router-link to="/admin/characters" class="muted" style="font-size: 13px">← ко всем персонажам</router-link>
        </div>
        <button class="btn primary" @click="editOpen = true">Изменить карточку</button>
      </div>

      <div class="tabs">
        <button :class="{ active: tab === 'main' }" @click="tab = 'main'">Карточка</button>
        <button :class="{ active: tab === 'images' }" @click="tab = 'images'">Картинки</button>
        <button :class="{ active: tab === 'aliases' }" @click="tab = 'aliases'">Алиасы ({{ aliases.length }})</button>
        <button :class="{ active: tab === 'relations' }" @click="tab = 'relations'">Связи ({{ relations.length }})</button>
      </div>

      <div v-if="tab === 'images'">
        <ImageManager
          :endpoints="characterImagesApi"
          owner-key="characterId"
          :owner-id="characterId"
          :roles="IMAGE_ROLES"
        />
      </div>

      <div v-else-if="tab === 'aliases'">
        <div class="row mb"><button class="btn primary" @click="editingAlias = null; aliasDialog = true">+ Добавить алиас</button></div>
        <div v-if="!aliases.length" class="empty">Алиасов пока нет</div>
        <div v-else class="table-wrap">
          <table class="data">
            <tbody>
              <tr v-for="alias in aliases" :key="alias.id">
                <td>{{ alias.alias }}</td>
                <td style="width: 170px">
                  <button class="btn small" @click="editingAlias = alias; aliasDialog = true">Изменить</button>
                  <button class="btn small danger" @click="removeAlias(alias)">✕</button>
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </div>

      <div v-else-if="tab === 'relations'">
        <div class="row mb"><button class="btn primary" @click="openRelationDialog(null)">+ Добавить связь</button></div>
        <div v-if="!relations.length" class="empty">Связей пока нет</div>
        <div v-else class="table-wrap">
          <table class="data">
            <thead><tr><th>Персонаж</th><th>Тип</th><th /></tr></thead>
            <tbody>
              <tr v-for="relation in relations" :key="relation.id">
                <td>{{ catalog.characterName(relation.relatedCharacterId) }}</td>
                <td><span class="badge">{{ relation.relation }}</span></td>
                <td style="width: 170px">
                  <button class="btn small" @click="openRelationDialog(relation)">Изменить</button>
                  <button class="btn small danger" @click="removeRelation(relation)">✕</button>
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </div>
    </template>

    <FormDialog v-model="editOpen" title="Карточка персонажа" :fields="mainFields" :initial="character || {}" @save="saveMain" />
    <FormDialog
      v-model="aliasDialog"
      :title="editingAlias ? 'Изменить алиас' : 'Новый алиас'"
      :fields="aliasFields"
      :initial="editingAlias || {}"
      @save="saveAlias"
    />
    <FormDialog
      v-model="relationDialog"
      :title="editingRelation ? 'Изменить связь' : 'Новая связь'"
      :fields="relationFields"
      :initial="editingRelation || {}"
      @save="saveRelation"
    />
  </div>
</template>
