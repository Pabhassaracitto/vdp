import assert from 'node:assert/strict'
import { test } from 'node:test'

import { createDom } from '../test/dom'
import { cittasWith } from '../data/doctrine'

test('prototype tương ưng pháp mở được cả hai chiều bằng dữ liệu thật', async () => {
  const h = await createDom({ hash: '#/lab/tuong-ung?cetasika=SAMMAVACA' })
  await h.mount()
  try {
    assert.match(h.text(), /UX LAB/)
    assert.match(h.text(), /Chánh ngữ/)
    assert.match(h.text(), /Cố định/)
    assert.match(h.text(), /Bất định/)
    const expectedCount = cittasWith('SAMMAVACA').length
    const countText = h.document.querySelector('[data-testid="lab-result-count"]')?.textContent ?? ''
    assert.ok(countText.includes(`${expectedCount} / ${expectedCount} Tâm`), countText)

    // Tâm sở → Tâm: chọn một kết quả để mở chiều ngược lại.
    assert.equal(await h.click(/Mở chiều Tâm → Tâm sở/), true)
    assert.match(h.text(), /52 Tâm sở của Tâm này/)
    assert.match(h.text(), /Tâm sở cố định/)

    // Tâm → Tâm sở: chọn một ô để quay lại danh sách Tâm tương ứng.
    assert.equal(await h.click(/Mở chiều Tâm sở → Tâm/), true)
    assert.match(h.text(), /Các Tâm tương ứng/)
    assert.match(h.text(), /UX LAB/)
  } finally {
    h.unmount()
  }
})
