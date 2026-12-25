// Dựng ứng dụng trong jsdom (không có trình duyệt thật) để kiểm thử nhanh các luồng tương tác chính.
// Dùng cho `npm run test:ui`; không nằm trong bản build.

import { JSDOM } from 'jsdom'

type Listener = (event: unknown) => void

export interface Harness {
  window: Window & typeof globalThis
  document: Document
  mount: () => Promise<void>
  unmount: () => void
  settle: (ms?: number) => Promise<void>
  text: () => string
  buttons: () => HTMLButtonElement[]
  button: (match: string | RegExp) => HTMLButtonElement | undefined
  click: (match: string | RegExp) => Promise<boolean>
  clickEl: (el: Element | null | undefined) => Promise<void>
  setValue: (el: HTMLInputElement | HTMLSelectElement, value: string) => Promise<void>
  input: (el: HTMLInputElement, value: string) => Promise<void>
  fireHashChange: (hash: string) => Promise<void>
}

/** jsdom chưa có matchMedia, scrollTo, ResizeObserver… — thêm phần tối thiểu mà giao diện cần. */
function installStubs(window: Window & typeof globalThis) {
  if (typeof window.matchMedia !== 'function') {
    Object.defineProperty(window, 'matchMedia', {
      configurable: true,
      writable: true,
      value: (query: string) => {
        const listeners = new Set<Listener>()
        return {
          matches: false,
          media: query,
          onchange: null,
          addEventListener: (_type: string, fn: Listener) => listeners.add(fn),
          removeEventListener: (_type: string, fn: Listener) => listeners.delete(fn),
          addListener: (fn: Listener) => listeners.add(fn),
          removeListener: (fn: Listener) => listeners.delete(fn),
          dispatchEvent: () => false,
        }
      },
    })
  }
  window.scrollTo = () => {}
  ;(window.HTMLElement.prototype as unknown as { scrollTo: () => void }).scrollTo = () => {}
  ;(window.HTMLElement.prototype as unknown as { scrollIntoView: () => void }).scrollIntoView = () => {}
  if (typeof window.ResizeObserver !== 'function') {
    ;(window as unknown as { ResizeObserver: unknown }).ResizeObserver = class {
      observe() {}
      unobserve() {}
      disconnect() {}
    }
  }
  if (typeof window.requestAnimationFrame !== 'function') {
    window.requestAnimationFrame = (cb: FrameRequestCallback) => window.setTimeout(() => cb(Date.now()), 0)
    window.cancelAnimationFrame = (id: number) => window.clearTimeout(id)
  }
}

export async function createDom(options: { url?: string; hash?: string; storage?: Record<string, string> } = {}): Promise<Harness> {
  const dom = new JSDOM('<!doctype html><html lang="vi"><body><div id="root"></div></body></html>', {
    url: (options.url ?? 'http://localhost/') + (options.hash ?? ''),
    pretendToBeVisual: true,
  })
  const window = dom.window as unknown as Window & typeof globalThis
  installStubs(window)

  // Biến toàn cục mà React và giao diện dùng tới. `navigator` chỉ đọc được nên phải định nghĩa lại.
  const g = globalThis as unknown as Record<string, unknown>
  for (const key of ['window', 'document', 'HTMLElement', 'HTMLInputElement', 'HTMLSelectElement', 'HTMLButtonElement', 'Element', 'Node', 'Event', 'MouseEvent', 'KeyboardEvent', 'CustomEvent', 'MutationObserver', 'getComputedStyle', 'localStorage', 'history', 'location', 'SVGElement', 'DocumentFragment']) {
    g[key] = (window as unknown as Record<string, unknown>)[key]
  }
  Object.defineProperty(g, 'navigator', { configurable: true, value: window.navigator })
  g.IS_REACT_ACT_ENVIRONMENT = false

  window.localStorage.clear()
  for (const [k, v] of Object.entries(options.storage ?? {})) window.localStorage.setItem(k, v)

  const proto = window.HTMLElement.prototype as unknown as { showModal?: () => void; close?: () => void }
  if (typeof proto.showModal !== 'function') proto.showModal = () => {}
  if (typeof proto.close !== 'function') proto.close = () => {}

  const root = window.document.getElementById('root') as HTMLElement
  const settle = (ms = 25) => new Promise<void>((resolve) => setTimeout(resolve, ms))
  const text = () => (root.textContent ?? '').replace(/\s+/g, ' ').trim()
  const label = (el: Element) => ((el.textContent ?? '') + ' ' + (el.getAttribute('aria-label') ?? '') + ' ' + (el.getAttribute('title') ?? '')).replace(/\s+/g, ' ').trim()
  const buttons = () => Array.from(root.querySelectorAll('button'))
  const button = (match: string | RegExp) => {
    const test = (s: string) => (typeof match === 'string' ? s.includes(match) : match.test(s))
    return buttons().find((b) => test(label(b)))
  }
  const clickEl = async (el: Element | null | undefined) => {
    if (!el) throw new Error('Không tìm thấy phần tử để bấm')
    el.dispatchEvent(new window.MouseEvent('click', { bubbles: true, cancelable: true }))
    await settle()
  }
  const click = async (match: string | RegExp) => {
    const b = button(match)
    if (!b) return false
    await clickEl(b)
    return true
  }
  const setValue = async (el: HTMLInputElement | HTMLSelectElement, value: string) => {
    const proto = el instanceof window.HTMLSelectElement ? window.HTMLSelectElement.prototype : window.HTMLInputElement.prototype
    const setter = Object.getOwnPropertyDescriptor(proto, 'value')?.set
    setter?.call(el, value)
    el.dispatchEvent(new window.Event('input', { bubbles: true }))
    el.dispatchEvent(new window.Event('change', { bubbles: true }))
    await settle()
  }
  const input = async (el: HTMLInputElement, value: string) => {
    const setter = Object.getOwnPropertyDescriptor(window.HTMLInputElement.prototype, 'value')?.set
    setter?.call(el, value)
    el.dispatchEvent(new window.Event('input', { bubbles: true }))
    await settle()
  }
  const fireHashChange = async (hash: string) => {
    window.location.hash = hash
    window.dispatchEvent(new window.Event('hashchange'))
    await settle()
  }

  let dispose: (() => void) | undefined
  return {
    window,
    document: window.document,
    mount: async () => {
      const { mountApp } = await import('../app/mount')
      dispose = mountApp(root)
      await settle(60)
    },
    unmount: () => {
      dispose?.()
      dom.window.close()
    },
    settle,
    text,
    buttons,
    button,
    click,
    clickEl,
    setValue,
    input,
    fireHashChange,
  }
}
