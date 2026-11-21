<script setup>
// ============================================
// «Мой комикс»: страницы-картинки одна под другой.
// Как добавить комикс:
//   1) положи PNG в папку frontend/public/comic/
//   2) впиши имена файлов в массив PAGES ниже (по порядку страниц)
//   3) пересобери фронт: docker compose build frontend && docker compose up -d frontend
// ============================================
const PAGES = [
  // '01.png',
  // '02.png',
]
</script>

<template>
  <main class="page">
    <h1>Мой комикс</h1>

    <div v-if="PAGES.length" class="comic-reader">
      <img
        v-for="page in PAGES"
        :key="page"
        :src="`/comic/${page}`"
        :alt="`Страница комикса ${page}`"
        loading="lazy"
      />
    </div>

    <div v-else class="section-card comic-placeholder">
      <div class="comic-placeholder-icon">📚</div>
      <h2>Здесь появится мой комикс</h2>
      <p class="muted">
        Страницы комикса будут опубликованы здесь — следи за обновлениями.
      </p>
    </div>
  </main>
</template>

<style scoped>
.comic-reader {
  max-width: 760px;
  margin: 18px auto 0;
  display: flex;
  flex-direction: column;
  gap: 10px;
}
.comic-reader img {
  width: 100%;
  border-radius: 12px;
  border: 1px solid var(--border);
}
.comic-placeholder {
  text-align: center;
  padding: 60px 20px;
}
.comic-placeholder-icon {
  font-size: 56px;
  margin-bottom: 12px;
}
.comic-placeholder h2 {
  margin-bottom: 8px;
}
</style>
