// Tên hiển thị tiếng Việt cho dữ liệu gốc.

import { CITTAS } from './doctrine'

/** "Thắng Giải" → "Thắng giải": viết hoa chữ đầu, các chữ sau viết thường. */
export const factorName = (vi: string): string => vi.trim().toLocaleLowerCase('vi').replace(/^./, (c) => c.toLocaleUpperCase('vi'))

/** "Hoài Nghi" → "hoài nghi": tên tâm sở nằm giữa câu, sau từ nối ("không có hoài nghi"). */
export const factorInline = (vi: string): string => vi.trim().toLocaleLowerCase('vi')

/** "Sân" → "sân": chữ đầu viết thường. */
export const lowerFirst = (s: string): string => s.charAt(0).toLocaleLowerCase('vi') + s.slice(1)

/** Tên tâm sở đặt trong một danh sách liệt kê: viết hoa chữ đầu ("Xúc, Thọ, Tưởng…"). */
export function factorListName(vi: string): string {
  return factorName(vi)
}

/** "tâm Đại thiện…" → "Tâm Đại thiện…": viết hoa chữ đầu. */
export const capitalize = (s: string): string => s.charAt(0).toLocaleUpperCase('vi') + s.slice(1)

/** Từ được viết hoa ở mọi vị trí trong tên tâm ("tâm Tham", "Tâm Đại Duy Tác"): chữ đầu viết hoa. */
const PROPER = new Set(['Tâm', 'Tham', 'Sân', 'Si', 'Đại', 'Duy', 'Tác', 'A-la-hán'])

/**
 * Tên tâm viết theo văn xuôi: "Tâm Đại Duy Tác Thọ Xả Ly Trí Hữu Trợ" → "Tâm Đại Duy Tác thọ xả ly trí hữu trợ".
 * Chữ "Tâm" đứng đầu tên và danh từ riêng của từng loại tâm ("Tham", "Sân", "Si", "Đại Duy Tác", "A-la-hán") giữ chữ hoa, còn lại viết thường.
 */
export function cittaName(vi: string): string {
  return vi
    .trim()
    .split(/\s+/)
    .map((w, n) => {
      const bare = w.replace(/[()]/g, '')
      if (n === 0) return w // chữ đầu tên luôn viết hoa: "Nhãn thức…", "Tâm thiện…"
      return PROPER.has(bare) ? w : w.toLocaleLowerCase('vi')
    })
    .join(' ')
}

/** Tên tâm rút gọn, bỏ chữ "Tâm" ở đầu: "Si thọ xả hợp hoài nghi". */
export function cittaShort(vi: string): string {
  const full = cittaName(vi)
  return full.startsWith('Tâm ') ? full.slice(4) : full
}

// ───────────────────────── Ghi chú tiếng Việt ─────────────────────────
//
// Ghi chú trong dữ liệu gốc được viết tay, chữ hoa không thống nhất ("Tâm Si Hoài Nghi… Không có Thắng Giải…
// 13-Thắng Giải-Hỷ-Dục"). Hàm tidyNote chỉ chuẩn hoá cách viết hoa để hiển thị, không đổi nội dung. Việc xử lý dựa trên danh sách từ,
// không dùng biểu thức chính quy theo bảng chữ cái, nên không phụ thuộc cách mã hoá tiếng Việt. Các quy tắc:
//
//  - tên tâm viết theo văn xuôi, giống hệt tên đang hiển thị trên giao diện: "Tâm Si hoài nghi", "tâm Tham", "Tâm Đại thiện…",
//    "Tâm quả siêu thế Nhập Lưu quả sơ thiền". Dữ liệu viết hoa từng chữ ("Tâm Sân Thọ Ưu Hợp Phẫn Vô Trợ", "Tâm Thiện Sắc Giới Sơ
//    Thiền") thì được viết lại; danh từ riêng trong tên tâm ("Tham", "Sân", "Si", "Đại", "Duy Tác", "A-la-hán") và "Nhập Lưu", "Nhứt
//    Lai", "Bất Lai" vẫn viết hoa;
//  - tên tâm sở và thuật ngữ khác: viết thường ở giữa câu, kể cả ở cuối câu ("không có thắng giải", "vô tàm, vô quý", "+ 4 Si phần +
//    hoài nghi"), viết hoa chữ đầu khi mở đầu câu và khi làm nhãn ("Hợp Tà:", "Vô Trợ:"). Ngoại lệ, "Thắng Giải", "Tà kiến" đã viết hoa
//    chữ đầu trong dữ liệu thì được giữ;
//  - tên nhóm tâm sở ("4 Si phần", "7 Biến hành", "tâm sở Si phần") và tên tâm sở một chữ ("không có Hỷ", "Tật, Lận, Hối", "+ Bi +
//    Tùy Hỷ") viết hoa chữ đầu, như cách giáo trình trình bày công thức;
//  - tên thọ viết hoa cả hai chữ: "Thọ Hỷ", "Thọ Xả", "Thọ Ưu" — trừ khi nằm trong tên tâm ("Tâm Tham thọ hỷ hợp tà vô trợ").

/** Chỗ giữ tên tâm trong lúc chuẩn hoá: không chứa chữ cái nên mọi bước chỉ đọc chữ đều bỏ qua. */
const PLACEHOLDER_OPEN = '\u27e6'
const PLACEHOLDER_CLOSE = '\u27e7'
const PLACEHOLDER_PATTERN = /\u27e6(\d+)\u27e7/gu

/** Cụm gồm nhiều chữ. */
type Phrase = readonly string[]

/** "bất thiện" đứng giữa câu thì viết thường ("tâm bất thiện"). Chữ "thiện" đứng riêng được giữ nguyên, vì nó thường thuộc tên tâm. */
const GOOD_EVIL: Phrase[] = [['bất', 'thiện']]

/**
 * Tên tâm sở nhiều chữ (và vài thuật ngữ): đứng giữa câu thì viết thường, khi mở đầu câu hoặc làm nhãn thì viết hoa chữ đầu.
 */

const LOWER_TERMS: Phrase[] = [
  ['vô', 'lượng', 'phần'], ['sắc', 'giới'], ['vô', 'sắc', 'giới'], ['chánh', 'nghiệp'], ['chánh', 'mạng'], ['chánh', 'ngữ'],
  ['vô', 'tàm'], ['vô', 'quý'], ['tà', 'kiến'], ['ngã', 'mạn'], ['hôn', 'trầm'], ['thụy', 'miên'], ['thắng', 'giải'], ['hoài', 'nghi'],
  ['phóng', 'dật'], ['hành', 'xả'], ['vô', 'tham'], ['vô', 'sân'], ['khinh', 'thân'], ['khinh', 'tâm'], ['tịnh', 'thân'], ['tịnh', 'tâm'],
  ['tịnh', 'hảo'], ['siêu', 'thế'], ['vô', 'nhân'], ['ngũ', 'song', 'thức'], ['khán', 'môn'], ['tiếp', 'thâu'], ['quan', 'sát'],
]

/** Tên nhóm tâm sở ("Si phần", "Giới phần", "Biến hành", "Biệt cảnh"): viết hoa chữ đầu, ở mọi vị trí. */
const GROUP_TERMS: Phrase[] = [
  ['vô', 'lượng', 'phần'], ['giới', 'phần'], ['si', 'phần'], ['tham', 'căn'], ['biến', 'hành'], ['biệt', 'cảnh'],
]

const VEDANA = 'thọ'

/** Tên thọ (cảm thọ): "Thọ Hỷ", "Thọ Xả", "Thọ Ưu". Luôn viết hoa cả hai chữ, ở mọi vị trí. */
const VEDANA_NAMES: Phrase[] = ['hỷ', 'xả', 'ưu'].map((kind) => ['thọ', kind])

/** Tên nhóm tâm sở có thể đứng trong tên tâm ("Tâm Si Hoài Nghi"): "Tâm Si phần" là tên nhóm, "Tâm Si hoài nghi" là tên tâm. */
const GROUP_IN_NAMES: Phrase[] = [['si', 'phần'], ['tham', 'căn'], ['vô', 'lượng', 'phần'], ['giới', 'phần']]

/**
 * Tâm sở một chữ ("Hỷ", "Dục", "Cần"…). "định" không có trong danh sách: "bất định" là một thuật ngữ khác. "cần" là tên tâm sở khi đứng
 * trong phép cộng có số đếm ("10 tợ tha + Cần") hay trong danh sách tâm sở ("Hỷ, Dục, Cần"), còn "không cần sự thúc đẩy" là động từ nên viết
 * thường — xem `isNeedVerb`.
 */
const SINGLE_TERMS = ['hỷ', 'dục', 'cần', 'xả', 'tật', 'lận', 'hối', 'bi']

/** Khớp cụm dài nhất trong `list` bắt đầu ở vị trí `at` (chỉ số chẵn) của danh sách từ. */
function matchLongest(tokens: string[], at: number, list: readonly Phrase[]): Phrase | undefined {
  let best: Phrase | undefined
  for (const phrase of list) if ((!best || phrase.length > best.length) && phraseAt(tokens, at, phrase)) best = phrase
  return best
}

const NOTE_FIXES: ReadonlyArray<readonly [string, string]> = [
  ['TợTha', 'tợ tha'],
  ['hoanhỷ', 'hoan hỷ'],
  ['DG', 'Dục giới'],
  ['BT', 'bất thiện'],
]

/** Chuỗi tách thành các từ và các khoảng trắng xen giữa (phần tử chỉ số chẵn là từ). */
const tokensOf = (text: string): string[] => text.split(/(\s+)/)

/** Số đếm viết bằng chữ đứng trước một tên nhóm tâm sở ("bốn Si phần", "mười ba Tợ tha"). */
const COUNT_WORDS = new Set(['hai', 'ba', 'bốn', 'năm', 'sáu', 'bảy', 'tám', 'chín', 'mười'])

/** Từ có thể là một số đếm đứng trước tên nhóm: "4 Si phần", "19 Tịnh hảo biến hành", "bốn Si phần". */
const isCount = (word: string): boolean => /^\d+$/.test(word) || COUNT_WORDS.has(keyOf(word))

/** Tách một từ thành dấu đứng trước, phần chữ và dấu đứng sau: "(Nghi.," → ["(", "Nghi", ".,"]. */
function splitPunctuation(word: string): [string, string, string] {
  const rest = word.replace(/^[^\p{L}]+/u, '')
  const letters = (rest.match(/^[\p{L}-]+/u)?.[0] ?? '').replace(/-+$/, '')
  return [word.slice(0, word.length - rest.length), letters, rest.slice(letters.length)]
}

const isLetters = (token: string): boolean => /\p{L}/u.test(token)

/** Khoá so khớp của một từ: viết thường, bỏ dấu câu dính ở hai đầu ("Nghi." → "nghi"). */
const keyOf = (word: string): string => splitPunctuation(word)[1].toLowerCase()

/**
 * Câu mới bắt đầu nếu phần văn bản đứng trước (bỏ dấu mở ngoặc ở cuối) là chuỗi rỗng hoặc kết thúc bằng dấu kết câu và khoảng trắng.
 * Dấu hai chấm cũng được tính: sau nó là một câu trọn ý ("Hoài nghi: không chắc chắn, do dự.").
 */
const startsSentenceAt = (before: string): boolean => /(^|[.!?:]\s+)$/.test(before.replace(/[("“]\s*$/, ''))

/** Chữ "và": từ nối trong một phần liệt kê ("Si, vô tàm, vô quý, phóng dật và hoài nghi"). */
const AND = 'và'

/**
 * Tên tâm sở và thuật ngữ nhiều chữ đã được viết hoa đúng cách trong dữ liệu thì giữ nguyên ("đối lập với Thắng Giải", "tương ưng với
 * Tà kiến"): dữ liệu gốc dùng cả cách viết này lẫn cách viết thường ("không có thắng giải"), nên không ép về một kiểu. "ngũ song thức",
 * "bát chánh đạo" thì luôn viết thường.
 */
const WRITTEN_AS_GIVEN: readonly Phrase[] = [
  ['thắng', 'giải'],
  ['tà', 'kiến'],
]

/** Viết hoa chữ đầu của một từ đã viết thường ("thắng" → "Thắng"). */
const capWord = (lower: string): string => lower.charAt(0).toLocaleUpperCase('vi') + lower.slice(1)

/** Cụm có đúng các chữ này ở vị trí `at` hay không (các từ cách nhau đúng một khoảng trắng). */
function phraseAt(tokens: string[], at: number, words: Phrase): boolean {
  if (at < 0 || at + words.length * 2 - 1 > tokens.length) return false
  return words.every((w, n) => keyOf(tokens[at + n * 2]) === w && (n === 0 || tokens[at + n * 2 - 1] === ' '))
}

/** Viết lại cụm gồm `count` chữ bắt đầu ở `at`; `upper(n)` cho biết chữ thứ `n` có viết hoa chữ đầu hay không. */
function writePhrase(tokens: string[], at: number, count: number, upper: (n: number) => boolean): string[] {
  const out: string[] = []
  for (let n = 0; n < count; n++) {
    if (n > 0) out.push(' ')
    const [pre, letters, suf] = splitPunctuation(tokens[at + n * 2])
    const lower = letters.toLocaleLowerCase('vi')
    out.push(pre + (upper(n) ? capWord(lower) : lower) + suf)
  }
  return out
}

/** Sửa lỗi gõ quen thuộc; "DG", "BT" chỉ thay khi đứng riêng thành một từ. */
function fixTypos(text: string): string {
  let s = text.replace(/sometimes - tùy duyên xuất hiện/gi, 'Sanh tuỳ duyên, có thể có hoặc không')
  for (const [wrong, right] of NOTE_FIXES) {
    if (wrong === 'DG' || wrong === 'BT') {
      s = tokensOf(s)
        .map((t, i) => (i % 2 === 0 ? t.replace(new RegExp('(^|[^\\p{L}])' + wrong + '(?=$|[^\\p{L}])', 'gu'), (_m, lead: string) => lead + right) : t))
        .join('')
    } else {
      s = s.split(wrong).join(right)
    }
  }
  return s
}

/**
 * Đưa chữ thường các cụm trong `list` khi đứng giữa câu ("không có Thắng Giải", "vì Hoài Nghi đối lập với Thắng Giải"); viết hoa chữ đầu cụm
 * khi nó mở đầu câu hoặc làm nhãn đứng trước dấu hai chấm ("Thắng Giải (Adhimokkha): quyết định chắc chắn."). Riêng tên đã viết hoa chữ đầu
 * trong dữ liệu (`WRITTEN_AS_GIVEN`) và không đứng đầu câu, không làm nhãn thì được giữ nguyên ("đối lập với Thắng Giải"); nhưng ngay sau chữ
 * "và" thì một cụm chữ hoa vẫn được xem là đứng giữa câu ("(Si, Vô Tàm, Vô Quý, Phóng Dật) và Hoài Nghi" → "… và hoài nghi").
 * `afterParen`: chữ đứng sau dấu mở ngoặc ("(Si, Vô Tàm, Vô Quý, Phóng Dật)") cũng được xem là mở đầu.
 */
function lowerPhrases(text: string, list: readonly Phrase[], afterParen = false): string {
  const tokens = tokensOf(text)
  const out: string[] = []
  let i = 0
  while (i < tokens.length) {
    if (i % 2 === 1) {
      out.push(tokens[i])
      i += 1
      continue
    }
    const token = tokens[i] ?? ''
    const hit = matchLongest(tokens, i, list)
    if (!hit) {
      out.push(token)
      i += 1
      continue
    }
    // "Thọ trung tính": "trung tính" không phải là tên tâm sở.
    if (list === LOWER_TERMS && (inVedanaName(tokens, i) || (isTitleWord(token) && matchLongest(tokens, i, WRITTEN_AS_GIVEN)))) {
      out.push(...tokens.slice(i, i + hit.length * 2 - 1))
      i += hit.length * 2 - 1
      continue
    }
    const [pre] = splitPunctuation(token)
    // Chữ mở đầu cụm đứng sau dấu câu dính ở cuối chữ trước nó ("có (Si, Vô Tàm": ngay sau dấu phẩy, không phải sau dấu ngoặc).
    const before = out.join('') + pre
    const paren = afterParen && /\(\s*$/.test(before)
    const sentenceStart = startsSentenceAt(before) || paren
    let k = i + hit.length * 2 - 1
    if (tokens[k] === ' ' && isLetters(tokens[k + 1] ?? '')) k += 2 // "Thọ Ưu (domanassa): …"
    const label = /^\s*:/.test(tokens[k] ?? '')
    // Chữ "và" đứng ngay trước một cụm chữ hoa ("(Si, Vô Tàm, Vô Quý, Phóng Dật) và Hoài Nghi"): cụm kết thúc phần liệt kê của cùng câu,
    // nên được xem là đứng giữa câu chứ không mở đầu câu mới.
    const endsList = keyOf(tokens[i - 2] ?? '') === AND && isTitleWord(token) && !label
    out.push(...writePhrase(tokens, i, hit.length, (n) => n === 0 && (label || (sentenceStart && !endsList))))
    i += hit.length * 2 - 1
  }
  return out.join('')
}

/** Viết hoa chữ đầu của các tên nhóm tâm sở trong `list`: "4 si phần" → "4 Si phần", "3 giới phần" → "3 Giới phần". */

/**
 * Viết hoa chữ đầu của các cụm trong `list`: "4 si phần" → "4 Si phần", "3 giới phần" → "3 Giới phần".
 * Cụm bắt đầu bằng chữ "thọ" ("thọ hỷ") cũng viết hoa chữ cuối: "Thọ Hỷ", "Thọ Xả", "Thọ Ưu".
 */
function capitalizeGroups(text: string, list: readonly Phrase[]): string {
  const tokens = tokensOf(text)
  const out: string[] = []
  let i = 0
  while (i < tokens.length) {
    if (i % 2 === 1) {
      out.push(tokens[i])
      i += 1
      continue
    }
    const hit = matchLongest(tokens, i, list)
    if (!hit) {
      out.push(tokens[i])
      i += 1
      continue
    }
    const isVedana = hit[0] === VEDANA && hit.length === 2
    out.push(...writePhrase(tokens, i, hit.length, (n) => n === 0 || isVedana))
    i += hit.length * 2 - 1
  }
  return out.join('')
}

const SINGLE_DISPLAY = new Map<string, string>(SINGLE_TERMS.map((t): [string, string] => [t, capWord(t)]))
const isSingleTerm = (key: string): boolean => SINGLE_TERMS.includes(key)

/** Một từ (chỉ số chẵn) có nằm trong một tên thọ hay không: chữ "thọ" ("Không có Thọ ưu.") hoặc chữ đứng ngay sau nó ("Thọ ưu đem lại khổ."). */
function inVedanaName(tokens: string[], i: number): boolean {
  if (keyOf(tokens[i] ?? '') === VEDANA) return VEDANA_NAMES.some((name) => keyOf(tokens[i + 2] ?? '') === name[1])
  return keyOf(tokens[i - 2] ?? '') === VEDANA && VEDANA_NAMES.some((name) => name[1] === keyOf(tokens[i] ?? ''))
}

/**
 * "cần" đứng một mình là động từ ("không cần sự thúc đẩy") chứ không phải tên tâm sở "Cần", trừ khi đứng trong phép cộng có số đếm
 * ("10 tợ tha + Cần + Thắng giải") hay trong danh sách tâm sở đã viết hoa từng tên ("Hỷ, Dục, Cần", "Cần, Hỷ, Dục").
 */
function isNeedVerb(tokens: string[], i: number): boolean {
  if (keyOf(tokens[i] ?? '') !== 'cần') return false
  const before = tokens[i - 1] ?? ''
  const next = tokens[i + 1] ?? ''
  const nextKey = keyOf(tokens[i + 2] ?? '')
  const prevTerm = /^,\s*$/.test(before) && isSingleTerm(keyOf(tokens[i - 2] ?? '')) && isTitleWord(tokens[i - 2] ?? '')
  const nextTerm = /^,\s*$/.test(next) && isSingleTerm(nextKey) && isTitleWord(tokens[i + 2] ?? '')
  const inSum = /\+\s*$/.test(tokens.slice(0, i).join('')) && isCount(tokens[i - 4] ?? '') && !/^\s*\+/.test(next)
  return !inSum && !prevTerm && !nextTerm
}


/**
 * "không có Hỷ", "có Cần", "Tật, Lận, Hối", "+ Bi + Tùy Hỷ": tên tâm sở một chữ viết hoa chữ đầu, như tên các nhóm tâm sở
 * ("4 Si phần"), để cả danh sách tâm sở được viết thống nhất. "hỷ" trong "Thọ Hỷ", "xả" trong "Thọ Xả", "ưu" trong "Thọ Ưu" cũng là tên
 * các tâm sở này nên cũng viết hoa cả tên thọ. Trong danh sách ngăn bằng dấu phẩy ("Tật, Lận, Hối") mỗi tên đều viết hoa chữ đầu, cả
 * danh sách đã viết hoa từng tên ("Hỷ, Dục, Cần") được giữ; riêng "cần" đứng một mình là động từ ("không cần sự thúc đẩy") — xem `isNeedVerb`.
 */
function capitalizeSingleTerms(text: string): string {
  const tokens = tokensOf(text)
  const out: string[] = []
  let i = 0
  while (i < tokens.length) {
    const token = tokens[i] ?? ''
    if (i % 2 === 1) {
      out.push(token)
      i += 1
      continue
    }
    // Tên thọ đủ hai chữ ("Thọ Hỷ", "Thọ xả", "Thọ ưu"): cả hai chữ đều viết hoa chữ đầu. Riêng khi đi liền sau chữ "tâm" thì
    // tên thọ là một phần của tên tâm và viết thường, giống tên tâm đang hiển thị ("Tâm Tham thọ hỷ hợp tà vô trợ").
    const vedana = keyOf(tokens[i - 2] ?? '') === 'tâm' ? undefined : matchLongest(tokens, i, VEDANA_NAMES)
    if (vedana) {
      out.push(...writePhrase(tokens, i, vedana.length, () => true))
      i += vedana.length * 2 - 1
      continue
    }
    const key = keyOf(token)
    // "tâm thọ hỷ hợp tà": "thọ hỷ" là tên thọ nằm trong tên tâm nên cả hai chữ đều viết thường.
    const afterTamTho = keyOf(tokens[i - 2] ?? '') === 'thọ' && keyOf(tokens[i - 4] ?? '') === 'tâm'
    if (!isSingleTerm(key) || afterTamTho || keyOf(tokens[i - 2] ?? '') === 'hoan' || isNeedVerb(tokens, i)) {
      // "hoan hỷ" là một tính từ, "không cần" là động từ
      out.push(token)
      i += 1
      continue
    }
    const [pre, , suf] = splitPunctuation(token)
    // "Tật, Lận, Hối": tâm sở một chữ đứng trong danh sách ngăn bằng dấu phẩy, sau một tâm sở một chữ khác.
    // "Cần, Hỷ, Dục": cả danh sách đã viết hoa từng tên trong dữ liệu thì giữ nguyên.
    const afterTerm = /^,\s*$/.test(tokens[i - 1] ?? '') && isSingleTerm(keyOf(tokens[i - 2] ?? ''))
    out.push(pre + (SINGLE_DISPLAY.get(key) ?? capWord(key)) + suf)
    if (afterTerm) {
      // Danh sách như "Tật, Lận, Hối, Hỷ" dừng ở tên tâm sở một chữ đã viết hoa ("Hỷ"): giữ nguyên phần còn lại của danh sách.
      let j = i
      for (;;) {
        const isComma = /^,\s*$/.test(tokens[j + 1] ?? '')
        if (!isComma && !(tokens[j + 1] === ' ' && keyOf(tokens[j + 2] ?? '') === AND)) break
        if (!isSingleTerm(keyOf(tokens[j + 4] ?? ''))) break
        if (isComma && isTitleWord(tokens[j + 4] ?? '')) {
          // "Tật, Lận, Hối, Hỷ": gặp tên đã viết hoa thì bỏ qua nó và giữ nguyên phần còn lại của danh sách.
          j += 4
          while (j < tokens.length && /^,\s*$/.test(tokens[j + 1] ?? '') && isTitleWord(tokens[j + 2] ?? '')) j += 2
          break
        }
        j += 4
      }
      if (j > i) {
        i = j
        continue
      }
    }
    i += 1
  }
  return out.join('')
}

/**
 * "13-Thắng Giải-Hỷ-Dục" → "13-thắng giải-Hỷ-Dục": cụm nối bằng dấu gạch ngang, mở đầu bằng chữ số thì viết thường
 * từng chữ; chữ đã viết hoa đúng cách trong dữ liệu ("Hỷ", "Dục") được giữ, như nhãn "Thọ Xả:".
 */
function lowerChains(text: string): string {
  return text.replace(/[0-9]\p{L}*(?:-\p{L}+)+/gu, (chain) =>
    chain
      .split('-')
      .map((part, n) => (n > 0 && isTitleWord(part) ? part : part.toLocaleLowerCase('vi')))
      .join('-'),
  )
}

/** Chữ viết hoa đầu nhưng không hoa toàn bộ ("Hỷ", "Dục", "Thắng"): một phần của tên được viết đúng cách. */
const isTitleWord = (word: string): boolean => /^\p{Lu}/u.test(word) && word !== word.toLocaleUpperCase('vi') && word !== word.toLocaleLowerCase('vi')

/**
 * "Tật, Lận, Hối", "Vô Tàm, Vô Quý": danh sách từ viết hoa, ngăn bằng dấu phẩy, đứng sau dấu phẩy hay dấu hai chấm thì viết thường
 * từng từ ("vô tàm, vô quý"). Danh sách toàn tên tâm sở một chữ ("Tật, Lận, Hối", "Hỷ, Dục") thì giữ chữ hoa. Các danh sách khác
 * ("(Si, Vô Tàm, Vô Quý, Phóng Dật)") cũng viết thường ở đây; bước `capitalizeSingleTerms` viết hoa lại tên tâm sở một chữ, nên chỉ
 * còn "Si, vô tàm, vô quý, phóng dật".
 */
function lowerLists(text: string): string {
  return text.replace(/([,:] )((?:\p{Lu}[\p{L}-]*)(, \p{Lu}[\p{L}-]*)+)(?![\p{L}-])/gu, (_m, lead: string, list: string) =>
    list.split(', ').every((word) => isSingleTerm(keyOf(word))) ? lead + list : lead + list.replace(/\p{Lu}[\p{L}-]*/gu, (word) => word.toLocaleLowerCase('vi')),
  )
}

/** Cách viết một chữ (dạng chữ thường) trong tên tâm: loại tâm ("Tham", "Sân", "Si", "Đại") viết hoa, còn lại viết thường. */
const cittaWordCase = (word: string, first: boolean): string => {
  const bare = word.toLocaleLowerCase('vi') // giữ nguyên dấu gạch ngang: "a-la-hán"
  return first || PROPER.has(capWord(bare)) ? capWord(bare) : bare
}

/**
 * Viết lại các chữ `words` của một tên tâm đứng sau chữ "Tâm": "Tham", "Sân", "Si", "Đại Duy Tác" giữ chữ hoa, các chữ khác của tên
 * viết thường ("Đại Thiện Thọ Hỷ Hợp Trí Vô Trợ" → "Đại thiện thọ hỷ hợp trí vô trợ").
 *
 * Dữ liệu viết hoa từng chữ theo nhiều kiểu khác nhau ("Tâm Đại Thiện Thọ Hỷ Hợp Trí Vô Trợ", "Tâm Quả siêu Thế Nhập Lưu Quả Sơ Thiền",
 * "Tâm Đại Duy Tác Dục giới tịnh hảo") nhưng cách viết đúng chỉ có một — giống `cittaName` — nên tên tâm được viết lại từ dạng
 * chữ thường của từng chữ. Riêng "Nhập Lưu", "Nhứt Lai", "Bất Lai" viết hoa chữ đầu, trừ trong "nhập lưu đạo sơ thiền".
 */
export function writeCittaWords(words: readonly string[]): string {
  const keys = words.map((w) => keyOf(w))
  const written = keys.map((key, n) => {
    const [prefix, , suffix] = splitPunctuation(words[n]!)
    return prefix + cittaWordCase(key, n === 0) + suffix
  })
  // "Tâm Nhập Lưu Đạo Sơ Thiền" → "Tâm nhập lưu đạo sơ thiền"; "Quả Siêu Thế Nhập Lưu Quả Sơ Thiền" → "Tâm quả siêu thế Nhập Lưu quả sơ thiền".
  keys.forEach((key, n) => {
    const next = keys[n + 1]
    if (!((key === 'nhập' && next === 'lưu') || (key === 'nhứt' && next === 'lai') || (key === 'bất' && next === 'lai'))) return
    if (keys[n + 2] === 'đạo') return // "nhập lưu đạo" viết thường
    written[n] = written[n]!.replace(/^([^\p{L}]*)\p{L}+/u, (_m, pre: string) => pre + capWord(key))
    written[n + 1] = written[n + 1]!.replace(/^([^\p{L}]*)\p{L}+/u, (_m, pre: string) => pre + capWord(next!))
  })
  return written.join(' ')
}


/**
 * Các dạng viết của tên một tâm: dạng dữ liệu gốc ("Tâm Quả Siêu Thế Nhập Lưu Quả Sơ Thiền"), dạng đang hiển thị trên giao diện
 * ("Tâm nhập lưu quả sơ thiền") và dạng chuẩn trong ghi chú ("Tâm quả siêu thế Nhập Lưu quả sơ thiền"). Mọi dạng đều được đưa về
 * dạng chuẩn; dạng chuẩn khớp với chính nó, nên áp dụng lần thứ hai không đổi gì.
 */
let cittaNameFormList: ReadonlyArray<readonly [string, string]> | undefined

function cittaNameForms(): ReadonlyArray<readonly [string, string]> {
  if (cittaNameFormList) return cittaNameFormList
  const forms = new Map<string, string>()
  const add = (form: string): void => {
    const key = form.trim()
    if (key) forms.set(key, writeCittaWords(key.split(/\s+/)))
  }
  for (const citta of CITTAS) {
    const vi = citta.vi.trim()
    if (!vi) continue
    add(vi)
    add(cittaName(vi))
    // Có tên trong dữ liệu không mở đầu bằng chữ "Tâm" ("Ưng Cúng Vi Tiếu Thọ Hỷ…", "Nhãn Thức Thọ Xả…"), nhưng trong ghi chú
    // thường đi sau chữ "Tâm": phải tính cả dạng đủ chữ "Tâm" thì chữ đầu của tên mới được viết thường ("Tâm ưng cúng vi tiếu…").
    if (!/^tâm\s/i.test(vi)) {
      add(`Tâm ${vi}`)
      add(cittaName(`Tâm ${vi}`))
    }
  }
  cittaNameFormList = [...forms].sort((a, b) => b[0].length - a[0].length) // cụm dài khớp trước
  return cittaNameFormList
}

/**
 * Mọi chữ có thể nằm trong một tên tâm, để nhận ra tên tâm khi nó đã được viết thường ("Tâm thiện dục giới tịnh hảo").
 * Lấy từ chính tên các tâm trong dữ liệu, thêm vài chữ chỉ xuất hiện trong ghi chú: "dục", "tịnh", "hảo" ("dục giới tịnh hảo"),
 * "siêu", "thế" ("siêu thế").
 */
let cittaNameWordSet: ReadonlySet<string> | undefined

function cittaNameWords(): ReadonlySet<string> {
  if (cittaNameWordSet) return cittaNameWordSet
  const words = new Set<string>(['dục', 'tịnh', 'hảo', 'siêu', 'thế'])
  for (const citta of CITTAS) for (const word of citta.vi.split(/\s+/)) words.add(keyOf(word))
  cittaNameWordSet = words
  return words
}

/** Thay mọi lần xuất hiện của `from` bằng `to`, chỉ khi `from` đứng riêng trọn vẹn (không dính vào chữ khác). */
function replaceWhole(text: string, from: string, to: string): string {
  let out = ''
  let i = 0
  for (;;) {
    const at = text.indexOf(from, i)
    if (at < 0) return out + text.slice(i)
    const before = text[at - 1] ?? ''
    const after = text[at + from.length] ?? ''
    if (/[\p{L}-]/u.test(before) || /[\p{L}-]/u.test(after)) {
      out += text.slice(i, at + from.length)
      i = at + from.length
      continue
    }
    out += text.slice(i, at) + to
    i = at + from.length
  }
}

/**
 * Trong ghi chú, tên tâm mà dữ liệu viết hoa từng chữ ("Tâm Thiện Sắc Giới Sơ Thiền.", "Tâm Quả Siêu Thế Nhập Lưu Quả Sơ Thiền.")
 * được viết theo lối văn xuôi, giống hệt tên đang hiển thị trên giao diện ("Tâm thiện sắc giới sơ thiền."). Chỉ đổi chữ hoa của
 * đúng các chữ trong tên tâm; mọi chữ khác và mọi dấu câu giữ nguyên. Không đụng tới "tâm sở" và chữ "tâm" là danh từ chung.
 */
export function proseCittaNames(text: string): string {
  return hideCittaNames(text).restore()
}

/**
 * Tìm các tên tâm trong một đoạn văn bản, viết chúng theo lối văn xuôi rồi thay bằng chỗ giữ "⟦0⟧", "⟦1⟧"… để các bước
 * chuẩn hoá khác không đụng tới (nhờ vậy tên tâm trong ghi chú luôn hiển thị giống hệt tên trên giao diện). Chỗ giữ không chứa
 * chữ cái nào nên mọi bước chỉ đọc chữ đều bỏ qua. `restore` trả lại tên tâm đã viết; nó cũng nhận văn bản đã qua các bước khác.
 */
export function hideCittaNames(text: string): { text: string; restore: (s?: string) => string } {
  const hidden: string[] = []
  // Bước 1: khớp đúng những tên tâm có trong dữ liệu, ở cả ba dạng viết.
  let rest = text
  for (const [form, standard] of cittaNameForms()) {
    if (!rest.includes(form)) continue
    if (form === standard) {
      if (!rest.includes(standard)) continue
      rest = replaceWhole(rest, standard, PLACEHOLDER_OPEN + String(hidden.length) + PLACEHOLDER_CLOSE)
      hidden.push(standard)
      continue
    }
    rest = replaceWhole(rest, form, PLACEHOLDER_OPEN + String(hidden.length) + PLACEHOLDER_CLOSE)
    hidden.push(standard)
  }
  // Bước 2: những cụm tên tâm không trùng khít tên nào trong dữ liệu ("Tâm Đạo Siêu Thế Nhập Lưu Đạo Sơ Thiền"): gom chữ viết hoa
  // đi liền sau chữ "tâm".
  const tokens = tokensOf(rest)
  for (let at = 0; at < tokens.length; at += 2) {
    if (keyOf(tokens[at] ?? '') !== 'tâm') continue
    const prevKey = keyOf(tokens[at - 2] ?? '')
    if (prevKey === 'sở' || prevKey === 'tâm') continue

    const before = tokens.slice(0, at).join('')
    const sentenceStart = startsSentenceAt(before)
    // Tên tâm gồm chữ "tâm" và các từ viết hoa đi liền sau nó; có thể nằm trong ngoặc: "Tâm (Tiếp Thâu Thọ Xả)".
    const parts: Array<{ at: number; prefix: string; letters: string; suffix: string }> = []
    const [tp, tl, ts] = splitPunctuation(tokens[at] ?? '')
    if (!tl) continue
    parts.push({ at, prefix: tp, letters: tl, suffix: ts })
    let inParens = false
    let j = at + 2
    const vocabulary = cittaNameWords()
    while (j < tokens.length) {
      const [prefix, letters, suffix] = splitPunctuation(tokens[j] ?? '')
      if (!letters) break
      const isAbbreviation = letters === letters.toLocaleUpperCase('vi') && letters.length > 1 // "DG", "BT": chữ viết tắt
      // Chữ của tên tâm: đang viết hoa từng chữ ("Tâm Thiện Sắc Giới"), hoặc đã ở dạng văn xuôi ("Tâm thiện sắc giới").
      const isNameWord = !isAbbreviation && (/^\p{Lu}/u.test(letters) || vocabulary.has(keyOf(letters)))
      if (!isNameWord) break
      if (keyOf(letters) === 'tâm') break // chữ "tâm" thứ hai mở đầu một cụm mới: "(tâm bất thiện thứ 12)" không thuộc tên tâm đứng trước
      if (!inParens && prefix && prefix !== '(') break
      if (!inParens && suffix && !/^[,.;:!?)\]]*$/u.test(suffix)) break
      inParens = inParens || prefix === '('
      parts.push({ at: j, prefix, letters, suffix })
      j += 2
      if (suffix) break // dấu câu khép lại tên tâm
    }
    if (parts.length < 2) continue // "tâm sở", chữ "tâm" đứng riêng: không phải tên tâm
    const firstWord = keyOf(parts[1]!.letters)
    if (firstWord === 'sở' || firstWord === 'thọ') continue // "tâm sở Si phần", "tâm Thọ Xả": "tâm" là danh từ chung
    const words = writeCittaWords(parts.map((p) => p.letters)).split(' ')
    if (words.length !== parts.length) continue

    // Dựng lại tên tâm, giữ nguyên mọi dấu câu của nó; riêng dấu kết câu ở cuối ("Tâm Sân.") để ngoài chỗ giữ, nếu không chữ
    // mở đầu câu đứng sau nó sẽ không được viết hoa.
    const closesParen = inParens && (parts[parts.length - 1]!.suffix ?? '').includes(')')
    const opensParen = parts[1]!.prefix === '(' // "Tâm (Tiếp Thâu Thọ Xả)": tên nằm ngay sau dấu ngoặc
    const name = parts
      .map((p, n) => {
        // Bản thân chữ "tâm": viết hoa khi mở đầu câu, và chữ đầu của tên nằm trong ngoặc cũng viết hoa — "Tâm (Tiếp thâu thọ xả)".
        const letters = n === 0 ? (sentenceStart ? capWord(keyOf(p.letters)) : keyOf(p.letters)) : n === 1 && opensParen ? capWord(words[n]!) : words[n]!
        const isLast = n === parts.length - 1
        const prefix = n === 0 ? '' : p.prefix
        const suffix = isLast && !closesParen ? '' : p.suffix
        return prefix + letters + suffix
      })
      .join(' ')
    const trailing = closesParen ? '' : parts[parts.length - 1]!.suffix
    hidden.push(name)
    tokens[parts[0]!.at] = parts[0]!.prefix + PLACEHOLDER_OPEN + String(hidden.length - 1) + PLACEHOLDER_CLOSE + trailing
    for (let n = 1; n < parts.length; n += 1) {
      tokens[parts[n]!.at] = ''
      if (parts[n]!.at + 1 < tokens.length) tokens[parts[n]!.at + 1] = ''
    }
  }
  const hiddenText = tokens.join('')
  const restore = (s: string = hiddenText): string => s.replace(PLACEHOLDER_PATTERN, (m, i: string) => hidden[Number(i)] ?? m)
  return { text: hiddenText, restore }
}

/**
 * Tên nhóm tâm sở nằm trong phần liệt kê của cùng câu thì viết thường chữ đầu: "tâm sở Si phần" → "tâm sở si phần",
 * "10 tợ tha + 4 Si phần" → "10 tợ tha + 4 si phần". Có số đếm ("4 Si phần", "7 Biến hành") thì giữ nguyên chữ hoa.
 * Tên nhóm mở đầu câu ("Tâm Si phần…") giữ chữ hoa ở chữ đầu, các chữ sau viết thường. Tên nhóm đứng ngay sau chữ "và"
 * ("4 tâm sở Si phần và Hoài nghi") không phải là thành phần của một phép cộng có số đếm, nên giữ nguyên chữ hoa.
 */
function lowerGroupAfterSo(text: string): string {
  const tokens = tokensOf(text)
  const out: string[] = []
  let i = 0
  while (i < tokens.length) {
    const token = tokens[i] ?? ''
    out.push(token)
    i += 1
    if (i % 2 === 1) continue

    const prevKey = keyOf(tokens[i - 2] ?? '')
    const afterCount = i >= 4 && isCount(tokens[i - 4] ?? '')
    const afterPlus = /\+\s*$/.test(out.slice(0, -1).join(''))
    // Sau chữ "và" tên nhóm thuộc một phần liệt kê ("tâm sở Si phần và Hoài nghi"), không phải một thành phần của phép cộng.
    const named = prevKey === AND ? undefined : matchLongest(tokens, i - 1, GROUP_IN_NAMES)
    if (!named || !(afterCount || afterPlus)) continue
    const hit = startsSentenceAt(out.slice(0, -1).join('')) ? undefined : named
    if (!hit) {
      // Đầu câu ("Si phần và Hoài nghi" → "Si Phần và Hoài nghi"): chữ đầu viết hoa, còn lại viết thường.
      out.pop()
      out.push(...writePhrase(tokens, i - 1, named.length, (n) => n === 0))
      i += named.length * 2 - 2
      continue
    }
    out.pop()
    out.push(...writePhrase(tokens, i - 1, hit.length, () => false))
    i += hit.length * 2 - 2
  }
  return out.join('')
}

/**
 * Chuẩn hoá chữ hoa trong ghi chú tiếng Việt lấy từ dữ liệu gốc, ví dụ
 * "Tâm Si Hoài Nghi… Không có Thắng Giải" → "Tâm Si hoài nghi… Không có Thắng Giải".
 * Không đổi nội dung; chỉ cách trình bày. Dùng cho ghi chú của tâm và của từng tâm sở trong Bảng Nêu.
 *
 * Các bước (thứ tự quan trọng): viết tên tâm → sửa lỗi gõ → cụm nối bằng gạch ngang → danh sách ngăn bằng dấu phẩy → tên tâm sở nhiều chữ
 * và thuật ngữ → "bất thiện" → tên nhóm tâm sở → tên tâm sở một chữ và tên thọ → tên nhóm trong phần liệt kê ("tâm sở Si phần") → viết hoa
 * đầu câu → "Hoài nghi". Mỗi bước chỉ đọc chữ và dấu câu, nên áp dụng lần thứ hai lên kết quả không đổi gì nữa (có test cho mọi ghi chú).
 */
export function tidyNote(text: string): string {
  // Tên tâm trước, khi chữ hoa trong dữ liệu còn nguyên: "Tâm Thiện Sắc Giới Sơ Thiền." → "Tâm thiện sắc giới sơ thiền.". Tên tâm
  // được cất vào chỗ giữ để các bước bên dưới không đổi cách viết của nó nữa.
  const cittaNames = hideCittaNames(fixTypos(text.trim().replace(/\s+/g, ' ')))
  let s = cittaNames.text
  s = lowerChains(s)
  s = lowerLists(s)

  // Tên tâm sở nhiều chữ và thuật ngữ: giữa câu viết thường, đầu câu và nhãn viết hoa chữ đầu. Làm trước khi viết hoa tên nhóm ("Si phần"):
  // "tâm sở Hoài Nghi" → "tâm sở hoài nghi" (nếu không, "tâm sở" đứng ngay sau tên tâm sở này).
  s = lowerPhrases(s, LOWER_TERMS, true)
  // "bất thiện" đứng giữa câu ("tâm Bất Thiện") viết thường; chữ "thiện" đứng riêng được giữ nguyên, vì nó thường thuộc tên tâm
  // ("Tâm Đại thiện", "Tâm Quả Thiện Vô Nhân").
  s = lowerPhrases(s, GOOD_EVIL, true)
  // Tên nhóm tâm sở ("4 Si phần", "7 Biến hành") viết hoa chữ đầu, ở mọi vị trí.
  s = capitalizeGroups(lowerPhrases(s, GROUP_TERMS, true), GROUP_TERMS)
  // Tên tâm sở một chữ ("không có Hỷ", "Tật, Lận, Hối") viết hoa chữ đầu, trừ "không cần sự thúc đẩy"; tên thọ ("vì Thọ Xả",
  // "Thọ Ưu là cảm giác khó chịu.") viết hoa cả hai chữ, trừ khi nằm trong tên tâm ("Tâm Tham thọ hỷ").
  s = capitalizeSingleTerms(s)
  // Viết hoa tên nhóm tâm sở ("tâm sở si phần" → "tâm sở Si phần"); làm sau `capitalizeSingleTerms` để "sở si" còn ở dạng chữ thường
  // khi nhận ra tên nhóm.
  s = lowerGroupAfterSo(s)
  // Tên tâm sở nhiều chữ và thuật ngữ: viết thường ở giữa câu, kể cả ngay sau một tên nhóm ("tâm sở Si phần và Hoài nghi").
  // Làm lại sau cùng, vì việc viết hoa tên nhóm có thể đổi chữ đứng trước chúng ("tâm sở Hoài nghi" → "tâm sở Hoài nghi").
  s = lowerPhrases(s, LOWER_TERMS, true)
  // Trả tên tâm đã viết theo lối văn xuôi vào chỗ cũ.
  s = cittaNames.restore(s)

  // Viết hoa chữ đầu câu và chữ đứng sau dấu kết câu.
  s = s.replace(/([.!?]\s+)([a-zà-ỹđ])/g, (_m, lead: string, c: string) => lead + c.toUpperCase())
  return capitalize(s.trim())
}
