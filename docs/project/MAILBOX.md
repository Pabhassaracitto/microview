<!-- MAILBOX: type=NOI-BO | repo=Pabhassaracitto/microview | pham-vi=giao-viec-trong-du-an | thu=THƯ-NN | ma-viec=PACK-* | moi-nhat-tren-cung | chi-cong-duoc-sua -->

# 📮 MAILBOX — Hòm thư NỘI BỘ nhận việc (agent mới đọc file này ĐẦU TIÊN)

> ⚠️ **Có 2 hòm thư — đừng đọc nhầm.** File này = hòm NỘI BỘ (giao việc trong
> dự án MicroView, mã thư `THƯ-NN`, mã việc `PACK-*`). Hòm ĐA DỰ ÁN (trao đổi
> giữa các HUB, mã `HUB-THƯ-NN` / `SKILL-*`) nằm ở `docs/hub/HUB-MAILBOX.md`.
> Sai hòm ⇒ dừng, mở đúng hòm theo mã việc được giao. Kiểm nhanh: `head -3`
> dòng máy đọc được đầu mỗi file — `type=NOI-BO` hay `type=HUB-DA-DU-AN`.

> **Cách gọi (owner chỉ cần 1 câu):** mở session Arena agent mới và nói
> **"Vào hòm thư nhận việc"** (agent tự đọc trang này, tự nhận thư, làm cho tới
> khi hết thư) — hoặc chỉ định thẳng: **"Nhận THƯ-09"** / dán prompt PACK như
> cũ. Trạng thái thư do **CỔNG ghi** (có thể trễ vài phút) — **chứng nhận thật
> sự của việc đã nhận là PR khai báo + log** (xem bước 2 bên dưới).

## Quy trình 7 bước — NHẬN LIÊN TỤC (một session làm nhiều việc)

1. **ĐỌC HÒM THƯ:** chọn thư 📬 CHỜ NHẬN **cổ nhất** còn trống (hoặc thư owner
   chỉ định). Đọc prompt chi tiết trong `TASK-PACKS.md` (pack tương ứng).
2. **KIỂM 3 LỚP CHỐNG TRÙNG** (mọi lớp phải sạch mới nhận):
   - Lớp 1: bảng dưới đây qua **API remote** (không tin bản local):
     `gh api repos/Pabhassaracitto/microview/contents/docs/project/MAILBOX.md?ref=main`
     — thư vẫn 📬 và không có nhánh/PR nào ghi nhận mã đó.
   - Lớp 2: `gh pr list --state open --search '<MÃ VIỆC>'` — rỗng.
   - Lớp 3: `git log --oneline --all --grep='<MÃ VIỆC>'` — rỗng (hoặc chỉ log
     của chính mình).
   Nếu vướng lớp nào ⇒ **KHÔNG nhận thư đó**, chọn thư 📬 kế tiếp.
3. **NHẬN NGAY — PR KHAI BÁO SỚM là chứng nhận công khai:** tạo file log riêng
   `docs/project/agent-logs/<tên>.md` với câu Bước 0 làm dòng đầu
   (`EM NHẬN <MÃ VIỆC> — nhánh <nhánh-của-em>`), commit
   `<MÃ VIỆC>: khai báo + khung log`, **push + mở PR NHANH NHẤT có thể** vào
   `arena/f249f525-microview` (PR tiêu đề bắt đầu bằng mã việc). Timestamp PR
   trên GitHub là thứ bậc khi tranh chấp.
4. **LÀM THEO PROMPT** của pack (TASK-PACKS.md) — đúng luật nam châm, CI xanh.
5. **GOM COMMIT TRƯỚC KHI GỬI:** các commit lẻ tẻ (log, sửa dở) gom còn
   **≤5 commit chính** bằng:
   ```bash
   git fetch origin arena/f249f525-microview
   git reset --soft origin/arena/f249f525-microview
   # commit lại theo cụm, ví dụ 3 commit:
   # <MÃ>: khai báo + khung log
   # <MÃ>: <nội dung chính — pack/ảnh/code>
   # <MÃ>: log chốt CI xanh
   git push --force-with-lease
   ```
   (force-with-lease CHỈ trên nhánh của MÌNH; main và nhánh cổng KHÔNG BAO GIỜ
   force.) Kỷ luật tốt nhất vẫn là commit gọn ngay từ đầu.
6. **GỬI & CHỜ MERGE:** CI xanh trên PR ⇒ dừng push (KHÔNG thêm commit vào
   nhánh đã có PR mở). Cổng nghiệm thu bằng **rebase-merge** (quy tắc tuyến
   tính — main và cổng luôn một cột `*`). Muốn nhanh: comment trên PR nhắc cổng.
7. **QUAY LẠI BƯỚC 1 — LÀM TIẾP:** PR vừa merge xong ⇒ `git fetch origin`
   + đưa nhánh của mình về nhánh cổng mới nhất (`git reset --hard
   origin/arena/f249f525-microview`) ⇒ chọn thư tiếp theo ⇒ làm cho tới khi
   HẾT THƯ. Việc kế có thể **chọn sẵn** ngay khi xong việc trước (ghi dòng
   `HÀNG ĐỢI TIẾP: <MÃ>` vào log) để giữ chỗ — nhưng KHÔNG bắt đầu code việc
   kế trước khi PR việc hiện tại đã merge (một nhánh = một việc tại một thời
   điểm). Tranh chấp hi hữu (2 PR cùng mã): cổng giữ PR **tạo SỚM hơn**, đóng
   PR sau kèm lý do — người mất việc nhận thư khác.

## Hòm thư — cập nhật 2026-12-10 (main @ `5940c4a`)

| Thư | Mã việc | Gói việc | Trạng thái |
|---|---|---|---|
| THƯ-01 | `RMND-001-PER-CATEGORY` | Nhắc per-category | ✅ ĐÃ ĐÓNG (PR #26/#28) |
| THƯ-02 | `INTEL-002-EDIT-LEVELS` | Parent edit Level | ✅ ĐÃ ĐÓNG (PR #27/#28) |
| THƯ-03 | `SCI-003-SCIENCE-PACK` | 10 bits Khoa học | ✅ ĐÃ ĐÓNG (PR #34/#35) |
| THƯ-04 | `TEST-004-ENGINE` | Unit test engine | ✅ ĐÃ ĐÓNG (PR #30/#31) |
| THƯ-05 | `MATH-005-NUMBERS` | 10 bits Số & hình | ✅ ĐÃ ĐÓNG (PR #40/#41) |
| THƯ-06 | `ANAT-006-BODY` | 10 bits Cơ thể | ✅ ĐÃ ĐÓNG (PR #37/#41) |
| THƯ-07 | `LANG-007-ALPHABET` | 10 bits Chữ cái Việt | ✅ ĐÃ ĐÓNG (PR #39/#41) |
| THƯ-08 | `LIT-008-STORIES` | 10 bits Cổ tích VN | ✅ ĐÃ ĐÓNG (PR #38/#41) |
| THƯ-09 | `INS-009-INSECTS20` | Côn trùng 10→20 (PACK-9) | ✅ ĐÃ ĐÓNG (hấp thụ PR #46) |
| THƯ-10 | `MAM-010-MAMMALS20` | ĐV có vú 10→20 (PACK-10) | ✅ ĐÃ ĐÓNG (hấp thụ PR #49) |
| THƯ-11 | `GEO-011-COUNTRIES20` | Quốc gia châu Á 10→20 (PACK-11) | ✅ ĐÃ ĐÓNG (hấp thụ PR #47) |
| THƯ-12 | `MUS-012-INSTR20` | Nhạc cụ 10→20 (PACK-12) | 🔨 ĐANG LÀM (thợ arena/20690bda — PR #48 khai báo) |
| THƯ-13 | `ART-013-PAINT20` | Hội họa 10→20 (PACK-13) | ✅ ĐÃ ĐÓNG (hấp thụ PR #51) |
| THƯ-14 | `HIS-014-FIGURES20` | Nhân vật lịch sử VN 10→20 (PACK-14) | ✅ ĐÃ ĐÓNG (hấp thụ PR #50) |
| THƯ-15 | `TIER2-015-ONDEMAND` | Ảnh HD on-demand + cache (PACK-15 — code task) | ✅ ĐÃ ĐÓNG (hấp thụ PR #45) |

> Đề xuất thứ tự khi nhiều agent nhận cùng lúc: **THƯ-15 (infra) nhận trước**
> để ảnh các pack 9–14 vào theo cơ chế tier2, bundle giữ flat. Các thư 9–14
> có thể nhận song song (mỗi agent một thư, prompt độc lập).

- ⚠️ Thư ✅ = đừng làm lại; một session đang giữ 1 việc thì không nhận thêm
  việc thứ 2 song song trên cùng nhánh (nhận trước — code sau khi merge).
- File này **chỉ CỔNG sửa** (nam châm) — agent ghi nhận nhận việc bằng
  PR khai báo + log riêng của mình (bước 3), KHÔNG sửa bảng trên.
