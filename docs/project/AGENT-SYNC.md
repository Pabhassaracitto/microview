# AGENT-SYNC — Bảng tiến độ liên agent MicroView (một chỗ đọc, không cần mở từng nhánh)

> **Agent mới nhận việc ở đâu:** đọc `docs/project/MAILBOX.md` (hòm thư —
> nhận thư 📬, làm liên tục nhiều thư/session, quy trình 7 bước mục 6
> MA-VIEC-KHOP-LENH). Bảng dưới đây là nguồn NGHIỆM THU (cổng ghi).
> **Thư ĐA DỰ ÁN (HUB):** mã `HUB-THƯ-NN` / `SKILL-*` → đọc
> `docs/hub/HUB-MAILBOX.md` (MicroView ⇄ MicroGems ⇄ In4Up) — KHÔNG nhầm với
> hòm nội bộ phía trên.

> **Vì sao có file này.** Owner chạy nhiều agent Arena song song nhưng không muốn
> mở từng nhánh xem "xong chưa". File này là bảng ghi công khai trên **nhánh cổng**
> `arena/f249f525-microview` — nguồn duy nhất về "ai đang làm gì, tới đâu".
> Tham khảo từ AGENT-SYNC.md của dự án In4Up (cùng owner).

## Kiến trúc luồng công việc (main TUYẾN TÍNH — PR vào main chỉ --rebase)

```
Agent phụ (mỗi session Arena 1 nhánh riêng, tự sinh)
   │  làm việc trên NHÁNH CỦA NÓ → push → PR vào nhánh cổng
   ▼
Nhánh cổng arena/f249f525-microview  ← CHỈ CỔNG được merge/nghiệm thu ở đây
   │  chạy CI đầy đủ + xác thực nội dung
   ▼
main (deploy web GitHub Pages)
```

**Lưu ý quan trọng về Arena:** mỗi agent session làm việc trên nhánh riêng của nó
— KHÔNG agent phụ nào ghi trực tiếp vào nhánh cổng được. Agent phụ push trên
nhánh của mình; **cổng (session điều phối) fetch nhánh đó về và hợp nhất**.
Agent phụ không cần biết SHA nhánh cổng — chỉ cần ghi log đúng luật.

## Luật (rút từ In4Up + điều chỉnh MicroView)

1. **Chỉ ghi dòng log khi ĐÃ push.** Không push ⇒ không có dòng. Bảng phản ánh
   thứ người khác ĐỌC được, không phải thứ nằm trong máy agent.
2. **Agent phụ không sửa file "nam châm xung đột"** (xem danh sách dưới) —
   chỉ CỔNG được sửa. Agent phụ vi phạm ⇒ cổng REJECT PR bất chấp CI xanh.
3. **Agent phụ giữ log riêng** tại `docs/project/agent-logs/<tên-ngắn>.md`
   (file của mình — không đụng log agent khác, không sửa AGENT-SYNC.md).
4. **Không được ghi ✅ khi CI chưa xanh.** CI đỏ ⇒ `🔴 CI đỏ` + tên job đỏ.
5. Quá **24 giờ** không cập nhật ⇒ cổng đánh dấu `😴 im lặng` — owner coi như
   chưa nhận việc, không giữ chỗ.
6. Bị chặn ⇒ ghi `🚫` + **cái gì** chặn (file? card? quyết định owner?).

## Những file CHỈ CỔNG được sửa (nam châm xung đột — agent phụ cấm đụng)

- `kanban.md`
- `README.md`
- `pubspec.yaml`
- `lib/main.dart`, `lib/app.dart`
- `assets/data/starter_pack.json` (cổng hợp nhất nội dung từ các pack riêng)
- `lib/core/data/seed_data_service.dart`
- `.github/workflows/*`
- `docs/project/AGENT-SYNC.md`, `docs/project/agent-logs/*` (của agent khác)
- `scripts/*`

## Cách dùng (3 câu)

1. **Agent phụ** nhận việc từ `docs/project/TASK-PACKS.md` (prompt owner paste
   vào session) → làm trên nhánh của nó → push → mở PR **vào nhánh cổng**
   `arena/f249f525-microview` → viết log `agent-logs/<tên-ngắn>.md`.
2. **Cổng** fetch nhánh agent → review + hợp nhất + chạy CI đầy đủ → merge PR
   → cập nhật AGENT-SYNC + kanban (chỉ cổng được).
3. **Owner** chỉ đọc file này (hoặc `kanban.md` cho trạng thái sản phẩm).

## Bảng tiến độ (cổng ghi từ log của từng agent)

| Nhánh | Mã việc | Việc (1 mục tiêu) | Trạng thái | Commit đã push | CI | Chặn bởi |
|---|---|---|---|---|---|---|
| `arena/f249f525-microview` (cổng) | — | Điều phối + hợp nhất + nội dung nền (**110 bits / v9**, P1-1…P1-10) + 6 pack nội dung hấp thụ trọn (PR #31/#34/#37–#40) | ✅ đã push | `82cfad6` (cổng) | CI 🟢 · Deploy 🟢 | — |
| ~~`arena/4da42de3-microview`~~ (đã xóa remote — hấp thụ trọn) | `RMND-001-PER-CATEGORY` | PACK-1: nhắc per-category (12 test; gateway wire main.dart xong) | ✅ đã nghiệm thu vào cổng | `199db7e` + wire cổng | 🟢 analyze+test (run 48369726897) | — |
| ~~`arena/75ecb838-microview`~~ (đã xóa remote — hấp thụ trọn) | `INTEL-002-EDIT-LEVELS` | PACK-2: parent edit Intelligence Level (AC-25) | ✅ đã nghiệm thu vào cổng | `36243c0`/`4cac787` | 🟢 analyze+test | — |
| ~~`arena/1e164320-microview`~~ (đã xóa remote — hấp thụ trọn) | `TEST-004-ENGINE` | PACK-4: unit test engine (37 test + 4 bug nhẹ phát hiện, cổng đã xử lý) | ✅ đã nghiệm thu vào cổng | `cd4c733`→rebase `5b64dcd` + fix cổng | 🟢 analyze+test (push run 48384274636; PR-run đỏ do guard [6] false-positive — cổng đã sửa `8e270bb`) | — |
| ~~`arena/4e9650a7-microview`~~ (đã xóa remote — hấp thụ trọn) | `ANAT-006-BODY` | PACK-6: 10 bits Cơ thể người | ✅ đã nghiệm thu vào cổng | `c8fbaef`→rebase (PR #37) + hợp nhất + synth | 🟢 analyze+test (run 48498624317) | — |
| ~~`arena/62992eff-microview`~~ (đã xóa remote — hấp thụ trọn) | `LIT-008-STORIES` | PACK-8: 10 bits Truyện cổ tích VN | ✅ đã nghiệm thu vào cổng | `b3c11eb`→rebase (PR #38) + hợp nhất + synth | 🟢 analyze+test | — |
| ~~`arena/f95ba7fb-microview`~~ (đã xóa remote — hấp thụ trọn) | `LANG-007-ALPHABET` | PACK-7: 10 bits Chữ cái Việt | ✅ đã nghiệm thu vào cổng | `33fddd9`→rebase (PR #39) + hợp nhất + synth | 🟢 analyze+test (run 48501915459) | — |
| ~~`arena/39d684aa-microview`~~ (đã xóa remote — hấp thụ trọn) | `MATH-005-NUMBERS` | PACK-5: 10 bits Toán học — số & hình | ✅ đã nghiệm thu vào cổng | `ac4500a`→rebase `82cfad6` (PR #40) + hợp nhất + synth | 🟢 analyze+test (run 48509362681/48511048133) | — |
| ~~`arena/564762cc-microview`~~ (hấp thụ PR #46) | `INS-009-INSECTS20` | PACK-9: Côn trùng 10→20 | ✅ đã nghiệm thu vào cổng | hợp nhất + synth 10 MP3 + ảnh → TIER 2 (không bundle) | 🟢 analyze+test trên nhánh thợ | — |
| ~~`arena/2ee79867-microview`~~ (hấp thụ PR #49) | `MAM-010-MAMMALS20` | PACK-10: Động vật có vú 10→20 | ✅ đã nghiệm thu vào cổng | hợp nhất + synth 10 MP3 + ảnh → TIER 2 (không bundle) | 🟢 analyze+test trên nhánh thợ | — |
| ~~`arena/3397ec61-microview`~~ (hấp thụ PR #47) | `GEO-011-COUNTRIES20` | PACK-11: Quốc gia châu Á 10→20 | ✅ đã nghiệm thu vào cổng | hợp nhất + synth 10 MP3 + ảnh → TIER 2 (không bundle) | 🟢 analyze+test trên nhánh thợ | — |
| ~~`arena/20690bda-microview`~~ (hấp thụ PR #48) | `MUS-012-INSTR20` | PACK-12: Nhạc cụ 10→20 | ✅ đã nghiệm thu vào cổng | hợp nhất + synth 10 MP3 + ảnh TIER 2; accordion đệm trắng 59%→84% | 🟢 analyze+test trên nhánh thợ | — |
| ~~`arena/833b933b-microview`~~ (hấp thụ PR #51) | `ART-013-PAINT20` | PACK-13: Hội họa 10→20 | ✅ đã nghiệm thu vào cổng | hợp nhất + synth 10 MP3 + ảnh → TIER 2 (không bundle) | 🟢 analyze+test trên nhánh thợ | — |
| ~~`arena/1eff77c9-microview`~~ (hấp thụ PR #50 + v3 #56) | `HIS-014-FIGURES20` | PACK-14: Nhân vật lịch sử VN 10→20 | ✅ đã nghiệm thu vào cổng | hợp nhất + synth 10 MP3 + ảnh TIER 2; v3 đạo cụ đặc trưng từng nhân vật | 🟢 analyze+test trên nhánh thợ | — |
| ~~`arena/33630e4e-microview`~~ (hấp thụ PR #45) | `TIER2-015-ONDEMAND` | PACK-15: ảnh HD on-demand + cache (code task — 110 bits đã vượt ngưỡng TIER 2) | ✅ đã nghiệm thu vào cổng | Tier2Service + Tier2Image + 163-line test + wire BitCard + deploy-web copy tier2 | 🟢 analyze+test trên nhánh thợ | — |
| ~~`arena/5285dd75-microview`~~ (đã xóa remote — hấp thụ trọn) | `SCI-003-SCIENCE-PACK` | PACK-3: 10 bits Khoa học (70 bits tổng, v8) | ✅ đã nghiệm thu vào cổng | `183db4f`→rebase `d213073` + hợp nhất + synth | 🟢 analyze+test (run 48409902730) | — |
| ~~`arena/e9cfb4bb-microview`~~ (hấp thụ PR #66) | `BIO-016-SEA20` | PACK-16: Động vật biển & đại dương (10 bits TIER 2 — biology/sea_creatures) | ✅ đã nghiệm thu vào cổng | hợp nhất + synth 10 MP3 (category sea_creatures) | 🟢 analyze+test trên nhánh thợ | — |
| ~~`arena/986619da-microview`~~ (hấp thụ PR #69) | `TRA-017-VEHICLES` | PACK-17: Xe cộ & giao thông (10 bits TIER 2 — transport/vehicles, realm mới) | ✅ đã nghiệm thu vào cổng | hợp nhất + synth 10 MP3 + RealmInfo transport 🚗 — đóng #72/#75 tranh chấp theo luật PR sớm hơn | 🟢 analyze+test trên nhánh thợ | — |
| ~~`arena/ff32fb2e-microview`~~ (hấp thụ PR #70) | `NAT-018-WEATHER` | PACK-18: Thời tiết & bầu trời (10 bits TIER 2 — nature/weather, realm mới) | ✅ đã nghiệm thu vào cổng | hợp nhất + synth 10 MP3 + RealmInfo nature 🌦️ | 🟢 analyze+test trên nhánh thợ | — |
| ~~`arena/f603b8f6-microview`~~ (hấp thụ PR #67) | `FOOD-019-FRUITSVN` | PACK-19: Trái cây Việt Nam (10 bits TIER 2 — food/fruits_vietnam, realm mới) | ✅ đã nghiệm thu vào cổng | hợp nhất + synth 10 MP3 + RealmInfo food 🍎 | 🟢 analyze+test trên nhánh thợ | — |
| ~~`arena/01460759-microview`~~ (hấp thụ PR #68) | `JOB-020-PROFESSIONS` | PACK-20: Nghề nghiệp (10 bits TIER 2 — people/jobs, realm mới) | ✅ đã nghiệm thu vào cổng | hợp nhất + synth 10 MP3 + RealmInfo people 🧑‍🍳 | 🟢 analyze+test trên nhánh thợ | — |
| ~~`arena/da04d3e6-microview`~~ (hấp thụ PR #74) | `HOM-021-HOUSEHOLD` | PACK-21: Đồ dùng trong nhà (10 bits TIER 2 — home/household, realm mới) | ✅ đã nghiệm thu qua cổng (hấp thụ, CI xanh) (PR #74 — guard [6] khai báo lệch nhánh; thợ rebase lên main rồi push lại) | — | — | — |
| ~~`arena/80d8fa80-microview`~~ (hấp thụ PR #76) | `BIRD-022-BIRDS20` | PACK-22: Chim quanh ta (10 bits TIER 2 — biology/birds) | ✅ đã nghiệm thu vào cổng | hợp nhất + synth 10 MP3 (category birds trong realm biology) | 🟢 analyze+test trên nhánh thợ | — |
| ~~`arena/8684af9b-microview`~~ (hấp thụ PR #71) | `VALID-023-PACKCHECK` | PACK-23: tool/validate_packs.py — validator nội dung bits tự động (code task) | ✅ đã nghiệm thu vào cổng | tool/validate_packs.py — đã chạy PASS trên 290 bits (0 FAIL) | 🟢 analyze+test trên nhánh thợ | — |
| ~~`arena/40eb65e4-microview`~~ (hấp thụ PR #73) | `PST-024-PROBLEMSOLVING` | PACK-24: Problem Solving Mode PRD 5 (code task — lib file mới + test) | ✅ đã nghiệm thu qua cổng (hấp thụ, CI xanh) (PR #73 — guard [6] khai báo lệch nhánh) | — | — | — |
| ~~`arena/f143d912-microview`~~ (hấp thụ PR #77) | `PREF-025-PREFETCH` | PACK-25: Tier2 prefetch tải ngầm sau session (code task — file mới + test) | ✅ đã nghiệm thu qua cổng (hấp thụ, CI xanh) (PR #77 — guard [6] khai báo lệch nhánh) | — | — | — |
| ~~`arena/4ea82479-microview`~~ (hấp thụ PR #80) | `WTST-026-WIDGETTESTS` | PACK-26: Widget test 3 màn chính (test-only) | ✅ đã nghiệm thu vào cổng | 3 file test: home/intelligence/session screens | 🟢 analyze+test trên nhánh thợ | — |
| ~~`arena/c19da3d8-microview`~~ (hấp thụ PR #78) | `DOC-027-INSTALLGUIDE` | PACK-27: Hướng dẫn cài APK v0.1.0 cho phụ huynh (docs) | ✅ đã nghiệm thu vào cổng | docs/project/HUONG-DAN-CAI-DAT-APK.md | 🟢 analyze+test trên nhánh thợ | — |
| ~~`arena/214f4c6e-microview`~~ (hấp thụ PR #83) | `QA-028-CHECKLIST` | PACK-28: Checklist QA thủ công từng release + khung QA v0.1.0 (docs) | ✅ đã nghiệm thu vào cổng | docs/project/RELEASE-QA-CHECKLIST.md | 🟢 analyze+test trên nhánh thợ | — |
| ~~`arena/2a9dfdfa-microview`~~ (hấp thụ PR #87) | `GEO-030-EUROPE20` | PACK-30: Quốc gia châu Âu (10 bits TIER 2 — geography/europe_countries) | ✅ đã nghiệm thu vào cổng | hợp nhất + synth 10 MP3; đổi 'Ý'→'Nước Ý' (gate [3]) | 🟢 analyze+test trên nhánh thợ | — |
| ~~`arena/277e2b6f-microview`~~ (hấp thụ PR #86) | `LIT-031-WORLDTALES` | PACK-31: Truyện cổ tích thế giới (10 bits TIER 2 — literature/world_fairy_tales) | ✅ đã nghiệm thu vào cổng | 10/10 ảnh đủ (aladdin + three_little_pigs đã bổ sung); cổng synth 10 MP3 — 300 bits / v18 trọn mục tiêu Doman | 🟢 analyze+test trên nhánh thợ | — |
| ~~`arena/1ebdfa3e-microview`~~ (hấp thụ PR #84) | `HIS-032-WORLDFIG` | PACK-32: Nhân vật nổi tiếng thế giới (10 bits TIER 2 — history/world_figures) | ✅ đã nghiệm thu vào cổng | hợp nhất + synth 10 MP3 (category world_figures) | 🟢 analyze+test trên nhánh thợ | — |
| ~~`arena/08830a09-microview`~~ (hấp thụ PR #85) | `SCI-033-SPACE` | PACK-33: Vũ trụ & không gian (10 bits TIER 2 — science/space) | ✅ đã nghiệm thu vào cổng | hợp nhất + synth 10 MP3; cổng fix 4 ảnh (đệm trắng sao_hoa + tối chủ đề 3 ảnh contrast) | 🟢 analyze+test trên nhánh thợ | — |
| ~~`arena/7db57f63-microview`~~ (hấp thụ PR #88) | `BIO-034-REPTILES` | PACK-34: Bò sát (10 bits TIER 2 — biology/reptiles) | ✅ đã nghiệm thu vào cổng | hợp nhất + synth 10 MP3 (category reptiles) | 🟢 analyze+test trên nhánh thợ | — |
| ~~`arena/986100d9-microview`~~ (hấp thụ PR #89) | `GEO-035-LANDMARKS` | PACK-35: Công trình nổi tiếng thế giới (10 bits TIER 2 — geography/landmarks) | ✅ đã nghiệm thu vào cổng | hợp nhất + synth 10 MP3 (category landmarks) | 🟢 analyze+test trên nhánh thợ | — |
| ~~`arena/9826fd9e-microview`~~ (hấp thụ PR #90) | `LAN-036-ALPHABET2` | PACK-36: Chữ cái Việt 10→20 (10 bits TIER 2 — language/vietnamese_alphabet) | ✅ đã nghiệm thu vào cổng | hợp nhất + synth 10 MP3 — chữ cái Việt 10→20 trọn bộ Doman | 🟢 analyze+test trên nhánh thợ | — |
| ~~`arena/6531bed6-microview`~~ (hấp thụ PR #100)| `SETT-037-SETTINGS` | PACK-37: Màn Cài đặt cho phụ huynh (code task — file mới + wire gateway) | ✅ đã lên main qua cổng (hấp thụ, CI xanh) | — | — | — |
| ~~`arena/bd984c67-microview`~~ (hấp thụ PR #106) | `SLOT-044-PERCAT` | PACK-44: Nhắc per-category — P1-9 phần 2 (code task — file mới + wire gateway) | ✅ đã lên main qua cổng — service + 5 test; cổng wire rotation coordinator (thiết kế trong docstring) | — | — | — |
| ~~`arena/e17d23dc-microview`~~ (hấp thụ PR #107)| `VIMG-045-IMGVALID` | PACK-45: tool/validate_images.py — kiểm ảnh TIER 2 tồn tại + nền trắng ≥75% (code task — lấp điểm mù CI) | ✅ đã lên main qua cổng (hấp thụ, CI xanh) | — | — | — |
| ~~`arena/fcf9bec8-microview`~~ (hấp thụ PR #125) | `AUDIT-046-SUBJRATIO` | PACK-46: Đo % chủ thể 80 ảnh TIER 2 đợt thư 4 theo chuẩn ảnh đẹp (báo cáo — docs) | ✅ đã lên main qua cổng — BAO-CAO-ANH-SUBJECT-RATIO-DOT4.md (80/80 ảnh: 18 đạt / 50 thấp / 12 cao, không sửa ảnh) + log aud046.md; bỏ edit điều phối của thợ | — | — | — |
| ~~`arena/8393c187-microview`~~ (hấp thụ PR #108)| `SCI-047-CONCEPTS20` | PACK-47: Khái niệm khoa học 10→20 (10 bits TIER 2 — science/concepts) | ✅ đã lên main qua cổng (hấp thụ, CI xanh) | — | — | — |
| ~~`arena/f54edaf0-microview`~~ (hấp thụ PR #111)| `MATH-048-NUMBERS20` | PACK-48: Số & hình học 10→20 (10 bits TIER 2 — mathematics/numbers_shapes) | ✅ đã lên main qua cổng (hấp thụ, CI xanh) | — | — | — |
| ~~`arena/9355e162-microview`~~ (hấp thụ PR #112)| `ANAT-049-BODYPARTS20` | PACK-49: Bộ phận cơ thể 10→20 (10 bits TIER 2 — anatomy/body_parts) | ✅ đã lên main qua cổng (hấp thụ, CI xanh) | — | — | — |
| ~~`arena/4f905536-microview`~~ (hấp thụ PR #115) | `LIT-050-VNFAIRY20` | PACK-50: Truyện cổ tích Việt Nam 10→20 (10 bits TIER 2 — literature/vietnamese_fairy_tales) | ✅ đã lên main qua cổng — pack + 10 webp; cổng synth 10 MP3 + starter v20 | — | — | — |
| ~~`arena/00bb79d0-microview`~~ (hấp thụ PR #109)| `INTE-051-EDITLEVELS` | PACK-51: AC-25 — phụ huynh sửa nội dung Intelligence levels (code task — file mới + wire gateway) | ✅ đã lên main qua cổng (hấp thụ, CI xanh) | — | — | — |
| ~~`arena/3072d8f0-microview`~~ (hấp thụ PR #95) | `STAT-038-STATS` | PACK-38: Dashboard thống kê thật (code task — P1-1, file mới + wire gateway) | ✅ đã nghiệm thu vào cổng | thợ fix race Hive (listener trước snapshot đầu); cổng wire StatsPanel vào HomeScreen + nới home_screen_test | 🟢 analyze+test trên nhánh thợ (run 48772183883) | — |
| ~~`arena/30fbf746-microview`~~ (hấp thụ PR #96) | `APPI-039-APPICON` | PACK-39: Icon app MicroView (code task — asset icon + wire gateway) | ✅ đã nghiệm thu vào cổng | app_icon + foreground 1024×1024; foreground chiếm 66% canvas đúng vùng an toàn | 🟢 analyze+test trên nhánh thợ | — |
| ~~`arena/1c70ea89-microview`~~ (hấp thụ PR #94) | `EXPO-040-BACKUP` | PACK-40: Xuất dữ liệu backup JSON (code task — file mới + wire gateway) | ✅ đã nghiệm thu vào cổng | backup_service.dart 413 dòng + 3 platform adapter + test 608 dòng; không thêm dep | 🟢 analyze+test trên nhánh thợ | — |
| ~~`arena/ee3b8176-microview`~~ (hấp thụ PR #97) | `DOC-041-DATAGUIDE` | PACK-41: Hướng dẫn soạn pack nội dung cho người mới (docs) | ✅ đã nghiệm thu vào cổng | docs/project/HUONG-DAN-SOAN-PACK.md 326 dòng (head 2bb0255) | 🟢 analyze+test trên nhánh thợ | — |
| ~~`arena/gate-demo-microview`~~ (hấp thụ PR #91) | `AUDIT-042-IMGQA` | PACK-42: Kiểm duyệt 110 ảnh TIER 2 theo chuẩn ảnh đẹp (báo cáo — docs) | ✅ đã nghiệm thu vào cổng | docs/project/audit/BAO-CAO-ANH-TIER2.md — 110 ảnh: 0 lỗi kỹ thuật, 3 ảnh CAO + cụm cờ cần re-render (đề nghị cho owner) | 🟢 analyze+test trên nhánh thợ | — |
| ~~`arena/2e9bad60-microview`~~ (hấp thụ PR #98) | `DOC-043-RUNBOOK` | PACK-43: Runbook phát hành phiên bản mới vN (docs) | ✅ đã lên main — khôi phục từ refs/pull/98/head qua PR cổng (lần trước bị lỡ absorb) | docs/project/RELEASE-RUNBOOK.md 134 dòng + agent-logs/doc043.md | 🟢 analyze+test trên nhánh thợ | — |
| ~~`arena/9e448bd1-microview`~~ (hấp thụ PR #79) | `AUDIT-029-DATAQA` | PACK-29: Kiểm duyệt 170 bits — báo cáo audit, không sửa dữ liệu (docs) | ✅ đã nghiệm thu vào cổng | docs/project/audit/BAO-CAO-KIEM-DUYET-170-BITS.md | 🟢 analyze+test trên nhánh thợ | — |
| ~~`arena/968ef321-microview`~~ (hấp thụ PR #118) | `BIO-052-PLANTS10` | PACK-52: Thực vật quanh ta (10 bits TIER 2 — biology/plants, realm mới) | ✅ đã lên main qua cổng — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + label + starter v21/380 bits | — | — | — |
| ~~`arena/c4bb0627-microview`~~ (hấp thụ nhánh — thợ không mở PR) | `DINO-053-DINOS10` | PACK-53: Khủng long (10 bits TIER 2 — biology/dinosaurs, realm mới) | ✅ đã lên main qua cổng — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + label 'Khủng long' + starter v22/420 bits | — | — | — |
| ~~`arena/911ff464-microview`~~ (hấp thụ nhánh — thợ không mở PR) | `CUL-054-FOLKGAMES` | PACK-54: Trò chơi dân gian VN (10 bits TIER 2 — culture/folk_games, realm mới) | ✅ đã lên main qua cổng — pack + 10 webp; cổng thêm RealmId.culture 🎭 + synth 10 MP3 + label 'Trò chơi dân gian' + starter v22/420 bits | — | — | — |
| ~~`arena/0e189ffc-microview`~~ (hấp thụ PR #120) | `BIRD-055-BIRDS20` | PACK-55: Chim quanh ta 10→20 (10 bits TIER 2 — biology/birds) | ✅ đã lên main qua cổng — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + starter v21/380 bits | — | — | — |
| ~~`arena/9e90a2b0-microview`~~ (hấp thụ nhánh — thợ không mở PR) | `GEO-056-VNPLACES` | PACK-56: Địa danh Việt Nam (10 bits TIER 2 — geography/vietnam_places, realm mới) | ✅ đã lên main qua cổng — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + label 'Địa danh Việt Nam' + starter v22/420 bits | — | — | — |
| ~~`arena/0bfc4bb9-microview`~~ (hấp thụ nhánh — thợ không mở PR) | `TRA-057-VEHICLES20` | PACK-57: Xe cộ & giao thông 10→20 (10 bits TIER 2 — transport/vehicles) | ✅ đã lên main qua cổng — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + starter v22/420 bits | — | — | — |
| ~~`arena/fff8dea7-microview`~~ (hấp thụ PR #119) | `NAT-058-WEATHER20` | PACK-58: Thời tiết & bầu trời 10→20 (10 bits TIER 2 — nature/weather) | ✅ đã lên main qua cổng — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + starter v21/380 bits | — | — | — |
| ~~`arena/0a2293f1-microview`~~ (hấp thụ nhánh — thợ không mở PR) | `CUSB-059-CUSTOMBIT` | PACK-59: Custom Bit Creator MVP — phụ huynh tạo thẻ riêng (PRD 6.3, AC-26…30 — code task file mới + wire gateway) | ✅ đã lên main qua cổng — route /custom-bit + nút ➕ Home + RealmId.custom 👪 + image_picker + NSPhotoLibraryUsageDescription + render base64 + 2 test; cổng áp edit giữ custom bits khi reseed | — | — | — |
| ~~`arena/e2bc0397-microview`~~ (hấp thụ PR #129) | `FOOD-060-FRUITS20` | PACK-60: Trái cây Việt Nam 10→20 (10 bits TIER 2 — food/fruits_vietnam) | ✅ đã lên main qua cổng — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + starter v23/450 bits; bỏ edit điều phối của thợ | — | — | — |
| ~~`arena/3e3ae823-microview`~~ (hấp thụ PR #130) | `JOB-061-PROF20` | PACK-61: Nghề nghiệp 10→20 (10 bits TIER 2 — people/jobs) | ✅ đã lên main qua cổng — pack + 10 webp; cổng điền audio_vi + synth 10 MP3 + starter v23/450 bits; bỏ edit điều phối của thợ | — | — | — |
| ~~`arena/99e893e5-microview`~~ (hấp thụ PR #131) | `HOM-062-HOUSE20` | PACK-62: Đồ dùng trong nhà 10→20 (10 bits TIER 2 — home/household) | ✅ đã lên main qua cổng — pack + 10 webp slug tiếng Việt đúng mẫu; cổng điền audio_vi + synth 10 MP3 + starter v23/450 bits; bỏ edit điều phối của thợ | — | — | — |
| ~~`arena/d272b343-microview`~~ (thợ merge trực tiếp PR #132) | `AC43-063-AUDIOP2` | PACK-63: AC-43 phần 2 — ghi âm giọng cha/mẹ cho Bit (code task — file mới + wire gateway) | ✅ đã lên main @ 289a7f3 — ParentAudioService + parent_audio_screen + ưu tiên phát cha/mẹ + RECORD_AUDIO/NSMicrophone + test; cổng ghi nhận điều phối | — | — | — |
| ~~`arena/9c6bb99f-microview`~~ (hấp thụ PR #133) | `OPS-064-REPOCLEAN` | PACK-64: Dọn repo — bỏ flutter_export2605042144.txt + .idea/ (chore) | ✅ đã lên main qua cổng — xóa flutter_export2605042144.txt + .idea/ khỏi track; bỏ edit điều phối của thợ | — | — | — |
| ~~`arena/5ce4f2dd-microview`~~ (hấp thụ PR #134) | `DEP-065-CELEB` | PACK-65: Quyết định dep celebration — flame vs confetti (PRD 7.1 — báo cáo + áp quyết định) | ✅ đã lên main qua cổng — GIỮ confetti (flame quá nặng cho pháo giấy 2–3s) + sửa PRD 7.1 + báo cáo; cổng cập nhật kanban | — | — | — |
| ~~`arena/8e3e44a6-microview`~~ (hấp thụ PR #149) | `SEA-066-SEA20` | PACK-66: Động vật biển & đại dương 10→20 (10 bits TIER 2 — biology/sea_creatures) | ✅ đã lên main qua cổng PR #163 — pack + 10 webp; cổng synth 10 MP3 + starter v25/660 bits | — | — | — |
| ~~`arena/6b5d1622-microview`~~ (hấp thụ PR #144) | `EURO-067-EUROPE20` | PACK-67: Quốc gia châu Âu 10→20 (10 bits TIER 2 — geography/europe_countries) | ✅ đã lên main qua cổng PR #162 — pack + 10 webp; cổng synth 10 MP3 + starter v24/630 bits | — | — | — |
| ~~`arena/46560e3b-microview`~~ (hấp thụ PR #138) | `WFIG-068-WORLDFIG20` | PACK-68: Nhân vật nổi tiếng thế giới 10→20 (10 bits TIER 2 — history/world_figures) | ✅ đã lên main qua cổng PR #162 — pack + 10 webp; cổng synth 10 MP3 + starter v24/630 bits | — | — | — |
| ~~`arena/198b3489-microview`~~ (hấp thụ PR #143) | `SPACE-069-SPACE20` | PACK-69: Vũ trụ & không gian 10→20 (10 bits TIER 2 — science/space) | ✅ đã lên main qua cổng PR #162 — pack + 10 webp; cổng synth 10 MP3 + starter v24/630 bits | — | — | — |
| ~~`arena/0d569cb6-microview`~~ (hấp thụ PR #142) | `REP-070-REPT20` | PACK-70: Bò sát 10→20 (10 bits TIER 2 — biology/reptiles) | ✅ đã lên main qua cổng PR #163 — pack + 10 webp; cổng synth 10 MP3 + starter v25/660 bits | — | — | — |
| ~~`arena/840690ab-microview`~~ (hấp thụ PR #146) | `LMK-071-LANDMARK20` | PACK-71: Công trình nổi tiếng thế giới 10→20 (10 bits TIER 2 — geography/landmarks) | ✅ đã lên main qua cổng PR #162 — pack + 10 webp; cổng synth 10 MP3 + starter v24/630 bits | — | — | — |
| ~~`arena/813d889f-microview`~~ (hấp thụ PR #137) | `WTALE-072-WORLDTALE20` | PACK-72: Truyện cổ tích thế giới 10→20 (10 bits TIER 2 — literature/world_fairy_tales) | ✅ đã lên main qua cổng PR #162 — pack + 10 webp; cổng synth 10 MP3 + starter v24/630 bits | — | — | — |
| ~~`arena/c5f557c0-microview`~~ (hấp thụ PR #140) | `PLA-073-PLANTS20` | PACK-73: Thực vật quanh ta 10→20 (10 bits TIER 2 — biology/plants) | ✅ đã lên main qua cổng PR #162 — pack + 10 webp; cổng synth 10 MP3 + starter v24/630 bits | — | — | — |
| ~~`arena/21f2d725-microview`~~ (hấp thụ PR #147) | `DINO-074-DINOS20` | PACK-74: Khủng long 10→20 (10 bits TIER 2 — biology/dinosaurs) | ✅ đã lên main qua cổng PR #162 — pack + 10 webp; cổng synth 10 MP3 + starter v24/630 bits | — | — | — |
| ~~`arena/7db6ab8c-microview`~~ (hấp thụ PR #151) | `FOLK-075-FOLK20` | PACK-75: Trò chơi dân gian VN 10→20 (10 bits TIER 2 — culture/folk_games) | ✅ đã lên main qua cổng PR #162 — pack + 10 webp; cổng synth 10 MP3 + starter v24/630 bits | — | — | — |
| ~~`arena/94acb192-microview`~~ (hấp thụ PR #141) | `VNP-076-VNPLACES20` | PACK-76: Địa danh Việt Nam 10→20 (10 bits TIER 2 — geography/vietnam_places) | ✅ đã lên main qua cổng PR #162 — pack + 10 webp; cổng synth 10 MP3 + starter v24/630 bits | — | — | — |
| — | `DOC-077-DOCSREFRESH` | PACK-77: Cập nhật README cho phụ huynh (docs-only) | 📬 trống — đợt 8 xuất 2026-12-13 | — | — | — |
| — | `AUDIT-078-IMGQA2` | PACK-78: Đo % chủ thể + contrast 100 ảnh TIER 2 mới đợt 6+7 (báo cáo — docs, không sửa ảnh) | 📬 trống — đợt 8 xuất 2026-12-13 | — | — | — |
| ~~`arena/90d48e45-microview`~~ (hấp thụ PR #156) | `ANA-079-ANAT20` | PACK-79: Cơ quan trong cơ thể 10→20 (10 bits TIER 2 — anatomy/body_parts) | ✅ đã lên main qua cổng PR #163 — pack + 10 webp; cổng synth 10 MP3 + starter v25/660 bits | — | — | — |
| ~~`arena/be9a0535-microview`~~ (hấp thụ PR #152) | `BODY-080-BODYP20` | PACK-80: Bộ phận cơ thể ngoài 10→20 (10 bits TIER 2 — anatomy/body_parts) | ✅ đã lên main qua cổng PR #162 — pack + 10 webp; cổng synth 10 MP3 + starter v24/630 bits | — | — | — |
| ~~`arena/729a3692-microview`~~ (hấp thụ PR #153) | `CON-081-CONCPT20` | PACK-81: Khái niệm khoa học gần gũi 10→20 (10 bits TIER 2 — science/concepts) | ✅ đã lên main qua cổng PR #162 — pack + 10 webp; cổng synth 10 MP3 + starter v24/630 bits | — | — | — |
| ~~`arena/e2d1f1ed-microview`~~ (hấp thụ PR #164) | `SCI-082-SCINAT20` | PACK-82: Hiện tượng tự nhiên quanh bé 10→20 (10 bits TIER 2 — science/concepts) | ✅ đã lên main qua cổng PR #165 — pack + 10 webp; cổng synth 10 MP3 + starter v26/670 bits | — | — | — |
| ~~`arena/8e394eb1-microview`~~ (hấp thụ PR #154) | `LIT-083-VIETTAL20` | PACK-83: Truyện cổ tích Việt Nam — bộ 1 10→20 (10 bits TIER 2 — literature/vietnamese_fairy_tales) | ✅ đã lên main qua cổng PR #162 — pack + 10 webp; cổng synth 10 MP3 + starter v24/630 bits | — | — | — |
| ~~`arena/b6a0a848-microview`~~ (hấp thụ PR #160) | `TAL-084-VIETTALB` | PACK-84: Truyện cổ tích Việt Nam — bộ 2 10→20 (10 bits TIER 2 — literature/vietnamese_fairy_tales) | ✅ đã lên main qua cổng PR #162 — pack + 10 webp; cổng synth 10 MP3 + starter v24/630 bits | — | — | — |
| ~~`arena/19930170-microview`~~ (hấp thụ PR #155) | `MATH-085-SHAPE20` | PACK-85: Hình học & khối 10→20 (10 bits TIER 2 — mathematics/numbers_shapes) | ✅ đã lên main qua cổng PR #162 — pack + 10 webp; cổng synth 10 MP3 + starter v24/630 bits | — | — | — |
| ~~`arena/9169b63a-microview`~~ (hấp thụ PR #157) | `NSHA-086-NUM20` | PACK-86: Số 11–20 10→20 (10 bits TIER 2 — mathematics/numbers_shapes) | ✅ đã lên main qua cổng PR #162 — pack + 10 webp; cổng synth 10 MP3 + starter v24/630 bits | — | — | — |
| ~~`arena/52f38e0d-microview`~~ (hấp thụ PR #159) | `PRO-087-PROF20` | PACK-87: Nghề nghiệp 10→20 (10 bits TIER 2 — people/jobs) | ✅ đã lên main qua cổng PR #162 — pack + 10 webp; cổng synth 10 MP3 + starter v24/630 bits | — | — | — |
| ~~`arena/659d1443-microview`~~ (hấp thụ PR #158) | `ALP-088-DIGRAPH` | PACK-88: Chữ ghép tiếng Việt 10→20 (10 bits TIER 2 — language/vietnamese_alphabet) | ✅ đã lên main qua cổng PR #162 — pack + 10 webp; cổng synth 10 MP3 + starter v24/630 bits | — | — | — |
| ~~`arena/0a0d6f25-microview`~~ (hấp thụ PR #161) | `ALP-089-ALPHAFIN` | PACK-89: Hoàn thiện bảng chữ cái tiếng Việt 10→20 (10 bits TIER 2 — language/vietnamese_alphabet) | ✅ đã lên main qua cổng PR #162 — pack + 10 webp; cổng synth 10 MP3 + starter v24/630 bits | — | — | — |
| — | `FEAT-090-CROPFALL` | PACK-90: AC-26: fallback manual crop cho Custom Bit Creator (PRD — code task) | 📬 trống — đợt 9 xuất 2026-12-13 | — | — | — |
| — | `FEAT-091-PARPREV` | PACK-91: AC-24: phụ huynh xem trước cả 10 levels (PRD — code task) | 📬 trống — đợt 9 xuất 2026-12-13 | — | — | — |
| — | `BRAND-092-APPICON` | PACK-92: App icon Android/iOS/web (master 1024 + script gen — không thêm package) | 📬 trống — đợt 9 xuất 2026-12-13 | — | — | — |
| — | `CHORE-093-LOTTIE` | PACK-93: Dọn dependency lottie không dùng (chore — pubspec) | 📬 trống — đợt 9 xuất 2026-12-13 | — | — | — |
| — | `DOC-094-THOGUIDE` | PACK-94: Hướng dẫn thợ mới 1 trang (docs-only) | 📬 trống — đợt 9 xuất 2026-12-13 | — | — | — |
| — | `AUDIT-095-DATAQA` | PACK-95: Audit dữ liệu 450 bits: trùng/tồn tại/facts/realm (báo cáo — docs) | 📬 trống — đợt 9 xuất 2026-12-13 | — | — | — |
| ~~`arena/63e92bb1-microview`~~ (hấp thụ PR #175) | `AUDIT-096-IMGQA3` | PACK-96: Audit 220 ảnh TIER 2 mới đợt 8+9: % chủ thể + contrast (báo cáo — docs, không sửa ảnh) | ✅ đã lên main qua cổng PR #178 — báo cáo 706 dòng `BAO-CAO-ANH-MOI-DOT8-9.md` | — | — | — |
| ~~`arena/e96d0746-microview`~~ (hấp thụ PR #174) | `FEAT-097-SESAUTOPAUSE` | PACK-97: AC-46: session interrupted → auto-pause + resume từ Bit tiếp theo (code task) | ✅ đã lên main qua cổng PR #178 — auto-pause + overlay "Tiếp tục học?" + resume Bit kế + test 379 dòng | — | — | — |
| ~~`arena/7d7a4139-microview`~~ (hấp thụ PR #173) | `FEAT-098-LOWBATT` | PACK-98: AC-47: toast pin yếu <10% khi vào session (code task nhỏ) | ✅ đã lên main qua cổng PR #178 — toast "Pin yếu" <10% + battery_plus ^7.0.0 + test 127 dòng | — | — | — |
| ~~`arena/da7ffd42-microview`~~ (hấp thụ PR #176) | `FEAT-099-IMGPLACEHOLDER` | PACK-99: AC-42: ảnh corrupt/missing → placeholder + tên, session tiếp tục (code task) | ✅ đã lên main qua cổng PR #178 — placeholder pastel + tên bit + preload đúng nguồn TIER 2/base64 + test 278 dòng | — | — | — |
| — | `FEAT-100-SKIPDAY` | PACK-100: AC-35: option 'Bỏ qua hôm nay' (no penalty) (code task) | 📬 trống — đợt 10 xuất 2026-12-13 | — | — | — |
| ~~`arena/8eaf5439-microview`~~ (hấp thụ PR #177) | `DOC-101-RELEASEQA` | PACK-101: Chạy RELEASE-QA-CHECKLIST cho v0.2.0 → báo cáo QA (docs) | ✅ đã lên main qua cổng PR #178 — BÁO-CAO-QA-v0.2.0.md: tổng BLOCKED trung thực (15/15 dòng cần thiết bị) + 3 finding F1–F3 docs/PWA | — | — | — |

## Mã việc & quyết định nhận việc

Xem `docs/project/MA-VIEC-KHOP-LENH.md` (chỉ cổng vận hành phần đóng việc).
Agent phụ trước khi nhận: `grep '<MÃ VIỆC>' docs/project/AGENT-SYNC.md` +
`git log --oneline --all --grep='<MÃ VIỆC>'` — **không có dòng → nhận ·
🟡/⏳/🚫 → đã có người làm, KHÔNG nhận · ✅ → đừng làm lại · 😴 → nhận lại được**.
Bước 0 KHAI BÁO DANH TÍNH bắt buộc: câu đầu của báo cáo đầu tiên phải là
`EM NHẬN <MÃ VIỆC> — nhánh <nhánh-của-em>` — không khai báo ⇒ REJECT.

## Trạng thái backlog để chia việc (đọc từ kanban.md — nguồn chân lý sản phẩm)

- P1-9 phần 2 — nhắc per-category (slot giờ toàn cục hiện tại)
- AC-25 — parent edit Intelligence levels (IntelligenceScreen có sẵn, đang chỉ xem)
- Nội dung: 10→20 bits/mục (Doman) + realm mới (Khoa học, Toán học, Giải phẫu…)
- AC-26 (notes), AC-24 nâng cấp (AC-43 phần 2 audio cha/mẹ → THƯ-63 đợt thư 7)
- TIER 2 HD (khi >100 bits — quyết định đã ghi kanban)
