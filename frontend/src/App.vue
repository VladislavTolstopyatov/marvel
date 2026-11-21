<script setup>
import { useAuthStore } from './stores/auth'

const auth = useAuthStore()
</script>

<template>
  <header class="site-header">
    <div class="inner">
      <router-link to="/" class="logo">Marvel<span>·Catalog</span></router-link>
      <nav class="nav">
        <router-link to="/movies">Фильмы</router-link>
        <router-link to="/characters">Персонажи</router-link>
        <router-link to="/people">Актёры</router-link>
        <router-link to="/soundtracks">Саундтреки</router-link>
        <router-link to="/facts">Факты</router-link>
        <router-link to="/comic">Мой комикс</router-link>
        <router-link v-if="auth.isAdmin" to="/admin">Админка</router-link>
      </nav>
      <div class="header-actions">
        <template v-if="auth.isAuthed">
          <span class="who">{{ auth.user?.login }} · {{ auth.user?.role === 'ADMIN' ? 'админ' : 'пользователь' }}</span>
          <button class="btn small" @click="auth.logout()">Выйти</button>
        </template>
        <template v-else>
          <router-link to="/login" class="btn small">Вход</router-link>
          <router-link to="/register" class="btn small primary">Регистрация</router-link>
        </template>
      </div>
    </div>
  </header>

  <router-view />

  <footer class="footer">
    <div class="inner">Marvel Catalog — фанатский справочник по киновселенной Marvel.</div>
  </footer>
</template>
