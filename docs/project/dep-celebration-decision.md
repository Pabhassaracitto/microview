# Quyết định dep celebration — flame vs confetti (THƯ-65 · DEP-065-CELEB)

Ngày: 2026-12-13 · Thư: THƯ-65 (PACK-65) · Nhánh: `arena/5ce4f2dd-microview`

## Bối cảnh

PRD 7.1 chỉ định `flame: ^1.10.0` cho celebration, nhưng repo đang dùng
`confetti ^0.7.0` + `lottie ^3.1.0` (pubspec.yaml). Code celebration thật
(`problem_solving_celebration.dart`) dùng `ConfettiWidget` (900/1200 ms,
16/24 hạt); `lottie` chưa dùng trong `lib/`. Kanban chờ quyết định trước P1-3.

Use-case chốt: pháo giấy 2–3 giây khi bé hoàn thành session, trẻ 1–6 tuổi,
web + Android.

## So sánh

| Tiêu chí | `flame` (FlameEngine) | `confetti` |
|---|---|---|
| Kích thước build | Game engine đầy đủ — kéo `flame_engine` + deps truyền dẫn, bundle phình đáng kể | Widget thuần Dart, rất nhẹ — tăng bundle không đáng kể |
| API mức cao | `FlameGame` + components + game loop — phải dựng game widget, quản lý lifecycle game | `ConfettiWidget` + `ConfettiController(duration).play()` — ~5 dòng, đã tích hợp |
| Mức phù hợp | Quá khổ cho pháo giấy 2–3 giây — dùng game engine cho 1 hiệu ứng | Đúng khổ: pháo giấy 2–3 giây, 16/24 hạt như code hiện tại |
| Rủi ro maintain | Major version thường breaking, API game-oriented, khó đoán | API tối thiểu, ổn định; code hiện tại đã chạy + có test |

## Quyết định: GIỮ `confetti`

Lý do: use-case chỉ là pháo giấy 2–3 giây cho trẻ 1–6 tuổi trên web + Android —
`flame` là game engine quá nặng (build size, lifecycle game, breaking changes)
cho 1 hiệu ứng; `confetti` nhẹ, đúng khổ, đã tích hợp và có test.

## Thay đổi đã làm

- `docs/PRD_v4.md` mục 7.1: `flame: ^1.10.0` → `confetti: ^0.7.0` + lý do 1 dòng.
- Không đụng `pubspec.yaml`, không đụng code celebration (giữ nguyên confetti).
- Báo cáo này + log `docs/project/agent-logs/depceleb065.md`.

## Ghi chú ngoài phạm vi (cổng quyết)

- `lottie ^3.1.0` có trong pubspec nhưng chưa dùng trong `lib/` — đề xuất cổng
  dọn ở thư sau (thư này không đụng pubspec).
- Cổng cập nhật kanban (card Dep celebration + bảng đối chiếu PRD) theo quyết định.
