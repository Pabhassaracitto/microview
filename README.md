<div align="center">

# MicroView

**Glenn Doman Intelligence Bits System for families**

Ứng dụng Flutter giúp phụ huynh trình bày *Bits Thông minh* (thẻ kiến thức hình + âm thanh,
mỗi bit gồm 3 cấp sự thật theo phương pháp Glenn Doman) cho trẻ ở nhà.

</div>

---

## Trạng thái dự án

> 🚧 **MVP kiến trúc** — khung phân lớp và màn hình Home/Session đã có; nội dung bits, codegen và
> tiến độ học chưa hoàn tất. Xem bảng tiến độ chi tiết trong [kanban.md](kanban.md).

## Công nghệ

| Thành phần | Công nghệ |
|---|---|
| Nền tảng | Flutter (SDK ≥ 3.0.0), Dart 3 — Android / iOS / Web / macOS / Windows / Linux |
| Quản lý trạng thái | flutter_riverpod 2 + riverpod_generator (codegen) |
| Cơ sở dữ liệu | Hive + hive_flutter (local, offline-first) |
| Âm thanh | just_audio (audio bit) · flutter_tts (đọc tiếng Việt fallback) |
| Nhắc lịch học | flutter_local_notifications |
| Hiệu ứng | lottie · confetti (ăn mừng khi trẻ hoàn thành session) |

## Cấu trúc mã nguồn

```
lib/
├── core/
│   ├── constants/        # AppColors, DomanConstants, RealmData (10 lĩnh vực)
│   ├── data/             # SeedDataService — nạp assets/data/starter_pack.json
│   ├── database/         # HiveSetup — đăng ký box + adapter
│   ├── providers/        # repository_providers.dart
│   └── theme/            # AppTheme
├── data/
│   ├── models/           # Bit, ChildProfile, IntelligenceProgram, SessionConfig, ChildBitProgress
│   └── repositories/     # BitRepository, ProfileRepository, ProgressRepository
├── domain/               # SessionEngine, BitLifecycleService, NotificationService, ValidationService
├── presentation/
│   └── screens/          # home/ (dashboard theo phase) · session/ (bit card + celebration overlay)
└── app.dart · main.dart  # Route '/' → Home, '/session' → Session
```

Vòng đời một Bit theo phương pháp Doman:
`🌱 newBit (≤10 lần xem) → 📖 learning (≤25) → 🎓 retiring → ✅ archived` — quản lý bởi `BitLifecycleService`.

## Chạy dự án

**Yêu cầu:** Flutter SDK ≥ 3.0.0 (không cần Node.js — README cũ hướng dẫn npm là sai, đã bỏ).

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # codegen riverpod/hive (xem kanban P0-1)
flutter run                                                # chọn thiết bị/device
```

> ⚠️ Hiện `assets/bits/` và `assets/audio/` đang rỗng nhưng vẫn được khai báo trong
> `pubspec.yaml` — có thể gây lỗi build. Cách xử lý tạm: tạo file giữ chỗ trong 2 thư mục đó,
> hoặc tạm bỏ 2 dòng assets tương ứng. Chi tiết: kanban P0-2.

## Kế hoạch & tiến độ

- **Kế hoạch chính thức: [docs/PRD_v4.md](docs/PRD_v4.md)** — PRD v4.0 **FINAL LOCK**
  (49 ACs + AC-P1, 12 quyết định D1–D12, timeline MVP 16-18 tuần, Doman-verified 98%)
- Bảng công việc theo dõi hằng ngày: **[kanban.md](kanban.md)** — đã ánh xạ todo sang AC của PRD
- Hồ sơ nguồn gốc & quy trình: [docs/idea_v1.md](docs/idea_v1.md) (ý tưởng ban đầu) ·
  [docs/handoff_protocol_v2.8.md](docs/handoff_protocol_v2.8.md) (giao thức review đa AI)
- Quản lý tiến độ qua **kanban.md + GitHub Issues**. *Phân định: MicroView = kiến thức đời sống;
  dự án **microgems** (repo riêng) = chuyên tu Phật giáo theo cùng phương thức Doman.*
