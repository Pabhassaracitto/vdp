// Tab 2 — Lộ trình tâm (Citta-vīthi) và ngăn kéo 52 tâm sở.

import { useCallback, useEffect, useMemo, useRef, useState } from 'react'

import { readHashParams, useStore } from '../../app/store'
import { Button, Card, Chip, Pali, Pill, TONE_STYLE, cx } from '../../components/ui'
import { CITTAS, VEDANA_LABEL, cittaFormula, getCetasika } from '../../data/doctrine'
import type { JavanaTone, VithiScenario } from '../../data/vithi'
import { JAVANA_TONE_LABEL, MIND_JAVANAS, ROLE_INFO, SENSE_DOORS, diffMoments, toneOfJavana, vithiFormula } from '../../data/vithi'
import { choiceFromParams, DEFAULT_CHOICE, firstJavanaIndex, PANCA_JAVANA_CHOICES, buildScenario, presetOfJavana } from './scenarios'
import { cittaName, cittaShort, factorInline } from '../../data/names'
import type { ScenarioChoice } from './scenarios'
import { MomentStrip } from './MomentStrip'
import { FactorDrawer } from './FactorDrawer'
import type { DrawerHeight } from './FactorDrawer'

type Tone = JavanaTone

const ROOT_SWITCH: { tone: Tone; vi: string; pali: string; desc: string; javana: '001' | '009' | '011' }[] = [
  { tone: 'lobha', vi: 'Tham căn', pali: 'Lobha-mūla', desc: 'Muốn, ưa thích, dính mắc — Đổng lực Tham', javana: '001' },
  { tone: 'dosa', vi: 'Sân căn', pali: 'Dosa-mūla', desc: 'Bực, khó chịu, chống đối — Đổng lực Sân', javana: '009' },
  { tone: 'moha', vi: 'Si căn', pali: 'Moha-mūla', desc: 'Mê mờ, phân vân, phóng dật — Đổng lực Si', javana: '011' },
]

const TONE_BUTTON: Record<Tone, { on: string; off: string }> = {
  lobha: { on: 'border-[#8a3f0e] bg-[#8a3f0e] text-white', off: 'border-[#8a3f0e]/50 bg-[#f8ecdf] text-[#8a3f0e] hover:border-[#8a3f0e]' },
  dosa: { on: 'border-bad bg-bad text-white', off: 'border-bad/50 bg-bad-bg text-bad hover:border-bad' },
  moha: { on: 'border-[#6e3d8c] bg-[#6e3d8c] text-white', off: 'border-[#6e3d8c]/50 bg-[#f2eaf8] text-[#6e3d8c] hover:border-[#6e3d8c]' },
  kusala: { on: 'border-good bg-good text-white', off: 'border-good/50 bg-good-bg text-good hover:border-good' },
}

export function VithiTab() {
  const { reducedMotion, goTo } = useStore()
  const initialParams = useMemo(() => readHashParams(), [])
  const [choice, setChoice] = useState<ScenarioChoice>(() => choiceFromParams(initialParams))
  const scenario = useMemo(() => buildScenario(choice), [choice])
  const [index, setIndex] = useState<number>(() => firstJavanaIndex(scenario))
  const [compare, setCompare] = useState(true)
  const [highlight, setHighlight] = useState<'transition' | 'prev'>('prev')
  const [height, setHeight] = useState<DrawerHeight>('half')
  const [playing, setPlaying] = useState(false)
  const autoStep = useRef(false)

  // Đổi kịch bản: về Đổng lực #1, và nếu đang so sánh thì bật chỗ chuyển tiếp
  // Ý môn khai ý → Đổng lực #1 để thấy ngay khác biệt giữa các căn.
  useEffect(() => {
    setIndex(firstJavanaIndex(scenario))
    setPlaying(false)
    if (autoStep.current) setHighlight('transition')
  }, [scenario])

  // Nhận liên kết từ màn khác, ví dụ #/vithi?javana=009.
  useEffect(() => {
    const onHash = () => {
      if (window.location.hash.indexOf('#/vithi') !== 0) return
      const p = readHashParams()
      if (p.get('javana') || p.get('door')) {
        autoStep.current = true
        setChoice(choiceFromParams(p))
      }
    }
    window.addEventListener('hashchange', onHash)
    return () => window.removeEventListener('hashchange', onHash)
  }, [])

  useEffect(() => {
    if (!playing) return
    const id = window.setInterval(() => {
      setIndex((i) => {
        if (i >= scenario.moments.length - 1) {
          setPlaying(false)
          return i
        }
        return i + 1
      })
    }, reducedMotion ? 900 : 700)
    return () => window.clearInterval(id)
  }, [playing, scenario.moments.length, reducedMotion])

  const select = useCallback(
    (i: number) => {
      setPlaying(false)
      setIndex(Math.max(0, Math.min(scenario.moments.length - 1, i)))
    },
    [scenario.moments.length],
  )

  const current = scenario.moments[index] ?? scenario.moments[0]
  const prev = index > 0 ? scenario.moments[index - 1] : undefined
  const javanaIndex = firstJavanaIndex(scenario)
  const javana = scenario.moments[javanaIndex] ?? current
  const prevOfJavana = javanaIndex > 0 ? scenario.moments[javanaIndex - 1] : undefined
  const diff = useMemo(() => diffMoments(prev, current), [prev, current])
  const jDiff = useMemo(() => diffMoments(prevOfJavana, javana), [prevOfJavana, javana])

  // Phím ← → để bước sát-na khi không gõ trong ô nhập.
  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      const t = e.target as HTMLElement | null
      if (t && (t.tagName === 'INPUT' || t.tagName === 'TEXTAREA' || t.isContentEditable)) return
      if (e.altKey || e.ctrlKey || e.metaKey) return
      if (e.key === 'ArrowRight') {
        select(index + 1)
      } else if (e.key === 'ArrowLeft') {
        select(index - 1)
      }
    }
    window.addEventListener('keydown', onKey)
    return () => window.removeEventListener('keydown', onKey)
  }, [index, select])

  const tone: Tone = scenario.javanaTone
  const isMano = choice.door === 'mano'

  return (
    <div className="space-y-4">
      <Card className="p-4">
        <div className="flex flex-wrap items-start justify-between gap-3">
          <div className="min-w-0">
            <h1 className="text-xl font-semibold tracking-tight">Lộ trình tâm <Pali className="text-base">citta-vīthi</Pali></h1>
            <p className="text-sm text-muted">Đi từng sát-na từ lúc cảnh xuất hiện đến khi chìm vào hộ kiếp, xem 52 tâm sở của từng sát-na.</p>
          </div>
          <button type="button" onClick={() => goTo('compare', `#/compare?a=${javana.citta.id}`)} className="inline-flex min-h-10 items-center gap-1 rounded-xl border border-line-strong px-3 text-sm font-medium text-teal hover:bg-teal-soft">
            So với tâm thiện →
          </button>
        </div>

        <div role="group" aria-label="Chọn lộ tâm" className="mt-3 grid grid-cols-2 gap-1 rounded-2xl border border-line bg-sunken p-1 sm:inline-grid">
          <button type="button" aria-pressed={!isMano} onClick={() => setChoice((c) => ({ ...c, door: 'panca' }))} className={cx('min-h-11 rounded-xl px-3 py-1.5 text-left transition-colors sm:px-4', !isMano ? 'bg-surface shadow-card' : 'text-muted hover:text-ink')}>
            <span className="block text-sm font-semibold">Lộ ngũ môn</span>
            <span className="block text-xs text-muted">Pañcadvāra · cảnh vào qua mắt, tai…</span>
          </button>
          <button type="button" aria-pressed={isMano} onClick={() => setChoice((c) => ({ ...c, door: 'mano' }))} className={cx('min-h-11 rounded-xl px-3 py-1.5 text-left transition-colors sm:px-4', isMano ? 'bg-surface shadow-card' : 'text-muted hover:text-ink')}>
            <span className="block text-sm font-semibold">Lộ ý môn</span>
            <span className="block text-xs text-muted">Manodvāra · cảnh pháp hiện trong ý</span>
          </button>
        </div>

        {isMano ? (
          <ManoControls choice={choice} setChoice={(patch) => setChoice((c) => ({ ...c, ...patch }))} tone={tone} />
        ) : (
          <PancaControls choice={choice} setChoice={(patch) => setChoice((c) => ({ ...c, ...patch }))} />
        )}
      </Card>

      <Card className="p-3 sm:p-4" aria-live="polite">
        <div className="flex flex-wrap items-start justify-between gap-2">
          <div className="min-w-0">
            <div className="flex flex-wrap items-center gap-1.5">
              <Pill tone="teal">{isMano ? 'Lộ ý môn' : `Lộ ${SENSE_DOORS.find((d) => d.id === choice.doorId)?.vi.toLowerCase() ?? 'ngũ môn'}`}</Pill>
              <Pill tone={tone === 'kusala' ? 'good' : tone === 'dosa' ? 'bad' : 'neutral'}>{JAVANA_TONE_LABEL[tone]}</Pill>
              <Pill className="num">{scenario.moments.length} sát-na</Pill>
            </div>
            <h2 className="mt-1 text-base font-semibold">{scenario.title}</h2>
            <p className="pali text-xs" lang="pi">{scenario.pali}</p>
          </div>
          <div className="min-w-0 max-w-full text-right">
            <p className="num rounded-lg bg-sunken px-2.5 py-1 text-xs text-muted" title="Mã lộ theo ký hiệu giáo trình">
              {vithiFormula(scenario)}
            </p>
            <FormulaLegend scenario={scenario} />
          </div>
        </div>

        <div className="mt-3">
          <MomentStrip scenario={scenario} current={index} onSelect={select} />
        </div>

        <div className="mt-2 grid grid-cols-[1fr_auto_1fr] items-center gap-2">
          <Button onClick={() => select(index - 1)} disabled={index === 0} aria-label="Sát-na trước" className="justify-self-start">
            <span aria-hidden>←</span> Trước
          </Button>
          <div className="text-center">
            <div className="num text-sm font-semibold" aria-live="polite">
              {index + 1} / {scenario.moments.length}
            </div>
            <div className="text-xs text-muted">{current.label}</div>
          </div>
          <Button variant="primary" onClick={() => select(index + 1)} disabled={index === scenario.moments.length - 1} aria-label="Sát-na kế" className="justify-self-end">
            Kế <span aria-hidden>→</span>
          </Button>
        </div>
        <div className="mt-2 flex flex-wrap items-center justify-center gap-1.5">
          <Chip onClick={() => select(javanaIndex)} active={current.role === 'javana' && current.occurrence === 1}>Tới Đổng lực #1</Chip>
          <Chip
            onClick={() => {
              if (!playing && index >= scenario.moments.length - 1) setIndex(0)
              setPlaying((p) => !p)
            }}
            active={playing}
          >
            {playing ? 'Dừng' : 'Phát tự động'}
          </Chip>
          <Chip onClick={() => select(0)}>Về đầu lộ</Chip>
        </div>
      </Card>

      <TransitionNote scenario={scenario} javanaIndex={javanaIndex} jDiff={jDiff} onGo={() => select(javanaIndex)} onCompare={() => { setCompare(true); setHighlight('transition'); select(javanaIndex) }} />

      <FactorDrawer
        current={current}
        prev={prev}
        diff={diff}
        javana={javana}
        compare={compare}
        onCompare={setCompare}
        height={height}
        onHeight={setHeight}
        highlight={highlight}
        onHighlight={setHighlight}
        reducedMotion={reducedMotion}
      />

      <ScenarioNotes scenario={scenario} onReset={() => { autoStep.current = false; setChoice(DEFAULT_CHOICE); setCompare(true) }} />
    </div>
  )
}

function ManoControls({ choice, setChoice, tone }: { choice: ScenarioChoice; setChoice: (patch: Partial<ScenarioChoice>) => void; tone: Tone }) {
  const currentRoot = tone === 'kusala' ? null : tone
  const javanaList = MIND_JAVANAS.filter((j) => j.tone === (tone === 'kusala' ? 'kusala' : tone))
  const isKusala = tone === 'kusala'
  return (
    <div className="mt-3 space-y-3">
      <div>
        <p className="mb-1.5 text-xs font-medium text-muted">Đổi nhanh căn của Đổng lực — cùng một lộ ý môn, khác một sát-na Đổng lực</p>
        <div role="group" aria-label="Đổi nhanh Tham căn, Sân căn, Si căn" className="grid grid-cols-3 gap-1.5">
          {ROOT_SWITCH.map((r) => {
            const on = currentRoot === r.tone
            return (
              <button
                key={r.tone}
                type="button"
                aria-pressed={on}
                onClick={() => setChoice({ door: 'mano', preset: r.tone === 'lobha' ? 'tham' : r.tone === 'dosa' ? 'san' : 'si', manoJavana: r.javana, tada: choice.tada })}
                className={cx('min-h-14 rounded-xl border-2 px-2 py-1.5 text-left transition-colors', on ? TONE_BUTTON[r.tone].on : TONE_BUTTON[r.tone].off)}
              >
                <span className="block text-sm font-semibold">{r.vi}</span>
                <span className={cx('block text-[0.6875rem] leading-tight', on ? 'opacity-90' : 'opacity-80')}>
                  <span className="pali" lang="pi">{r.pali}</span>
                </span>
              </button>
            )
          })}
        </div>
        <p className="mt-1.5 text-xs text-muted" aria-live="polite">
          {ROOT_SWITCH.find((r) => r.tone === currentRoot)?.desc ?? 'Đổng lực thiện — tâm sở tịnh hảo, không có tâm sở bất thiện.'}
        </p>
      </div>

      <div className="flex flex-wrap items-center gap-1.5" role="group" aria-label="Chọn tâm Đổng lực cụ thể">
        <span className="mr-1 text-xs font-medium text-muted">Tâm Đổng lực cụ thể:</span>
        <Chip active={isKusala} onClick={() => setChoice({ preset: 'dep', manoJavana: '055' })}>Thiện</Chip>
        {javanaList.map((j) => {
          const c = CITTAS.find((x) => x.id === j.id)
          if (!c) return null
          return (
            <Chip key={j.id} active={choice.manoJavana === j.id} onClick={() => setChoice({ manoJavana: j.id, preset: presetOfJavana(j.id) })} title={cittaName(c.vi)} aria-label={cittaName(c.vi)}>
              {cittaShort(c.vi)}
            </Chip>
          )
        })}
      </div>

      <div className="flex flex-wrap items-center gap-1.5" role="group" aria-label="Kiểu lộ ý môn">
        <span className="mr-1 text-xs font-medium text-muted">Cảnh:</span>
        <Chip active={!choice.tada} onClick={() => setChoice({ tada: false })}>Rõ · không Na cảnh (8 sát-na)</Chip>
        <Chip active={choice.tada} onClick={() => setChoice({ tada: true })}>Rất rõ · có 2 Na cảnh (10 sát-na)</Chip>
        <Chip active={choice.atita === 1} onClick={() => setChoice({ atita: choice.atita === 1 ? 0 : 1 })} title="Sát-na hộ kiếp đồng sanh với cảnh">Có hộ kiếp vừa qua</Chip>
      </div>
    </div>
  )
}

function PancaControls({ choice, setChoice }: { choice: ScenarioChoice; setChoice: (patch: Partial<ScenarioChoice>) => void }) {
  const door = SENSE_DOORS.find((d) => d.id === choice.doorId)
  return (
    <div className="mt-3 space-y-3">
      <div>
        <p className="mb-1.5 text-xs font-medium text-muted">Ví dụ nhanh</p>
        <div role="group" aria-label="Kịch bản nhanh" className="grid grid-cols-2 gap-1.5">
          <button type="button" aria-pressed={choice.preset === 'dep'} onClick={() => setChoice({ preset: 'dep', door: 'panca', doorId: 'mat', pancaJavana: '055' })} className={cx('min-h-14 rounded-xl border-2 px-3 py-1.5 text-left transition-colors', choice.preset === 'dep' ? 'border-good bg-good text-white' : 'border-good/50 bg-good-bg text-good hover:border-good')}>
            <span className="block text-sm font-semibold">Thấy cảnh đẹp</span>
            <span className={cx('block text-[0.6875rem] leading-tight', choice.preset === 'dep' ? 'opacity-90' : 'opacity-80')}>Nhãn môn · Đổng lực thiện</span>
          </button>
          <button type="button" onClick={() => setChoice({ preset: 'tham', door: 'mano', manoJavana: '001' })} className={cx('min-h-14 rounded-xl border-2 px-3 py-1.5 text-left transition-colors', TONE_BUTTON.lobha.off)}>
            <span className="block text-sm font-semibold">Lộ ý môn bất thiện</span>
            <span className="block text-[0.6875rem] leading-tight opacity-80">Tham · Sân · Si — đổi căn nhanh</span>
          </button>
        </div>
      </div>
      <div className="flex flex-wrap items-center gap-1.5" role="group" aria-label="Giác quan">
        <span className="mr-1 text-xs font-medium text-muted">Môn:</span>
        {SENSE_DOORS.map((d) => (
          <Chip key={d.id} active={choice.doorId === d.id} onClick={() => setChoice({ doorId: d.id, preset: 'dep' })}>
            {d.vi} · {d.sense}
          </Chip>
        ))}
      </div>
      <div className="flex flex-wrap items-center gap-1.5" role="group" aria-label="Chọn tâm Đổng lực">
        <span className="mr-1 text-xs font-medium text-muted">Tâm Đổng lực:</span>
        {PANCA_JAVANA_CHOICES.map((j) => (
          <Chip key={j.id} active={choice.pancaJavana === j.id} onClick={() => setChoice({ pancaJavana: j.id })} className={choice.pancaJavana === j.id ? undefined : TONE_STYLE[toneOfJavana(CITTAS.find((c) => c.id === j.id) ?? CITTAS[0])].text}>
            {j.vi}
          </Chip>
        ))}
      </div>
      {door ? <p className="text-xs text-muted">Bốn duyên của {door.vi.toLowerCase()}: {door.condition}. Cảnh khả ý nên Ngũ song thức là {door.vinnanaVi} quả thiện thọ xả, Tiếp thâu và Quan sát cũng là tâm quả thiện.</p> : null}
    </div>
  )
}

const LEGEND: Record<string, string> = {
  H: 'hộ kiếp',
  V: 'hộ kiếp vừa qua',
  R: 'rúng động',
  D: 'dứt dòng',
  K: 'khán ngũ môn',
  N: 'ngũ song thức',
  T: 'tiếp thâu',
  Q: 'quan sát',
  X: 'xác định',
  KYM: 'khán ý môn',
  J: 'đổng lực',
  Na: 'na cảnh',
}

function FormulaLegend({ scenario }: { scenario: VithiScenario }) {
  const codes = [...new Set(vithiFormula(scenario).split(' – ').map((p) => p.split('×')[0] ?? p))]
  return <p className="mt-1 text-[0.6875rem] leading-snug text-muted">{codes.map((c) => `${c}: ${LEGEND[c] ?? c}`).join(' · ')}</p>
}

function TransitionNote({ scenario, javanaIndex, jDiff, onGo, onCompare }: { scenario: VithiScenario; javanaIndex: number; jDiff: ReturnType<typeof diffMoments>; onGo: () => void; onCompare: () => void }) {
  const prev = scenario.moments[javanaIndex - 1]
  const javana = scenario.moments[javanaIndex]
  if (!prev || !javana) return null
  const fresh = jDiff.added.map((id) => factorInline(getCetasika(id).vi))
  const removed = jDiff.removed.map((id) => factorInline(getCetasika(id).vi))
  return (
    <div className="rounded-2xl border border-teal/35 bg-teal-soft/60 px-4 py-3 text-sm">
      <p className="font-semibold text-teal">Chỗ chuyển tiếp: {prev.label} → {javana.label}</p>
      <p className="mt-1 text-ink">
        Sát-na trước là tâm vô nhân: <strong>{prev.citta.always.length} tâm sở cố định</strong> ({prev.citta.always.length === 11 ? '7 Biến hành + Tầm, Tứ, Thắng giải, Cần' : cittaShort(prev.citta.vi).toLowerCase()}). Sang Đổng lực #1 (
        {cittaShort(javana.citta.vi).toLowerCase()}): <strong>{javana.citta.always.length} tâm sở cố định</strong>.
      </p>
      <p className="mt-1 text-muted">
        <span className="font-medium text-good">Mới sanh ({fresh.length}):</span> {fresh.slice(0, 8).join(', ')}
        {fresh.length > 8 ? `… và ${fresh.length - 8} tâm sở khác` : ''}.{' '}
        {removed.length > 0 ? (
          <>
            <span className="font-medium text-bad">Không còn chắc chắn ({removed.length}):</span> {removed.join(', ')} — không có trong tâm này.
          </>
        ) : (
          `Không có tâm sở cố định nào của sát-na trước bị tắt — ${prev.role === 'votthapana' ? 'Xác định' : 'Khán ý môn'} là tâm vô nhân nên không mang tâm sở bất thiện.`
        )}
      </p>
      <div className="mt-2 flex flex-wrap gap-2">
        <button type="button" onClick={onCompare} className="min-h-9 rounded-full bg-teal px-3 text-xs font-medium text-white hover:bg-[#0c4b5a]">Tô sáng chỗ chuyển tiếp trên bản đồ</button>
        <button type="button" onClick={onGo} className="min-h-9 rounded-full border border-teal/50 px-3 text-xs font-medium text-teal hover:bg-teal-soft">Đến sát-na {javana.index}</button>
      </div>
    </div>
  )
}

function ScenarioNotes({ scenario, onReset }: { scenario: VithiScenario; onReset: () => void }) {
  const [open, setOpen] = useState(false)
  const j = scenario.javanaCitta
  const formula = cittaFormula(j)
  return (
    <Card className="p-4">
      <button type="button" aria-expanded={open} onClick={() => setOpen((o) => !o)} className="flex min-h-10 w-full items-center justify-between gap-2 text-left text-sm font-semibold">
        Giải thích và lưu ý giáo lý của lộ này
        <svg aria-hidden width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" className={cx('shrink-0 text-muted transition-transform', open && 'rotate-180')}><path d="m6 9 6 6 6-6" /></svg>
      </button>
      {open ? (
        <div className="mt-2 space-y-2 text-sm leading-relaxed text-muted">
          <p><strong className="text-ink">Ví dụ:</strong> {scenario.example}</p>
          <p><strong className="text-ink">Tóm tắt:</strong> {scenario.summary}</p>
          <ul className="list-disc space-y-1 pl-5">
            {scenario.notes.map((n) => (
              <li key={n}>{n}</li>
            ))}
          </ul>
          <p>
            <strong className="text-ink">Đổng lực của lộ:</strong> {cittaName(j.vi)} — <span className="pali" lang="pi">{j.pali}</span>, {VEDANA_LABEL[j.vedana].vi.toLowerCase()}; {formula.terms.map((t) => t.label).join(' + ')} = {formula.fixedTotal} tâm sở cố định
            {formula.optional.length > 0 ? `, thêm ${formula.optional.length} tâm sở bất định` : ''}.
          </p>
          <p><strong className="text-ink">Dữ liệu:</strong> {ROLE_INFO.javana.desc}</p>
          <button type="button" onClick={onReset} className="min-h-9 font-medium text-teal hover:underline">Về kịch bản mặc định</button>
        </div>
      ) : null}
    </Card>
  )
}
