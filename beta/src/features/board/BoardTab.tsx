// Tab 1 — Bảng Nêu tương tác (Tâm ↔ 52 Tâm sở).
//   • Nhiếp pháp (saṅgaha-naya): chọn 1 Tâm → sáng các tâm sở hợp + công thức cộng dồn.
//   • Tương ưng pháp (sampayoga-naya): chọn 1 Tâm sở → lọc và sáng các Tâm có tâm sở đó.

import { useEffect, useMemo, useState } from 'react'

import { useStore, readHashParams } from '../../app/store'
import { LAB_HASH } from '../../app/labRoute'
import { Card, Chip, Pali, Pill, SectionTitle, cx } from '../../components/ui'
import { CetasikaMap, MapLegend } from '../../components/CetasikaMap'
import type { CellMark } from '../../components/CetasikaCell'
import { CittaPicker, CittaSummary } from '../../components/CittaPicker'
import { FormulaBar } from '../../components/FormulaBar'
import { CetasikaDetail, CittaDetail } from '../../components/DetailPanels'
import {
  BHUMI_LABEL,
  CITTAS,
  CETASIKAS,
  GROUP_LABEL,
  cittaFormula,
  cittasWith,
  getCetasika,
  layerOf,
  assocOf,
  AKUSALA_SUB_LABEL,
  SOBHANA_SUB_LABEL,
} from '../../data/doctrine'
import type { BhumiGroup, RawCitta } from '../../data/raw-types'
import { CetasikaFinder } from './CetasikaFinder'
import { cittaName, factorName } from '../../data/names'

type Mode = 'citta' | 'cetasika'

const BHUMI_ORDER: BhumiGroup[] = ['akusala', 'ahetuka', 'sobhana_kamavacara', 'rupavacara', 'arupavacara', 'lokuttara']

const CAP = (s: string): string => s.replace(/^./, (m) => m.toUpperCase())

/** Câu tóm tắt cho biết tâm sở đi đâu, không kèm danh sách dài. */
export function presenceSummary(cetasikaId: string, list: { citta: { bhumi: BhumiGroup; id: string } }[]): string {
  const c = getCetasika(cetasikaId)
  const sub = c.sub ? ((AKUSALA_SUB_LABEL as Record<string, string>)[c.sub] ?? (SOBHANA_SUB_LABEL as Record<string, string>)[c.sub]) : null
  const of = (g: BhumiGroup) => list.filter((x) => x.citta.bhumi === g).length
  const akusala = of('akusala')
  const sobhana = of('sobhana_kamavacara')
  const lokuttara = of('lokuttara')
  if (c.group === 'sabbacittasadharana') return 'Sanh cùng tất cả 121 tâm, nên lớp này có trong mọi tâm.'
  if (c.group === 'akusala') {
    if (sub === 'Si phần' && akusala === 12) return 'Có mặt trong cả 12 tâm bất thiện, không có trong tâm vô nhân và tâm tịnh hảo.'
    return `${CAP(sub ?? 'Bất thiện')} nên chỉ sanh trong tâm bất thiện, không bao giờ sanh trong tâm vô nhân và tâm tịnh hảo.`
  }
  if (c.group === 'pakinnaka') {
    const ahetuka = of('ahetuka')
    const rest = 18 - ahetuka
    return `${ahetuka === 0 ? 'Có trong các tâm hữu nhân' : `Có trong cả tâm vô nhân (${ahetuka}/18) lẫn tâm hữu nhân`}${c.id === 'PITI' ? ', nhưng không có ở tâm thọ xả và thọ ưu' : rest === 0 ? '' : `; riêng tâm vô nhân thì vắng mặt ở ${rest} tâm`}.`
  }
  const rep: RawCitta | undefined = CITTAS.find((x) => x.id === '055')
  const fixedInSobhana = rep ? rep.always.includes(cetasikaId) : false
  if (fixedInSobhana) {
    return `Có mặt trong mọi tâm tịnh hảo: ${sobhana} tâm Dục giới, 27 tâm đáo đại và 40 tâm siêu thế — không bao giờ sanh trong 30 tâm bất thiện và vô nhân.`
  }
  if (lokuttara === 40) return `Sanh trong tâm tịnh hảo thuộc ${sub ?? 'nhóm này'}; vắng mặt ở tâm quả Dục giới. Không bao giờ sanh trong tâm bất thiện và vô nhân.`
  return `${CAP(sub ?? 'Tịnh hảo')} nên chỉ sanh trong ${list.length} tâm tịnh hảo; không bao giờ sanh trong tâm bất thiện và vô nhân.`
}

export function BoardTab() {
  const { goTo } = useStore()
  const initial = useMemo(() => readHashParams(), [])
  const [mode, setMode] = useState<Mode>(initial.get('cetasika') ? 'cetasika' : 'citta')
  const [cittaId, setCittaId] = useState(initial.get('citta') ?? '001')
  const [cetasikaId, setCetasikaId] = useState(initial.get('cetasika') ?? 'DOSA')
  const [selectedFactor, setSelectedFactor] = useState<string | null>(initial.get('factor'))
  const [activeLayer, setActiveLayer] = useState<string | null>(null)
  const [cittaDrawerOpen, setCittaDrawerOpen] = useState(false)

  // Mở lại đúng mục khi người học bấm liên kết từ màn khác (hash thay đổi).
  useEffect(() => {
    const onHash = () => {
      const p = readHashParams()
      if (window.location.hash.indexOf('#/board') !== 0) return
      if (p.get('cetasika')) {
        setMode('cetasika')
        setCetasikaId(p.get('cetasika') ?? 'DOSA')
      } else if (p.get('citta')) {
        setMode('citta')
        setCittaId(p.get('citta') ?? '001')
      }
      if (p.get('factor')) setSelectedFactor(p.get('factor'))
    }
    window.addEventListener('hashchange', onHash)
    return () => window.removeEventListener('hashchange', onHash)
  }, [])

  const citta = CITTAS.find((c) => c.id === cittaId) ?? CITTAS[0]
  const formula = useMemo(() => cittaFormula(citta), [citta])
  const factorState = useMemo(() => new Map([...citta.always.map((id) => [id, 'always'] as const), ...citta.sometimes.map((id) => [id, 'sometimes'] as const)]), [citta])

  const markCitta = (id: string): CellMark => factorState.get(id) ?? 'never'
  const inLayer = (id: string): boolean => activeLayer !== null && layerOf(getCetasika(id)) === activeLayer

  const goToCetasikaMode = (id: string) => {
    setCetasikaId(id)
    setMode('cetasika')
    setSelectedFactor(id)
    window.scrollTo({ top: 0, behavior: 'auto' })
  }

  return (
    <div className="space-y-4">
      <div className="flex justify-end">
        <button
          type="button"
          onClick={() => { window.location.hash = LAB_HASH }}
          className="inline-flex min-h-11 items-center rounded-xl border border-teal/40 bg-teal-soft px-3 text-sm font-medium text-teal hover:bg-teal-soft/70"
        >
          Thử prototype liên kết 2 chiều →
        </button>
      </div>
      <div role="group" aria-label="Chiều tra cứu" className="inline-grid w-full grid-cols-2 gap-1 rounded-2xl border border-line bg-sunken p-1 sm:w-auto">
        <button
          type="button"
          aria-pressed={mode === 'citta'}
          onClick={() => setMode('citta')}
          className={cx('min-h-11 rounded-xl px-3 py-2 text-left transition-colors sm:px-5', mode === 'citta' ? 'bg-surface text-ink shadow-card' : 'text-muted hover:text-ink')}
        >
          <span className="block text-sm font-semibold">Nhiếp pháp <span className="font-normal text-muted">· Tâm → Tâm sở</span></span>
          <span className="hidden text-xs text-muted sm:block">Chọn một tâm, xem những tâm sở cùng sanh</span>
        </button>
        <button
          type="button"
          aria-pressed={mode === 'cetasika'}
          onClick={() => setMode('cetasika')}
          className={cx('min-h-11 rounded-xl px-3 py-2 text-left transition-colors sm:px-5', mode === 'cetasika' ? 'bg-surface text-ink shadow-card' : 'text-muted hover:text-ink')}
        >
          <span className="block text-sm font-semibold">Tương ưng pháp <span className="font-normal text-muted">· Tâm sở → Tâm</span></span>
          <span className="hidden text-xs text-muted sm:block">Chọn một tâm sở, xem những tâm có nó</span>
        </button>
      </div>

      {mode === 'citta' ? (
        <>
          <Card className="p-4">
            <SectionTitle hint="Chọn một tâm tiêu biểu hoặc tìm trong 121 tâm.">Chọn tâm</SectionTitle>
            <CittaPicker
              value={citta.id}
              onChange={(id) => {
                setCittaId(id)
                setActiveLayer(null)
                setSelectedFactor(null)
              }}
            />
          </Card>

          <div className="grid gap-4 lg:grid-cols-[minmax(0,1fr)_22rem]">
            <div className="min-w-0 space-y-4">
              <Card className="p-4" aria-live="polite">
                <div className="flex flex-wrap items-start justify-between gap-3">
                  <CittaSummary citta={citta} />
                  <button
                    type="button"
                    onClick={() => goTo('vithi', `#/vithi?javana=${citta.id}`)}
                    className="inline-flex min-h-10 items-center gap-1 rounded-xl border border-line-strong px-3 text-sm font-medium text-teal hover:bg-teal-soft"
                    title="Xem tâm này làm Đổng lực trong lộ trình tâm"
                  >
                    Xem trong lộ trình →
                  </button>
                </div>
                <div className="mt-3 border-t border-line pt-3">
                  <FormulaBar citta={citta} formula={formula} activeLayer={activeLayer} onLayer={setActiveLayer} />
                </div>
              </Card>

              <div>
                <div className="mb-2 flex flex-wrap items-end justify-between gap-2">
                  <h2 className="text-lg font-semibold tracking-tight">Bản đồ 52 tâm sở</h2>
                  {activeLayer ? (
                    <button type="button" onClick={() => setActiveLayer(null)} className="min-h-9 text-sm font-medium text-teal hover:underline">
                      Bỏ nhấn lớp
                    </button>
                  ) : (
                    <span className="text-xs text-muted">Bấm một ô để xem Tứ tướng</span>
                  )}
                </div>
                <CetasikaMap
                  markOf={markCitta}
                  selectedId={selectedFactor}
                  onSelect={(id) => setSelectedFactor((cur) => (cur === id ? null : id))}
                  noteOf={(g) => {
                    const inGroup = CETASIKAS.filter((c) => c.group === g && factorState.has(c.id)).length
                    const total = CETASIKAS.filter((c) => c.group === g).length
                    return `${inGroup} / ${total} tâm sở`
                  }}
                  label={`Bản đồ 52 tâm sở của ${cittaName(citta.vi)}`}
                  className={activeLayer ? '[&_button[aria-pressed=false]]:opacity-90' : undefined}
                />
                {activeLayer ? <LayerFocusNote citta={citta} inLayer={inLayer} /> : null}
                <div className="mt-3">
                  <MapLegend />
                </div>
              </div>
            </div>

            <aside className="min-w-0 lg:sticky lg:top-28 lg:self-start">
              <Card className="p-4">
                {selectedFactor ? (
                  <CetasikaDetail
                    cetasika={getCetasika(selectedFactor)}
                    state={assocOf(citta, selectedFactor)}
                    note={citta.notes[selectedFactor]}
                    onSeeCittas={() => goToCetasikaMode(selectedFactor)}
                  />
                ) : (
                  <div className="text-sm text-muted">
                    <h3 className="font-semibold text-ink">Chi tiết tâm sở</h3>
                    <p className="mt-1">Bấm vào bất kỳ ô nào trong bản đồ để mở Tứ tướng — trạng thái, phận sự, thành tựu và nhân gần.</p>
                  </div>
                )}
              </Card>
              <Card className="mt-3 p-4">
                <button
                  type="button"
                  aria-expanded={cittaDrawerOpen}
                  onClick={() => setCittaDrawerOpen((o) => !o)}
                  className="flex min-h-10 w-full items-center justify-between gap-2 text-left text-sm font-semibold"
                >
                  Thông tin đầy đủ về tâm này
                  <svg aria-hidden width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" className={cx('shrink-0 text-muted transition-transform', cittaDrawerOpen && 'rotate-180')}><path d="m6 9 6 6 6-6" /></svg>
                </button>
                {cittaDrawerOpen ? (
                  <div className="mt-2">
                    <CittaDetail citta={citta} />
                  </div>
                ) : null}
              </Card>
            </aside>
          </div>
        </>
      ) : (
        <SampayogaView
          cetasikaId={cetasikaId}
          onCetasika={(id) => {
            setCetasikaId(id)
            setSelectedFactor(id)
          }}
          onOpenCitta={(id) => {
            setCittaId(id)
            setMode('citta')
            setSelectedFactor(cetasikaId)
            window.scrollTo({ top: 0, behavior: 'auto' })
          }}
        />
      )}
    </div>
  )
}

function LayerFocusNote({ citta, inLayer }: { citta: (typeof CITTAS)[number]; inLayer: (id: string) => boolean }) {
  const names = citta.always.filter(inLayer).map((id) => factorName(getCetasika(id).vi))
  return (
    <p className="mt-2 rounded-xl bg-teal-soft px-3 py-2 text-sm text-teal" role="status">
      Lớp đang nhấn gồm {names.length} tâm sở cố định trong tâm này: <strong>{names.join(', ')}</strong>. Các ô khác vẫn giữ nguyên vị trí.
    </p>
  )
}

function SampayogaView({ cetasikaId, onCetasika, onOpenCitta }: { cetasikaId: string; onCetasika: (id: string) => void; onOpenCitta: (id: string) => void }) {
  const cetasika = getCetasika(cetasikaId)
  const [bhumi, setBhumi] = useState<BhumiGroup | 'all'>('all')
  const list = useMemo(() => cittasWith(cetasikaId), [cetasikaId])
  const fixed = list.filter((x) => x.state === 'always').length
  const byBhumi = useMemo(() => {
    const m = new Map<BhumiGroup, number>()
    for (const x of list) m.set(x.citta.bhumi, (m.get(x.citta.bhumi) ?? 0) + 1)
    return m
  }, [list])
  const shown = list.filter((x) => bhumi === 'all' || x.citta.bhumi === bhumi)
  const presentIds = new Set(list.map((x) => x.citta.id))

  return (
    <div className="space-y-4">
      <Card className="p-4">
        <SectionTitle hint="Chọn một tâm sở trong bản đồ cố định 52 ô.">Chọn tâm sở</SectionTitle>
        <CetasikaFinder value={cetasikaId} onChange={onCetasika} />
      </Card>

      <div className="grid gap-4 lg:grid-cols-[minmax(0,1fr)_22rem]">
        <div className="min-w-0 space-y-4">
          <Card className="p-4" aria-live="polite">
            <div className="flex flex-wrap items-center gap-1.5">
              <Pill tone="teal">{GROUP_LABEL[cetasika.group].vi}</Pill>
              <Pill className="num">Thứ tự {cetasika.order}/52</Pill>
            </div>
            <h3 className="mt-1.5 text-xl font-semibold">
              {factorName(cetasika.vi)} <Pali className="text-base">{cetasika.pali}</Pali>
            </h3>
            <p className="mt-1 text-sm text-muted">
              {presenceSummary(cetasika.id, list)}{' '}
              Có mặt trong <strong className="num text-ink">{list.length}</strong> tâm: <strong className="num text-ink">{fixed}</strong> tâm phối hợp cố định
              {list.length - fixed > 0 ? (
                <>
                  , <strong className="num text-ink">{list.length - fixed}</strong> tâm phối hợp bất định
                </>
              ) : null}
            </p>
          </Card>

          <div>
            <h2 className="mb-2 text-lg font-semibold tracking-tight">Các tâm có tâm sở này</h2>
            <div role="group" aria-label="Lọc theo nhóm tâm" className="mb-2 flex flex-wrap gap-1.5">
              <Chip active={bhumi === 'all'} onClick={() => setBhumi('all')}>Tất cả · {list.length}</Chip>
              {BHUMI_ORDER.filter((g) => byBhumi.has(g)).map((g) => (
                <Chip key={g} active={bhumi === g} onClick={() => setBhumi(g)}>
                  {BHUMI_LABEL[g].vi} · {byBhumi.get(g)}
                </Chip>
              ))}
            </div>
            <ul className="grid gap-1.5 sm:grid-cols-2">
              {shown.map(({ citta, state }) => (
                <li key={citta.id}>
                  <button
                    type="button"
                    aria-label={cittaName(citta.vi)}
                    onClick={() => onOpenCitta(citta.id)}
                    className={cx(
                      'flex min-h-12 w-full items-center gap-2.5 rounded-xl border bg-surface px-3 py-1.5 text-left text-sm transition-colors hover:border-teal',
                      state === 'sometimes' ? 'border-dashed border-line-strong' : 'border-line',
                    )}
                    title="Mở tâm này ở chiều Nhiếp pháp"
                  >
                    <span className="num w-8 shrink-0 text-xs text-faint">{citta.id}</span>
                    <span className="min-w-0 flex-1">
                      <span className="block truncate font-medium">{cittaName(citta.vi)}</span>
                      <span className="block truncate text-xs text-muted">
                        {BHUMI_LABEL[citta.bhumi].vi} · <span className="pali" lang="pi">{citta.pali}</span>
                      </span>
                    </span>
                    <Pill tone={state === 'always' ? 'good' : 'warn'}>{state === 'always' ? 'cố định' : 'bất định'}</Pill>
                  </button>
                </li>
              ))}
            </ul>
            {shown.length === 0 ? <p className="text-sm text-muted">Không có tâm nào trong nhóm này.</p> : null}
          </div>

          <div>
            <h2 className="mb-1 text-lg font-semibold tracking-tight">Vị trí của tâm sở này trên bản đồ 52 ô</h2>
            <p className="mb-2 text-sm text-muted">Bản đồ giữ nguyên vị trí; ô được chọn sáng lên, các ô khác mờ đi.</p>
            <CetasikaMap markOf={(id): CellMark => (id === cetasikaId ? 'always' : 'never')} selectedId={cetasikaId} onSelect={onCetasika} label="Bản đồ 52 tâm sở" />
          </div>

          <div>
            <h2 className="mb-1 text-lg font-semibold tracking-tight">121 tâm · sáng là có {factorName(cetasika.vi).toLowerCase()}</h2>
            <p className="mb-2 text-sm text-muted">Mỗi ô là một tâm. Bấm để mở chi tiết.</p>
            <CittaGrid presentIds={presentIds} citasWithState={new Map(list.map((x) => [x.citta.id, x.state]))} onOpen={onOpenCitta} />
          </div>
        </div>

        <aside className="min-w-0 lg:sticky lg:top-28 lg:self-start">
          <Card className="p-4">
            <CetasikaDetail cetasika={cetasika} />
          </Card>
        </aside>
      </div>
    </div>
  )
}

export function CittaGrid({ presentIds, citasWithState, onOpen, highlightId }: { presentIds: Set<string>; citasWithState: Map<string, 'always' | 'sometimes'>; onOpen: (id: string) => void; highlightId?: string }) {
  return (
    <div className="space-y-2.5">
      {BHUMI_ORDER.map((g) => {
        const group = CITTAS.filter((c) => c.bhumi === g)
        const n = group.filter((c) => presentIds.has(c.id)).length
        return (
          <div key={g}>
            <h3 className="mb-1 text-xs font-medium text-muted">
              {BHUMI_LABEL[g].vi} <span className="pali" lang="pi">{BHUMI_LABEL[g].pali}</span> · {n}/{group.length} tâm
            </h3>
            <ul className="grid grid-cols-[repeat(auto-fill,minmax(2.5rem,1fr))] gap-1">
              {group.map((c) => {
                const state = citasWithState.get(c.id)
                const present = presentIds.has(c.id)
                return (
                  <li key={c.id}>
                    <button
                      type="button"
                      onClick={() => onOpen(c.id)}
                      title={`${cittaName(c.vi)} — ${present ? (state === 'sometimes' ? 'bất định' : 'cố định') : 'không có'}`}
                      aria-label={`${cittaName(c.vi)}: ${present ? (state === 'sometimes' ? 'có tâm sở này, bất định' : 'có tâm sở này, cố định') : 'không có tâm sở này'}`}
                      className={cx(
                        'num flex h-9 w-full items-center justify-center rounded-md text-xs font-medium transition-colors',
                        state === 'always' && 'border-2 border-teal bg-teal text-white',
                        state === 'sometimes' && 'border-2 border-dashed border-teal bg-teal-soft text-teal',
                        !present && 'border border-line bg-sunken text-faint opacity-70',
                        highlightId === c.id && 'outline-2 outline-offset-1 outline-ink',
                      )}
                    >
                      {c.id}
                    </button>
                  </li>
                )
              })}
            </ul>
          </div>
        )
      })}
    </div>
  )
}

export function BhumiLegendNote() {
  return <span className="sr-only">{CETASIKAS.length} tâm sở, {CITTAS.length} tâm</span>
}
