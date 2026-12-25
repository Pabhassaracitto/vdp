import type { ButtonHTMLAttributes, ReactNode } from 'react'
import type { CetasikaGroup, FormulaTerm } from '../data/doctrine'
import { GROUP_LABEL } from '../data/doctrine'

export const cx = (...parts: (string | false | null | undefined)[]): string => parts.filter(Boolean).join(' ')

export const GROUP_STYLE: Record<CetasikaGroup, { text: string; bg: string; border: string; dot: string }> = {
  sabbacittasadharana: { text: 'text-g-sabba', bg: 'bg-g-sabba-bg', border: 'border-g-sabba/40', dot: 'bg-g-sabba' },
  pakinnaka: { text: 'text-g-pakin', bg: 'bg-g-pakin-bg', border: 'border-g-pakin/40', dot: 'bg-g-pakin' },
  akusala: { text: 'text-g-akusala', bg: 'bg-g-akusala-bg', border: 'border-g-akusala/40', dot: 'bg-g-akusala' },
  sobhana: { text: 'text-g-sobhana', bg: 'bg-g-sobhana-bg', border: 'border-g-sobhana/40', dot: 'bg-g-sobhana' },
}

/** Màu cho từng lớp trong công thức cộng dồn. */
type CellColors = { text: string; bg: string; border: string; dot: string }
const AKUSALA_PART = { text: 'text-g-akusala', bg: 'bg-g-akusala-bg', border: 'border-g-akusala/40', dot: 'bg-g-akusala' }

export const LAYER_STYLE: Record<FormulaTerm['key'], CellColors> = {
  sabbacittasadharana: GROUP_STYLE.sabbacittasadharana,
  pakinnaka: GROUP_STYLE.pakinnaka,
  akusala: AKUSALA_PART,
  moha_group: AKUSALA_PART,
  lobha_group: { text: 'text-[#8a3f0e]', bg: 'bg-[#f8ecdf]', border: 'border-[#8a3f0e]/40', dot: 'bg-[#8a3f0e]' },
  dosa_group: { text: 'text-[#961f4a]', bg: 'bg-[#fae9ef]', border: 'border-[#961f4a]/40', dot: 'bg-[#961f4a]' },
  thina_group: { text: 'text-[#6e3d8c]', bg: 'bg-[#f2eaf8]', border: 'border-[#6e3d8c]/40', dot: 'bg-[#6e3d8c]' },
  vicikiccha: { text: 'text-[#4d4a1f]', bg: 'bg-[#f0efdd]', border: 'border-[#4d4a1f]/40', dot: 'bg-[#4d4a1f]' },
  sobhana_sadharana: { text: 'text-g-sobhana', bg: 'bg-g-sobhana-bg', border: 'border-g-sobhana/40', dot: 'bg-g-sobhana' },
  viriya_group: { text: 'text-[#16606b]', bg: 'bg-[#e2f0f1]', border: 'border-[#16606b]/40', dot: 'bg-[#16606b]' },
  appamanna: { text: 'text-[#2f6b2a]', bg: 'bg-[#e8f2e3]', border: 'border-[#2f6b2a]/40', dot: 'bg-[#2f6b2a]' },
  panna: { text: 'text-[#7a5a00]', bg: 'bg-[#f8f0d8]', border: 'border-[#7a5a00]/40', dot: 'bg-[#7a5a00]' },
}

export const TONE_STYLE = {
  kusala: { text: 'text-good', bg: 'bg-good-bg', border: 'border-good/45' },
  lobha: { text: 'text-[#8a3f0e]', bg: 'bg-[#f8ecdf]', border: 'border-[#8a3f0e]/45' },
  dosa: { text: 'text-bad', bg: 'bg-bad-bg', border: 'border-bad/45' },
  moha: { text: 'text-[#6e3d8c]', bg: 'bg-[#f2eaf8]', border: 'border-[#6e3d8c]/45' },
} as const

export function Pali({ children, className }: { children: ReactNode; className?: string }) {
  return <span className={cx('pali text-muted', className)} lang="pi">{children}</span>
}

export function Card({ children, className, as: Tag = 'section' }: { children: ReactNode; className?: string; as?: 'section' | 'div' | 'aside' }) {
  return <Tag className={cx('rounded-2xl border border-line bg-surface shadow-card', className)}>{children}</Tag>
}

export function SectionTitle({ children, hint, id }: { children: ReactNode; hint?: ReactNode; id?: string }) {
  return (
    <div className="mb-3">
      <h2 id={id} className="text-lg font-semibold tracking-tight">{children}</h2>
      {hint ? <p className="mt-0.5 text-sm text-muted">{hint}</p> : null}
    </div>
  )
}

type ButtonVariant = 'primary' | 'secondary' | 'ghost'

export function Button({ variant = 'secondary', className, ...rest }: ButtonHTMLAttributes<HTMLButtonElement> & { variant?: ButtonVariant }) {
  const base = 'inline-flex min-h-10 items-center justify-center gap-1.5 rounded-xl px-3.5 py-2 text-sm font-medium transition-colors disabled:cursor-not-allowed disabled:opacity-50'
  const styles: Record<ButtonVariant, string> = {
    primary: 'bg-teal text-white hover:bg-[#0c4b5a]',
    secondary: 'border border-line-strong bg-surface text-ink hover:bg-sunken',
    ghost: 'text-teal hover:bg-teal-soft',
  }
  return <button type="button" className={cx(base, styles[variant], className)} {...rest} />
}

export function Chip({ active, className, children, ...rest }: ButtonHTMLAttributes<HTMLButtonElement> & { active?: boolean }) {
  // Khi có aria-label, chữ hiển thị (có thể bị cắt bằng CSS) chỉ là bản rút gọn → ẩn khỏi trình đọc màn hình.
  return (
    <button
      type="button"
      aria-pressed={active}
      className={cx(
        'inline-flex min-h-9 items-center gap-1.5 rounded-full border px-3 py-1.5 text-sm transition-colors',
        active ? 'border-teal bg-teal text-white' : 'border-line-strong bg-surface text-ink hover:bg-sunken',
        className,
      )}
      {...rest}
    >
      {rest['aria-label'] ? <span aria-hidden className="contents">{children}</span> : children}
    </button>
  )
}

export function GroupDot({ group }: { group: CetasikaGroup }) {
  return <span aria-hidden className={cx('inline-block size-2.5 shrink-0 rounded-full', GROUP_STYLE[group].dot)} />
}

export function GroupBadge({ group, children }: { group: CetasikaGroup; children?: ReactNode }) {
  return (
    <span className={cx('inline-flex items-center gap-1.5 rounded-full px-2.5 py-0.5 text-xs font-medium', GROUP_STYLE[group].bg, GROUP_STYLE[group].text)}>
      <GroupDot group={group} />
      {children ?? GROUP_LABEL[group].vi}
    </span>
  )
}

export function Pill({ children, tone = 'neutral', className }: { children: ReactNode; tone?: 'neutral' | 'good' | 'bad' | 'warn' | 'teal'; className?: string }) {
  const tones = {
    neutral: 'bg-sunken text-muted',
    good: 'bg-good-bg text-good',
    bad: 'bg-bad-bg text-bad',
    warn: 'bg-warn-bg text-warn',
    teal: 'bg-teal-soft text-teal',
  }
  return <span className={cx('inline-flex items-center gap-1 rounded-full px-2 py-0.5 text-xs font-medium', tones[tone], className)}>{children}</span>
}

/** Nhãn nhỏ cho thuật ngữ: "Đặc tính (lakkhaṇa)". */
export function TermLabel({ vi, pali }: { vi: string; pali: string }) {
  return (
    <dt className="text-xs font-medium tracking-wide text-muted">
      {vi} <span className="pali" lang="pi">({pali})</span>
    </dt>
  )
}

export function Disclosure({ open, children, className, id }: { open: boolean; children: ReactNode; className?: string; id?: string }) {
  if (!open) return null
  return (
    <div id={id} className={cx('motion-safe:animate-[fade-in_180ms_ease-out]', className)}>
      {children}
    </div>
  )
}

export function Stat({ label, value, sub, tone }: { label: string; value: ReactNode; sub?: ReactNode; tone?: string }) {
  return (
    <div className="min-w-0">
      <div className="text-xs text-muted">{label}</div>
      <div className={cx('num text-2xl font-semibold leading-tight', tone)}>{value}</div>
      {sub ? <div className="text-xs text-muted">{sub}</div> : null}
    </div>
  )
}
