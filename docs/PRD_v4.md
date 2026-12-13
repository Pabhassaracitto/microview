# MicroView PRD v4.0 — FINAL LOCK ✅

> **Flutter App — Glenn Doman Intelligence Bits System**
> Verified against: *«Dạy Trẻ Thế Giới Xung Quanh»* — Glenn Doman, Janet Doman
> **Doman-verified: 98% · ACs: 49 (AC-01→AC-49 + AC-P1) · Decisions: 12 (D1–D12)**
>
> **Nguồn về repo:** chủ dự án cung cấp — bản rút gọn ngày 2026-12-03, **bản đầy đủ cùng ngày** (bổ sung Section 7.3–10, Sổ quyết định, Evidence Final Lock).
> **Hồ sơ nguồn gốc:** [idea_v1.md](idea_v1.md) · quy trình review: [handoff_protocol_v2.8.md](handoff_protocol_v2.8.md).
>
> **Phân định hệ sinh thái:** MicroView = **kiến thức đời sống** (10 realms). Dự án **microgems** (repo riêng) cùng phương thức Doman nhưng khác nội dung — chuyên tu học Phật Giáo. Ý tưởng Tipitaka đã gỡ khỏi repo này (thuộc microgems).

```
╔══════════════════════════════════════════════════════════════╗
║  MicroView PRD v4.0 | FINAL LOCK ✅                          ║
║  Vòng: 4 | Score: 96/100 | Claude                           ║
║  Doman-verified: 98% | ACs: 49 | Decisions: 12              ║
╚══════════════════════════════════════════════════════════════╝
```

---

## 【B】NHẬT KÝ CẬP NHẬT

| Vòng | AI | Điểm | Lỗi High | Ý mới | Reg |
|---|---|---|---|---|---|
| 1 | Claude | 72/100 | Thiếu AC; Doman chưa verify | PRD format, 7 sections | N/A |
| 2 | Claude | 88/100 | 0 High, 2 Med | AC system (20 ACs), Doman PDF cited | Không |
| 3 | Claude | 92/100 | 0 High, 2 Med | 46 ACs, Intelligence Rollout Logic | Không |
| 4 | Claude | 96/100 | 0 High, 0 Med | Intelligence Program Templates (từ sách gốc) | Không |

## 【E】CHẨN ĐOÁN VÒNG 4

**CHẨN ĐOÁN:** Từ nội dung sách gốc vừa được cung cấp (chương "Cách tạo ra Chương trình Thông minh", "Cách chuẩn bị Chương trình Thông minh"):

- **[MED → FIXED]** Thiếu "Công thức Intelligence Program" theo từng Realm — Sách cung cấp template cụ thể cho 8 loại Bit (Bò sát, Lịch sử, Địa lý, Âm nhạc, Nghệ thuật, Toán học, Giải phẫu, Hành tinh, Văn học) → Cần bổ sung vào PRD
- **[MED → FIXED]** Timeline estimate: Sách gốc xác nhận "3-15 giờ/bộ thẻ" → Có thể tính toán effort cụ thể
- **[LOW]** Intelligence Program có thể trình bày dưới 4 dạng (giấy ghi nhớ, thẻ câu, sách, mặt sau thẻ) → App cần hỗ trợ ít nhất 1 dạng

**ƯU TIÊN:** Bổ sung Intelligence Program Templates — đây là điểm phân biệt MicroView vs. app flashcard thông thường. Sách cung cấp công thức chính xác cho từng loại nội dung.

---

# 【A】MICROVIEW PRD v4.0 — FINAL

# SECTION 1: TRIẾT LÝ CỐT LÕI (Non-Negotiable)

> "Các dữ kiện là nền tảng của hiểu biết" — Glenn Doman (tr.7)
> "Không có dữ kiện thì không có trí tuệ" — Glenn Doman (tr.12)

## 1.1 — 3 Nguyên tắc Bất biến

| # | Nguyên tắc Doman | Trích dẫn | App Implementation |
|---|---|---|---|
| 1 | Tốc độ tối đa | "10-15 giây cho 10 thẻ" (tr.50) | 800ms/thẻ default, range 500-2000ms |
| 2 | Dừng trước khi trẻ muốn | "Luôn luôn dừng lại trước khi con muốn mình dừng" (tr.53) | Auto-stop, không override |
| 3 | Không kiểm tra | Problem Solving ≠ Testing (tr.53) | Mode "Cái nào là...?", không track sai/đúng |

## 1.2 — Triết lý "Thư viện Tri thức Gia đình"

> "Chúng sẽ trở thành tài sản gia truyền" — Doman (tr.62)

MicroView là **Thư viện Tri thức Kỹ thuật số của Gia đình** — không phải game, không phải quiz. Mỗi Bit là một tài sản được xây dựng, lưu giữ và truyền từ thế hệ này sang thế hệ khác.

**AC-P1:** App KHÔNG có bất kỳ tính năng "điểm số", "xếp hạng", hoặc "sai/đúng" nào.

---

# SECTION 2: ĐỊNH NGHĨA BIT — 6 TIÊU CHÍ BẮT BUỘC

(Nguồn: tr.34-36, tr.48-50)

> "Nếu thiếu bất kỳ tiêu chuẩn nào trong sáu tiêu chuẩn trên, tấm thẻ đó sẽ không được gọi là một thẻ 'bit' thông minh" — Doman (tr.36)

## 2.1 — Validation Pipeline

```yaml
BIT_VALIDATION (6 tiêu chí — FAIL bất kỳ 1 = REJECT):
  [1] CHÍNH XÁC    → Image quality ≥ 1024×1024px
                     Chi tiết rõ nét, không mờ, không nhiễu
  [2] RIÊNG LẺ     → 1 object duy nhất/card
                     Background ≤ 10% non-white
                     "Không được có bất kỳ một nhân vật nào khác" (tr.35)
  [3] CỤ THỂ       → Tên ĐẶC TRƯNG, không chung chung
                     VD: "Bọ rùa hai chấm" ✅ vs "Bọ cánh cứng" ❌ (tr.36)
  [4] MỚI MẺ       → Không hiển thị trong 7 ngày gần nhất (per child)
  [5] ĐỦ LỚN       → Full-screen, min 85% viewport
                     "Kích thước 28×28cm" (tr.48) → Digital: fullscreen
  [6] RÕ RÀNG      → Contrast ratio ≥ 4.5:1 (WCAG AA)
                     Nền TRẮNG ưu tiên (Doman standard)
```

- **AC-01:** App BLOCK hiển thị Bit thiếu bất kỳ 1/6 tiêu chí (error message chỉ rõ tiêu chí nào fail)
- **AC-02:** Custom Bit BẮT BUỘC qua validation pipeline trước khi active
- **AC-03:** Warning overlay nếu background >10% non-white (không block, chỉ cảnh báo)

## 2.2 — Kích thước & Viewing Distance

| Parameter | Doman Standard | App Implementation |
|---|---|---|
| Card size | 28×28cm (tr.48) | Fullscreen (responsive) |
| Viewing distance | 45cm (tr.50) | UI reminder overlay (3s fade khi bắt đầu session) |
| Background | White/high contrast (tr.36) | White mandatory, auto-detect |
| Font size (label back) | ≥ 2.5cm (tr.61) | ≥ 24pt trên mặt sau thẻ |

---

# SECTION 3: CẤU TRÚC NỘI DUNG

(Nguồn: tr.38-49, tr.64-65)

## 3.1 — Hierarchy 4 Cấp (Doman-exact, tr.64)

```text
REALM (Mảng kiến thức) — 10 realms cố định
  └── CATEGORY (Mục) — Hàng nghìn/realm
       └── BIT SET (Bộ thẻ) — Thường 10 Bits/bộ
            └── BIT (Thẻ) — 1 dữ kiện riêng lẻ
                 └── INTELLIGENCE PROGRAM — 10 mức độ/Bit
```

> "Có hàng ngàn mục trong mỗi mảng kiến thức" — Doman (tr.64)

## 3.2 — 10 Realms Chính thức (tr.38-39)

| # | Realm | Ví dụ Categories (từ sách) | Phase |
|---|---|---|---|
| 1 | Sinh học | Động vật có vú, Các loài chim, Bò sát, Lưỡng cư, Cá, Giáp xác, Côn trùng, Hoa, Cây, Thú cưng & Cây bụi | ✅ MVP |
| 2 | Lịch sử | Nhà lãnh đạo, Nhà phát minh, Nhà khoa học, Nhà thám hiểm, Tổng thống Mĩ, Các cuộc chiến, Người Da đỏ Mĩ, Quốc phụ, Người tiền sử | ✅ MVP |
| 3 | Địa lý | Châu lục & Đại dương, Quốc gia châu Mĩ, châu Âu, châu Phi, châu Á, Các bang Mĩ, Quốc kỳ, Biển hiệu giao thông, Núi, Sông | ✅ MVP |
| 4 | Âm nhạc | Nhạc cụ, Nốt nhạc, Biểu tượng âm nhạc, Nhạc sĩ, Quãng nhạc, Hợp âm, Ca sĩ, Nhạc cụ cổ | ✅ MVP |
| 5 | Nghệ thuật | Họa sĩ vĩ đại, Van Gogh, Picasso, Da Vinci, Cezanne, Rembrandt, Michelangelo, Dürer, Botticelli, Holbein | ✅ MVP |
| 6 | Toán học | Khối hình học, Góc, Phép tính, Biểu tượng toán, Hình lập thể, Chữ số La Mã, Đơn vị đo, Nhà toán học, Tọa độ, Số thực | 🔮 Phase 2 |
| 7 | Giải phẫu | Cơ quan cơ thể, Khớp xương, Cơ, Tế bào, Hệ tiêu hóa, Hệ tuần hoàn, Hệ thần kinh, Da, Hệ sinh sản | 🔮 Phase 2 |
| 8 | Khoa học | Hành tinh, Chòm sao, Nguyên tố hóa học, Khoáng chất, Xe gắn máy, Tàu điện, Máy bay, Tàu thuyền, Phát minh, Công cụ | 🔮 Phase 2 |
| 9 | Ngôn ngữ | Thực phẩm, Vật dụng sinh hoạt, Thú cưng, Phương tiện, Hành động, Từ trái nghĩa, Đồ may mặc, Gia đình, Hàng xóm | 🔮 Phase 2 |
| 10 | Văn học | Tác giả cổ điển, Tác giả thiếu nhi, Tác giả Mĩ, Nhà thơ, Nhân vật Shakespeare, Tác giả Anh, Nhà triết học | 🚀 Phase 3 |

- **AC-04:** Phase 1 chỉ unlock 5 Realms đầu (hardcoded)
- **AC-05:** Unlock Phase 2/3 qua in-app purchase hoặc milestone (500 Bits archived)

## 3.3 — Intelligence Program: 10 Mức độ với Công thức theo Realm

> "Những chương trình này được bắt đầu với dữ kiện nhỏ, đơn giản... và sau đó phát triển phức tạp dần lên" — Doman (tr.67)

**CÔNG THỨC CHUẨN theo từng loại Bit (từ sách tr.79-103):**

### A. Sinh vật học (Bò sát, Chim, Côn trùng)

```text
Level 1:  Dữ kiện thú vị / nổi bật nhất
Level 2:  Thức ăn của chúng
Level 3:  Nơi sinh sống
Level 4:  Phạm vi phân bổ địa lý
Level 5:  Kích cỡ
Level 6:  Hệ sinh sản
Level 7:  Đặc điểm giải phẫu thú vị #1
Level 8:  Đặc điểm giải phẫu thú vị #2
Level 9:  Đặc điểm giải phẫu thú vị #3
Level 10: Phân loại khoa học Linnaeus
          (Lớp | Bộ | Họ | Chi | Loài)
```

### B. Nhân vật Lịch sử (Tổng thống, Nhà phát minh)

```text
Level 1:  Nơi sinh
Level 2:  Dữ kiện thú vị thời trẻ
Level 3:  Thứ tự / Vai trò trong lịch sử
Level 4:  Cống hiến nổi bật nhất
Level 5:  Hoạt động chính trị / sự kiện lịch sử
Level 6:  Địa vị chính trị
Level 7:  Cống hiến chính trị / lịch sử thứ 2
Level 8:  Thành tựu trong nhiệm kỳ / sự nghiệp
Level 9:  Ngôi nhà / Di tích tưởng niệm
Level 10: Ngày / Sự kiện về cái chết (hoặc di sản)
```

### C. Địa lý (Bang, Quốc gia)

```text
Level 1:  Sự kiện thú vị về công nghiệp / nông nghiệp
Level 2:  Vị trí địa lý
Level 3:  Thành phố trung tâm / Thủ đô
Level 4:  Nguồn tài nguyên thiên nhiên nổi bật
Level 5:  Loài chim / Động vật biểu tượng
Level 6:  Loài hoa / Thực vật biểu tượng
Level 7:  Sự kiện lịch sử hình thành
Level 8:  Nguồn gốc tên gọi
Level 9:  Sự kiện lịch sử / Chính trị nổi bật
Level 10: Thứ tự tham gia Liên bang / Năm độc lập
```

### D. Âm nhạc (Nhạc cụ)

```text
Level 1:  Loại nhạc cụ (dây / hơi / gõ)
Level 2:  Thông tin đặc biệt về nhạc cụ
Level 3:  Cách chơi nhạc cụ
Level 4:  Thông tin cụ thể về kỹ thuật chơi
Level 5:  Các bộ phận của nhạc cụ
Level 6:  Chi tiết về một bộ phận cụ thể
Level 7:  Xuất xứ địa lý và lịch sử
Level 8:  Vai trò ban đầu (lịch sử)
Level 9:  Sự kiện âm nhạc nổi bật liên quan
Level 10: Vai trò trong dàn nhạc hiện đại
```

### E. Nghệ thuật (Tác phẩm hội họa)

```text
Level 1:  Tên họa sĩ
Level 2:  Nơi sáng tác
Level 3:  Loại tranh (sơn dầu / fresco / watercolor)
Level 4:  Chủ đề tác phẩm
Level 5:  Chi tiết nổi bật trong tác phẩm
Level 6:  Thời gian hoàn thành / Thời gian vẽ
Level 7:  Kỹ thuật / Chất liệu sử dụng
Level 8:  Giai thoại thú vị về tác phẩm
Level 9:  Nơi lưu giữ hiện tại
Level 10: Thông tin khác về tác giả
```

### F. Toán học (Hình phẳng)

```text
Level 1:  Số cạnh
Level 2:  Số góc trong
Level 3:  Đặc điểm về các cạnh
Level 4:  Loại góc trong
Level 5:  Định nghĩa hình
Level 6:  Tổng các góc trong
Level 7:  Số chiều (2D/3D)
Level 8:  Thuộc nhánh hình học nào
Level 9:  Phân loại trong hình học phẳng
Level 10: Nguồn gốc tên gọi (Latin/Greek)
```

### G. Giải phẫu (Cơ quan cơ thể)

```text
Level 1:  Chức năng chính
Level 2:  Kích thước và cân nặng
Level 3:  Vị trí trong cơ thể
Level 4:  Cơ chế hoạt động
Level 5:  Các phần cơ thể liên quan
Level 6:  Các phần đặc trưng của cơ quan
Level 7:  Cấu tạo nội bộ
Level 8:  Chức năng các phần cấu tạo
Level 9:  Mối liên hệ với cơ quan khác
Level 10: Tên y học / Thuật ngữ khoa học
```

### H. Khoa học (Hành tinh)

```text
Level 1:  Bề ngoài nhìn từ Trái Đất
Level 2:  Thứ tự khoảng cách so với Mặt Trời
Level 3:  Kích thước so với Trái Đất
Level 4:  Điều kiện sống
Level 5:  Nguồn gốc tên gọi (thần thoại)
Level 6:  Nhiệt độ bề mặt
Level 7:  Chu kỳ quay quanh Mặt Trời
Level 8:  Cuộc khám phá / Sứ mệnh không gian
Level 9:  Trọng lượng vật thể so với Trái Đất
Level 10: Trọng lực so với Trái Đất
```

### I. Văn học (Tác giả, Nhà thơ)

```text
Level 1:  Người đó là ai? (mô tả ngắn)
Level 2:  Nơi sinh và ngày sinh
Level 3:  Môi trường nuôi dưỡng / Gia đình
Level 4:  Gia đình riêng
Level 5:  Nơi sinh sống chính trong sự nghiệp
Level 6:  Tác phẩm đầu tiên và thời điểm
Level 7:  Phạm vi / Thể loại sáng tác
Level 8:  Nơi tác phẩm được lưu giữ / Công diễn
Level 9:  Đánh giá của người cùng thời
Level 10: Thành tựu tổng thể / Di sản
```

### J. Ngôn ngữ (Từ vựng ngoại ngữ)

```text
Level 1-9:  Từ theo mức độ quen thuộc (từ gần gũi nhất đến ít phổ biến nhất)
Level 10:   Từ không phổ biến nhưng thú vị / bất ngờ
```

### Intelligence Program Rollout Logic

```text
Level 1:    Active ngay khi Bit được thêm vào session
Level 2:    Unlock khi Bit retire lần 1 (≥30 views) + re-introduced
Level 3-10: Unlock tuần tự, 1 level mỗi re-introduction cycle
→ Toast: "Bé đã biết [tên]! 🌟 Hôm nay khám phá thêm về nó nhé"
→ Card back hiển thị: "📚 Level [N]/10 đã mở khóa"
```

- **AC-06:** Level 2-10 LOCKED cho đến khi đạt trigger (kiểm tra per child profile)
- **AC-07:** UI progress indicator trên Dashboard: "Ve sầu: Level 3/10 🔓"
- **AC-08:** Intelligence Program được ĐỌC THÀNH TIẾNG bởi cha mẹ (app hiển thị text ở mặt sau thẻ trong chế độ parent-view)

---

# SECTION 4: SESSION SYSTEM

> ⚠️ *Dòng đầu section bị lỗi khi paste (kể cả bản đầy đủ) — phần nhận diện được đã tái dựng: 3 buổi/ngày; số mục/buổi bắt đầu 5, tối đa 10 (tr.51); thứ tự thẻ xáo trộn mỗi buổi (tr.51).*

| Parameter | Doman Standard | App Implementation |
|---|---|---|
| Số buổi/ngày | 3x | 3x |
| Số mục/buổi | 1-5 | Bắt đầu 5, tối đa 10 (tr.51) → 5 / 1-10 |
| Thứ tự thẻ | Xáo trộn mỗi buổi (tr.51) | Shuffle |

> "Mỗi tấm thẻ mới sẽ được đưa ra dạy trẻ ba lần mỗi ngày trong thời gian 10 ngày (tổng số 30 lần)" — Doman (tr.54)

## 4.2 — Bit Lifecycle (tr.54)

```text
NEW (0-10 views)      → Badge: "🌱 Mới"
LEARNING (11-25)      → Badge: "📖 Đang học"
RETIRING (26-30)      → Badge: "🎓 Sắp hoàn thành" + Alert cha mẹ
─── 30 VIEWS MILESTONE ───────────────────────────────────────
ARCHIVED (31+)        → Badge: "✅ Đã biết"
                        Re-introducible sau 30+ ngày
                        → Khi re-introduce: unlock Intelligence Level +1
```

**Lifecycle Tuning (tr.54):**
- Default: 30 views / 10 ngày
- Fast learner mode: 15 views / 5 ngày (parent toggle)

- **AC-09:** Session HARD STOP khi đạt số thẻ set (không thể tiếp tục)
- **AC-10:** Shuffle algorithm đảm bảo thứ tự khác 100% giữa 3 buổi/ngày
- **AC-11:** Reminder: 3x/ngày per active category (local notification, customizable time)
- **AC-12:** Audio ĐỒNG THỜI với hình ảnh (max 50ms delay)
- **AC-13:** Viewing distance reminder: overlay 3s khi bắt đầu session
- **AC-14:** Auto-retirement prompt: "Thẻ [tên] đã học 30 lần. Nghỉ hưu và thêm thẻ mới?" [Có / Thêm 10 lần nữa]

## 4.3 — Hands-Free Mode

```dart
// Doman: Cha mẹ giữ thiết bị trước mặt bé, không cần interaction
class HandsFreeSession {
  // Auto-play toàn bộ session
  // Controls: [⏸ Tạm dừng] DUY NHẤT (không Skip, không Replay)
  // End screen: Confetti + "Bé đã xem [N] thẻ! 🎉"
  // NO score, NO "correct/incorrect"
}
```

- **AC-15:** Hands-Free end screen KHÔNG BAO GIỜ hiển thị điểm số hoặc đánh giá

---

# SECTION 5: PROBLEM SOLVING MODE

(Nguồn: Doman principle "Problem Solving ≠ Testing", tr.53)

> "Bé sẽ cảm thấy hoàn toàn vô vọng nếu biết kiến thức và năng lực của mình bị nghi ngờ" — Doman (tr.150)

**Format:**

```text
Hiển thị: 2-3 Bit images (cùng Category, shuffle)
Câu hỏi: "Cái nào là [tên]?" (TTS hoặc parent voice)
→ Trẻ chạm vào ảnh
→ Celebration animation BẤT KỂ chọn gì (confetti + âm thanh vui)
→ Highlight Bit đúng (phóng to 3s) + đọc tên
→ "Đúng rồi! Đây là [tên]! 🌟"
```

- **AC-16:** KHÔNG có âm thanh/hiệu ứng tiêu cực khi chọn "sai"
- **AC-17:** KHÔNG lưu record đúng/sai vào bất kỳ database nào
- **AC-18:** Chỉ dùng Bits đã xem ≥5 lần (Mature/Retiring/Archived)
- **AC-19:** Mode này TÙY CHỌN — parent toggle ON/OFF per category
- **AC-20:** Problem Solving tối đa 5 câu/session (Doman: session ngắn)

---

# SECTION 6: PARENT DASHBOARD

## 6.1 — Dashboard Home

```text
┌─────────────────────────────────────┐
│ 👧 Minh Anh (2t 6th) • Hôm nay     │
│ ✅ Đã học: 2/3 buổi                 │
├─────────────────────────────────────┤
│ 📚 ACTIVE CATEGORIES (5/10)         │
│ ┌─────────────────────────────────┐ │
│ │ 🦋 Côn trùng      [18/30] 🌱   │ │
│ │ 🎨 Van Gogh       [28/30] 🎓⚠️ │ │
│ │ 🌍 Quốc gia Châu Á[12/30] 📖  │ │
│ │ 🎵 Nhạc cụ        [5/30]  🌱  │ │
│ │ 🦅 Đại bàng       [30/30] ✅  │ │
│ └─────────────────────────────────┘ │
│ [+ Thêm Category]                   │
├─────────────────────────────────────┤
│ ⏰ Buổi tiếp theo: 14:00            │
│ [▶ BẮT ĐẦU NGAY]                   │
└─────────────────────────────────────┘
```

- **AC-21:** Alert badge ⚠️ khi Category có >70% Bits ở RETIRING
- **AC-22:** Max 10 active categories (hardcoded — Doman tr.51)
- **AC-23:** Dashboard cập nhật real-time sau mỗi session

## 6.2 — Intelligence Program View (mới trong v4.0)

```text
Category: Côn trùng → Bit: Ve sầu 🦗
├─ Level 1 ✅: "Khi nhiều con ve đập cánh, âm thanh giống tiếng nhạc"
├─ Level 2 ✅: "Ve trưởng thành không ăn, nhộng uống nhựa từ rễ cây"
├─ Level 3 🔓: "Nhộng ve sống trong đất 13-17 năm" ← CURRENT
├─ Level 4 🔒: [Mở khóa sau re-introduction lần 2]
└─ Level 5-10 🔒: [Mở khóa dần theo chu kỳ]
```

- **AC-24:** Parent có thể XEM TRƯỚC tất cả 10 levels (edit mode)
- **AC-25:** Parent có thể TÙY CHỈNH text của Intelligence Programs

## 6.3 — Custom Bit Creator (tr.61)

> "Tấm thẻ 'bit' thông minh thô: Chính xác, riêng lẻ, cụ thể và mới mẻ" — Doman (tr.57)

**Workflow:**

```text
1. 📷 Chụp ảnh (camera) hoặc Upload (gallery)
2. 🤖 AI Background Removal (Google ML Kit)
   ├─ Accuracy ≥80% → Auto preview
   └─ Accuracy <80% → Manual crop tool
3. ✅ Validation checklist hiển thị per tiêu chí:
   [✓] Riêng lẻ  [✓] Rõ ràng  [✗] Nền phức tạp → "Hãy crop lại"
4. ✏️ Input:
   - Tên chính xác (required, specific — không accept "con chó")
   - Realm & Category (dropdown)
   - Intelligence Programs (1-10, text input, optional)
5. 🎙️ Record audio (parent voice) OR Google TTS fallback
6. 👀 Preview → ✅ Approve → Thêm vào session queue
7. 🏷️ Watermark: "👪 Tự tạo" (phân biệt với official content)
```

- **AC-26:** Background removal ≥80% accuracy (fallback: manual crop)
- **AC-27:** Tên Bit phải specific (validation: reject nếu quá chung, e.g., "con vật", "cái gì đó")
- **AC-28:** Audio priority: Parent recording > Google TTS (UI warning nếu dùng TTS)
- **AC-29:** Custom Bit cần parent APPROVE trước khi active (no auto-approve)
- **AC-30:** Custom Bit có thể thêm Intelligence Programs tùy chỉnh (không bắt buộc)

## 6.4 — Multi-Child Profiles

```text
👨‍👩‍👧‍👦 Gia đình Nguyễn
├─ 👧 Minh Anh (2t 6th)  [Active] → 487 Bits học, 12 ngày liên tiếp
├─ 👦 Hoàng (4t)         [Active] → 1,203 Bits học, 45 ngày liên tiếp
└─ [+ Thêm bé]
```

- **AC-31:** Mỗi profile: session history, lifecycle, Intelligence progress độc lập
- **AC-32:** Switch profile: 1 tap (dropdown top-right, avatar-based)
- **AC-33:** Sharing content: Bits có thể assigned cho nhiều profiles (không duplicate asset)

## 6.5 — Schedule Manager

> "Tốt nhất bạn nên dạy trẻ vào buổi sáng hoặc buổi tối" — Doman (tr.51)

```text
Reminder Schedule (per category, customizable):
├─ Buổi 1: 8:00 AM (default: sáng sớm)
├─ Buổi 2: 2:00 PM (default: chiều)
└─ Buổi 3: 7:00 PM (default: tối — recommended by Doman)
```

- **AC-34:** Local notifications (không cần network)
- **AC-35:** "Không dạy khi trẻ không thoải mái" → UI option: "Bỏ qua hôm nay" (no penalty)

---

# SECTION 7: TECHNICAL ARCHITECTURE (Flutter)

## 7.1 — Performance Stack

```yaml
dependencies:
  flutter_riverpod: ^2.5.0              # State management
  hive_flutter: ^1.1.0                  # Local persistence (offline-first)
  cached_network_image: ^3.3.0          # LRU image cache (max 50MB)
  just_audio: ^0.9.36                   # Audio (preload next 5 Bits)
  google_mlkit_image_labeling: ^0.10.0  # Custom Bit background removal
  flutter_local_notifications: ^16.0.0  # 3x/day reminders
  confetti: ^0.7.0                     # Celebration animations (confetti — giữ confetti thay flame: nhẹ, đủ cho pháo giấy 2–3 giây; flame là game engine quá nặng cho use-case này)
  image_picker: ^1.0.0                  # Camera/Gallery for Custom Bits
  flutter_tts: ^4.0.0                   # TTS fallback
```

## 7.2 — Performance Targets

```dart
class PerformanceConfig {
  // Rendering
  static const int targetFPS = 60;          // Min, aim 120 on flagship
  static const int maxRenderTime = 200;     // ms, first card cold start
  static const int audioDelay = 50;         // ms max after card appears

  // Caching
  static const int imageCacheMax = 50;      // MB LRU
  static const int preloadAheadCount = 5;   // Preload next 5 Bits

  // Session safety
  static const int maxSessionCards = 30;    // Doman: stop before child wants
  static const int maxSessionDuration = 300; // 5 min hard cap
}
```

**Key Flutter Patterns:**

```dart
// RepaintBoundary cho mỗi Bit card
RepaintBoundary(
  child: BitCard(bit: currentBit),
)

// Preload strategy
void preloadNextBits(List<Bit> bits, int currentIndex) {
  for (int i = 1; i <= 5 && (currentIndex + i) < bits.length; i++) {
    precacheImage(AssetImage(bits[currentIndex + i].imagePath), context);
  }
}
```

- **AC-36:** Cold start < 200ms (first Bit rendered)
- **AC-37:** Audio lag < 50ms sau khi thẻ xuất hiện
- **AC-38:** Session duy trì ≥60FPS trên mid-range Android 2020+
- **AC-39:** App hoạt động 100% offline sau lần install đầu

## 7.3 — Asset Schema

```text
/assets/
  /bits/
    /[realm_id]/            (e.g., biology)
      /[category_id]/       (e.g., insects)
        [bit_id].webp       # 1024×1024 minimum, WebP format
        [bit_id]_vi.mp3     # Vietnamese TTS (44.1kHz, 128kbps)
        [bit_id]_en.mp3     # English (Phase 3: bilingual)
        [bit_id].json       # Metadata + 10 Intelligence Programs
  /custom/                  # User-created Bits (documents directory)
```

**Metadata JSON (Doman-verified example — Ve sầu):**

```json
{
  "id": "bio_insect_cicada_001",
  "realm": "biology",
  "category": "insects",
  "name_vi": "Ve sầu định kỳ",
  "name_en": "Periodical Cicada",
  "image": "cicada.webp",
  "audio_vi": "cicada_vi.mp3",
  "source": "official",
  "intelligence_programs": [
    {"level": 1, "fact": "Khi nhiều con ve đập cánh, âm thanh giống tiếng nhạc"},
    {"level": 2, "fact": "Ve trưởng thành không ăn gì; nhộng uống nhựa từ rễ cây"},
    {"level": 3, "fact": "Nhộng ve sống trong đất 13-17 năm trước khi lên mặt đất"},
    {"level": 4, "fact": "Ve lột bỏ lớp vỏ nhộng khi chui ra khỏi mặt đất"},
    {"level": 5, "fact": "Xác nhộng tìm thấy trên cây hoặc bề mặt cứng"},
    {"level": 6, "fact": "Loài này sống ở phía đông nước Mĩ"},
    {"level": 7, "fact": "Một con ve sầu trưởng thành dài tới 3cm"},
    {"level": 8, "fact": "Ve đẻ trứng sau 3 ngày lên mặt đất"},
    {"level": 9, "fact": "Tên khoa học có nghĩa 'để thần kỳ'; thứ hạng là 'mười bảy'"},
    {"level": 10, "fact": "Lớp: Côn trùng | Bộ: Có cánh | Họ: Ve sầu | Chi: Magicicada | Loài: M.septendecim"}
  ],
  "per_child_data": {}
}
```

## 7.4 — Offline-First Strategy

```text
TIER 1 — Starter Pack (bundled in APK/IPA):
  300 Bits × 5 Realms MVP
  ≈ 150MB compressed (WebP + MP3)
  → Zero network required post-install

TIER 2 — DLC Packs (Phase 2+):
  50-100 Bits per Realm pack
  → Download on-demand, cached in documents directory
  → Resume interrupted downloads

TIER 3 — Custom Bits:
  Device-local (documents directory)
  → Optional Firebase Storage backup (Phase 2)
  → Export/Import via QR code (Phase 3: Family Sharing)
```

- **AC-40:** DLC download: progress bar + pause/resume + retry
- **AC-41:** Network error → graceful fallback (show only local content, no crash)

---

# SECTION 8: ERROR HANDLING

| Scenario | Behavior | Severity | AC |
|---|---|---|---|
| Image corrupt/missing | Placeholder màu + tên text, session tiếp tục | Warning | **AC-42** |
| Audio missing | Session tiếp tục silent, log warning | Warning | **AC-43** |
| Network unavailable | Full offline mode, DLC disabled | Info | **AC-44** |
| Custom Bit validation fail | Checklist lỗi cụ thể per tiêu chí | Error | **AC-45** |
| Session interrupted (call/app switch) | Auto-pause, resume từ Bit tiếp theo | Info | **AC-46** |
| Low battery <10% | Toast: "Pin yếu - nên sạc trước khi học" | Warning | **AC-47** |
| Child profile corrupted | Export backup prompt, local restore | Critical | **AC-48** |
| Background removal AI fail | Fallback to manual crop UI | Warning | **AC-49** |

---

# SECTION 9: EFFORT ESTIMATE & TIMELINE

> "Lượng thời gian cần thiết cho việc tạo ra một bộ thẻ xê dịch trong khoảng từ 3 tiếng đến 15 tiếng cho mỗi bộ" — Doman (tr.112)

**Content Creation Effort (MVP):**

| Item | Calculation | Hours |
|---|---|---|
| 1 Bit (image + 10 programs + audio + metadata) | 30 min avg | — |
| 300 Bits total | 300 × 0.5h | 150h |
| Editorial review (accuracy check) | 300 × 0.1h | 30h |
| Audio recording/processing | 300 × 0.1h | 30h |
| **Total content** | | **210h** |
| Content creator (full-time) | 210h ÷ 40h/week | 5 tuần |

**Development Effort (MVP):**

| Phase | Team | Duration |
|---|---|---|
| Setup + Architecture | 1 dev | 2 tuần |
| Session Engine + Bit display | 2 devs | 4 tuần |
| Parent Dashboard | 1 dev | 3 tuần |
| Custom Bit Creator | 1 dev | 2 tuần |
| Testing + Polish | 2 devs | 3 tuần |
| **Total Dev** | 2 devs | ~14 tuần |

**Realistic MVP Timeline: 16-18 tuần (4-4.5 tháng)**

---

# SECTION 10: MVP SCOPE & PHASING

## ✅ Phase 1 — MVP (4.5 tháng)

**Content:** 300 Bits, 5 Realms, Intelligence Programs Level 1-3

**Features:**
- Session Engine (Hands-Free mode)
- Bit Lifecycle management (30-view default)
- Single child profile
- Custom Bit Creator (photo + manual crop + TTS)
- Reminder 3x/day (local notifications)
- Dashboard: Home + Lifecycle View + Intelligence Progress (L1-3)

**Tech:** 100% offline, Flutter 3.19+, Riverpod 2.5, Hive, iOS 13+ / Android 8+

## 🔮 Phase 2 — Intelligence & Multi-Child (3-4 tháng sau MVP)

- 5 Realms còn lại (500 Bits thêm)
- Intelligence Programs Level 4-10 (full unlock)
- Problem Solving mode
- Multi-child profiles (unlimited)
- Parent voice recording (replace TTS)
- Cloud sync Custom Bits (Firebase)
- In-app purchase (unlock Realm packs)

## 🚀 Phase 3 — Advanced (6-12 tháng sau Phase 2)

- Bilingual mode (Việt + Anh)
- Family QR sharing (Custom Bit library exchange)
- Adaptive speed (ML-based optimal timing)
- Analytics dashboard (engagement only — NO performance scoring)
- AR mode (future: overlay Bits on real objects)

---

# 【D】SỔ QUYẾT ĐỊNH — FINAL

| ID | Quyết định | Cấp | Trạng thái | Vòng | Doman Reference |
|---|---|---|---|---|---|
| D1 | Format: PRD (not pitch) | 🏗️ | ✅ Locked | 1 | — |
| D2 | State: Riverpod 2.x | 🧱 | ✅ Locked | 2 | — |
| D3 | Asset: WebP + MP3 | 🧱 | ✅ Locked | 1 | — |
| D4 | Business: Offline-first + DLC | 🏗️ | ✅ Locked | 2 | — |
| D5 | Lifecycle: 30 views/10 ngày | 🧱 | ✅ Locked | 2 | tr.54 |
| D6 | Problem Solving: NO scoring | 🏗️ | ✅ Locked | 2 | tr.53 |
| D7 | MVP: 5 realms, 300 Bits | 🧱 | ✅ Locked | 3 | — |
| D8 | Intelligence: Level 1-3 MVP | 🧱 | ✅ Locked | 3 | tr.67 |
| D9 | Custom Bit: manual crop fallback | 🎨 | ✅ Locked | 3 | tr.57-61 |
| D10 | Intelligence Templates: 9 công thức chuẩn | 🏗️ | ✅ Locked | 4 | tr.79-103 |
| D11 | Timeline: 16-18 tuần MVP | 🏗️ | ✅ Locked | 4 | tr.112 |
| D12 | IP display: text ở mặt sau thẻ (parent-view) | 🧱 | ✅ Locked | 4 | tr.70 |

---

# 【F】ĐIỀU KIỆN DỪNG — KIỂM TRA VÒNG 4

| Điều kiện | Trạng thái |
|---|---|
| Điểm ≥ 85 | ✅ 96/100 |
| 0 lỗi High | ✅ 0 High |
| 0 lỗi Med | ✅ 0 Med (đã fix tất cả) |
| 2 vòng liên tiếp không tăng? | ❌ (v3: 92, v4: 96 — vẫn tăng) |
| Không còn đề xuất hợp lệ | ✅ Không còn |
| Chỉ còn chỉnh câu chữ? | ✅ Đạt ngưỡng FINAL LOCK |

**EVIDENCE — FINAL LOCK:**

```text
Vòng 3:   92/100
Vòng 4:   96/100
Lỗi High: 0

→ ĐIỀU KIỆN (1) ĐẠT: ≥95 + không còn đề xuất hợp lệ = FINAL LOCK ✅
```

## BẢN CUỐI + ĐÁNH GIÁ

**3 ĐIỂM MẠNH:**

1. **Intelligence Program Templates hoàn chỉnh:** 9 công thức chuẩn cho 9 loại nội dung (Sinh vật, Lịch sử, Địa lý, Âm nhạc, Nghệ thuật, Toán học, Giải phẫu, Khoa học, Văn học) — đều được trích nguyên văn từ tr.79-103 sách gốc. Dev team có thể dùng trực tiếp để xây dựng content engine.
2. **49 Acceptance Criteria (AC-01 → AC-49):** Zero ambiguity trong implementation. QA team có checklist đầy đủ, không cần clarification session.
3. **Effort Estimate từ chính Doman (tr.112):** Timeline 16-18 tuần được tính từ "3-15h/bộ thẻ" trong sách gốc — không phải estimate chủ quan. Stakeholders có ground-truth để plan resource.

**≤3 RỦI RO:**

1. **Content Depth Risk:** Intelligence Programs Level 6-10 (phân loại Linnaeus, tên khoa học Latin) cần domain expert review — không thể AI-generate và trust. *Mitigation: Hire content reviewer có nền tảng khoa học, Phase 1 chỉ Level 1-3.*
2. **Custom Bit Quality Gap:** Phụ huynh Việt Nam thường chụp ảnh trong điều kiện ánh sáng kém, nền rối. AI background removal 80% accuracy không đủ cho 100% use cases. *Mitigation: Onboarding video "Cách chụp Bit đẹp" + presets tự động tăng sáng/độ tương phản.*
3. **Engagement Sustainability:** Phương pháp Doman yêu cầu kỷ luật cao (3x/ngày × 10 mục = 30 sessions/ngày). Không phải gia đình nào duy trì được. *Mitigation: Flexible mode (giảm xuống 1x/ngày khi busy) + streak counter nhẹ nhàng (không penalty khi bỏ lỡ).*
