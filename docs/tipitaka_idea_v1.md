# Ý tưởng: Học Tam Tạng Kinh Điển Theravada theo phương pháp Doman (V1)

> **Trạng thái:** 📝 **V1 — nội dung 【A】 chờ vòng lặp tinh hoa** (chưa qua vòng review nào theo [handoff_protocol_v2.8.md](handoff_protocol_v2.8.md): NHẬT KÝ trống, chưa chấm điểm TC1-TC5).
>
> **Nguồn:** chủ dự án cung cấp 2026-12-03 — hội thoại với Gemini/NotebookLM, khởi phát từ tinh hoa Vòng 4 của [PRD v4.0](PRD_v4.md) (cấu trúc Intelligence Program 10 mức).
>
> **Câu hỏi mở (chờ chủ dự án):** (1) ý tưởng này thuộc project **microgems** hay là module/phái sinh của MicroView? (2) có trùng lặp chủ đề với các project hiện có trên Linear (PaliNeti — dịch nội dung Theravāda; VDP — app Vi Diệu Pháp/Abhidhamma) hay không?

---

## 1. Cấu trúc Hierarchy (Phân cấp Tri thức)

Học Tam Tạng theo phong cách MicroView, tổ chức theo hệ thống 4 cấp của Glenn Doman:

```text
REALM (Mảng kiến thức): Tam Tạng Kinh Điển (Tipitaka)
  └── CATEGORY (Mục): 3 nhánh chính
        ├── Kinh Tạng (Sutta Pitaka) — các bài giảng của Đức Phật
        ├── Luật Tạng (Vinaya Pitaka) — quy tắc đạo đức và kỷ luật
        └── Luận Tạng (Abhidhamma Pitaka) — phân tích triết học/tâm lý học
            └── SET (Bộ): Kinh Tạng chia theo Nikāya
                  (Trường Bộ, Trung Bộ, Tương Ưng, Tăng Chi, Tiểu Bộ)
                  └── BIT: một bài kinh cụ thể (vd. Kinh Chuyển Pháp Luân)
                       hoặc một khái niệm cụ thể (vd. Tâm sở Biến hành)
```

## 2. Công thức Intelligence Program cho Kinh Điển (Sutta)

Mỗi Bit (một bài Kinh) có 10 mức độ thông tin tăng dần:

| Mức | Nội dung | Ví dụ |
|---|---|---|
| 1 | Tên | Tên bài Kinh (Tiếng Việt và Pali) |
| 2 | Địa điểm | Nơi Đức Phật thuyết giảng (vd. Vườn Lộc Uyển) |
| 3 | Đối tượng | Người nghe chính (vd. Năm anh em Kiều Trần Như) |
| 4 | Chủ đề cốt lõi | Nội dung chính (vd. Tứ Diệu Đế) |
| 5 | Hình ảnh ẩn dụ | Ví dụ so sánh nổi tiếng (vd. Bánh xe pháp) |
| 6 | Số lượng | Các liệt kê số học (vd. Bát Chánh Đạo) |
| 7 | Bối cảnh lịch sử | Lý do/sự kiện dẫn đến việc thuyết kinh |
| 8 | Mối liên hệ | Liên quan bài kinh khác trong cùng bộ |
| 9 | Từ vựng Pali | Giải nghĩa 1-2 từ khóa quan trọng |
| 10 | Phân loại | Vị trí chính xác trong Tam Tạng (bộ, phẩm, số thứ tự) |

## 3. Mẫu hoàn chỉnh: 10 Mức độ cho Kinh Mangala

*(Hierarchy: Mảng = Phật giáo Theravada · Mục = Kinh Tạng · Bộ = Kinh Tập Sutta Nipāta · Bit = Kinh Mangala)*

1. **Tên gọi:** Kinh Mangala Sutta là bài kinh về 38 điềm lành (hạnh phúc) tối thượng trong cuộc sống.
2. **Địa điểm:** Đức Phật thuyết tại Tu viện Kỳ Viên (Jetavana), vườn của ông Cấp Cô Độc ở thành Xá-vệ.
3. **Bối cảnh:** Một vị Thiên nhân (Deva) với hào quang rực rỡ xuất hiện đêm khuya hỏi Đức Phật về điềm lành.
4. **Nhóm hạnh phúc 1:** Ba điềm lành đầu: Không thân cận kẻ ngu, thân cận bậc trí, đảnh lễ người đáng lễ.
5. **Trú xứ:** Sống trong môi trường thuận lợi và đã tạo phước lành trong quá khứ.
6. **Kỹ năng:** Đa văn, tinh thông nghề nghiệp, nắm vững kỷ luật, khéo léo trong lời nói.
7. **Gia đình:** Hiếu thảo với cha mẹ, yêu thương gia đình, làm công việc không gây hại.
8. **Từ vựng Pali:** "Mangala" = điềm lành, hạnh phúc, sự thịnh vượng.
9. **Phân loại:** Nằm trong Kinh Tập (Sutta Nipāta); cũng có trong tập Tiểu Tụng (Khuddakapāṭha) thuộc Tiểu Bộ Kinh.
10. **Kết luận:** Đức Phật dạy ai thực hành 38 điềm lành này sẽ không bị thất bại, luôn được an lạc ở mọi nơi.

## 4. Phương thức "Chinh phục" (Quy trình học)

- **Tốc độ input:** mỗi thẻ Bit (hình minh họa bài kinh + tên kinh) xuất hiện < 1 giây.
- **Tần suất:** 3 lần/ngày, mỗi buổi vài giây — luôn giữ cảm giác "thèm khát" kiến thức.
- **Lifecycle:** xem một mức độ trong 5-10 ngày (3 lần/ngày) → nghỉ hưu → chuyển mức độ kế tiếp.
- **Problem Solving:** không kiểm tra áp lực — hỏi *"Kinh nào nói về Tứ Diệu Đế?"* kèm 2 lựa chọn.

## 5. Ý tưởng cho từng Tạng

- **Kinh Tạng:** tập trung câu chuyện + lời dạy đạo đức (Bit = bài Kinh).
- **Luật Tạng:** tập trung quy tắc ứng xử (Bit = từng giới luật cụ thể); Intelligence Program giải thích lý do ra đời của luật đó.
- **Luận Tạng:** tập trung thực thể pháp (Bit = Tâm, Tâm sở, Sắc pháp) — phần khó nhất, nhưng nếu chia nhỏ thành Bit chính xác/riêng lẻ/cụ thể thì não bộ hấp thụ tự nhiên.

## 6. Triển khai trên app (theo PRD v4.0)

- Render thẻ 800ms mặc định; audio chuẩn cho từng mức độ.
- Problem Solving: *"Kinh nào dạy về 38 điềm lành?"* → chọn thẻ Kinh Mangala.

---

> **Kết luận (bản gốc):** cách tiếp cận này không chỉ giúp ghi nhớ tên gọi mà xây dựng "Thư viện Tri thức Phật giáo" trong não bộ — học bằng cách liên tục nạp dữ kiện mới, chính xác và nhất quán, không "nhai đi nhai lại".

---

## Ghi chú lưu trữ (không thuộc bản gốc)

- Ba câu hỏi Gemini để mở cuối hội thoại, chưa trả lời: soạn IP cho khái niệm Luận Tạng (Tâm/Sắc pháp); cách áp dụng 10 mức cho Luật Tạng; thiết lập Problem Solving cho Luận Tạng.
- Nội dung mang tính **kiến thức tôn giáo** — nếu triển khai thật, cần kiểm chứng giáo lý (doctrinal review) trước khi đưa vào app, tương tự quy trình đang dùng cho các project PaliNeti/VDP trên Linear.
