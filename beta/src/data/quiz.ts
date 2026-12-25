// Bộ sinh câu hỏi trắc nghiệm từ CHÍNH dữ liệu của app — không có câu hỏi viết tay
// rời rạc, nên mọi đáp án đều khớp với Bảng Nêu và Lộ trình tâm đang hiển thị.

import type { RawCitta, RawCetasika } from './raw-types'
import {
  CITTAS,
  CETASIKAS,
  GROUP_LABEL,
  presenceNote,
  cittaFactors,
  cittaFormula,
  cittasWith,
  getCitta,
  getCetasika,
  sometimesRule,
} from './doctrine'
import { capitalize, cittaName, factorInline, factorListName, factorName as factorDisplay } from './names'
import { diffMoments, manoScenario } from './vithi'

export type QuizTopic = 'transition' | 'niyata' | 'count' | 'sampayoga' | 'sampayutta'

export const TOPIC_LABEL: Record<QuizTopic, { vi: string; desc: string }> = {
  transition: { vi: 'Phản xạ sát-na', desc: 'Khán ý môn → Đổng lực: tâm sở nào vừa sanh, tâm nào giữ nguyên?' },
  niyata: { vi: 'Cố định & bất định', desc: 'Phân biệt tâm sở cố định (niyata) và bất định (aniyata).' },
  count: { vi: 'Đếm tâm sở', desc: 'Cộng dồn từng lớp để ra số tâm sở của một tâm.' },
  sampayoga: { vi: 'Tương ưng pháp', desc: 'Một tâm sở phối hợp với những loại tâm nào?' },
  sampayutta: { vi: 'Nhiếp pháp', desc: 'Một tâm gồm những nhóm tâm sở nào?' },
}

export interface QuizOption {
  id: string
  label: string
}

export interface QuizQuestion {
  /** Khoá ổn định để ghi tiến độ từng câu. */
  id: string
  topic: QuizTopic
  prompt: string
  context?: string
  options: QuizOption[]
  correctId: string
  explanation: string
  /** Liên kết tới màn liên quan để học sâu hơn. */
  link?: { label: string; tab: 'board' | 'vithi' | 'compare'; cittaId?: string; cetasikaId?: string }
}

/** Bộ số giả ngẫu nhiên có hạt giống → đề tái lập được khi chia sẻ. */
export function mulberry32(seed: number): () => number {
  let a = seed >>> 0
  return () => {
    a = (a + 0x6d2b79f5) >>> 0
    let t = a
    t = Math.imul(t ^ (t >>> 15), t | 1)
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61)
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296
  }
}

function shuffle<T>(items: readonly T[], rand: () => number): T[] {
  const out = [...items]
  for (let i = out.length - 1; i > 0; i--) {
    const j = Math.floor(rand() * (i + 1))
    ;[out[i], out[j]] = [out[j], out[i]]
  }
  return out
}

/** Tên tâm sở đặt giữa câu, theo mã: "ADHIMOKKHA" → "thắng giải". */
const factorName = (id: string): string => factorInline(getCetasika(id).vi)
/** Tên tâm sở đặt đầu câu: "ADHIMOKKHA" → "Thắng giải". */
const factorStartName = (id: string): string => capitalize(factorInline(getCetasika(id).vi))
/** Tên ngắn trong danh sách: "nhất hành (định)" → "nhất hành". */
const listName = (id: string): string => factorListName(getCetasika(id).vi)
/** "Tâm Sân thọ ưu…" → "tâm sân thọ ưu…" để đặt giữa câu. */
const lowerFirst = (vi: string): string => cittaName(vi).replace('Tâm ', 'tâm ')
const nameOfCitta = (citta: RawCitta): string => cittaName(citta.vi)
const nameOfCetasika = (c: RawCetasika): string => factorInline(c.vi)

/** Chọn `n` phương án nhiễu khác đáp án đúng, không trùng. */
function distractors<T>(pool: readonly T[], correct: T, n: number, rand: () => number, key: (t: T) => string): T[] {
  const seen = new Set<string>([key(correct)])
  const out: T[] = []
  for (const item of shuffle(pool, rand)) {
    const k = key(item)
    if (seen.has(k)) continue
    seen.add(k)
    out.push(item)
    if (out.length === n) break
  }
  return out
}

// ───────────────── 1. Phản xạ sát-na: Khán ý môn → Đổng lực #1 ─────────────────

const TRANSITION_JAVANAS = ['001', '009', '011', '012', '055', '057', '059'] as const

function transitionQuestions(rand: () => number, limit: number): QuizQuestion[] {
  const out: QuizQuestion[] = []
  for (const javanaId of shuffle(TRANSITION_JAVANAS, rand)) {
    const scenario = manoScenario(javanaId, { tada: false })
    const kym = scenario.moments.find((m) => m.role === 'manoAvajjana')!
    const j1 = scenario.moments.find((m) => m.role === 'javana')!
    const diff = diffMoments(kym, j1)
    const javana = j1.citta
    const base = {
      id: `transition-${javanaId}`,
      topic: 'transition' as const,
      context: `Lộ ý môn: ${nameOfCitta(kym.citta)} (${kym.citta.always.length} tâm sở cố định) → ${nameOfCitta(javana)} (${cittaFactors(javana).fixed} tâm sở cố định).`,
      link: { label: 'Mở lộ trình này', tab: 'vithi' as const, cittaId: javanaId },
    }

    if (diff.added.length > 0) {
      const correct = getCetasika(diff.added[Math.floor(rand() * diff.added.length)])
      const pool = CETASIKAS.filter((c) => !diff.added.includes(c.id) && kym.citta.always.includes(c.id))
      const wrong = distractors(pool.length >= 3 ? pool : CETASIKAS.filter((c) => !diff.added.includes(c.id)), correct, 3, rand, (c) => c.id)
      out.push({
        ...base,
        prompt: `Khi chuyển từ Khán ý môn sang Đổng lực #1 (${lowerFirst(javana.vi)}), tâm sở nào MỚI SANH?`,
        options: shuffle([correct, ...wrong], rand).map((c) => ({ id: c.id, label: `${factorDisplay(c.vi)} (${c.pali})` })),
        correctId: correct.id,
        explanation: javana.kind === 'akusala'
          ? `Các tâm sở mới sanh: ${diff.added.map(factorName).join(', ')}. Những tâm sở sau vẫn giữ nguyên từ sát-na trước: ${diff.kept.map(listName).join(', ')}.`
          : `Có ${diff.added.length} tâm sở mới sanh: ${diff.added.slice(0, 6).map(listName).join(', ')}… và ${diff.added.length - 6} tâm sở khác — đủ 19 Tịnh hảo biến hành${javana.always.includes('PITI') ? ' cùng Hỷ' : ''}${javana.always.includes('CHANDA') ? ', Dục' : ''}${javana.always.includes('PANNA') ? ' và Tuệ quyền' : ''} khởi lên trong cùng một sát-na.`,
      })
    }

    // Tâm sở GIỮ NGUYÊN: chỉ hỏi về bảy Biến hành (có trong cả hai sát-na);
    // nhiễu là những tâm sở chắc chắn không có mặt ở một trong hai sát-na.
    {
      const correct = getCetasika(diff.kept[Math.floor(rand() * diff.kept.length)])
      const absentEither = CETASIKAS.filter((c) => !kym.citta.always.includes(c.id) && !kym.citta.sometimes.includes(c.id))
      const wrong = distractors(absentEither, correct, 3, rand, (c) => c.id)
      out.push({
        ...base,
        id: `keep-${javanaId}-${correct.id}`,
        prompt: `Tâm sở nào GIỮ NGUYÊN khi đi từ Khán ý môn sang Đổng lực #1 (${lowerFirst(javana.vi)})?`,
        options: shuffle([correct, ...wrong], rand).map((c) => ({ id: c.id, label: `${factorDisplay(c.vi)} (${c.pali})` })),
        correctId: correct.id,
        explanation: `Bảy tâm sở Biến hành (Xúc, Thọ, Tưởng, Tư, Nhất hành, Mạng quyền, Tác ý) có mặt trong mọi sát-na — từ hộ kiếp, Khán ý môn cho đến Đổng lực. ${factorDisplay(correct.vi)} thuộc nhóm này.`,
      })
    }
    if (out.length >= limit * 2) break
  }
  return shuffle(out, rand).slice(0, limit)
}

// ───────────────── 2. Cố định (niyata) & bất định (aniyata) ─────────────────

const NIYATA_CITTAS = ['001', '002', '009', '010', '011', '012', '055', '057', '063', '071', '079', '106'] as const

function niyataQuestions(rand: () => number, limit: number): QuizQuestion[] {
  const out: QuizQuestion[] = []
  for (const id of shuffle(NIYATA_CITTAS, rand)) {
    const citta = getCitta(id)
    const f = cittaFactors(citta)
    const rule = sometimesRule(citta)
    if (f.sometimes.length > 0) {
      const correct = f.sometimes[Math.floor(rand() * f.sometimes.length)]
      const wrong = distractors(f.always, correct, 3, rand, (c) => c.id)
      out.push({
        id: `aniyata-${id}`,
        topic: 'niyata',
        prompt: `Trong ${lowerFirst(citta.vi)}, tâm sở nào là BẤT ĐỊNH (aniyata) — sanh tuỳ duyên?`,
        options: shuffle([correct, ...wrong], rand).map((c) => ({ id: c.id, label: `${factorDisplay(c.vi)} (${c.pali})` })),
        correctId: correct.id,
        explanation: rule?.vi ?? `${factorStartName(correct.id)} không cố định trong tâm này.`,
        link: { label: 'Xem trên Bảng Nêu', tab: 'board', cittaId: id },
      })
      if (rule?.exactlyOne) {
        const correctCount = f.fixed + 1
        const wrongCounts = distractors([f.fixed, f.fixed + 2, f.fixed + 3, f.fixed - 1, f.fixed + 4], correctCount, 3, rand, (n) => String(n))
        out.push({
          id: `exactly-one-${id}`,
          topic: 'niyata',
          prompt: `Một ${lowerFirst(citta.vi)} thật sự có bao nhiêu tâm sở đồng sanh trong một sát-na?`,
          options: shuffle([correctCount, ...wrongCounts], rand).map((n) => ({ id: String(n), label: `${n} tâm sở` })),
          correctId: String(correctCount),
          explanation: `Có ${f.fixed} tâm sở cố định. Tật, Lận, Hối là ba tâm sở bất định nhưng không đồng sanh: mỗi sát-na chỉ có đúng một trong ba, nên tổng cộng ${correctCount} tâm sở.`,
          link: { label: 'Xem trên Bảng Nêu', tab: 'board', cittaId: id },
        })
      }
    } else {
      // Tâm không có tâm sở bất định → hỏi "tâm nào KHÔNG có tâm sở bất định"
      const correct = citta
      const wrongIds = CITTAS.filter((c) => c.sometimes.length > 0 && c.id !== id)
      const wrong = distractors(wrongIds, correct, 3, rand, (c) => c.id)
      out.push({
        id: `niyata-only-${id}`,
        topic: 'niyata',
        prompt: 'Tâm nào sau đây chỉ gồm toàn tâm sở CỐ ĐỊNH (không có tâm sở bất định)?',
        options: shuffle([correct, ...wrong], rand).map((c) => ({ id: c.id, label: c.vi })),
        correctId: correct.id,
        explanation: `${nameOfCitta(correct)} có ${f.fixed} tâm sở, tất cả đều cố định. Các phương án còn lại có tâm sở bất định.`,
        link: { label: 'Xem trên Bảng Nêu', tab: 'board', cittaId: id },
      })
    }
  }
  return shuffle(out, rand).slice(0, limit)
}

// ───────────────── 3. Đếm tâm sở theo công thức ─────────────────

const COUNT_CITTAS = [
  '001', '003', '005', '007', '009', '010', '011', '012', '013', '018', '026', '027', '028', '029', '030',
  '055', '057', '059', '061', '063', '065', '079', '081', '083', '094', '106', '108', '109',
] as const

function countQuestions(rand: () => number, limit: number): QuizQuestion[] {
  const out: QuizQuestion[] = []
  for (const id of shuffle(COUNT_CITTAS, rand)) {
    const citta = getCitta(id)
    const formula = cittaFormula(citta)
    const correct = formula.fixedTotal
    const rule = sometimesRule(citta)
    const choices = new Set<number>([correct])
    const spread = [-3, -2, -1, 1, 2, 3, 4, 5]
    for (const d of shuffle(spread, rand)) {
      const v = correct + d
      if (v >= 7 && v <= 42) choices.add(v)
      if (choices.size === 4) break
    }
    const explanationParts = [formula.terms.map((t) => t.label).join(' + ') + ` = ${correct} tâm sở cố định.`]
    if (formula.optional.length > 0) {
      explanationParts.push(
        rule?.exactlyOne
          ? `Thêm 1 tâm sở bất định trong Tật/Lận/Hối → mỗi sát-na có ${correct + 1} tâm sở.`
          : `Còn ${formula.optional.length} tâm sở bất định (${formula.optional.map((c) => listName(c.id)).join(', ')}) sanh tuỳ duyên.`,
      )
    }
    out.push({
      id: `count-${id}`,
      topic: 'count',
      prompt: `${cittaName(citta.vi)} có bao nhiêu tâm sở CỐ ĐỊNH?`,
      context: citta.pali,
      options: shuffle([...choices], rand).map((n) => ({ id: String(n), label: `${n} tâm sở` })),
      correctId: String(correct),
      explanation: explanationParts.join(' '),
      link: { label: 'Xem công thức trên Bảng Nêu', tab: 'board', cittaId: id },
    })
  }
  return shuffle(out, rand).slice(0, limit)
}

// ───────────────── 4. Tương ưng pháp: Tâm sở → Tâm ─────────────────

const SAMPAYOGA_CETASIKAS = [
  'PHASSA', 'VITAKKA', 'VICARA', 'ADHIMOKKHA', 'VIRIYA', 'PITI', 'CHANDA',
  'MOHA', 'LOBHA', 'DITTHI', 'MANA', 'DOSA', 'THINA', 'VICIKICCHA',
  'SADDHA', 'SAMMAVACA', 'KARUNA', 'PANNA',
] as const

function sampayogaQuestions(rand: () => number, limit: number): QuizQuestion[] {
  const out: QuizQuestion[] = []
  for (const id of shuffle(SAMPAYOGA_CETASIKAS, rand)) {
    const cetasika = getCetasika(id)
    const withList = cittasWith(id)
    const n = withList.length
    // (a) Tâm nào KHÔNG có tâm sở này?
    const without = CITTAS.filter((c) => !c.always.includes(id) && !c.sometimes.includes(id))
    if (without.length > 0 && withList.length >= 4) {
      const correct = without[Math.floor(rand() * without.length)]
      const wrong = distractors(withList.map((x) => x.citta), correct, 3, rand, (c) => c.id)
      out.push({
        id: `without-${id}-${correct.id}`,
        topic: 'sampayoga',
        prompt: `Tâm nào sau đây KHÔNG có tâm sở ${nameOfCetasika(cetasika)} (${cetasika.pali})?`,
        options: shuffle([correct, ...wrong], rand).map((c) => ({ id: c.id, label: c.vi })),
        correctId: correct.id,
        explanation: `${factorDisplay(cetasika.vi)} phối hợp với ${n} tâm. ${nameOfCitta(correct)} không nằm trong số đó. ${presenceNote(cetasika)}.`,
        link: { label: 'Tra tâm sở này', tab: 'board', cetasikaId: id },
      })
    }
    // (b) Có bao nhiêu tâm chứa tâm sở này?
    const choices = new Set<number>([n])
    for (const d of shuffle([-9, -4, -2, -1, 1, 2, 3, 8, 16], rand)) {
      const v = n + d
      if (v >= 1 && v <= 121) choices.add(v)
      if (choices.size === 4) break
    }
    const groups = new Set(withList.map((x) => x.citta.bhumi))
    const explanation =
      cetasika.group === 'sabbacittasadharana'
        ? `${factorDisplay(cetasika.vi)} là tâm sở Biến hành — có mặt trong tất cả 121 tâm, không ngoại lệ.`
        : cetasika.group === 'pakinnaka'
          ? `${factorDisplay(cetasika.vi)} là tâm sở Biệt cảnh — sanh tuỳ loại tâm, có trong ${n} tâm thuộc ${[...groups].length} nhóm tâm.`
          : `${factorDisplay(cetasika.vi)} là tâm sở ${GROUP_LABEL[cetasika.group].vi.toLowerCase()} — không bao giờ sanh trong tâm bất thiện và vô nhân; trong 121 tâm, nó có mặt ở ${n} tâm.`
    out.push({
      id: `howmany-${id}`,
      topic: 'sampayoga',
      prompt: `Tâm sở ${nameOfCetasika(cetasika)} (${cetasika.pali}) phối hợp với bao nhiêu trong 121 tâm?`,
      options: shuffle([...choices], rand).map((v) => ({ id: String(v), label: `${v} tâm` })),
      correctId: String(n),
      explanation,
      link: { label: 'Tra tâm sở này', tab: 'board', cetasikaId: id },
    })
  }
  return shuffle(out, rand).slice(0, limit)
}

// ───────────────── 5. Nhiếp pháp: Tâm → nhóm tâm sở ─────────────────

type FactorGroup = 'sabbacittasadharana' | 'pakinnaka' | 'akusala' | 'sobhana'
const FACTOR_GROUPS: FactorGroup[] = ['sabbacittasadharana', 'pakinnaka', 'akusala', 'sobhana']

/** Bốn nhóm lớn của 52 tâm sở có mặt / vắng mặt trong một tâm. */
export function groupsOfCitta(citta: RawCitta): { present: FactorGroup[]; absent: FactorGroup[] } {
  const present = new Set([...citta.always, ...citta.sometimes])
  const has = (g: FactorGroup): boolean => CETASIKAS.some((c) => c.group === g && present.has(c.id))
  return { present: FACTOR_GROUPS.filter(has), absent: FACTOR_GROUPS.filter((g) => !has(g)) }
}

const SAMPAYUTTA_CITTAS = ['001', '009', '011', '027', '028', '030', '055', '057', '063', '079', '094', '106'] as const

function sampayuttaQuestions(rand: () => number, limit: number): QuizQuestion[] {
  const out: QuizQuestion[] = []
  for (const id of shuffle(SAMPAYUTTA_CITTAS, rand)) {
    const citta = getCitta(id)
    const present = new Set([...citta.always, ...citta.sometimes])
    // (a) Nhóm nào vắng mặt hoàn toàn trong tâm này?
    const { present: presentGroups, absent } = groupsOfCitta(citta)
    // Tâm chỉ có nhóm Biến hành (Ngũ song thức) thì chỉ hỏi được về nhóm Bất thiện — tâm nào cũng thiếu.
    const askable = presentGroups.length >= 2 ? absent : presentGroups.length === 1 && presentGroups[0] === 'sabbacittasadharana' ? absent.filter((g) => g === 'akusala') : []
    if (askable.length > 0) {
      const correctGroup = askable[Math.floor(rand() * askable.length)]
      // Nhiễu: các nhóm CÓ MẶT trong tâm này, tối thiểu luôn có nhóm Biến hành (nên đủ 3 phương án).
      // Nhiễu: các nhóm CÓ MẶT trong tâm này, rồi thêm nhóm vắng mặt còn lại (nếu cần) cho đủ 3 phương án.
      const wrongGroups = presentGroups.slice(0, 3)
      out.push({
        id: `absent-group-${id}-${correctGroup}`,
        topic: 'sampayutta',
        prompt: `Nhóm tâm sở nào KHÔNG có mặt trong ${lowerFirst(citta.vi)}?`,
        options: shuffle([correctGroup, ...wrongGroups], rand).map((g) => ({ id: g, label: `${GROUP_LABEL[g].vi} (${GROUP_LABEL[g].pali})` })),
        correctId: correctGroup,
        explanation: `Tâm này có ${citta.always.length} tâm sở cố định, thuộc nhóm ${presentGroups.map((g) => GROUP_LABEL[g].vi.toLowerCase()).join(', ')}. Nhóm ${GROUP_LABEL[correctGroup].vi.toLowerCase()} vắng mặt hoàn toàn.`,
        link: { label: 'Xem trên Bảng Nêu', tab: 'board', cittaId: id },
      })
    }
    // (b) Tâm bất thiện: tâm sở bất thiện nào KHÔNG có trong tâm này?
    if (citta.bhumi === 'akusala') {
      const akusalaAbsent = CETASIKAS.filter((c) => c.group === 'akusala' && !present.has(c.id))
      const akusalaPresent = CETASIKAS.filter((c) => c.group === 'akusala' && present.has(c.id))
      if (akusalaAbsent.length >= 3 && akusalaPresent.length >= 3) {
        const correct = akusalaAbsent[Math.floor(rand() * akusalaAbsent.length)]
        const wrong = distractors(akusalaPresent, correct, 3, rand, (c) => c.id)
        const fixed = akusalaPresent.filter((c) => citta.always.includes(c.id)).map((c) => listName(c.id))
        const sometimes = akusalaPresent.filter((c) => citta.sometimes.includes(c.id)).map((c) => listName(c.id))
        out.push({
          id: `akusala-out-${id}-${correct.id}`,
          topic: 'sampayutta',
          prompt: `Tâm sở bất thiện nào sau đây KHÔNG có trong ${lowerFirst(citta.vi)}?`,
          options: shuffle([correct, ...wrong], rand).map((c) => ({ id: c.id, label: `${factorDisplay(c.vi)} (${c.pali})` })),
          correctId: correct.id,
          explanation: `Tâm này có các tâm sở bất thiện cố định: ${fixed.join(', ')}${sometimes.length > 0 ? `; và bất định: ${sometimes.join(', ')}` : ''}. ${factorDisplay(correct.vi)} không phối hợp với tâm này.`,
          link: { label: 'Xem trên Bảng Nêu', tab: 'board', cittaId: id },
        })
      }
    }
  }
  return shuffle(out, rand).slice(0, limit)
}

// ───────────────── Sinh đề ─────────────────

export interface QuizOptions {
  seed: number
  /** Tổng số câu. */
  count?: number
  topics?: QuizTopic[]
}

export const ALL_TOPICS: QuizTopic[] = ['transition', 'niyata', 'count', 'sampayoga', 'sampayutta']

export function buildQuiz(options: QuizOptions): QuizQuestion[] {
  const { seed, count = 10 } = options
  const topics = options.topics && options.topics.length > 0 ? options.topics : ALL_TOPICS
  const rand = mulberry32(seed)
  const per = Math.max(2, Math.ceil(count / topics.length) + 1)
  const generators: Record<QuizTopic, (r: () => number, n: number) => QuizQuestion[]> = {
    transition: transitionQuestions,
    niyata: niyataQuestions,
    count: countQuestions,
    sampayoga: sampayogaQuestions,
    sampayutta: sampayuttaQuestions,
  }
  const picked: QuizQuestion[] = []
  const queues = topics.map((t) => shuffle(generators[t](rand, per + 2), rand))
  // Lấy luân phiên từng chủ đề để đề cân bằng, bỏ câu trùng nội dung.
  const seenPrompt = new Set<string>()
  let guard = 0
  while (picked.length < count && guard < 200) {
    guard++
    let progressed = false
    for (const queue of queues) {
      if (picked.length >= count) break
      const q = queue.shift()
      if (!q) continue
      progressed = true
      const key = `${q.topic}|${q.prompt}`
      if (seenPrompt.has(key)) continue
      seenPrompt.add(key)
      picked.push(q)
    }
    if (!progressed) break
  }
  return picked.slice(0, count)
}

/** Số câu tối đa sinh được cho từng chủ đề (để hiển thị trên màn chọn). */
export function quizPoolSize(topic: QuizTopic): number {
  const rand = mulberry32(1)
  const generators: Record<QuizTopic, (r: () => number, n: number) => QuizQuestion[]> = {
    transition: transitionQuestions,
    niyata: niyataQuestions,
    count: countQuestions,
    sampayoga: sampayogaQuestions,
    sampayutta: sampayuttaQuestions,
  }
  return generators[topic](rand, 1000).length
}

export type { RawCitta, RawCetasika }
