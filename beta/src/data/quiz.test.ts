import { test } from 'node:test'
import assert from 'node:assert/strict'

import { ALL_TOPICS, buildQuiz, quizPoolSize } from './quiz'
import { CETASIKAS, getCitta } from './doctrine'
import { diffMoments, manoScenario } from './vithi'

test('mọi chủ đề sinh được câu hỏi', () => {
  for (const t of ALL_TOPICS) assert.ok(quizPoolSize(t) >= 8, `${t}: ${quizPoolSize(t)}`)
})

test('đề 10 câu: đủ số, không trùng, đáp án nằm trong các phương án', () => {
  for (let seed = 1; seed <= 200; seed++) {
    const quiz = buildQuiz({ seed, count: 10 })
    assert.equal(quiz.length, 10, `seed ${seed}`)
    assert.equal(new Set(quiz.map((q) => q.id)).size, 10, `seed ${seed} trùng id`)
    for (const q of quiz) {
      assert.ok(q.options.length >= 3, q.id)
      assert.ok(q.options.some((o) => o.id === q.correctId), `${q.id} thiếu đáp án đúng`)
      assert.equal(new Set(q.options.map((o) => o.id)).size, q.options.length, `${q.id} trùng phương án`)
      assert.ok(q.explanation.length > 20, q.id)
      assert.ok(q.options.every((o) => o.label.trim().length > 0), q.id)
    }
  }
})

test('cùng hạt giống cho cùng một đề', () => {
  assert.deepEqual(buildQuiz({ seed: 42 }).map((q) => q.id), buildQuiz({ seed: 42 }).map((q) => q.id))
  assert.notDeepEqual(buildQuiz({ seed: 42 }).map((q) => q.id), buildQuiz({ seed: 43 }).map((q) => q.id))
})

test('lọc theo chủ đề', () => {
  const quiz = buildQuiz({ seed: 7, count: 6, topics: ['count'] })
  assert.equal(quiz.length, 6)
  assert.ok(quiz.every((q) => q.topic === 'count'))
})

test('câu "mới sanh" chỉ nhận tâm sở thật sự mới sanh ở Đổng lực #1', () => {
  for (let seed = 1; seed <= 50; seed++) {
    for (const q of buildQuiz({ seed, count: 12, topics: ['transition'] })) {
      const javanaId = q.id.split('-')[1]
      const s = manoScenario(javanaId as Parameters<typeof manoScenario>[0], { tada: false })
      const d = diffMoments(s.moments.find((m) => m.role === 'manoAvajjana'), s.moments.find((m) => m.role === 'javana')!)
      if (q.id.startsWith('transition-')) {
        assert.ok(d.added.includes(q.correctId), `${q.id}: ${q.correctId} phải nằm trong nhóm mới sanh`)
        for (const o of q.options.filter((x) => x.id !== q.correctId)) assert.ok(!d.added.includes(o.id), `${q.id}: nhiễu ${o.id}`)
      } else {
        assert.ok(d.kept.includes(q.correctId), `${q.id}: ${q.correctId} phải giữ nguyên`)
        for (const o of q.options.filter((x) => x.id !== q.correctId)) assert.ok(!d.kept.includes(o.id), `${q.id}: nhiễu ${o.id}`)
      }
    }
  }
})

test('câu đếm tâm sở ra đúng số cố định của tâm', () => {
  for (let seed = 1; seed <= 60; seed++) {
    for (const q of buildQuiz({ seed, count: 10, topics: ['count'] })) {
      const cittaId = q.id.split('-')[1]
      assert.equal(Number(q.correctId), getCitta(cittaId).always.length, q.id)
    }
  }
})

test('câu tương ưng: phương án nhiễu thật sự không có tâm sở đó', () => {
  for (let seed = 1; seed <= 60; seed++) {
    for (const q of buildQuiz({ seed, count: 12, topics: ['sampayoga'] })) {
      if (!q.id.startsWith('without-')) continue
      const cetasikaId = q.id.split('-')[1]
      const has = (cittaId: string) => [...getCitta(cittaId).always, ...getCitta(cittaId).sometimes].includes(cetasikaId)
      assert.equal(has(q.correctId), false, q.id)
      for (const o of q.options.filter((x) => x.id !== q.correctId)) assert.equal(has(o.id), true, `${q.id}: ${o.id}`)
      assert.ok(CETASIKAS.some((c) => c.id === cetasikaId))
    }
  }
})

test('mọi câu hỏi có ít nhất 3 phương án, kể cả chủ đề Nhiếp pháp', () => {
  for (let seed = 1; seed <= 80; seed++) {
    for (const q of buildQuiz({ seed, count: 12, topics: ['sampayutta'] })) {
      assert.ok(q.options.length >= 3, `${q.id}: ${q.options.length} phương án`)
      const cittaId = q.id.split('-')[2]
      if (q.id.startsWith('absent-group-')) {
        // đáp án là nhóm thật sự vắng, nhiễu là các nhóm thật sự có mặt
        const citta = getCitta(cittaId)
        const present = new Set([...citta.always, ...citta.sometimes])
        const has = (g: string) => CETASIKAS.some((c) => c.group === g && present.has(c.id))
        assert.equal(has(q.correctId), false, q.id)
        for (const o of q.options.filter((x) => x.id !== q.correctId)) assert.equal(has(o.id), true, `${q.id}: ${o.id}`)
      } else {
        // tâm sở bất thiện KHÔNG có trong tâm này; nhiễu là các tâm sở CÓ
        const cetasikaId = q.id.split('-')[3]
        const citta = getCitta(q.id.split('-')[2])
        const present = new Set([...citta.always, ...citta.sometimes])
        assert.equal(present.has(q.correctId), false, q.id)
        assert.equal(present.has(cetasikaId), false, q.id)
        for (const o of q.options.filter((x) => x.id !== q.correctId)) assert.equal(present.has(o.id), true, `${q.id}: ${o.id}`)
      }
    }
  }
})
