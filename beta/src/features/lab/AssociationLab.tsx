import { useMemo, useState } from 'react'

import { readHashParams, useStore } from '../../app/store'
import { Card, Pali, Pill, cx } from '../../components/ui'
import { GROUP_STYLE } from '../../components/ui'
import {
  BHUMI_LABEL,
  CITTAS,
  CETASIKAS,
  GROUP_LABEL,
  KIND_LABEL,
  cittaFactors,
  cittasWith,
  getCetasika,
  getCitta,
} from '../../data/doctrine'
import type { AssocState } from '../../data/doctrine'
import { cittaName, factorName } from '../../data/names'

type LabMode = 'cetasika' | 'citta'
type StateFilter = 'all' | 'always' | 'sometimes'

const DEFAULT_CITTA_ID = '055'
const DEFAULT_CETASIKA_ID = 'SAMMAVACA'

const STATE_LABEL: Record<AssocState, string> = {
  always: 'Cố định',
  sometimes: 'Bất định',
  never: 'Không liên quan',
}

const STATE_SYMBOL: Record<AssocState, string> = {
  always: '✦',
  sometimes: '◎',
  never: '✕',
}

const STATE_CLASS: Record<AssocState, string> = {
  always: 'border-good/40 bg-good-bg text-good',
  sometimes: 'border-warn/40 bg-warn-bg text-warn',
  never: 'border-line bg-sunken text-muted',
}

function normalize(value: string): string {
  return value
    .toLocaleLowerCase('vi')
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .replace(/đ/g, 'd')
}

function validCittaId(id: string | null): string {
  return id && CITTAS.some((citta) => citta.id === id) ? id : DEFAULT_CITTA_ID
}

function validCetasikaId(id: string | null): string {
  return id && CETASIKAS.some((cetasika) => cetasika.id === id) ? id : DEFAULT_CETASIKA_ID
}

function matchesQuery(values: readonly string[], query: string): boolean {
  const normalized = normalize(query.trim())
  return normalized.length === 0 || values.some((value) => normalize(value).includes(normalized))
}

function StateBadge({ state }: { state: AssocState }) {
  return (
    <span className={cx('inline-flex shrink-0 items-center gap-1 rounded-full border px-2 py-0.5 text-xs font-medium', STATE_CLASS[state])}>
      <span aria-hidden>{STATE_SYMBOL[state]}</span>
      {STATE_LABEL[state]}
    </span>
  )
}

function SearchField({ id, label, value, onChange, placeholder }: {
  id: string
  label: string
  value: string
  onChange: (value: string) => void
  placeholder: string
}) {
  return (
    <div>
      <label htmlFor={id} className="mb-1 block text-sm font-medium text-ink">{label}</label>
      <input
        id={id}
        type="search"
        value={value}
        onChange={(event) => onChange(event.target.value)}
        placeholder={placeholder}
        className="min-h-12 w-full rounded-xl border border-line-strong bg-surface px-3 text-base text-ink outline-none placeholder:text-muted focus:border-teal focus:ring-2 focus:ring-teal/30"
      />
    </div>
  )
}

/**
 * Prototype riêng cho tương tác hai chiều. Dữ liệu luôn đi qua doctrine.ts;
 * component không tạo một bảng quan hệ thứ hai.
 */
export function AssociationLab() {
  const { goTo } = useStore()
  const initial = useMemo(() => readHashParams(), [])
  const [mode, setMode] = useState<LabMode>(() => initial.get('view') === 'citta' ? 'citta' : 'cetasika')
  const [cetasikaId, setCetasikaId] = useState(() => validCetasikaId(initial.get('cetasika')))
  const [cittaId, setCittaId] = useState(() => validCittaId(initial.get('citta')))
  const [factorQuery, setFactorQuery] = useState('')
  const [cittaQuery, setCittaQuery] = useState('')
  const [resultQuery, setResultQuery] = useState('')
  const [stateFilter, setStateFilter] = useState<StateFilter>('all')

  const cetasika = getCetasika(cetasikaId)
  const citta = getCitta(cittaId)
  const matches = useMemo(() => cittasWith(cetasikaId), [cetasikaId])
  const fixedCount = matches.filter((item) => item.state === 'always').length
  const optionalCount = matches.length - fixedCount

  const visibleMatches = useMemo(() => matches.filter(({ citta: item, state }) => {
    if (stateFilter !== 'all' && state !== stateFilter) return false
    return matchesQuery([cittaName(item.vi), item.pali, item.id], resultQuery)
  }), [matches, resultQuery, stateFilter])

  const factorChoices = useMemo(() => CETASIKAS.filter((item) => (
    matchesQuery([factorName(item.vi), item.pali, item.id, GROUP_LABEL[item.group].vi], factorQuery)
  )), [factorQuery])

  const cittaChoices = useMemo(() => CITTAS.filter((item) => (
    matchesQuery([cittaName(item.vi), item.pali, item.id, BHUMI_LABEL[item.bhumi].vi], cittaQuery)
  )), [cittaQuery])

  const factorRows = useMemo(() => {
    const factors = cittaFactors(citta)
    const always = new Set(factors.always.map((item) => item.id))
    const sometimes = new Set(factors.sometimes.map((item) => item.id))
    return CETASIKAS.map((item) => ({
      cetasika: item,
      state: always.has(item.id) ? 'always' as const : sometimes.has(item.id) ? 'sometimes' as const : 'never' as const,
    }))
  }, [citta])

  const selectCetasika = (id: string) => {
    setCetasikaId(id)
    setResultQuery('')
    setStateFilter('all')
    setMode('cetasika')
  }

  const selectCitta = (id: string) => {
    setCittaId(id)
    setMode('citta')
  }

  const openCitta = (id: string) => {
    setCittaId(id)
    setCittaQuery('')
    setMode('citta')
    window.scrollTo({ top: 0, behavior: 'auto' })
  }

  const openCetasika = (id: string) => {
    setCetasikaId(id)
    setFactorQuery('')
    setResultQuery('')
    setStateFilter('all')
    setMode('cetasika')
    window.scrollTo({ top: 0, behavior: 'auto' })
  }

  const reset = () => {
    setMode('cetasika')
    setCetasikaId(DEFAULT_CETASIKA_ID)
    setCittaId(DEFAULT_CITTA_ID)
    setFactorQuery('')
    setCittaQuery('')
    setResultQuery('')
    setStateFilter('all')
  }

  return (
    <div className="space-y-5">
      <section className="rounded-2xl border border-teal/30 bg-teal-soft/60 p-4 sm:p-5">
        <div className="flex flex-wrap items-start justify-between gap-3">
          <div className="min-w-0">
            <Pill tone="teal">UX LAB · PROTOTYPE</Pill>
            <h1 className="mt-2 text-2xl font-semibold tracking-tight text-ink">
              Tương ưng pháp <span className="font-normal text-muted">· liên kết hai chiều</span>
            </h1>
            <p className="mt-1 max-w-3xl text-sm leading-relaxed text-muted">
              Chọn một Tâm sở để xem các Tâm tương ứng, rồi chọn một Tâm để xem lại 52 Tâm sở của Tâm đó.
            </p>
          </div>
          <div className="flex flex-wrap gap-2">
            <button type="button" onClick={reset} className="inline-flex min-h-12 items-center rounded-xl border border-line-strong bg-surface px-3 text-sm font-medium text-ink hover:bg-sunken">
              Đặt lại
            </button>
            <button type="button" onClick={() => goTo('board')} className="inline-flex min-h-12 items-center rounded-xl border border-teal/40 bg-surface px-3 text-sm font-medium text-teal hover:bg-teal-soft">
              ← Về Bảng Nêu
            </button>
          </div>
        </div>
        <p className="mt-3 rounded-xl bg-surface/70 px-3 py-2 text-sm leading-relaxed text-muted">
          <strong className="text-ink">Lưu ý:</strong> “Bất định” nghĩa là có thể sanh tùy duyên, không phải chắc chắn.
          Prototype chỉ thử cách tương tác; dữ liệu và enum vẫn dùng chung với Bảng Nêu.
        </p>
      </section>

      <div role="group" aria-label="Chọn chiều tra cứu" className="grid gap-2 sm:grid-cols-2">
        <button
          type="button"
          aria-pressed={mode === 'cetasika'}
          onClick={() => {
            setFactorQuery('')
            setResultQuery('')
            setStateFilter('all')
            setMode('cetasika')
          }}
          className={cx(
            'min-h-16 rounded-2xl border px-4 py-3 text-left transition-colors',
            mode === 'cetasika' ? 'border-teal bg-teal text-white shadow-card' : 'border-line-strong bg-surface text-ink hover:bg-sunken',
          )}
        >
          <span className="block font-semibold">Tâm sở → Tâm</span>
          <span className={cx('mt-0.5 block text-xs', mode === 'cetasika' ? 'text-white/85' : 'text-muted')}>Chọn Tâm sở, xem các Tâm tương ứng</span>
        </button>
        <button
          type="button"
          aria-pressed={mode === 'citta'}
          onClick={() => {
            setCittaQuery('')
            setMode('citta')
          }}
          className={cx(
            'min-h-16 rounded-2xl border px-4 py-3 text-left transition-colors',
            mode === 'citta' ? 'border-teal bg-teal text-white shadow-card' : 'border-line-strong bg-surface text-ink hover:bg-sunken',
          )}
        >
          <span className="block font-semibold">Tâm → Tâm sở</span>
          <span className={cx('mt-0.5 block text-xs', mode === 'citta' ? 'text-white/85' : 'text-muted')}>Chọn Tâm, xem 52 Tâm sở của Tâm đó</span>
        </button>
      </div>

      {mode === 'cetasika' ? (
        <div className="grid items-start gap-4 lg:grid-cols-[minmax(16rem,0.75fr)_minmax(0,1.25fr)]">
          <Card className="p-4">
            <h2 className="text-lg font-semibold text-ink">Chọn Tâm sở</h2>
            <p className="mt-0.5 text-sm text-muted">52 tâm sở · tìm theo tên, Pāli hoặc mã</p>
            <div className="mt-3">
              <SearchField id="lab-factor-search" label="Tìm Tâm sở" value={factorQuery} onChange={setFactorQuery} placeholder="Ví dụ: Chánh ngữ" />
            </div>
            <p className="mt-2 text-xs text-muted" aria-live="polite">Hiện {factorChoices.length} / 52 tâm sở</p>
            <ul className="mt-3 max-h-[32rem] space-y-2 overflow-y-auto pr-1">
              {factorChoices.map((item) => {
                const selected = item.id === cetasikaId
                return (
                  <li key={item.id}>
                    <button
                      type="button"
                      aria-pressed={selected}
                      onClick={() => selectCetasika(item.id)}
                      className={cx(
                        'flex min-h-14 w-full items-center gap-2 rounded-xl border px-3 py-2 text-left transition-colors',
                        selected ? 'border-teal bg-teal-soft' : 'border-line bg-surface hover:border-teal/50 hover:bg-sunken',
                      )}
                    >
                      <span className="min-w-0 flex-1">
                        <span className="block font-medium text-ink">{factorName(item.vi)} <span className="num text-xs font-normal text-muted">{item.order}/52</span></span>
                        <span className="pali block truncate text-xs text-muted" lang="pi">{item.pali}</span>
                      </span>
                      <span className={cx('shrink-0 rounded-full px-2 py-0.5 text-xs', GROUP_STYLE[item.group].bg, GROUP_STYLE[item.group].text)}>
                        {GROUP_LABEL[item.group].vi}
                      </span>
                    </button>
                  </li>
                )
              })}
            </ul>
            {factorChoices.length === 0 ? <p className="mt-3 text-sm text-muted">Không có Tâm sở phù hợp.</p> : null}
          </Card>

          <div className="min-w-0 space-y-4">
            <Card className="p-4" aria-live="polite">
              <div className="flex flex-wrap items-center gap-2">
                <Pill tone="teal">{GROUP_LABEL[cetasika.group].vi}</Pill>
                <Pill className="num">Thứ tự {cetasika.order}/52</Pill>
              </div>
              <h2 className="mt-2 text-xl font-semibold text-ink">{factorName(cetasika.vi)} <Pali className="text-base">{cetasika.pali}</Pali></h2>
              <p className="mt-2 text-sm leading-relaxed text-muted">
                Có mặt trong <strong className="num text-ink">{matches.length}</strong> Tâm:{' '}
                <strong className="num text-good">{fixedCount}</strong> cố định và{' '}
                <strong className="num text-warn">{optionalCount}</strong> bất định.
              </p>
            </Card>

            <Card className="p-4">
              <div className="flex flex-wrap items-start justify-between gap-2">
                <div>
                  <h2 className="text-lg font-semibold text-ink">Các Tâm tương ứng</h2>
                  <p className="mt-0.5 text-sm text-muted">Chọn một Tâm để xem chiều ngược lại.</p>
                </div>
                <span className="num rounded-lg bg-sunken px-2.5 py-1 text-xs text-muted" data-testid="lab-result-count" aria-live="polite">
                  {visibleMatches.length} / {matches.length} Tâm
                </span>
              </div>

              <div className="mt-3 grid gap-3 sm:grid-cols-2">
                <SearchField id="lab-result-search" label="Tìm trong kết quả" value={resultQuery} onChange={setResultQuery} placeholder="Tên Tâm, Pāli hoặc mã" />
                <div role="group" aria-label="Lọc trạng thái tương ưng" className="flex flex-wrap items-end gap-2">
                  {(['all', 'always', 'sometimes'] as const).map((filter) => (
                    <button
                      key={filter}
                      type="button"
                      aria-pressed={stateFilter === filter}
                      onClick={() => setStateFilter(filter)}
                      className={cx(
                        'min-h-12 rounded-xl border px-3 text-sm font-medium',
                        stateFilter === filter ? 'border-teal bg-teal text-white' : 'border-line-strong bg-surface text-ink hover:bg-sunken',
                      )}
                    >
                      {filter === 'all' ? 'Tất cả' : STATE_LABEL[filter]}
                    </button>
                  ))}
                </div>
              </div>

              <ul className="mt-3 grid gap-2 sm:grid-cols-2">
                {visibleMatches.map(({ citta: item, state }) => (
                  <li key={item.id}>
                    <button
                      type="button"
                      onClick={() => openCitta(item.id)}
                      aria-label={`${cittaName(item.vi)} (${item.id}), ${STATE_LABEL[state]}. Mở chiều Tâm → Tâm sở`}
                      className="flex min-h-16 w-full items-center gap-3 rounded-xl border border-line bg-surface px-3 py-2 text-left transition-colors hover:border-teal hover:bg-teal-soft/40"
                    >
                      <span className="min-w-0 flex-1">
                        <span className="num block text-xs text-muted">{item.id}</span>
                        <span className="block font-medium text-ink">{cittaName(item.vi)}</span>
                        <span className="block truncate text-xs text-muted">{BHUMI_LABEL[item.bhumi].vi} · <span className="pali" lang="pi">{item.pali}</span></span>
                      </span>
                      <StateBadge state={state} />
                    </button>
                  </li>
                ))}
              </ul>
              {visibleMatches.length === 0 ? <p className="mt-3 text-sm text-muted">Không có Tâm phù hợp với bộ lọc.</p> : null}
            </Card>
          </div>
        </div>
      ) : (
        <div className="grid items-start gap-4 lg:grid-cols-[minmax(16rem,0.75fr)_minmax(0,1.25fr)]">
          <Card className="p-4">
            <h2 className="text-lg font-semibold text-ink">Chọn Tâm</h2>
            <p className="mt-0.5 text-sm text-muted">121 tâm · tìm theo tên, Pāli hoặc mã</p>
            <div className="mt-3">
              <SearchField id="lab-citta-search" label="Tìm Tâm" value={cittaQuery} onChange={setCittaQuery} placeholder="Ví dụ: Đại Thiện" />
            </div>
            <p className="mt-2 text-xs text-muted" aria-live="polite">Hiện {cittaChoices.length} / 121 tâm</p>
            <ul className="mt-3 max-h-[32rem] space-y-2 overflow-y-auto pr-1">
              {cittaChoices.map((item) => {
                const selected = item.id === cittaId
                return (
                  <li key={item.id}>
                    <button
                      type="button"
                      aria-pressed={selected}
                      onClick={() => selectCitta(item.id)}
                      className={cx(
                        'flex min-h-14 w-full items-center gap-2 rounded-xl border px-3 py-2 text-left transition-colors',
                        selected ? 'border-teal bg-teal-soft' : 'border-line bg-surface hover:border-teal/50 hover:bg-sunken',
                      )}
                    >
                      <span className="min-w-0 flex-1">
                        <span className="num block text-xs text-muted">{item.id}</span>
                        <span className="block font-medium text-ink">{cittaName(item.vi)}</span>
                        <span className="block truncate text-xs text-muted">{BHUMI_LABEL[item.bhumi].vi} · <span className="pali" lang="pi">{item.pali}</span></span>
                      </span>
                    </button>
                  </li>
                )
              })}
            </ul>
            {cittaChoices.length === 0 ? <p className="mt-3 text-sm text-muted">Không có Tâm phù hợp.</p> : null}
          </Card>

          <div className="min-w-0 space-y-4">
            <Card className="p-4" aria-live="polite">
              <div className="flex flex-wrap items-center gap-2">
                <Pill tone="teal">{KIND_LABEL[citta.kind]}</Pill>
                <Pill>{BHUMI_LABEL[citta.bhumi].vi}</Pill>
                <Pill className="num">Tâm {citta.id}</Pill>
              </div>
              <h2 className="mt-2 text-xl font-semibold leading-snug text-ink">{cittaName(citta.vi)} <Pali className="text-base">{citta.pali}</Pali></h2>
              <p className="mt-2 text-sm leading-relaxed text-muted">
                <strong className="num text-ink">{citta.always.length}</strong> Tâm sở cố định ·{' '}
                <strong className="num text-ink">{citta.sometimes.length}</strong> Tâm sở bất định.
              </p>
            </Card>

            <Card className="p-4">
              <div className="flex flex-wrap items-start justify-between gap-2">
                <div>
                  <h2 className="text-lg font-semibold text-ink">52 Tâm sở của Tâm này</h2>
                  <p className="mt-0.5 text-sm text-muted">Chọn một Tâm sở để xem các Tâm tương ứng.</p>
                </div>
                <span className="num rounded-lg bg-sunken px-2.5 py-1 text-xs text-muted">52 ô · vị trí cố định</span>
              </div>
              <div className="mt-3 flex flex-wrap gap-2 text-xs text-muted" aria-label="Chú giải trạng thái">
                {(Object.keys(STATE_LABEL) as AssocState[]).map((state) => <StateBadge key={state} state={state} />)}
              </div>
              <ul className="mt-3 grid gap-2 sm:grid-cols-2">
                {factorRows.map(({ cetasika: item, state }) => (
                  <li key={item.id}>
                    <button
                      type="button"
                      onClick={() => openCetasika(item.id)}
                      aria-label={`${factorName(item.vi)} (${item.pali}), ${STATE_LABEL[state]}. Mở chiều Tâm sở → Tâm`}
                      className="flex min-h-16 w-full items-center gap-3 rounded-xl border border-line bg-surface px-3 py-2 text-left transition-colors hover:border-teal hover:bg-teal-soft/40"
                    >
                      <span className="min-w-0 flex-1">
                        <span className="num block text-xs text-muted">{item.order}/52 · {GROUP_LABEL[item.group].vi}</span>
                        <span className="block font-medium text-ink">{factorName(item.vi)}</span>
                        <span className="pali block truncate text-xs text-muted" lang="pi">{item.pali}</span>
                      </span>
                      <StateBadge state={state} />
                    </button>
                  </li>
                ))}
              </ul>
            </Card>
          </div>
        </div>
      )}
    </div>
  )
}
