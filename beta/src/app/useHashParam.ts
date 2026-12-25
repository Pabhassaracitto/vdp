import { useEffect } from 'react'

/** Gọi lại khi hash thay đổi và trỏ tới đúng tab này, dùng để nhận liên kết chéo giữa các màn. */
export function useOnHash(prefix: string, handler: (params: URLSearchParams) => void): void {
  useEffect(() => {
    const onHash = () => {
      if (window.location.hash.indexOf(prefix) === 0) handler(new URLSearchParams(window.location.hash.slice(window.location.hash.indexOf('?') + 1)))
    }
    window.addEventListener('hashchange', onHash)
    return () => window.removeEventListener('hashchange', onHash)
  }, [prefix, handler])
}

/** Ghi mục đang xem vào hash (không thêm lịch sử trình duyệt) để có thể chia sẻ liên kết. */
export function replaceHash(hash: string): void {
  if (window.location.hash !== hash) window.history.replaceState(null, '', hash)
}
