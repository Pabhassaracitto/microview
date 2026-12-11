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

## Hòm thư — ĐỢT 3 nghiệm thu phần 1 + ĐỢT 4 xuất 2026-12-10 (main @ `b402e79`, 220 bits / v16)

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
| THƯ-12 | `MUS-012-INSTR20` | Nhạc cụ 10→20 (PACK-12) | ✅ ĐÃ ĐÓNG (hấp thụ PR #48) |
| THƯ-13 | `ART-013-PAINT20` | Hội họa 10→20 (PACK-13) | ✅ ĐÃ ĐÓNG (hấp thụ PR #51) |
| THƯ-14 | `HIS-014-FIGURES20` | Nhân vật lịch sử VN 10→20 (PACK-14) | ✅ ĐÃ ĐÓNG (hấp thụ PR #50) |
| THƯ-15 | `TIER2-015-ONDEMAND` | Ảnh HD on-demand + cache (PACK-15 — code task) | ✅ ĐÃ ĐÓNG (hấp thụ PR #45) |
| THƯ-16 | `BIO-016-SEA20` | PACK-16: Động vật biển & đại dương (10 bits TIER 2 — biology/sea_creatures) | ✅ ĐÃ ĐÓNG (hấp thụ PR #66) |
| THƯ-17 | `TRA-017-VEHICLES` | PACK-17: Xe cộ & giao thông (10 bits TIER 2 — transport/vehicles, realm mới) | ✅ ĐÃ ĐÓNG (hấp thụ PR #69 — #72/#75 tranh chấp đóng theo luật PR sớm hơn) |
| THƯ-18 | `NAT-018-WEATHER` | PACK-18: Thời tiết & bầu trời (10 bits TIER 2 — nature/weather, realm mới) | ✅ ĐÃ ĐÓNG (hấp thụ PR #70) |
| THƯ-19 | `FOOD-019-FRUITSVN` | PACK-19: Trái cây Việt Nam (10 bits TIER 2 — food/fruits_vietnam, realm mới) | ✅ ĐÃ ĐÓNG (hấp thụ PR #67) |
| THƯ-20 | `JOB-020-PROFESSIONS` | PACK-20: Nghề nghiệp (10 bits TIER 2 — people/jobs, realm mới) | ✅ ĐÃ ĐÓNG (hấp thụ PR #68) |
| THƯ-21 | `HOM-021-HOUSEHOLD` | PACK-21: Đồ dùng trong nhà (10 bits TIER 2 — home/household, realm mới) | 🟡 đang làm (PR #74) — CI đỏ guard [6] KHAI BÁO LỆCH NHÁNH: nhánh còn mang log điều phối cũ trước-rebase (nat018/tra017/foo019/doc027/bird022/job020 khai nhánh lineage cũ) → fix: `git fetch origin && git rebase origin/main` rồi push lại |
| THƯ-22 | `BIRD-022-BIRDS20` | PACK-22: Chim quanh ta (10 bits TIER 2 — biology/birds) | ✅ ĐÃ ĐÓNG (hấp thụ PR #76) |
| THƯ-23 | `VALID-023-PACKCHECK` | PACK-23: tool/validate_packs.py — validator nội dung bits tự động (code task) | ✅ ĐÃ ĐÓNG (hấp thụ PR #71) |
| THƯ-24 | `PST-024-PROBLEMSOLVING` | PACK-24: Problem Solving Mode PRD 5 (code task — lib file mới + test) | 🟡 đang làm (PR #73) — CI đỏ guard [6] KHAI BÁO LỆCH NHÁNH (log cũ lineage trước-rebase) → fix: `git fetch origin && git rebase origin/main` rồi push lại |
| THƯ-25 | `PREF-025-PREFETCH` | PACK-25: Tier2 prefetch tải ngầm sau session (code task — file mới + test) | 🟡 đang làm (PR #77) — CI đỏ guard [6] KHAI BÁO LỆCH NHÁNH (log cũ lineage trước-rebase) → fix: `git fetch origin && git rebase origin/main` rồi push lại |
| THƯ-26 | `WTST-026-WIDGETTESTS` | PACK-26: Widget test 3 màn chính (test-only) | ✅ ĐÃ ĐÓNG (hấp thụ PR #80) |
| THƯ-27 | `DOC-027-INSTALLGUIDE` | PACK-27: Hướng dẫn cài APK v0.1.0 cho phụ huynh (docs) | ✅ ĐÃ ĐÓNG (hấp thụ PR #78) |
| THƯ-28 | `QA-028-CHECKLIST` | PACK-28: Checklist QA thủ công từng release + khung QA v0.1.0 (docs) | ✅ ĐÃ ĐÓNG (hấp thụ PR #83) |
| THƯ-29 | `AUDIT-029-DATAQA` | PACK-29: Kiểm duyệt 170 bits — báo cáo audit, không sửa dữ liệu (docs) | ✅ ĐÃ ĐÓNG (hấp thụ PR #79) |
| THƯ-30 | `GEO-030-EUROPE20` | PACK-30: Quốc gia châu Âu (10 bits TIER 2 — geography/europe_countries) | ✅ ĐÃ ĐÓNG (hấp thụ PR #87) |
| THƯ-31 | `LIT-031-WORLDTALES` | PACK-31: Truyện cổ tích thế giới (10 bits TIER 2 — literature/world_fairy_tales) | ✅ ĐÃ ĐÓNG (hấp thụ PR #86 — 10/10 ảnh đủ; cổng synth 10 MP3 → 300 bits / v18) |
| THƯ-32 | `HIS-032-WORLDFIG` | PACK-32: Nhân vật nổi tiếng thế giới (10 bits TIER 2 — history/world_figures) | ✅ ĐÃ ĐÓNG (hấp thụ PR #84) |
| THƯ-33 | `SCI-033-SPACE` | PACK-33: Vũ trụ & không gian (10 bits TIER 2 — science/space) | ✅ ĐÃ ĐÓNG (hấp thụ PR #85) |
| THƯ-34 | `BIO-034-REPTILES` | PACK-34: Bò sát (10 bits TIER 2 — biology/reptiles) | ✅ ĐÃ ĐÓNG (hấp thụ PR #88) |
| THƯ-35 | `GEO-035-LANDMARKS` | PACK-35: Công trình nổi tiếng thế giới (10 bits TIER 2 — geography/landmarks) | ✅ ĐÃ ĐÓNG (hấp thụ PR #89) |
| THƯ-36 | `LAN-036-ALPHABET2` | PACK-36: Chữ cái Việt 10→20 (10 bits TIER 2 — language/vietnamese_alphabet) | ✅ ĐÃ ĐÓNG (hấp thụ PR #90) |
| THƯ-37 | `SETT-037-SETTINGS` | PACK-37: Màn Cài đặt cho phụ huynh (code task — file mới + wire gateway) | 📬 CHỜ NHẬN |
| THƯ-38 | `STAT-038-STATS` | PACK-38: Dashboard thống kê thật (code task — P1-1, file mới + wire gateway) | 🟡 thợ giữ chỗ (PR #95) — CI test pending, chờ xanh rồi hấp thụ |
| THƯ-39 | `APPI-039-APPICON` | PACK-39: Icon app MicroView (code task — asset icon + wire gateway) | ✅ ĐÃ ĐÓNG (hấp thụ PR #96 — icon 1024², foreground 66%) |
| THƯ-40 | `EXPO-040-BACKUP` | PACK-40: Xuất dữ liệu backup JSON (code task — file mới + wire gateway) | ✅ ĐÃ ĐÓNG (hấp thụ PR #94) |
| THƯ-41 | `DOC-041-DATAGUIDE` | PACK-41: Hướng dẫn soạn pack nội dung cho người mới (docs) | ✅ ĐÃ ĐÓNG (hấp thụ PR #97) |
| THƯ-42 | `AUDIT-042-IMGQA` | PACK-42: Kiểm duyệt 110 ảnh TIER 2 theo chuẩn ảnh đẹp (báo cáo — docs) | ✅ ĐÃ ĐÓNG (hấp thụ PR #91 — báo cáo audit 110 ảnh) |
| THƯ-43 | `DOC-043-RUNBOOK` | PACK-43: Runbook phát hành phiên bản mới vN (docs) | ✅ ĐÃ ĐÓNG (hấp thụ PR #98) |

> **ĐỢT 3 (THƯ-16..29): 14 thư nhận SONG SONG** — mỗi agent một thư, kiểm
> 3 lớp chống trùng trước khi nhận, cổ nhất trước (THƯ-16 → THƯ-29).
> Pack 16–22 độc lập tuyệt đối (mỗi pack realm/category + prefix id riêng);
> code 23–26 mỗi task một vùng file riêng (không đụng nhau); docs 27–29
> không đụng code. Cổng hấp thụ tuần tự từng PR (rebase-merge) — thợ
> KHÔNG cần chờ nhau. Sau khi thư nhận việc đã merge, chọn tiếp thư 📬
> kế tiếp theo bước 7.
>
> **ĐỢT 4 (THƯ-30..43): 14 thư MỚI xuất 2026-12-10** — nhận SONG SONG như
> đợt 3: 7 pack nội dung TIER 2 (30–36) + 4 code task file-mới (37–40) +
> 2 docs + 1 audit ảnh (41–43). Nhận thư 📬 CỔ NHẤT CÒN TRỐNG THẬT trên
> bảng (bỏ qua 🟡 đã có người giữ, ✅ đã đóng). Đợt 3 còn trống: THƯ-28.
> Với thư pack: kiểm trùng tên one-off trong prompt; với thư code: chỉ tạo
> file mới đúng vùng được giao — không đụng nhau.

- ⚠️ Thư ✅ = đừng làm lại; một session đang giữ 1 việc thì không nhận thêm
  việc thứ 2 song song trên cùng nhánh (nhận trước — code sau khi merge).
- File này **chỉ CỔNG sửa** (nam châm) — agent ghi nhận nhận việc bằng
  PR khai báo + log riêng của mình (bước 3), KHÔNG sửa bảng trên.
