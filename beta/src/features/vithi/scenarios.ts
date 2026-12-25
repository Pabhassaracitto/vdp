// Danh mục kịch bản cho tab Lộ Trình Tâm. Mọi kịch bản đều dựng từ dữ liệu
// (tâm nào ở sát-na nào), tâm sở từng sát-na suy ra từ 121 tâm trong dữ liệu.

import { getCitta } from '../../data/doctrine'
import { cittaShort } from '../../data/names'
import type { JavanaTone, MindJavana, VithiScenario } from '../../data/vithi'
import { MIND_JAVANAS, SENSE_DOORS, manoScenario, pancaScenario, toneOfJavana } from '../../data/vithi'
import type { SenseJavana } from '../../data/vithi'

export type DoorMode = 'panca' | 'mano'

export interface ScenarioChoice {
  door: DoorMode
  /** Kịch bản nhanh: 'dep' = thấy cảnh đẹp, 'tham' | 'san' | 'si' cho lộ ý môn. */
  preset: 'dep' | 'tham' | 'san' | 'si'
  doorId: (typeof SENSE_DOORS)[number]['id']
  pancaJavana: SenseJavana
  manoJavana: MindJavana
  tada: boolean
  atita: 0 | 1
}

export const DEFAULT_CHOICE: ScenarioChoice = {
  door: 'panca',
  preset: 'dep',
  doorId: 'mat',
  pancaJavana: '055',
  manoJavana: '009',
  tada: false,
  atita: 1,
}

const MIND_IDS = MIND_JAVANAS.map((j) => j.id)
const PANCA_IDS: SenseJavana[] = ['055', '001', '003', '009', '011', '012']

/** Nhận liên kết từ màn khác, ví dụ #/vithi?javana=009. */
export function choiceFromParams(p: URLSearchParams): ScenarioChoice {
  const javana = p.get('javana')
  const door = p.get('door')
  // Mở thẳng bằng liên kết #/vithi?javana=… thì dùng dạng lộ gọn nhất: ý môn, không Na cảnh, không hộ kiếp vừa qua.
  const next: ScenarioChoice = javana ? { ...DEFAULT_CHOICE, door: 'mano', tada: false, atita: 0 } : { ...DEFAULT_CHOICE }
  if (door === 'mano') next.door = 'mano'
  if (javana) {
    if ((PANCA_IDS as string[]).includes(javana) && door !== 'mano') {
      // Tâm này cũng làm Đổng lực trong lộ ngũ môn; ưu tiên mở đúng loại lộ của liên kết.
      Object.assign(next, DEFAULT_CHOICE)
      next.door = 'panca'
      next.pancaJavana = javana as SenseJavana
      next.preset = 'dep'
    } else if ((MIND_IDS as string[]).includes(javana)) {
      next.door = 'mano'
      next.manoJavana = javana as MindJavana
      next.preset = presetOfJavana(javana as MindJavana)
    }
  }
  return next
}

export function presetOfJavana(id: MindJavana): ScenarioChoice['preset'] {
  const tone = toneOfJavana(getCitta(id))
  return tone === 'lobha' ? 'tham' : tone === 'dosa' ? 'san' : tone === 'moha' ? 'si' : 'dep'
}

export function buildScenario(c: ScenarioChoice): VithiScenario {
  if (c.door === 'panca') return pancaScenario(c.doorId, c.pancaJavana)
  return manoScenario(c.manoJavana, { tada: c.tada, atita: c.atita })
}

export interface Preset {
  id: ScenarioChoice['preset']
  vi: string
  desc: string
  tone: JavanaTone
}

export const MANO_PRESETS: Preset[] = [
  { id: 'tham', vi: 'Tham căn', desc: 'Tham thọ hỷ hợp tà vô trợ', tone: 'lobha' },
  { id: 'san', vi: 'Sân căn', desc: 'Sân thọ ưu hợp phẫn vô trợ', tone: 'dosa' },
  { id: 'si', vi: 'Si căn', desc: 'Si xả hợp hoài nghi', tone: 'moha' },
]

const shortNoAsankharika = (vi: string): string => cittaShort(vi).replace(/ (vô|hữu) trợ$/, '').replace(/^./, (m) => m.toUpperCase())

export const PANCA_JAVANA_CHOICES: { id: SenseJavana; vi: string }[] = [
  { id: '055', vi: shortNoAsankharika('Tâm Đại Thiện Thọ Hỷ Hợp Trí Vô Trợ') },
  { id: '001', vi: shortNoAsankharika('Tâm Tham Thọ Hỷ Hợp Tà Vô Trợ') },
  { id: '009', vi: shortNoAsankharika('Tâm Sân Thọ Ưu Hợp Phẫn Vô Trợ') },
  { id: '011', vi: shortNoAsankharika('Tâm Si Thọ Xả Hợp Hoài Nghi') },
  { id: '012', vi: shortNoAsankharika('Tâm Si Thọ Xả Hợp Phóng Dật') },
]

/** Vị trí mặc định khi vừa mở kịch bản: đứng ở Đổng lực #1 để thấy ngay chỗ chuyển tiếp. */
export function firstJavanaIndex(s: VithiScenario): number {
  const i = s.moments.findIndex((m) => m.role === 'javana')
  return i >= 0 ? i : 0
}
