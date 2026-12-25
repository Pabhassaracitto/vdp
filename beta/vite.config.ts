import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'
import tailwindcss from '@tailwindcss/vite'

// VDP Beta là bản xem trước độc lập (không đụng app Flutter ở thư mục gốc).
// - dev/preview: bind 0.0.0.0 để xem được qua preview của Arena.
// - build: tĩnh thuần trong dist/, deploy thẳng lên Vercel (xem vercel.json).
export default defineConfig({
  base: '/',
  plugins: [react(), tailwindcss()],
  server: { host: '0.0.0.0', port: 5173, strictPort: true },
  preview: { host: '0.0.0.0', port: 4173, strictPort: true },
  build: {
    outDir: 'dist',
    sourcemap: false,
    target: 'es2022',
  },
})
