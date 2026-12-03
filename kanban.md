# MicroView — Kanban

> **Cập nhật:** 2026-12-03 · nhánh `arena/f249f525-microview` (base `main` @ `8b75d68`)
>
> **Nguồn kế hoạch chính thức:** ⏳ đang xác minh (Linear / Google Drive) — chủ dự án sẽ cập nhật sau.
> Khi tìm thấy, thay dòng này bằng link và đồng bộ các phase của plan vào các cột dưới đây.
>
> Cách dùng: kéo thẻ giữa các cột bằng cách đổi checkbox + di chuyển mục. Thẻ P0 = chặn build/chạy, P1 = lõi tính năng, P2 = làm sau.

---

## ✅ Done

- [x] Khởi tạo dự án + scaffold đa nền tảng — commit `1871f99` (04/05/2026)
- [x] Kiến trúc phân lớp: models (Bit, ChildProfile, IntelligenceProgram, SessionConfig, ChildBitProgress) + repositories + domain services (SessionEngine, BitLifecycleService, NotificationService, ValidationService) — `025d1ce`
- [x] Build được lần đầu (sửa build.gradle.kts, session_engine) — `c9d946c`
- [x] Màn hình Home (dashboard 4 phase 🌱📖🎓✅) + HomeProvider — `8b75d68`
- [x] Màn hình Session + BitCardWidget + CelebrationOverlay (lottie/confetti)
- [x] HiveSetup + adapters, SeedDataService nạp `assets/data/starter_pack.json`
- [x] Theme/AppColors/DomanConstants/RealmData (10 lĩnh vực realm)
- [x] Dọn repo: gỡ `.dart_tool/` (30 file, ~66 MB build artifact, trong đó `app.dill` 56 MB) khỏi git — 2026-12-03
- [x] Viết lại README đúng với dự án Flutter (bỏ hướng dẫn npm/AI Studio sai) — 2026-12-03

## 🔄 In Progress

- [ ] **[chủ dự án]** Tìm vị trí lưu kế hoạch dự án (Linear? Drive?) và cập nhật vào file này

## 📋 Todo — P0 (chặn build/chạy, làm ngay khi resume)

- [ ] **P0-1 · Codegen** — `riverpod_generator`/`hive_generator` có trong pubspec nhưng **chưa có file `*.g.dart` nào**. Chạy `dart run build_runner build --delete-conflicting-outputs`, sửa lỗi codegen nếu có
- [ ] **P0-2 · Assets rỗng** — pubspec khai báo `assets/bits/` + `assets/audio/` nhưng 2 thư mục rỗng → Flutter có thể fail build. Thêm giữ chỗ hoặc nạp nội dung thật
- [ ] **P0-3 · Test giả** — `test/widget_test.dart` vẫn là template đếm counter của `flutter create`, sẽ fail với app hiện tại. Thay bằng smoke test thật (pump MicroView, kiểm tra route Home)
- [ ] **P0-4 · Chạy thử trên máy thật** — xác nhận `main.dart` (Hive init → Notification init → seed) chạy được end-to-end trên 1 thiết bị

## 📥 Backlog — P1 (lõi tính năng)

- [ ] **P1-1 · ProgressRepository thật** — code đang có TODO "Implement ProgressRepository properly"; ghi nhận lượt xem bit, cập nhật phase theo lifecycle (≤10 new, ≤25 learning, retiring…)
- [ ] **P1-2 · Nội dung bits** — hiện chỉ **3 bits** trong starter_pack; mở rộng theo Doman (hàng trăm bits / 10 realm), pipeline nhập ảnh + audio tiếng Việt
- [ ] **P1-3 · Âm thanh bit** — tích hợp just_audio (audio mp3) + flutter_tts fallback đọc tên/fact tiếng Việt trong session
- [ ] **P1-4 · Hồ sơ trẻ** — CRUD ChildProfile, hỗ trợ nhiều trẻ, chọn trẻ active
- [ ] **P1-5 · Lịch session** — cấu hình SessionConfig (số session/ngày, số bit/session) + flutter_local_notifications nhắc giờ học
- [ ] **P1-6 · Validation** — ValidationService kiểm tra dữ liệu bits (thiếu ảnh/audio, trùng lặp, sai realm)

## 📥 Backlog — P2 (làm sau)

- [ ] Hoàn thiện UX `lifecycle_detail_screen.dart` (dashboard chi tiết theo phase)
- [ ] Dọn tiếp repo: quyết định số phận `flutter_export2605042144.txt` (69 KB dump code) và `.idea/` (5 file IDE vẫn bị track dù .gitignore có `.idea/`)
- [ ] CI GitHub Actions: `flutter analyze` + `flutter test` trên mọi PR
- [ ] Đổi app icon (đang là icon mặc định Flutter ở iOS/macOS/Windows)
- [ ] Localize UI (VI/EN) khi nội dung ổn định

## 🚧 Blocked / Chờ quyết định

- [ ] **Kế hoạch dự án chính thức** — chờ chủ dự án xác nhận nguồn ( Linear / Google Drive); mọi phase/mốc thời gian sẽ được đồng bộ sau khi có
- [ ] **Mũi nhọn MVP đầu tiên** — chọn 1 trong: (a) session học hoàn chỉnh với nội dung thật, (b) hồ sơ trẻ + lịch học, (c) pipeline nội dung bits — quyết định khi plan đã rõ

---

*File này là nguồn tiến độ tạm thời cho đến khi kế hoạch chính thức được tìm thấy và liên kết tại đây.*
