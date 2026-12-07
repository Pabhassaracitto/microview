# MicroView — Ý tưởng ban đầu (V1)

> **Trạng thái:** ⚠️ **Đã bị thay thế bởi [PRD v4.0](PRD_v4.md)** — giữ làm hồ sơ nguồn gốc dự án.
>
> **Nguồn:** chủ dự án cung cấp 2026-12-03 (bản paste từ một vòng hội thoại AI ban đầu, không có ngày trong bản gốc). Không có mốc thời gian gốc — đánh dấu theo ngày nhận vào repo.
>
> **Giá trị còn lại:** phát biểu triết lý (có thể dùng cho landing/marketing), và mốc tiến hóa V1 → PRD v4.0. Kiểm tra đối chiếu 2026-12-03: **không có mâu thuẫn** giữa V1 và PRD v4.0 — mọi con số (60-120 FPS, ≥10 Bit/Category, retirement 15-30 views) đều thống nhất.

---

## Triết lý cốt lõi của MicroView: "Dữ kiện là nền tảng của trí tuệ"

Theo Glenn Doman, trí thông minh không chỉ là bẩm sinh mà là kết quả của việc tư duy dựa trên các dữ kiện được cung cấp. App MicroView sẽ không đóng vai trò là một trò chơi giải trí thông thường, mà là một **"Thư viện Tri thức Gia đình" kỹ thuật số**.

## Các tính năng chính dựa trên hệ thống "Bit thông minh"

Glenn Doman định nghĩa một "Bit thông minh" phải đảm bảo 6 tiêu chí: chính xác, riêng lẻ, cụ thể, mới mẻ, đủ lớn và rõ ràng. MicroView sẽ hiện thực hóa điều này qua:

### Chế độ Flashcard Tốc độ cao (High-Speed Bit Mode)

- **Tốc độ:** Flutter cho phép render 60-120 FPS, cực kỳ phù hợp để hiển thị thẻ trong 1 giây hoặc ít hơn. Tốc độ nhanh giúp kích thích thị giác và ngăn ngừa sự nhàm chán.
- **Hình ảnh:** Mỗi Bit chỉ hiển thị duy nhất một vật thể trên nền trắng sạch để tránh xao nhãng.
- **Âm thanh:** Tích hợp giọng đọc bản xứ to, rõ ràng, đầy nhiệt huyết.

### Cấu trúc phân loại tri thức (Intelligence Categories)

App sẽ tổ chức theo **10 mảng kiến thức chính**: Sinh học, Lịch sử, Địa lý, Âm nhạc, Nghệ thuật, Toán học, Giải phẫu, Khoa học, Ngôn ngữ và Văn học. Mỗi mảng chia thành các Mục (Category), mỗi Mục có ít nhất 10 Thẻ Bit.

### Độ lớn thông tin (Levels of Fact)

Mỗi Bit không chỉ là một hình ảnh mà còn có **10 mức độ thông tin (Chương trình thông minh)** đi kèm, từ đơn giản đến phức tạp (như phân loại khoa học).

### Hệ thống "Giải quyết vấn đề" (Problem Solving — Không phải kiểm tra)

Thay vì hỏi "Đây là cái gì?" (hình thức kiểm tra gây áp lực), app sẽ đưa ra 2-3 lựa chọn và hỏi "Cái nào là...?" để trẻ chọn. Điều này tôn trọng lòng tự trọng của trẻ và biến việc học thành trò chơi khám phá.

## Tối ưu hóa cho Hệ thần kinh và Trí nhớ

Dựa trên nguyên tắc **"Chức năng quyết định cấu trúc"**, MicroView sẽ:

- **Kích thích Thị giác & Thính giác:** Việc xem thẻ Bit giúp phát triển các đường dẫn thần kinh thị giác và thính giác, làm não bộ "vạm vỡ" hơn giống như tập luyện cơ bắp.
- **Tần suất và Thời lượng:** App sẽ có lịch trình nhắc nhở cha mẹ thực hiện các buổi học ngắn (vài phút), 3 lần mỗi ngày cho mỗi bộ thẻ.
- **Nguyên tắc "Dừng lại trước khi trẻ muốn dừng":** App sẽ tự động ngắt buổi học sau một số lượng thẻ nhất định để duy trì sự thèm khát kiến thức của trẻ.

## Giao diện người dùng (UI/UX) cho "Phụ huynh chuyên nghiệp"

Vì người sử dụng trực tiếp để dạy trẻ là cha mẹ, giao diện MicroView cần:

- **Dashboard quản lý:** Theo dõi "vòng đời" của từng thẻ Bit (loại bỏ thẻ cũ sau 15-30 lần xem và thêm thẻ mới hàng ngày).
- **Thư viện tùy biến:** Cho phép cha mẹ tự tạo Bit mới từ ảnh chụp thực tế (như các loài hoa trong vườn, thành viên gia đình) đảm bảo tính thân thuộc.
- **Chế độ rảnh tay:** Tự động chạy thẻ với tốc độ cài đặt trước để cha mẹ chỉ việc giữ thiết bị trước mặt trẻ.

## Gợi ý kỹ thuật với Flutter

- **Performance:** Sử dụng `RepaintBoundary` để tối ưu hóa việc hiển thị hình ảnh chất lượng cao ở tốc độ nhanh.
- **State Management:** Dùng Provider hoặc Riverpod để quản lý trạng thái học tập của từng trẻ trong gia đình.
- **Asset Management:** Tối ưu hóa dung lượng ảnh nhưng vẫn giữ độ sắc nét (Clear) theo đúng yêu cầu của Doman.

---

> MicroView sẽ không chỉ là một ứng dụng, mà là một công cụ để cha mẹ trao cho trẻ **"đặc quyền được thông minh"** và mở ra cánh cửa bách khoa tri thức cho tương lai của bé.
