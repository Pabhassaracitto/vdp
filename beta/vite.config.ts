import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'
import tailwindcss from '@tailwindcss/vite'

// VDP Beta là bản xem trước độc lập (không đụng app Flutter ở thư mục gốc).
// - dev/preview: bind 0.0.0.0 để xem được qua preview của Arena.
// - allowedHosts: trình xem trước chạy ở tên miền *.e2b.app nên phải cho phép,
//   nếu không Vite trả 403 "Blocked request" và khung xem trước trắng trơn.
// - build: tĩnh thuần trong dist/, deploy thẳng lên Vercel (xem vercel.json).
export default defineConfig({
  base: '/',
  plugins: [react(), tailwindcss()],
  server: { host: '0.0.0.0', port: 5173, strictPort: true, allowedHosts: ['.e2b.app'] },
  preview: { host: '0.0.0.0', port: 4173, strictPort: true, allowedHosts: ['.e2b.app'] },
  build: {
    outDir: 'dist',
    sourcemap: false,
    target: 'es2022',
  },
})
