import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

// This repository is published as a GitHub Pages project site.
// Keep generated JS/CSS URLs under /munai_tech/ so the browser can load them.
export default defineConfig({
  plugins: [react()],
  base: '/munai_tech/'
})
