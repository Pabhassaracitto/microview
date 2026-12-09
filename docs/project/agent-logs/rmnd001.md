# rmnd001 — PACK-1 · `RMND-001-PER-CATEGORY` (nhắc nhở per-category, PRD 6.5)

EM NHẬN RMND-001-PER-CATEGORY — nhánh arena/4da42de3-microview

## Khai báo & kiểm mã trùng (đã chạy trước khi nhận)

- `grep 'RMND-001-PER-CATEGORY' docs/project/AGENT-SYNC.md` → 🟡 mới phân công
  (chưa ai nhận, chưa có nhánh/commit nào mang mã này).
- `git log --oneline --all --grep='RMND-001-PER-CATEGORY'` → không có kết quả.
- Kết luận theo bảng quyết định MA-VIEC-KHOP-LENH.md: **việc còn trống → NHẬN**.
- Bước 0 đã khai báo nguyên văn ở dòng đầu file này.

## Trạng thái

✅ đã push — CI xanh trên nhánh `arena/4da42de3-microview`

## Commit đã push

| SHA | Nội dung |
|---|---|
| `fa68ac8` | `RMND-001-PER-CATEGORY: khai báo + slot giờ nhắc riêng từng danh mục` |
| `033cf0b` | `RMND-001-PER-CATEGORY: log — CI xanh + phần CẦN GATEWAY WIRE (main.dart)` |
| (mới) | `RMND-001-PER-CATEGORY: giữ đúng ngữ nghĩa chữ ký cũ scheduleReminders (rỗng = không đặt buổi)` — `normalizeReminderSlots(..., fallbackToDefault: false)` cho API toàn cục, tiêu đề thông báo bản toàn cục giữ nguyên câu cũ |

- CI: 🟢 analyze + test xanh trên commit code cuối `199db7e` (run `48369726897`) và
  trên cả commit chỉ-sửa-log `c03f036` (run `48370072532`). Các commit sau đó chỉ
  sửa file log này, không đụng code.
  (ma_viec_guard + validate JSON + validate_flashcards + dart analyze + flutter test)
- PR vào nhánh cổng `arena/f249f525-microview`.

## Đã làm (theo PACK-1)

1. **`lib/domain/reminder_slot_helper.dart` (mới)** — helper THUẦN, test được
   không cần Hive/plugin:
   - `reminderSlotsKey(categoryId)` → `reminder_slots_<categoryId>`
   - `normalizeReminderSlots(raw, {fallbackToDefault = true})` → chỉ giờ 0..23,
     bỏ trùng, sort, tối đa 3; rỗng/rác → mặc định `[8,14,19]` (không bao giờ
     trả rỗng ⇒ bật nhắc mà im lặng là bug khó hiểu với user). Với
     `fallbackToDefault: false` → rỗng trả rỗng, dùng cho API toàn cục cũ để
     `scheduleReminders([])` vẫn đúng nghĩa "không đặt buổi nào" như bản trước.
   - `stableHash` + `reminderNotificationId(categoryId, slotIndex)` — ID ỔN ĐỊNH
     theo cặp, miền `1_000_000..1_999_999` tách khỏi miền ID toàn cục cũ
     (0..999_999) để giai đoạn chuyển tiếp không hủy nhầm thông báo.
2. **`ProfileRepository`** — thêm (giữ nguyên `getReminderSlots`/`setReminderSlots`
   cũ cho tương thích):
   - `getReminderSlotsForCategory(categoryId)` / `setReminderSlotsForCategory`
   - `getReminderSlotsByCategory()` (theo `activeCategoryIds`, map rỗng nếu chưa
     có hồ sơ active) / `setReminderSlotsByCategory(map)`
   - **Migration mềm:** danh mục chưa có slot riêng → kế thừa slot toàn cục
     `reminder_slots` (nếu user đã tùy chỉnh ở bản trước) → không mất cấu hình.
3. **`NotificationService`**
   - `scheduleRemindersPerCategory(Map<String,List<int>> slotsByCategory, {categoryLabels})`
     — cancelAll rồi đặt lại toàn bộ theo danh mục, ID theo (categoryId, slotIndex).
   - `scheduleReminders(List<int>)` giữ NGUYÊN chữ ký, giờ dùng chung
     `_scheduleOne` (tách phần zonedSchedule lặp hằng ngày).
4. **`ScheduleScreen`** — mỗi danh mục active 1 section (tên danh mục qua
   `kCategoryLabels`), 3 dòng 🌅/☀️/🌙 + giờ, tap → `showTimePicker` chỉnh giờ
   của đúng danh mục đó; giữ UI style cũ (card trắng, xanh 4CAF50), giữ banner
   web + switch bật/tắt + "Bỏ qua hôm nay"; danh mục rỗng → card hướng dẫn.
5. **`HomeNotifier.addCategory`** — sau khi thêm danh mục, đặt lại nhắc bằng
   `scheduleRemindersPerCategory` (trước đây gọi bản toàn cục: sẽ cancelAll và
   ghi đè 3 giờ dùng chung ⇒ xoá mất giờ riêng vừa chỉnh).
6. **`test/reminder_slots_test.dart` (mới)** — 12 test:
   - helper: mặc định, chuẩn hóa (sort/khử trùng/loại giờ sai/trần 3), khóa Hive,
     ID ổn định + miền riêng, nội dung thông báo.
   - repository (Hive tạm như `widget_test.dart`): mặc định từng danh mục, sửa
     danh mục này không ảnh hưởng danh mục khác, chuẩn hóa khi ghi, kế thừa slot
     toàn cục cũ, map theo active categories, chưa có hồ sơ active → rỗng,
     ghi nhiều danh mục một lượt.

## CẦN GATEWAY WIRE (cổng làm khi hợp nhất — em KHÔNG sửa main.dart)

`lib/main.dart` dòng ~83 vẫn gọi bản toàn cục:

```dart
await NotificationService.scheduleReminders(profileRepo.getReminderSlots());
```

Đổi thành (đặt nhắc per-category khi bootstrap):

```dart
await NotificationService.scheduleRemindersPerCategory(
  profileRepo.getReminderSlotsByCategory(),
  categoryLabels: kCategoryLabels, // import screens/home/category_labels.dart
);
```

Lý do: bootstrap là nơi DUY NHẤT còn đặt lại nhắc toàn cục — nếu để nguyên thì
mỗi lần mở app sẽ `cancelAll` và thay bằng 3 giờ dùng chung, xoá mất giờ riêng
từng danh mục (ScheduleScreen + addCategory đã chuyển sang per-category).

Ghi chú thêm cho cổng:
- Không cần bump `pubspec.yaml`, không đổi asset, không đụng `starter_pack.json`.
- `kanban.md`: xoá ghi chú "MVP slot giờ toàn cục — deviation PRD" ở dòng P1-9 /
  đánh dấu P1-9 phần 2 xong (chỉ cổng được sửa).
- Gợi ý gộp thông báo: nếu user bật 6 danh mục × 3 buổi = 18 notification/ngày.
  PRD 6.5 hiện cho phép (mỗi danh mục 3 buổi); nếu owner thấy nhiễu, bước sau có
  thể gộp 1 thông báo/danh mục — em KHÔNG tự quyết.
