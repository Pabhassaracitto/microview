EM NHẬN DEP-065-CELEB — nhánh arena/5ce4f2dd-microview

# THƯ-65 · PACK-65 — Quyết định dep celebration: flame vs confetti (PRD 7.1)

✅ đã push — PR #134 · CI 🟢 analyze + test (run 49097931691).

## Việc

So sánh flame vs confetti cho use-case celebration pháo giấy 2–3 giây khi bé
hoàn thành session (trẻ 1–6 tuổi, web + Android), QUYẾT 1 phương án, áp quyết
định, và viết báo cáo `docs/project/dep-celebration-decision.md` (≤80 dòng).

## Hiện trạng đã đọc

- PRD 7.1 chỉ định `flame: ^1.10.0`; repo dùng `confetti ^0.7.0` + `lottie ^3.1.0`.
- Code dùng confetti thật tại `problem_solving_celebration.dart` (2 ConfettiWidget,
  900/1200 ms, 16/24 hạt); `lottie` có trong pubspec nhưng chưa dùng trong `lib/`.
- `CelebrationOverlay` (session) chỉ emoji, không dùng confetti/lottie.

## Quyết định: GIỮ `confetti`

| Tiêu chí | flame | confetti |
|---|---|---|
| Build size | Game engine đầy đủ, kéo deps truyền dẫn | Widget thuần Dart, rất nhẹ |
| API | FlameGame + game loop, quản lý lifecycle | ConfettiWidget + Controller, ~5 dòng |
| Phù hợp | Quá khổ cho pháo giấy 2–3 giây | Đúng khổ, đã tích hợp + có test |
| Maintain | Major thường breaking | API tối thiểu, ổn định |

Lý do: pháo giấy 2–3 giây cho trẻ 1–6 tuổi (web + Android) không cần game engine;
confetti nhẹ, đúng khổ, đã chạy + có test.

## Đã làm

- `docs/PRD_v4.md` mục 7.1: `flame: ^1.10.0` → `confetti: ^0.7.0` + lý do 1 dòng
  (thư duy nhất được sửa PRD).
- `docs/project/dep-celebration-decision.md` (40 dòng): bảng so sánh + quyết định
  + thay đổi.
- Không đụng pubspec/code celebration (giữ confetti nguyên trạng).

## Kiểm tra cục bộ

- `python3 tool/test_ma_viec_guard.py` + `tool/test_mv_thu.py`: PASS (xem CI).
- Không chạy Flutter analyze/test cục bộ (không có SDK) — CI trên PR #134:
  🟢 analyze + 🟢 test (run 49097931691).

## CẦN GATEWAY

- Cổng cập nhật kanban (card Dep celebration + bảng đối chiếu PRD) theo quyết định.
- `lottie` chưa dùng trong `lib/` — đề xuất dọn ở thư sau (ngoài phạm vi thư này).
