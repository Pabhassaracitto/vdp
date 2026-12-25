import { useMemo, useState } from 'react'

import { AKUSALA_SUB_LABEL, CETASIKAS, GROUP_LABEL, SOBHANA_SUB_LABEL } from '../../data/doctrine'
import type { AkusalaSubGroup, CetasikaGroup, SobhanaSubGroup } from '../../data/raw-types'
import { GROUP_STYLE, GroupDot, cx } from '../../components/ui'
import { factorName } from '../../data/names'

const fold = (s: string): string =>
  s.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/đ/g, 'd')

const GROUP_ORDER: CetasikaGroup[] = ['sabbacittasadharana', 'pakinnaka', 'akusala', 'sobhana']

export function CetasikaFinder({ value, onChange }: { value: string; onChange: (id: string) => void }) {
  const [query, setQuery] = useState('')
  const results = useMemo(() => {
    const q = fold(query.trim())
    return CETASIKAS.filter((c) => q === '' || fold(`${c.vi} ${factorName(c.vi)} ${c.pali} ${c.id}`).includes(q))
  }, [query])

  return (
    <div>
      <label className="block">
        <span className="sr-only">Tìm tâm sở theo tên Việt hoặc tên Pāli</span>
        <input
          type="search"
          value={query}
          onChange={(e) => setQuery(e.target.value)}
          placeholder="Gõ “sân”, “sati”, “tuệ”…"
          className="min-h-11 w-full rounded-xl border border-line-strong bg-surface px-3 text-sm outline-none placeholder:text-faint focus:border-teal"
        />
      </label>
      <div className="mt-3 space-y-3">
        {GROUP_ORDER.map((group) => {
          const items = results.filter((c) => c.group === group)
          if (items.length === 0) return null
          return (
            <div key={group}>
              <h3 className={cx('mb-1 flex items-center gap-1.5 text-xs font-medium', GROUP_STYLE[group].text)}>
                <GroupDot group={group} />
                {items.length === CETASIKAS.filter((c) => c.group === group).length ? `${items.length} ` : ''}
                {GROUP_LABEL[group].vi} <span className="pali font-normal text-muted" lang="pi">{GROUP_LABEL[group].pali}</span>
              </h3>
              <div role="group" aria-label={GROUP_LABEL[group].vi} className="flex flex-wrap gap-1.5">
                {items.map((c) => {
                  const active = c.id === value
                  const sub = c.sub ? ((AKUSALA_SUB_LABEL as Record<string, string>)[c.sub as AkusalaSubGroup & string] ?? (SOBHANA_SUB_LABEL as Record<string, string>)[c.sub as SobhanaSubGroup & string]) : null
                  return (
                    <button
                      key={c.id}
                      type="button"
                      aria-pressed={active}
                      onClick={() => onChange(c.id)}
                      title={sub ? `${factorName(c.vi)} — ${sub}` : factorName(c.vi)}
                      aria-label={factorName(c.vi)}
                      className={cx(
                        'min-h-9 rounded-full border px-3 py-1.5 text-sm transition-colors',
                        active ? 'border-teal bg-teal text-white' : cx('bg-surface hover:border-current', GROUP_STYLE[group].border, GROUP_STYLE[group].text),
                      )}
                    >
                      {factorName(c.vi)}
                    </button>
                  )
                })}
              </div>
            </div>
          )
        })}
        {results.length === 0 ? <p className="text-sm text-muted">Không có tâm sở nào khớp “{query}”.</p> : null}
      </div>
    </div>
  )
}
