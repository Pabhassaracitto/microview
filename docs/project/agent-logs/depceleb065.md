EM NHẬN DEP-065-CELEB — nhánh arena/5ce4f2dd-microview

# THƯ-65 · PACK-65 — Quyết định dep celebration: flame vs confetti (PRD 7.1)

🟡 mới nhận — chưa có commit (khai báo giữ chỗ, đang làm việc).

## Việc

So sánh flame vs confetti cho use-case celebration pháo giấy 2–3 giây khi bé
hoàn thành session (trẻ 1–6 tuổi, web + Android), QUYẾT 1 phương án, áp quyết
định (giữ confetti ⇒ sửa PRD 7.1; chọn flame ⇒ thêm dep + thay code), và viết
báo cáo `docs/project/dep-celebration-decision.md` (≤80 dòng).

## Hiện trạng đã đọc

- PRD 7.1 chỉ định `flame: ^1.10.0`; repo dùng `confetti ^0.7.0` + `lottie ^3.1.0`.
- Code dùng confetti thật tại `problem_solving_celebration.dart` (2 ConfettiWidget);
  `lottie` có trong pubspec nhưng chưa dùng trong `lib/`.

## Trạng thái

- [x] Giữ chỗ qua `mv_thu.py MV65 --nhanh arena/5ce4f2dd-microview` (3 file điều phối).
- [ ] So sánh + quyết định + áp dụng + báo cáo.
- [ ] CI xanh trên PR.

## CẦN GATEWAY

Cổng cập nhật kanban (card Dep celebration + bảng đối chiếu PRD) theo quyết định — thợ không đụng kanban.md ngoài giữ chỗ.
