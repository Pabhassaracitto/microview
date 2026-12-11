EM NHẬN SLOT-044-PERCAT — nhánh arena/bd984c67-microview

## Thiết kế
- `ReminderPerCategoryService.planDay` nhận Bit, SessionConfig và giờ; chỉ chọn category có Bit thuộc `bitIds` trong config cùng category. SessionConfig hiện không có `cardDisplay` chọn category: không nhầm tốc độ hiển thị với bộ lọc; cần cổng xác nhận nguồn cấu hình khi tích hợp.
- Thứ tự ưu tiên: chưa nhắc, rồi nhắc lâu nhất; hòa theo ID. Ba buổi tối đa, thứ tự giờ chuẩn hóa bằng helper hiện có. Ví dụ ngày đầu:

| Giờ | Category |
|---|---|
| 08:00 | a |
| 14:00 | b |
| 19:00 | a |

- Lập kế hoạch không ghi Hive; `recordReminded` lưu milliseconds UTC trong settings khi có bằng chứng đã nhắc, không ghi lùi. Không đánh dấu khi chỉ mới đặt hoặc hủy notification. Caller cần tuần tự hóa các lần ghi đồng thời.
- Gateway cần quyết định cách xác nhận thông báo đã hiển thị và lên lịch lại để luân chuyển qua ngày. `NotificationService` hiện đặt notification lặp hằng ngày và đã hỗ trợ ba slot riêng mỗi danh mục; không thể tự luân chuyển lịch đã đặt khi app không chạy. Chưa nối service vào app, chưa thay đổi hành vi thông báo hiện tại.

## Kiểm tra
- `git diff --check`: pass tại máy.
- Flutter/Dart SDK không có trong môi trường; chưa chạy được test/analyze tại máy. CI PR sẽ kiểm tra; không khẳng định xanh khi chưa có kết quả.
