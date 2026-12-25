// Tab 4 — Luyện phản xạ sát-na: trắc nghiệm ngắn sinh từ dữ liệu của app.

import { useEffect, useMemo, useRef, useState } from 'react'

import { useStore, readHashParams } from '../../app/store'
import { Button, Card, Chip, Pill, Stat, cx } from '../../components/ui'
import { ALL_TOPICS, TOPIC_LABEL, buildQuiz, quizPoolSize } from '../../data/quiz'
import type { QuizQuestion, QuizTopic } from '../../data/quiz'

type Stage = 'setup' | 'play' | 'done'

interface Answer {
  question: QuizQuestion
  chosenId: string
  correct: boolean
}

const COUNTS = [5, 10, 15] as const
const POOL = Object.fromEntries(ALL_TOPICS.map((t) => [t, quizPoolSize(t)])) as Record<QuizTopic, number>

const newSeed = (): number => 1000 + Math.floor(Math.random() * 9000)

export function QuizTab() {
  const { progress, recordAnswer, recordRun, resetProgress, goTo, reducedMotion } = useStore()
  const initialSeed = useMemo(() => {
    const s = Number(readHashParams().get('seed'))
    return Number.isFinite(s) && s > 0 ? Math.floor(s) : null
  }, [])

  const [stage, setStage] = useState<Stage>(initialSeed ? 'play' : 'setup')
  const [seed, setSeed] = useState<number>(() => initialSeed ?? newSeed())
  const [count, setCount] = useState<number>(10)
  const [topics, setTopics] = useState<QuizTopic[]>([...ALL_TOPICS])
  const [questions, setQuestions] = useState<QuizQuestion[]>(() => (initialSeed ? buildQuiz({ seed: initialSeed, count: 10 }) : []))
  const [position, setPosition] = useState(0)
  const [answers, setAnswers] = useState<Answer[]>([])
  const [locked, setLocked] = useState<string | null>(null)
  const [confirmReset, setConfirmReset] = useState(false)
  const [copied, setCopied] = useState(false)
  const head = useRef<HTMLHeadingElement>(null)
  const explain = useRef<HTMLDivElement>(null)

  useEffect(() => {
    if (reducedMotion) return
    if (stage === 'play') head.current?.focus({ preventScroll: true })
    if (locked) explain.current?.scrollIntoView({ block: 'nearest', behavior: 'smooth' })
  }, [position, stage, locked, reducedMotion])

  const start = (opts?: { seed?: number; topics?: QuizTopic[]; count?: number; onlyWrong?: QuizQuestion[] }) => {
    const s = opts?.seed ?? newSeed()
    const t = opts?.topics ?? topics
    const c = opts?.count ?? count
    setSeed(s)
    setTopics(t)
    setCount(c)
    setQuestions(opts?.onlyWrong ?? buildQuiz({ seed: s, count: c, topics: t }))
    setPosition(0)
    setAnswers([])
    setLocked(null)
    setStage('play')
    window.history.replaceState(null, '', `#/quiz?seed=${s}`)
    window.scrollTo({ top: 0, behavior: 'auto' })
  }

  const q = questions[position]

  const choose = (optionId: string) => {
    if (!q || locked) return
    const correct = optionId === q.correctId
    setLocked(optionId)
    setAnswers((a) => [...a, { question: q, chosenId: optionId, correct }])
    recordAnswer(q.id, correct)
  }

  const next = () => {
    setLocked(null)
    if (position + 1 < questions.length) {
      setPosition((p) => p + 1)
      return
    }
    setStage('done')
    window.scrollTo({ top: 0, behavior: 'auto' })
  }

  useEffect(() => {
    if (stage !== 'done' || questions.length === 0) return
    const correct = answers.filter((a) => a.correct).length
    recordRun({ total: questions.length, correct, topics })
    // Chỉ ghi một lần khi vừa sang màn kết quả.
  }, [stage]) // eslint-disable-line react-hooks/exhaustive-deps

  const score = answers.filter((a) => a.correct).length

  if (stage === 'play' && q) {
    return (
      <div className="mx-auto max-w-3xl space-y-4">
        <div className="flex flex-wrap items-center justify-between gap-2">
          <h1 className="text-xl font-semibold tracking-tight">Luyện phản xạ sát-na</h1>
          <span className="num rounded-full bg-sunken px-3 py-1 text-xs text-muted">Đề #{seed}</span>
        </div>

        <div>
          <div className="flex items-center justify-between text-sm">
            <span className="font-medium">Câu {position + 1} / {questions.length}</span>
            <span className="num text-muted">Đúng {score}</span>
          </div>
          <div className="mt-1.5 flex gap-1" role="progressbar" aria-valuemin={0} aria-valuemax={questions.length} aria-valuenow={answers.length} aria-label="Tiến độ bài luyện">
            {questions.map((item, i) => {
              const a = answers[i]
              return <span key={item.id} className={cx('h-2 flex-1 rounded-full', a ? (a.correct ? 'bg-good' : 'bg-bad') : i === position ? 'bg-teal' : 'bg-line')} />
            })}
          </div>
        </div>

        <Card className="p-4 sm:p-5">
          <div className="flex flex-wrap items-center gap-1.5">
            <Pill tone="teal">{TOPIC_LABEL[q.topic].vi}</Pill>
          </div>
          <h2 ref={head} tabIndex={-1} className="mt-2 text-lg font-semibold leading-snug outline-none sm:text-xl">{q.prompt}</h2>
          {q.context ? <p className="mt-1 text-sm text-muted">{q.context}</p> : null}

          <div role="group" aria-label="Các phương án" className="mt-4 grid gap-2">
            {q.options.map((o, i) => {
              const isCorrect = o.id === q.correctId
              const isChosen = locked === o.id
              const state = !locked ? 'idle' : isCorrect ? 'correct' : isChosen ? 'wrong' : 'dim'
              return (
                <button
                  key={o.id}
                  type="button"
                  disabled={locked !== null}
                  onClick={() => choose(o.id)}
                  className={cx(
                    'flex min-h-12 w-full items-center gap-3 rounded-xl border-2 px-3 py-2 text-left text-sm transition-colors sm:text-base',
                    state === 'idle' && 'border-line bg-surface hover:border-teal hover:bg-teal-soft',
                    state === 'correct' && 'border-good bg-good-bg text-good',
                    state === 'wrong' && 'border-bad bg-bad-bg text-bad',
                    state === 'dim' && 'border-line bg-surface text-muted opacity-80',
                  )}
                >
                  <span aria-hidden className={cx('num flex size-7 shrink-0 items-center justify-center rounded-full border text-xs font-semibold', state === 'correct' ? 'border-good bg-good text-white' : state === 'wrong' ? 'border-bad bg-bad text-white' : 'border-line-strong')}>
                    {state === 'correct' ? '✓' : state === 'wrong' ? '✕' : String.fromCharCode(65 + i)}
                  </span>
                  <span className="min-w-0 flex-1">{o.label}</span>
                  <span className="sr-only">{state === 'correct' ? '— đáp án đúng' : state === 'wrong' ? '— bạn đã chọn, chưa đúng' : ''}</span>
                </button>
              )
            })}
          </div>

          {locked ? (
            <div ref={explain} className="mt-4 rounded-2xl border border-line bg-sunken/70 p-3" role="status" aria-live="polite">
              <p className={cx('text-sm font-semibold', locked === q.correctId ? 'text-good' : 'text-bad')}>{locked === q.correctId ? 'Chính xác.' : 'Chưa đúng.'}</p>
              <p className="mt-1 text-sm leading-relaxed">{q.explanation}</p>
              <div className="mt-3 flex flex-wrap items-center justify-between gap-2">
                {q.link ? (
                  <button
                    type="button"
                    onClick={() => {
                      if (!q.link) return
                      const l = q.link
                      if (l.tab === 'board') goTo('board', l.cittaId ? `#/board?citta=${l.cittaId}` : l.cetasikaId ? `#/board?cetasika=${l.cetasikaId}` : undefined)
                      else if (l.tab === 'vithi') goTo('vithi', l.cittaId ? `#/vithi?javana=${l.cittaId}` : undefined)
                      else goTo('compare', l.cittaId ? `#/compare?a=${l.cittaId}` : undefined)
                    }}
                    className="min-h-10 text-sm font-medium text-teal hover:underline"
                  >
                    {q.link.label} →
                  </button>
                ) : (
                  <span />
                )}
                <Button variant="primary" onClick={next} autoFocus>
                  {position + 1 < questions.length ? 'Câu kế →' : 'Xem kết quả →'}
                </Button>
              </div>
            </div>
          ) : null}
        </Card>
      </div>
    )
  }

  if (stage === 'done') {
    const wrong = answers.filter((a) => !a.correct)
    const pct = questions.length ? Math.round((score / questions.length) * 100) : 0
    const verdict = pct >= 90 ? 'Phản xạ đã rất nhanh và chắc.' : pct >= 70 ? 'Khá vững — ôn lại vài chỗ hổng bên dưới.' : 'Còn vài chỗ cần luyện thêm — xem lại lời giải rồi thử đề khác.'
    return (
      <div className="mx-auto max-w-3xl space-y-4">
        <Card className="p-5">
          <p className="text-xs font-medium text-muted">Kết quả đề #{seed}</p>
          <h1 className="mt-1 text-2xl font-semibold">Đúng {score} / {questions.length} câu</h1>
          <p className="mt-1 text-muted">{verdict}</p>
          <div className="mt-4 grid grid-cols-3 gap-3">
            <Stat label="Tỉ lệ đúng" value={`${pct}%`} tone={pct >= 70 ? 'text-good' : 'text-bad'} />
            <Stat label="Câu sai" value={wrong.length} />
            <Stat label="Đã luyện tổng" value={Object.keys(progress.stats).length} sub="câu khác nhau" />
          </div>
          <div className="mt-4 flex flex-wrap gap-2">
            <Button variant="primary" onClick={() => start({ seed: newSeed() })}>Đề mới</Button>
            {wrong.length > 0 ? <Button onClick={() => start({ onlyWrong: wrong.map((a) => a.question), seed })}>Luyện lại {wrong.length} câu sai</Button> : null}
            <Button variant="ghost" onClick={() => setStage('setup')}>Đổi chủ đề</Button>
          </div>
        </Card>

        {wrong.length > 0 ? (
          <Card className="p-4">
            <h2 className="text-base font-semibold">Các câu cần xem lại</h2>
            <ol className="mt-2 space-y-3">
              {wrong.map((a) => {
                const right = a.question.options.find((o) => o.id === a.question.correctId)
                const mine = a.question.options.find((o) => o.id === a.chosenId)
                return (
                  <li key={a.question.id} className="rounded-xl border border-line p-3 text-sm">
                    <p className="font-medium">{a.question.prompt}</p>
                    <p className="mt-1 text-bad">Bạn chọn: {mine?.label}</p>
                    <p className="text-good">Đáp án: {right?.label}</p>
                    <p className="mt-1 text-muted">{a.question.explanation}</p>
                  </li>
                )
              })}
            </ol>
          </Card>
        ) : null}
      </div>
    )
  }

  // Màn thiết lập
  const totalSeen = Object.values(progress.stats).reduce((n, s) => n + s.seen, 0)
  const totalCorrect = Object.values(progress.stats).reduce((n, s) => n + s.correct, 0)
  const wrongIds = Object.entries(progress.stats).filter(([, s]) => !s.lastCorrect).length
  const lastRuns = progress.runs.slice(0, 5)
  const canStart = topics.length > 0
  const shareUrl = `${window.location.origin}${window.location.pathname}#/quiz?seed=${seed}`

  return (
    <div className="mx-auto max-w-3xl space-y-4">
      <div>
        <h1 className="text-xl font-semibold tracking-tight">Luyện phản xạ sát-na</h1>
        <p className="text-sm text-muted">Câu hỏi sinh trực tiếp từ dữ liệu 121 tâm và 52 tâm sở — mỗi lần một đề khác, đáp án luôn khớp với Bảng Nêu.</p>
      </div>

      <Card className="p-4 sm:p-5">
        <h2 className="text-sm font-semibold">Chọn chủ đề</h2>
        <div className="mt-2 grid gap-2 sm:grid-cols-2" role="group" aria-label="Chủ đề luyện tập">
          {ALL_TOPICS.map((t) => {
            const on = topics.includes(t)
            return (
              <button
                key={t}
                type="button"
                role="checkbox"
                aria-checked={on}
                onClick={() => setTopics((cur) => (cur.includes(t) ? cur.filter((x) => x !== t) : ALL_TOPICS.filter((x) => x === t || cur.includes(x))))}
                className={cx('flex min-h-14 items-start gap-2.5 rounded-xl border-2 px-3 py-2 text-left transition-colors', on ? 'border-teal bg-teal-soft' : 'border-line bg-surface hover:border-line-strong')}
              >
                <span aria-hidden className={cx('mt-0.5 flex size-5 shrink-0 items-center justify-center rounded-md border-2 text-xs font-bold', on ? 'border-teal bg-teal text-white' : 'border-line-strong')}>{on ? '✓' : ''}</span>
                <span className="min-w-0">
                  <span className="block text-sm font-semibold">{TOPIC_LABEL[t].vi}</span>
                  <span className="block text-xs text-muted">{TOPIC_LABEL[t].desc} <span className="num">· {POOL[t]} mẫu</span></span>
                </span>
              </button>
            )
          })}
        </div>

        <h2 className="mt-4 text-sm font-semibold">Số câu</h2>
        <div className="mt-2 flex flex-wrap gap-1.5" role="group" aria-label="Số câu mỗi lượt">
          {COUNTS.map((c) => (
            <Chip key={c} active={count === c} onClick={() => setCount(c)}>{c} câu</Chip>
          ))}
        </div>

        <div className="mt-4 flex flex-wrap items-center gap-2">
          <Button variant="primary" disabled={!canStart} onClick={() => start({ seed })}>
            Bắt đầu · đề #{seed}
          </Button>
          <Button onClick={() => setSeed(newSeed())} title="Đổi mã đề">Đổi mã đề</Button>
          <button
            type="button"
            className="min-h-10 text-sm font-medium text-teal hover:underline"
            onClick={() => {
              const done = () => {
                setCopied(true)
                window.setTimeout(() => setCopied(false), 1800)
              }
              if (navigator.clipboard?.writeText) navigator.clipboard.writeText(shareUrl).then(done, done)
              else done()
            }}
          >
            {copied ? 'Đã chép liên kết đề' : 'Chép liên kết đề này'}
          </button>
        </div>
        {!canStart ? <p className="mt-2 text-sm text-bad">Chọn ít nhất một chủ đề.</p> : null}
      </Card>

      <Card className="p-4 sm:p-5">
        <h2 className="text-sm font-semibold">Tiến độ của bạn</h2>
        {totalSeen === 0 ? (
          <p className="mt-1 text-sm text-muted">Chưa có lượt luyện nào. Kết quả từng câu và từng lượt được lưu ngay trên trình duyệt này.</p>
        ) : (
          <>
            <div className="mt-3 grid grid-cols-3 gap-3">
              <Stat label="Lượt đã làm" value={progress.runs.length} sub={progress.runs.length ? 'tối đa lưu 30 lượt' : undefined} />
              <Stat label="Tỉ lệ đúng" value={`${Math.round((totalCorrect / totalSeen) * 100)}%`} sub={`${totalCorrect}/${totalSeen} lần trả lời`} />
              <Stat label="Câu đang sai" value={wrongIds} sub="lần gần nhất chưa đúng" tone={wrongIds ? 'text-bad' : 'text-good'} />
            </div>
            {lastRuns.length > 0 ? (
              <div className="mt-3">
                <h3 className="text-xs font-medium text-muted">Các lượt gần đây</h3>
                <ul className="mt-1 space-y-1 text-sm">
                  {lastRuns.map((r) => (
                    <li key={r.at} className="flex items-center justify-between gap-2">
                      <span className="text-muted">{new Date(r.at).toLocaleString('vi-VN', { hour: '2-digit', minute: '2-digit', day: '2-digit', month: '2-digit' })} · {r.topics.length} chủ đề</span>
                      <span className="num font-medium">{r.correct}/{r.total}</span>
                    </li>
                  ))}
                </ul>
              </div>
            ) : null}
            <div className="mt-3 flex flex-wrap items-center gap-2">
              {confirmReset ? (
                <>
                  <span className="text-sm">Xoá toàn bộ tiến độ đã lưu?</span>
                  <Button className="!border-bad !text-bad" onClick={() => { resetProgress(); setConfirmReset(false) }}>Xoá</Button>
                  <Button variant="ghost" onClick={() => setConfirmReset(false)}>Giữ lại</Button>
                </>
              ) : (
                <Button variant="ghost" onClick={() => setConfirmReset(true)}>Xoá tiến độ</Button>
              )}
            </div>
          </>
        )}
      </Card>
    </div>
  )
}
