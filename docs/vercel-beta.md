# Thử VDP trên Vercel (bản Beta miễn phí)

> Trả lời nhanh: **Được.** VDP là app Flutter web dạng static (dữ liệu bundle
> offline, không cần backend) nên host rất hợp trên Vercel. Bạn có thể deploy
> bản beta lên Vercel miễn phí, mở link thử trên trình duyệt/điện thoại, ưng ý
> thì giữ nguyên cấu hình này làm kênh phát hành chính thức.

Tài liệu này hướng dẫn 2 mức: **thử nhanh 5 phút** và **tích hợp CI tự động**.

---

## 0. Trạng thái cài đặt (cập nhật 0.2 — 2026-12-25)

Project Vercel **đã được tạo sẵn** qua API (không cần import repo thủ công nữa):

| Thông tin | Giá trị |
|---|---|
| Project | `vdp` — ID `prj_nozPHj8t14fUvQAqmfDAYe7N0NpL` |
| Org / Team ID | `team_giaw8O1UigQf8xxMYYghBnxe` |
| Framework | Other (null), Build/Install Command: trống |
| Output Directory | `build/web` |
| Dashboard | vercel.com → project **vdp** |

**Còn lại đúng 1 việc tự làm** (token chỉ tạo được bằng tay trên dashboard):

1. Tạo token: [vercel.com/account/settings/tokens](https://vercel.com/account/settings/tokens) → **Add Token** (scope: Full Account, hết hạn dài).
2. Thêm **3 secret** vào GitHub repo `Pabhassaracitto/vdp` → Settings → Secrets and variables → Actions → New repository secret:
   - `VERCEL_TOKEN` = token vừa tạo
   - `VERCEL_ORG_ID` = `team_giaw8O1UigQf8xxMYYghBnxe`
   - `VERCEL_PROJECT_ID` = `prj_nozPHj8t14fUvQAqmfDAYe7N0NpL`
3. Xong: chạy tay workflow **Deploy Web to Vercel (Beta / Preview)** (tab Actions → Run workflow) — hoặc cứ mở PR / push `main`, workflow tự chạy và trả Preview/Production URL.

> Nhánh Git trên Vercel (tự deploy khi push) **không bắt buộc** — luồng hiện tại là
> GitHub Actions build sẵn rồi đẩy lên bằng Vercel CLI, không cần cài Vercel GitHub App.

---

## 1. Vercel miễn phí (Hobby) cho bạn những gì?

| Tính năng | Gói Hobby (miễn phí) | Phù hợp với VDP? |
|---|---|---|
| **Preview deployment** — mỗi branch/PR một URL riêng (`vdp-git-<branch>-…vercel.app`) | ✅ Có | ✅ Rất hợp để thử beta, gửi link cho người test |
| **Production deployment** — `main` → `vdp.vercel.app` | ✅ Có | ✅ |
| CDN toàn cầu + HTTPS tự động | ✅ Có | ✅ Tải nhanh hơn GitHub Pages ở một số khu vực |
| Custom domain (ví dụ `vdp.example.com`) | ✅ Tối đa 50 domain/project | ✅ Khi muốn tên riêng |
| Rollback về bản cũ trong 1 click | ✅ Có | ✅ An toàn khi thử tính năng mới |
| Vercel Analytics + Speed Insights | ✅ Có (50K events / 10K data points/tháng) | ✅ Xem người dùng dùng thế nào |
| Environment Variables / Secrets | ✅ Có | ✅ Sau này nếu thêm API key |
| Bandwidth | 100 GB/tháng | ⚠️ Đủ cho beta: Flutter web mỗi lần tải ~5–15 MB → khoảng 7K–20K lượt mở/tháng |
| Deployments | 100/ngày, 1 build đồng thời | ✅ Đủ cho team nhỏ |
| Password protection cho Preview | ❌ Chỉ gói Pro | ⚠️ Link beta ai có link đều mở được — đừng để dữ liệu nhạy cảm |
| Log runtime | Giữ 1 giờ | ✅ App tĩnh, ít cần log server |
| Dùng thương mại (quảng cáo, thu phí, bán hàng) | ❌ Không cho phép ở Hobby | ⚠️ VDP học thuật phi thương mại thì OK; sau này thương mại cần Pro $20/tháng |
| Số người trong team | 1 tài khoản | ✅ Cá nhân |

**Kết luận:** Với mục đích *thử beta, demo, học thuật, nhóm nhỏ* — Hobby là đủ.
Chỉ lên Pro khi: có quảng cáo/thu phí, cần khóa link beta bằng mật khẩu,
hoặc vượt 100 GB bandwidth/tháng.

---

## 2. Thử nhanh nhất (5 phút, không cần sửa code)

Cách này chỉ để *xem thử*, không tự động cập nhật khi push code.

```bash
# 1. Build bản web cho root "/" (Vercel phục vụ ở root, khác GitHub Pages /vdp/)
flutter pub get
flutter build web --release --base-href "/"

# 2. Cài Vercel CLI và deploy thư mục build/web
npm install -g vercel
cd build/web
vercel --prod        # lần đầu: đăng nhập, tạo project, chọn framework Other
```

Xong bạn sẽ có URL kiểu `https://vdp-xxx.vercel.app` — mở trên Chrome/Safari
để thử TTS giọng trình duyệt, 5 tab, offline bundle, v.v.

> ⚠️ Đừng dùng bản build `--base-href /vdp/` (cho GitHub Pages) để deploy
> lên Vercel — trình duyệt sẽ tìm `flutter_bootstrap.js` ở `/vdp/…` và trắng trang.

---

## 3. Tích hợp CI tự động (khuyên dùng)

Đã có sẵn trong repo:

- [`vercel.json`](../vercel.json) — khai báo Output `build/web`, Framework Other,
  rewrite SPA về `index.html`.
- [`.github/workflows/deploy_vercel.yml`](../.github/workflows/deploy_vercel.yml) —
  GitHub Actions build Flutter web rồi deploy prebuilt lên Vercel:
  - **Pull Request** → Preview URL, tự động comment link vào PR.
  - **Push lên `main`** → Production URL.

### Cài đặt 1 lần (khoảng 10 phút)

> ⚠️ Mục 1–2 bên dưới **đã làm xong** qua API (xem mục 0 ở đầu tài liệu) —
> chỉ còn tạo token và thêm secret.

1. Vào [vercel.com](https://vercel.com) → **Add New → Project** → Import repo
   `Pabhassaracitto/vdp`. *(Đã xong — project `vdp` tồn tại với settings đúng bên dưới.)*
2. Cấu hình Project:
   - **Framework Preset:** Other
   - **Root Directory:** `./` (thư mục gốc repo)
   - **Build Command:** *(để trống — CI đã build)*
   - **Install Command:** *(để trống)*
   - **Output Directory:** `build/web`
3. Deploy lần đầu (có thể báo 404 vì chưa có build — bỏ qua, CI sẽ deploy sau).
4. Lấy 3 thông tin ở Vercel Dashboard → Project Settings:
   - **Project ID** + **Org ID** (Settings → General)
   - **Token:** Account Settings → Tokens → tạo token mới
5. Thêm vào GitHub repo: **Settings → Secrets and variables → Actions → New repository secret**
   - `VERCEL_TOKEN`, `VERCEL_ORG_ID`, `VERCEL_PROJECT_ID`
6. Mở 1 PR hoặc push lên `main` → workflow chạy → nhận Preview/Production URL.

> Nếu chưa thêm secrets, workflow vẫn build Flutter web để kiểm tra nhưng
> bỏ qua bước deploy (không làm hỏng PR).

### Vì sao không build trực tiếp trên Vercel?

Vercel không có sẵn Flutter SDK. Muốn build trên Vercel phải tự cài Flutter
trong Build Command (tải SDK, verify checksum, `flutter build web`) — chậm,
khó cache, dễ lỗi phiên bản. Cách dùng GitHub Actions (giống workflow
GitHub Pages hiện có) ổn định hơn và tái dùng được cache Flutter.

---

## 4. Vercel vs GitHub Pages hiện tại

| | GitHub Pages (hiện có) | Vercel (beta) |
|---|---|---|
| URL | `pabhassaracitto.github.io/vdp/` | `vdp.vercel.app` / custom domain |
| `base-href` | `/vdp/` | `/` |
| Preview theo PR/branch | ❌ Chỉ có `main` | ✅ Mỗi PR một link |
| CDN/HTTPS | ✅ | ✅ (nhanh hơn ở một số vùng) |
| Analytics | ❌ | ✅ Web Analytics + Speed Insights |
| Rollback | ❌ Phải build lại | ✅ 1 click |
| Miễn phí | ✅ Không giới hạn bandwidth rõ ràng | ✅ 100 GB/tháng, phi thương mại |

Hai kênh có thể **chạy song song**: GitHub Pages giữ nguyên, Vercel làm kênh
beta/preview. Khi ưng ý, bạn có thể chuyển domain chính sang Vercel sau.

---

## 5. Lưu ý riêng cho VDP

- **TTS web:** Dùng giọng của trình duyệt (xem `docs/audio-web-tts.md`) —
  chạy tốt trên Vercel vì không cần server.
- **Service worker:** Flutter web cache offline; sau khi deploy bản mới,
  người dùng có thể cần tải lại trang 1–2 lần mới thấy bản mới.
- **Build time:** Flutter web mất vài phút; Hobby cho 1 build đồng thời,
  push dồn dập sẽ xếp hàng.
- **Deploy cũ:** Hobby tự xóa deployment cũ sau 30 ngày (giữ 3 bản mới nhất) —
  đủ cho beta, không dùng làm kho lưu trữ vĩnh viễn.

---

## 6. Làm gì tiếp sau khi thử beta?

- **Ưng ý:** Giữ workflow này, gán custom domain, bật Analytics.
- **Muốn landing page / API:** Vercel Functions, Blob, Cron có sẵn ở Hobby
  (giới hạn nhỏ) — không cần chuyển nền tảng.
- **Muốn khóa link beta:** Cần Pro (Deployment Protection).
- **Muốn thương mại:** Cần Pro $20/tháng theo điều khoản Hobby.
