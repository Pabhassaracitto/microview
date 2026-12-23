<!-- MAILBOX: type=NOI-BO | repo=Pabhassaracitto/microview | pham-vi=giao-viec-trong-du-an | thu=THƯ-NN | dia-chi=MV-NN | cong-cu=tool/mv_thu.py | ma-viec=PACK-* | moi-nhat-tren-cung | chi-cong-duoc-sua -->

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

## Địa chỉ gọn MV-NN — owner nhắn 1 từ là đủ (MV = Micro View)

- **`MV38`** = MicroView · THƯ-38. Agent mới trong repo chạy:
  `python3 tool/mv_thu.py MV38` — tự in mã việc, vị trí prompt, trạng thái, các bước nhận.
  Nhận luôn: `python3 tool/mv_thu.py MV38 --nhanh arena/<id>-microview`.
- **`MV - Nhận thư`** (hoặc `MV-NHẬN`): agent TỰ chọn thư 📬 CHỜ NHẬN có **SỐ NHỎ NHẤT**
  và giữ chỗ (tự sửa 3 file điều phối MAILBOX + AGENT-SYNC + kanban):
  `python3 tool/mv_thu.py MV-NHẬN --nhanh arena/<id>-microview`
  — giữ chỗ chỉ có hiệu lực khi **PUSH**; push bị từ chối (có người nhanh hơn)
  ⇒ `git pull --rebase` rồi chạy lại. Xem cả hòm: `python3 tool/mv_thu.py MV-DS`.

## Vòng đời thư — LUẬT MỚI: PR ĐÃ MỞ = TỰ DO NHẬN THƯ KẾ (2026-12-11)

| Trạng thái | Nghĩa | Thợ bị cấm nhận thư mới? |
|---|---|---|
| 📬 CHỜ NHẬN | trống — ai cũng nhận được | — |
| 🔨 ĐANG LÀM | thợ giữ chỗ, CHƯA có PR | CHẶN cho **nhánh đó** (mở PR là hết chặn) |
| ⏳ CHỜ CỔNG (PR #N) | PR đã mở & CI xanh, chờ cổng hấp thụ | KHÔNG — tự do nhận thư kế |
| 🔴 CẦN FIX (PR #N) | CI đỏ / cổng yêu cầu sửa | KHÔNG — fix nhánh cũ song song, nhận thư mới bằng **NHÁNH MỚI** |
| ✅ ĐÃ ĐÓNG | cổng đã hấp thụ vào main | — |

**Thay bước 7 cũ:** sau khi PR việc hiện tại **ĐÃ MỞ** (kể cả chưa merge, kể cả
đang 🔴), thợ ĐƯỢC nhận thư kế NGAY — cắt **nhánh MỚI** từ
`origin/arena/f249f525-microview` **MỚI NHẤT**. Tuyệt đối KHÔNG tái dùng nhánh
cũ (mang log điều phối cũ ⇒ guard [6] "KHAI BÁO LỆCH NHÁNH" đỏ oan). Một nhánh
= một việc tại một thời điểm. Thư 🔴 phải được fix trong vòng **2 phiên liên
tiếp**, không thì cổng thu hồi về 📬 cho thợ khác.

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
   (hoặc để `mv_thu.py` giữ chỗ hộ: `python3 tool/mv_thu.py MV-NHẬN --nhanh <nhánh>`) —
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
7. **QUAY LẠI BƯỚC 1 — LÀM TIẾP (KHÔNG CHỜ MERGE):** PR việc hiện tại ĐÃ MỞ
   & CI xanh (⏳) ⇒ chạy `python3 tool/mv_thu.py MV-NHẬN --nhanh
   arena/<id-mới>-microview` nhận thư kế trên **nhánh MỚI** cắt từ cổng mới
   nhất ⇒ làm tiếp ⇒ làm cho tới khi HẾT THƯ. PR đang 🔴 vẫn nhận được thư
   mới bằng nhánh khác, nhưng phải quay lại fix nhánh đỏ trong 2 phiên liền
   (không thì cổng thu hồi thư). Tranh chấp hi hữu (2 PR cùng mã): cổng giữ
   PR **tạo SỚM hơn**, đóng PR sau kèm lý do — người mất việc nhận thư khác.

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
| THƯ-21 | `HOM-021-HOUSEHOLD` | PACK-21: Đồ dùng trong nhà (10 bits TIER 2 — home/household, realm mới) | ✅ ĐÃ ĐÓNG (hấp thụ PR #74 qua cổng — thợ đã rebase, CI xanh; cổng điền audio_vi + synth 10 MP3) |
| THƯ-22 | `BIRD-022-BIRDS20` | PACK-22: Chim quanh ta (10 bits TIER 2 — biology/birds) | ✅ ĐÃ ĐÓNG (hấp thụ PR #76) |
| THƯ-23 | `VALID-023-PACKCHECK` | PACK-23: tool/validate_packs.py — validator nội dung bits tự động (code task) | ✅ ĐÃ ĐÓNG (hấp thụ PR #71) |
| THƯ-24 | `PST-024-PROBLEMSOLVING` | PACK-24: Problem Solving Mode PRD 5 (code task — lib file mới + test) | ✅ ĐÃ ĐÓNG (hấp thụ PR #73 qua cổng — CI xanh; cổng wire route + nút home theo CẦN GATEWAY) |
| THƯ-25 | `PREF-025-PREFETCH` | PACK-25: Tier2 prefetch tải ngầm sau session (code task — file mới + test) | ✅ ĐÃ ĐÓNG (hấp thụ PR #77 qua cổng — CI xanh; cổng wire prefetch sau session theo CẦN GATEWAY) |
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
| THƯ-37 | `SETT-037-SETTINGS` | PACK-37: Màn Cài đặt cho phụ huynh (code task — file mới + wire gateway) | ✅ ĐÃ ĐÓNG (hấp thụ PR #100 qua cổng — thợ fix 1 test đỏ, CI xanh; cổng wire route /settings + nút home) |
| THƯ-38 | `STAT-038-STATS` | PACK-38: Dashboard thống kê thật (code task — P1-1, file mới + wire gateway) | ✅ ĐÃ ĐÓNG (hấp thụ PR #95 head 81c530c1 — thợ fix race Hive, CI xanh; cổng wire StatsPanel vào HomeScreen) |
| THƯ-39 | `APPI-039-APPICON` | PACK-39: Icon app MicroView (code task — asset icon + wire gateway) | ✅ ĐÃ ĐÓNG (hấp thụ PR #96 — icon 1024², foreground 66%) |
| THƯ-40 | `EXPO-040-BACKUP` | PACK-40: Xuất dữ liệu backup JSON (code task — file mới + wire gateway) | ✅ ĐÃ ĐÓNG (hấp thụ PR #94) |
| THƯ-41 | `DOC-041-DATAGUIDE` | PACK-41: Hướng dẫn soạn pack nội dung cho người mới (docs) | ✅ ĐÃ ĐÓNG (hấp thụ PR #97) |
| THƯ-42 | `AUDIT-042-IMGQA` | PACK-42: Kiểm duyệt 110 ảnh TIER 2 theo chuẩn ảnh đẹp (báo cáo — docs) | ✅ ĐÃ ĐÓNG (hấp thụ PR #91 — báo cáo audit 110 ảnh) |
| THƯ-43 | `DOC-043-RUNBOOK` | PACK-43: Runbook phát hành phiên bản mới vN (docs) | ✅ ĐÃ ĐÓNG (khôi phục từ refs/pull/98/head qua PR cổng — PR #98 đóng trước đó, nội dung giờ mới lên main) |
| THƯ-44 | `SLOT-044-PERCAT` | PACK-44: Nhắc per-category — P1-9 phần 2 (code task — file mới + wire gateway) | ✅ ĐÃ ĐÓNG (hấp thụ PR #106 qua cổng — service luân chuyển + 5 test; cổng thiết kế wire: rotation coordinator + one-shot hôm nay/ngày mai + xác nhận qua payload/lịch chốt) |
| THƯ-45 | `VIMG-045-IMGVALID` | PACK-45: tool/validate_images.py — kiểm ảnh TIER 2 tồn tại + nền trắng ≥75% (code task — lấp điểm mù CI) | ✅ ĐÃ ĐÓNG (hấp thụ PR #107 qua cổng — tool + self-test 9 ca; cổng thêm bước CI validate_images) |
| THƯ-46 | `AUDIT-046-SUBJRATIO` | PACK-46: Đo % chủ thể 80 ảnh TIER 2 đợt thư 4 theo chuẩn ảnh đẹp (báo cáo — docs) | ✅ ĐÃ ĐÓNG (hấp thụ PR #125 qua cổng — báo cáo 2 file docs; thợ fcf9bec8 push đợt 2 sau THƯ 27) |
| THƯ-47 | `SCI-047-CONCEPTS20` | PACK-47: Khái niệm khoa học 10→20 (10 bits TIER 2 — science/concepts) | ✅ ĐÃ ĐÓNG (hấp thụ PR #108 qua cổng — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + hợp nhất starter v19) |
| THƯ-48 | `MATH-048-NUMBERS20` | PACK-48: Số & hình học 10→20 (10 bits TIER 2 — mathematics/numbers_shapes) | ✅ ĐÃ ĐÓNG (hấp thụ PR #111 qua cổng — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + hợp nhất starter v19) |
| THƯ-49 | `ANAT-049-BODYPARTS20` | PACK-49: Bộ phận cơ thể 10→20 (10 bits TIER 2 — anatomy/body_parts) | ✅ ĐÃ ĐÓNG (hấp thụ PR #112 qua cổng — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + hợp nhất starter v19) |
| THƯ-50 | `LIT-050-VNFAIRY20` | PACK-50: Truyện cổ tích Việt Nam 10→20 (10 bits TIER 2 — literature/vietnamese_fairy_tales) | ✅ ĐÃ ĐÓNG (hấp thụ PR #115 qua cổng — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + starter v20) |
| THƯ-51 | `INTE-051-EDITLEVELS` | PACK-51: AC-25 — phụ huynh sửa nội dung Intelligence levels (code task — file mới + wire gateway) | ✅ ĐÃ ĐÓNG (hấp thụ PR #109 qua cổng — service + sheet + test; cổng chèn nút ✏️ vào IntelligenceScreen) |
| THƯ-52 | `BIO-052-PLANTS10` | PACK-52: Thực vật quanh ta (10 bits TIER 2 — biology/plants, realm mới) | ✅ ĐÃ ĐÓNG (hấp thụ PR #118 qua cổng — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + label 'Thực vật quanh ta' + starter v21/380 bits) |
| THƯ-53 | `DINO-053-DINOS10` | PACK-53: Khủng long (10 bits TIER 2 — biology/dinosaurs, realm mới) | ✅ ĐÃ ĐÓNG (hấp thụ nhánh arena/c4bb0627 qua cổng PR #126 — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + label 'Khủng long' + starter v22/420 bits) |
| THƯ-54 | `CUL-054-FOLKGAMES` | PACK-54: Trò chơi dân gian VN (10 bits TIER 2 — culture/folk_games, realm mới) | ✅ ĐÃ ĐÓNG (hấp thụ nhánh arena/911ff464 qua cổng PR #126 — pack + 10 webp; cổng thêm RealmId.culture 🎭 + synth 10 MP3 + label 'Trò chơi dân gian' + starter v22/420 bits) |
| THƯ-55 | `BIRD-055-BIRDS20` | PACK-55: Chim quanh ta 10→20 (10 bits TIER 2 — biology/birds) | ✅ ĐÃ ĐÓNG (hấp thụ PR #120 qua cổng — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + starter v21/380 bits) |
| THƯ-56 | `GEO-056-VNPLACES` | PACK-56: Địa danh Việt Nam (10 bits TIER 2 — geography/vietnam_places, realm mới) | ✅ ĐÃ ĐÓNG (hấp thụ nhánh arena/9e90a2b0 qua cổng PR #126 — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + label 'Địa danh Việt Nam' + starter v22/420 bits) |
| THƯ-57 | `TRA-057-VEHICLES20` | PACK-57: Xe cộ & giao thông 10→20 (10 bits TIER 2 — transport/vehicles) | ✅ ĐÃ ĐÓNG (hấp thụ nhánh arena/0bfc4bb9 qua cổng PR #126 — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + starter v22/420 bits) |
| THƯ-58 | `NAT-058-WEATHER20` | PACK-58: Thời tiết & bầu trời 10→20 (10 bits TIER 2 — nature/weather) | ✅ ĐÃ ĐÓNG (hấp thụ PR #119 qua cổng — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + starter v21/380 bits) |
| THƯ-59 | `CUSB-059-CUSTOMBIT` | PACK-59: Custom Bit Creator MVP — phụ huynh tạo thẻ riêng (PRD 6.3, AC-26…30 — code task file mới + wire gateway) | ✅ ĐÃ ĐÓNG (hấp thụ nhánh arena/0a2293f1 qua cổng PR #126 — route /custom-bit + nút ➕ + RealmId.custom 'Riêng của bé' 👪 + image_picker + 2 test; cổng giữ custom bits khi reseed) |
| THƯ-60 | `FOOD-060-FRUITS20` | PACK-60: Trái cây Việt Nam 10→20 (10 bits TIER 2 — food/fruits_vietnam) | ✅ ĐÃ ĐÓNG (hấp thụ PR #129 qua cổng PR #135 — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + starter v23/450 bits) |
| THƯ-61 | `JOB-061-PROF20` | PACK-61: Nghề nghiệp 10→20 (10 bits TIER 2 — people/jobs) | ✅ ĐÃ ĐÓNG (hấp thụ PR #130 qua cổng PR #135 — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + starter v23/450 bits) |
| THƯ-62 | `HOM-062-HOUSE20` | PACK-62: Đồ dùng trong nhà 10→20 (10 bits TIER 2 — home/household) | ✅ ĐÃ ĐÓNG (hấp thụ PR #131 qua cổng PR #135 — pack + 10 webp slug tiếng Việt đúng mẫu; cổng điền audio_vi + synth 10 MP3 + starter v23/450 bits) |
| THƯ-63 | `AC43-063-AUDIOP2` | PACK-63: AC-43 phần 2 — ghi âm giọng cha/mẹ cho Bit (code task — file mới + wire gateway) | ✅ ĐÃ ĐÓNG (thợ d272b343 merge PR #132 TRỰC TIẾP vào main @ 289a7f3 — ParentAudioService + màn ghi âm + ưu tiên phát cha/mẹ + permission + test; cổng ghi nhận điều phối) |
| THƯ-64 | `OPS-064-REPOCLEAN` | PACK-64: Dọn repo — bỏ flutter_export2605042144.txt + .idea/ (chore) | ✅ ĐÃ ĐÓNG (hấp thụ PR #133 qua cổng PR #135 — xóa flutter_export2605042144.txt + .idea/ khỏi track; cổng bỏ edit điều phối của thợ) |
| THƯ-65 | `DEP-065-CELEB` | PACK-65: Quyết định dep celebration — flame vs confetti (PRD 7.1 — báo cáo + áp quyết định) | ✅ ĐÃ ĐÓNG (hấp thụ PR #134 qua cổng PR #135 — GIỮ confetti + sửa PRD 7.1 + báo cáo quyết định; cổng cập nhật kanban theo quyết định) |
| THƯ-66 | `SEA-066-SEA20` | PACK-66: Động vật biển & đại dương 10→20 (10 bits TIER 2 — biology/sea_creatures) | ✅ ĐÃ ĐÓNG (hấp thụ PR #149 qua cổng PR #163 — pack + 10 webp; PHỤC HỒI — PR #149 bị đóng nhầm khi chưa nghiệm thu, cổng hấp thụ nội dung từ nhánh (đủ 10/10); cổng điền audio_vi + synth 10 MP3 + starter v25/660 bits) |
| THƯ-67 | `EURO-067-EUROPE20` | PACK-67: Quốc gia châu Âu 10→20 (10 bits TIER 2 — geography/europe_countries) | ✅ ĐÃ ĐÓNG (hấp thụ PR #144 qua cổng PR #162 — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + starter v24/630 bits) |
| THƯ-68 | `WFIG-068-WORLDFIG20` | PACK-68: Nhân vật nổi tiếng thế giới 10→20 (10 bits TIER 2 — history/world_figures) | ✅ ĐÃ ĐÓNG (hấp thụ PR #138 qua cổng PR #162 — pack + 10 webp; cổng sinh thay ảnh Earhart thiếu (his_wfig_earhart_017); cổng điền audio_vi + synth 10 MP3 + starter v24/630 bits) |
| THƯ-69 | `SPACE-069-SPACE20` | PACK-69: Vũ trụ & không gian 10→20 (10 bits TIER 2 — science/space) | ✅ ĐÃ ĐÓNG (hấp thụ PR #143 qua cổng PR #162 — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + starter v24/630 bits) |
| THƯ-70 | `REP-070-REPT20` | PACK-70: Bò sát 10→20 (10 bits TIER 2 — biology/reptiles) | ✅ ĐÃ ĐÓNG (hấp thụ PR #142 qua cổng PR #163 — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + starter v25/660 bits) |
| THƯ-71 | `LMK-071-LANDMARK20` | PACK-71: Công trình nổi tiếng thế giới 10→20 (10 bits TIER 2 — geography/landmarks) | ✅ ĐÃ ĐÓNG (hấp thụ PR #146 qua cổng PR #162 — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + starter v24/630 bits) |
| THƯ-72 | `WTALE-072-WORLDTALE20` | PACK-72: Truyện cổ tích thế giới 10→20 (10 bits TIER 2 — literature/world_fairy_tales) | ✅ ĐÃ ĐÓNG (hấp thụ PR #137 qua cổng PR #162 — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + starter v24/630 bits) |
| THƯ-73 | `PLA-073-PLANTS20` | PACK-73: Thực vật quanh ta 10→20 (10 bits TIER 2 — biology/plants) | ✅ ĐÃ ĐÓNG (hấp thụ PR #140 qua cổng PR #162 — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + starter v24/630 bits) |
| THƯ-74 | `DINO-074-DINOS20` | PACK-74: Khủng long 10→20 (10 bits TIER 2 — biology/dinosaurs) | ✅ ĐÃ ĐÓNG (hấp thụ PR #147 qua cổng PR #162 — pack + 10 webp; tranh chấp giữ PR tạo SỚM — đóng PR #148; cổng điền audio_vi + synth 10 MP3 + starter v24/630 bits) |
| THƯ-75 | `FOLK-075-FOLK20` | PACK-75: Trò chơi dân gian VN 10→20 (10 bits TIER 2 — culture/folk_games) | ✅ ĐÃ ĐÓNG (hấp thụ PR #151 qua cổng PR #162 — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + starter v24/630 bits; cổng cập nhật thêm ảnh lime_spoon_race_020 bố cục đẹp hơn từ nhánh thợ — qua cổng #165) |
| THƯ-76 | `VNP-076-VNPLACES20` | PACK-76: Địa danh Việt Nam 10→20 (10 bits TIER 2 — geography/vietnam_places) | ✅ ĐÃ ĐÓNG (hấp thụ PR #141 qua cổng PR #162 — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + starter v24/630 bits) |
| THƯ-77 | `DOC-077-DOCSREFRESH` | PACK-77: Cập nhật README cho phụ huynh (docs-only) | 📬 CHỜ NHẬN — đợt 8 xuất 2026-12-13 |
| THƯ-78 | `AUDIT-078-IMGQA2` | PACK-78: Đo % chủ thể + contrast 100 ảnh TIER 2 mới đợt 6+7 (báo cáo — docs, không sửa ảnh) | 📬 CHỜ NHẬN — đợt 8 xuất 2026-12-13 |
| THƯ-79 | `ANA-079-ANAT20` | PACK-79: Cơ quan trong cơ thể 10→20 (10 bits TIER 2 — anatomy/body_parts) | ✅ ĐÃ ĐÓNG (hấp thụ PR #156 qua cổng PR #163 — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + starter v25/660 bits) |
| THƯ-80 | `BODY-080-BODYP20` | PACK-80: Bộ phận cơ thể ngoài 10→20 (10 bits TIER 2 — anatomy/body_parts) | ✅ ĐÃ ĐÓNG (hấp thụ PR #152 qua cổng PR #162 — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + starter v24/630 bits) |
| THƯ-81 | `CON-081-CONCPT20` | PACK-81: Khái niệm khoa học gần gũi 10→20 (10 bits TIER 2 — science/concepts) | ✅ ĐÃ ĐÓNG (hấp thụ PR #153 qua cổng PR #162 — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + starter v24/630 bits) |
| THƯ-82 | `SCI-082-SCINAT20` | PACK-82: Hiện tượng tự nhiên quanh bé 10→20 (10 bits TIER 2 — science/concepts) | ✅ ĐÃ ĐÓNG (hấp thụ PR #164 qua cổng PR #165 — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + starter v26/670 bits) |
| THƯ-83 | `LIT-083-VIETTAL20` | PACK-83: Truyện cổ tích Việt Nam — bộ 1 10→20 (10 bits TIER 2 — literature/vietnamese_fairy_tales) | ✅ ĐÃ ĐÓNG (hấp thụ PR #154 qua cổng PR #162 — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + starter v24/630 bits) |
| THƯ-84 | `TAL-084-VIETTALB` | PACK-84: Truyện cổ tích Việt Nam — bộ 2 10→20 (10 bits TIER 2 — literature/vietnamese_fairy_tales) | ✅ ĐÃ ĐÓNG (hấp thụ PR #160 qua cổng PR #162 — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + starter v24/630 bits) |
| THƯ-85 | `MATH-085-SHAPE20` | PACK-85: Hình học & khối 10→20 (10 bits TIER 2 — mathematics/numbers_shapes) | ✅ ĐÃ ĐÓNG (hấp thụ PR #155 qua cổng PR #162 — pack + 10 webp; thợ đặt suffix _001 thay vì _011 — chấp nhận (id unique, khớp ảnh); cổng điền audio_vi + synth 10 MP3 + starter v24/630 bits) |
| THƯ-86 | `NSHA-086-NUM20` | PACK-86: Số 11–20 10→20 (10 bits TIER 2 — mathematics/numbers_shapes) | ✅ ĐÃ ĐÓNG (hấp thụ PR #157 qua cổng PR #162 — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + starter v24/630 bits) |
| THƯ-87 | `PRO-087-PROF20` | PACK-87: Nghề nghiệp 10→20 (10 bits TIER 2 — people/jobs) | ✅ ĐÃ ĐÓNG (hấp thụ PR #159 qua cổng PR #162 — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + starter v24/630 bits) |
| THƯ-88 | `ALP-088-DIGRAPH` | PACK-88: Chữ ghép tiếng Việt 10→20 (10 bits TIER 2 — language/vietnamese_alphabet) | ✅ ĐÃ ĐÓNG (hấp thụ PR #158 qua cổng PR #162 — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + starter v24/630 bits) |
| THƯ-89 | `ALP-089-ALPHAFIN` | PACK-89: Hoàn thiện bảng chữ cái tiếng Việt 10→20 (10 bits TIER 2 — language/vietnamese_alphabet) | ✅ ĐÃ ĐÓNG (hấp thụ PR #161 qua cổng PR #162 — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + starter v24/630 bits) |
| THƯ-90 | `FEAT-090-CROPFALL` | PACK-90: AC-26: fallback manual crop cho Custom Bit Creator (PRD — code task) | 📬 CHỜ NHẬN — đợt 9 xuất 2026-12-13 |
| THƯ-91 | `FEAT-091-PARPREV` | PACK-91: AC-24: phụ huynh xem trước cả 10 levels (PRD — code task) | 📬 CHỜ NHẬN — đợt 9 xuất 2026-12-13 |
| THƯ-92 | `BRAND-092-APPICON` | PACK-92: App icon Android/iOS/web (master 1024 + script gen — không thêm package) | 📬 CHỜ NHẬN — đợt 9 xuất 2026-12-13 |
| THƯ-93 | `CHORE-093-LOTTIE` | PACK-93: Dọn dependency lottie không dùng (chore — pubspec) | 📬 CHỜ NHẬN — đợt 9 xuất 2026-12-13 |
| THƯ-94 | `DOC-094-THOGUIDE` | PACK-94: Hướng dẫn thợ mới 1 trang (docs-only) | 📬 CHỜ NHẬN — đợt 9 xuất 2026-12-13 |
| THƯ-95 | `AUDIT-095-DATAQA` | PACK-95: Audit dữ liệu 450 bits: trùng/tồn tại/facts/realm (báo cáo — docs) | 📬 CHỜ NHẬN — đợt 9 xuất 2026-12-13 |
| THƯ-96 | `AUDIT-096-IMGQA3` | PACK-96: Audit 220 ảnh TIER 2 mới đợt 8+9: % chủ thể + contrast (báo cáo — docs, không sửa ảnh) | ✅ ĐÃ ĐÓNG (hấp thụ PR #175 qua cổng PR #178 — `docs/project/audit/BAO-CAO-ANH-MOI-DOT8-9.md` 706 dòng, method AUDIT-046) |
| THƯ-97 | `FEAT-097-SESAUTOPAUSE` | PACK-97: AC-46: session interrupted → auto-pause + resume từ Bit tiếp theo (code task) | ✅ ĐÃ ĐÓNG (hấp thụ PR #174 qua cổng PR #178 — auto-pause + overlay "Tiếp tục học?" + resume Bit kế + `session_autopause_test.dart` 379 dòng) |
| THƯ-98 | `FEAT-098-LOWBATT` | PACK-98: AC-47: toast pin yếu <10% khi vào session (code task nhỏ) | ✅ ĐÃ ĐÓNG (hấp thụ PR #173 qua cổng PR #178 — toast "Pin yếu" <10% + `battery_plus ^7.0.0` (được phép theo thư) + `low_battery_test.dart` 127 dòng) |
| THƯ-99 | `FEAT-099-IMGPLACEHOLDER` | PACK-99: AC-42: ảnh corrupt/missing → placeholder + tên, session tiếp tục (code task) | ✅ ĐÃ ĐÓNG (hấp thụ PR #176 qua cổng PR #178 — placeholder pastel + tên bit + preload đúng nguồn TIER 2/base64 + `bit_card_placeholder_test.dart` 278 dòng) |
| THƯ-100 | `FEAT-100-SKIPDAY` | PACK-100: AC-35: option 'Bỏ qua hôm nay' (no penalty) (code task) | 📬 CHỜ NHẬN — đợt 10 xuất 2026-12-13 (chưa có PR/nội dung thật) |
| THƯ-101 | `DOC-101-RELEASEQA` | PACK-101: Chạy RELEASE-QA-CHECKLIST cho v0.2.0 → báo cáo QA (docs) | ✅ ĐÃ ĐÓNG (hấp thụ PR #177 qua cổng PR #178 — `docs/project/release/BAO-CAO-QA-v0.2.0.md`: tổng **BLOCKED** trung thực (15/15 dòng cần thiết bị thật, sandbox không có) + 3 finding F1–F3 docs/PWA đề xuất fix v0.2.1) |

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
> bảng (bỏ qua 🟡 đã có người giữ, ✅ đã đóng). Đợt 7 (THƯ-60..65) đã ĐÓNG HẾT 2026-12-13 (đủ 6/6 — cổng PR #135 + thợ merge trực tiếp #132). Đợt 8 (THƯ-66..78) đã xuất — xem note dưới.
> Với thư pack: kiểm trùng tên one-off trong prompt; với thư code: chỉ tạo
> file mới đúng vùng được giao — không đụng nhau.

> **ĐỢT 6 (THƯ-52..59): 8 thư MỚI xuất 2026-12-11 (main @ `6693376` = 340 bits / v20)** — nhận SONG SONG
> như các đợt trước: 7 pack nội dung TIER 2 (52–58: 4 mục mới plants / dinosaurs / folk_games /
> vietnam_places + 3 mở rộng 10→20 birds / vehicles / weather) + 1 code task file-mới (59 — Custom
> Bit Creator MVP, PRD 6.3). Nhận thư 📬 CỔ NHẤT CÒN TRỐNG THẬT trên bảng (bỏ qua 🟡 đã có người
> giữ, ✅ đã đóng). THƯ-46 vẫn ⏳ chờ thợ fcf9bec8 push (hạn 2 phiên) — KHÔNG nằm trong đợt này.
>
> **ĐỢT 7 (THƯ-60..65): 6 thư MỚI xuất 2026-12-13 (main @ `23ac97b` = 420 bits / v22)** — nhận SONG SONG
> như các đợt trước: 3 mở rộng 10→20 (60 trái cây VN / 61 nghề nghiệp / 62 đồ dùng trong nhà —
> pack JSON + 10 ảnh TIER 2, audio_vi null cổng synth) + 2 code task (63 ghi âm giọng cha/mẹ
> AC-43 phần 2 · 65 quyết định dep celebration flame-vs-confetti) + 1 chore (64 dọn repo).
> Nhận thư 📬 CỔ NHẤT CÒN TRỐNG THẬT trên bảng (bỏ qua 🟡 đã có người giữ, ✅ đã đóng).
> Thợ code đụng ĐÚNG vùng được giao trong thư — không đụng nhau.
>
> **ĐỢT 8 (THƯ-66..78): 13 thư MỚI xuất 2026-12-13 (main @ `240442b` = 450 bits / v23)** — nhận SONG SONG:
> 11 pack mở rộng 10→20 (66 sea_creatures / 67 europe_countries / 68 world_figures / 69 space /
> 70 reptiles / 71 landmarks / 72 world_fairy_tales / 73 plants / 74 dinosaurs / 75 folk_games /
> 76 vietnam_places — đủ hết mọi mục còn 10 bits → starter 560 bits / v24 khi hấp thụ đủ) +
> 1 docs (77 README phụ huynh) + 1 audit ảnh (78 đo 100 ảnh mới đợt 6+7). Nhớ: khai báo + PUSH
> nhánh + mở PR về main ngay — PUSH mới là giữ chỗ; contrast chủ thể ≥1.5 là ngưỡng CỨNG.
>
> **ĐỢT 9 (THƯ-79..95): 17 thư MỚI xuất 2026-12-13 (main @ `cff0efb` = 450 bits / v23)** — nhận SONG SONG:
> 11 pack mở rộng 10→20 CUỐI CÙNG (79 anatomy / 80 body_parts / 81 concepts / 82 science /
> 83 truyện cổ tích VN b1 / 84 truyện b2 / 85 hình học / 86 số 11–20 / 87 professions /
> 88 chữ ghép / 89 hoàn thiện chữ cái — đủ hết mọi mục còn 10 bits → starter 670 bits / v25
> khi hấp thụ đủ cả đợt 8+9) + 90 AC-26 manual crop + 91 AC-24 xem trước levels + 92 app icon
> + 93 dọn lottie + 94 hướng dẫn thợ + 95 audit dữ liệu. Nhớ: khai báo + PUSH nhánh + mở PR
> về main ngay; nền trắng ≥75% + contrast chủ thể ≥1.5 là ngưỡng CỨNG.
>
> **TRẠNG THÁI sau nghiệm thu 2026-12-13 (cổng #162 + #163): ĐÓNG 21 thư** — 18 (67..69, 71..76, 80, 81,
> 83..89) + 3 nốt: 66 (PHỤC HỒI từ PR #149 đóng nhầm khi chưa nghiệm thu — nhánh còn nên cổng hấp thụ được),
> 70 (#142), 79 (#156). Tranh chấp SEA-066: #145 draft 6/10 ảnh quá hạn giữ chỗ (luật 2 phiên) — nội dung
> #149 đủ 10/10 được hấp thụ; #145 đóng kèm thư, không phạt ⇒ starter **660 bits / v25**, 660 MP3.
> **CÒN 📬 8 thư: THƯ-77, 78, 90, 91, 92, 93, 94, 95** (chưa có PR/nội dung thật — THƯ-82 đã đóng qua cổng #165).
>
> **🚀 RELEASE v0.2.0+2 phát hành 2026-12-13** — main @ `3a2611e` = 670 bits / v26, 670 MP3; APK
> `MicroView-v0.2.0.apk` 58.5 MB trên GitHub Releases (tag v0.2.0, workflow Release Android).
> Fix release: record ^5.2.0 → ^6.2.1 (record_linux 0.7.2/1.1.0 thiếu signature interface 1.6.0
> → kernel_snapshot FAIL — PR #167..#171, dump lỗi qua ::error:: annotations).
>
> **ĐỢT 10 (THƯ-96..101): 6 thư MỚI xuất 2026-12-13** — nhận SONG SONG: 96 audit 220 ảnh
> đợt 8+9 · 97 AC-46 auto-pause · 98 AC-47 toast pin yếu · 99 AC-42 placeholder ảnh lỗi ·
> 100 AC-35 bỏ qua hôm nay · 101 QA checklist v0.2.0. Đề nghị: TRƯỚC khi làm grep lib/ xem
> đã có phần đó chưa — có thì ghi log + làm phần thiếu.
>
> **TRẠNG THÁI sau nghiệm thu 2026-12-13 (cổng #178): ĐÓNG 5/6 thư đợt 10** — 96 (PR #175 —
> audit 220 ảnh đợt 8+9) · 97 (PR #174 — AC-46 auto-pause + overlay "Tiếp tục học?" + resume
> Bit kế) · 98 (PR #173 — AC-47 toast pin yếu + battery_plus) · 99 (PR #176 — AC-42 placeholder
> + tên) · 101 (PR #177 — báo cáo QA v0.2.0: tổng **BLOCKED** trung thực — 15/15 dòng checklist
> cần trình duyệt/máy Android mà sandbox không có; kèm 3 finding F1–F3 docs/PWA cho v0.2.1:
> checklist + HUONG-DAN-CAI-DAT-APK còn khóa v0.1.0, manifest.json description mặc định).
> 3 PR thợ đụng session_screen.dart (173+174+176) gộp sạch — cả 3 tính năng cùng tồn tại, CI xanh.
> **CÒN 📬 đợt 10: THƯ-100 FEAT-100-SKIPDAY (AC-35)** — chưa có PR/nội dung thật.
> Đợt 8+9 giữ nguyên **8 📬 (77, 78, 90–95)** — chưa có PR/phản hồi nào từ thợ.


- ⚠️ Thư ✅ = đừng làm lại; một session đang giữ 1 việc thì không nhận thêm
  việc thứ 2 song song trên cùng nhánh (nhận trước — code sau khi merge).
- File này **chỉ CỔNG sửa** (nam châm) — agent ghi nhận nhận việc bằng
  PR khai báo + log riêng của mình (bước 3), KHÔNG sửa bảng trên.
