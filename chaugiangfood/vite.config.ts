import vue from '@vitejs/plugin-vue'
import { defineConfig } from 'vite'

// https://vite.dev/config/
export default defineConfig({
  plugins: [vue()],
  server: {
    proxy: {
      '/api': {
        target: 'http://localhost:8080',
        changeOrigin: true
      },
      '/uploads': {
        target: 'http://localhost:8080',
        changeOrigin: true
      },
      // sitemap.xml do backend tạo từ database (production: cấu hình reverse proxy tương tự)
      '/sitemap.xml': {
        target: 'http://localhost:8080',
        changeOrigin: true
      }
    }
  }
})
