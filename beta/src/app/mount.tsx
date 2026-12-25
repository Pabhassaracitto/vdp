// Gắn ứng dụng vào một phần tử có sẵn (tách khỏi main.tsx để có thể kiểm thử giao diện không cần trình duyệt thật).

import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'

import { App } from './App'
import { StoreProvider } from './store'

export function mountApp(el: HTMLElement): () => void {
  const root = createRoot(el)
  root.render(
    <StrictMode>
      <StoreProvider>
        <App />
      </StoreProvider>
    </StrictMode>,
  )
  return () => root.unmount()
}
