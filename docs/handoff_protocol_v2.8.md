# Giao thức Handoff Đa AI — v2.8 FINAL

> **Bản chất:** khuôn mẫu quy trình chủ dự án dùng để chấm điểm và chắt lọc tài liệu qua nhiều vòng AI (đã tạo ra nhật ký 4 vòng review trong [PRD_v4.md](PRD_v4.md)). Lưu vào repo để mọi vòng review sau dùng chung một khuôn, nhật ký nằm cùng chỗ với tài liệu được review.
>
> **Trạng thái áp dụng cho PRD v4.0:** theo điều kiện dừng 【F】, PRD đã đạt ngưỡng **Final Lock** — Vòng 4: 96/100, 0 lỗi High (≥95 + không còn đề xuất hợp lệ). Không cần vòng tiếp theo trừ khi tài liệu thay đổi.
>
> **Ghi chú:** bản gốc là khung ASCII với các ô ký tự; transcribe giữ nguyên từng trường dưới đây.

---

## 【0】MỤC TIÊU & RÀNG BUỘC

- **Mục tiêu (1 câu):** *(điền khi khởi động một vòng)*
- **Loại:** [Prompt/Bài viết/Kế hoạch/Spec/SOP/Khác]
- **TC4/TC5/Audience:** [AI tự điền nếu trống từ vòng 3]
- **Ràng buộc:** *(điền khi khởi động)*
- **Ngưỡng đánh giá:**
  - ≥85 = Usable
  - ≥90 (2 vòng liên tiếp) = Stable
  - ≥95 + không còn đề xuất hợp lệ = Final Lock

## 【A】NỘI DUNG CẦN CHẮT LỌC

[Dán nội dung thực tế vào đây]

## 【B】NHẬT KÝ (5 vòng gần nhất)

| Vòng | AI | Điểm | Lỗi High | Ý mới | Reg |
|---|---|---|---|---|---|
| | | | | | |

*(Nhật ký áp dụng cho MicroView PRD: xem bảng ở đầu [PRD_v4.md](PRD_v4.md).)*

## 【C】ĐIỂM CHẤT LƯỢNG (1=Tệ → 5=Xuất sắc)

| Tiêu chí | Trọng số | Điểm |
|---|---|---|
| TC1 — Đúng mục tiêu | 30 | [ ] |
| TC2 — Rõ ràng | 25 | [ ] |
| TC3 — Súc tích | 20 | [ ] |
| TC4 — [Tùy chỉnh] | 15 | [ ] |
| TC5 — [Tùy chỉnh] | 10 | [ ] |
| **Tổng** | | __/100 |

## 【D】SỔ QUYẾT ĐỊNH (🏗️Kiến trúc | 🧱Cấu trúc | 🎨Bề mặt)

| ID | Quyết định | Cấp | Trạng thái | Vòng |
|---|---|---|---|---|
| | | | | |

## 【E】NHIỆM VỤ (Core Rule: Tác động lớn > Số lượng thay đổi)

1. **CHẨN ĐOÁN:** 0–3 lỗi (High/Med/Low). Không bịa.
2. **ƯU TIÊN:** 1 lỗi đòn bẩy cao nhất + giải thích.
3. **CHẮT LỌC:** 10–20% nếu hợp lý. Không thì nói rõ.
4. **BỔ SUNG:** 0–1 ý tưởng. Chỉ khi thực sự cần.
5. **HỒI QUY:** FAIL → quay B3 tối đa 1 lần.
6. **CẬP NHẬT:** Viết 【A】, cập nhật B,C,D, tăng version.

⚠️ **MODE PROD:** Không sửa cấu trúc 【E】trừ lỗi High.

## 【F】ĐIỀU KIỆN DỪNG

Dừng khi đủ 1 trong 4:

1. Điểm ≥85 + không lỗi High
2. 2 vòng liên tiếp không tăng điểm
3. Không còn đề xuất hợp lệ
4. Chỉ còn chỉnh câu chữ

Khi dừng, bắt buộc xuất **Evidence:**

```text
Vòng n-1: __/100
Vòng n:   __/100
Lỗi High: __
```

Sau đó xuất: **Bản cuối + 3 điểm mạnh + ≤3 rủi ro.**

## 【G】THEO DÕI

```text
Vòng: __  | Điểm: __/100
Độ dài: V1:__ → Vn:___
Mode: DEV / PROD
```

---

*Giao thức v2.8 FINAL · Ổn định từ: GPT-5.2 · Đóng bởi: Claude (theo ghi chú của chủ dự án trong bản gốc).*
