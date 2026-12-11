# BÁO CÁO KIỂM DUYỆT 110 ẢNH TIER 2 — chuẩn "chỉ ảnh đẹp thôi" + đạo cụ v3

**Mã việc:** AUDIT-042-IMGQA · **Thư:** THƯ-42 · **Nhánh thợ:** `arena/gate-demo-microview` · **PR:** #91
**Ngày:** 2026-12-11 · **Phạm vi:** toàn bộ 110 webp trong `assets/tier2/bits/` (60 đợt PACK-9..14 + 50 đợt thư 3)
**Nguyên tắc tham chiếu:** quy tắc owner "CHỈ ẢNH ĐẸP THÔI", gate AC-03 (chủ thể ~60-65% khung, viền trắng rộng), nguyên tắc đạo cụ v3 (ảnh ↔ lời là một cặp gợi nhớ — `docs/project/agent-logs/his014.md`). **KHÔNG sửa ảnh, KHÔNG sửa JSON — chỉ đề nghị.**

## 1. Phương pháp

1. **Đo định lượng bằng PIL (one-off, không lưu scripts/):** kích thước, tỉ lệ trắng
   ở khung viền 12px, bbox chủ thể (pixel min(R,G,B) < 215 → bbox + chiều cao
   chủ thể %), độ sáng trung bình chủ thể (mean_L) + phương sai (std_L).
2. **Soi trực quan:** ghép 110 ảnh vào 6 contact sheet có nhãn id + % chủ thể,
   review từng ảnh theo chuẩn ảnh đẹp + đạo cụ v3 (khớp fact, đa dạng tư thế).
3. Nối ảnh ↔ tên bit qua `starter_pack.json` (220 bits / v16).

## 2. Thống kê tổng

| Chỉ số | Kết quả | Đánh giá |
|---|---|---|
| Kích thước 1024×1024 | **110/110 đạt** | ✅ tuyệt đối |
| Nền trắng ở khung viền 12px | **100% trung bình — 0 ảnh <75%** | ✅ tuyệt đối (khác PASS-validator thường thấy ~76-85%) |
| Chiều cao chủ thể ≥55% | 57/110 ảnh | ⚠️ 53 ảnh dưới chuẩn prompt 60-65% |
| Ảnh tối (mean_L < 120) | 47 ảnh | ℹ️ phần lớn là chủ thể màu đậm tự nhiên (gấu nâu, đại bàng, cờ đỏ…) — KHÔNG phải lỗi |
| Ảnh đẹp, sạch, không watermark/chữ | 110/110 | ✅ (không phát hiện chữ thường chèn trên ảnh) |

## 3. Phát hiện theo cụm (đã soi từng ảnh)

### 🔴 Mức CAO — 3 ảnh chủ thể gần như "vô hình" / quá nhỏ để nhận diện ở cỡ thẻ thật

| Ảnh | % chủ thể | Vấn đề | Đề nghị |
|---|---|---|---|
| `nat_wea_milky_way_001` | 29% | Dải tím mỏng trên nền trắng — không gợi được "Dải Ngân Hà"; flat-icon quá trừu tượng | Re-render: bầu trời sao thật (đêm, ánh sáng dịu, vẫn nền trắng khung viền) |
| `bio_insect_caterpillar_001` | 26% | Chỉ là dải tròn xanh — không rõ là con gì | Re-render: sâu bướm to chiếm ~60%, có tua/mắt giả đặc trưng |
| `nat_wea_fog_001` | 29% | Cụm mây nhỏ không gợi "sương mù" (sương cần lớp phủ/trắng nhạt) | Re-render: cảnh cây/hình mờ trong sương, chủ thể to hơn |

### 🟠 Mức TRUNG BÌNH — cụm CỜ QUỐC GIA: 10/10 ảnh chỉ 24-48% khung

Cờ vẽ **đúng thiết kế** (Nepal không chữ nhật vẫn chuẩn, Myanmar/Malaysia/Sri
Lanka chi tiết nhận ra được) nhưng **viền trắng quá rộng — cờ chiếm chỉ ~25-30%
khung**. Ở cỡ thẻ session thật (điện thoại), Bangladesh (đỏ lá + đĩa đỏ) và
Myanmar (vàng-xanh-đỏ + sao) sẽ khó phân biệt nhau cho trẻ mới nhìn.
**Đề nghị:** re-render cả cụm 10 cờ với cờ chiếm **55-60% chiều cao khung**
(cờ là hình chữ nhật phẳng — dễ scale, không đụng "chủ thể 60-65%" như đối tượng
có chân/tứ diện). Việc này khớp đợt mở rộng châu Âu (GEO-030) đang chạy —
prompt pack châu Âu nên chỉ định rõ để không lặp lỗi.

### 🟠 Mức TRUNG BÌNH — lệch phong cách giữa các cụm (phát hiện quan trọng nhất)

Hệ thống 110 ảnh hiện có **3 phong cách trộn lẫn**:

| Cụm | Phong cách | Đánh giá |
|---|---|---|
| Động vật có vú, xe cộ, chim, nghề nghiệp (3D) | Hoạt hình/3D dễ thương | Đẹp, nhất quán trong cụm, đa dạng tư thế ✅ |
| Côn trùng, trái cây | **Bán-thật chân thật** (kiểu ảnh mẫu vật/ảnh sản phẩm) | Đẹp — trái cây photoreal 60-62% là **mẫu chuẩn đúng nhất hệ thống** |
| Thời tiết, cờ | Flat-icon/emoji đơn giản | Sạch nhưng nhạt, nhiều ảnh <40% khung |

Trẻ lướt session liên tục sẽ gặp 3 "ngôn ngữ hình" khác nhau. **Không phải lỗi
cần rework khẩn cấp** — nhưng là vấn đề nhất quán cần **chính sách phong cách
thống nhất theo loại nội dung** (xem §5). Đề nghị cụ thể:
- Giữ bán-thật cho côn trùng + trái cây (đang đẹp, đúng chuẩn "thật nơi có thật").
- Hoạt hình dễ thương giữ cho nhóm đã làm tốt (đv có vú, xe, chim, nghề).
- Flat-icon thời tiết/cờ: nâng dần lên minh họa đầy hơn + chủ thể to hơn.

### 🟡 Mức NHẸ — ghi nhận, không cần sửa

- **Tranh hội họa (10 ảnh):** vẽ dạng **khung tranh treo tường** — chủ thể trong
  khung chỉ 41-61%. Đây là đạo cụ ĐÚNG bản chất (tranh = vật có khung), khung
  vẽ đẹp (The Kiss, Rousseau, Sower…) → chấp nhận, KHÔNG coi là lỗi AC-03.
- `mus_instrument_accordion_001` 38% — vẫn nhận ra được, hơi nhỏ.
- `tra_veh_bus_001` 35% — xe buýt có trẻ bên trong cửa sổ, dễ thương, chấp nhận.
- `mus_instrument_danbau_001`: hình dạng cần đối chiếu thật — đàn bầu thật có
  vòi bơ gió + thanh chỉnh âm; ảnh vẽ thân dài đơn giản. NHẸ (nhạc cụ VN khó),
  đề nghị nhìn lại khi có dịp.
- **Nhân vật lịch sử VN (10 ảnh): đạo cụ v3 ĐẠT SÁCH LÝ** — mỗi người có đạo cụ
  riêng khớp fact: An Dương Vương+thành Cổ Loa, Đinh Bộ Lĩnh+cờ+trâu, Lạc Long
  Quân+rồng, Lê Thánh Tông+bia, Nguyễn Du+sách, Phan Đình Phùng+giáo+cờ, Trần
  Nhân Tông+sen, Trần Quốc Toản+nắm cam cháy, Yết Kiêu+sóng. 57-60% chuẩn.
- **Nghề nghiệp:** đa dạng giới tự nhiên (4 nữ/6 nam xen kẽ), đạo cụ nghề đúng
  (famer nón lá VN, doctor ống nghe, engineer bản đồ) — 64-65% chuẩn.

## 4. Kết luận

110/110 ảnh đạt chuẩn KỸ THUẬT tuyệt đối (kích thước + nền trắng viền — nỗ lực
cả đợt thợ + cổng đệm trắng). Vấn đề còn lại là 1 cụm CAO (3 ảnh vô hình), 1 cụm
cờ quá nhỏ, và câu hỏi phong cách thống nhất. **Không ảnh nào cần xóa.**

## 5. Đề nghị cho cổng/owner (không tự làm)

1. **Chính sách phong cách theo loại nội dung** (thảo luận owner 2026-12-11):
   "thật nơi có thật — dễ thương nơi trừu tượng": ảnh thật/bán-thật cho động
   vật–trái cây–xe cộ–cờ–công trình–vũ trụ; hoạt hình minh họa cho cổ tích,
   nhân vật lịch sử, khái niệm. Trái cây đợt thư 3 là mẫu chuẩn áp dụng.
2. **THƯ re-render nhỏ (đề nghị 12 ảnh):** 3 ảnh CAO + 10 cờ (trừ Nepal nếu
   giữ nguyên) — ưu tiên sau khi các PR đang mở (#83..#90) hết hàng.
3. **Prompt các pack châu Âu/công trình (GEO-030/GEO-035 đang chạy):** bổ sung
   yêu cầu "chủ đề chiếm 55-60% khung" cho cờ/công trình dạng phẳng — ghi chú
   cho cổng khi nghiệm thu.
4. Cập nhật `validate_flashcards.py` ngưỡng trong tương lai (việc cổng —
   scripts/ là nam châm): tách ngưỡng "đối tượng có thân" (60-65%) và "đối tượng
   phẳng (cờ/công trình)" (55-60%).

---
*Báo cáo tạo bằng one-off PIL + contact sheet 6 tờ (110 ảnh soi trực quan);
metrics lưu `/tmp/audit42/metrics.json` (không commit — dữ liệu nháp).*
