// Dải sát-na citta-kkhaṇa: mỗi ô là một sát-na tâm. Hàng mã lộ ở trên, dải 17
// sát-na thọ mạng của cảnh (nếu có) ở dưới. Trạng thái thể hiện bằng màu, viền,
// chữ và dấu hiệu — không chỉ bằng màu.

import { useEffect, useRef } from 'react'

import { cx } from '../../components/ui'
import type { VithiScenario } from '../../data/vithi'
import { ROLE_INFO } from '../../data/vithi'
import { cittaShort } from '../../data/names'

const GROUP_CLASS: Record<string, string> = {
  bhavanga: 'border-line-strong bg-sunken text-ink',
  vithi: 'border-g-pakin/45 bg-g-pakin-bg text-g-pakin',
  javana: 'border-g-sobhana/50 bg-g-sobhana-bg text-g-sobhana',
  tada: 'border-g-sabba/45 bg-g-sabba-bg text-g-sabba',
}

function toneJavanaClass(scenario: VithiScenario): string {
  const tone = scenario.javanaTone
  if (tone === 'kusala') return 'border-g-sobhana/55 bg-g-sobhana-bg text-g-sobhana'
  if (tone === 'dosa') return 'border-bad/55 bg-bad-bg text-bad'
  if (tone === 'lobha') return 'border-[#8a3f0e]/55 bg-[#f8ecdf] text-[#8a3f0e]'
  return 'border-[#6e3d8c]/55 bg-[#f2eaf8] text-[#6e3d8c]'
}

interface MomentStripProps {
  scenario: VithiScenario
  current: number
  onSelect: (index: number) => void
}

export function MomentStrip({ scenario, current, onSelect }: MomentStripProps) {
  const buttons = useRef<(HTMLButtonElement | null)[]>([])

  // Chỉ cuộn ngang bên trong dải (không kéo trang).
  useEffect(() => {
    const el = buttons.current[current]
    const parent = el?.parentElement
    if (!el || !parent || typeof parent.scrollTo !== 'function') return
    const left = el.offsetLeft - parent.clientWidth / 2 + el.clientWidth / 2
    parent.scrollTo({ left: Math.max(0, left), behavior: 'auto' })
  }, [current, scenario.id])

  const hasLifespan = scenario.moments.some((m) => m.inLifespan)
  const firstLife = scenario.moments.findIndex((m) => m.inLifespan)
  const lastLife = scenario.moments.map((m) => m.inLifespan).lastIndexOf(true)

  return (
    <div>
      <div
        className="relative -mx-1 overflow-x-auto px-1 pb-2 pt-1"
        role="radiogroup"
        aria-label="Dải sát-na của lộ tâm — dùng phím mũi tên để di chuyển"
        onKeyDown={(e) => {
          if (e.key === 'ArrowRight' || e.key === 'ArrowDown') {
            e.preventDefault()
            onSelect(Math.min(scenario.moments.length - 1, current + 1))
            buttons.current[Math.min(scenario.moments.length - 1, current + 1)]?.focus()
          } else if (e.key === 'ArrowLeft' || e.key === 'ArrowUp') {
            e.preventDefault()
            onSelect(Math.max(0, current - 1))
            buttons.current[Math.max(0, current - 1)]?.focus()
          } else if (e.key === 'Home') {
            e.preventDefault()
            onSelect(0)
            buttons.current[0]?.focus()
          } else if (e.key === 'End') {
            e.preventDefault()
            onSelect(scenario.moments.length - 1)
            buttons.current[scenario.moments.length - 1]?.focus()
          }
        }}
      >
        <ol className="flex w-max items-stretch gap-1.5">
          {scenario.moments.map((m, i) => {
            const selected = i === current
            const cls = m.role === 'javana' ? toneJavanaClass(scenario) : GROUP_CLASS[ROLE_INFO[m.role].group]
            const showCode = !(m.role === 'javana' && m.occurrence > 1) && !(m.role === 'tada' && m.occurrence > 1) && !(m.role === 'atita' && m.occurrence > 1)
            return (
              <li key={m.index} className="flex flex-col items-stretch">
                <span className={cx('num mb-0.5 h-4 text-center text-[0.6875rem] font-semibold', selected ? 'text-teal' : 'text-muted')}>
                  {showCode ? (m.role === 'javana' || m.role === 'tada' ? `${ROLE_INFO[m.role].abbr}` : ROLE_INFO[m.role].abbr) : ''}
                </span>
                <button
                  ref={(el) => {
                    buttons.current[i] = el
                  }}
                  type="button"
                  role="radio"
                  aria-checked={selected}
                  tabIndex={selected ? 0 : -1}
                  onClick={() => onSelect(i)}
                  aria-label={`Sát-na ${m.index}: ${m.label}, ${cittaShort(m.citta.vi)}`}
                  className={cx(
                    'relative flex h-16 w-12 flex-col items-center justify-center rounded-xl border-2 px-0.5 text-center transition-[transform,box-shadow] sm:w-14',
                    cls,
                    i < current && !selected && 'opacity-75',
                    selected ? 'z-10 -translate-y-0.5 shadow-[0_0_0_2px_var(--color-teal),0_6px_12px_rgb(15_92_110/0.25)]' : 'hover:-translate-y-0.5',
                  )}
                >
                  <span className="num text-[0.6875rem] opacity-80">{m.index}</span>
                  <span className="max-w-full truncate text-[0.6875rem] font-semibold leading-tight sm:hidden">{ROLE_INFO[m.role].abbr}</span>
                  <span className="hidden max-w-full truncate text-[0.6875rem] font-medium leading-tight sm:block">
                    {m.role === 'javana' ? `J${m.occurrence}` : m.role === 'tada' ? `Na${m.occurrence}` : m.role === 'atita' ? 'V' : m.label.replace('Hộ kiếp (trước lộ)', 'Hộ kiếp').replace('Hộ kiếp (sau lộ)', 'Hộ kiếp').replace('Hộ kiếp ', 'Hộ kiếp').replace('Ngũ song thức', 'Song thức')}
                  </span>
                  {selected ? <span aria-hidden className="absolute -bottom-1 left-1/2 size-2 -translate-x-1/2 rotate-45 bg-teal" /> : null}
                </button>
                <span className={cx('num mt-0.5 h-4 text-center text-[0.625rem] text-muted', !selected && 'invisible')}>{selected ? `${m.citta.always.length} ts` : ''}</span>
              </li>
            )
          })}
        </ol>
      </div>

      {hasLifespan ? (
        <p className="mt-1 text-xs text-muted">
          Cảnh sanh ở sát-na {firstLife + 1} và diệt sau sát-na {lastLife + 1}: <strong className="num text-ink">{lastLife - firstLife + 1} sát-na</strong> là thọ mạng của sắc pháp — suốt thời gian đó cảnh còn đủ mạnh để lộ tâm diễn ra trọn vẹn.
        </p>
      ) : (
        <p className="mt-1 text-xs text-muted">Mỗi ô là một sát-na tâm; bảy ô Đổng lực liền nhau là bảy lần cảnh bị “nhai kỹ” để tạo nghiệp.</p>
      )}
    </div>
  )
}
