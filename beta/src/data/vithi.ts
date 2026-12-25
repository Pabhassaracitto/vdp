// Lộ trình tâm (Citta-vīthi): dựng kịch bản theo GIÁO TRÌNH VDP-LoTrinhTam.pdf
// của repo (trang 327–328, 343–347) rồi gắn dữ liệu tâm ↔ tâm sở từ app VDP.
//
// Mỗi sát-na chỉ trỏ tới một TÂM trong 121 tâm; danh sách tâm sở của sát-na được
// SUY RA từ dữ liệu (cittaFactors), không nhập tay.

import type { RawCitta } from './raw-types'
import { cittaFactors, getCitta } from './doctrine'

export type Role =
  | 'atita' // Hộ kiếp vừa qua
  | 'calana' // Hộ kiếp rúng động
  | 'upaccheda' // Hộ kiếp dứt dòng
  | 'pancaAvajjana' // Khán ngũ môn
  | 'vinnana' // Ngũ song thức
  | 'sampaticchana' // Tiếp thâu
  | 'santirana' // Quan sát
  | 'votthapana' // Xác định
  | 'manoAvajjana' // Khán ý môn
  | 'javana' // Đổng lực
  | 'tada' // Na cảnh (Thập di)
  | 'bhavanga' // Hộ kiếp (trước/sau lộ)

export type MomentGroup = 'bhavanga' | 'vithi' | 'javana' | 'tada'

export interface RoleInfo {
  vi: string
  pali: string
  abbr: string
  group: MomentGroup
  desc: string
}

export const ROLE_INFO: Record<Role, RoleInfo> = {
  atita: { vi: 'Hộ kiếp vừa qua', pali: 'Atīta-bhavaṅga', abbr: 'V', group: 'bhavanga', desc: 'Sát-na hộ kiếp đồng sanh với cảnh — cảnh đi vào môn.' },
  calana: { vi: 'Hộ kiếp rúng động', pali: 'Bhavaṅga-calana', abbr: 'R', group: 'bhavanga', desc: 'Cảnh tác động làm dòng hộ kiếp rúng động.' },
  upaccheda: { vi: 'Hộ kiếp dứt dòng', pali: 'Bhavaṅgupaccheda', abbr: 'D', group: 'bhavanga', desc: 'Dòng hộ kiếp bị cắt đứt — tâm khách bắt đầu sanh.' },
  pancaAvajjana: { vi: 'Khán ngũ môn', pali: 'Pañcadvārāvajjana', abbr: 'K', group: 'vithi', desc: 'Hướng tâm về cảnh, mở cửa giác quan.' },
  vinnana: { vi: 'Ngũ song thức', pali: 'Pañca-viññāṇa', abbr: 'N', group: 'vithi', desc: 'Nhận biết cảnh qua căn tương ứng (chỉ 7 tâm sở Biến hành).' },
  sampaticchana: { vi: 'Tiếp thâu', pali: 'Sampaṭicchana', abbr: 'T', group: 'vithi', desc: 'Tiếp nhận cảnh vào dòng tâm thức.' },
  santirana: { vi: 'Quan sát', pali: 'Santīraṇa', abbr: 'Q', group: 'vithi', desc: 'Quan sát, xem xét tính chất của cảnh.' },
  votthapana: { vi: 'Xác định', pali: 'Voṭṭhapana', abbr: 'X', group: 'vithi', desc: 'Xác định cảnh, mở đường cho Đổng lực. Chính là tâm Khán ý môn.' },
  manoAvajjana: { vi: 'Khán ý môn', pali: 'Manodvārāvajjana', abbr: 'KÝ', group: 'vithi', desc: 'Hướng tâm đến cảnh pháp; trong lộ ý môn kiêm luôn phận sự xác định.' },
  javana: { vi: 'Đổng lực', pali: 'Javana', abbr: 'J', group: 'javana', desc: 'Bảy sát-na tạo nghiệp (kamma). Chỗ duy nhất của lộ tâm tạo thiện hoặc bất thiện nghiệp.' },
  tada: { vi: 'Na cảnh', pali: 'Tadārammaṇa', abbr: 'Na', group: 'tada', desc: 'Hưởng cảnh dư của Đổng lực. Là tâm quả — không tạo nghiệp.' },
  bhavanga: { vi: 'Hộ kiếp', pali: 'Bhavaṅga', abbr: 'H', group: 'bhavanga', desc: 'Dòng hộ kiếp duy trì đời sống, tiếp nối sau lộ tâm.' },
}

/** Mã "HKVQ – R – D – K – N – T – Q – X – J×7 – Na×2" như trong giáo trình. */
export const ROLE_CODE: Record<Role, string> = {
  atita: 'V',
  calana: 'R',
  upaccheda: 'D',
  pancaAvajjana: 'K',
  vinnana: 'N',
  sampaticchana: 'T',
  santirana: 'Q',
  votthapana: 'X',
  manoAvajjana: 'KYM',
  javana: 'J',
  tada: 'Na',
  bhavanga: 'H',
}

export interface Moment {
  /** 1..n — số thứ tự sát-na. */
  index: number
  role: Role
  /** Tâm của sát-na. */
  citta: RawCitta
  /** Lần lặp (1-based) khi vai trò lặp lại, ví dụ Đổng lực 1–7. */
  occurrence: number
  /** Nhãn đầy đủ, ví dụ "Đổng lực #1". */
  label: string
  labelPali: string
  /** Sát-na bắt cảnh đầu tiên và khoảng 17 sát-na thọ mạng của sắc pháp. */
  inLifespan: boolean
  isGuest: boolean
}

export interface SenseDoor {
  id: 'mat' | 'tai' | 'mui' | 'luoi' | 'than'
  vi: string
  sense: string
  vinnanaVi: string
  vinnanaId: string
  /** Duyên riêng của môn (giáo trình tr. 326). */
  condition: string
}

export const SENSE_DOORS: SenseDoor[] = [
  { id: 'mat', vi: 'Nhãn môn', sense: 'Sắc', vinnanaVi: 'Nhãn thức', vinnanaId: '020', condition: 'Tinh nhãn + cảnh sắc + ánh sáng + tác ý' },
  { id: 'tai', vi: 'Nhĩ môn', sense: 'Thinh', vinnanaVi: 'Nhĩ thức', vinnanaId: '021', condition: 'Tinh nhĩ + cảnh thinh + khoảng trống + tác ý' },
  { id: 'mui', vi: 'Tỷ môn', sense: 'Khí', vinnanaVi: 'Tỷ thức', vinnanaId: '022', condition: 'Tinh tỷ + cảnh khí + gió + tác ý' },
  { id: 'luoi', vi: 'Thiệt môn', sense: 'Vị', vinnanaVi: 'Thiệt thức', vinnanaId: '023', condition: 'Tinh thiệt + cảnh vị + nước + tác ý' },
  { id: 'than', vi: 'Thân môn', sense: 'Xúc', vinnanaVi: 'Thân thức', vinnanaId: '024', condition: 'Tinh thân + cảnh xúc + chất đất + tác ý' },
]

export type JavanaTone = 'kusala' | 'lobha' | 'dosa' | 'moha'

export const JAVANA_TONE_LABEL: Record<JavanaTone, string> = {
  kusala: 'Đổng lực thiện',
  lobha: 'Đổng lực tham căn',
  dosa: 'Đổng lực sân căn',
  moha: 'Đổng lực si căn',
}

export interface VithiScenario {
  id: string
  title: string
  pali: string
  summary: string
  moments: Moment[]
  /** Số hộ kiếp vừa qua (0 trong lộ ý môn). */
  atitaCount: number
  /** Số sát-na tâm khách (tính từ lúc bắt cảnh đến hết Na cảnh). */
  guestCount: number
  javanaCitta: RawCitta
  javanaTone: JavanaTone
  door: 'panca' | 'mano'
  /** Điều kiện phát sanh và ghi chú giáo lý. */
  notes: string[]
  /** Ví dụ minh hoạ. */
  example: string
}

interface Draft {
  role: Role
  cittaId: string
  occurrence?: number
  label?: string
  labelPali?: string
}

const H = '026' // Quan sát thọ xả quả thiện vô nhân — tâm hộ kiếp Dục giới thọ xả, có 10 tâm sở cố định (kể cả Thắng giải và Cần)
const PANCA_AVAJJANA = '028'
const MANO_AVAJJANA = '029'
const SAMPATICCHANA = '025'
const SANTIRANA_JOY = '027'
const VOTTHAPANA = '029'
/** Ví dụ cụ thể cho từng giác quan (dùng cho lời dẫn của kịch bản ngũ môn). */
const SENSE_EXAMPLE: Record<SenseDoor['id'], string> = {
  mat: 'Trước mắt hiện ra một cảnh sắc rõ nét',
  tai: 'Bên tai vang lên một âm thanh rõ ràng',
  mui: 'Mùi hương thoảng đến mũi',
  luoi: 'Vị rõ rệt chạm vào lưỡi',
  than: 'Một cảm giác xúc chạm rõ nơi thân',
}

const lowerFirst = (s: string): string => s.charAt(0).toLowerCase() + s.slice(1)

const TADA = '065' // Đại quả thọ hỷ ly trí vô trợ (Na cảnh thuộc 11 tâm quả Dục giới)

function javanaRun(cittaId: string, withOccurrence = true): Draft[] {
  return Array.from({ length: 7 }, (_, i) => ({
    role: 'javana' as const,
    cittaId,
    occurrence: withOccurrence ? i + 1 : undefined,
  }))
}

function labelFor(role: Role, occurrence: number | undefined, door: SenseDoor | undefined): { label: string; labelPali: string } {
  const info = ROLE_INFO[role]
  const base = role === 'vinnana' && door ? { vi: door.vinnanaVi, pali: `${door.vinnanaVi}-viññāṇa` } : info
  if (role === 'javana' && occurrence) return { label: `${base.vi} #${occurrence}`, labelPali: `${base.pali} ${occurrence}` }
  if (role === 'tada' && occurrence) return { label: `${base.vi} #${occurrence}`, labelPali: `${base.pali} ${occurrence}` }
  if (role === 'atita' && occurrence) return { label: `${base.vi} ${occurrence}`, labelPali: base.pali }
  return { label: base.vi, labelPali: base.pali }
}

function build(
  id: string,
  meta: Omit<VithiScenario, 'id' | 'moments' | 'atitaCount' | 'guestCount'>,
  drafts: Draft[],
  door?: SenseDoor,
): VithiScenario {
  let occurrenceCounter = 0
  let lastRole: Role | undefined
  let atitaSeen = 0
  const moments: Moment[] = drafts.map((d, i) => {
    const role = d.role
    const info = ROLE_INFO[role]
    const repeats = role === 'javana' || role === 'tada' || role === 'atita'
    if (role !== lastRole) occurrenceCounter = 0
    occurrenceCounter += 1
    lastRole = role
    const occurrence = d.occurrence ?? (repeats ? occurrenceCounter : 1)
    if (role === 'atita') atitaSeen += 1
    const { label, labelPali } = labelFor(role, repeats ? occurrence : undefined, door)
    return {
      index: i + 1,
      role,
      citta: getCitta(d.cittaId),
      occurrence,
      label: d.label ?? label,
      labelPali: d.labelPali ?? labelPali,
      // 17 sát-na thọ mạng của cảnh sắc: bắt đầu từ hộ kiếp vừa qua thứ nhất.
      inLifespan: false,
      isGuest: info.group !== 'bhavanga',
    }
  })
  const firstAtita = moments.findIndex((m) => m.role === 'atita')
  const firstGuest = moments.findIndex((m) => m.isGuest)
  const start = firstAtita >= 0 ? firstAtita : firstGuest
  const doorIsPanca = meta.door === 'panca'
  moments.forEach((m, i) => {
    m.inLifespan = doorIsPanca && start >= 0 && i >= start && i < start + 17
  })
  const guestCount = moments.filter((m) => m.isGuest && m.role !== 'bhavanga').length
  return { id, ...meta, moments, atitaCount: atitaSeen, guestCount, javanaCitta: meta.javanaCitta }
}

// ───────────── Lộ ngũ môn cảnh rất lớn (atimahanta), 17 sát-na ─────────────

export type SenseJavana = '055' | '001' | '003' | '009' | '011' | '012'

export function pancaScenario(doorId: SenseDoor['id'], javanaId: SenseJavana = '055'): VithiScenario {
  const door = SENSE_DOORS.find((d) => d.id === doorId) ?? SENSE_DOORS[0]
  const javana = getCitta(javanaId)
  const tone: JavanaTone = javana.kind === 'kusala' ? 'kusala' : javana.id <= '008' ? 'lobha' : javana.id === '009' ? 'dosa' : 'moha'
  const santirana = SANTIRANA_JOY // cảnh khả ý → Quan sát thọ hỷ
  const drafts: Draft[] = [
    { role: 'bhavanga', cittaId: H, label: 'Hộ kiếp (trước lộ)', labelPali: 'Bhavaṅga' },
    { role: 'atita', cittaId: H },
    { role: 'calana', cittaId: H },
    { role: 'upaccheda', cittaId: H },
    { role: 'pancaAvajjana', cittaId: PANCA_AVAJJANA },
    { role: 'vinnana', cittaId: door.vinnanaId },
    { role: 'sampaticchana', cittaId: SAMPATICCHANA },
    { role: 'santirana', cittaId: santirana },
    { role: 'votthapana', cittaId: VOTTHAPANA },
    ...javanaRun(javanaId),
    { role: 'tada', cittaId: TADA },
    { role: 'tada', cittaId: TADA },
    { role: 'bhavanga', cittaId: H, label: 'Hộ kiếp (sau lộ)', labelPali: 'Bhavaṅga' },
  ]
  return build(
    `panca-${door.id}-${javanaId}`,
    {
      title: `Lộ ${lowerFirst(door.vi)} cảnh rất lớn · ${JAVANA_TONE_LABEL[tone]}`,
      pali: `Atimahantārammaṇa ${door.vi === 'Nhãn môn' ? 'Cakkhu' : door.vi === 'Nhĩ môn' ? 'Sota' : door.vi === 'Tỷ môn' ? 'Ghāna' : door.vi === 'Thiệt môn' ? 'Jivhā' : 'Kāya'}dvāra-vīthi`,
      summary:
        'Cảnh ngũ rất mạnh tác động vào căn; lộ đủ 17 sát-na tâm, gồm 3 sát-na hộ kiếp, 14 tâm khách và kết thúc bằng 2 sát-na Na cảnh.',
      javanaCitta: javana,
      javanaTone: tone,
      door: 'panca',
      notes: [
        `Bốn duyên của ${lowerFirst(door.vi)}: ${door.condition}.`,
        'Cảnh sắc (thinh, khí, vị, xúc) đồng sanh với hộ kiếp vừa qua thứ nhất; 17 sát-na tâm là tuổi thọ của sắc pháp, nên cảnh rất lớn sống trọn suốt lộ tâm.',
        'Có 14 sát-na tâm khách, 7 chặng: Khán ngũ môn → Ngũ song thức → Tiếp thâu → Quan sát → Xác định → Đổng lực (×7) → Na cảnh (×2).',
        'Tâm Đổng lực trong lộ ngũ môn luôn thuộc Dục giới (29 tâm: 12 bất thiện, 8 đại thiện, 8 đại duy tác, 1 ưng cúng vi tiếu).',
        'Na cảnh là tâm quả Dục giới (11 thứ: ba tâm Quan sát và tám tâm Đại quả) — hưởng cảnh dư của Đổng lực, không tạo nghiệp.',
        'Lộ này minh hoạ tâm hộ kiếp thọ xả (Quan sát thọ xả quả thiện vô nhân), kể cả sau Đổng lực thọ hỷ và Đổng lực thọ ưu.',
      ],
      example:
        tone === 'kusala'
          ? `${SENSE_EXAMPLE[door.id]}, rồi khởi tâm thiện hoan hỷ hợp trí, sau đó trở về hộ kiếp.`
          : tone === 'lobha'
            ? `${SENSE_EXAMPLE[door.id]}, rồi khởi tâm tham, muốn nắm giữ.`
            : tone === 'dosa'
              ? `${SENSE_EXAMPLE[door.id]}, rồi khởi tâm sân, khó chịu, muốn đẩy ra.`
              : tone === 'moha'
                ? `${SENSE_EXAMPLE[door.id]}, rồi tâm rơi vào mê mờ, phân vân, không rõ đúng sai.`
                : 'Một cảnh sắc rất rõ hiện ra nơi con mắt.',
    },
    drafts,
    door,
  )
}

// ───────────── Lộ ý môn (manodvāra-vīthi) ─────────────

export type MindJavana =
  | '001' // Tham thọ hỷ hợp tà vô trợ
  | '003' // Tham thọ hỷ ly tà vô trợ
  | '009' // Sân thọ ưu hợp phẫn vô trợ
  | '010' // Sân thọ ưu hợp phẫn hữu trợ
  | '011' // Si hợp hoài nghi
  | '012' // Si hợp phóng dật
  | '055' // Đại thiện thọ hỷ hợp trí vô trợ
  | '057' // Đại thiện thọ hỷ ly trí vô trợ
  | '059' // Đại thiện thọ xả hợp trí vô trợ
  | '061' // Đại thiện thọ xả ly trí vô trợ

/** Các tâm làm Đổng lực trong lộ ngũ môn của phàm nhân. */
export const PANCA_JAVANA_IDS: SenseJavana[] = ['055', '001', '003', '009', '011', '012']

export const MIND_JAVANAS: { id: MindJavana; tone: JavanaTone }[] = [
  { id: '001', tone: 'lobha' },
  { id: '003', tone: 'lobha' },
  { id: '009', tone: 'dosa' },
  { id: '010', tone: 'dosa' },
  { id: '011', tone: 'moha' },
  { id: '012', tone: 'moha' },
  { id: '055', tone: 'kusala' },
  { id: '057', tone: 'kusala' },
  { id: '059', tone: 'kusala' },
  { id: '061', tone: 'kusala' },
]

export function toneOfJavana(citta: RawCitta): JavanaTone {
  if (citta.kind === 'akusala') {
    if (citta.id <= '008') return 'lobha'
    if (citta.id === '009' || citta.id === '010') return 'dosa'
    return 'moha'
  }
  // Đổng lực của phàm nhân và bậc hữu học chỉ là đại thiện hoặc bất thiện;
  // tâm duy tác (kiriya) chỉ làm Đổng lực nơi bậc A-la-hán.
  return 'kusala'
}

export const BHAVANGA_ID = H
export const TADA_ID = TADA

export interface MindOptions {
  /** Có 2 sát-na Na cảnh (cảnh rất rõ) hay không (cảnh rõ). */
  tada: boolean
  /** Số hộ kiếp vừa qua (0–1). */
  atita?: 0 | 1
}

export function manoScenario(javanaId: MindJavana, options: MindOptions = { tada: false }): VithiScenario {
  const javana = getCitta(javanaId)
  const tone = toneOfJavana(javana)
  if (!MIND_JAVANAS.some((j) => j.id === javanaId) || javana.kind === 'kiriya') {
    throw new Error(`Tâm ${javanaId} không nằm trong danh mục Đổng lực của bản thử`)
  }
  const { tada, atita = 1 } = options
  const drafts: Draft[] = [
    { role: 'bhavanga', cittaId: H, label: 'Hộ kiếp (trước lộ)', labelPali: 'Bhavaṅga' },
    ...(atita === 1 ? [{ role: 'atita' as const, cittaId: H }] : []),
    { role: 'calana', cittaId: H },
    { role: 'upaccheda', cittaId: H },
    { role: 'manoAvajjana', cittaId: MANO_AVAJJANA },
    ...javanaRun(javanaId),
    ...(tada
      ? [
          { role: 'tada' as const, cittaId: TADA },
          { role: 'tada' as const, cittaId: TADA },
        ]
      : []),
    { role: 'bhavanga', cittaId: H, label: 'Hộ kiếp (sau lộ)', labelPali: 'Bhavaṅga' },
  ]
  const abbrev = tone === 'kusala' ? 'thiện' : tone === 'lobha' ? 'Tham căn' : tone === 'dosa' ? 'Sân căn' : 'Si căn'
  return build(
    `mano-${javanaId}-${tada ? 'tada' : 'notada'}-${atita}`,
    {
      title: `Lộ ý môn · ${JAVANA_TONE_LABEL[tone]}`,
      pali: `Manodvāra-vīthi (${abbrev})`,
      summary: tada
        ? `Lộ ý môn đủ ${drafts.length - 2} sát-na tâm khách: ${atita === 1 ? 'Hộ kiếp vừa qua, Rúng động, Dứt dòng, ' : 'Rúng động, Dứt dòng, '}Khán ý môn, 7 Đổng lực và 2 Na cảnh, rồi trở về hộ kiếp.`
        : `Lộ ý môn ${atita === 1 ? '' : 'không có hộ kiếp vừa qua: '}Rúng động, Dứt dòng, Khán ý môn và 7 Đổng lực, rồi trở về hộ kiếp — không có Na cảnh.`,
      javanaCitta: javana,
      javanaTone: tone,
      door: 'mano',
      notes: [
        atita === 1
          ? 'Lộ ý môn bắt cảnh pháp (quá khứ, vị lai, danh pháp, chế định) nên phần nhiều không cần sát-na hộ kiếp vừa qua. Lộ này minh hoạ cảnh sắc hiện tại rất rõ nên có 1 hộ kiếp vừa qua; bỏ chọn “Có hộ kiếp vừa qua” để xem lộ 8 sát-na.'
          : 'Đây là lộ ý môn gọn nhất: Hộ kiếp rúng động, Hộ kiếp dứt dòng, Khán ý môn, 7 Đổng lực rồi chìm vào hộ kiếp — đúng mô tả “Rúng động → Dứt dòng → Ý môn khai ý → Đổng lực #1–#7 → Hộ kiếp”.',
        tada
          ? 'Đủ duyên cảnh rất rõ nên có 2 sát-na Na cảnh — tâm quả Dục giới (ở đây là Đại quả thọ hỷ ly trí vô trợ) hưởng cảnh dư.'
          : 'Lộ chót ở Đổng lực rồi chìm vào hộ kiếp, không có Na cảnh.',
        'Khán ý môn là tâm vô nhân duy nhất của lộ ý môn; nó hướng tâm đến cảnh và kiêm luôn phận sự xác định. Nó có 11 tâm sở cố định (7 Biến hành + Tầm, Tứ, Thắng giải, Cần) và không mang tâm sở bất thiện nào — nền “Si phần” chỉ thực sự hiện ra ở sát-na Đổng lực.',
        'Bảy Đổng lực cùng một loại tâm; chính chúng tạo ý nghiệp (thiện hoặc bất thiện).',
        tone === 'kusala'
          ? 'Đổng lực thiện có các tâm sở tịnh hảo và không có tâm sở bất thiện nào. Bảy Đổng lực cùng một tâm; ở đây tâm hộ kiếp và Na cảnh minh hoạ thọ xả.'
          : 'Mười hai tâm bất thiện, dù thuộc Tham căn, Sân căn hay Si căn, đều có đủ 4 Si phần (si, vô tàm, vô quý, phóng dật). Vì vậy khi đi từ Khán ý môn sang Đổng lực bất thiện, bốn tâm sở này luôn nằm trong nhóm mới sanh.',
      ],
      example:
        tone === 'lobha'
          ? 'Nhớ lại một cảnh đã từng ưa thích rồi khởi tâm tham.'
          : tone === 'dosa'
            ? 'Nghĩ tới lời làm mình khó chịu rồi khởi tâm sân.'
            : tone === 'moha'
              ? 'Tâm lơ đãng, phân vân không biết đúng sai.'
              : 'Khéo tác ý, khởi tâm thiện hợp trí sau khi suy xét.',
    },
    drafts,
  )
}

/** Mã lộ kiểu giáo trình, ví dụ "H – V – R – D – K – N – T – Q – X – J×7 – Na×2 – H". */
export function vithiFormula(scenario: VithiScenario): string {
  const parts: string[] = []
  for (const m of scenario.moments) {
    const code = ROLE_CODE[m.role]
    const isLast = m.index === scenario.moments.length
    const repeats = m.role === 'javana' || m.role === 'tada' || m.role === 'atita'
    if (repeats && m.occurrence === 1) {
      const run = scenario.moments.filter((x) => x.role === m.role && x.index >= m.index)
      const n = run.findIndex((x) => x.role !== m.role)
      const total = n === -1 ? run.length : n
      parts.push(total > 1 ? `${code}×${total}` : code)
    } else if (!repeats) {
      parts.push(code)
    }
    void isLast
  }
  return parts.join(' – ')
}

/** Tâm sở của một sát-na — suy ra từ dữ liệu tâm. */
export function momentFactors(moment: Moment) {
  return cittaFactors(moment.citta)
}

// ───────────── So sánh hai sát-na liên tiếp ─────────────

export interface MomentDiff {
  /** Tâm sở mới sanh so với sát-na trước. */
  added: string[]
  /** Tâm sở cố định của sát-na trước nay vắng mặt. */
  removed: string[]
  /** Tâm sở cố định ở cả hai sát-na. */
  /** Tâm sở bất định của sát-na trước: có thể còn sanh, có thể không. */
  dimmed: string[]
  /** Tâm sở cố định ở cả hai sát-na. */
  kept: string[]
}

export function diffMoments(prev: Moment | undefined, next: Moment): MomentDiff {
  if (!prev) return { added: [...next.citta.always], removed: [], dimmed: [], kept: [] }
  // Xét cả tâm sở bất định của sát-na trước: Tham, Sân… không bao giờ "tắt đi" khi
  // bước sang Đổng lực thiện, dù ở sát-na trước chúng chỉ là tâm sở có thể sanh.
  const a = new Set([...prev.citta.always, ...prev.citta.sometimes])
  const b = new Set(next.citta.always)
  return {
    added: [...b].filter((id) => !a.has(id)),
    removed: [...a].filter((id) => !b.has(id) && prev.citta.always.includes(id)),
    dimmed: [...a].filter((id) => !b.has(id) && !prev.citta.always.includes(id)),
    kept: [...b].filter((id) => prev.citta.always.includes(id)),
  }
}
