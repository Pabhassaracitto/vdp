// Công thức cộng dồn từng lớp: "7 Biến hành + 6 Biệt cảnh + 4 Si phần + 2 Tham phần = 19".
// Bấm vào một lớp để làm nổi đúng các ô thuộc lớp đó trên bản đồ 52 tâm sở.

import { useState } from 'react'

import type { CittaFormula } from '../data/doctrine'
import { actualFactorCount, getCetasika } from '../data/doctrine'
import type { RawCitta } from '../data/raw-types'
import { factorName } from '../data/names'
import { LAYER_STYLE, Pill, cx } from './ui'

interface FormulaBarProps {
  citta: RawCitta
  formula: CittaFormula
  /** Lớp đang được nhấn (tô đậm trên bản đồ). */
  activeLayer?: string | null
  onLayer?: (key: string | null) => void
}

export function FormulaBar({ citta, formula, activeLayer, onLayer }: FormulaBarProps) {
  const [open, setOpen] = useState(false)
  const actual = actualFactorCount(citta)
  const exactlyOne = formula.rule?.exactlyOne ?? false

  return (
    <div>
      <div className="flex flex-wrap items-center gap-x-1.5 gap-y-2" role="list" aria-label="Công thức cộng dồn các lớp tâm sở">
        {formula.terms.map((term, i) => {
          const s = LAYER_STYLE[term.key]
          const active = activeLayer === term.key
          return (
            <span key={term.key} role="listitem" className="inline-flex items-center gap-1.5">
              {i > 0 ? <span aria-hidden className="text-faint">+</span> : null}
              <button
                type="button"
                aria-pressed={active}
                onClick={() => onLayer?.(active ? null : term.key)}
                title={term.explanation}
                className={cx(
                  'num inline-flex min-h-9 items-center gap-1.5 rounded-full border px-3 py-1 text-sm font-medium transition-colors',
                  s.bg,
                  s.text,
                  s.border,
                  active ? 'ring-2 ring-current ring-offset-1 ring-offset-surface' : 'hover:border-current',
                )}
              >
                <span aria-hidden className={cx('size-2 rounded-full', s.dot)} />
                {term.label}
              </button>
            </span>
          )
        })}
        <span aria-hidden className="text-faint">=</span>
        <span className="num inline-flex min-h-9 items-center rounded-full bg-ink px-3 py-1 text-sm font-semibold text-paper">{formula.fixedTotal} cố định</span>
        {formula.optional.length > 0 ? (
          <>
            <span aria-hidden className="text-faint">+</span>
            <span className="num inline-flex min-h-9 items-center rounded-full border-2 border-dashed border-line-strong bg-surface px-3 py-1 text-sm font-medium text-muted">
              {exactlyOne ? '1 trong ' : '0–'}
              {formula.optional.length} bất định
            </span>
          </>
        ) : null}
      </div>

      {formula.optional.length > 0 ? (
        <p className="mt-2 text-sm text-muted">
          <strong className="text-ink">{exactlyOne ? `Thực có ${actual} tâm sở mỗi sát-na.` : `Tối đa ${actual} tâm sở khi các tâm sở bất định cùng sanh.`}</strong>{' '}
          {formula.optional.map((c, i) => (
            <span key={c.id}>
              {i > 0 ? ', ' : ''}
              <span className="font-medium text-ink">{factorName(c.vi)}</span> <span className="pali" lang="pi">{c.pali}</span>
            </span>
          ))}
          {'. '}
          {formula.rule ? formula.rule.vi : null}
        </p>
      ) : null}

      <button
        type="button"
        onClick={() => setOpen((o) => !o)}
        aria-expanded={open}
        className="mt-1.5 inline-flex min-h-9 items-center gap-1 text-sm font-medium text-teal hover:underline"
      >
        <svg aria-hidden width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" className={cx('transition-transform', open && 'rotate-90')}><path d="m9 6 6 6-6 6" /></svg>
        {open ? 'Ẩn cách cộng' : 'Xem cách cộng từng lớp'}
      </button>
      {open ? (
        <ol className="mt-1 space-y-1.5 text-sm">
          {formula.terms.map((term) => {
            const s = LAYER_STYLE[term.key]
            return (
              <li key={term.key} className="flex gap-2.5">
                <span aria-hidden className={cx('mt-1.5 size-2.5 shrink-0 rounded-full', s.dot)} />
                <div className="min-w-0">
                  <span className="font-medium">{term.label}</span> <span className="pali text-muted" lang="pi">{term.pali}</span>
                  <span className="text-muted"> — {term.explanation}</span>
                  <div className="mt-0.5 flex flex-wrap gap-1">
                    {term.ids.map((id) => {
                      const c = getCetasika(id)
                      return <Pill key={id}>{factorName(c.vi)}</Pill>
                    })}
                  </div>
                </div>
              </li>
            )
          })}
          {formula.optional.length > 0 ? (
            <li className="flex gap-2.5">
              <span aria-hidden className="mt-1.5 size-2.5 shrink-0 rounded-full border-2 border-dashed border-line-strong" />
              <div className="min-w-0">
                <span className="font-medium">Bất định ({formula.optional.length})</span> <span className="text-muted">— sanh tuỳ duyên, không tính vào phần cố định.</span>
              </div>
            </li>
          ) : null}
        </ol>
      ) : null}
    </div>
  )
}
