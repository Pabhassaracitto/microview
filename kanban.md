# MicroView — Kanban

> **Cập nhật:** 2026-12-03 · nhánh `arena/f249f525-microview` (base `main` @ `8b75d68`)
>
> **Nguồn kế hoạch chính thức:** ✅ **[docs/PRD_v4.md](docs/PRD_v4.md)** — PRD v4.0 **FINAL LOCK**
> (49 ACs + AC-P1, 12 quyết định D1–D12, timeline MVP 16-18 tuần, Doman-verified 98%).
> Các thẻ dưới đây đã ánh xạ sang AC/Section của PRD.
>
> **Quản lý tiến độ:** kanban.md + GitHub Issues *(Linear đã dừng — hết hạn mức miễn phí, 2026-12-03)*.
> **Phân định hệ sinh thái:** MicroView = kiến thức đời sống; **microgems** (repo riêng) = chuyên tu Phật giáo, cùng phương thức Doman.

---

## ✅ Done

- [x] Khởi tạo dự án + scaffold đa nền tảng — commit `1871f99` (04/05/2026)
- [x] Kiến trúc phân lớp: models + repositories + domain services — `025d1ce`
- [x] Build được lần đầu — `c9d946c`
- [x] Màn hình Home + HomeProvider, Session + BitCardWidget + CelebrationOverlay — `8b75d68`
- [x] HiveSetup + adapters, SeedDataService, Theme/DomanConstants/RealmData (10 realms, có cờ `availableInMvp` khớp AC-04)
- [x] Dọn repo: gỡ `.dart_tool/` (30 file ~66 MB) khỏi git — 2026-12-03
- [x] Viết lại README đúng với dự án Flutter — 2026-12-03
- [x] Nhận PRD v4.0 từ chủ dự án, lưu `docs/PRD_v4.md` — 2026-12-03
- [x] Lưu hồ sơ nguồn gốc: `docs/idea_v1.md` + `docs/handoff_protocol_v2.8.md` — 2026-12-03
- [x] **Nhận bản đầy đủ PRD v4.0 (Section 7.3–10, D1–D12, Evidence Final Lock) — cập nhật repo** — 2026-12-03
- [x] Gỡ `docs/tipitaka_idea_v1.md` — ý tưởng Tipitaka thuộc **microgems** (dán nhầm repo; nội dung 10 levels Kinh Mangala còn trong hội thoại, chuyển sang microgems khi mở dự án) — 2026-12-03
- [x] **Đợt code 2026-12-03:** P0-1 xử lý xong — xác nhận **codegen KHÔNG cần** (0 chỗ dùng `@riverpod`/`part '*.g.dart'`, adapters Hive viết tay đầy đủ) → gỡ `build_runner`/`riverpod_annotation`/`riverpod_generator`/`hive_generator` khỏi pubspec
- [x] P0-2 phần 1: tạo `assets/bits/` + `assets/audio/` với `.gitkeep` — hết nguy cơ fail build vì thư mục khai báo không tồn tại
- [x] **P1-1 phần 1: Home Dashboard dùng dữ liệu thật** — `homeProvider` được nối vào UI: header hồ sơ (tên/emoji/tuổi/streak thật), chips thống kê phase 🌱📖🎓✅, danh mục từ `activeCategoryIds`, luồng tạo hồ sơ mới (tên + số tháng tuổi), refresh sau session (AC-23); session lấy bits theo danh mục active + dùng `sessionSpeedMs`/`cardsPerSession` của hồ sơ
- [x] SessionEngine: shuffle thẻ mỗi buổi (AC-10) + điều khiển pause/resume DUY NHẤT theo PRD 4.3
- [x] Seed hồ sơ mặc định kích hoạt đủ 3 danh mục starter pack (insects, mammals, countries_asia)
- [x] P0-3 phần 1: viết lại `widget_test.dart` thành smoke test thật (pump app + seed Hive tạm + assert dữ liệu thật)
- [x] **CI GitHub Actions xanh** — `flutter analyze` 0 lỗi/0 warning + `flutter test` PASS trên Flutter stable thật (run 47922472941) — đóng P0-3, issues #1/#3 closed
- [x] **Guard web cho NotificationService** (plugin không có bản web → MissingPluginException trong main() sẽ chết app web) + title web MicroView
- [x] Workflow Deploy Web: **job build web PASS** (`flutter build web --base-href /microview/`, 1m12s) — chỉ còn đợi bật GitHub Pages (chủ dự án bật thủ công: Settings → Pages → Source: **GitHub Actions**)

- [x] **Bật GitHub Pages + deploy thành công từ `main`** — app live tại **https://pabhassaracitto.github.io/microview/** (environment `github-pages` chỉ nhận branch mặc định → workflow đổi trigger sang `main`)
- [x] **Fix màn hình trắng web** — boot diagnostic (try/catch + Hive timeout 12s, lỗi hiện lên màn hình thay vì trắng) + CanvasKit bundle cục bộ thay CDN gstatic + text "Đang tải MicroView…" — PR #6
- [x] **Ảnh Bits thật (Asset Schema 7.3, phần starter pack)** — 3 WebP 1024×1024 (~116KB offline): ve sầu (ảnh thật), voi (ảnh AI thay ảnh stock có watermark), cờ VN; starter_pack trỏ asset cục bộ; placeholder AC-42 — PR #7
- [x] **FIX "chọn danh mục không được"** — provider gộp theo realmId làm insects/mammals ghi đè nhau + tap truyền sai key (realmId vào getByCategory nhận categoryId) → `CategoryView` theo categoryId + chạm card = học riêng danh mục đó — PR #7
- [x] Triển khai web để check không cần APK — workflow Deploy Web + CI analyze/test với annotations — PR #5
- [x] **P1-4 hoàn thành: Intelligence Rollout** — re-introduce bits archived quá 30 ngày → unlock Level kế tiếp (AC-06) + toast "Bé đã biết [tên]! 🌟"; dashboard hiển thị "Level TB x.x/10 🔓" (AC-07) — PR #9
- [x] **P1-2 hoàn thành** — AC-14 prompt "Nghỉ hưu / Thêm 10 lần nữa" sau session; totalBitsLearned tăng khi bit nghỉ hưu; AC-35 "Bỏ qua hôm nay" (no penalty) — PR #9
- [x] AC-11 phần dashboard: đếm buổi "X/3" + "⏰ Buổi tiếp theo: 8:00/14:00/19:00" (PRD 6.5) — PR #9
- [x] AC-22: "+ Thêm danh mục (n/10)" bottom sheet — PR #9
- [x] **P1-9 hoàn thành: Schedule Manager** — ScheduleScreen ('/schedule', icon ⏰): toggle nhắc + 3 slot giờ tùy chỉnh (8:00/14:00/19:00 mặc định); thông báo daily (AC-34, local); "Bỏ qua hôm nay" → tắt nhắc còn lại, mở app sau tự đặt lại (AC-35); reschedule khi thêm danh mục/mở app — PR #10. *Deviation MVP: slot giờ toàn cục thay vì per-category*
- [x] **P1-6 hoàn thành** — TTS đọc tên Bit (vi-VN, flutter_tts; tự vô hiệu nếu thiếu plugin) + SessionConfig.withAudio; pause vẫn là control duy nhất — PR #8 *(audio record giọng cha/mẹ → P2)*
- [x] **P1-7 phần 1: nội dung 3 → 11 bits / 4 realm** — Côn trùng 3, Động vật có vú 3, Quốc gia châu Á 3, Nhạc cụ 2; facts L1-3 (D8); 11 ảnh WebP 1024×1024 ~352KB offline (7.4 TIER 1) — PR #8
- [x] **FIX "web không có bit nào"** — starter_pack.json chứa conflict marker (stash-pop P1-7) → JSON không parse → seed âm thầm thất bại; sửa + CI validate JSON + hiện lỗi seed trên UI — PR #11
- [x] **FIX "thẻ chuyển nhanh hơn tải ảnh trên web"** — preload toàn bộ ảnh session trước khi auto-play: startSession → state preparing + overlay "Đang chuẩn bị thẻ x/y" → startPlayback() khi ảnh sẵn sàng — PR #12
- [x] **FIX "vẫn không thấy hình" (nguyên nhân thật)** — Flutter asset KHÔNG đệ quy: pubspec chỉ khai `assets/bits/` → 11 webp lồng sâu 404; khai báo tường minh từng thư mục con + CI validate asset coverage + deploy `--pwa-strategy=none` (bỏ service worker, không cần hard refresh) — PR #13
- [x] **FIX "máy user kẹt 3 bits legacy"** — `isSeeded = totalCount > 0` khiến box IndexedDB còn 3 bits bản seed đầu (ảnh URL mạng chết) không bao giờ được nạp lại → `ensureSeeded()`: seed đè theo `starter_pack_version` + dọn bits legacy (ảnh http); deploy verify "Số webp đóng gói: 11" từ annotations — PR #15 *(PR #14 chỉ chứa kanban do push bị restore nuốt)*
- [x] Repo: bỏ image-search/ (ảnh gốc) khỏi git; CI bắt và sửa lỗi conflict-marker + method-duplicate do stash pop

## 📋 Todo — P0 (làm tiếp)

- [ ] **P0-4** — chạy thử end-to-end trên thiết bị/web thật (Hive → Notification → seed → Home → Session) — *web preview đã có, phần còn lại là kiểm tra thiết bị mobile*

## 📥 Backlog — P1 (lõi MVP Phase 1, ánh xạ PRD)

- [ ] **P1-1 phần 3** *(PRD 6.1)* — còn lại: màn Intelligence Program View đầy đủ per-bit "Ve sầu: Level 3/10 🔓" (AC-07 dạng per-bit, AC-24/25 parent view/edit)
- [ ] **P1-2 phần 3** *(PRD 4.2)* — Logic "Bỏ qua hôm nay" đã nối vào reminder (PR #10); còn: nhắc per-category nếu tách khỏi slot toàn cục
- [ ] **P1-3 · Hands-Free Session hoàn chỉnh** *(PRD 4.3 — AC-09/10/12/13/15)* — hard stop, shuffle khác 100% giữa 3 buổi, overlay nhắc khoảng cách 45cm 3s, audio đồng thời ≤50ms, end screen không điểm số
- [ ] **P1-4 · Intelligence Program + Rollout (L1-3 cho MVP)** *(PRD 3.3 — AC-06/07/08, D8)* — seed hiện 3 levels/bit **khớp đúng scope MVP**; cần unlock logic theo re-introduction + màn xem tiến độ "Ve sầu: Level 3/10 🔓" (mẫu JSON đầy đủ 10 levels có sẵn ở PRD 7.3 cho Phase 2)
- [ ] **P1-5 · Validation Pipeline 6 tiêu chí** *(PRD 2.1 — AC-01/02/03)* — `ValidationService` hiện là stub (gán cứng true). Cần: ảnh ≥1024px, nền ≤10% non-white, tên đặc trưng, contrast ≥4.5:1
- [ ] **P1-6 phần 2** *(AC-12, D3)* — audio MP3 thật theo schema 7.3 + just_audio; TTS hiện là fallback duy nhất
- [ ] **P1-9 phần 2** *(PRD 6.5)* — nhắc per-category (hiện slot toàn cục); auto-reschedule trong ngày sau skip
- [ ] **P1-7 phần 2: mở rộng 11 → 300 bits** *(PRD 10, D7)* — còn thiếu realm Nghệ thuật + Lịch sử (chưa có bit nào), mỗi danh mục cần ≥10 bits (Doman); effort từ PRD 9: ~210h content. Cần content creator + editorial review (rủi ro #1 của PRD)
- [ ] **P1-8 · Single child profile** *(PRD 10 Phase 1)* — MVP chỉ 1 hồ sơ (multi-child là Phase 2)
- [ ] **P1-10 · Error Handling cơ bản** *(PRD 8)* — tối thiểu AC-42 (ảnh hỏng → placeholder + tên), AC-43 (audio thiếu → silent + log), AC-46 (interrupt → auto-pause resume)

## 📥 Backlog — P2 (Phase 2+, làm sau MVP)

- [ ] **Problem Solving Mode** *(PRD 5 — AC-16…20)* — celebration bất kể chọn gì, KHÔNG lưu đúng/sai *(PRD 10 xếp Phase 2)*
- [ ] **Custom Bit Creator** *(PRD 6.3 — AC-26…30, D9)* — manual crop fallback (không cần ML Kit cho MVP); thêm `image_picker`
- [ ] **Intelligence L4-10 full unlock** *(PRD 10 Phase 2)* — cần domain expert review (rủi ro #1)
- [ ] **Multi-child + IAP + DLC packs** *(PRD 7.4 TIER 2 — AC-40/41, AC-05)*
- [ ] **Cloud sync Firebase + Family QR** *(PRD 7.4 TIER 3, Phase 2-3)*
- [ ] Unlock Phase 2/3 realms *(AC-05)*
- [ ] CI GitHub Actions: `flutter analyze` + `flutter test`
- [ ] Dọn tiếp repo: `flutter_export2605042144.txt`, `.idea/` (bị track dù .gitignore có)
- [ ] App icon thay mặc định Flutter

## 🚧 Blocked / Chờ quyết định

- [ ] **Dep celebration:** PRD 7.1 chỉ định `flame`, repo đang dùng `confetti` + `lottie` — chọn 1 trước khi làm P1-3

---

## Đối chiếu nhanh PRD ↔ repo (2026-12-03, sau bản đầy đủ)

| PRD | Repo hiện tại | Trạng thái |
|---|---|---|
| 800ms/thẻ, range 500-2000 (1.1) | `DomanConstants.defaultCardDisplayMs = 800`, min/max 500/2000 | ✅ khớp |
| 3 buổi/ngày, retirement 30 views, fast 15 (4.2) | `sessionsPerDay = 3`, `defaultViewsToRetire = 30`, `fastLearner = 15` | ✅ khớp |
| Lifecycle ngưỡng 0-10/11-25/26-30/31+ (4.2) | `BitPhase` + `getPhase()` đúng ngưỡng | ✅ khớp |
| 10 realms, Phase 1 = 5 realms (3.2, AC-04) | `kAllRealms` đủ 10, có `availableInMvp` | ✅ dữ liệu khớp, **chưa có logic lock** |
| Intelligence L1-3 MVP (D8) | Seed 3 levels/bit | ✅ khớp scope MVP |
| Validation 6 tiêu chí (2.1) | `ValidationService` stub | ⚠️ cần implement (P1-5) |
| Asset Schema (7.3) | `assets/bits/`, `assets/audio/` rỗng | ❌ chưa có (P0-2) |
| Error Handling (8) | chưa có | ❌ (P1-10) |
| Dashboard real-time (6.1) | Home hardcode, `homeProvider` không dùng | ❌ (P1-1) |
| Deps PRD 7.1 | Thiếu `google_mlkit_image_labeling` (Phase 2 mới cần), `image_picker`, `flame`; có thêm `confetti`, `lottie`, `cached_network_image` | ⚠️ chờ quyết định flame |

---

*Nguồn tiến độ: file này. Nguồn yêu cầu: [docs/PRD_v4.md](docs/PRD_v4.md).*
