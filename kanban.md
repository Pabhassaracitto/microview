- [x] **Khung điều phối đa-agent** (tham chiếu AGENT-SYNC.md dự án In4Up) — `docs/project/AGENT-SYNC.md` (nhánh cổng + luật + bảng tiến độ) + `docs/project/TASK-PACKS.md` (4 pack: P1-9p2 / AC-25 / SCIENCE10 / TESTS) + agent-logs/ — PR #23; **nâng cấp kế thừa In4Up (PR #24): mã việc 4 chỗ khớp lệnh (`RMND-001/INTEL-002/SCI-003/TEST-004`), Bước 0 KHAI BÁO DANH TÍNH bắt buộc, 2 lệnh kiểm mã trùng + bảng quyết định nhận việc, `MA-VIEC-KHOP-LENH.md` quy trình đóng việc chỉ-cổng + chống nhiễu nhánh stale 48h + **mục 5: main LUÔN TUYẾN TÍNH — mọi PR vào main/worker→cổng chỉ --rebase, cấm merge commit (PR #29 là lượt đầu áp dụng); đã dọn 2 nhánh thợ đã nghiệm thu**; **cổng máy `tool/ma_viec_guard.py` 6 phép kiểm chạy ĐẦU TIÊN trong CI mọi push/PR — đã thử phá 5/5 kiểu đều ĐỎ + phục hồi xanh + nhánh trống xanh (PR #25)**; cổng bắt lỗi thật ngay lần đầu: kanban thiếu card 4 mã việc → đã thêm 4 card
- [x] **P1-7 đợt 6: 60 bits — MỐC Doman cả 6 danh mục ≥10** — +8 bits (Đom đóm, Dế, Gấu Bắc Cực, Ngựa Vằn, Lào, Mông Cổ, Harmonica, Sáo Trúc); `starter_pack_version` 8 — PR #22
- [x] **P1-7 đợt 5: 52 bits** — paintings 10 + figures_vietnam 10 (mốc Doman ≥10/bộ thẻ) + Đàn tranh; `starter_pack_version` 7 — PR #21
- [x] **AC-24: Intelligence Program View** — route /intelligence (icon 🎓 AppBar): parent xem Level x/10 + progress bar + lượt xem từng bit (AC-25 edit → P2) — PR #21
- [x] **P1-5 hoàn thành: Validation Pipeline 6 tiêu chí** *(PRD 2.1 — AC-01/02/03)* — CI gate build-time (`scripts/validate_flashcards.py`: resolution ≥1024 / nền trắng FAIL<75% WARN<90% / tên đặc trưng+unique / contrast FAIL<1.5 WARN<4.5 / tồn tại asset) + `ValidationService` web-safe ([3] tên, [4] MỚI MẺ 7 ngày per-child, AC-02 metadata cho custom bit — UI wiring lúc P2 upload) + 7 unit test; pipeline tự phát hiện + sửa 6 ảnh lỗi (ve sầu flood-fill nền, cờ VN đệm 0.45, sáo ×0.72, 24 ảnh chuẩn hóa viền 0.80) — PR #19
- [x] `RMND-001-PER-CATEGORY` — PACK-1 nhắc per-category — thợ PR #26 nghiệm thu ✅ + gateway wire main.dart (PR #28) *(từ đây mỗi danh mục có 3 slot giờ riêng)*
- [x] `INTEL-002-EDIT-LEVELS` — PACK-2 parent edit Intelligence Level — thợ PR #27 nghiệm thu ✅ (AC-25 xong)
- [x] `SCI-003-SCIENCE-PACK` — PACK-3 pack 10 bits Khoa học — thợ PR #34 nghiệm thu ✅ (**70 bits / v8**; 6 ảnh FAIL nền trắng → cổng đệm trắng chuẩn AC-03 như cờ VN; synth 10 MP3 piper + hợp nhất + bump v7→8; thợ từng push nhầm 4 commit TEST-004 → cổng rebase drop, giữ bản chính thức)
- [x] `ANAT-006-BODY` — PACK-6 10 bits Cơ thể người — thợ PR #37 nghiệm thu ✅ (v9; 4 ảnh đệm trắng AC-03)
- [x] `LANG-007-ALPHABET` — PACK-7 10 bits Chữ cái Việt — thợ PR #39 nghiệm thu ✅ (v9; đọc đúng bảng quyết định mới 🟡 = nhận)
- [x] `LIT-008-STORIES` — PACK-8 10 bits Truyện cổ tích VN — thợ PR #38 nghiệm thu ✅ (v9; 4 ảnh đệm trắng + cay_tre tối vùng chủ đề ×0.65 cho contrast)
- [x] `MATH-005-NUMBERS` — PACK-5 10 bits Toán học số & hình — thợ PR #40 nghiệm thu ✅ (v9)
- **Hợp nhất 4 pack (PR #37–#40): 110 bits / v9** — cổng synth 40 MP3 piper + RealmInfo 4 realm mới (🧮 Toán học / 🧍 Cơ thể người / 🔤 Tiếng Việt / 📖 Văn học) + 4 label + pubspec 4 dir + bump v8→9
- [x] `INS-009-INSECTS20` — PACK-9 Côn trùng 10→20 *(✅ nghiệm thu (hấp thụ PR #46))*
- [x] `MAM-010-MAMMALS20` — PACK-10 Động vật có vú 10→20 *(✅ nghiệm thu (hấp thụ PR #49))*
- [x] `GEO-011-COUNTRIES20` — PACK-11 Quốc gia châu Á 10→20 *(✅ nghiệm thu (hấp thụ PR #47))*
- [x] `MUS-012-INSTR20` — PACK-12 Nhạc cụ 10→20 *(✅ nghiệm thu — hấp thụ PR #48)*
- [x] `ART-013-PAINT20` — PACK-13 Hội họa 10→20 *(✅ nghiệm thu (hấp thụ PR #51))*
- [x] `HIS-014-FIGURES20` — PACK-14 Nhân vật lịch sử VN 10→20 *(✅ nghiệm thu (hấp thụ PR #50))*
- [x] `TIER2-015-ONDEMAND` — PACK-15 ảnh HD on-demand + cache *(✅ nghiệm thu (hấp thụ PR #45 — wire BitCard + deploy-web))*
- [x] `TEST-004-ENGINE` — PACK-4 unit test engine/lifecycle — thợ PR #30 nghiệm thu ✅ (37 test; 4 bug nhẹ: [1] getPhase 31+ archived — ĐÃ FIX khớp enum doc + un-skip test, [2] extendRetirement dọn hàng đợi pending — ĐÃ FIX + test mới, [3] cancel() giữ `_bits` — quyết giữ nguyên + ghi chú code, [4] guard [6] false-positive — ĐÃ FIX `8e270bb` scope log-PR-dem-ve)
- [x] **P1-9 phần 2 hoàn thành** *(PRD 6.5)* — nhắc per-category: thợ RMND-001 (PR #26) + gateway wire (PR #28) — slot giờ từng danh mục, ScheduleScreen chỉnh riêng
- [x] **P1-7 phần 2 đợt 1: 18 bits / 5 realm** — +7 bits mới: Nghệ thuật (paintings: Mona Lisa, Đêm đầy sao, Tiếng thét, Cô gái đeo khuyên trân châu) + Lịch sử (figures_vietnam: Hai Bà Trưng, Trần Hưng Đạo, Quang Trung); ảnh AI nền trắng 1024²; `starter_pack_version` 3 — hồ sơ sẵn có TỪ KÍCH HOẠT danh mục mới (AC-22); realm_data thêm music + art — PR #16
- [x] **P1-6 hoàn chỉnh cho web** — flutter_tts không có bản web (MissingPluginException → im lặng) → `TtsService` facade conditional import: web = Web Speech API (giọng vi ưu tiên, rate 0.8), native = flutter_tts — PR #16
- [x] Deploy verify webp đối chiếu trực tiếp starter_pack.json (18 ảnh phải nằm đúng trong build) — PR #17
- [x] **P1-6 phần 2 hoàn thành: audio MP3 ghi sẵn giọng Việt** — 26 MP3 (piper vi_VN-vais1000-medium, tổng 103KB); `AudioService` (just_audio) ưu tiên audio ghi sẵn, lỗi → fallback TTS (AC-28); TTS web unlock trong gesture đầu — PR #18. *Firefox Android không có TTS engine → MP3 là đường chính*
- [x] **P1-7 phần 2 đợt 2: 26 bits / 6 danh mục** — +8 bits (châu chấu, ong mật, gấu trúc, sư tử, Thái Lan, Trung Quốc, violin, trống); `starter_pack_version` 4 — PR #18
- [ ] **P1-7 phần 2 (tiếp): 60 → 300 bits** — ✅ **CẢ 6 danh mục đạt ≥10 bits (mốc Doman đầy đủ)**: insects 10, mammals 10, countries 10, instruments 10, paintings 10, figures_vietnam 10. Bước tiếp: mở rộng mỗi mục 10→20 (Doman cho phép 20/bộ) + realm mới: mathematics/anatomy/science/language/literature; pipeline ổn định (~15 phút/bit)
- [ ] **Quyết định kiến trúc asset (2026-12-09)** — bundle hiện 36 bits ≈ 1MB (TB 22KB/ảnh webp q82 + 4KB/mp3); chiếu 300 bits ≈ 8MB — vẫn nhẹ, KHÔNG tối ưu thêm (q70 chỉ tiết kiệm 30%, hỏng chất lượng "đi vào tiềm thức" mà user khen). **Chấp nhận 2 TIER theo đề xuất user:** TIER 1 offline trong app (như hiện tại — session không chờ mạng) + **TIER 2 HD on-demand khi vượt ~100 bits** (webp 1440² q90 ~200KB/ảnh host GitHub Pages `/hd/`, JSON thêm `image_hd`, tải ngầm sau session + cache, mất mạng → TIER 1, cài đặt "Tải HD khi có Wi-Fi"). Trigger triển khai: bundle > ~4-5MB
- [x] **P1-8 · Single child profile** *(PRD 10 Phase 1)* — createProfile chỉ 1 hồ sơ (đã có → activate lại, không tạo trùng); UI chỉ cho tạo khi chưa có — PR #20
- [x] **P1-10 · Error Handling cơ bản** *(PRD 8)* — AC-42 ✅ (có sẵn: placeholder + tên), AC-43 ✅ (audio thiếu → TTS fallback → silent, có sẵn + cancel()), AC-46 ✅ (mới: auto-pause khi app ẩn/cuộc gọi → resume khi quay lại; thoát session → cancel() hủy timer+audio) — PR #20

## 📬 Đợt thư 3 — 14 thư xuất 2026-12-10 (sau release Android v0.1.0) — chờ thợ nhận

- [x] `BIO-016-SEA20` (THƯ-16) — PACK-16: Động vật biển & đại dương (10 bits TIER 2 — biology/sea_creatures) *(🟡 thợ giữ chỗ — PR #66)* *(✅ nghiệm thu (hấp thụ PR #66) — v17)*
- [x] `TRA-017-VEHICLES` (THƯ-17) — PACK-17: Xe cộ & giao thông (10 bits TIER 2 — transport/vehicles, realm mới) *(✅ nghiệm thu (hấp thụ PR #69) — realm 🚗 mới, v16)*
- [x] `NAT-018-WEATHER` (THƯ-18) — PACK-18: Thời tiết & bầu trời (10 bits TIER 2 — nature/weather, realm mới) *(✅ nghiệm thu (hấp thụ PR #70) — realm 🌦️ mới, v16)*
- [x] `FOOD-019-FRUITSVN` (THƯ-19) — PACK-19: Trái cây Việt Nam (10 bits TIER 2 — food/fruits_vietnam, realm mới) *(✅ nghiệm thu (hấp thụ PR #67) — realm 🍎 mới, v16)*
- [x] `JOB-020-PROFESSIONS` (THƯ-20) — PACK-20: Nghề nghiệp (10 bits TIER 2 — people/jobs, realm mới) *(✅ nghiệm thu (hấp thụ PR #68) — realm 🧑‍🍳 mới, v16)*
- [x] `HOM-021-HOUSEHOLD` (THƯ-21) — PACK-21: Đồ dùng trong nhà (10 bits TIER 2 — home/household, realm mới) *(✅ hấp thụ PR #74 qua cổng — CI xanh; cổng điền audio_vi + synth 10 MP3)*
- [x] `BIRD-022-BIRDS20` (THƯ-22) — PACK-22: Chim quanh ta (10 bits TIER 2 — biology/birds) *(✅ nghiệm thu (hấp thụ PR #76) — category birds, v16)*
- [x] `VALID-023-PACKCHECK` (THƯ-23) — PACK-23: tool/validate_packs.py — validator nội dung bits tự động (code task) *(🟡 thợ giữ chỗ — PR #71)* *(✅ nghiệm thu (hấp thụ PR #71) — tool PASS 290 bits)*
- [x] `PST-024-PROBLEMSOLVING` (THƯ-24) — PACK-24: Problem Solving Mode PRD 5 (code task — lib file mới + test) *(✅ hấp thụ PR #73 qua cổng — CI xanh; cổng wire route + nút home)*
- [x] `PREF-025-PREFETCH` (THƯ-25) — PACK-25: Tier2 prefetch tải ngầm sau session (code task — file mới + test) *(✅ hấp thụ PR #77 qua cổng — CI xanh; cổng wire gọi sau session)*
- [x] `WTST-026-WIDGETTESTS` (THƯ-26) — PACK-26: Widget test 3 màn chính (test-only) *(🟡 thợ giữ chỗ — PR #80)* *(✅ nghiệm thu (hấp thụ PR #80))*
- [x] `DOC-027-INSTALLGUIDE` (THƯ-27) — PACK-27: Hướng dẫn cài APK v0.1.0 cho phụ huynh (docs) *(✅ nghiệm thu (hấp thụ PR #78) — HUONG-DAN-CAI-DAT-APK.md)*
- [x] `QA-028-CHECKLIST` (THƯ-28) — PACK-28: Checklist QA thủ công từng release + khung QA v0.1.0 (docs) *(✅ nghiệm thu (hấp thụ PR #83))*
- [x] `AUDIT-029-DATAQA` (THƯ-29) — PACK-29: Kiểm duyệt 170 bits — báo cáo audit, không sửa dữ liệu (docs) *(🟡 thợ giữ chỗ — PR #79)* *(✅ nghiệm thu (hấp thụ PR #79))*

- [x] **Hợp nhất đợt thư 3 phần 1 (2026-12-10): 220 bits / v16** — 5 pack TIER 2 hấp thụ (+50 bits mới) + synth 50 MP3 + 4 realm mới (transport/nature/food/people) + 5 category label + ci.yml dump tên test đỏ qua annotations

## 📬 Đợt thư 4 — 14 thư xuất 2026-12-10 — chờ thợ nhận

- [x] `GEO-030-EUROPE20` (THƯ-30) — PACK-30: Quốc gia châu Âu (10 bits TIER 2 — geography/europe_countries) *(✅ nghiệm thu (hấp thụ PR #87) — v17)*
- [x] `LIT-031-WORLDTALES` (THƯ-31) — PACK-31: Truyện cổ tích thế giới (10 bits TIER 2 — literature/world_fairy_tales) *(✅ hấp thụ PR #86 — 300 bits / v18)*
- [x] `HIS-032-WORLDFIG` (THƯ-32) — PACK-32: Nhân vật nổi tiếng thế giới (10 bits TIER 2 — history/world_figures) *(✅ nghiệm thu (hấp thụ PR #84) — v17)*
- [x] `SCI-033-SPACE` (THƯ-33) — PACK-33: Vũ trụ & không gian (10 bits TIER 2 — science/space) *(✅ nghiệm thu (hấp thụ PR #85) — cổng fix 4 ảnh, v17)*
- [x] `BIO-034-REPTILES` (THƯ-34) — PACK-34: Bò sát (10 bits TIER 2 — biology/reptiles) *(✅ nghiệm thu (hấp thụ PR #88) — v17)*
- [x] `GEO-035-LANDMARKS` (THƯ-35) — PACK-35: Công trình nổi tiếng thế giới (10 bits TIER 2 — geography/landmarks) *(✅ nghiệm thu (hấp thụ PR #89) — v17)*
- [x] `LAN-036-ALPHABET2` (THƯ-36) — PACK-36: Chữ cái Việt 10→20 (10 bits TIER 2 — language/vietnamese_alphabet) *(✅ nghiệm thu (hấp thụ PR #90) — chữ cái 10→20 trọn bộ, v17)*
- [x] `SETT-037-SETTINGS` (THƯ-37) — PACK-37: Màn Cài đặt cho phụ huynh (code task — file mới + wire gateway) *(✅ hấp thụ PR #100 qua cổng)*
- [x] `SLOT-044-PERCAT` (THƯ-44) — PACK-44: Nhắc per-category — P1-9 phần 2 (code task — file mới + wire gateway) *(⏳ PR #106 giữ chỗ — chờ push nội dung)* *(✅ hấp thụ PR #106 qua cổng — cổng wire rotation)*
- [x] `VIMG-045-IMGVALID` (THƯ-45) — PACK-45: tool/validate_images.py — kiểm ảnh TIER 2 tồn tại + nền trắng ≥75% (code task — lấp điểm mù CI) *(✅ hấp thụ PR #107 qua cổng)*
- [x] `AUDIT-046-SUBJRATIO` (THƯ-46) — PACK-46: Đo % chủ thể 80 ảnh TIER 2 đợt thư 4 theo chuẩn ảnh đẹp (báo cáo — docs) *(✅ hấp thụ PR #125 qua cổng — 18 đạt / 50 thấp / 12 cao)*
- [x] `SCI-047-CONCEPTS20` (THƯ-47) — PACK-47: Khái niệm khoa học 10→20 (10 bits TIER 2 — science/concepts) *(✅ hấp thụ PR #108 qua cổng)*
- [x] `MATH-048-NUMBERS20` (THƯ-48) — PACK-48: Số & hình học 10→20 (10 bits TIER 2 — mathematics/numbers_shapes) *(✅ hấp thụ PR #111 qua cổng)*
- [x] `ANAT-049-BODYPARTS20` (THƯ-49) — PACK-49: Bộ phận cơ thể 10→20 (10 bits TIER 2 — anatomy/body_parts) *(✅ hấp thụ PR #112 qua cổng)*
- [x] `LIT-050-VNFAIRY20` (THƯ-50) — PACK-50: Truyện cổ tích Việt Nam 10→20 (10 bits TIER 2 — literature/vietnamese_fairy_tales) *(✅ hấp thụ PR #115 qua cổng — synth 10 MP3 + starter v20)*
- [x] `INTE-051-EDITLEVELS` (THƯ-51) — PACK-51: AC-25 — phụ huynh sửa nội dung Intelligence levels (code task — file mới + wire gateway) *(✅ hấp thụ PR #109 qua cổng)*
- [x] `BIO-052-PLANTS10` (THƯ-52) — PACK-52: Thực vật quanh ta (10 bits TIER 2 — biology/plants, realm mới) *(✅ hấp thụ PR #118 qua cổng — synth 10 MP3 + label + starter v21)*
- [x] `DINO-053-DINOS10` (THƯ-53) — PACK-53: Khủng long (10 bits TIER 2 — biology/dinosaurs, realm mới) *(✅ hấp thụ nhánh c4bb0627 qua cổng PR #126 — synth 10 MP3 + label + starter v22)*
- [x] `CUL-054-FOLKGAMES` (THƯ-54) — PACK-54: Trò chơi dân gian VN (10 bits TIER 2 — culture/folk_games, realm mới) *(✅ hấp thụ nhánh 911ff464 qua cổng PR #126 — RealmId.culture 🎭 + synth 10 MP3 + starter v22)*
- [x] `BIRD-055-BIRDS20` (THƯ-55) — PACK-55: Chim quanh ta 10→20 (10 bits TIER 2 — biology/birds) *(✅ hấp thụ PR #120 qua cổng — synth 10 MP3 + starter v21)*
- [x] `GEO-056-VNPLACES` (THƯ-56) — PACK-56: Địa danh Việt Nam (10 bits TIER 2 — geography/vietnam_places, realm mới) *(✅ hấp thụ nhánh 9e90a2b0 qua cổng PR #126 — synth 10 MP3 + label + starter v22)*
- [x] `TRA-057-VEHICLES20` (THƯ-57) — PACK-57: Xe cộ & giao thông 10→20 (10 bits TIER 2 — transport/vehicles) *(✅ hấp thụ nhánh 0bfc4bb9 qua cổng PR #126 — synth 10 MP3 + starter v22)*
- [x] `NAT-058-WEATHER20` (THƯ-58) — PACK-58: Thời tiết & bầu trời 10→20 (10 bits TIER 2 — nature/weather) *(✅ hấp thụ PR #119 qua cổng — synth 10 MP3 + starter v21)*
- [x] **Fix dữ liệu cổng (2026-12-11): household 10 bits bị rời khỏi starter từ THƯ-21 (asset + MP3 có, bits thiếu)** — re-merge 10 bits + RealmId.home ('Trong nhà' 🏠) + label 'Đồ dùng trong nhà' → starter 380 bits / v21
- [x] `CUSB-059-CUSTOMBIT` (THƯ-59) — PACK-59: Custom Bit Creator MVP — phụ huynh tạo thẻ riêng (PRD 6.3, AC-26…30 — code task file mới + wire gateway) *(✅ hấp thụ nhánh 0a2293f1 qua cổng PR #126 — /custom-bit + ➕ + realm custom + image_picker)*
- [x] `STAT-038-STATS` (THƯ-38) — PACK-38: Dashboard thống kê thật (code task — P1-1, file mới + wire gateway) *(✅ hấp thụ PR #95 — wire StatsPanel vào Home)*
- [x] `APPI-039-APPICON` (THƯ-39) — PACK-39: Icon app MicroView (code task — asset icon + wire gateway) *(✅ hấp thụ PR #96)*
- [x] `EXPO-040-BACKUP` (THƯ-40) — PACK-40: Xuất dữ liệu backup JSON (code task — file mới + wire gateway) *(✅ hấp thụ PR #94)*
- [x] `DOC-041-DATAGUIDE` (THƯ-41) — PACK-41: Hướng dẫn soạn pack nội dung cho người mới (docs) *(✅ hấp thụ PR #97)*
- [x] `AUDIT-042-IMGQA` (THƯ-42) — PACK-42: Kiểm duyệt 110 ảnh TIER 2 theo chuẩn ảnh đẹp (báo cáo — docs) *(✅ nghiệm thu (hấp thụ PR #91) — BAO-CAO-ANH-TIER2.md)*
- [x] `DOC-043-RUNBOOK` (THƯ-43) — PACK-43: Runbook phát hành phiên bản mới vN (docs) *(✅ khôi phục từ refs/pull/98/head qua PR cổng — nội dung thực sự lên main)*

## 📬 Đợt thư 7 — xuất 2026-12-13 (main @ 23ac97b = 420 bits / v22)

- [x] `FOOD-060-FRUITS20` (THƯ-60) — PACK-60: Trái cây Việt Nam 10→20 (10 bits TIER 2 — food/fruits_vietnam) *(✅ hấp thụ PR #129 qua cổng PR #135 — synth 10 MP3 + starter v23)*
- [x] `JOB-061-PROF20` (THƯ-61) — PACK-61: Nghề nghiệp 10→20 (10 bits TIER 2 — people/jobs) *(✅ hấp thụ PR #130 qua cổng PR #135 — synth 10 MP3 + starter v23)*
- [x] `HOM-062-HOUSE20` (THƯ-62) — PACK-62: Đồ dùng trong nhà 10→20 (10 bits TIER 2 — home/household) *(✅ hấp thụ PR #131 qua cổng PR #135 — synth 10 MP3 + starter v23)*
- [x] `AC43-063-AUDIOP2` (THƯ-63) — PACK-63: AC-43 phần 2 — ghi âm giọng cha/mẹ cho Bit (code task — file mới + wire gateway) *(✅ thợ merge trực tiếp PR #132 vào main — ParentAudioService + ưu tiên phát cha/mẹ)*
- [x] `OPS-064-REPOCLEAN` (THƯ-64) — PACK-64: Dọn repo — bỏ flutter_export2605042144.txt + .idea/ (chore) *(✅ hấp thụ PR #133 qua cổng PR #135)*
- [x] `DEP-065-CELEB` (THƯ-65) — PACK-65: Quyết định dep celebration — flame vs confetti (PRD 7.1 — báo cáo + áp quyết định) *(✅ hấp thụ PR #134 qua cổng — giữ confetti + sửa PRD 7.1)*

## 📬 Đợt thư 8 — xuất 2026-12-13 (main @ 240442b = 450 bits / v23)

- [x] `SEA-066-SEA20` (THƯ-66) — PACK-66: Động vật biển & đại dương 10→20 (10 bits TIER 2 — biology/sea_creatures) *(✅ hấp thụ PR #149 qua cổng #163)*
- [x] `EURO-067-EUROPE20` (THƯ-67) — PACK-67: Quốc gia châu Âu 10→20 (10 bits TIER 2 — geography/europe_countries) *(✅ hấp thụ PR #144 qua cổng #162)*
- [x] `WFIG-068-WORLDFIG20` (THƯ-68) — PACK-68: Nhân vật nổi tiếng thế giới 10→20 (10 bits TIER 2 — history/world_figures) *(✅ hấp thụ PR #138 qua cổng #162)*
- [x] `SPACE-069-SPACE20` (THƯ-69) — PACK-69: Vũ trụ & không gian 10→20 (10 bits TIER 2 — science/space) *(✅ hấp thụ PR #143 qua cổng #162)*
- [x] `REP-070-REPT20` (THƯ-70) — PACK-70: Bò sát 10→20 (10 bits TIER 2 — biology/reptiles) *(✅ hấp thụ PR #142 qua cổng #163)*
- [x] `LMK-071-LANDMARK20` (THƯ-71) — PACK-71: Công trình nổi tiếng thế giới 10→20 (10 bits TIER 2 — geography/landmarks) *(✅ hấp thụ PR #146 qua cổng #162)*
- [x] `WTALE-072-WORLDTALE20` (THƯ-72) — PACK-72: Truyện cổ tích thế giới 10→20 (10 bits TIER 2 — literature/world_fairy_tales) *(✅ hấp thụ PR #137 qua cổng #162)*
- [x] `PLA-073-PLANTS20` (THƯ-73) — PACK-73: Thực vật quanh ta 10→20 (10 bits TIER 2 — biology/plants) *(✅ hấp thụ PR #140 qua cổng #162)*
- [x] `DINO-074-DINOS20` (THƯ-74) — PACK-74: Khủng long 10→20 (10 bits TIER 2 — biology/dinosaurs) *(✅ hấp thụ PR #147 qua cổng #162)*
- [x] `FOLK-075-FOLK20` (THƯ-75) — PACK-75: Trò chơi dân gian VN 10→20 (10 bits TIER 2 — culture/folk_games) *(✅ hấp thụ PR #151 qua cổng #162)*
- [x] `VNP-076-VNPLACES20` (THƯ-76) — PACK-76: Địa danh Việt Nam 10→20 (10 bits TIER 2 — geography/vietnam_places) *(✅ hấp thụ PR #141 qua cổng #162)*
- [ ] `DOC-077-DOCSREFRESH` (THƯ-77) — PACK-77: Cập nhật README cho phụ huynh (docs-only) *(📬 trống — đợt 8)*
- [ ] `AUDIT-078-IMGQA2` (THƯ-78) — PACK-78: Đo % chủ thể + contrast 100 ảnh TIER 2 mới đợt 6+7 (báo cáo — docs, không sửa ảnh) *(📬 trống — đợt 8)*

## 📬 Đợt thư 9 — xuất 2026-12-13 (main @ cff0efb = 450 bits / v23)

- [x] `ANA-079-ANAT20` (THƯ-79) — PACK-79: Cơ quan trong cơ thể 10→20 (10 bits TIER 2 — anatomy/body_parts) *(✅ hấp thụ PR #156 qua cổng #163)*
- [x] `BODY-080-BODYP20` (THƯ-80) — PACK-80: Bộ phận cơ thể ngoài 10→20 (10 bits TIER 2 — anatomy/body_parts) *(✅ hấp thụ PR #152 qua cổng #162)*
- [x] `CON-081-CONCPT20` (THƯ-81) — PACK-81: Khái niệm khoa học gần gũi 10→20 (10 bits TIER 2 — science/concepts) *(✅ hấp thụ PR #153 qua cổng #162)*
- [x] `SCI-082-SCINAT20` (THƯ-82) — PACK-82: Hiện tượng tự nhiên quanh bé 10→20 (10 bits TIER 2 — science/concepts) *(✅ hấp thụ PR #164 qua cổng #165)*
- [x] `LIT-083-VIETTAL20` (THƯ-83) — PACK-83: Truyện cổ tích Việt Nam — bộ 1 10→20 (10 bits TIER 2 — literature/vietnamese_fairy_tales) *(✅ hấp thụ PR #154 qua cổng #162)*
- [x] `TAL-084-VIETTALB` (THƯ-84) — PACK-84: Truyện cổ tích Việt Nam — bộ 2 10→20 (10 bits TIER 2 — literature/vietnamese_fairy_tales) *(✅ hấp thụ PR #160 qua cổng #162)*
- [x] `MATH-085-SHAPE20` (THƯ-85) — PACK-85: Hình học & khối 10→20 (10 bits TIER 2 — mathematics/numbers_shapes) *(✅ hấp thụ PR #155 qua cổng #162)*
- [x] `NSHA-086-NUM20` (THƯ-86) — PACK-86: Số 11–20 10→20 (10 bits TIER 2 — mathematics/numbers_shapes) *(✅ hấp thụ PR #157 qua cổng #162)*
- [x] `PRO-087-PROF20` (THƯ-87) — PACK-87: Nghề nghiệp 10→20 (10 bits TIER 2 — people/jobs) *(✅ hấp thụ PR #159 qua cổng #162)*
- [x] `ALP-088-DIGRAPH` (THƯ-88) — PACK-88: Chữ ghép tiếng Việt 10→20 (10 bits TIER 2 — language/vietnamese_alphabet) *(✅ hấp thụ PR #158 qua cổng #162)*
- [x] `ALP-089-ALPHAFIN` (THƯ-89) — PACK-89: Hoàn thiện bảng chữ cái tiếng Việt 10→20 (10 bits TIER 2 — language/vietnamese_alphabet) *(✅ hấp thụ PR #161 qua cổng #162)*
- [ ] `FEAT-090-CROPFALL` (THƯ-90) — PACK-90: AC-26: fallback manual crop cho Custom Bit Creator (PRD — code task) *(📬 trống — đợt 9)*
- [ ] `FEAT-091-PARPREV` (THƯ-91) — PACK-91: AC-24: phụ huynh xem trước cả 10 levels (PRD — code task) *(📬 trống — đợt 9)*
- [ ] `BRAND-092-APPICON` (THƯ-92) — PACK-92: App icon Android/iOS/web (master 1024 + script gen — không thêm package) *(📬 trống — đợt 9)*
- [ ] `CHORE-093-LOTTIE` (THƯ-93) — PACK-93: Dọn dependency lottie không dùng (chore — pubspec) *(📬 trống — đợt 9)*
- [ ] `DOC-094-THOGUIDE` (THƯ-94) — PACK-94: Hướng dẫn thợ mới 1 trang (docs-only) *(📬 trống — đợt 9)*
- [ ] `AUDIT-095-DATAQA` (THƯ-95) — PACK-95: Audit dữ liệu 450 bits: trùng/tồn tại/facts/realm (báo cáo — docs) *(📬 trống — đợt 9)*

## 📬 Đợt thư 10 — xuất 2026-12-13 (main @ 3a2611e = 670 bits / v26 · RELEASE v0.2.0 🚀)

- [x] `AUDIT-096-IMGQA3` (THƯ-96) — PACK-96: Audit 220 ảnh TIER 2 mới đợt 8+9: % chủ thể + contrast (báo cáo — docs, không sửa ảnh) *(✅ cổng #178 — PR #175)*
- [x] `FEAT-097-SESAUTOPAUSE` (THƯ-97) — PACK-97: AC-46: session interrupted → auto-pause + resume từ Bit tiếp theo (code task) *(✅ cổng #178 — PR #174)*
- [x] `FEAT-098-LOWBATT` (THƯ-98) — PACK-98: AC-47: toast pin yếu <10% khi vào session (code task nhỏ) *(✅ cổng #178 — PR #173)*
- [x] `FEAT-099-IMGPLACEHOLDER` (THƯ-99) — PACK-99: AC-42: ảnh corrupt/missing → placeholder + tên, session tiếp tục (code task) *(✅ cổng #178 — PR #176)*
- [ ] `FEAT-100-SKIPDAY` (THƯ-100) — PACK-100: AC-35: option 'Bỏ qua hôm nay' (no penalty) (code task) *(📬 trống — đợt 10 — chưa có PR)*
- [x] `DOC-101-RELEASEQA` (THƯ-101) — PACK-101: Chạy RELEASE-QA-CHECKLIST cho v0.2.0 → báo cáo QA (docs) *(✅ cổng #178 — PR #177; tổng BLOCKED trung thực + F1–F3 cho v0.2.1)*

- [x] **Hợp nhất đợt thư 4 phần 1 (2026-12-11): 290 bits / v17** — 7 pack TIER 2 hấp thụ (BIO-016 sea + GEO-030 châu Âu + HIS-032 thế giới + SCI-033 vũ trụ + BIO-034 bò sát + GEO-035 công trình + LAN-036 chữ cái 10→20) + synth 70 MP3 + 6 category labels + công cụ VALID-023 PASS + cổng fix 5 lỗi (tên Ý + 4 ảnh vũ trụ)

## 📥 Backlog — P2 (Phase 2+, làm sau MVP)

- [ ] **Problem Solving Mode** *(PRD 5 — AC-16…20)* — celebration bất kể chọn gì, KHÔNG lưu đúng/sai *(PRD 10 xếp Phase 2)*
- [ ] **Custom Bit Creator** *(PRD 6.3 — AC-26…30, D9)* — manual crop fallback (không cần ML Kit cho MVP); thêm `image_picker`
- [ ] **Intelligence L4-10 full unlock** *(PRD 10 Phase 2)* — cần domain expert review (rủi ro #1)
- [ ] **Multi-child + IAP + DLC packs** *(PRD 7.4 TIER 2 — AC-40/41, AC-05)*
- [ ] **Cloud sync Firebase + Family QR** *(PRD 7.4 TIER 3, Phase 2-3)*
- [ ] Unlock Phase 2/3 realms *(AC-05)*
- [ ] CI GitHub Actions: `flutter analyze` + `flutter test`
- [x] Dọn tiếp repo: `flutter_export2605042144.txt`, `.idea/` (bị track dù .gitignore có) *(✅ THƯ-64 — hấp thụ PR #133 qua cổng PR #135)*
- [ ] App icon thay mặc định Flutter

## 🚧 Blocked / Chờ quyết định

- [x] **Dep celebration:** PRD 7.1 chỉ định `flame`, repo đang dùng `confetti` + `lottie` — chọn 1 trước khi làm P1-3 *(✅ THƯ-65: GIỮ confetti — flame quá nặng cho pháo giấy 2–3s; PRD 7.1 đã sửa; lottie chưa dùng — dọn thư sau)*

---

## Đối chiếu nhanh PRD ↔ repo (2026-12-03, sau bản đầy đủ)

| PRD | Repo hiện tại | Trạng thái |
|---|---|---|
| 800ms/thẻ, range 500-2000 (1.1) | `DomanConstants.defaultCardDisplayMs = 800`, min/max 500/2000 | ✅ khớp |
| 3 buổi/ngày, retirement 30 views, fast 15 (4.2) | `sessionsPerDay = 3`, `defaultViewsToRetire = 30`, `fastLearner = 15` | ✅ khớp |
| Lifecycle ngưỡng 0-10/11-25/26-30/31+ (4.2) | `BitPhase` + `getPhase()` đúng ngưỡng | ✅ khớp |
| 10 realms, Phase 1 = 5 realms (3.2, AC-04) | `kAllRealms` đủ 10, có `availableInMvp` | ✅ dữ liệu khớp, **chưa có logic lock** |
| Intelligence L1-3 MVP (D8) | Seed 3 levels/bit | ✅ khớp scope MVP |
| Validation 6 tiêu chí (2.1) | CI gate + `ValidationService` web-safe + 7 test | ✅ P1-5 xong (PR #19) |
| Asset Schema (7.3) | `assets/bits/`, `assets/audio/` rỗng | ❌ chưa có (P0-2) |
| Error Handling (8) | chưa có | ❌ (P1-10) |
| Dashboard real-time (6.1) | Home hardcode, `homeProvider` không dùng | ❌ (P1-1) |
| Deps PRD 7.1 | Thiếu `google_mlkit_image_labeling` (Phase 2 mới cần), `image_picker`, `flame`; có thêm `confetti`, `lottie`, `cached_network_image` | ⚠️ chờ quyết định flame |

---

*Nguồn tiến độ: file này. Nguồn yêu cầu: [docs/PRD_v4.md](docs/PRD_v4.md).*
