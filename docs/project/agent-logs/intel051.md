EM NHẬN INTE-051-EDITLEVELS — nhánh arena/00bb79d0-microview

# Log thợ — THƯ-51 / PACK-51: AC-25 phụ huynh sửa nội dung Intelligence levels

- **Mã việc:** `INTE-051-EDITLEVELS`
- **Thư:** THƯ-51 (đợt thư 5 — xuất 2026-12-11) — 📬 CHỜ NHẬN trên MAILBOX (kiểm qua API remote, ref=main)
- **Nhánh:** `arena/00bb79d0-microview` (cắt từ `origin/arena/f249f525-microview`, rebase lên cổng @ `5ffd787` khi PR đang mở) · PR nháp #109 vào `arena/f249f525-microview`
- **Kiểm 3 lớp chống trùng (2026-12-11):** (1) MAILBOX remote ref=main: THƯ-51 = 📬 CHỜ NHẬN, không nhánh/PR nào ghi nhận mã; (2) `gh pr list --state all --search 'INTE-051-EDITLEVELS'` = rỗng; (3) `git log --oneline --all --grep='INTE-051-EDITLEVELS'` = rỗng. Dòng AGENT-SYNC = 📬 ⇒ NHẬN.
- **Ghi chú quy trình:** nhận thư bằng khai báo thủ công (bước 3 MAILBOX), KHÔNG chạy `tool/mv_thu.py --commit` vì công cụ đó tự sửa MAILBOX/AGENT-SYNC/kanban — file mà agent phụ không được sửa.

## Việc sẽ làm (đúng prompt PACK-51 — CHỈ TẠO FILE MỚI)

1. `lib/domain/intelligence_edit_service.dart` (FILE MỚI): ghi fact từng level vào Hive `bitsBox` an toàn — dựng lại Bit với mọi field giữ nguyên, chỉ thay `fact` của level được sửa; không migration, giữ typeId/adapters.
2. `lib/presentation/screens/intelligence/intelligence_edit_sheet.dart` (FILE MỚI): bottom sheet liệt kê level 1–10 của một Bit, TextField cho từng fact, nút Lưu; fact rỗng ⇒ không cho lưu.
3. `test/intelligence_edit_service_test.dart` + `test/intelligence_edit_sheet_test.dart` (FILE MỚI): sửa fact → lưu → đọc lại đúng; fact các level khác không đổi; fact rỗng bị chặn.
4. KHÔNG đụng `IntelligenceScreen` hiện có, pubspec, workflows, kanban, AGENT-SYNC, MAILBOX, TASK-PACKS, log thợ khác.

## CẦN GATEWAY (việc cổng — thợ KHÔNG tự làm)

- Chèn nút ✏️ vào `IntelligenceScreen` mở sheet (file nam châm).

## Tiến độ

- [x] Bước 0 khai báo danh tính + khung log (commit đầu tiên, PR nháp)
- [x] Code service (`lib/domain/intelligence_edit_service.dart`) + sheet (`intelligence_edit_sheet.dart`) + 2 file test (FILE MỚI, không đụng file hiện có)
- [ ] CI analyze + test xanh → log chốt
- CI (run `48816848198`, head `18f2185`): analyze báo 1 lỗi ở `session_screen.dart` (`Bit.image` không tồn tại) — KHÔNG thuộc file của thợ; test đỏ `bit_lifecycle`, `tier2_prefetch`, `widget_test`/`session_screen_test` [E] cũng đã đỏ sẵn trên cổng `5ffd787`. Guard [6] đỏ trên cổng: `hom021.md`, `pre025.md`, `pst024.md` khai nhánh chưa được gạch trong AGENT-SYNC (lỗi ở tool/ma_viec_guard.py: quét mọi log thay vì log của PR). Thợ đã sửa layout sheet (ListView shrinkWrap → SingleChildScrollView) sau test đỏ `intelligence_edit_sheet_test`.
- Kiểm tra cục bộ: sandbox không có Flutter/Dart SDK và không tải được SDK nên không chạy được `flutter analyze` / `flutter test` tại chỗ; sẽ dựa vào CI.
