// Kiểm chứng dữ liệu + động cơ giáo lý bằng `npm test` (node --test qua tsx).
//
// Các con số kỳ vọng lấy từ bảng tổng kết "CÓ / KHÔNG CÓ" trong
// reference/VDP-TamSoPhoiHop.pdf (trang 156–159) và được ghi lại ở đây để nếu dữ
// liệu gốc thay đổi thì test báo ngay.

import { test } from 'node:test'
import assert from 'node:assert/strict'

import {
  CITTAS,
  CETASIKAS,
  actualFactorCount,
  cittaFactors,
  cittaFormula,
  cittasWith,
  getCitta,
  getCetasika,
  sometimesRule,
} from './doctrine'
import { VITHIS_RAW } from './vithis.generated'

const count = (pred: (c: (typeof CITTAS)[number]) => boolean): number => CITTAS.filter(pred).length

test('đủ 52 tâm sở, 121 tâm, đúng số theo nhóm', () => {
  assert.equal(CETASIKAS.length, 52)
  assert.equal(CITTAS.length, 121)
  assert.equal(CETASIKAS.filter((c) => c.group === 'sabbacittasadharana').length, 7)
  assert.equal(CETASIKAS.filter((c) => c.group === 'pakinnaka').length, 6)
  assert.equal(CETASIKAS.filter((c) => c.group === 'akusala').length, 14)
  assert.equal(CETASIKAS.filter((c) => c.group === 'sobhana').length, 25)
  assert.equal(count((c) => c.bhumi === 'akusala'), 12)
  assert.equal(count((c) => c.bhumi === 'ahetuka'), 18)
  assert.equal(count((c) => c.bhumi === 'sobhana_kamavacara'), 24)
  assert.equal(count((c) => c.bhumi === 'rupavacara'), 15)
  assert.equal(count((c) => c.bhumi === 'arupavacara'), 12)
  assert.equal(count((c) => c.bhumi === 'lokuttara'), 40)
})

test('mỗi tâm có đủ 52 tâm sở hoặc cố định, hoặc bất định, hoặc vắng — không trùng', () => {
  const ids = new Set(CETASIKAS.map((c) => c.id))
  for (const citta of CITTAS) {
    assert.equal(new Set(citta.always).size, citta.always.length, `${citta.id} trùng tâm sở cố định`)
    assert.equal(new Set(citta.sometimes).size, citta.sometimes.length, `${citta.id} trùng tâm sở bất định`)
    for (const id of [...citta.always, ...citta.sometimes]) assert.ok(ids.has(id), `${citta.id} → ${id}`)
    for (const id of citta.always) assert.ok(!citta.sometimes.includes(id), `${citta.id}: ${id} vừa cố định vừa bất định`)
    assert.ok(citta.always.length >= 7, `${citta.id} phải có ít nhất 7 Biến hành`)
  }
})

test('7 Biến hành có mặt trong cả 121 tâm', () => {
  for (const c of CETASIKAS.filter((x) => x.group === 'sabbacittasadharana')) {
    assert.equal(cittasWith(c.id).length, 121, c.id)
  }
})

test('6 Biệt cảnh: số tâm chứa từng tâm sở khớp bảng tổng kết của giáo trình', () => {
  // VDP-TamSoPhoiHop.pdf tr.4 ("TỔNG KẾT: Có và Không có TÂM SỞ BIỆT CẢNH"):
  // "♣ TẦM: có 55 không có 66 · TỨ: có 66 không có 55 · THẮNG GIẢI: có 110 hoặc 78
  // không có 11 · CẦN: có 105 hoặc 73 không có 16 · HỶ: có 51 không có 70 · DỤC: có 69
  // không có 20". Con số thứ hai là cách đếm theo 89 tâm (8 tâm Siêu thế tính là 8
  // thay vì 40). Trước đây dữ liệu ghi Cần 106 vì Khán ngũ môn bị gán nhầm là có Cần;
  // đã sửa trong đợt rà soát — xem docs/DATA_AUDIT.md. Cột thứ hai dưới đây là số tâm
  // không tính 40 tâm siêu thế; vì vậy Thắng giải 70, Tầm 47, Tứ 50, Hỷ 27, Cần 65, Dục 61.
  const expected: Record<string, [number, number]> = {
    VITAKKA: [55, 47],
    VICARA: [66, 50],
    ADHIMOKKHA: [110, 70],
    VIRIYA: [105, 65], // khớp giáo trình: 121 − 16 tâm không có Cần
    PITI: [51, 27],
    CHANDA: [101, 61],
  }
  for (const [id, [n121, n89]] of Object.entries(expected)) {
    assert.equal(cittasWith(id).length, n121, `${id} trên 121 tâm`)
    assert.equal(cittasWith(id).filter((x) => x.citta.bhumi !== 'lokuttara').length, n89, `${id} trên 89 tâm`)
  }
})

test('14 Bất thiện chỉ có trong 12 tâm bất thiện, chia đúng 5 nhóm', () => {
  const expected: Record<string, number> = {
    MOHA: 12, AHIRIKA: 12, ANOTTAPPA: 12, UDDHACCA: 12,
    LOBHA: 8, DITTHI: 4, MANA: 4,
    DOSA: 2, ISSA: 2, MACCHARIYA: 2, KUKKUCCA: 2,
    THINA: 5, MIDDHA: 5,
    VICIKICCHA: 1,
  }
  for (const [id, n] of Object.entries(expected)) {
    const list = cittasWith(id)
    assert.equal(list.length, n, id)
    assert.ok(list.every((x) => x.citta.bhumi === 'akusala'), `${id} chỉ ở tâm bất thiện`)
  }
  // Tà kiến ở 4 Tham hợp tà, Ngã mạn ở 4 Tham ly tà; không đồng sanh.
  for (const c of CITTAS.filter((x) => x.bhumi === 'akusala')) {
    const f = [...c.always, ...c.sometimes]
    assert.equal(f.includes('DITTHI'), c.id === '001' || c.id === '002' || c.id === '005' || c.id === '006', c.id)
    assert.equal(f.includes('MANA'), !f.includes('DITTHI') && f.includes('LOBHA'), c.id)
  }
})

test('25 Tịnh hảo: 19 biến hành có trong 91 tâm (59 tịnh hảo + 32 siêu thế), chia đúng 4 nhóm', () => {
  const sobhana = (id: string) => cittasWith(id)
  for (const c of CETASIKAS.filter((x) => x.sub === 'sobhana_sadharana')) {
    assert.equal(sobhana(c.id).length, 91, c.id) // 59 tâm tịnh hảo + 32 tâm siêu thế
    assert.ok(sobhana(c.id).every((x) => x.state === 'always'), `${c.id} cố định trong mọi tâm tịnh hảo`)
  }
  // Giới phần: 8 Đại thiện + 40 tâm siêu thế (Đạo và Quả, đủ năm chi thiền).
  for (const id of ['SAMMAVACA', 'SAMMAKAMMANTA', 'SAMMAAJIVA']) assert.equal(sobhana(id).length, 48, id)
  // Vô lượng phần: 8 Đại thiện + 8 Đại duy tác + 8 tâm thiền sắc giới (Sơ–Tứ thiền, thiện và duy tác).
  for (const id of ['KARUNA', 'MUDITA']) assert.equal(sobhana(id).length, 24, id)
  // Tuệ quyền: 12 tâm Dục giới tịnh hảo hợp trí + 27 Đáo đại + 40 Siêu thế.
  assert.equal(sobhana('PANNA').length, 79)
  assert.ok(sobhana('PANNA').every((x) => x.state === 'always'))
  assert.ok(CITTAS.every((c) => c.bhumi === 'akusala' || !c.always.some((id) => getCetasika(id).group === 'akusala')))
  assert.ok(CITTAS.every((c) => c.bhumi === 'akusala' || !c.sometimes.some((id) => getCetasika(id).group === 'akusala')))
  assert.ok(CITTAS.every((c) => c.bhumi === 'akusala' || !c.always.some((id) => getCetasika(id).group === 'sobhana') || c.always.includes('SADDHA')))
})

test('số tâm sở của từng nhóm tâm khớp giáo trình (21 bảng phối hợp)', () => {
  const n = (id: string) => cittaFactors(id)
  // Bất thiện: Tham 19/21/18/20 · Sân 17+1 / 19+1 · Si 15/15
  assert.deepEqual(['001', '002', '003', '004', '005', '006', '007', '008'].map((i) => n(i).fixed), [19, 21, 19, 21, 18, 20, 18, 20])
  assert.deepEqual(['009', '010'].map((i) => [n(i).fixed, n(i).max]), [[17, 20], [19, 22]])
  assert.deepEqual(['011', '012'].map((i) => n(i).fixed), [15, 15])
  // Vô nhân — "Mười hai, Mười một, Mười, Bảy": vi tiếu 12; khán ý môn và quan sát
  // thọ hỷ 11; ba Ý giới (khán ngũ môn + 2 tiếp thâu) và 2 quan sát thọ xả 10; ngũ song thức 7.
  assert.deepEqual(['013', '017', '018', '026', '027', '028', '029', '030'].map((i) => n(i).fixed), [7, 7, 10, 10, 11, 10, 11, 12])
  // Dục giới tịnh hảo
  assert.deepEqual(['055', '056', '057', '061', '063', '065', '069', '071', '078'].map((i) => [n(i).fixed, n(i).max]),
    [[33, 38], [33, 38], [32, 37], [31, 36], [33, 33], [32, 32], [31, 31], [33, 35], [31, 33]])
  // Sắc giới: Sơ thiền 33 (+Bi/Tuỳ hỷ ở thiện và duy tác), Nhị 32, Tam 31, Tứ/Ngũ 30
  assert.deepEqual(['079', '080', '081', '082', '083'].map((i) => n(i).fixed), [33, 32, 31, 30, 30])
  assert.deepEqual(['084', '088', '089', '092', '093'].map((i) => [n(i).fixed, n(i).max]), [[33, 33], [30, 30], [33, 35], [30, 32], [30, 30]])
  // Vô sắc: 30 tâm sở (không có Tầm, Tứ, Hỷ)
  for (const c of CITTAS.filter((x) => x.bhumi === 'arupavacara')) assert.deepEqual([cittaFactors(c).fixed, cittaFactors(c).max], [30, 30], c.id)
  // Siêu thế: Sơ thiền 36, Nhị 35, Tam 34, Tứ/Ngũ 33 — cố định, không Vô lượng phần
  assert.deepEqual(['106', '107', '108', '109', '110', '126', '145'].map((i) => [n(i).fixed, n(i).max]), [[36, 36], [35, 35], [34, 34], [33, 33], [33, 33], [36, 36], [33, 33]])
})

test('luật tâm sở bất định', () => {
  // Tật, Lận, Hối: đúng một trong mỗi tâm Sân
  const rule = sometimesRule(getCitta('009'))
  assert.ok(rule?.exactlyOne)
  assert.equal(actualFactorCount(getCitta('009')), 18)
  assert.equal(actualFactorCount(getCitta('010')), 20)
  assert.equal(actualFactorCount(getCitta('001')), 19)
  // Mọi tâm có tâm sở bất định đều có luật đã biết
  for (const c of CITTAS.filter((x) => x.sometimes.length > 0)) assert.ok(sometimesRule(c), c.id)
  // 78 ô bất định, như dữ liệu gốc VDP
  assert.equal(CITTAS.reduce((s, c) => s + c.sometimes.length, 0), 78)
})

test('công thức cộng dồn khớp số tâm sở của tâm', () => {
  for (const c of CITTAS) {
    const f = cittaFormula(c)
    assert.equal(f.terms.reduce((s, t) => s + t.ids.length, 0), f.fixedTotal, c.id)
    assert.equal(f.fixedTotal, c.always.length, c.id)
    assert.equal(f.terms.reduce((s, t) => s + t.ids.length, 0), c.always.length, `${c.id}: cộng dồn phải khớp`)
    const all = f.terms.flatMap((t) => t.ids)
    assert.equal(new Set(all).size, all.length, `${c.id}: một tâm sở nằm ở hai lớp`)
  }
  const tham = cittaFormula('001')
  assert.deepEqual(tham.terms.map((t) => t.label), ['7 Biến hành', '6 Biệt cảnh', '4 Si phần', '2 Tham phần'])
  assert.equal(tham.fixedTotal, 19)
  assert.equal(tham.optional.length, 0)
  const san = cittaFormula('009')
  assert.deepEqual(san.terms.map((t) => t.label), ['7 Biến hành', '5 Biệt cảnh', '4 Si phần', '1 Sân phần'])
  assert.equal(san.fixedTotal, 17)
  assert.deepEqual(san.optional.map((c) => c.id), ['ISSA', 'MACCHARIYA', 'KUKKUCCA'])
  const thien = cittaFormula('055')
  assert.deepEqual(thien.terms.map((t) => t.label), ['7 Biến hành', '6 Biệt cảnh', '19 tịnh hảo biến hành', '1 Tuệ quyền'])
  assert.deepEqual(thien.optional.map((c) => c.id), ['SAMMAVACA', 'SAMMAKAMMANTA', 'SAMMAAJIVA', 'KARUNA', 'MUDITA'])
  // Khán ngũ môn: 7 Biến hành + Tầm, Tứ, Thắng giải (KHÔNG có Cần, Hỷ, Dục) = 10.
  assert.deepEqual(cittaFormula('028').terms.map((t) => t.label), ['7 Biến hành', '3 Biệt cảnh'])
  assert.equal(cittaFormula('028').fixedTotal, 10)
})

test('lộ trình tâm: mọi tâm được phép đều tồn tại', () => {
  assert.equal(VITHIS_RAW.length, 4)
  for (const v of VITHIS_RAW) {
    for (const s of v.steps) for (const id of s.allowed) assert.ok(CITTAS.some((c) => c.id === id), `${v.id}/${s.role} → ${id}`)
  }
})

test('số tâm chứa từng tâm sở (tương ưng pháp) khớp giáo trình', () => {
  // VDP-TamSoPhoiHop.pdf: 7 Biến hành = 121; Biệt cảnh 55/66/110/105/51/101;
  // Bất thiện: Si phần 12, Tham 8, Tà kiến 4, Ngã mạn 4, Sân phần 2, Hôn phần 5, Hoài nghi 1;
  // Tịnh hảo: 19 biến hành = 91, Giới phần 48, Vô lượng phần 24, Tuệ quyền 79.
  const expected: Record<string, number> = {
    PHASSA: 121, VITAKKA: 55, VICARA: 66, ADHIMOKKHA: 110, VIRIYA: 105, PITI: 51, CHANDA: 101,
    MOHA: 12, LOBHA: 8, DITTHI: 4, MANA: 4, DOSA: 2, ISSA: 2, MACCHARIYA: 2, KUKKUCCA: 2, THINA: 5, MIDDHA: 5, VICIKICCHA: 1,
    SADDHA: 91, SAMMAVACA: 48, SAMMAKAMMANTA: 48, SAMMAAJIVA: 48, KARUNA: 24, MUDITA: 24, PANNA: 79,
  }
  for (const [id, n] of Object.entries(expected)) assert.equal(cittasWith(id).length, n, id)
  for (const c of CETASIKAS.filter((x) => x.sub === 'sobhana_sadharana')) assert.equal(cittasWith(c.id).length, 91, c.id)
})
