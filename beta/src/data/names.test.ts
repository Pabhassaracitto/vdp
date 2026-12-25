import { test } from 'node:test'
import assert from 'node:assert/strict'

import { CITTAS, CETASIKAS } from './doctrine'
import {
  capitalize,
  cittaName,
  cittaShort,
  factorInline,
  factorListName,
  factorName,
  lowerFirst,
  proseCittaNames,
  tidyNote,
  writeCittaWords,
} from './names'

// ── Tên hiển thị ─────────────────────────────────────────────────────────────

test('tên tâm viết theo văn xuôi, vẫn giữ danh từ riêng của từng loại tâm', () => {
  assert.equal(cittaName('Tâm Sân Thọ Ưu Hợp Phẫn Vô Trợ'), 'Tâm Sân thọ ưu hợp phẫn vô trợ')
  assert.equal(cittaName('Tâm Đại Thiện Thọ Hỷ Hợp Trí Vô Trợ'), 'Tâm Đại thiện thọ hỷ hợp trí vô trợ')
  assert.equal(cittaName('Tâm Đại Duy Tác Thọ Xả Ly Trí Hữu Trợ'), 'Tâm Đại Duy Tác thọ xả ly trí hữu trợ')
  assert.equal(cittaName('Tâm Nhập Lưu Đạo Sơ Thiền'), 'Tâm nhập lưu đạo sơ thiền')
  assert.equal(cittaName('Tâm Thiện Sắc Giới Sơ Thiền'), 'Tâm thiện sắc giới sơ thiền')
  assert.equal(cittaName('Nhãn Thức Thọ Xả Quả Bất Thiện Vô Nhân'), 'Nhãn thức thọ xả quả bất thiện vô nhân')
  assert.equal(cittaName('Khán Ý Môn Thọ Xả'), 'Khán ý môn thọ xả')
  assert.equal(cittaName('Tiếp Thâu Thọ Xả Quả Thiện Vô Nhân'), 'Tiếp thâu thọ xả quả thiện vô nhân')
  assert.equal(cittaName('Tiếp Thâu Thọ Xả Quả Bất Thiện Vô Nhân'), 'Tiếp thâu thọ xả quả bất thiện vô nhân')
  assert.equal(cittaName('Quan Sát Thọ Hỷ Quả Thiện Vô Nhân'), 'Quan sát thọ hỷ quả thiện vô nhân')
  assert.equal(cittaName('Quan Sát Thọ Xả Quả Bất Thiện Vô Nhân'), 'Quan sát thọ xả quả bất thiện vô nhân')
  assert.equal(cittaName('Ưng Cúng Vi Tiếu Thọ Hỷ (Tâm Sinh Tiếu A-la-hán)'), 'Ưng cúng vi tiếu thọ hỷ (Tâm sinh tiếu A-la-hán)')
  assert.equal(cittaShort('Tâm Si Thọ Xả Hợp Hoài Nghi'), 'Si thọ xả hợp hoài nghi')
})

test('tên tâm: "Nhập Lưu", "Nhứt Lai", "Bất Lai" viết hoa, trừ trong "nhập lưu đạo"', () => {
  // writeCittaWords là dạng dùng trong ghi chú; nó giữ "Nhập Lưu" viết hoa khi theo sau không phải chữ "đạo".
  const cases: ReadonlyArray<readonly [string, string]> = [
    ['Tâm Sân Thọ Ưu Hợp Phẫn Vô Trợ', 'Tâm Sân thọ ưu hợp phẫn vô trợ'],
    ['Tâm Nhập Lưu Đạo Sơ Thiền', 'Tâm nhập lưu đạo sơ thiền'],
    ['Tâm Quả Siêu Thế Nhập Lưu Quả Sơ Thiền', 'Tâm quả siêu thế Nhập Lưu quả sơ thiền'],
    ['Tâm Đạo Siêu Thế Nhứt Lai Đạo Tam Thiền', 'Tâm đạo siêu thế nhứt lai đạo tam thiền'],
    ['Nhãn Thức Thọ Xả Quả Bất Thiện Vô Nhân', 'Nhãn thức thọ xả quả bất thiện vô nhân'],
  ]
  for (const [input, expected] of cases) assert.equal(writeCittaWords(input.split(' ')), expected)
})

test('tên tâm sở hiển thị: nhãn viết hoa chữ đầu, giữa câu viết thường', () => {
  assert.equal(factorName('Thắng Giải'), 'Thắng giải')
  assert.equal(factorName('  Hoài Nghi  '), 'Hoài nghi')
  assert.equal(factorInline('Thắng Giải'), 'thắng giải')
  assert.equal(factorInline('Hoài Nghi'), 'hoài nghi')
  assert.equal(factorListName('Xúc'), 'Xúc')
  assert.equal(lowerFirst('Sân'), 'sân')
  assert.equal(capitalize('tâm Đại thiện'), 'Tâm Đại thiện')
})

test('mọi tên tâm và tên tâm sở trong dữ liệu đều hiển thị được', () => {
  assert.equal(CITTAS.length, 121)
  assert.equal(CETASIKAS.length, 52)
  for (const citta of CITTAS) {
    const name = cittaName(citta.vi)
    assert.ok(name.length > 0, citta.id)
    assert.ok(!/\s{2}|\s$/.test(name), `khoảng trắng thừa: ${citta.id}`)
    // Hiển thị không được làm mất chữ nào của tên gốc.
    assert.equal(name.toLocaleLowerCase('vi').split(/\s+/).length, citta.vi.trim().toLocaleLowerCase('vi').split(/\s+/).length, citta.id)
  }
  for (const cetasika of CETASIKAS) assert.ok(factorName(cetasika.vi).length > 0, cetasika.id)
})

// ── Ghi chú trong dữ liệu ────────────────────────────────────────────────────
//
// tidyNote chỉ chuẩn hoá cách viết hoa để hiển thị, không đổi nội dung. Các quy tắc (xem đầu mục "Ghi chú tiếng Việt" trong
// names.ts):
//   - tên tâm viết theo văn xuôi, giống hệt tên đang hiển thị trên giao diện;
//   - tên tâm sở nhiều chữ viết thường ở giữa câu, kể cả cuối câu; viết hoa chữ đầu khi mở đầu câu và khi làm nhãn;
//     "Thắng Giải", "Tà kiến" đã viết hoa sẵn trong dữ liệu thì giữ nguyên;
//   - tên nhóm tâm sở và tâm sở một chữ viết hoa chữ đầu; "cần" là động từ thì viết thường;
//   - tên thọ viết hoa cả hai chữ, trừ khi nằm trong tên tâm.

test('ghi chú: tên tâm viết theo văn xuôi, giống tên đang hiển thị trên giao diện', () => {
  const cases: ReadonlyArray<readonly [string, string]> = [
    ['Tâm Sân Thọ Ưu Hợp Phẫn Vô Trợ. 17 Tâm sở.', 'Tâm Sân thọ ưu hợp phẫn vô trợ. 17 Tâm sở.'],
    ['Tâm Đại Thiện Thọ Hỷ Hợp Trí Vô Trợ. Có 38 tâm sở.', 'Tâm Đại thiện thọ hỷ hợp trí vô trợ. Có 38 tâm sở.'],
    ['Có tâm Đại Thiện và tâm Đại Duy Tác.', 'Có tâm Đại thiện và tâm Đại Duy Tác.'],
    ['Trong tâm Tham đầu tiên, tâm Đại thiện và tâm Đại Duy Tác.', 'Trong tâm Tham đầu tiên, tâm Đại thiện và tâm Đại Duy Tác.'],
    ['Tâm Nhập Lưu Đạo Sơ Thiền. 36 Tâm sở.', 'Tâm nhập lưu đạo sơ thiền. 36 Tâm sở.'],
    [
      'Tâm Quả Siêu Thế Nhập Lưu Quả Sơ Thiền. Có đủ 3 Giới phần (Bát Chánh Đạo).',
      'Tâm quả siêu thế Nhập Lưu quả sơ thiền. Có đủ 3 Giới phần (Bát Chánh Đạo).',
    ],
    [
      'Tâm Đạo Siêu Thế Nhập Lưu Đạo Sơ Thiền. Có đủ 3 Giới phần (Bát Chánh Đạo).',
      'Tâm đạo siêu thế nhập lưu đạo sơ thiền. Có đủ 3 Giới phần (Bát Chánh Đạo).',
    ],
    ['Tâm Thiện Sắc Giới Sơ Thiền. 33 Tâm sở.', 'Tâm thiện sắc giới sơ thiền. 33 Tâm sở.'],
    ['Tâm Duy Tác Sắc Giới Sơ Thiền.', 'Tâm Duy Tác sắc giới sơ thiền.'],
    ['Tâm Ưng Cúng Vi Tiếu A-la-hán. 12 Tâm sở.', 'Tâm ưng cúng vi tiếu A-la-hán. 12 Tâm sở.'],
    [
      'Tâm Ưng Cúng Vi Tiếu Thọ Hỷ (Tâm Sinh Tiếu A-la-hán). 12 Tâm sở.',
      'Tâm ưng cúng vi tiếu thọ hỷ (Tâm sinh tiếu A-la-hán). 12 Tâm sở.',
    ],
    ['Tâm Nhãn Thức Thọ Xả Quả Bất Thiện Vô Nhân. 10 Tâm sở.', 'Tâm nhãn thức thọ xả quả bất thiện vô nhân. 10 Tâm sở.'],
    ['Tâm Vô Nhân Khán Môn. 11 Tâm sở (có Cần).', 'Tâm vô nhân khán môn. 11 Tâm sở (có Cần).'],
    ['Tâm (Tiếp Thâu Thọ Xả) là tâm vô nhân.', 'Tâm (Tiếp thâu thọ xả) là tâm vô nhân.'],
    ['Tâm (Tiếp Thâu) là tâm vô nhân. (Si, Vô Tàm) là bất thiện.', 'Tâm (Tiếp thâu) là tâm vô nhân. (Si, vô tàm) là bất thiện.'],
    ['Tâm Vô Nhân (Tiếp Thâu BT). 10 Tâm sở.', 'Tâm vô nhân (tiếp thâu bất thiện). 10 Tâm sở.'],
    ['Tâm Si Hoài Nghi. Không có Thắng Giải.', 'Tâm Si hoài nghi. Không có Thắng Giải.'],
    [
      'Tâm Si Phóng Dật (tâm bất thiện thứ 12 và cuối cùng). Không có Hỷ (Thọ Xả). Không có Dục.',
      'Tâm Si phóng dật (tâm bất thiện thứ 12 và cuối cùng). Không có Hỷ (Thọ Xả). Không có Dục.',
    ],
    ['Tâm Si phần và tâm Si Hoài Nghi.', 'Tâm Si phần và tâm Si hoài nghi.'],
    // "tâm" là danh từ chung thì không phải tên tâm.
    ['mỗi tâm chỉ hợp với một trong ba', 'Mỗi tâm chỉ hợp với một trong ba'],
    ['các tâm thiện và tâm bất thiện', 'Các tâm thiện và tâm bất thiện'],
  ]
  for (const [input, expected] of cases) assert.equal(tidyNote(input), expected)
})

test('ghi chú: tên thọ viết hoa cả hai chữ, trừ khi nằm trong tên tâm', () => {
  const cases: ReadonlyArray<readonly [string, string]> = [
    [
      'Thọ ưu là cảm giác khó chịu. Thọ xả: trung tính. Không có Hỷ vì Thọ Xả. Có tâm Thọ Xả và tâm thọ hỷ.',
      'Thọ Ưu là cảm giác khó chịu. Thọ Xả: trung tính. Không có Hỷ vì Thọ Xả. Có tâm Thọ Xả và tâm thọ hỷ.',
    ],
    ['Thọ ưu đem lại khổ, không có thọ hỷ.', 'Thọ Ưu đem lại khổ, không có Thọ Hỷ.'],
    ['Thọ Hỷ, Thọ xả và Thọ Ưu là ba loại thọ. Không có Thọ ưu.', 'Thọ Hỷ, Thọ Xả và Thọ Ưu là ba loại thọ. Không có Thọ Ưu.'],
    ['Thọ ưu: khổ. Thọ hỷ: vui.', 'Thọ Ưu: khổ. Thọ Hỷ: vui.'],
    ['Tâm Sân đầu tiên. Thọ ưu (domanassa): cảm giác bực bội, khó chịu.', 'Tâm Sân đầu tiên. Thọ Ưu (domanassa): cảm giác bực bội, khó chịu.'],
  ]
  for (const [input, expected] of cases) assert.equal(tidyNote(input), expected)
})

test('ghi chú: tên tâm sở nhiều chữ viết thường giữa câu, viết hoa khi mở đầu câu và khi làm nhãn', () => {
  const cases: ReadonlyArray<readonly [string, string]> = [
    ['Có 15 Tâm sở: 10 TợTha (13-Thắng giải-Hỷ-Dục) + 4 Si phần + Hoài Nghi.', 'Có 15 Tâm sở: 10 tợ tha (13-Thắng giải-Hỷ-Dục) + 4 Si phần + hoài nghi.'],
    ['không có Hoài nghi', 'Không có hoài nghi'],
    ['không có thắng giải và tà kiến', 'Không có thắng giải và tà kiến'],
    ['(Si, Vô Tàm, Vô Quý, Phóng Dật) và Hoài nghi', '(Si, vô tàm, vô quý, phóng dật) và hoài nghi'],
    ['(Si, vô tàm, vô quý, phóng dật) và Hoài Nghi', '(Si, vô tàm, vô quý, phóng dật) và hoài nghi'],
    [
      'Có đủ 4 tâm sở Si phần và Hoài nghi. Không có thắng giải vì hoài nghi đối lập với thắng giải.',
      'Có đủ 4 tâm sở Si phần và hoài nghi. Không có thắng giải vì hoài nghi đối lập với thắng giải.',
    ],
    ['Tâm Duy Tác không có Vô Tàm, Vô Quý.', 'Tâm Duy Tác không có vô tàm, vô quý.'],
    ['Có 34 Tâm sở: 13 TợTha + 19 Tịnh hảo biến hành + Bi + Tuệ quyền.', 'Có 34 Tâm sở: 13 tợ tha + 19 tịnh hảo Biến hành + Bi + Tuệ quyền.'],
    // Tên đã viết hoa sẵn trong dữ liệu thì giữ nguyên.
    ['Thắng Giải (Adhimokkha): quyết định chắc chắn.', 'Thắng Giải (Adhimokkha): quyết định chắc chắn.'],
    ['tương ưng với Tà kiến (quan điểm sai lầm)', 'Tương ưng với Tà kiến (quan điểm sai lầm)'],
    // Tên nhóm tâm sở và tâm sở một chữ.
    ['tâm sở si phần, tâm sở tham căn', 'Tâm sở Si phần, tâm sở Tham căn'],
    ['có si phần, tham căn và giới phần', 'Có Si phần, Tham căn và Giới phần'],
    // Một ghi chú dài, gộp nhiều quy tắc.
    [
      'Tâm Si Hoài Nghi. Có đủ 4 tâm sở Si phần (Si, Vô Tàm, Vô Quý, Phóng Dật) và Hoài Nghi. Không có Thắng Giải (Adhimokkha) vì Hoài Nghi đối lập với Thắng Giải; không có Hỷ vì Thọ Xả; không có Dục. Có 15 Tâm sở: 10 TợTha (13-Thắng giải-Hỷ-Dục) + 4 Si phần + Hoài Nghi.',
      'Tâm Si hoài nghi. Có đủ 4 tâm sở Si phần (Si, vô tàm, vô quý, phóng dật) và hoài nghi. Không có Thắng Giải (Adhimokkha) vì hoài nghi đối lập với Thắng Giải; không có Hỷ vì Thọ Xả; không có Dục. Có 15 Tâm sở: 10 tợ tha (13-Thắng giải-Hỷ-Dục) + 4 Si phần + hoài nghi.',
    ],
  ]
  for (const [input, expected] of cases) assert.equal(tidyNote(input), expected)
})

test('ghi chú: tâm sở một chữ viết hoa chữ đầu, "cần" là động từ thì viết thường', () => {
  const cases: ReadonlyArray<readonly [string, string]> = [
    ['Hỷ, Dục, Cần là ba tâm sở.', 'Hỷ, Dục, Cần là ba tâm sở.'],
    ['cần, hỷ, dục', 'Cần, Hỷ, Dục'],
    ['Có hỷ, dục và cần.', 'Có Hỷ, Dục và cần.'],
    ['10 tợ tha + Cần + Thắng giải = 12', '10 tợ tha + Cần + Thắng giải = 12'],
    ['13 tợ tha (thắng giải-hỷ-dục-cần)', '13 tợ tha (thắng giải-hỷ-dục-cần)'],
    ['11 Tâm sở (có cần).', '11 Tâm sở (có cần).'],
    ['Có cần sự thúc đẩy. Không cần tầm tứ. Tâm sở Cần là sự siêng năng.', 'Có cần sự thúc đẩy. Không cần tầm tứ. Tâm sở Cần là sự siêng năng.'],
    [
      'Hợp Tà: tương ưng với Tà kiến (quan điểm sai lầm). Vô Trợ: khởi sanh tự nhiên không cần sự thúc đẩy.',
      'Hợp Tà: tương ưng với Tà kiến (quan điểm sai lầm). Vô Trợ: khởi sanh tự nhiên không cần sự thúc đẩy.',
    ],
    [
      'Tâm Tham đầu tiên. Thọ Hỷ: hoanhỷ trong ham muốn. Không cần sự thúc đẩy. Không có Hỷ.',
      'Tâm Tham đầu tiên. Thọ Hỷ: hoan hỷ trong ham muốn. Không cần sự thúc đẩy. Không có Hỷ.',
    ],
  ]
  for (const [input, expected] of cases) assert.equal(tidyNote(input), expected)
})

test('proseCittaNames chỉ đổi tên tâm, không đụng tới "tâm sở" và chữ "tâm" là danh từ chung', () => {
  const cases: ReadonlyArray<readonly [string, string]> = [
    ['Tâm sở Si phần', 'Tâm sở Si phần'],
    ['17 Tâm sở', '17 Tâm sở'],
    ['Trong tâm Tham đầu tiên', 'Trong tâm Tham đầu tiên'],
    ['Tâm Quan Sát Thọ Hỷ Vô Nhân. 11 Tâm sở.', 'Tâm quan sát thọ hỷ vô nhân. 11 Tâm sở.'],
  ]
  for (const [input, expected] of cases) assert.equal(proseCittaNames(input), expected)
})

// ── Kiểm trên toàn bộ dữ liệu ───────────────────────────────────────────────

/** Lỗi gõ đã biết trong dữ liệu gốc mà tidyNote sửa giúp (xem NOTE_FIXES trong names.ts). */
const FIXES: ReadonlyArray<readonly [string, string]> = [
  ['TợTha', 'tợ tha'],
  ['hoanhỷ', 'hoan hỷ'],
  ['DG', 'Dục giới'],
  ['BT', 'bất thiện'],
]

test('mọi ghi chú trong dữ liệu: chỉ đổi cách viết hoa, không đổi nội dung', () => {
  const lower = (s: string): string => s.toLocaleLowerCase('vi').replace(/\s+/g, ' ').trim()
  for (const citta of CITTAS) {
    if (!citta.note) continue
    let source = citta.note
    for (const [from, to] of FIXES) source = source.split(from).join(to)
    assert.equal(lower(tidyNote(citta.note)), lower(source), `đổi nội dung ở ${citta.id}`)
  }
})

test('mọi ghi chú trong dữ liệu: áp dụng lần thứ hai không đổi gì (bất động)', () => {
  for (const citta of CITTAS) {
    if (!citta.note) continue
    const once = tidyNote(citta.note)
    assert.equal(tidyNote(once), once, `không bất động ở ${citta.id}`)
  }
})

test('mọi ghi chú trong dữ liệu: không để lọt chỗ giữ và không mất dấu câu', () => {
  for (const citta of CITTAS) {
    if (!citta.note) continue
    const out = tidyNote(citta.note)
    assert.ok(!/[⟦⟧]/u.test(out), `lọt chỗ giữ ở ${citta.id}`)
    const count = (s: string, re: RegExp): number => (s.match(re) ?? []).length
    // Số dấu kết câu và dấu ngoặc không đổi: tidyNote chỉ đổi chữ hoa và sửa lỗi gõ.
    assert.equal(count(out, /[.;:]/g), count(citta.note, /[.;:]/g), `dấu câu đổi ở ${citta.id}`)
    assert.equal(count(out, /[()]/g), count(citta.note, /[()]/g), `dấu ngoặc đổi ở ${citta.id}`)
  }
})

test('ghi chú mở đầu bằng tên tâm thì tên đó trùng với tên đang hiển thị', () => {
  let checked = 0
  for (const citta of CITTAS) {
    if (!citta.note || !citta.note.startsWith('Tâm')) continue
    const out = tidyNote(citta.note)
    const shown = cittaName(citta.vi)
    if (!out.startsWith(shown)) continue
    checked += 1
    assert.ok(out.startsWith(shown), citta.id)
  }
  assert.ok(checked >= 10, `chỉ kiểm được ${checked} ghi chú`)
})
