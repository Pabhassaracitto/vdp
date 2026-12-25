import { test } from 'node:test'
import assert from 'node:assert/strict'

import { diffMoments, manoScenario, pancaScenario, vithiFormula } from './vithi'
import { cittaFactors } from './doctrine'
import { VITHIS_RAW } from './vithis.generated'

test('lộ ngũ môn cảnh rất lớn có đúng 17 sát-na theo giáo trình', () => {
  const s = pancaScenario('mat', '055')
  assert.equal(s.moments.length, 19) // 1 hộ kiếp trước + 17 sát-na + 1 hộ kiếp sau
  assert.equal(s.atitaCount, 1)
  assert.equal(s.guestCount, 14)
  assert.deepEqual(
    s.moments.slice(1, 18).map((m) => m.label.split(' #')[0]),
    ['Hộ kiếp vừa qua 1', 'Hộ kiếp rúng động', 'Hộ kiếp dứt dòng', 'Khán ngũ môn', 'Nhãn thức', 'Tiếp thâu', 'Quan sát', 'Xác định', 'Đổng lực', 'Đổng lực', 'Đổng lực', 'Đổng lực', 'Đổng lực', 'Đổng lực', 'Đổng lực', 'Na cảnh', 'Na cảnh'],
  )
  assert.equal(vithiFormula(s), 'H – V – R – D – K – N – T – Q – X – J×7 – Na×2 – H')
  assert.equal(s.moments.filter((m) => m.inLifespan).length, 17)
})

test('số tâm sở từng chặng của lộ ngũ môn khớp giáo trình', () => {
  const s = pancaScenario('mat', '055')
  const at = (role: string) => s.moments.find((m) => m.role === role)!
  assert.equal(cittaFactors(at('vinnana').citta).fixed, 7) // Ngũ song thức: 7 Biến hành
  assert.equal(cittaFactors(at('sampaticchana').citta).fixed, 10)
  assert.equal(cittaFactors(at('santirana').citta).fixed, 11) // Quan sát thọ hỷ
  assert.equal(cittaFactors(at('votthapana').citta).fixed, 11)
  assert.equal(cittaFactors(at('javana').citta).fixed, 33)
  assert.equal(cittaFactors(at('tada').citta).fixed, 32)
})

test('lộ ý môn: Khán ý môn → Đổng lực #1 thêm/bớt đúng tâm sở', () => {
  // Khán ý môn có 11 tâm sở: 7 Biến hành + Tầm, Tứ, Thắng giải, Cần.
  const MOHA4 = ['MOHA', 'AHIRIKA', 'ANOTTAPPA', 'UDDHACCA'] // Si, Vô tàm, Vô quý, Phóng dật
  const SOBHANA19 = [
    'SADDHA', 'SATI', 'HIRI', 'OTTAPPA', 'ALOBHA', 'ADOSA', 'TATRAMAJJHATTATA', 'KAYAPASSADDHI', 'CITTAPASSADDHI',
    'KAYALAHUTA', 'CITTALAHUTA', 'KAYAMUDUTA', 'CITTAMUDUTA', 'KAYAKAMMANNATA', 'CITTAKAMMANNATA', 'KAYAPAGUNNATA',
    'CITTAPAGUNNATA', 'KAYUJUKATA', 'CITTUJUKATA',
  ]
  for (const [javanaId, expectAdded, expectRemoved] of [
    // Sân căn: giữ 4 Biệt cảnh của Khán ý môn, thêm Dục + 4 Si phần + Sân
    ['009', ['CHANDA', ...MOHA4, 'DOSA'], []],
    // Đại thiện hợp trí thọ hỷ: thêm Dục, Hỷ + 19 Tịnh hảo biến hành + Tuệ quyền.
    // Không có gì "tắt đi": Khán ý môn (tâm vô nhân) vốn không có tâm sở bất thiện nào.
    ['055', ['CHANDA', 'PITI', ...SOBHANA19, 'PANNA'], []],
    // Si căn hợp hoài nghi: Tầm, Tứ, Cần vẫn giữ; có 4 Si phần và Hoài nghi, tắt Thắng giải
    ['011', [...MOHA4, 'VICIKICCHA'], ['ADHIMOKKHA']],
  ] as [Parameters<typeof manoScenario>[0], string[], string[]][]) {
    const s = manoScenario(javanaId, { tada: false })
    const kym = s.moments.find((m) => m.role === 'manoAvajjana')!
    const j1 = s.moments.find((m) => m.role === 'javana')!
    const d = diffMoments(kym, j1)
    assert.deepEqual([...d.added].sort(), [...expectAdded].sort(), javanaId)
    assert.deepEqual([...d.removed].sort(), [...expectRemoved].sort(), javanaId)
    assert.equal(cittaFactors(kym.citta).fixed, 11)
  }
})

test('lộ ý môn có/không Na cảnh', () => {
  const withTada = manoScenario('009', { tada: true })
  const noTada = manoScenario('009', { tada: false })
  assert.equal(withTada.moments.filter((m) => m.role === 'tada').length, 2)
  assert.equal(noTada.moments.filter((m) => m.role === 'tada').length, 0)
  assert.equal(vithiFormula(withTada), 'H – V – R – D – KYM – J×7 – Na×2 – H')
  assert.equal(vithiFormula(noTada), 'H – V – R – D – KYM – J×7 – H')
  assert.equal(withTada.guestCount, 10)
})

test('năm căn môn: mỗi môn có thức riêng và tên Pāli riêng', () => {
  const expected: Array<[Parameters<typeof pancaScenario>[0], string, string]> = [
    ['mat', '020', 'Cakkhudvāra-vīthi'],
    ['tai', '021', 'Sotadvāra-vīthi'],
    ['mui', '022', 'Ghānadvāra-vīthi'],
    ['luoi', '023', 'Jivhādvāra-vīthi'],
    ['than', '024', 'Kāyadvāra-vīthi'],
  ]
  for (const [door, vinnanaId, paliEnd] of expected) {
    const s = pancaScenario(door, '055')
    const at = (role: string) => s.moments.find((m) => m.role === role)!
    assert.equal(at('vinnana').citta.id, vinnanaId)
    assert.ok(s.pali.endsWith(paliEnd), s.pali)
    assert.match(s.title, /^Lộ (nhãn|nhĩ|tỷ|thiệt|thân) môn cảnh rất lớn/)
    // Phần còn lại của lộ giống nhau: cùng khuôn 19 sát-na và cùng thứ tự chặng.
    assert.equal(s.moments.length, 19)
    assert.equal(at('pancaAvajjana').citta.id, '028')
    assert.equal(at('sampaticchana').citta.id, '025')
    assert.equal(at('santirana').citta.id, '027')
    assert.equal(at('votthapana').citta.id, '029')
    assert.equal(at('javana').citta.id, '055')
    assert.equal(at('tada').citta.id, '065')
  }
})

test('bảy Đổng lực trong cùng một lộ là cùng một thứ tâm', () => {
  const cittas = new Set(pancaScenario('tai', '009').moments.filter((m) => m.role === 'javana').map((m) => m.citta.id))
  assert.deepEqual([...cittas], ['009'])
})

test('thuật ngữ nghiệp theo thời gian thống nhất Hiện – Sanh – Hậu', () => {
  const javana = VITHIS_RAW.flatMap((vithi) => vithi.steps).find((step) => step.role === 'javana')!
  assert.ok(javana.desc.includes('Sát-na 1 cho quả trong chính kiếp này (Hiện Báo)'))
  assert.ok(javana.desc.includes('sát-na 7 cho quả trong kiếp kế (Sanh Báo)'))
  assert.ok(javana.desc.includes('sát-na 2–6 cho quả từ kiếp thứ hai trở đi (Hậu Báo)'))
  assert.ok(!javana.desc.includes('Hậu Hậu Báo'))
})
