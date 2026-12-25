// Kiểu dữ liệu thô — khớp với JSON gốc của app VDP (assets/data/*.json).

export type CetasikaGroup = 'sabbacittasadharana' | 'pakinnaka' | 'akusala' | 'sobhana'

export type AkusalaSubGroup = 'moha_group' | 'lobha_group' | 'dosa_group' | 'thina_group' | 'vicikiccha'

export type SobhanaSubGroup = 'sobhana_sadharana' | 'viriya_group' | 'appamanna' | 'panna'

export interface RawCetasika {
  id: string
  pali: string
  vi: string
  group: CetasikaGroup
  sub: AkusalaSubGroup | SobhanaSubGroup | null
  order: number
  ipa: string | null
  desc: string
  descPali: string | null
  /** Tứ tướng: trạng thái (lakkhaṇa), phận sự (rasa), thành tựu (paccupaṭṭhāna), nhân gần (padaṭṭhāna). */
  tuTuong: { trangThai: string; phanSu: string; thanhTuu: string; nhanGan: string }
}

export type BhumiGroup =
  | 'akusala'
  | 'ahetuka'
  | 'sobhana_kamavacara'
  | 'rupavacara'
  | 'arupavacara'
  | 'lokuttara'

export type CittaKind = 'akusala' | 'kusala' | 'vipaka' | 'kiriya'

/** Thọ của tâm. `pleasant` = lạc thọ thân (sukha) — khác hỷ thọ tâm (somanassa). */
export type Vedana = 'joy' | 'neutral' | 'unpleasant' | 'pleasant'

export interface RawCitta {
  id: string
  pali: string
  vi: string
  bhumi: BhumiGroup
  kind: CittaKind
  vedana: Vedana
  order: number
  /** Tâm sở cố định (niyata). */
  always: string[]
  /** Tâm sở bất định (aniyata) — có thể sanh, tuỳ duyên. */
  sometimes: string[]
  notes: Record<string, string>
  note: string | null
  examples: string[]
  kamma: string[]
}

export interface RawVithiStep {
  role: string
  pali: string
  vi: string
  desc: string
  allowed: string[]
  /** -1 = lặp vô hạn (dòng hộ kiếp). */
  repeat: number
  optional: boolean
  note: string | null
}

export interface RawVithi {
  id: string
  pali: string
  vi: string
  short: string
  dvara: 'panca' | 'mano' | 'vithimutta'
  type: string
  desc: string
  condition: string
  significance: string
  note: string
  steps: RawVithiStep[]
}
