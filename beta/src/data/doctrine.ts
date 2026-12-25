// Lõi dữ liệu + "động cơ" phối hợp Tâm ↔ Tâm sở (Cetasika-saṅgaha).
//
// Mọi con số ở đây đều SUY RA từ dữ liệu, không hard-code riêng cho từng tâm.
// Các bất biến giáo lý được kiểm bằng test (src/data/doctrine.test.ts), đối chiếu
// với bảng tổng kết trong giáo trình VDP-TamSoPhoiHop.pdf của repo.

import type {
  AkusalaSubGroup,
  BhumiGroup,
  CetasikaGroup,
  CittaKind,
  RawCetasika,
  RawCitta,
  SobhanaSubGroup,
  Vedana,
} from './raw-types'
import { CETASIKAS_RAW } from './cetasikas.generated'
import { CITTAS_RAW } from './cittas.generated'

export type { AkusalaSubGroup, BhumiGroup, CetasikaGroup, CittaKind, RawCitta as Citta, RawCetasika as Cetasika, SobhanaSubGroup, Vedana }

// ───────────────────────── Nhãn tiếng Việt ─────────────────────────

export const GROUP_LABEL: Record<CetasikaGroup, { vi: string; pali: string; note: string }> = {
  sabbacittasadharana: { vi: 'Biến hành', pali: 'Sabbacittasādhāraṇa', note: 'Sanh chung với mọi tâm (121 tâm)' },
  pakinnaka: { vi: 'Biệt cảnh', pali: 'Pakiṇṇaka', note: 'Sanh tuỳ trường hợp, có trong cả tâm thiện lẫn bất thiện' },
  akusala: { vi: 'Bất thiện', pali: 'Akusala', note: 'Chỉ sanh trong 12 tâm bất thiện' },
  sobhana: { vi: 'Tịnh hảo', pali: 'Sobhana', note: 'Chỉ sanh trong tâm tịnh hảo và tâm siêu thế' },
}

export const AKUSALA_SUB_LABEL: Record<AkusalaSubGroup, string> = {
  moha_group: 'Si phần',
  lobha_group: 'Tham phần',
  dosa_group: 'Sân phần',
  thina_group: 'Hôn phần',
  vicikiccha: 'Hoài nghi',
}

export const SOBHANA_SUB_LABEL: Record<SobhanaSubGroup, string> = {
  sobhana_sadharana: 'Tịnh hảo biến hành',
  viriya_group: 'Giới phần',
  appamanna: 'Vô lượng phần',
  panna: 'Vô si (Tuệ quyền)',
}

export const BHUMI_LABEL: Record<BhumiGroup, { vi: string; pali: string }> = {
  akusala: { vi: 'Bất thiện', pali: 'Akusala' },
  ahetuka: { vi: 'Vô nhân', pali: 'Ahetuka' },
  sobhana_kamavacara: { vi: 'Dục giới tịnh hảo', pali: 'Kāmāvacara-sobhana' },
  rupavacara: { vi: 'Sắc giới (Đáo đại)', pali: 'Rūpāvacara' },
  arupavacara: { vi: 'Vô sắc giới (Đáo đại)', pali: 'Arūpāvacara' },
  lokuttara: { vi: 'Siêu thế', pali: 'Lokuttara' },
}

export const KIND_LABEL: Record<CittaKind, string> = {
  akusala: 'Bất thiện',
  kusala: 'Thiện',
  vipaka: 'Quả',
  kiriya: 'Duy tác',
}

export const VEDANA_LABEL: Record<Vedana, { vi: string; pali: string }> = {
  joy: { vi: 'Thọ hỷ', pali: 'Somanassa' },
  neutral: { vi: 'Thọ xả', pali: 'Upekkhā' },
  unpleasant: { vi: 'Thọ ưu', pali: 'Domanassa' },
  pleasant: { vi: 'Thọ lạc (thân)', pali: 'Sukha' },
}

/** Mã hiển thị kiểu dữ liệu gốc VDP: CI_055, CS_PITI… */
export const cittaCode = (id: string): string => `CI_${id}`
export const cetasikaCode = (id: string): string => `CS_${id}`

// ───────────────────────── Chỉ mục dữ liệu ─────────────────────────

export const CETASIKAS: readonly RawCetasika[] = CETASIKAS_RAW
export const CITTAS: readonly RawCitta[] = CITTAS_RAW

const cetasikaById = new Map(CETASIKAS.map((c) => [c.id, c]))
const cittaById = new Map(CITTAS.map((c) => [c.id, c]))

export function getCetasika(id: string): RawCetasika {
  const c = cetasikaById.get(id)
  if (!c) throw new Error(`Không có tâm sở "${id}"`)
  return c
}

export function findCitta(id: string): RawCitta | undefined {
  return cittaById.get(id)
}

export function getCitta(id: string): RawCitta {
  const c = cittaById.get(id)
  if (!c) throw new Error(`Không có tâm "${id}"`)
  return c
}

// ───────────────────────── Phối hợp ─────────────────────────

export type AssocState = 'always' | 'sometimes' | 'never'

export interface CittaFactors {
  citta: RawCitta
  /** Tâm sở cố định, theo thứ tự truyền thống. */
  always: RawCetasika[]
  /** Tâm sở bất định, theo thứ tự truyền thống. */
  sometimes: RawCetasika[]
  /** Số tâm sở cố định. */
  fixed: number
  /** Tổng số tâm sở nếu các tâm sở bất định đều sanh (cận trên). */
  max: number
}

const orderIndex = new Map(CETASIKAS.map((c) => [c.id, c.order]))
const byOrder = (a: RawCetasika, b: RawCetasika): number => a.order - b.order
const sortIds = (ids: readonly string[]): string[] => [...ids].sort((a, b) => (orderIndex.get(a) ?? 0) - (orderIndex.get(b) ?? 0))

const factorsCache = new Map<string, CittaFactors>()

export function cittaFactors(cittaOrId: RawCitta | string): CittaFactors {
  const citta = typeof cittaOrId === 'string' ? getCitta(cittaOrId) : cittaOrId
  let f = factorsCache.get(citta.id)
  if (!f) {
    const always = sortIds(citta.always).map(getCetasika)
    const sometimes = sortIds(citta.sometimes).map(getCetasika)
    f = { citta, always, sometimes, fixed: always.length, max: always.length + sometimes.length }
    factorsCache.set(citta.id, f)
  }
  return f
}

export function assocOf(citta: RawCitta, cetasikaId: string): AssocState {
  if (citta.always.includes(cetasikaId)) return 'always'
  if (citta.sometimes.includes(cetasikaId)) return 'sometimes'
  return 'never'
}

/** 121 tâm có chứa tâm sở `cetasikaId` (cố định hoặc bất định), kèm trạng thái phối hợp. */
export function cittasWith(cetasikaId: string): { citta: RawCitta; state: 'always' | 'sometimes' }[] {
  const out: { citta: RawCitta; state: 'always' | 'sometimes' }[] = []
  for (const citta of CITTAS) {
    const state = assocOf(citta, cetasikaId)
    if (state !== 'never') out.push({ citta, state })
  }
  return out
}

/** Tâm sở có thể sanh trong tâm = cố định + bất định. */
export function presentSet(citta: RawCitta): Set<string> {
  return new Set([...citta.always, ...citta.sometimes])
}

// ───────────────────────── Luật của tâm sở bất định ─────────────────────────

export interface SometimesRule {
  /** Các tâm sở bất định. */
  ids: string[]
  /** Đúng một trong số này sanh trong mỗi tâm. */
  exactlyOne: boolean
  /** Có thể vắng hết (không tâm sở nào trong nhóm sanh). */
  mayBeNone: boolean
  vi: string
}

const DOSA_OPTIONAL = ['ISSA', 'MACCHARIYA', 'KUKKUCCA'] // Tật, Lận, Hối
export const SILA_PART_IDS = ['SAMMAVACA', 'SAMMAKAMMANTA', 'SAMMAAJIVA'] // Giới phần
export const APPAMANNA_IDS = ['KARUNA', 'MUDITA'] // Vô lượng phần
const SILA_PART = SILA_PART_IDS
const APPAMANNA = APPAMANNA_IDS

const keyOf = (ids: readonly string[]): string => [...ids].sort().join('+')

const SOMETIMES_RULES: Record<string, SometimesRule> = {
  [keyOf(DOSA_OPTIONAL)]: {
    ids: DOSA_OPTIONAL,
    exactlyOne: true,
    mayBeNone: false,
    vi: 'Trong Tật, Lận, Hối chỉ sanh đúng một tâm sở trong mỗi tâm Sân — không đồng sanh cùng nhau.',
  },
  [keyOf([...SILA_PART, ...APPAMANNA])]: {
    ids: [...SILA_PART, ...APPAMANNA],
    exactlyOne: false,
    mayBeNone: true,
    vi: 'Giới phần (Chánh ngữ, Chánh nghiệp, Chánh mạng) sanh riêng rẽ từng tâm sở, Vô lượng phần (Bi hoặc Tùy hỷ) sanh riêng rẽ từng tâm sở, và hai phần không đồng sanh cùng nhau.',
  },
  [keyOf(APPAMANNA)]: {
    ids: APPAMANNA,
    exactlyOne: false,
    mayBeNone: true,
    vi: 'Bi và Tùy hỷ không đồng sanh cùng nhau; một tâm có thể không có tâm sở Vô lượng nào.',
  },
}

/** Luật riêng cho nhóm tâm sở bất định của một tâm (nếu đã biết). */
export function sometimesRule(citta: RawCitta): SometimesRule | undefined {
  if (citta.sometimes.length === 0) return undefined
  return SOMETIMES_RULES[keyOf(citta.sometimes)]
}

/**
 * Số tâm sở THẬT SỰ cùng sanh trong một tâm. Với tâm Sân, trong Tật/Lận/Hối chỉ
 * sanh đúng một, nên số thật = cố định + 1 (chứ không phải cố định + 3).
 */
export function actualFactorCount(citta: RawCitta, chosen: readonly string[] = []): number {
  const rule = sometimesRule(citta)
  if (rule?.exactlyOne) return citta.always.length + 1
  const allowed = citta.sometimes.filter((id) => chosen.includes(id))
  return citta.always.length + allowed.length
}

// ───────────────────────── Công thức cộng dồn ─────────────────────────

export type SubKey = AkusalaSubGroup | SobhanaSubGroup

export interface FormulaTerm {
  /** Khoá ổn định để tô màu và giải thích. */
  key: 'sabbacittasadharana' | 'pakinnaka' | 'akusala' | SubKey
  label: string
  ids: string[]
  pali: string
  explanation: string
}

export interface CittaFormula {
  terms: FormulaTerm[]
  /** Tổng số tâm sở cố định = cộng các số cố định của từng lớp. */
  fixedTotal: number
  /** Tâm sở bất định (nếu có). */
  optional: RawCetasika[]
  rule?: SometimesRule
}

const SABBA_IDS = CETASIKAS.filter((c) => c.group === 'sabbacittasadharana').map((c) => c.id)
const PAKINNAKA_IDS = CETASIKAS.filter((c) => c.group === 'pakinnaka').map((c) => c.id)
const AKUSALA_IDS = CETASIKAS.filter((c) => c.group === 'akusala').map((c) => c.id)

/** Lớp tâm sở thuộc về một ô (để tô màu nhất quán giữa bảng và công thức). */
export function layerOf(c: RawCetasika): FormulaTerm['key'] {
  if (c.group === 'akusala') return c.sub as AkusalaSubGroup
  if (c.group === 'sobhana') return c.sub as SobhanaSubGroup
  return c.group
}

const PAKINNAKA_NOTE: Record<string, string> = {
  VITAKKA: 'Tầm',
  VICARA: 'Tứ',
  ADHIMOKKHA: 'Thắng giải',
  VIRIYA: 'Cần',
  PITI: 'Hỷ',
  CHANDA: 'Dục',
}

/**
 * Công thức cộng dồn từng lớp của một tâm, ví dụ tâm Tham thọ hỷ hợp tà vô trợ:
 *   7 Biến hành + 6 Biệt cảnh + 4 Si phần + Tham, Tà kiến  = 19
 * Chỉ đếm tâm sở CỐ ĐỊNH; tâm sở bất định tách riêng.
 */
export function cittaFormula(cittaOrId: RawCitta | string): CittaFormula {
  const citta = typeof cittaOrId === 'string' ? getCitta(cittaOrId) : cittaOrId
  const fixed = new Set(citta.always)
  const terms: FormulaTerm[] = []

  const sabba = SABBA_IDS.filter((id) => fixed.has(id))
  if (sabba.length > 0) {
    terms.push({
      key: 'sabbacittasadharana',
      label: `${sabba.length} Biến hành`,
      ids: sabba,
      pali: 'Sabbacittasādhāraṇa',
      explanation: 'Xúc, Thọ, Tưởng, Tư, Nhất hành, Mạng quyền, Tác ý — có trong mọi tâm.',
    })
  }

  const pakin = PAKINNAKA_IDS.filter((id) => fixed.has(id))
  if (pakin.length > 0) {
    const names = pakin.map((id) => PAKINNAKA_NOTE[id] ?? id).join(', ')
    terms.push({
      key: 'pakinnaka',
      label: `${pakin.length} Biệt cảnh`,
      ids: pakin,
      pali: 'Pakiṇṇaka',
      explanation: `${names}. Sáu biệt cảnh (Tầm, Tứ, Thắng giải, Cần, Hỷ, Dục) sanh tuỳ loại tâm.`,
    })
  }

  const hasAkusala = AKUSALA_IDS.some((id) => fixed.has(id))
  if (hasAkusala) {
    const subs: AkusalaSubGroup[] = ['moha_group', 'lobha_group', 'dosa_group', 'thina_group', 'vicikiccha']
    for (const sub of subs) {
      const ids = CETASIKAS.filter((c) => c.sub === sub && fixed.has(c.id)).sort(byOrder).map((c) => c.id)
      if (ids.length === 0) continue
      const names = ids.map((id) => getCetasika(id).vi).join(', ')
      terms.push({
        key: sub,
        label: `${ids.length} ${AKUSALA_SUB_LABEL[sub]}`,
        ids,
        pali: sub === 'moha_group' ? 'Moha-catukka' : sub === 'lobha_group' ? 'Lobha-tika' : sub === 'dosa_group' ? 'Dosa-catukka' : sub === 'thina_group' ? 'Thīna-dvaya' : 'Vicikicchā',
        explanation: `${names}.`,
      })
    }
  }

  const sobhanaPresent = CETASIKAS.some((c) => c.group === 'sobhana' && (fixed.has(c.id) || citta.sometimes.includes(c.id)))
  if (sobhanaPresent) {
    const subs: SobhanaSubGroup[] = ['sobhana_sadharana', 'viriya_group', 'appamanna', 'panna']
    for (const sub of subs) {
      const ids = CETASIKAS.filter((c) => c.sub === sub && fixed.has(c.id)).sort(byOrder).map((c) => c.id)
      if (ids.length === 0) continue
      const isSabba = sub === 'sobhana_sadharana'
      const label = isSabba
        ? ids.length === 19
          ? '19 tịnh hảo biến hành'
          : `${ids.length} tịnh hảo biến hành`
        : sub === 'viriya_group'
          ? `${ids.length} Giới phần`
          : sub === 'appamanna'
            ? `${ids.length} Vô lượng phần`
            : `${ids.length} Tuệ quyền`
      terms.push({
        key: sub,
        label,
        ids,
        pali: isSabba ? 'Sobhana-sādhāraṇa' : sub === 'viriya_group' ? 'Virati-tika' : sub === 'appamanna' ? 'Appamaññā' : 'Paññindriya',
        explanation: isSabba
          ? `Tín, niệm, tàm, quý, vô tham, vô sân, hành xả và 12 tâm sở tịnh hảo từng đôi thân–tâm (${ids.length} tâm sở cố định trong tâm này).`
          : `${ids.map((id) => getCetasika(id).vi).join(', ')}.`,
      })
    }
  }

  const fixedTotal = terms.reduce((n, t) => n + t.ids.length, 0)
  return {
    terms,
    fixedTotal,
    optional: sortIds(citta.sometimes).map(getCetasika),
    rule: sometimesRule(citta),
  }
}

// ───────────────────────── Phân nhóm tâm ─────────────────────────

/** 89 tâm (tâm không tính theo chi thiền) so với 121 tâm (tính chi thiền). */
export function cittaClass89(citta: RawCitta): string {
  if (citta.bhumi !== 'lokuttara') return citta.id
  const n = Number(citta.id)
  const offset = (n - 106) % 5
  const first = n - offset
  return `${first}–${first + 4}`
}

/** Nhãn ngắn gọn cho danh sách chọn tâm. */
export function shortCittaName(citta: RawCitta): string {
  return citta.vi.replace(/^Tâm\s+/, '').replace(/\s+/g, ' ').toLowerCase()
}

/** Tâm tiêu biểu gợi ý cho từng nhóm. */
/**
 * Tâm sở bất định thật sự có mặt khi CHỌN một tâm sở bất định để minh hoạ
 * (ví dụ trong Đại thiện: chọn Bi thì Bi có mặt, còn Giới phần và Tùy hỷ vắng mặt).
 * Không cho phép tổ hợp trái luật: hai Vô lượng cùng lúc, hoặc Giới phần cùng Vô lượng.
 */
export function chosenSometimes(citta: RawCitta, chosen: string): Set<string> {
  const out = new Set<string>()
  if (!citta.sometimes.includes(chosen)) return out
  out.add(chosen)
  const isSila = SILA_PART_IDS.includes(chosen)
  const isAppamanna = APPAMANNA_IDS.includes(chosen)
  if (!isSila && !isAppamanna) return out
  for (const id of citta.sometimes) {
    const sila = SILA_PART_IDS.includes(id)
    const appamanna = APPAMANNA_IDS.includes(id)
    if (sila && !isAppamanna) out.add(id)
    else if (appamanna && !isSila) out.add(id)
  }
  return out
}

/** Một câu ngắn gọn mô tả phạm vi phối hợp của một tâm sở (dùng cho lời giải thích, gợi ý). */
export function presenceNote(c: RawCetasika): string {
  const n = cittasWith(c.id).length
  if (c.group === 'sabbacittasadharana') return `${c.vi} là tâm sở Biến hành — có mặt trong mọi tâm`
  if (c.group === 'akusala') return `${c.vi} là tâm sở bất thiện — chỉ sanh trong tâm bất thiện`
  if (c.group === 'sobhana') return `${c.vi} là tâm sở tịnh hảo — không bao giờ sanh trong tâm bất thiện và vô nhân, có mặt trong ${n} tâm`
  return `${c.vi} là tâm sở Biệt cảnh — sanh tuỳ loại tâm, hiện diện trong ${n} tâm`
}

export const SUGGESTED_CITTA: { label: string; hint: string; ids: string[] }[] = [
  { label: 'Bất thiện', hint: 'Tham, Sân, Si', ids: ['001', '003', '009', '010', '011', '012'] },
  { label: 'Vô nhân', hint: 'Ngũ song thức → Khán môn', ids: ['013', '018', '027', '028', '029'] },
  { label: 'Dục giới tịnh hảo', hint: 'Đại thiện, Đại quả, Đại duy tác', ids: ['055', '057', '059', '063', '071'] },
  { label: 'Đáo đại', hint: 'Thiền sắc giới, vô sắc giới', ids: ['079', '081', '083', '094'] },
  { label: 'Siêu thế', hint: 'Đạo và Quả', ids: ['106', '109', '126'] },
]
