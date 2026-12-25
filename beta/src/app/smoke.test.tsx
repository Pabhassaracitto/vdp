import { test } from 'node:test'

import { createDom } from '../test/dom'

test('gắn ứng dụng trong jsdom', async () => {
  const h = await createDom({ hash: '#/board?citta=009' })
  await h.mount()
  console.log('LEN', h.text().length)
  console.log('TEXT', h.text().slice(0, 3500))
  console.log('BTNS', h.buttons().map((b) => (b.textContent ?? '').trim().slice(0, 60) + '|' + (b.getAttribute('aria-label') ?? '')).join(' § '))
  h.unmount()
})
