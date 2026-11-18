<script setup>
import { ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useAuthStore } from '../stores/auth'

const route = useRoute()
const router = useRouter()
const auth = useAuthStore()

const login = ref('')
const password = ref('')
const error = ref('')
const busy = ref(false)

async function submit() {
  error.value = ''
  busy.value = true
  try {
    await auth.login(login.value.trim(), password.value)
    router.push(route.query.redirect || (auth.isAdmin ? '/admin' : '/'))
  } catch (e) {
    error.value = e.message
  } finally {
    busy.value = false
  }
}
</script>

<template>
  <main class="page" style="max-width: 440px">
    <div class="section-card" style="margin-top: 60px">
      <h2>Вход</h2>
      <div v-if="error" class="alert error">{{ error }}</div>
      <form @submit.prevent="submit">
        <div class="field">
          <label>Логин</label>
          <input v-model="login" class="input" autocomplete="username" required />
        </div>
        <div class="field">
          <label>Пароль</label>
          <input v-model="password" class="input" type="password" autocomplete="current-password" required />
        </div>
        <button class="btn primary" style="width: 100%" :disabled="busy">
          {{ busy ? 'Входим…' : 'Войти' }}
        </button>
      </form>
      <p class="muted mt" style="text-align: center">
        Нет аккаунта? <router-link to="/register" style="color: var(--accent)">Зарегистрируйтесь</router-link>
      </p>
    </div>
  </main>
</template>
