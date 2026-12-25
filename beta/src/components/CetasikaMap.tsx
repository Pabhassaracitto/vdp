// "Bản đồ không gian" 52 tâm sở: vị trí 52 ô LUÔN cố định theo 4 nhóm lớn và các
// nhóm nhỏ, ở mọi màn hình và mọi chế độ — chỉ trạng thái (màu, viền, độ mờ) đổi.

import type { ReactNode } from 'react'

import type { Cetasika, CetasikaGroup } from '../data/doctrine'
import { AKUSALA_SUB_LABEL, CETASIKAS, GROUP_LABEL, SOBHANA_SUB_LABEL } from '../data/doctrine'
import type { AkusalaSubGroup, SobhanaSubGroup } from '../data/raw-types'
import type { CellMark } from './CetasikaCell'
import { CetasikaCell } from './CetasikaCell'
import { GROUP_STYLE, cx } from './ui'

interface Block {
  key: string
  label: string | null
  ids: string[]
}

export interface MapSection {
  group: CetasikaGroup
  title: string
  pali: string
  count: number
  /** Xếp cạnh nhau (nhiều cột) hay một cột. */
  columns: boolean
  blocks: Block[]
}

const idsOf = (pred: (c: Cetasika) => boolean): string[] => CETASIKAS.filter(pred).map((c) => c.id)

export const MAP_SECTIONS: MapSection[] = [
  {
    group: 'sabbacittasadharana',
    title: '7 Biến hành',
    pali: 'Sabbacittasādhāraṇa',
    count: 7,
    columns: false,
    blocks: [{ key: 'sabba', label: null, ids: idsOf((c) => c.group === 'sabbacittasadharana') }],
  },
  {
    group: 'pakinnaka',
    title: '6 Biệt cảnh',
    pali: 'Pakiṇṇaka',
    count: 6,
    columns: false,
    blocks: [{ key: 'pakin', label: null, ids: idsOf((c) => c.group === 'pakinnaka') }],
  },
  {
    group: 'akusala',
    title: '14 Bất thiện',
    pali: 'Akusala',
    count: 14,
    columns: true,
    blocks: (['moha_group', 'lobha_group', 'dosa_group', 'thina_group', 'vicikiccha'] as AkusalaSubGroup[]).map((sub) => ({
      key: sub,
      label: `${idsOf((c) => c.sub === sub).length} ${AKUSALA_SUB_LABEL[sub]}`,
      ids: idsOf((c) => c.sub === sub),
    })),
  },
  {
    group: 'sobhana',
    title: '25 Tịnh hảo',
    pali: 'Sobhana',
    count: 25,
    columns: true,
    blocks: (['sobhana_sadharana', 'viriya_group', 'appamanna', 'panna'] as SobhanaSubGroup[]).map((sub) => ({
      key: sub,
      label: `${idsOf((c) => c.sub === sub).length} ${SOBHANA_SUB_LABEL[sub]}`,
      ids: idsOf((c) => c.sub === sub),
    })),
  },
]

const byId = new Map(CETASIKAS.map((c) => [c.id, c]))

export interface CetasikaMapProps {
  /** Trạng thái của từng ô (mặc định: không liên quan). */
  markOf: (id: string) => CellMark
  selectedId?: string | null
  onSelect?: (id: string) => void
  /** Dấu phụ trên ô. */
  badgeOf?: (id: string) => ReactNode
  /** Chú thích thêm dưới tiêu đề mỗi nhóm lớn (ví dụ "5 / 25 tâm sở"). */
  noteOf?: (group: CetasikaGroup) => ReactNode
  /** Ẩn hàng tiêu đề nhóm nhỏ ở chế độ gọn. */
  dense?: boolean
  className?: string
  label?: string
}

export function CetasikaMap({ markOf, selectedId, onSelect, badgeOf, noteOf, dense, className, label = 'Bản đồ 52 tâm sở' }: CetasikaMapProps) {
  return (
    <div className={cx('grid grid-cols-1 gap-3 sm:grid-cols-2', className)} role="group" aria-label={label}>
      {MAP_SECTIONS.map((section) => {
        const g = GROUP_STYLE[section.group]
        return (
          <section
            key={section.group}
            aria-label={`${section.title} (${section.pali})`}
            className={cx('min-w-0 rounded-2xl border bg-surface p-3', g.border, section.group === 'sobhana' && 'sm:col-span-2', section.group === 'akusala' && 'sm:col-span-2')}
          >
            <header className="mb-2 flex flex-wrap items-baseline justify-between gap-x-3 gap-y-0.5">
              <h3 className={cx('text-sm font-semibold', g.text)}>
                {section.title} <span className="pali font-normal text-muted" lang="pi">{section.pali}</span>
              </h3>
              {noteOf ? <span className="num text-xs text-muted">{noteOf(section.group)}</span> : null}
            </header>
            <div className={cx('grid gap-x-3 gap-y-2', section.columns ? 'grid-cols-2 lg:grid-cols-4' : 'grid-cols-1')}>
              {section.blocks.map((block) => (
                <div key={block.key} className="min-w-0">
                  {block.label ? <h4 className="mb-1 text-xs font-medium text-muted">{block.label}</h4> : null}
                  <ul className={cx('grid gap-1', !section.columns && section.group === 'sabbacittasadharana' && 'grid-cols-2 min-[420px]:grid-cols-3', !section.columns && section.group === 'pakinnaka' && 'grid-cols-2 min-[420px]:grid-cols-3', section.columns && 'grid-cols-1')}>
                    {block.ids.map((id) => {
                      const cetasika = byId.get(id)
                      if (!cetasika) return null
                      return (
                        <li key={id} className="min-w-0">
                          <CetasikaCell
                            cetasika={cetasika}
                            mark={markOf(id)}
                            selected={selectedId === id}
                            onClick={onSelect ? () => onSelect(id) : undefined}
                            badge={badgeOf?.(id)}
                            dense={dense}
                          />
                        </li>
                      )
                    })}
                  </ul>
                </div>
              ))}
            </div>
          </section>
        )
      })}
    </div>
  )
}

export function MapLegend({ extra, added }: { extra?: ReactNode; added?: boolean }) {
  return (
    <div className="flex flex-wrap items-center gap-x-4 gap-y-1.5 text-xs text-muted" aria-label="Chú giải">
      <span className="inline-flex items-center gap-1.5">
        <span aria-hidden className="inline-block h-4 w-6 rounded border-2 border-g-sobhana/60 bg-g-sobhana-bg" />
        {added ? 'Cố định ở cả hai bên' : 'Cố định'} <span className="pali" lang="pi">(niyata)</span>
      </span>
      {added ? (
        <span className="inline-flex items-center gap-1.5">
          <span aria-hidden className="inline-block h-4 w-6 rounded border-2 border-g-sobhana/60 bg-g-sobhana-bg ring-2 ring-good ring-offset-1 ring-offset-surface" />
          Chỉ bên này có (cố định)
        </span>
      ) : null}
      <span className="inline-flex items-center gap-1.5">
        <span aria-hidden className="inline-block h-4 w-6 rounded border-2 border-dashed border-g-sobhana/60 bg-g-sobhana-bg" />
        Bất định <span className="pali" lang="pi">(aniyata)</span>
      </span>
      <span className="inline-flex items-center gap-1.5">
        <span aria-hidden className="inline-block h-4 w-6 rounded border border-line bg-sunken opacity-70" />
        Không liên quan (làm mờ, vẫn giữ chỗ)
      </span>
      {(['sabbacittasadharana', 'pakinnaka', 'akusala', 'sobhana'] as CetasikaGroup[]).map((g) => (
        <span key={g} className="inline-flex items-center gap-1.5">
          <span aria-hidden className={cx('inline-block size-2.5 rounded-full', GROUP_STYLE[g].dot)} />
          {GROUP_LABEL[g].vi}
        </span>
      ))}
      {extra}
    </div>
  )
}
