# RELEASE QA CHECKLIST — MicroView

> Checklist QA thủ công **dùng lại cho mọi release** (web + Android APK).
> Mục tiêu: xác nhận các luồng chính chạy đúng trước khi công bố bản phát hành.
> Nguồn tham chiếu: `docs/PRD_v4.md` (ACs) và `kanban.md`. Checklist này bổ sung cho CI (`flutter analyze` + `flutter test`), không thay thế CI.

## Cách dùng

- Chạy checklist này trước mỗi bản phát hành (deploy web GitHub Pages hoặc phát hành APK).
- Đánh dấu `[x]` = đạt, `[ ]` = chưa kiểm / chưa đạt. Ghi chú ngắn ở cột **Ghi chú / Bằng chứng**.
- Nếu có mục FAIL: ghi rõ bước tái hiện + thiết bị + kết quả thực tế, mở issue/PR fix rồi kiểm lại mục đó.
- Mục không áp dụng cho bản phát hành đó: ghi `N/A` ở cột ghi chú (không xoá dòng) để giữ lịch sử so sánh giữa các bản.
- Không tự điền "đạt" khi chưa chạy thật trên thiết bị.

## Thông tin bản phát hành (điền mỗi lần chạy)

| Trường | Giá trị |
|---|---|
| Phiên bản | `vX.Y.Z` (build: `...`) |
| Commit / tag | `...` |
| Ngày kiểm | `YYYY-MM-DD` |
| Người kiểm | `...` |
| Thiết bị web | (trình duyệt + OS, vd: Firefox Android xxx / Chrome desktop) |
| Thiết bị Android | (model + Android version) |
| Kết quả tổng | `PASS / FAIL / BLOCKED` |

**Link tham chiếu bản hiện tại (v0.1.0):**
- Web (GitHub Pages): https://pabhassaracitto.github.io/microview/
- APK Android (release): https://github.com/Pabhassaracitto/microview/releases/tag/v0.1.0 (`MicroView-v0.1.0.apk`, ~54MB, universal)

---

## A. Web (GitHub Pages)

Phạm vi: chạy trên trình duyệt (ưu tiên Firefox Android vì là mục tiêu thực tế; kiểm thêm Chrome desktop nếu có).

| # | Hạng mục | Bước kiểm | Kỳ vọng | Kết quả | Ghi chú / Bằng chứng |
|---|---|---|---|---|---|
| A1 | Tải app lần đầu | Mở URL web trên trình duyệt sạch (ẩn danh / xoá site data). | App tải được, không màn hình trắng/lỗi console chặn dùng. | [ ] |  |
| A2 | Tạo hồ sơ lần đầu | Ở lần chạy đầu, tạo hồ sơ trẻ (nhập tên, xác nhận). | Hồ sơ được tạo và trở thành hồ sơ đang hoạt động; vào được màn chính. (P1-8 / AC-31) | [ ] |  |
| A3 | Session chạy đúng tốc độ mặc định | Bắt đầu một session học. Đếm nhịp hiển thị thẻ (hoặc quan sát cảm giác). | Mỗi thẻ hiển thị ~800ms mặc định; tốc độ nằm trong range cho phép 500–2000ms (không quá nhanh/khựng). (Doman 1.1, AC-09/10) | [ ] |  |
| A4 | Thứ tự thẻ xáo trộn | Chạy 2 buổi/session liên tiếp cùng bộ thẻ. | Thứ tự thẻ không giống hệt nhau giữa các lần (shuffle). (AC-10) | [ ] |  |
| A5 | Audio MP3 phát được trên Firefox Android | Trên Firefox Android, mở session có bit có audio MP3 ghi sẵn; bật âm lượng thiết bị. | Nghe được âm thanh tên/facts của thẻ (MP3). Không bị im lặng. (P1-6 / AC-12) | [ ] |  |
| A6 | Ảnh TIER 2 on-demand tải được | Mở một bit thuộc TIER 2 (bit có ảnh HD on-demand, không bundle). | Ảnh HD tải và hiển thị được khi có mạng. | [ ] |  |
| A7 | Ảnh TIER 2 cache + offline hiển thị placeholder | Sau khi đã xem bit TIER 2 (A6), tắt mạng / bật chế độ máy bay rồi mở lại bit đó (hoặc bit TIER 2 khác chưa cache). | Bit đã cache: hiển thị lại được. Bit chưa cache khi offline: hiện placeholder emoji (không crash, không treo). (AC-42) | [ ] |  |
| A8 | Nhắc nhở per-category — chỉnh giờ riêng | Vào màn Lịch nhắc (Schedule). Chỉnh giờ nhắc cho từng danh mục (category) riêng. Lưu rồi mở lại màn. | Mỗi danh mục có bộ giờ riêng (mặc định 3 slot, ví dụ 08:00/14:00/19:00); đổi giờ category A không làm đổi category B; giá trị giữ sau khi mở lại. (P1-9 / AC-11) | [ ] |  |
| A9 | Màn Intelligence — xem | Mở màn Chương trình thông minh (biểu tượng 🎓). Chọn một danh mục có bit. | Hiển thị được Level hiện tại (x/10), progress/đếm lượt xem theo bit. (AC-24) | [ ] |  |
| A10 | Màn Intelligence — chỉnh level | Trong màn Intelligence, chỉnh Level của một bit (thay đổi giá trị), quay lại / mở lại. | Level mới được lưu và hiển thị đúng sau khi mở lại; không crash. (AC-25) | [ ] |  |

**Ghi chú web:** kiểm A5 bắt buộc trên Firefox Android (mục tiêu thực tế đã nêu: Firefox Android chạy tốt với MP3 ghi sẵn). Nếu kiểm trên Chrome desktop, ghi rõ ở cột ghi chú nhưng không dùng để thay thế A5.

---

## B. Android APK

Phạm vi: cài từ file APK release, kiểm first-run và hoạt động offline cho nội dung TIER 1.

| # | Hạng mục | Bước kiểm | Kỳ vọng | Kết quả | Ghi chú / Bằng chứng |
|---|---|---|---|---|---|
| B1 | Cài được từ APK | Tải `MicroView-v0.1.0.apk` từ trang release, cho phép cài từ nguồn không xác định (theo máy), cài đặt. | Cài đặt thành công, có icon app, mở được. (xem hướng dẫn: `docs/project/HUONG-DAN-CAI-DAT-APK.md`) | [ ] |  |
| B2 | First-run tạo hồ sơ | Mở app lần đầu (data sạch). Tạo hồ sơ trẻ. | Vào được màn chính, hồ sơ hoạt động; không crash. (P1-8) | [ ] |  |
| B3 | Chế độ máy bay — 110 bits TIER 1 offline hoàn toàn | Bật máy bay (tắt Wi-Fi + dữ liệu). Mở app, vào danh mục TIER 1 (nội dung gói sẵn trong app), chạy session. | 110 bits TIER 1 chạy offline hoàn toàn: ảnh hiển thị, session chạy hết, audio phát được (MP3 ghi sẵn trong bundle). Không cần mạng. (P1-6 / AC-12) | [ ] |  |
| B4 | TIER 2 cần mạng | (Có thể kiểm ngay sau B3 hoặc ở lần có mạng.) Khi offline/máy bay, mở bit TIER 2 chưa cache. Khi có mạng, mở lại bit đó. | Offline: không crash, hiện placeholder emoji cho ảnh HD chưa cache. Có mạng: ảnh TIER 2 tải và hiển thị. (AC-42) | [ ] |  |
| B5 | Không hồi quy crash cơ bản | Duyệt qua các màn chính: Home, chọn danh mục, Session, Lịch nhắc, Intelligence. | Không crash / không kẹt cứng UI. | [ ] |  |

**Ghi chú Android:** APK v0.1.0 ký debug key — nếu cài đè lên bản ký khác sẽ lỗi chữ ký; cần gỡ bản cũ rồi cài lại (xem `HUONG-DAN-CAI-DAT-APK.md`). Ghi rõ model/máy và phiên bản Android khi báo lỗi.

---

## C. Khung "Kết quả QA v0.1.0" (điền sau test thật)

> **Chỉ là khung ghi nhận.** Owner/cổng điền sau khi test thật trên thiết bị.
> **KHÔNG tự điền kết quả trong PR này.**

### C1. Thông tin lần chạy QA v0.1.0

| Trường | Giá trị (owner/cổng điền) |
|---|---|
| Phiên bản | v0.1.0 |
| Commit / tag kiểm |  |
| Ngày kiểm |  |
| Người kiểm |  |
| Thiết bị web (trình duyệt + OS) |  |
| Thiết bị Android (model + Android) |  |
| Kết quả tổng | `PASS / FAIL / BLOCKED` (chưa điền) |

### C2. Bảng kết quả chi tiết — v0.1.0

| ID | Hạng mục | Kết quả (PASS/FAIL/N/A) | Ghi chú / Bằng chứng |
|---|---|---|---|
| A1 | Web — tải app lần đầu | [ ] Chưa kiểm |  |
| A2 | Web — tạo hồ sơ lần đầu | [ ] Chưa kiểm |  |
| A3 | Web — session 800ms/thẻ (range 500–2000) | [ ] Chưa kiểm |  |
| A4 | Web — shuffle thứ tự thẻ | [ ] Chưa kiểm |  |
| A5 | Web — audio MP3 phát được trên Firefox Android | [ ] Chưa kiểm |  |
| A6 | Web — ảnh TIER 2 on-demand tải được | [ ] Chưa kiểm |  |
| A7 | Web — TIER 2 offline → placeholder emoji | [ ] Chưa kiểm |  |
| A8 | Web — nhắc per-category chỉnh giờ riêng | [ ] Chưa kiểm |  |
| A9 | Web — màn Intelligence xem level | [ ] Chưa kiểm |  |
| A10 | Web — màn Intelligence chỉnh level | [ ] Chưa kiểm |  |
| B1 | Android — cài được từ APK | [ ] Chưa kiểm |  |
| B2 | Android — first-run tạo hồ sơ | [ ] Chưa kiểm |  |
| B3 | Android — máy bay: 110 bits TIER 1 offline hoàn toàn (session + audio) | [ ] Chưa kiểm |  |
| B4 | Android — TIER 2 cần mạng (offline placeholder / online tải được) | [ ] Chưa kiểm |  |
| B5 | Android — không crash màn chính | [ ] Chưa kiểm |  |

### C3. Lỗi phát hiện (nếu có)

| # | ID mục | Mức độ (blocker/major/minor) | Mô tả ngắn | Bước tái hiện | Trạng thái |
|---|---|---|---|---|---|
|  |  |  |  |  |  |

### C4. Quyết định phát hành

- [ ] Đủ điều kiện phát hành (owner/cổng xác nhận)
- [ ] Chưa đủ điều kiện — cần fix (liệt kê ở C3)

*Người ký xác nhận:* ____________________  *Ngày:* ____________________
