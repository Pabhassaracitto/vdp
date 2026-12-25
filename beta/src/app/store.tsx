// Trạng thái dùng chung: tuỳ chọn giao diện + tiến độ quiz, lưu ở localStorage.
// Không có backend — mọi thứ nằm trong trình duyệt của người học.

import { createContext, useCallback, useContext, useEffect, useMemo, useState } from 'react'
import type { ReactNode } from 'react'

export type TabId = 'board' | 'vithi' | 'compare' | 'quiz'

export const TABS: { id: TabId; label: string; short: string }[] = [
  { id: 'board', label: 'Bảng Nêu', short: 'Bảng Nêu' },
  { id: 'vithi', label: 'Lộ Trình Tâm', short: 'Lộ trình' },
  { id: 'compare', label: 'Đối Chiếu', short: 'Đối chiếu' },
  { id: 'quiz', label: 'Luyện Phản Xạ', short: 'Luyện tập' },
]

export interface QuizStat {
  seen: number
  correct: number
  /** Lần trả lời gần nhất có đúng không. */
  lastCorrect: boolean
  at: number
}

export interface QuizRun {
  at: number
  total: number
  correct: number
  topics: string[]
}

export interface Settings {
  /** null = theo hệ điều hành. */
  reducedMotion: boolean | null
  /** Cỡ chữ cơ sở: 1 = thường, 1.125 = lớn, 1.25 = rất lớn. */
  fontScale: 1 | 1.125 | 1.25
}

export interface Progress {
  stats: Record<string, QuizStat>
  runs: QuizRun[]
}

interface Store {
  tab: TabId
  goTo: (tab: TabId, hash?: string) => void
  settings: Settings
  setSettings: (patch: Partial<Settings>) => void
  /** Đang giảm chuyển động hiệu lực (đã tính cả thiết lập hệ điều hành). */
  reducedMotion: boolean
  progress: Progress
  recordAnswer: (questionId: string, correct: boolean) => void
  recordRun: (run: Omit<QuizRun, 'at'>) => void
  resetProgress: () => void
}

const SETTINGS_KEY = 'vdp-beta:settings:v1'
const PROGRESS_KEY = 'vdp-beta:progress:v1'

const DEFAULT_SETTINGS: Settings = { reducedMotion: null, fontScale: 1 }
const EMPTY_PROGRESS: Progress = { stats: {}, runs: [] }

function readJson<T>(key: string, fallback: T): T {
  try {
    const raw = window.localStorage.getItem(key)
    if (!raw) return fallback
    const parsed: unknown = JSON.parse(raw)
    if (typeof parsed !== 'object' || parsed === null) return fallback
    return { ...fallback, ...(parsed as T) }
  } catch {
    return fallback
  }
}

function writeJson(key: string, value: unknown): void {
  try {
    window.localStorage.setItem(key, JSON.stringify(value))
  } catch {
    // Chế độ riêng tư hoặc hết dung lượng: app vẫn chạy, chỉ không nhớ.
  }
}

const StoreContext = createContext<Store | null>(null)

function tabFromHash(): TabId {
  const h = window.location.hash.replace(/^#\/?/, '').split(/[/?]/)[0]
  return TABS.some((t) => t.id === h) ? (h as TabId) : 'board'
}

export function StoreProvider({ children }: { children: ReactNode }) {
  const [tab, setTab] = useState<TabId>(() => tabFromHash())
  const [settings, setSettingsState] = useState<Settings>(() => readJson(SETTINGS_KEY, DEFAULT_SETTINGS))
  const [progress, setProgress] = useState<Progress>(() => readJson(PROGRESS_KEY, EMPTY_PROGRESS))
  const [systemReduced, setSystemReduced] = useState<boolean>(
    () => typeof window.matchMedia === 'function' && window.matchMedia('(prefers-reduced-motion: reduce)').matches,
  )

  useEffect(() => {
    if (typeof window.matchMedia !== 'function') return
    const mq = window.matchMedia('(prefers-reduced-motion: reduce)')
    const onChange = (e: MediaQueryListEvent) => setSystemReduced(e.matches)
    mq.addEventListener('change', onChange)
    return () => mq.removeEventListener('change', onChange)
  }, [])

  useEffect(() => {
    const onHash = () => setTab(tabFromHash())
    window.addEventListener('hashchange', onHash)
    return () => window.removeEventListener('hashchange', onHash)
  }, [])

  const reducedMotion = settings.reducedMotion ?? systemReduced

  useEffect(() => {
    const root = document.documentElement
    root.dataset.reducedMotion = String(reducedMotion)
    root.style.fontSize = `${Math.round(16 * settings.fontScale)}px`
  }, [reducedMotion, settings.fontScale])

  useEffect(() => writeJson(SETTINGS_KEY, settings), [settings])
  useEffect(() => writeJson(PROGRESS_KEY, progress), [progress])

  const goTo = useCallback((next: TabId, hash?: string) => {
    setTab(next)
    window.location.hash = hash ?? `#/${next}`
    window.scrollTo({ top: 0, behavior: 'auto' })
  }, [])

  const setSettings = useCallback((patch: Partial<Settings>) => {
    setSettingsState((s) => ({ ...s, ...patch }))
  }, [])

  const recordAnswer = useCallback((questionId: string, correct: boolean) => {
    setProgress((p) => {
      const prev = p.stats[questionId]
      return {
        ...p,
        stats: {
          ...p.stats,
          [questionId]: {
            seen: (prev?.seen ?? 0) + 1,
            correct: (prev?.correct ?? 0) + (correct ? 1 : 0),
            lastCorrect: correct,
            at: Date.now(),
          },
        },
      }
    })
  }, [])

  const recordRun = useCallback((run: Omit<QuizRun, 'at'>) => {
    setProgress((p) => ({ ...p, runs: [{ ...run, at: Date.now() }, ...p.runs].slice(0, 30) }))
  }, [])

  const resetProgress = useCallback(() => setProgress(EMPTY_PROGRESS), [])

  const value = useMemo<Store>(
    () => ({ tab, goTo, settings, setSettings, reducedMotion, progress, recordAnswer, recordRun, resetProgress }),
    [tab, goTo, settings, setSettings, reducedMotion, progress, recordAnswer, recordRun, resetProgress],
  )

  return <StoreContext.Provider value={value}>{children}</StoreContext.Provider>
}

export function useStore(): Store {
  const ctx = useContext(StoreContext)
  if (!ctx) throw new Error('useStore phải nằm trong StoreProvider')
  return ctx
}

/** Đọc tham số từ hash hiện tại, ví dụ #/board?citta=009. */
export function readHashParams(): URLSearchParams {
  const hash = window.location.hash.replace(/^#\/?/, '')
  const q = hash.indexOf('?')
  return new URLSearchParams(q >= 0 ? hash.slice(q + 1) : '')
}
