# rmnd001 — PACK-1 · `RMND-001-PER-CATEGORY` (nhắc nhở per-category, PRD 6.5)

EM NHẬN RMND-001-PER-CATEGORY — nhánh arena/4da42de3-microview

## Khai báo & kiểm mã trùng (đã chạy trước khi nhận)

- `grep 'RMND-001-PER-CATEGORY' docs/project/AGENT-SYNC.md` → 🟡 mới phân công
  (chưa ai nhận, không có nhánh/commit nào mang mã này).
- `git log --oneline --all --grep='RMND-001-PER-CATEGORY'` → không có kết quả.
- Kết luận theo bảng quyết định MA-VIEC-KHOP-LENH.md: **việc còn trống → NHẬN**.
- Bước 0 đã khai báo nguyên văn ở dòng đầu file này.

## Trạng thái

🟡 mới nhận — chưa có commit

## Kế hoạch (theo TASK-PACKS PACK-1)

1. `ProfileRepository`: slot giờ riêng cho từng `activeCategoryId`
   (`reminder_slots_<categoryId>`, mặc định `[8,14,19]`) + getter/setter.
2. `NotificationService.scheduleRemindersPerCategory(Map<String,List<int>>)` —
   ID notification ổn định theo `(categoryId, slotIndex)`; giữ chữ ký cũ.
3. `ScheduleScreen`: mỗi danh mục một section chỉnh giờ (showTimePicker).
4. Unit test cho helper slot giờ mới.
5. CẦM sửa `main.dart` (cổng wire) — ghi phần "CẦN GATEWAY WIRE".

## Nhật ký

- (turn 1) Khai báo + đọc AGENT-SYNC + khung log.

## CẦN GATEWAY WIRE

(chưa có — sẽ ghi khi có code)
