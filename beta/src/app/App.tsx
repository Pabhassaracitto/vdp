import { useEffect, useState } from 'react'

import { TABS, useStore } from './store'
import type { TabId } from './store'
import { cx } from '../components/ui'
import { BoardTab } from '../features/board/BoardTab'
import { VithiTab } from '../features/vithi/VithiTab'
import { CompareTab } from '../features/compare/CompareTab'
import { QuizTab } from '../features/quiz/QuizTab'
import { AssociationLab } from '../features/lab/AssociationLab'
import { AboutDialog } from './AboutDialog'
import { isLabHash } from './labRoute'

function MotionToggle() {
  const { settings, setSettings, reducedMotion } = useStore()
  const mode = settings.reducedMotion
  const label = reducedMotion ? 'Đang giảm chuyển động' : 'Hiệu ứng đầy đủ'
  return (
    <button
      type="button"
      role="switch"
      aria-checked={reducedMotion}
      onClick={() => setSettings({ reducedMotion: !reducedMotion })}
      title="Bật/tắt chế độ giảm hiệu ứng và chuyển động (Reduced Motion)"
      className={cx(
        'inline-flex min-h-9 items-center gap-2 rounded-full border px-3 text-xs font-medium transition-colors',
        reducedMotion ? 'border-teal bg-teal-soft text-teal' : 'border-line-strong bg-surface text-muted hover:bg-sunken',
      )}
    >
      <span aria-hidden className={cx('relative inline-block h-4 w-7 rounded-full transition-colors', reducedMotion ? 'bg-teal' : 'bg-line-strong')}>
        <span className={cx('absolute top-0.5 size-3 rounded-full bg-white transition-all', reducedMotion ? 'left-3.5' : 'left-0.5')} />
      </span>
      <span className="hidden sm:inline">{label}</span>
      <span className="sm:hidden">Giảm hiệu ứng</span>
      {mode === null ? <span className="sr-only"> (đang theo thiết lập hệ điều hành)</span> : null}
    </button>
  )
}

function FontSizeToggle() {
  const { settings, setSettings } = useStore()
  const next = settings.fontScale === 1 ? 1.125 : settings.fontScale === 1.125 ? 1.25 : 1
  return (
    <button
      type="button"
      onClick={() => setSettings({ fontScale: next })}
      title="Đổi cỡ chữ"
      aria-label={`Cỡ chữ hiện tại: ${settings.fontScale === 1 ? 'thường' : settings.fontScale === 1.125 ? 'lớn' : 'rất lớn'}. Bấm để đổi.`}
      className="inline-flex min-h-9 min-w-9 items-center justify-center rounded-full border border-line-strong bg-surface px-2.5 text-xs font-semibold text-muted hover:bg-sunken"
    >
      <span className={settings.fontScale === 1 ? '' : settings.fontScale === 1.125 ? 'text-sm' : 'text-base'}>Aa</span>
    </button>
  )
}

const TAB_PANELS: Record<TabId, { Component: () => React.JSX.Element; hint: string }> = {
  board: { Component: BoardTab, hint: '121 tâm · 52 tâm sở' },
  vithi: { Component: VithiTab, hint: 'Từng sát-na' },
  compare: { Component: CompareTab, hint: 'Thiện vs bất thiện' },
  quiz: { Component: QuizTab, hint: 'Trắc nghiệm ngắn' },
}

export function App() {
  const { tab, goTo } = useStore()
  const [about, setAbout] = useState(false)
  const [labRoute, setLabRoute] = useState(() => isLabHash(window.location.hash))
  const { Component } = TAB_PANELS[tab]

  useEffect(() => {
    const onHash = () => setLabRoute(isLabHash(window.location.hash))
    window.addEventListener('hashchange', onHash)
    return () => window.removeEventListener('hashchange', onHash)
  }, [])

  useEffect(() => {
    const titles: Record<TabId, string> = {
      board: 'Bảng Nêu',
      vithi: 'Lộ Trình Tâm',
      compare: 'Đối Chiếu',
      quiz: 'Luyện Phản Xạ',
    }
    document.title = labRoute
      ? 'Tương ưng pháp · UX Lab — VDP Beta'
      : `${titles[tab]} · VDP Beta — Vi Diệu Pháp tương tác`
  }, [tab, labRoute])

  return (
    <div className="min-h-dvh">
      <a href="#noi-dung" className="sr-only z-50 rounded-lg bg-teal px-3 py-2 text-white focus:not-sr-only focus:fixed focus:left-3 focus:top-3">
        Đến nội dung chính
      </a>

      <header className="sticky top-0 z-30 border-b border-line bg-paper/92 backdrop-blur supports-[backdrop-filter]:bg-paper/80">
        <div className="mx-auto flex max-w-6xl items-center gap-3 px-4 py-2.5">
          <a
            href="#/board"
            onClick={(e) => {
              e.preventDefault()
              goTo('board')
            }}
            className="flex min-w-0 items-center gap-2.5"
          >
            <img src="/favicon.svg" alt="" width={32} height={32} className="size-8 shrink-0" />
            <span className="min-w-0 leading-tight">
              <span className="block truncate text-base font-semibold tracking-tight">VDP Beta</span>
              <span className="block truncate text-xs text-muted">Vi Diệu Pháp tương tác</span>
            </span>
          </a>
          <span className="ml-1 rounded-full bg-saffron-soft px-2 py-0.5 text-[0.6875rem] font-semibold tracking-wide text-saffron">{labRoute ? 'UX LAB' : 'BẢN THỬ'}</span>
          <div className="ml-auto flex items-center gap-2">
            <FontSizeToggle />
            <MotionToggle />
            <button
              type="button"
              onClick={() => setAbout(true)}
              className="inline-flex min-h-9 min-w-9 items-center justify-center rounded-full border border-line-strong bg-surface text-sm font-semibold text-muted hover:bg-sunken"
              aria-label="Giới thiệu và nguồn dữ liệu"
              title="Giới thiệu và nguồn dữ liệu"
            >
              ?
            </button>
          </div>
        </div>

        <nav aria-label="Các phân hệ" className="mx-auto max-w-6xl px-2">
          <div role="tablist" className="grid grid-cols-4 gap-1">
            {TABS.map((t) => {
              const active = !labRoute && t.id === tab
              return (
                <button
                  key={t.id}
                  role="tab"
                  type="button"
                  id={`tab-${t.id}`}
                  aria-selected={active}
                  aria-controls={`panel-${t.id}`}
                  onClick={() => goTo(t.id)}
                  className={cx(
                    'relative flex min-h-11 flex-col items-center justify-center rounded-t-xl px-1 pb-2 pt-1.5 text-center transition-colors sm:flex-row sm:gap-2',
                    active ? 'text-teal' : 'text-muted hover:bg-sunken hover:text-ink',
                  )}
                >
                  <span className="text-sm font-semibold sm:hidden">{t.short}</span>
                  <span className="hidden text-sm font-semibold sm:inline">{t.label}</span>
                  <span className="hidden text-xs text-muted md:inline">· {TAB_PANELS[t.id].hint}</span>
                  <span aria-hidden className={cx('absolute inset-x-3 bottom-0 h-0.5 rounded-full transition-colors', active ? 'bg-teal' : 'bg-transparent')} />
                </button>
              )
            })}
          </div>
        </nav>
      </header>

      <main
        id="noi-dung"
        className="mx-auto max-w-6xl px-3 pb-28 pt-4 sm:px-4 sm:pb-12"
        role={labRoute ? undefined : 'tabpanel'}
        aria-labelledby={labRoute ? undefined : `tab-${tab}`}
      >
        {labRoute ? <AssociationLab /> : <Component />}
      </main>

      <footer className="border-t border-line">
        <div className="mx-auto flex max-w-6xl flex-wrap items-center justify-between gap-2 px-4 py-4 text-xs text-muted">
          <p>
            Bản thử nghiệm của VDP · dữ liệu theo giáo trình Vi Diệu Pháp cơ bản trong repo VDP ·{' '}
            <button type="button" className="font-medium text-teal underline-offset-2 hover:underline" onClick={() => setAbout(true)}>
              nguồn và mức đối chiếu
            </button>
          </p>
          <p>Lưu tiến độ ngay trên trình duyệt này, không cần tài khoản.</p>
        </div>
      </footer>

      {/* Thanh chuyển tab cho màn hình nhỏ */}
      <nav aria-label="Chuyển phân hệ nhanh" className="fixed inset-x-0 bottom-0 z-30 border-t border-line bg-surface/95 pb-[env(safe-area-inset-bottom)] backdrop-blur sm:hidden">
        <div className="grid grid-cols-4">
          {TABS.map((t) => {
            const active = !labRoute && t.id === tab
            return (
              <button
                key={t.id}
                type="button"
                aria-current={active ? 'page' : undefined}
                onClick={() => goTo(t.id)}
                className={cx('flex min-h-14 flex-col items-center justify-center gap-0.5 text-[0.6875rem] font-medium', active ? 'text-teal' : 'text-muted')}
              >
                <TabIcon id={t.id} active={active} />
                {t.short}
              </button>
            )
          })}
        </div>
      </nav>

      {about ? <AboutDialog onClose={() => setAbout(false)} /> : null}
    </div>
  )
}

function TabIcon({ id, active }: { id: TabId; active: boolean }) {
  const common = { width: 22, height: 22, viewBox: '0 0 24 24', fill: 'none', stroke: 'currentColor', strokeWidth: active ? 2.2 : 1.8, strokeLinecap: 'round' as const, strokeLinejoin: 'round' as const, 'aria-hidden': true }
  if (id === 'board') {
    return (
      <svg {...common}>
        <rect x="3" y="3" width="7" height="7" rx="1.5" />
        <rect x="14" y="3" width="7" height="7" rx="1.5" />
        <rect x="3" y="14" width="7" height="7" rx="1.5" />
        <rect x="14" y="14" width="7" height="7" rx="1.5" />
      </svg>
    )
  }
  if (id === 'vithi') {
    return (
      <svg {...common}>
        <path d="M3 12h3l2-5 3 10 3-8 2 3h5" />
      </svg>
    )
  }
  if (id === 'compare') {
    return (
      <svg {...common}>
        <path d="M12 4v16" />
        <rect x="3" y="6" width="6" height="12" rx="1.5" />
        <rect x="15" y="6" width="6" height="12" rx="1.5" />
      </svg>
    )
  }
  return (
    <svg {...common}>
      <circle cx="12" cy="12" r="9" />
      <path d="M9 12l2 2 4-4" />
    </svg>
  )
}
