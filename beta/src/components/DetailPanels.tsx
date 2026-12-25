// Ngăn kéo chi tiết (Progressive Disclosure): Tứ tướng của một tâm sở và thông tin
// đầy đủ của một tâm — chỉ mở khi người học chọn.

import type { ReactNode } from 'react'

import type { Cetasika, Citta } from '../data/doctrine'
import {
  AKUSALA_SUB_LABEL,
  BHUMI_LABEL,
  KIND_LABEL,
  SOBHANA_SUB_LABEL,
  VEDANA_LABEL,
  cittaFormula,
  cittasWith,
  getCetasika,
  sometimesRule,
} from '../data/doctrine'
import { GROUP_STYLE, GroupBadge, Pali, Pill, TermLabel, cx } from './ui'
import { cittaName, factorName, tidyNote } from '../data/names'

const TU_TUONG: { key: keyof Cetasika['tuTuong']; vi: string; pali: string }[] = [
  { key: 'trangThai', vi: 'Trạng thái', pali: 'lakkhaṇa' },
  { key: 'phanSu', vi: 'Phận sự', pali: 'rasa' },
  { key: 'thanhTuu', vi: 'Thành tựu', pali: 'paccupaṭṭhāna' },
  { key: 'nhanGan', vi: 'Nhân gần', pali: 'padaṭṭhāna' },
]

export function CetasikaDetail({ cetasika, state, note, onSeeCittas }: { cetasika: Cetasika; state?: 'always' | 'sometimes' | 'never'; note?: string; onSeeCittas?: () => void }) {
  const g = GROUP_STYLE[cetasika.group]
  const sub = cetasika.sub
  const subLabel = sub ? ((AKUSALA_SUB_LABEL as Record<string, string>)[sub] ?? (SOBHANA_SUB_LABEL as Record<string, string>)[sub]) : null
  const total = cittasWith(cetasika.id).length
  return (
    <div className="space-y-3">
      <div>
        <div className="flex flex-wrap items-center gap-1.5">
          <GroupBadge group={cetasika.group} />
          {subLabel ? <Pill tone="neutral">{subLabel}</Pill> : null}
          {state === 'always' ? <Pill tone="good">Cố định trong tâm đang chọn</Pill> : null}
          {state === 'sometimes' ? <Pill tone="warn">Bất định trong tâm đang chọn</Pill> : null}
          {state === 'never' ? <Pill>Không phối hợp với tâm đang chọn</Pill> : null}
        </div>
        <h3 className={cx('mt-1.5 text-xl font-semibold', g.text)}>
          {factorName(cetasika.vi)} <Pali className="text-base">{cetasika.pali}</Pali>
        </h3>
        <p className="text-xs text-muted">
          Thứ tự {cetasika.order}/52{cetasika.ipa ? <> · IPA <span className="font-mono">{cetasika.ipa}</span></> : null} · có trong{' '}
          <strong className="num text-ink">{total}</strong> tâm
        </p>
      </div>

      <dl className="grid gap-2.5 sm:grid-cols-2">
        {TU_TUONG.map((t) => (
          <div key={t.key} className="rounded-xl bg-sunken/70 px-3 py-2">
            <TermLabel vi={t.vi} pali={t.pali} />
            <dd className="mt-0.5 text-sm leading-snug">{cetasika.tuTuong[t.key]}</dd>
          </div>
        ))}
      </dl>

      <div className="space-y-1 text-sm leading-relaxed">
        <p>{cetasika.desc}</p>
        {cetasika.descPali ? <p className="pali text-muted" lang="pi">{cetasika.descPali}</p> : null}
        {note ? <p className="rounded-xl border border-dashed border-line-strong px-3 py-2 text-muted">Ghi chú trong tâm đang chọn: {tidyNote(note)}</p> : null}
      </div>

      {onSeeCittas ? (
        <button type="button" onClick={onSeeCittas} className="inline-flex min-h-10 items-center gap-1 text-sm font-medium text-teal hover:underline">
          Xem {total} tâm có tâm sở này →
        </button>
      ) : null}
    </div>
  )
}

export function CittaDetail({ citta, footer }: { citta: Citta; footer?: ReactNode }) {
  const formula = cittaFormula(citta)
  const rule = sometimesRule(citta)
  return (
    <div className="space-y-3 text-sm leading-relaxed">
      <div className="flex flex-wrap gap-1.5">
        <Pill tone={citta.bhumi === 'akusala' ? 'bad' : citta.bhumi === 'ahetuka' ? 'neutral' : 'good'}>
          {BHUMI_LABEL[citta.bhumi].vi} <span className="pali" lang="pi">{BHUMI_LABEL[citta.bhumi].pali}</span>
        </Pill>
        <Pill>{KIND_LABEL[citta.kind]}</Pill>
        <Pill>
          {VEDANA_LABEL[citta.vedana].vi} <span className="pali" lang="pi">{VEDANA_LABEL[citta.vedana].pali}</span>
        </Pill>
      </div>
      <p className="font-medium text-ink">{cittaName(citta.vi)}</p>
      {citta.note ? <p>{tidyNote(citta.note)}</p> : null}
      {citta.examples.length > 0 ? (
        <div>
          <h4 className="text-xs font-medium tracking-wide text-muted">Ví dụ</h4>
          <ul className="mt-1 list-disc space-y-0.5 pl-5">
            {citta.examples.map((e) => (
              <li key={e}>{e}</li>
            ))}
          </ul>
        </div>
      ) : null}
      {citta.kamma.length > 0 ? (
        <div>
          <h4 className="text-xs font-medium tracking-wide text-muted">Nghiệp</h4>
          <ul className="mt-1 list-disc space-y-0.5 pl-5">
            {citta.kamma.map((e) => (
              <li key={e}>{e}</li>
            ))}
          </ul>
        </div>
      ) : null}
      {rule ? <p className="rounded-xl border border-dashed border-line-strong px-3 py-2 text-muted">{rule.vi}</p> : null}
      {formula.optional.length > 0 && !rule ? (
        <p className="rounded-xl border border-dashed border-line-strong px-3 py-2 text-muted">
          Tâm sở bất định: {formula.optional.map((c) => factorName(getCetasika(c.id).vi)).join(', ')}.
        </p>
      ) : null}
      {footer}
    </div>
  )
}
