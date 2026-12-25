// Ngăn kéo 52 tâm sở của sát-na đang chọn — ba độ cao: Thu gọn / Nửa màn / Mở rộng.
// Ở cả ba độ cao, bản đồ 52 ô giữ nguyên vị trí; "Thu gọn" chỉ thu nhỏ ô lại.

import { useEffect, useRef, useState } from 'react'

import { Card, Pill, cx } from '../../components/ui'
import type { CellMark } from '../../components/CetasikaCell'
import { CetasikaMap } from '../../components/CetasikaMap'
import { CetasikaDetail } from '../../components/DetailPanels'
import { assocOf, getCetasika } from '../../data/doctrine'
import type { Moment, MomentDiff } from '../../data/vithi'
import { ROLE_INFO } from '../../data/vithi'
import { cittaName, factorInline } from '../../data/names'

export type DrawerHeight = 'compact' | 'half' | 'full'

export const DRAWER_HEIGHT_LABEL: Record<DrawerHeight, string> = { compact: 'Thu gọn', half: 'Nửa màn', full: 'Mở rộng' }
const DRAWER_HEIGHT: Record<DrawerHeight, string> = { compact: 'max-h-[13rem]', half: 'max-h-[26rem]', full: 'max-h-[46rem]' }

interface FactorDrawerProps {
  current: Moment
  prev: Moment | undefined
  diff: MomentDiff
  /** Sát-na Đổng lực #1 của lộ — mốc so sánh "tâm sở nào mới sanh". */
  javana: Moment
  compare: boolean
  onCompare: (v: boolean) => void
  height: DrawerHeight
  onHeight: (h: DrawerHeight) => void
  highlight: 'transition' | 'prev'
  onHighlight: (h: 'transition' | 'prev') => void
  reducedMotion: boolean
}

export function FactorDrawer({ current, prev, diff, javana, compare, onCompare, height, onHeight, highlight, onHighlight, reducedMotion }: FactorDrawerProps) {
  const [selected, setSelected] = useState<string | null>(null)
  const body = useRef<HTMLDivElement>(null)

  // Đổi sát-na thì đóng chi tiết cũ để khỏi nhầm với tâm sở của sát-na mới.
  useEffect(() => {
    setSelected(null)
  }, [current.index, current.citta.id])

  const showDiff = compare && prev !== undefined
  const base = showDiff ? diff : { added: [...javana.citta.always], removed: [] as string[], dimmed: [] as string[], kept: [] as string[] }
  const mode: 'moment' | 'diff' | 'javana' = showDiff ? 'diff' : compare ? 'javana' : 'moment'

  const added = new Set(base.added)
  const removed = new Set(base.removed)
  const dimmed = new Set(base.dimmed)
  const curAlways = new Set(current.citta.always)
  const curSometimes = new Set(current.citta.sometimes)

  const markOf = (id: string): CellMark => {
    if (mode === 'diff') {
      if (added.has(id)) return 'added'
      if (removed.has(id)) return 'removed'
      if (dimmed.has(id)) return 'sometimes'
      if (curAlways.has(id)) return 'always'
      if (curSometimes.has(id)) return 'sometimes'
      return 'never'
    }
    if (mode === 'javana') return added.has(id) ? 'added' : 'never'
    if (curAlways.has(id)) return 'always'
    if (curSometimes.has(id)) return 'sometimes'
    return 'never'
  }

  const badgeOf = (id: string) => {
    if (mode === 'diff') {
      if (added.has(id)) return <span className="text-good">+</span>
      if (removed.has(id)) return <span className="text-bad">−</span>
      return null
    }
    if (mode === 'javana' && added.has(id)) return <span className="text-good">+</span>
    return null
  }

  const kym = prev ? `${prev.label} (${prev.citta.always.length} cố định)` : ''
  const j1 = `${javana.label} (${javana.citta.always.length} cố định)`

  return (
    <Card className="overflow-hidden">
      <div className="border-b border-line px-4 py-3">
        <div className="flex flex-wrap items-start justify-between gap-3">
          <div className="min-w-0">
            <div className="flex flex-wrap items-center gap-1.5">
              <Pill tone="teal">Sát-na {current.index}</Pill>
              <Pill>{ROLE_INFO[current.role].group === 'javana' ? 'Tạo nghiệp' : current.isGuest ? 'Tâm khách' : 'Hộ kiếp'}</Pill>
              {current.role === 'javana' ? <Pill tone={current.citta.kind === 'akusala' ? 'bad' : 'good'}>{current.citta.always.length} tâm sở cố định</Pill> : <Pill className="num">{current.citta.always.length} tâm sở cố định</Pill>}
              {current.citta.sometimes.length > 0 ? <Pill tone="warn" className="num">{current.citta.sometimes.length} bất định</Pill> : null}
            </div>
            <h3 className="mt-1 text-lg font-semibold leading-snug">
              {current.label} <span className="font-normal text-muted">·</span> <span className="text-base font-medium">{cittaName(current.citta.vi)}</span>
            </h3>
            <p className="text-xs text-muted">
              <span className="pali" lang="pi">{current.labelPali} · {current.citta.pali}</span> — {ROLE_INFO[current.role].desc}
            </p>
          </div>
          <div role="group" aria-label="Độ cao ngăn kéo" className="inline-grid grid-cols-3 gap-0.5 rounded-xl border border-line bg-sunken p-0.5 text-xs font-medium">
            {(['compact', 'half', 'full'] as DrawerHeight[]).map((h) => (
              <button
                key={h}
                type="button"
                aria-pressed={height === h}
                onClick={() => {
                  onHeight(h)
                  body.current?.scrollTo({ top: 0 })
                }}
                className={cx('min-h-9 rounded-lg px-2.5 transition-colors', height === h ? 'bg-surface text-ink shadow-card' : 'text-muted hover:text-ink')}
              >
                {DRAWER_HEIGHT_LABEL[h]}
              </button>
            ))}
          </div>
        </div>

        <div className="mt-3 flex flex-wrap items-center gap-2">
          <button
            type="button"
            role="switch"
            aria-checked={compare}
            onClick={() => onCompare(!compare)}
            className={cx(
              'inline-flex min-h-10 items-center gap-2 rounded-full border px-3 text-sm font-medium transition-colors',
              compare ? 'border-teal bg-teal text-white' : 'border-line-strong bg-surface text-ink hover:bg-sunken',
            )}
          >
            <span aria-hidden className={cx('relative inline-block h-4 w-7 rounded-full transition-colors', compare ? 'bg-white/40' : 'bg-line-strong')}>
              <span className={cx('absolute top-0.5 size-3 rounded-full bg-white transition-all', compare ? 'left-3.5' : 'left-0.5')} />
            </span>
            So sánh với sát-na trước
          </button>
          {compare && current.role === 'javana' && current.occurrence === 1 ? (
            <div role="group" aria-label="Đối chiếu với" className="inline-flex gap-1">
              <button type="button" aria-pressed={highlight === 'prev'} onClick={() => onHighlight('prev')} className={cx('min-h-9 rounded-full border px-3 text-xs font-medium', highlight === 'prev' ? 'border-teal bg-teal-soft text-teal' : 'border-line-strong text-muted hover:bg-sunken')}>
                Ngay sát-na trước
              </button>
              <button type="button" aria-pressed={highlight === 'transition'} onClick={() => onHighlight('transition')} className={cx('min-h-9 rounded-full border px-3 text-xs font-medium', highlight === 'transition' ? 'border-teal bg-teal-soft text-teal' : 'border-line-strong text-muted hover:bg-sunken')}>
                Ý môn khai ý → Đổng lực #1
              </button>
            </div>
          ) : null}
          {height === 'compact' ? <span className="text-xs text-muted">Cuộn trong ngăn hoặc chọn “Nửa màn” để xem đủ 52 ô.</span> : null}
        </div>

        {mode === 'diff' && prev ? (
          <DiffSummary prevLabel={kym} nextLabel={`${current.label} (${current.citta.always.length} cố định)`} diff={diff} prevSometimes={prev.citta.sometimes} nextSometimes={current.citta.sometimes} />
        ) : null}
        {mode === 'javana' ? <TransitionSummary javanaLabel={j1} javana={javana} prev={prev} /> : null}
      </div>

      <div ref={body} className={cx('overflow-y-auto overscroll-contain px-4 py-3 transition-[max-height] duration-200', DRAWER_HEIGHT[height])}>
        <div className={cx(height === 'compact' && 'vithi-compact', !reducedMotion && 'animate-[fade-in_160ms_ease-out]')} key={`${current.index}-${mode}`}>
          <CetasikaMap markOf={markOf} badgeOf={badgeOf} selectedId={selected} onSelect={(id) => setSelected((s) => (s === id ? null : id))} dense={height === 'compact'} label="52 tâm sở của sát-na đang chọn" />
          {selected ? (
            <div className="mt-3 rounded-2xl border border-teal/40 bg-surface p-3" role="region" aria-label="Chi tiết tâm sở">
              <div className="mb-2 flex justify-end">
                <button type="button" onClick={() => setSelected(null)} className="min-h-9 text-sm font-medium text-teal hover:underline">Đóng</button>
              </div>
              <CetasikaDetail
                cetasika={getCetasika(selected)}
                state={mode === 'moment' ? assocOf(current.citta, selected) : undefined}
                note={current.citta.notes[selected]}
              />
            </div>
          ) : null}
          {height === 'full' ? (
            <p className="mt-3 text-xs text-muted">
              Bấm một ô để mở Tứ tướng. {mode === 'moment' ? 'Viền liền: cố định · viền nét đứt: bất định · ô mờ: không liên quan — vị trí 52 ô không bao giờ đổi.' : ''}
            </p>
          ) : null}
        </div>
      </div>
    </Card>
  )
}

function DiffSummary({ prevLabel, nextLabel, diff, prevSometimes, nextSometimes }: { prevLabel: string; nextLabel: string; diff: MomentDiff; prevSometimes: readonly string[]; nextSometimes: readonly string[] }) {
  const name = (id: string): string => factorInline(getCetasika(id).vi)
  return (
    <div className="mt-3 rounded-xl bg-sunken/70 px-3 py-2 text-sm" role="status" aria-live="polite">
      <p className="font-medium">
        {prevLabel} → {nextLabel}
      </p>
      <ul className="mt-1 grid gap-0.5 text-muted sm:grid-cols-2">
        <li>
          <span className="font-semibold text-good">+ {diff.added.length} mới sanh:</span> {diff.added.length ? diff.added.map(name).join(', ') : 'không có'}
        </li>
        <li>
          <span className="font-semibold text-bad">− {diff.removed.length} không còn:</span> {diff.removed.length ? diff.removed.map(name).join(', ') : 'không có'}
        </li>
        <li>
          <span className="font-semibold text-ink">= {diff.kept.length} giữ nguyên</span> (cố định ở cả hai sát-na)
        </li>
        {diff.dimmed.length > 0 ? (
          <li>
            <span className="font-semibold text-warn">◌ {diff.dimmed.length} bất định:</span> {diff.dimmed.map(name).join(', ')} — có thể còn sanh hoặc không
          </li>
        ) : null}
      </ul>
      {prevSometimes.length > 0 || nextSometimes.length > 0 ? (
        <p className="mt-1 text-xs text-muted">
          Viền nét đứt: tâm sở bất định ({[...new Set([...prevSometimes, ...nextSometimes])].map(name).join(', ')}) — chỉ sanh khi đủ duyên.
        </p>
      ) : null}
    </div>
  )
}

function TransitionSummary({ javanaLabel, javana, prev }: { javanaLabel: string; javana: Moment; prev: Moment | undefined }) {
  const added = javana.citta.always
  const kymFixed = new Set(prev?.citta.always ?? [])
  const kept = added.filter((id) => kymFixed.has(id))
  const fresh = added.filter((id) => !kymFixed.has(id))
  const isAkusala = javana.citta.kind === 'akusala'
  return (
    <div className="mt-3 rounded-xl bg-sunken/70 px-3 py-2 text-sm" role="status" aria-live="polite">
      <p className="font-medium">
        {prev ? `${prev.label} (${prev.citta.always.length} cố định) → ` : ''}
        {javanaLabel}
      </p>
      <p className="mt-1 text-muted">
        <span className="font-semibold text-good">+ {fresh.length} tâm sở mới sanh:</span> {fresh.map((id) => factorInline(getCetasika(id).vi)).join(', ')}
      </p>
      <p className="text-muted">
        <span className="font-semibold text-ink">= {kept.length} giữ nguyên từ sát-na trước:</span> {kept.map((id) => factorInline(getCetasika(id).vi)).join(', ')}.
        {isAkusala
          ? ' Tâm bất thiện nào cũng có đủ 4 Si phần: Si, vô tàm, vô quý, phóng dật.'
          : ' Tâm sở tịnh hảo khởi lên cùng lúc — thiện và bất thiện không thể cùng sanh trong một sát-na.'}
      </p>
    </div>
  )
}
