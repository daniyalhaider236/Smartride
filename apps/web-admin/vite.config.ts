/// <reference types="vitest/config" />
import tailwindcss from '@tailwindcss/vite'
import react from '@vitejs/plugin-react'
import { defineConfig } from 'vite'

// Dispatcher console (Task-4.8, ADR-0004). /api goes to the backend through this server, so the staff cookie is
// same-origin and SameSite=Strict holds.
export default defineConfig({
  plugins: [react(), tailwindcss()],
  server: { port: 5173, proxy: { '/api': 'http://localhost:8000' } },
  // MapLibre 6 loads its worker module by relative URL; pre-bundling breaks that path, so it is served as is.
  optimizeDeps: { exclude: ['maplibre-gl'] },
  test: { globals: true, environment: 'jsdom', setupFiles: ['./src/test-setup.ts'], css: false },
})
