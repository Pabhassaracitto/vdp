import { useMemo, useState } from 'react'

import type { BhumiGroup, Citta } from '../data/doctrine'
import { BHUMI_LABEL, CITTAS, KIND_LABEL, SUGGESTED_CITTA, VEDANA_LABEL, cittaFactors } from '../data/doctrine'
import { Chip, Pill, cx } from './ui'
import { cittaName, cittaShort } from '../data/names'

interface CittaPickerProps {
  value: string
  onChange: (cittaId: string) => void
  /** Nhãn truy cập cho nhóm nút. */
  label?: string
  /** Gợi ý nhanh theo nhóm tâm (ẩn khi dùng trong đối chiếu để đỡ rối). */
  showSuggestions?: boolean
  className?: string
}

const BHUMI_ORDER: BhumiGroup[] = ['akusala', 'ahetuka', 'sobhana_kamavacara', 'rupavacara', 'arupavacara', 'lokuttara']

const fold = (s: string): string =>
  s
    .toLowerCase()
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .replace(/đ/g, 'd')

export function CittaSummary({ citta, compact }: { citta: Citta; compact?: boolean }) {
  const f = cittaFactors(citta)
  return (
    <div className="min-w-0">
      <div className="flex flex-wrap items-center gap-1.5">
        <Pill tone={citta.bhumi === 'akusala' ? 'bad' : citta.bhumi === 'ahetuka' ? 'neutral' : 'good'}>{BHUMI_LABEL[citta.bhumi].vi}</Pill>
        <Pill>{citta.bhumi === 'sobhana_kamavacara' || citta.bhumi === 'rupavacara' ? (citta.kind === 'kusala' ? 'Thiện' : citta.kind === 'vipaka' ? 'Quả' : 'Duy tác') : KIND_LABEL[citta.kind]}</Pill>
        <Pill>{VEDANA_LABEL[citta.vedana].vi}</Pill>
      </div>
      <h3 className={cx('mt-1.5 font-semibold leading-snug', compact ? 'text-base' : 'text-xl')}>{cittaName(citta.vi)}</h3>
      <p className="pali text-sm" lang="pi">{citta.pali}</p>
      <p className="num mt-1 text-sm text-muted">
        <strong className="text-ink">{f.fixed}</strong> tâm sở cố định
        {f.sometimes.length > 0 ? (
          <>
            {' '}· <strong className="text-ink">{f.sometimes.length}</strong> tâm sở bất định
          </>
        ) : null}
      </p>
    </div>
  )
}

export function CittaPicker({ value, onChange, label = 'Chọn tâm', showSuggestions = true, className }: CittaPickerProps) {
  const [open, setOpen] = useState(false)
  const [query, setQuery] = useState('')
  const [bhumi, setBhumi] = useState<BhumiGroup | 'all'>('all')

  const results = useMemo(() => {
    const q = fold(query.trim())
    return CITTAS.filter((c) => (bhumi === 'all' || c.bhumi === bhumi) && (q === '' || fold(`${c.vi} ${cittaName(c.vi)} ${c.pali} ${c.id}`).includes(q)))
  }, [query, bhumi])

  const suggestions = useMemo(() => SUGGESTED_CITTA, [])

  return (
    <div className={className}>
      {showSuggestions ? (
        <div className="space-y-2">
          <div role="group" aria-label={`${label}: tâm tiêu biểu`} className="space-y-2">
            {suggestions.map((group) => (
              <div key={group.label} className="flex flex-wrap items-center gap-1.5">
                <span className="mr-1 w-full text-xs font-medium text-muted sm:w-36">
                  {group.label} <span className="font-normal">· {group.hint}</span>
                </span>
                {group.ids.map((id) => {
                  const c = CITTAS.find((x) => x.id === id)
                  if (!c) return null
                  const short = cittaShort(c.vi).replace(/ Duy Tác /g, ' duy tác ').replace(/^./, (m) => m.toUpperCase())
                  return (
                    <Chip key={id} active={value === id} onClick={() => onChange(id)} title={cittaName(c.vi)} className="max-w-full !text-left">
                      <span className="truncate">{short}</span>
                    </Chip>
                  )
                })}
              </div>
            ))}
          </div>
        </div>
      ) : null}

      <button
        type="button"
        onClick={() => setOpen((o) => !o)}
        aria-expanded={open}
        className={cx('mt-2 inline-flex min-h-10 items-center gap-1.5 rounded-xl px-2 text-sm font-medium text-teal hover:bg-teal-soft', !showSuggestions && 'mt-0')}
      >
        <svg aria-hidden width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round"><circle cx="11" cy="11" r="7" /><path d="m20 20-3.5-3.5" /></svg>
        {open ? 'Đóng danh sách 121 tâm' : 'Tìm trong 121 tâm'}
      </button>

      {open ? (
        <div className="mt-2 rounded-2xl border border-line bg-sunken/60 p-3">
          <label className="block">
            <span className="sr-only">Tìm tâm theo tên Việt, tên Pāli hoặc mã số</span>
            <input
              type="search"
              value={query}
              onChange={(e) => setQuery(e.target.value)}
              placeholder="Gõ “sân”, “somanassa”, “009”…"
              className="min-h-11 w-full rounded-xl border border-line-strong bg-surface px-3 text-sm outline-none placeholder:text-faint focus:border-teal"
            />
          </label>
          <div role="group" aria-label="Lọc theo nhóm tâm" className="mt-2 flex flex-wrap gap-1.5">
            <Chip active={bhumi === 'all'} onClick={() => setBhumi('all')}>Tất cả · 121</Chip>
            {BHUMI_ORDER.map((g) => (
              <Chip key={g} active={bhumi === g} onClick={() => setBhumi(g)}>
                {BHUMI_LABEL[g].vi} · {CITTAS.filter((c) => c.bhumi === g).length}
              </Chip>
            ))}
          </div>
          <ul className="mt-2 max-h-72 space-y-1 overflow-y-auto pr-1" aria-label="Kết quả tìm tâm">
            {results.length === 0 ? <li className="px-1 py-2 text-sm text-muted">Không có tâm nào khớp “{query}”.</li> : null}
            {results.map((c) => {
              const f = cittaFactors(c)
              return (
                <li key={c.id}>
                  <button
                    type="button"
                    aria-pressed={value === c.id}
                    onClick={() => {
                      onChange(c.id)
                      setOpen(false)
                    }}
                    className={cx(
                      'flex min-h-11 w-full items-center gap-3 rounded-xl border px-3 py-1.5 text-left text-sm transition-colors',
                      value === c.id ? 'border-teal bg-teal-soft' : 'border-transparent bg-surface hover:border-line-strong',
                    )}
                  >
                    <span className="num w-8 shrink-0 text-xs text-faint">{c.id}</span>
                    <span className="min-w-0 flex-1">
                      <span className="block truncate font-medium">{cittaName(c.vi)}</span>
                      <span className="pali block truncate text-xs" lang="pi">{c.pali}</span>
                    </span>
                    <span className="num shrink-0 text-xs text-muted">{f.fixed}{f.sometimes.length > 0 ? `+${f.sometimes.length}` : ''}</span>
                  </button>
                </li>
              )
            })}
          </ul>
        </div>
      ) : null}
    </div>
  )
}
