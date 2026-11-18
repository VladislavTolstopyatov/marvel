<script setup>
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '../stores/auth'

const router = useRouter()
const auth = useAuthStore()

const login = ref('')
const password = ref('')
const password2 = ref('')
const error = ref('')
const busy = ref(false)

async function submit() {
  error.value = ''
  if (password.value !== password2.value) {
    error.value = 'Пароли не совпадают'
    return
  }
  busy.value = true
  try {
    await auth.register(login.value.trim(), password.value)
    router.push('/')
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
      <h2>Регистрация</h2>
      <div v-if="error" class="alert error">{{ error }}</div>
      <form @submit.prevent="submit">
        <div class="field">
          <label>Логин</label>
          <input v-model="login" class="input" autocomplete="username" required />
        </div>
        <div class="field">
          <label>Пароль</label>
          <input v-model="password" class="input" type="password" autocomplete="new-password" required />
        </div>
        <div class="field">
          <label>Повторите пароль</label>
          <input v-model="password2" class="input" type="password" autocomplete="new-password" required />
        </div>
        <button class="btn primary" style="width: 100%" :disabled="busy">
          {{ busy ? 'Создаём аккаунт…' : 'Зарегистрироваться' }}
        </button>
      </form>
      <p class="muted mt" style="text-align: center">
        Уже есть аккаунт? <router-link to="/login" style="color: var(--accent)">Войдите</router-link>
      </p>
    </div>
  </main>
</template>
