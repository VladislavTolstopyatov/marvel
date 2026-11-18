<script setup>
const sections = [
  {
    to: '/movies',
    title: 'Хронология фильмов',
    text: 'Все фильмы киновселенной: по дате выхода и по хронологии событий внутри вселенной.'
  },
  {
    to: '/characters',
    title: 'Список персонажей',
    text: 'Герои и злодеи с биографиями, алиасами и схемой связей между персонажами.'
  },
  {
    to: '/soundtracks',
    title: 'Саундтреки к фильмам',
    text: 'Официальные саундтреки по каждому фильму с треклистами и прослушиванием.'
  },
  {
    to: '/facts',
    title: 'Интересные факты о съёмках',
    text: 'Закулисные истории, курьёзы и детали производства — к каждому фильму.'
  }
]
</script>

<template>
  <main class="page">
    <div style="padding: 40px 0 34px; text-align: center">
      <h1 style="font-size: 34px; margin-bottom: 10px">
        Киновселенная <span style="color: var(--accent)">Marvel</span> — справочник
      </h1>
      <p class="muted" style="max-width: 560px; margin: 0 auto">
        Хронология фильмов, персонажи и их связи, саундтреки и факты о съёмках — всё в одном месте.
      </p>
    </div>

    <div class="grid cols-2">
      <router-link v-for="s in sections" :key="s.to" :to="s.to" class="section-card" style="display: block">
        <h3>{{ s.title }}</h3>
        <p>{{ s.text }}</p>
        <span style="color: var(--accent); font-weight: 600; font-size: 14px">Перейти →</span>
      </router-link>
    </div>
  </main>
</template>
