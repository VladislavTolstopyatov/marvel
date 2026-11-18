<script setup>
import { computed, onMounted, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import {
  moviesApi, movieImagesApi, factsApi, soundtracksApi, tracksApi, castApi, crewApi,
  movieRelationsApi, mediaApi
} from '../../api'
import { useCatalogStore } from '../../stores/catalog'
import ImageManager from '../../components/ImageManager.vue'
import FormDialog from '../../components/FormDialog.vue'

const route = useRoute()
const router = useRouter()
const catalog = useCatalogStore()

const movieId = Number(route.params.id)
const movie = ref(null)
const tab = ref('main')
const error = ref('')

const IMAGE_ROLES = [
  { value: 'POSTER', label: 'Постер' },
  { value: 'BACKDROP', label: 'Фон' },
  { value: 'STILL', label: 'Кадр' },
  { value: 'LOGO', label: 'Логотип' }
]

// ---------- основное ----------
const editOpen = ref(false)
const mainFields = [
  { key: 'slug', label: 'Slug', required: true },
  { key: 'title', label: 'Название', required: true },
  { key: 'originalTitle', label: 'Оригинальное название' },
  { key: 'tagline', label: 'Слоган' },
  { key: 'synopsis', label: 'Синопсис', type: 'textarea' },
  { key: 'releaseDate', label: 'Дата выхода', type: 'date' },
  { key: 'runtimeMinutes', label: 'Длительность (мин)', type: 'number' },
  {
    key: 'status',
    label: 'Статус',
    type: 'select',
    options: [
      { value: 'ANNOUNCED', label: 'Анонсирован' },
      { value: 'IN_PRODUCTION', label: 'В производстве' },
      { value: 'POST_PRODUCTION', label: 'Пост-продакшн' },
      { value: 'RELEASED', label: 'В прокате' }
    ]
  },
  { key: 'phaseId', label: 'Фаза (id)', type: 'number' },
  { key: 'trailerUrl', label: 'Трейлер (URL)' },
  { key: 'chronologyOrder', label: '№ в хронологии', type: 'number' }
]

async function saveMain(form) {
  error.value = ''
  try {
    await moviesApi.update(movieId, {
      ...form,
      runtimeMinutes: form.runtimeMinutes === '' ? null : Number(form.runtimeMinutes),
      chronologyOrder: form.chronologyOrder === '' ? null : Number(form.chronologyOrder),
      phaseId: form.phaseId === '' ? null : Number(form.phaseId),
      releaseDate: form.releaseDate || null,
      status: form.status || 'ANNOUNCED'
    })
    movie.value = await moviesApi.byId(movieId)
    catalog.invalidate()
    editOpen.value = false
  } catch (e) {
    error.value = e.message
    editOpen.value = true
  }
}

// ---------- факты ----------
const facts = ref([])
const factDialog = ref(false)
const editingFact = ref(null)
const factFields = [{ key: 'body', label: 'Текст факта', type: 'textarea', required: true }]

async function refreshFacts() {
  facts.value = await factsApi.byMovie(movieId)
}

function openFactDialog(fact) {
  editingFact.value = fact
  factDialog.value = true
}

async function saveFact(form) {
  try {
    const payload = { movieId, body: form.body, sortOrder: editingFact.value?.sortOrder ?? facts.value.length + 1 }
    if (editingFact.value) {
      await factsApi.update(editingFact.value.id, payload)
    } else {
      await factsApi.create(payload)
    }
    factDialog.value = false
    await refreshFacts()
  } catch (e) {
    error.value = e.message
    factDialog.value = true
  }
}

async function removeFact(fact) {
  if (!confirm('Удалить факт?')) return
  await factsApi.remove(fact.id)
  await refreshFacts()
}

// ---------- саундтреки и треки ----------
const soundtracks = ref([]) // [{soundtrack, tracks}]
const stDialog = ref(false)
const editingSt = ref(null)
const trackDialog = ref(false)
const editingTrack = ref(null)
const trackFor = ref(null) // soundtrack row
const stFields = [
  { key: 'title', label: 'Название саундтрека', required: true },
  { key: 'releaseDate', label: 'Дата выхода', type: 'date' },
  { key: 'coverMediaId', label: 'ID обложки (media)', type: 'number' }
]
const trackFields = [
  { key: 'title', label: 'Название трека', required: true },
  { key: 'trackNumber', label: 'Номер трека', type: 'number', required: true },
  { key: 'durationSeconds', label: 'Длительность (сек)', type: 'number' },
  { key: 'artistName', label: 'Исполнитель' },
  { key: 'audioMediaId', label: 'ID аудио (media)', type: 'number', placeholder: 'появится после загрузки аудио' }
]

async function refreshSoundtracks() {
  const list = await soundtracksApi.byMovie(movieId)
  soundtracks.value = await Promise.all(list.map(async (st) => ({
    soundtrack: st,
    tracks: await tracksApi.bySoundtrack(st.id)
  })))
}

function openStDialog(st) {
  editingSt.value = st
  stDialog.value = true
}

async function saveSt(form) {
  try {
    const payload = {
      movieId,
      title: form.title,
      composerId: form.composerId ? Number(form.composerId) : null,
      releaseDate: form.releaseDate || null,
      coverMediaId: form.coverMediaId ? Number(form.coverMediaId) : null
    }
    if (editingSt.value) {
      await soundtracksApi.update(editingSt.value.soundtrack.id, payload)
    } else {
      await soundtracksApi.create(payload)
    }
    stDialog.value = false
    await refreshSoundtracks()
  } catch (e) {
    error.value = e.message
    stDialog.value = true
  }
}

async function removeSt(group) {
  if (!confirm(`Удалить саундтрек «${group.soundtrack.title}» вместе с треками?`)) return
  await soundtracksApi.remove(group.soundtrack.id)
  await refreshSoundtracks()
}

function openTrackDialog(group, track) {
  trackFor.value = group
  editingTrack.value = track
  trackDialog.value = true
}

async function saveTrack(form) {
  try {
    const payload = {
      soundtrackId: trackFor.value.soundtrack.id,
      title: form.title,
      trackNumber: Number(form.trackNumber),
      durationSeconds: form.durationSeconds === '' ? null : Number(form.durationSeconds),
      artistName: form.artistName || null,
      audioMediaId: form.audioMediaId ? Number(form.audioMediaId) : null
    }
    if (editingTrack.value) {
      await tracksApi.update(editingTrack.value.id, payload)
    } else {
      await tracksApi.create(payload)
    }
    trackDialog.value = false
    await refreshSoundtracks()
  } catch (e) {
    error.value = e.message
    trackDialog.value = true
  }
}

async function removeTrack(track) {
  if (!confirm('Удалить трек?')) return
  await tracksApi.remove(track.id)
  await refreshSoundtracks()
}

async function onAudioUploaded(group, media) {
  // подставляем id загруженного аудио в поле диалога трека
  openTrackDialog(group, null)
  trackFields.forEach(f => { if (f.key === 'audioMediaId') f.placeholder = `загружено: ${media.id}` })
  trackAudioJustUploaded.value = media.id
}

const trackAudioJustUploaded = ref(null)

// хак: при открытии диалога после загрузки — подставляем audioMediaId через initial
function openTrackDialogWithUpload(group) {
  trackAudioJustUploaded.value = null
  openTrackDialog(group, null)
}

// ---------- каст ----------
const cast = ref([])
const castDialog = ref(false)
const editingCast = ref(null)
const castFields = computed(() => [
  {
    key: 'personId', label: 'Актёр', type: 'select', required: true,
    options: catalog.people.map(p => ({ value: p.id, label: p.fullName }))
  },
  {
    key: 'characterId', label: 'Персонаж', type: 'select',
    options: [{ value: '', label: '— не указан —' }, ...catalog.characters.map(c => ({ value: c.id, label: c.name }))]
  },
  { key: 'billingOrder', label: 'Позиция в титрах', type: 'number' }
])

async function refreshCast() {
  cast.value = (await castApi.byMovie(movieId)).sort((a, b) => (a.billingOrder ?? 0) - (b.billingOrder ?? 0))
}

function openCastDialog(member) {
  editingCast.value = member
  castDialog.value = true
}

async function saveCast(form) {
  try {
    const payload = {
      movieId,
      personId: Number(form.personId),
      characterId: form.characterId ? Number(form.characterId) : null,
      billingOrder: form.billingOrder === '' ? null : Number(form.billingOrder)
    }
    if (editingCast.value) {
      await castApi.update(editingCast.value.id, payload)
    } else {
      await castApi.create(payload)
    }
    castDialog.value = false
    await refreshCast()
  } catch (e) {
    error.value = e.message
    castDialog.value = true
  }
}

async function removeCast(member) {
  if (!confirm('Удалить актёра из каста?')) return
  await castApi.remove(member.id)
  await refreshCast()
}

// ---------- крю ----------
const crew = ref([])
const crewDialog = ref(false)
const editingCrew = ref(null)
const crewFields = computed(() => [
  {
    key: 'personId', label: 'Человек', type: 'select', required: true,
    options: catalog.people.map(p => ({ value: p.id, label: p.fullName }))
  },
  {
    key: 'crewRoleId', label: 'Роль', type: 'select', required: true,
    options: catalog.crewRoles.map(r => ({ value: r.id, label: r.title }))
  },
  { key: 'creditOrder', label: 'Позиция', type: 'number' }
])

async function refreshCrew() {
  crew.value = (await crewApi.byMovie(movieId)).sort((a, b) => (a.creditOrder ?? 0) - (b.creditOrder ?? 0))
}

function openCrewDialog(member) {
  editingCrew.value = member
  crewDialog.value = true
}

async function saveCrew(form) {
  try {
    const payload = {
      movieId,
      personId: Number(form.personId),
      crewRoleId: Number(form.crewRoleId),
      creditOrder: form.creditOrder === '' ? null : Number(form.creditOrder)
    }
    if (editingCrew.value) {
      await crewApi.update(editingCrew.value.id, payload)
    } else {
      await crewApi.create(payload)
    }
    crewDialog.value = false
    await refreshCrew()
  } catch (e) {
    error.value = e.message
    crewDialog.value = true
  }
}

async function removeCrew(member) {
  if (!confirm('Удалить из группы?')) return
  await crewApi.remove(member.id)
  await refreshCrew()
}

// ---------- связи с другими фильмами ----------
const relations = ref([])
const relationDialog = ref(false)
const editingRelation = ref(null)
const relationFields = computed(() => [
  {
    key: 'relatedMovieId', label: 'Связанный фильм', type: 'select', required: true,
    options: catalog.movies.filter(m => m.id !== movieId).map(m => ({ value: m.id, label: m.title }))
  },
  {
    key: 'relation', label: 'Тип связи', type: 'select', required: true,
    options: [
      { value: 'SEQUEL', label: 'Сиквел' },
      { value: 'PREQUEL', label: 'Приквел' },
      { value: 'SPIN_OFF', label: 'Спин-офф' }
    ]
  }
])

async function refreshRelations() {
  relations.value = await movieRelationsApi.byMovie(movieId)
}

async function saveRelation(form) {
  try {
    const payload = {
      movieId,
      relatedMovieId: Number(form.relatedMovieId),
      relation: form.relation
    }
    if (editingRelation.value) {
      await movieRelationsApi.update(payload)
    } else {
      await movieRelationsApi.create(payload)
    }
    relationDialog.value = false
    await refreshRelations()
  } catch (e) {
    error.value = e.message
    relationDialog.value = true
  }
}

async function removeRelation(rel) {
  if (!confirm('Удалить связь?')) return
  await movieRelationsApi.remove(rel.movieId, rel.relatedMovieId)
  await refreshRelations()
}

// ---------- init ----------
onMounted(async () => {
  error.value = ''
  try {
    await Promise.all([
      catalog.ensurePeople(),
      catalog.ensureCharacters(),
      catalog.ensureCrewRoles(),
      catalog.ensureMovies()
    ])
    movie.value = await moviesApi.byId(movieId)
    await Promise.all([
      refreshFacts(),
      refreshSoundtracks(),
      refreshCast(),
      refreshCrew(),
      refreshRelations()
    ])
  } catch (e) {
    error.value = e.message
  }
})
</script>

<template>
  <div>
    <div v-if="error" class="alert error">{{ error }}</div>
    <div v-if="!movie" class="loading">Загрузка…</div>

    <template v-else>
      <div class="row between mb">
        <div>
          <h1>{{ movie.title }}</h1>
          <router-link to="/admin/movies" class="muted" style="font-size: 13px">← ко всем фильмам</router-link>
        </div>
        <button class="btn primary" @click="editOpen = true">Изменить карточку</button>
      </div>

      <div class="tabs">
        <button :class="{ active: tab === 'main' }" @click="tab = 'main'">Карточка</button>
        <button :class="{ active: tab === 'images' }" @click="tab = 'images'">Картинки</button>
        <button :class="{ active: tab === 'facts' }" @click="tab = 'facts'">Факты ({{ facts.length }})</button>
        <button :class="{ active: tab === 'soundtracks' }" @click="tab = 'soundtracks'">Саундтреки ({{ soundtracks.length }})</button>
        <button :class="{ active: tab === 'cast' }" @click="tab = 'cast'">Актёры ({{ cast.length }})</button>
        <button :class="{ active: tab === 'crew' }" @click="tab = 'crew'">Группа ({{ crew.length }})</button>
        <button :class="{ active: tab === 'relations' }" @click="tab = 'relations'">Связи ({{ relations.length }})</button>
      </div>

      <!-- КАССА: картинки -->
      <div v-if="tab === 'images'">
        <ImageManager
          :endpoints="movieImagesApi"
          owner-key="movieId"
          :owner-id="movieId"
          :roles="IMAGE_ROLES"
        />
      </div>

      <!-- факты -->
      <div v-else-if="tab === 'facts'">
        <div class="row mb"><button class="btn primary" @click="openFactDialog(null)">+ Добавить факт</button></div>
        <div v-if="!facts.length" class="empty">Фактов пока нет</div>
        <div v-else class="table-wrap">
          <table class="data">
            <tbody>
              <tr v-for="fact in facts" :key="fact.id">
                <td>{{ fact.body }}</td>
                <td style="width: 180px">
                  <button class="btn small" @click="openFactDialog(fact)">Изменить</button>
                  <button class="btn small danger" @click="removeFact(fact)">Удалить</button>
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </div>

      <!-- саундтреки -->
      <div v-else-if="tab === 'soundtracks'">
        <div class="row mb"><button class="btn primary" @click="editingSt = null; stDialog = true">+ Добавить саундтрек</button></div>
        <div v-if="!soundtracks.length" class="empty">Саундтреков пока нет</div>
        <div v-for="group in soundtracks" :key="group.soundtrack.id" class="section-card mb">
          <div class="row between">
            <div>
              <h3>{{ group.soundtrack.title }}</h3>
              <span class="muted" style="font-size: 13px">{{ group.soundtrack.releaseDate || '' }}</span>
            </div>
            <div class="row">
              <button class="btn small" @click="openStDialog(group)">Изменить</button>
              <button class="btn small danger" @click="removeSt(group)">Удалить</button>
            </div>
          </div>
          <table class="data mt" style="background: none; border: none">
            <thead>
              <tr><th>№</th><th>Трек</th><th>Исполнитель</th><th>Длит.</th><th>Аудио</th><th /></tr>
            </thead>
            <tbody>
              <tr v-for="track in group.tracks" :key="track.id">
                <td>{{ track.trackNumber }}</td>
                <td>{{ track.title }}</td>
                <td>{{ track.artistName || '—' }}</td>
                <td>{{ track.durationSeconds ?? '—' }}</td>
                <td>
                  <audio v-if="track.audioMediaId" controls :src="mediaApi.contentUrl(track.audioMediaId)" style="height: 30px" preload="none" />
                  <span v-else class="muted">нет</span>
                </td>
                <td style="width: 170px">
                  <button class="btn small" @click="openTrackDialog(group, track)">Изменить</button>
                  <button class="btn small danger" @click="removeTrack(track)">✕</button>
                </td>
              </tr>
            </tbody>
          </table>
          <button class="btn small mt" @click="openTrackDialogWithUpload(group)">+ Добавить трек</button>
        </div>
      </div>

      <!-- каст -->
      <div v-else-if="tab === 'cast'">
        <div class="row mb"><button class="btn primary" @click="openCastDialog(null)">+ Добавить актёра</button></div>
        <div v-if="!cast.length" class="empty">Каст не заполнен</div>
        <div v-else class="table-wrap">
          <table class="data">
            <thead><tr><th>Актёр</th><th>Персонаж</th><th>№</th><th /></tr></thead>
            <tbody>
              <tr v-for="member in cast" :key="member.id">
                <td>{{ catalog.personName(member.personId) }}</td>
                <td>{{ member.characterId ? catalog.characterName(member.characterId) : '—' }}</td>
                <td>{{ member.billingOrder ?? '—' }}</td>
                <td style="width: 170px">
                  <button class="btn small" @click="openCastDialog(member)">Изменить</button>
                  <button class="btn small danger" @click="removeCast(member)">✕</button>
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </div>

      <!-- крю -->
      <div v-else-if="tab === 'crew'">
        <div class="row mb"><button class="btn primary" @click="openCrewDialog(null)">+ Добавить участника</button></div>
        <div v-if="!crew.length" class="empty">Группа не заполнена</div>
        <div v-else class="table-wrap">
          <table class="data">
            <thead><tr><th>Человек</th><th>Роль</th><th>№</th><th /></tr></thead>
            <tbody>
              <tr v-for="member in crew" :key="member.id">
                <td>{{ catalog.personName(member.personId) }}</td>
                <td>{{ catalog.crewRoleTitle(member.crewRoleId) }}</td>
                <td>{{ member.creditOrder ?? '—' }}</td>
                <td style="width: 170px">
                  <button class="btn small" @click="openCrewDialog(member)">Изменить</button>
                  <button class="btn small danger" @click="removeCrew(member)">✕</button>
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </div>

      <!-- связи -->
      <div v-else-if="tab === 'relations'">
        <div class="row mb"><button class="btn primary" @click="editingRelation = null; relationDialog = true">+ Добавить связь</button></div>
        <div v-if="!relations.length" class="empty">Связей пока нет</div>
        <div v-else class="table-wrap">
          <table class="data">
            <thead><tr><th>Фильм</th><th>Тип</th><th /></tr></thead>
            <tbody>
              <tr v-for="rel in relations" :key="`${rel.movieId}-${rel.relatedMovieId}`">
                <td>{{ catalog.movieTitle(rel.relatedMovieId) }}</td>
                <td><span class="badge">{{ rel.relation }}</span></td>
                <td style="width: 120px">
                  <button class="btn small danger" @click="removeRelation(rel)">Удалить</button>
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </div>
    </template>

    <!-- диалоги -->
    <FormDialog v-model="editOpen" title="Карточка фильма" :fields="mainFields" :initial="movie || {}" @save="saveMain" />
    <FormDialog
      v-model="factDialog"
      :title="editingFact ? 'Изменить факт' : 'Новый факт'"
      :fields="factFields"
      :initial="editingFact || {}"
      @save="saveFact"
    />
    <FormDialog
      v-model="stDialog"
      :title="editingSt ? 'Изменить саундтрек' : 'Новый саундтрек'"
      :fields="stFields"
      :initial="editingSt?.soundtrack || {}"
      @save="saveSt"
    />
    <FormDialog
      v-model="trackDialog"
      :title="editingTrack ? 'Изменить трек' : 'Новый трек'"
      :fields="trackFields"
      :initial="editingTrack || (trackAudioJustUploaded ? { audioMediaId: trackAudioJustUploaded } : {})"
      @save="saveTrack"
    />
    <FormDialog
      v-model="castDialog"
      :title="editingCast ? 'Изменить актёра' : 'Новый актёр в касте'"
      :fields="castFields"
      :initial="editingCast || {}"
      @save="saveCast"
    />
    <FormDialog
      v-model="crewDialog"
      :title="editingCrew ? 'Изменить участника' : 'Новый участник группы'"
      :fields="crewFields"
      :initial="editingCrew || {}"
      @save="saveCrew"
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
