// Tab 3 — Đối chiếu song song: hai cách phản ứng (bất thiện và thiện) trước cùng
// một chỗ chuyển tiếp Ý môn khai ý → Đổng lực #1. Mọi con số lấy từ dữ liệu.

import { useEffect, useMemo, useState } from 'react'

import { readHashParams, useStore } from '../../app/store'
import { Card, Chip, Pill, TONE_STYLE, cx } from '../../components/ui'
import { CetasikaMap, MapLegend } from '../../components/CetasikaMap'
import type { CellMark } from '../../components/CetasikaCell'
import { CittaDetail } from '../../components/DetailPanels'
import { BHUMI_LABEL, CITTAS, VEDANA_LABEL, cittaFormula, getCetasika, presenceNote } from '../../data/doctrine'
import type { RawCitta } from '../../data/raw-types'
import { JAVANA_TONE_LABEL, manoScenario, toneOfJavana, vithiFormula } from '../../data/vithi'
import { capitalize, cittaName, cittaShort, factorInline, factorName } from '../../data/names'
import type { JavanaTone, MindJavana, VithiScenario } from '../../data/vithi'

const KUSALA: MindJavana[] = ['055', '057', '059', '061']
const AKUSALA: { tone: Exclude<JavanaTone, 'kusala'>; ids: MindJavana[]; vi: string }[] = [
  { tone: 'lobha', ids: ['001', '003'], vi: 'Tham căn' },
  { tone: 'dosa', ids: ['009', '010'], vi: 'Sân căn' },
  { tone: 'moha', ids: ['011', '012'], vi: 'Si căn' },
]
const ALL_MIND: MindJavana[] = [...AKUSALA.flatMap((g) => g.ids), ...KUSALA]

export const COMPARE_DEFAULT: { bad: MindJavana; good: MindJavana } = { bad: '009', good: '055' }

interface Side {
  key: 'bad' | 'good'
  javanaId: MindJavana
  citta: RawCitta
  tone: JavanaTone
  scenario: VithiScenario
  kym: VithiScenario['moments'][number]
  j1: VithiScenario['moments'][number]
  added: string[]
}

function buildSide(key: 'bad' | 'good', javanaId: MindJavana): Side {
  const scenario = manoScenario(javanaId, { tada: false, atita: 0 })
  const kym = scenario.moments.find((m) => m.role === 'manoAvajjana')
  const j1 = scenario.moments.find((m) => m.role === 'javana')
  if (!kym || !j1) throw new Error('Lộ ý môn thiếu sát-na Khán ý môn hoặc Đổng lực')
  const before = new Set([...kym.citta.always, ...kym.citta.sometimes])
  return {
    key,
    javanaId,
    citta: j1.citta,
    tone: toneOfJavana(j1.citta),
    scenario,
    kym,
    j1,
    added: j1.citta.always.filter((id) => !before.has(id)),
  }
}

const names = (ids: readonly string[]): string => ids.map((id) => factorName(getCetasika(id).vi)).join(', ')

export function CompareTab() {
  const { reducedMotion } = useStore()
  const [pick, setPick] = useState(COMPARE_DEFAULT)
  const [showShared, setShowShared] = useState(true)
  const [detail, setDetail] = useState<string | null>(null)

  // Liên kết từ màn khác: #/compare?a=009&b=055
  useEffect(() => {
    const onHash = () => {
      if (window.location.hash.indexOf('#/compare') !== 0) return
      const p = readHashParams()
      const a = p.get('a')
      const b = p.get('b')
      if (!a && !b) return
      setPick((cur) => {
        const next = { ...cur }
        if (a && (ALL_MIND as string[]).includes(a)) {
          if (toneOfJavana(CITTAS.find((c) => c.id === a) ?? CITTAS[0]) === 'kusala') next.good = a as MindJavana
          else next.bad = a as MindJavana
        }
        if (b && (ALL_MIND as string[]).includes(b)) {
          if (toneOfJavana(CITTAS.find((c) => c.id === b) ?? CITTAS[0]) === 'kusala') next.good = b as MindJavana
          else next.bad = b as MindJavana
        }
        return next
      })
    }
    onHash()
    window.addEventListener('hashchange', onHash)
    return () => window.removeEventListener('hashchange', onHash)
  }, [])

  const left = useMemo(() => buildSide('bad', pick.bad), [pick.bad])
  const right = useMemo(() => buildSide('good', pick.good), [pick.good])
  const shared = useMemo(() => left.kym.citta.always.filter((id) => left.citta.always.includes(id) && right.citta.always.includes(id)), [left, right])
  const badOnly = useMemo(() => left.citta.always.filter((id) => !right.citta.always.includes(id)), [left, right])
  const goodOnly = useMemo(() => right.citta.always.filter((id) => !left.citta.always.includes(id)), [left, right])
  const ids = useMemo(() => new Set([...shared, ...badOnly, ...goodOnly]), [shared, badOnly, goodOnly])

  const markLeft = (id: string): CellMark => (left.citta.always.includes(id) ? (shared.includes(id) && showShared ? 'always' : badOnly.includes(id) ? 'added' : showShared ? 'always' : 'never') : left.citta.sometimes.includes(id) ? 'sometimes' : 'never')
  const markRight = (id: string): CellMark => (right.citta.always.includes(id) ? (shared.includes(id) && showShared ? 'always' : goodOnly.includes(id) ? 'added' : showShared ? 'always' : 'never') : right.citta.sometimes.includes(id) ? 'sometimes' : 'never')
  const showDetail = (id: string) => setDetail((d) => (d === id ? null : id))

  return (
    <div className="space-y-4">
      <div>
        <h1 className="text-xl font-semibold tracking-tight">Đối chiếu song song</h1>
        <p className="text-sm text-muted">
          Cùng một cảnh pháp đi vào ý môn: một lần tâm phản ứng bằng <strong className="text-bad">bất thiện</strong>, một lần bằng <strong className="text-good">thiện</strong>. Khác nhau chỉ ở sát-na Đổng lực.
        </p>
      </div>

      <Card className="p-4">
        <div className="grid gap-4 md:grid-cols-2">
          <div>
            <h2 className="mb-1.5 flex items-center gap-2 text-sm font-semibold">
              <span aria-hidden className="size-2.5 rounded-full bg-bad" />
              Bên trái · Đổng lực bất thiện
            </h2>
            <div className="space-y-2">
              {AKUSALA.map((g) => (
                <div key={g.tone} role="group" aria-label={`Đổng lực ${g.vi}`}>
                  <p className="mb-1 text-xs text-muted">{g.vi}</p>
                  <div className="flex flex-wrap gap-1.5">
                    {g.ids.map((id) => {
                      const c = CITTAS.find((x) => x.id === id)
                      return c ? (
                        <Chip key={id} active={pick.bad === id} onClick={() => setPick((p) => ({ ...p, bad: id }))} title={cittaName(c.vi)} aria-label={cittaName(c.vi)} className={pick.bad === id ? '!border-bad !bg-bad !text-white' : ''}>
                          {capitalize(cittaShort(c.vi))}
                        </Chip>
                      ) : null
                    })}
                  </div>
                </div>
              ))}
            </div>
          </div>
          <div>
            <h2 className="mb-1.5 flex items-center gap-2 text-sm font-semibold">
              <span aria-hidden className="size-2.5 rounded-full bg-good" />
              Bên phải · Đổng lực thiện
            </h2>
            <p className="mb-1 text-xs text-muted">Dục giới đại thiện</p>
            <div role="group" aria-label="Đổng lực thiện" className="flex flex-wrap gap-1.5">
              {KUSALA.map((id) => {
                const c = CITTAS.find((x) => x.id === id)
                return c ? (
                  <Chip key={id} active={pick.good === id} onClick={() => setPick((p) => ({ ...p, good: id }))} title={cittaName(c.vi)} aria-label={cittaName(c.vi)} className={pick.good === id ? '!border-good !bg-good !text-white' : ''}>
                    {capitalize(cittaShort(c.vi))}
                  </Chip>
                ) : null
              })}
            </div>
            <p className="mt-2 text-xs text-muted">Đại thiện thọ ưu không có trong giáo lý: tâm thiện luôn là thọ hỷ hoặc thọ xả, còn Sân căn luôn là thọ ưu.</p>
          </div>
        </div>
      </Card>

      {/* Ngưỡng chung */}
      <Card className="p-4">
        <h2 className="text-sm font-semibold">Điểm xuất phát chung — Ý môn khai ý <span className="pali font-normal text-muted" lang="pi">manodvārāvajjana</span></h2>
        <ol className="mt-2 flex flex-wrap items-stretch gap-1.5 text-xs" aria-label="Các sát-na hộ kiếp dẫn vào lộ ý môn">
          {left.scenario.moments.filter((m) => m.role !== 'javana' && m.role !== 'tada' && m.label !== 'Hộ kiếp (sau lộ)').map((m) => (
            <li key={m.index} className="flex items-center gap-1.5">
              <span className={cx('flex min-h-12 flex-col justify-center rounded-xl border-2 px-2.5 py-1', m.role === 'manoAvajjana' ? 'border-teal bg-teal-soft text-teal' : 'border-line-strong bg-sunken')}>
                <span className="font-semibold">{m.label}</span>
                <span className="num text-muted">{cittaShort(m.citta.vi).replace(/^./, (x) => x.toUpperCase())} · {m.citta.always.length} cố định</span>
              </span>
              <span aria-hidden className="text-faint">→</span>
            </li>
          ))}
          <li className="flex items-center">
            <span className="flex min-h-12 items-center rounded-xl border-2 border-dashed border-ink/30 px-2.5 py-1 font-semibold">Rẽ hai hướng ↓</span>
          </li>
        </ol>
        <p className="mt-2 text-xs text-muted">
          Khán ý môn là tâm vô nhân: chỉ 11 tâm sở cố định (7 Biến hành + Tầm, Tứ, Thắng giải, Cần), không có tâm sở bất thiện lẫn tịnh hảo. Hai bên bắt đầu giống hệt nhau cho đến sát-na Đổng lực #1.
        </p>
      </Card>

      <div className="grid gap-4 md:grid-cols-2">
        <SidePanel side={left} reducedMotion={reducedMotion} />
        <SidePanel side={right} reducedMotion={reducedMotion} />
      </div>

      <Card className="p-4">
        <h2 className="text-base font-semibold">Đặt cạnh nhau</h2>
        <p className="text-sm text-muted">Vị trí 52 ô tâm sở giống hệt nhau ở hai bảng; chỉ ô khác nhau giữa hai bên được đóng khung đậm.</p>
        <div className="mt-2 flex flex-wrap items-center gap-2">
          <button type="button" role="switch" aria-checked={showShared} onClick={() => setShowShared((v) => !v)} className={cx('inline-flex min-h-10 items-center gap-2 rounded-full border px-3 text-sm font-medium', showShared ? 'border-teal bg-teal text-white' : 'border-line-strong bg-surface hover:bg-sunken')}>
            Hiện cả tâm sở chung ({shared.length})
          </button>
          <span className="text-xs text-muted">Bấm một ô để xem tâm sở đó có ở bên nào.</span>
        </div>
        <div className="mt-3 grid gap-4 lg:grid-cols-2">
          <div>
            <h3 className={cx('mb-1 text-sm font-semibold', TONE_STYLE[left.tone].text)}>{cittaName(left.citta.vi)}</h3>
            <CetasikaMap markOf={markLeft} selectedId={detail} onSelect={showDetail} dense label={`52 tâm sở của ${cittaName(left.citta.vi)}`} />
          </div>
          <div>
            <h3 className={cx('mb-1 text-sm font-semibold', TONE_STYLE[right.tone].text)}>{cittaName(right.citta.vi)}</h3>
            <CetasikaMap markOf={markRight} selectedId={detail} onSelect={showDetail} dense label={`52 tâm sở của ${cittaName(right.citta.vi)}`} />
          </div>
        </div>
        {detail && ids.has(detail) ? <CompareDetail id={detail} left={left} right={right} onClose={() => setDetail(null)} /> : null}
        <div className="mt-3"><MapLegend added /></div>
      </Card>

      <Card className="p-4">
        <h2 className="text-base font-semibold">Khác nhau ở đâu</h2>
        <div className="mt-2 grid gap-3 text-sm sm:grid-cols-3">
          <div className="rounded-xl bg-sunken/70 px-3 py-2">
            <div className="text-xs text-muted">Có ở cả hai bên ({shared.length})</div>
            <p className="mt-0.5">{capitalize(names(shared))}.</p>
          </div>
          <div className={cx('rounded-xl px-3 py-2', TONE_STYLE[left.tone].bg, TONE_STYLE[left.tone].text)}>
            <div className="text-xs opacity-80">Chỉ bên bất thiện ({badOnly.length})</div>
            <p className="mt-0.5">{badOnly.length ? capitalize(names(badOnly)) : 'Không có'}.</p>
          </div>
          <div className={cx('rounded-xl px-3 py-2', TONE_STYLE[right.tone].bg, TONE_STYLE[right.tone].text)}>
            <div className="text-xs opacity-80">Chỉ bên thiện ({goodOnly.length})</div>
            <p className="mt-0.5">{goodOnly.length ? capitalize(names(goodOnly)) : 'Không có'}.</p>
          </div>
        </div>
        <DoctrineNotes left={left} right={right} shared={shared} />
      </Card>
    </div>
  )
}

function SidePanel({ side, reducedMotion }: { side: Side; reducedMotion: boolean }) {
  const s = TONE_STYLE[side.tone]
  const formula = cittaFormula(side.citta)
  const [open, setOpen] = useState(false)
  const prev = side.kym.citta.always
  const kept = side.citta.always.filter((id) => prev.includes(id))
  return (
    <Card className={cx('border-2 p-4', s.border)} aria-live="polite">
      <div className="flex flex-wrap items-center gap-1.5">
        <Pill tone={side.tone === 'kusala' ? 'good' : 'bad'}>{side.tone === 'kusala' ? 'Thiện' : 'Bất thiện'}</Pill>
        <Pill>{JAVANA_TONE_LABEL[side.tone]}</Pill>
        <Pill>{VEDANA_LABEL[side.citta.vedana].vi}</Pill>
      </div>
      <h2 className={cx('mt-1.5 text-lg font-semibold leading-snug', s.text)}>{cittaName(side.citta.vi)}</h2>
      <p className="pali text-sm" lang="pi">{side.citta.pali}</p>

      <ol className="mt-3 space-y-1.5" aria-label={`Chỗ chuyển tiếp ${side.kym.label} sang ${side.j1.label}`}>
        <li className="flex items-center gap-2 text-sm">
          <span className="w-24 shrink-0 text-xs text-muted">{side.kym.label}</span>
          <span className="min-w-0 flex-1 truncate">{cittaShort(side.kym.citta.vi)}</span>
          <span className="num shrink-0 text-xs text-muted">{side.kym.citta.always.length} cố định</span>
        </li>
        <li className="flex items-center gap-2 text-sm">
          <span className="w-24 shrink-0 text-xs text-muted">{side.j1.label}</span>
          <span className={cx('min-w-0 flex-1 truncate font-semibold', s.text)}>{cittaShort(side.citta.vi)}</span>
          <span className="num shrink-0 text-xs font-semibold">{side.citta.always.length} cố định</span>
        </li>
      </ol>
      <p className="num mt-1 text-xs text-muted">{vithiFormula(side.scenario)}</p>

      <div className={cx('mt-3 rounded-xl px-3 py-2 text-sm', s.bg, !reducedMotion && 'animate-[fade-in_180ms_ease-out]')} key={side.javanaId}>
        <p>
          <strong>+ {side.added.length} mới sanh ở Đổng lực #1:</strong> {names(side.added)}.
        </p>
        <p className="mt-1">
          <strong>= {kept.length} giữ nguyên</strong> từ Khán ý môn ({names(kept)}).
        </p>
        <p className="mt-1 text-muted">
          <strong className={s.text}>Công thức:</strong> {formula.terms.map((t) => t.label).join(' + ')} = {formula.fixedTotal} cố định
          {formula.optional.length > 0 ? `; bất định: ${formula.optional.map((c) => factorInline(c.vi)).join(', ')}` : ''}.
        </p>
        <p className="mt-1 text-muted">Bảy Đổng lực #1–#7 đều là tâm này; nghiệp được tạo ở đây.</p>
      </div>

      <button type="button" aria-expanded={open} onClick={() => setOpen((o) => !o)} className="mt-2 inline-flex min-h-10 items-center gap-1 text-sm font-medium text-teal hover:underline">
        {open ? 'Ẩn thông tin tâm' : 'Xem ghi chú, ví dụ của tâm này'}
      </button>
      {open ? (
        <div className="mt-1">
          <CittaDetail citta={side.citta} />
        </div>
      ) : null}
    </Card>
  )
}

function CompareDetail({ id, left, right, onClose }: { id: string; left: Side; right: Side; onClose: () => void }) {
  const c = getCetasika(id)
  const inLeft = left.citta.always.includes(id) ? 'cố định' : left.citta.sometimes.includes(id) ? 'bất định' : 'không có'
  const inRight = right.citta.always.includes(id) ? 'cố định' : right.citta.sometimes.includes(id) ? 'bất định' : 'không có'
  return (
    <div className="mt-3 rounded-2xl border border-teal/40 bg-surface p-3 text-sm" role="region" aria-label="So sánh một tâm sở ở hai bên">
      <div className="flex flex-wrap items-start justify-between gap-2">
        <div>
          <h3 className="font-semibold">
            {factorName(c.vi)} <span className="pali font-normal text-muted" lang="pi">{c.pali}</span>
          </h3>
          <p className="text-muted">{presenceNote(c)}.</p>
        </div>
        <button type="button" onClick={onClose} className="min-h-9 text-sm font-medium text-teal hover:underline">Đóng</button>
      </div>
      <div className="mt-2 grid gap-2 sm:grid-cols-2">
        <p className={cx('rounded-lg px-2.5 py-1.5', TONE_STYLE[left.tone].bg, TONE_STYLE[left.tone].text)}>
          <strong>{capitalize(cittaShort(left.citta.vi))}:</strong> {inLeft}
        </p>
        <p className={cx('rounded-lg px-2.5 py-1.5', TONE_STYLE[right.tone].bg, TONE_STYLE[right.tone].text)}>
          <strong>{capitalize(cittaShort(right.citta.vi))}:</strong> {inRight}
        </p>
      </div>
      <p className="mt-2 text-muted">{c.desc}</p>
    </div>
  )
}

function DoctrineNotes({ left, right, shared }: { left: Side; right: Side; shared: string[] }) {
  const dosaLeft = left.citta.always.includes('DOSA')
  const lobhaLeft = left.citta.always.includes('LOBHA')
  const mohaLeft = left.citta.always.includes('MOHA')
  return (
    <ul className="mt-3 list-disc space-y-1.5 pl-5 text-sm leading-relaxed text-muted">
      <li>
        <strong className="text-ink">Thiện và bất thiện không đồng sanh.</strong> Trong 121 tâm, không tâm nào vừa có tâm sở bất thiện vừa có tâm sở tịnh hảo. Bên trái có {left.citta.always.filter((id) => getCetasika(id).group === 'akusala').length} tâm sở bất thiện và 0 tâm sở tịnh hảo; bên phải có 0 tâm sở bất thiện và {right.citta.always.filter((id) => getCetasika(id).group === 'sobhana').length} tâm sở tịnh hảo.
      </li>
      <li>
        <strong className="text-ink">Thọ và Hỷ.</strong> {dosaLeft ? 'Sân căn luôn thọ ưu (domanassa) nên không có Hỷ. ' : ''}{right.citta.vedana === 'joy' ? 'Tâm thiện đang chọn thọ hỷ' : 'Tâm thiện đang chọn thọ xả'}
        {right.citta.always.includes('PITI') ? ` và có Hỷ (tâm ${BHUMI_LABEL[right.citta.bhumi].vi.toLowerCase()})` : ', không có Hỷ'}.
      </li>
      <li>
        <strong className="text-ink">Phóng dật và Tà kiến không chỉ của một căn.</strong> Phóng dật thuộc 4 Si phần nên có trong cả 12 tâm bất thiện (Tham, Sân và Si), không riêng tâm Si; Tà kiến có trong 4 tâm Tham hợp tà
        {mohaLeft && left.citta.always.includes('VICIKICCHA') ? '; còn Hoài nghi chỉ có ở một tâm duy nhất trong 121 tâm' : lobhaLeft && left.citta.always.includes('DITTHI') ? ' — tâm đang chọn là một trong số đó' : ''}.
      </li>
      <li>
        <strong className="text-ink">Bảy Biến hành có ở mọi bên.</strong> Xúc, Thọ, Tưởng, Tư, Nhất hành, Mạng quyền, Tác ý có trong Khán ý môn, trong Đổng lực bất thiện và cả trong Đổng lực thiện. Tổng cộng hai bên có {shared.length} tâm sở cố định giống nhau{shared.length === 7 ? ' — đúng bảy Biến hành' : `: ${names(shared)}`}.
      </li>
      <li>
        <strong className="text-ink">Bất định không sanh cùng lúc.</strong> Tật, Lận, Hối: mỗi tâm Sân chỉ có đúng một. Giới phần (Chánh ngữ, Chánh nghiệp, Chánh mạng) và Vô lượng phần (Bi, Tùy hỷ): mỗi lúc chỉ sanh một tâm sở. Bảng chỉ đánh dấu nét đứt cho các tâm sở này.
      </li>
    </ul>
  )
}
