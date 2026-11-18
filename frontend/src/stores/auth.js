import { defineStore } from 'pinia'
import { authApi } from '../api'
import { readAuth, writeAuth } from '../api/client'

export const useAuthStore = defineStore('auth', {
  state: () => ({
    // token + {id, login, role} восстанавливаются из localStorage
    auth: readAuth()
  }),
  getters: {
    isAuthed: (state) => !!state.auth?.token,
    isAdmin: (state) => state.auth?.role === 'ADMIN',
    user: (state) => state.auth
  },
  actions: {
    async login(login, password) {
      this.auth = await authApi.login({ login, password })
      writeAuth(this.auth)
      return this.auth
    },
    async register(login, password) {
      this.auth = await authApi.register({ login, password })
      writeAuth(this.auth)
      return this.auth
    },
    logout() {
      this.auth = null
      writeAuth(null)
      if (window.location.pathname.startsWith('/admin')) {
        window.location.assign('/')
      } else {
        // перезагрузка, чтобы скрыть админские элементы на открытой странице
        window.location.reload()
      }
    }
  }
})
