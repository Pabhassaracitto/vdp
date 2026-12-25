import { useEffect, useRef } from 'react'

import { CITTAS, CETASIKAS } from '../data/doctrine'
import { Button, Pali } from '../components/ui'

export function AboutDialog({ onClose }: { onClose: () => void }) {
  const ref = useRef<HTMLDialogElement>(null)

  useEffect(() => {
    const el = ref.current
    if (el && !el.open) el.showModal()
  }, [])

  return (
    <dialog
      ref={ref}
      onClose={onClose}
      onClick={(e) => {
        if (e.target === ref.current) onClose()
      }}
      aria-labelledby="about-title"
      className="m-auto max-h-[85dvh] w-[min(36rem,calc(100vw-1.5rem))] overflow-y-auto rounded-2xl border border-line bg-surface p-0 text-ink shadow-card backdrop:bg-ink/40"
    >
      <div className="p-5">
        <h2 id="about-title" className="text-lg font-semibold">Về bản thử này</h2>
        <div className="mt-3 space-y-3 text-sm leading-relaxed text-muted">
          <p>
            <strong className="text-ink">VDP Beta</strong> là bản xem trước độc lập để thử giao diện học Vi Diệu Pháp theo tinh thần
            Bảng Nêu truyền thống. App Flutter VDP hiện có không bị thay đổi.
          </p>
          <p>
            Dữ liệu gồm {CITTAS.length} tâm và {CETASIKAS.length} tâm sở được lấy từ bộ dữ liệu của chính VDP (<code className="rounded bg-sunken px-1">assets/data</code>),
            đối chiếu với hai giáo trình trong thư mục <code className="rounded bg-sunken px-1">reference/</code>: <em>Tâm sở phối hợp tâm</em> và{' '}
            <em>Lộ trình tâm</em>. Các con số phối hợp và số tâm sở của từng nhóm tâm được kiểm bằng test tự động khi build.
          </p>
          <p>
            Nội dung Tứ tướng <Pali>(lakkhaṇa, rasa, paccupaṭṭhāna, padaṭṭhāna)</Pali> và phần giải thích trích từ giáo trình này, vẫn cần người
            am hiểu giáo lý duyệt lại. Đây là tài liệu học tập, không thay thế việc học với thầy.
          </p>
          <p>
            Mọi thao tác (chọn tâm, bước sát-na, làm bài) diễn ra trên máy của bạn. Tiến độ luyện tập và tuỳ chọn hiển thị lưu trong{' '}
            <code className="rounded bg-sunken px-1">localStorage</code>, có thể xoá bất cứ lúc nào ở phần Luyện Phản Xạ.
          </p>
        </div>
        <div className="mt-5 flex justify-end">
          <Button variant="primary" onClick={onClose}>Đã hiểu</Button>
        </div>
      </div>
    </dialog>
  )
}
