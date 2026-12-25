import type { ReactNode } from 'react'

import type { AssocState, Cetasika } from '../data/doctrine'
import { GROUP_LABEL } from '../data/doctrine'
import { GROUP_STYLE, cx } from './ui'
import { factorName } from '../data/names'

export type CellMark = AssocState | 'added' | 'removed'

const MARK_STYLE: Record<CellMark, string> = {
  always: 'border-2',
  // Bất định: nền nhạt + viền nét đứt (khác cố định ở CẢ hình thức lẫn màu).
  sometimes: 'border-2 border-dashed',
  // Không liên quan: làm mờ nhưng giữ nguyên vị trí.
  never: 'border border-line bg-sunken text-faint opacity-70',
  added: 'border-2 ring-2 ring-good ring-offset-1 ring-offset-surface',
  removed: 'border-2 border-dashed opacity-80',
}

export function markLabel(mark: CellMark): string {
  switch (mark) {
    case 'always':
      return 'cố định'
    case 'sometimes':
      return 'bất định'
    case 'never':
      return 'không liên quan'
    case 'added':
      return 'mới sanh'
    case 'removed':
      return 'vừa tắt'
  }
}

interface CetasikaCellProps {
  cetasika: Cetasika
  mark: CellMark
  selected?: boolean
  onClick?: () => void
  /** Hậu tố hiển thị bên phải ô, ví dụ dấu + hoặc −. */
  badge?: ReactNode
  /** Chế độ gọn cho màn hẹp. */
  dense?: boolean
  title?: string
}

export function CetasikaCell({ cetasika, mark, selected, onClick, badge, dense, title }: CetasikaCellProps) {
  const g = GROUP_STYLE[cetasika.group]
  const dim = mark === 'never'
  const content = (
    <>
      <span className="flex min-w-0 items-baseline gap-1.5">
        <span className={cx('truncate font-medium', dense ? 'text-[0.8125rem]' : 'text-sm')}>{factorName(cetasika.vi)}</span>
      </span>
      {dense ? null : (
        <span className={cx('pali block truncate text-[0.6875rem] leading-tight', dim ? 'text-faint' : 'opacity-80')} lang="pi">
          {cetasika.pali}
        </span>
      )}
      {badge ? <span className="num absolute right-1 top-0.5 text-sm font-bold leading-none">{badge}</span> : null}
    </>
  )
  const className = cx(
    'relative block min-w-0 rounded-lg px-2 text-left transition-[background-color,border-color,opacity,box-shadow]',
    dense ? 'py-1' : 'py-1.5',
    dim ? '' : cx(g.bg, g.text, g.border),
    MARK_STYLE[mark],
    selected && 'outline-2 outline-offset-1 outline-teal',
    onClick && 'hover:border-ink/40',
  )
  const label = `${factorName(cetasika.vi)} (${cetasika.pali}) — nhóm ${GROUP_LABEL[cetasika.group].vi.toLowerCase()}, ${markLabel(mark)}`
  if (!onClick) {
    return (
      <div className={className} title={title ?? label} aria-label={label}>
        {content}
      </div>
    )
  }
  return (
    <button type="button" className={className} aria-label={label} title={title ?? label} aria-pressed={selected} onClick={onClick}>
      {content}
    </button>
  )
}
