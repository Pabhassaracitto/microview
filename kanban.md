# MicroView — Kanban

> **Cập nhật:** 2026-12-03 · nhánh `arena/f249f525-microview` (base `main` @ `8b75d68`)
>
> **Nguồn kế hoạch chính thức:** ✅ **[docs/PRD_v4.md](docs/PRD_v4.md)** — PRD v4.0 FINAL CANDIDATE
> (36 ACs, verified theo sách Doman, chủ dự án cung cấp 2026-12-03). Các thẻ dưới đây đã ánh xạ
> sang AC của PRD. ⚠️ PRD bị cắt ở Section 7 — đang chờ phần còn lại.

---

## ✅ Done

- [x] Khởi tạo dự án + scaffold đa nền tảng — commit `1871f99` (04/05/2026)
- [x] Kiến trúc phân lớp: models + repositories + domain services — `025d1ce`
- [x] Build được lần đầu — `c9d946c`
- [x] Màn hình Home + HomeProvider, Session + BitCardWidget + CelebrationOverlay — `8b75d68`
- [x] HiveSetup + adapters, SeedDataService, Theme/DomanConstants/RealmData (10 realms, có cờ `availableInMvp` khớp AC-04)
- [x] Dọn repo: gỡ `.dart_tool/` (30 file ~66 MB) khỏi git — 2026-12-03
- [x] Viết lại README đúng với dự án Flutter — 2026-12-03
- [x] **Nhận PRD v4.0 từ chủ dự án, lưu `docs/PRD_v4.md`** — 2026-12-03
- [x] Lưu hồ sơ nguồn gốc: `docs/idea_v1.md` (ý tưởng V1 — đã đối chiếu, không mâu thuẫn với PRD) + `docs/handoff_protocol_v2.8.md` (giao thức review đa AI) — 2026-12-03

## 🔄 In Progress

- [ ] **[chủ dự án]** Cung cấp phần PRD bị cắt (từ `preloadNextBits` trở đi — Section 7.2 cuối + các section sau nếu có)

## 📋 Todo — P0 (chặn build/chạy, làm ngay khi resume)

- [ ] **P0-1 · Codegen** — `riverpod_generator`/`hive_generator` có trong pubspec nhưng **chưa có file `*.g.dart` nào**. Chạy `dart run build_runner build --delete-conflicting-outputs`
- [ ] **P0-2 · Assets rỗng** — pubspec khai báo `assets/bits/` + `assets/audio/` nhưng 2 thư mục rỗng → có thể fail build. Thêm giữ chỗ hoặc nạp nội dung thật
- [ ] **P0-3 · Test giả** — `test/widget_test.dart` vẫn là template counter, sẽ fail. Thay bằng smoke test thật
- [ ] **P0-4 · Chạy thử trên máy thật** — xác nhận `main.dart` (Hive → Notification → seed) chạy end-to-end

## 📥 Backlog — P1 (lõi tính năng, ánh xạ PRD)

- [ ] **P1-1 · Home Dashboard thật** *(PRD 6.1 — AC-21/22/23)* — Home screen đang **hardcode** toàn bộ ("Minh Anh 2t 6th • 487 Bits", "🔥 12 ngày", card Côn trùng/Van Gogh) trong khi `homeProvider` đã viết sẵn nhưng không được dùng. Nối provider vào UI + max 10 active categories + badge ⚠️ >70% retiring
- [ ] **P1-2 · ProgressRepository thật** — code còn TODO; ghi lượt xem, tự chuyển phase theo PRD 4.2 (ngưỡng 10/25/30 đã đúng trong `DomanConstants`), auto-retirement prompt (AC-14), "Bỏ qua hôm nay" (AC-35)
- [ ] **P1-3 · Hands-Free Session hoàn chỉnh** *(PRD 4.3 — AC-09/10/13/15)* — hard stop, shuffle khác 100% giữa 3 buổi, overlay nhắc khoảng cách 45cm 3s, end screen không điểm số. Hiện session screen mới là khung
- [ ] **P1-4 · Intelligence Program 10 levels + Rollout** *(PRD 3.3 — AC-06/07/08/24/25)* — điểm khác biệt cốt lõi. Starter pack hiện mới 3 levels/bit; cần công thức theo realm (A-J), unlock theo re-introduction, màn xem tiến độ "Ve sầu: Level 3/10 🔓"
- [ ] **P1-5 · Validation Pipeline 6 tiêu chí** *(PRD 2.1 — AC-01/02/03)* — `ValidationService` hiện là stub (6 trường bool nhưng gán cứng true). Cần: ảnh ≥1024px, nền ≤10% non-white, tên đặc trưng, contrast ≥4.5:1
- [ ] **P1-6 · Âm thanh bit** *(AC-12)* — just_audio đồng thời ≤50ms với hình + flutter_tts fallback; audio giờ rỗng
- [ ] **P1-7 · Nội dung bits** *(PRD 3.2, Phase 1 = 5 realms)* — hiện chỉ 3 bits; mở rộng theo công thức Section 3.3 cho 5 realm MVP (Sinh học, Lịch sử, Địa lý, Âm nhạc, Nghệ thuật)
- [ ] **P1-8 · Hồ sơ trẻ + switch profile** *(PRD 6.4 — AC-31/32/33)*
- [ ] **P1-9 · Schedule Manager** *(PRD 6.5 — AC-11/34)* — nhắc 3x/ngày per category, giờ tùy chỉnh

## 📥 Backlog — P2 (làm sau)

- [ ] **Problem Solving Mode** *(PRD 5 — AC-16…20)* — celebration bất kể chọn gì, KHÔNG lưu đúng/sai
- [ ] **Custom Bit Creator** *(PRD 6.3 — AC-26…30)* — cần thêm deps `google_mlkit_image_labeling`, `image_picker`; audio record ưu tiên giọng cha/mẹ
- [ ] Unlock Phase 2/3 realms *(AC-05 — IAP hoặc milestone 500 bits archived)*
- [ ] `lifecycle_detail_screen` hoàn thiện theo Dashboard PRD 6.1
- [ ] CI GitHub Actions: `flutter analyze` + `flutter test`
- [ ] Dọn tiếp repo: `flutter_export2605042144.txt`, `.idea/` (bị track dù .gitignore có)
- [ ] App icon thay mặc định Flutter

## 🚧 Blocked / Chờ

- [ ] **PRD Section 7 trở đi bị cắt** — chờ chủ dự án paste phần còn lại; ảnh hưởng trực tiếp: preload strategy, performance patterns
- [ ] **Quyết định dep celebration:** PRD 7.1 chỉ định `flame`, repo đang dùng `confetti` + `lottie` — chọn 1 trước khi làm P1-3

---

## Đối chiếu nhanh PRD ↔ repo (2026-12-03)

| PRD | Repo hiện tại | Trạng thái |
|---|---|---|
| 800ms/thẻ, range 500-2000 (1.1) | `DomanConstants.defaultCardDisplayMs = 800`, min/max 500/2000 | ✅ khớp |
| 3 buổi/ngày, retirement 30 views, fast 15 (4.2) | `sessionsPerDay = 3`, `defaultViewsToRetire = 30`, `fastLearner = 15` | ✅ khớp |
| Lifecycle ngưỡng 0-10/11-25/26-30/31+ (4.2) | `BitPhase` + `getPhase()` đúng ngưỡng | ✅ khớp |
| 10 realms, Phase 1 = 5 realms (3.2, AC-04) | `kAllRealms` đủ 10, có `availableInMvp` | ✅ khớp dữ liệu, **chưa có logic lock 5 realm** |
| Validation 6 tiêu chí (2.1) | `ValidationService` stub | ⚠️ cần implement |
| Intelligence 10 levels (3.3) | Model có `intelligence_programs`, seed 3 levels | ⚠️ thiếu 7 levels + rollout |
| Dashboard real-time (6.1) | Home hardcode, `homeProvider` không dùng | ❌ cần nối |
| Deps PRD 7.1 | Thiếu `google_mlkit_image_labeling`, `image_picker`, `flame`; có thêm `confetti`, `lottie`, `cached_network_image` | ⚠️ chờ quyết định |

---

*Nguồn tiến độ: file này. Nguồn yêu cầu: [docs/PRD_v4.md](docs/PRD_v4.md).*
