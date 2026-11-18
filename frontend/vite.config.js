import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'

// В dev-режиме все запросы /api проксируются на Spring Boot (порт 8080),
// поэтому CORS не мешает и картинки/аудио отдаются тем же адресом, что и API.
export default defineConfig({
  plugins: [vue()],
  server: {
    port: 5173,
    proxy: {
      '/api': {
        target: 'http://localhost:8080',
        changeOrigin: true
      }
    }
  }
})
