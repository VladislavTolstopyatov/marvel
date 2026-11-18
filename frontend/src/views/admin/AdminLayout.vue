<script setup>
import { useAuthStore } from '../../stores/auth'

const auth = useAuthStore()

const links = [
  { to: '/admin/movies', label: 'Фильмы' },
  { to: '/admin/characters', label: 'Персонажи' },
  { to: '/admin/people', label: 'Люди' },
  { to: '/admin/phases', label: 'Фазы' },
  { to: '/admin/genres', label: 'Жанры' },
  { to: '/admin/crew-roles', label: 'Роли группы' },
  { to: '/admin/users', label: 'Пользователи' },
  { to: '/admin/media', label: 'Медиа-файлы' }
]
</script>

<template>
  <div class="admin-wrap">
    <aside class="admin-sidebar">
      <div class="muted" style="font-size: 12px; text-transform: uppercase; letter-spacing: .5px; padding: 0 12px 10px">
        Админка · {{ auth.user?.login }}
      </div>
      <router-link v-for="l in links" :key="l.to" :to="l.to">{{ l.label }}</router-link>
      <div style="border-top: 1px solid var(--border); margin-top: 12px; padding-top: 12px">
        <router-link to="/">← На сайт</router-link>
      </div>
    </aside>
    <div class="admin-main">
      <router-view />
    </div>
  </div>
</template>
