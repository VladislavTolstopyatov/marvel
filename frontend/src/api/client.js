import axios from 'axios'

export const AUTH_KEY = 'marvel.auth'

export function readAuth() {
  try {
    return JSON.parse(localStorage.getItem(AUTH_KEY)) || null
  } catch {
    return null
  }
}

export function writeAuth(auth) {
  if (auth) {
    localStorage.setItem(AUTH_KEY, JSON.stringify(auth))
  } else {
    localStorage.removeItem(AUTH_KEY)
  }
}

const client = axios.create({ baseURL: '/api' })

client.interceptors.request.use((config) => {
  const auth = readAuth()
  if (auth?.token) {
    config.headers.Authorization = `Bearer ${auth.token}`
  }
  return config
})

client.interceptors.response.use(
  (response) => response,
  (error) => {
    const status = error.response?.status
    const url = error.config?.url || ''
    const onAuthPage = url.startsWith('/auth/login') || url.startsWith('/auth/register')
    // просроченный/невалидный токен — разлогиниваем и отправляем на вход
    if (status === 401 && !onAuthPage) {
      writeAuth(null)
      if (!window.location.pathname.startsWith('/login')) {
        window.location.assign('/login')
      }
    }
    const message = error.response?.data?.message || error.message || 'Ошибка запроса'
    return Promise.reject(new Error(message))
  }
)

export default client
