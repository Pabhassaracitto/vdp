# Thử VDP trên Vercel (bản Beta miễn phí)

> Trả lời nhanh: **Được.** VDP là app Flutter web dạng static (dữ liệu bundle
> offline, không cần backend) nên host rất hợp trên Vercel. Bạn có thể deploy
> bản beta lên Vercel miễn phí, mở link thử trên trình duyệt/điện thoại, ưng ý
> thì giữ nguyên cấu hình này làm kênh phát hành chính thức.

Tài liệu này hướng dẫn 2 mức: **thử nhanh 5 phút** và **tích hợp CI tự động**.

---

## 0. Các kênh Vercel đang dùng

Các project Vercel được tách riêng để preview không ghi đè production:

| Kênh | Project | Vai trò |
|---|---|---|
| Production hiện có | `vdp` — ID `prj_nozPHj8t14fUvQAqmfDAYe7N0NpL` | Giữ nguyên, không do lab preview cập nhật |
| Flutter lab | `vdp-flutter-preview` — ID `prj_DHk8PR4jbfxNkOv8HrXsfhtVWatB` | Preview Flutter web của nhánh làm việc |
| Beta UX | `vdp-ux-lab` — ID `prj_HqcvWHRPPnVp0JNT4Md82684Dv14` | Prototype React riêng, không thay thế app Flutter |

Lab Flutter dùng [`vercel.json`](../vercel.json) và
`tool/build_flutter_web_vercel.sh`; output là `build/web`, `installCommand`
rỗng để build Flutter trực tiếp trên Vercel. Preview công khai của lab:
`https://vdp-flutter-preview.vercel.app/`.

Workflow `.github/workflows/deploy_vercel.yml` là **kênh prebuilt riêng** cho
project `vdp`. Nếu đã cấu hình Vercel secrets, push lên `main` có thể deploy
production; vì vậy không được xem việc merge PR là quyền cập nhật production
mặc định và không dùng workflow này để ghi đè lab hoặc production hiện có.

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

- [`vercel.json`](../vercel.json) — cấu hình build Flutter trực tiếp cho lab,
  Output `build/web`, rewrite SPA về `index.html`.
- [`.github/workflows/deploy_vercel.yml`](../.github/workflows/deploy_vercel.yml) —
  kênh prebuilt riêng cho project `vdp`:
  - **Pull Request** → Preview URL, tự động comment link vào PR.
  - **Push lên `main`** → có thể Production URL nếu đã cấu hình secrets;
    cần phê duyệt riêng trước khi cập nhật production.

### Cài đặt kênh prebuilt (chỉ cho project `vdp`)

Lab Flutter đã có cấu hình ở mục 0; không cần lặp lại các bước này cho lab.

1. Chọn project `vdp` trên Vercel và cấu hình **Framework Preset: Other**,
   **Root Directory: `./`**, **Output Directory: `build/web`**.
2. Để **Build Command** và **Install Command** trống vì GitHub Actions đã
   build Flutter trước khi deploy prebuilt.
3. Thêm `VERCEL_TOKEN`, `VERCEL_ORG_ID`, `VERCEL_PROJECT_ID` vào GitHub Actions
   secrets nếu muốn bật kênh này.
4. Chạy workflow bằng tay để thử preview. Push lên `main` chỉ được dùng để
   cập nhật production sau khi đã được phê duyệt riêng.

> Nếu chưa thêm secrets, workflow vẫn build Flutter web để kiểm tra nhưng bỏ
> qua bước deploy.

### Hai cách build, hai project đích

- **Lab Flutter:** Vercel tự tải SDK trong `tool/build_flutter_web_vercel.sh`
  rồi build `build/web`; đây là kênh preview hiện tại.
- **CI prebuilt:** GitHub Actions build Flutter trước rồi deploy qua Vercel CLI;
  đây là kênh riêng cho project `vdp`.

Hai cách build không ghi đè nhau. Chọn đúng project đích và chỉ deploy
production sau khi đã được phê duyệt.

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
