# TASK-PACKS — Prompt điều phối sẵn cho agent phụ

> Địa chỉ gọn: **MV<NN>** = THƯ-<NN> (MV = Micro View).
> Xem/nhận thư: `python3 tool/mv_thu.py MV37` · `python3 tool/mv_thu.py MV-NHẬN --nhanh arena/<id>-microview`.
> PR đã mở (⏳/🔴) = tự do nhận thư kế trên NHÁNH MỚI — chi tiết ở `docs/project/MAILBOX.md`.

> **Cách dùng cho owner — 2 cách:**
> (1) Truyền thống: mở session Arena agent mới (mỗi session tự có nhánh
> riêng), dán đúng một PACK bên dưới vào tin nhắn đầu tiên.
> (2) **Hòm thư (khuyến nghị):** chỉ cần nói 1 câu **"Vào hòm thư nhận việc"**
> — agent tự đọc `docs/project/MAILBOX.md`, tự nhận thư 📬 còn trống, làm
> LIÊN TỤC nhiều thư trong một session (quy trình 7 bước trong MAILBOX +
> mục 6 MA-VIEC-KHOP-LENH). Cũng chỉ định thẳng được: "Nhận THƯ-09".
>
> Agent phụ làm việc độc lập, push + PR vào nhánh cổng
> `arena/f249f525-microview` (PR khai báo SỚM = chứng nhận nhận việc), gom
> commit lẻ còn ≤5 commit chính trước khi gửi, ghi log đúng luật AGENT-SYNC.
> Cổng (session điều phối) hợp nhất + nghiệm thu bằng **rebase-merge** +
> cập nhật bảng tiến độ + MAILBOX.

## Quy ước chung đã nhúng trong từng PACK (agent phụ không cần đọc file khác)

- Trả lời user bằng tiếng Việt. Không dùng Linear (đã dừng); GitHub + kanban.md.
- **BƯỚC 0 — KHAI BÁO DANH TÍNH** (mỗi PACK đều có ở đầu): câu báo cáo ĐẦU TIÊN
  bắt buộc nguyên văn `EM NHẬN <MÃ VIỆC> — nhánh <nhánh-của-em>`. Lý do: cổng
  đối chiếu nhánh ↔ mã việc khi nghiệm thu; không khai báo đúng ⇒ REJECT bất
  chấp CI xanh (xem `docs/project/MA-VIEC-KHOP-LENH.md`).
- Trước khi nhận việc, chạy 2 lệnh kiểm mã trùng (bảng quyết định trong
  MA-VIEC-KHOP-LENH.md) — có người làm rồi thì KHÔNG nhận.
- Đọc `docs/project/AGENT-SYNC.md` ở turn đầu — tuân thủ luật liên-agent.
- CẤM sửa file nam châm xung đột (danh sách trong AGENT-SYNC) — vi phạm ⇒ REJECT.
- Ghi log: `docs/project/agent-logs/<tên-ngắn>.md` (file RIÊNG của mình) — tạo
  ngay khi nhận việc `🟡 mới nhận — chưa có commit`, cập nhật mỗi turn khi có
  commit đã push, `✅ đã push` chỉ khi CI xanh. Subject commit đầu tiên phải
  chứa mã việc.
- Kết thúc: `gh pr create --base arena/f249f525-microview --head <nhánh-của-mình>`.

---

## PACK-1 · MÃ VIỆC `RMND-001-PER-CATEGORY` — Nhắc nhở per-category (PRD 6.5)

```
EM NHẬN RMND-001-PER-CATEGORY — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu — không khai
báo đúng định dạng thì PR bị REJECT bất chấp CI xanh.)

Bạn làm việc trong repo GitHub Pabhassaracitto/microview (Flutter — app Doman
Intelligence Bits cho trẻ, deploy web GitHub Pages).

TRƯỚC KHI NHẬN: chạy 2 lệnh kiểm mã trùng (xem MA-VIEC-KHOP-LENH.md):
  grep 'RMND-001-PER-CATEGORY' docs/project/AGENT-SYNC.md
  git log --oneline --all --grep='RMND-001-PER-CATEGORY'
Có 🟡/⏳/🚫 ⇒ KHÔNG nhận. ✅ ⇒ đừng làm lại. Không có dòng ⇒ nhận.

Rồi đọc docs/project/AGENT-SYNC.md — tuân thủ luật liên-agent.

NHIỆM VỤ (P1-9 phần 2): nâng nhắc nhở từ slot giờ TOÀN CỤC thành PER-CATEGORY.
Hiện trạng: ProfileRepository.getReminderSlots() trả 3 giờ dùng chung;
NotificationService.scheduleReminders(slotHours) đặt 3 daily notification.

Yêu cầu:
1. ProfileRepository: mỗi activeCategoryId có slot giờ riêng (Hive settings,
   key reminder_slots_<categoryId>, mặc định [8,14,19]) + getter/setter.
2. NotificationService.scheduleReminders: giữ chữ ký cũ cho tương thích, thêm
   scheduleRemindersPerCategory(Map<String,List<int>> slotsByCategory) — ID
   notification ổn định theo (categoryId, slotIndex) như pattern _idForSlot.
3. ScheduleScreen: chỉnh giờ từng danh mục (mỗi danh mục 1 section, giữ UI
   style hiện tại — 8:00/14:00/19:00 mặc định, showTimePicker).
4. CẤM sửa: main.dart (cổng sẽ wire scheduleRemindersPerCategory vào bootstrap
   khi hợp nhất — ghi chú rõ trong log phần "CẦN GATEWAY WIRE"), kanban.md,
   pubspec.yaml, starter_pack.json, lib/app.dart.
5. Thêm ít nhất 2 unit test cho helper slot giờ mới (test/).
6. Ghi log agent-logs/rmnd001.md theo luật AGENT-SYNC; subject commit ĐẦU
   TIÊN phải là "RMND-001-PER-CATEGORY: ..."; PR vào nhánh cổng
   arena/f249f525-microview. CI (analyze + test) xanh trước khi ghi ✅.
```

## PACK-2 · MÃ VIỆC `INTEL-002-EDIT-LEVELS` — Parent edit Intelligence Levels (PRD 3.3)

```
EM NHẬN INTEL-002-EDIT-LEVELS — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu — không khai
báo đúng định dạng thì PR bị REJECT bất chấp CI xanh.)

TRƯỚC KHI NHẬN: grep 'INTEL-002-EDIT-LEVELS' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='INTEL-002-EDIT-LEVELS' — có người làm rồi thì
KHÔNG nhận. Rồi đọc docs/project/AGENT-SYNC.md — tuân thủ luật liên-agent.

Bạn làm việc trong repo GitHub Pabhassaracitto/microview (Flutter — app Doman
Intelligence Bits).

NHIỆM VỤ (AC-25): trong màn "Chương trình thông minh"
(lib/presentation/screens/intelligence/intelligence_screen.dart — hiện chỉ XEM),
thêm cho parent CHỈNH SỬA Level Intelligence của từng bit:
1. Tap vào dòng bit → dialog/panel: currentLevel slider/stepper 1..10
   (PRD: 10 levels), lưu qua ProgressRepository (thêm method
   setIntelligenceLevel(childId, bitId, level) — write Hive progress box).
2. Sau lưu → rebuild (homeProvider.refresh() đã có).
3. Thêm unit test cho setIntelligenceLevel (giới hạn 1..10, bit không có
   progress → tạo mới).
4. CẤM sửa: main.dart, lib/app.dart (route đã có), kanban.md, pubspec.yaml,
   starter_pack.json, file của màn Home.
5. Ghi log agent-logs/intel002.md; subject commit đầu "INTEL-002-EDIT-LEVELS: ...";
   PR vào nhánh cổng arena/f249f525-microview. CI xanh trước khi ghi ✅.
```

## PACK-3 · MÃ VIỆC `SCI-003-SCIENCE-PACK` — Nội dung 10 bits Khoa học (pack riêng)

```
EM NHẬN SCI-003-SCIENCE-PACK — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu — không khai
báo đúng định dạng thì PR bị REJECT bất chấp CI xanh.)

TRƯỚC KHI NHẬN: grep 'SCI-003-SCIENCE-PACK' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='SCI-003-SCIENCE-PACK' — có người làm rồi thì
KHÔNG nhận. Rồi đọc docs/project/AGENT-SYNC.md — tuân thủ luật liên-agent.

Bạn làm việc trong repo GitHub Pabhassaracitto/microview (Flutter — app Doman
Intelligence Bits).

NHIỆM VỤ (P1-7 — pack nội dung mới): tạo 10 Bits realm "science" chất lượng
cao theo đúng phương pháp Doman.

1. Chọn 10 chủ đề Khoa học trực quan, phù hợp trẻ 0-6, mỗi cái có 3 facts
   tầng 1-3 (dữ kiện chính xác — editorial chuẩn PRD D8; mỗi fact 1 câu).
2. Tạo ảnh: AI generate mỗi chủ đề 1 ảnh NỀN TRẮNG THUẦN, không watermark,
   convert webp 1024×1024 viền trắng (scale ~80% canvas trắng — pattern xem
   assets/bits hiện có). Lưu assets/bits/science/concepts/sci_con_<slug>_001.webp.
3. KHÔNG tự synth audio MP3 (gateway có pipeline piper riêng — sẽ synth khi
   hợp nhất; đặt audio_vi: null trong JSON).
4. Đặt bits vào file PACK RIÊNG: assets/data/packs/science_10.json — cùng
   schema starter_pack.json (xem file đó làm mẫu: id/realm/category/name_vi/
   name_en/image/audio_vi/intelligence_programs/created_at). realm: "science",
   category: "concepts". KHÔNG sửa starter_pack.json (nam châm — gateway hợp
   nhất giúp).
5. CẤM sửa: starter_pack.json, pubspec.yaml (cổng thêm dir assets khi hợp nhất
   — ghi chú trong log phần "CẦN GATEWAY"), seed_data_service.dart, kanban.md.
6. Chạy python3 scripts/validate_flashcards.py sẽ chưa thấy pack riêng — tự
   viết script check nhỏ cho pack của mình (JSON valid + đủ ảnh + tên không
   trùng starter_pack) vào scripts/agent_check_science.py và chạy pass.
7. Ghi log agent-logs/sci003.md; subject commit đầu "SCI-003-SCIENCE-PACK: ...";
   PR vào nhánh cổng arena/f249f525-microview. CI xanh trước khi ghi ✅.
```

## PACK-4 · MÃ VIỆC `TEST-004-ENGINE` — Bao phủ unit test engine & lifecycle

```
EM NHẬN TEST-004-ENGINE — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu — không khai
báo đúng định dạng thì PR bị REJECT bất chấp CI xanh.)

TRƯỚC KHI NHẬN: grep 'TEST-004-ENGINE' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='TEST-004-ENGINE' — có người làm rồi thì
KHÔNG nhận. Rồi đọc docs/project/AGENT-SYNC.md — tuân thủ luật liên-agent.

Bạn làm việc trong repo GitHub Pabhassaracitto/microview (Flutter — app Doman
Intelligence Bits).

NHIỆM VỤ: tăng bao phủ unit test cho phần engine/lifecycle (hiện chỉ có
widget_test smoke + validation_service_test):
1. test/session_engine_test.dart: SessionEngine — shuffle khác nhau giữa
   2 startSession (AC-10), maxCards cắt đúng, preparing → startPlayback →
   running, pause/resume giữ currentIndex, cancel() về idle và hủy timer.
2. test/bit_lifecycle_test.dart: BitLifecycleService — 30 views retire,
   phase map 0-10🌱/11-25📖/26-30🎓/31+✅.
3. test/progress_repository_test.dart (Hive tạm như widget_test đang làm):
   recordView đếm tăng + lastViewedAt, retirement ghi retiredAt 1 lần,
   takePendingRetirements xóa hàng đợi, extendRetirement về viewCount 20,
   unlockNextIntelligenceLevel trần 10.
4. KHÔNG sửa bất kỳ file lib/ nào — chỉ thêm test/. Nếu test phát hiện BUG
   thật: KHÔNG sửa code — ghi rõ vào log phần "PHÁT HIỆN BUG" (kèm file +
   hành vi kỳ vọng vs thực tế) để gateway quyết.
5. Ghi log agent-logs/test004.md; subject commit đầu "TEST-004-ENGINE: ...";
   PR vào nhánh cổng arena/f249f525-microview. CI xanh trước khi ghi ✅.
```

## Sau khi agent phụ xong — quy trình nghiệm thu của cổng (tham chiếu owner)

1. `gh pr list --base arena/f249f525-microview` → review PR từng agent —
   đối chiếu mã việc (Bước 0 + subject commit đầu + log) ↔ nhánh, theo
   `docs/project/MA-VIEC-KHOP-LENH.md` mục 4.
2. Cổng merge PR → hợp nhất (pack nội dung → starter_pack.json + synth audio
   + version bump; wire main.dart nếu pack cần) → CI đầy đủ → deploy web.
3. Cổng cập nhật AGENT-SYNC (đổi ✅ + SHA + CI run) + kanban + comment
   nghiệm thu trên PR. Chống nhiễu: quét nhánh stale 48h ⇒ 😴.

## PACK-5 · MÃ VIỆC `MATH-005-NUMBERS` — Nội dung 10 bits Toán học: Số & Hình (pack riêng)

```
EM NHẬN MATH-005-NUMBERS — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu — không khai
báo đúng định dạng thì PR bị REJECT bất chấp CI xanh. Câu khai là văn bản
thuần, không bọc backtick — backtick làm guard [6] đỏ oan.)

TRƯỚC KHI NHẬN: grep 'MATH-005-NUMBERS' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='MATH-005-NUMBERS'. Bảng quyết định:
không có dòng ⇒ NHẬN; 🟡 chờ agent nhận ⇒ NHẬN được ngay; ⏳/🚫 ⇒ không;
✅ ⇒ ĐỪNG LÀM LẠI (mã ✅ là mã khác — không làm hộ trên nhánh của mình).
Rồi đọc docs/project/AGENT-SYNC.md — tuân thủ luật liên-agent.

Bạn làm việc trong repo GitHub Pabhassaracitto/microview (Flutter — app Doman
Intelligence Bits). NHIỆM VỤ (P1-7 đợt 7 — pack nội dung mới): 10 Bits realm
"mathematics" (category "numbers_shapes" — số đếm và hình khối cơ bản, phù hợp
trẻ 0-6, mỗi bit 3 facts tầng 1-3, dữ kiện chuẩn PRD D8).

1. Ảnh: AI generate NỀN TRẮNG THUẦN, không watermark, webp 1024×1024.
   CHÚ Ý GATE AC-03: chủ đề chiếm ~60-65% chiều cao khung, chừa viền trắng
   RỘNG (bài học đợt trước: chủ đề chiếm 78% khung → validator FAIL nền
   trắng). Lưu assets/bits/mathematics/numbers_shapes/mat_num_<slug>_001.webp.
2. Pack RIÊNG: assets/data/packs/math_10.json — schema starter_pack.json
   (id/realm/category/name_vi/name_en/image/audio_vi/intelligence_programs/
   created_at); id dạng mat_num_<slug>_001; realm "mathematics"; category
   "numbers_shapes"; audio_vi: null (gateway synth bằng piper khi hợp nhất).
   KHÔNG sửa starter_pack.json.
3. CẤM sửa file nam châm: starter_pack.json, pubspec.yaml, seed_data_service.
   dart, kanban.md, AGENT-SYNC.md, lib/, scripts/, workflows. Kiểm chất lượng
   bằng script one-off chạy trực tiếp (KHÔNG lưu file vào scripts/).
4. Ghi log agent-logs/math005.md; subject commit đầu
   "MATH-005-NUMBERS: ..."; PR vào nhánh cổng arena/f249f525-microview;
   CI xanh trước khi ghi ✅ trong log. Phần "CẦN GATEWAY" (pubspec dir mới,
   RealmInfo + label, hợp nhất, synth, version bump) là việc cổng — chỉ ghi
   chú trong log, KHÔNG làm.
```

## PACK-6 · MÃ VIỆC `ANAT-006-BODY` — Nội dung 10 bits Cơ thể người (pack riêng)

```
EM NHẬN ANAT-006-BODY — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu — không khai
báo đúng định dạng thì PR bị REJECT bất chấp CI xanh. Câu khai là văn bản
thuần, không bọc backtick.)

TRƯỚC KHI NHẬN: grep 'ANAT-006-BODY' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='ANAT-006-BODY'. Bảng quyết định: không có
dòng ⇒ NHẬN; 🟡 chờ agent nhận ⇒ NHẬN được ngay; ⏳/🚫 ⇒ không; ✅ ⇒ ĐỪNG LÀM
LẠI. Rồi đọc docs/project/AGENT-SYNC.md — tuân thủ luật liên-agent.

Bạn làm việc trong repo GitHub Pabhassaracitto/microview (Flutter — app Doman
Intelligence Bits). NHIỆM VỤ: 10 Bits realm "anatomy" (category "body_parts"
— bộ phận cơ thể, phù hợp trẻ 0-6, mỗi bit 3 facts tầng 1-3, dữ kiện chuẩn
PRD D8, giọng thân thiện trẻ em).

1. Ảnh: AI generate NỀN TRẮNG THUẦN, webp 1024×1024, chủ đề chiếm ~60-65%
   chiều cao khung, viền trắng RỘNG (gate AC-03 sẽ FAIL nếu chủ đề chiếm
   khung quá lớn). Lưu assets/bits/anatomy/body_parts/ana_body_<slug>_001.webp.
2. Pack RIÊNG: assets/data/packs/anatomy_10.json — schema starter_pack.json;
   id dạng ana_body_<slug>_001; realm "anatomy"; category "body_parts";
   audio_vi: null (gateway synth khi hợp nhất). KHÔNG sửa starter_pack.json.
3. CẤM sửa file nam châm: starter_pack.json, pubspec.yaml,
   seed_data_service.dart, kanban.md, AGENT-SYNC.md, lib/, scripts/,
   workflows. Kiểm chất lượng bằng script one-off chạy trực tiếp (KHÔNG lưu
   file vào scripts/).
4. Ghi log agent-logs/anat006.md; subject commit đầu "ANAT-006-BODY: ...";
   PR vào nhánh cổng arena/f249f525-microview; CI xanh trước khi ghi ✅.
   Phần "CẦN GATEWAY" là việc cổng — chỉ ghi chú trong log.
```

## PACK-7 · MÃ VIỆC `LANG-007-ALPHABET` — Nội dung 10 bits Chữ cái Việt (pack riêng)

```
EM NHẬN LANG-007-ALPHABET — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu — không khai
báo đúng định dạng thì PR bị REJECT bất chấp CI xanh. Câu khai là văn bản
thuần, không bọc backtick.)

TRƯỚC KHI NHẬN: grep 'LANG-007-ALPHABET' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='LANG-007-ALPHABET'. Bảng quyết định: không có
dòng ⇒ NHẬN; 🟡 chờ agent nhận ⇒ NHẬN được ngay; ⏳/🚫 ⇒ không; ✅ ⇒ ĐỪNG LÀM
LẠI. Rồi đọc docs/project/AGENT-SYNC.md — tuân thủ luật liên-agent.

Bạn làm việc trong repo GitHub Pabhassaracitto/microview (Flutter — app Doman
Intelligence Bits). NHIỆM VỤ: 10 Bits realm "language" (category
"vietnamese_alphabet" — 10 chữ cái đầu bảng chữ cái tiếng Việt: A, Ă, Â, B,
C, D, Đ, E, Ê, G — mỗi bit 3 facts tầng 1-3; fact gắn từ ví dụ dễ thương có
chữ đó, ví dụ "A — con cá trong bức ảnh" không dùng: phải chính xác, ví dụ
"A: Áo" v.v.).

1. Ảnh: AI generate CHỮ CÁI in hoa nổi bật trên NỀN TRẮNG THUẦN, webp
   1024×1024, kèm 1 hình minh họa từ ví dụ nhỏ góc dưới (chữ chiếm ~55-60%
   khung, viền trắng RỘNG — gate AC-03). Lưu
   assets/bits/language/vietnamese_alphabet/lan_alp_<slug>_001.webp (slug
   không dấu: a, a-circumflex... dùng tên file ASCII: a, aw, acirc, b, c, d,
   dd, e, ecirc, g).
2. Pack RIÊNG: assets/data/packs/language_10.json — schema starter_pack.json;
   id dạng lan_alp_<slug>_001; realm "language"; category
   "vietnamese_alphabet"; audio_vi: null (gateway synth khi hợp nhất).
   KHÔNG sửa starter_pack.json.
3. CẤM sửa file nam châm: starter_pack.json, pubspec.yaml,
   seed_data_service.dart, kanban.md, AGENT-SYNC.md, lib/, scripts/,
   workflows. Kiểm chất lượng bằng script one-off chạy trực tiếp (KHÔNG lưu
   file vào scripts/).
4. Ghi log agent-logs/lang007.md; subject commit đầu "LANG-007-ALPHABET: ...";
   PR vào nhánh cổng arena/f249f525-microview; CI xanh trước khi ghi ✅.
   Phần "CẦN GATEWAY" là việc cổng — chỉ ghi chú trong log.
```

## PACK-8 · MÃ VIỆC `LIT-008-STORIES` — Nội dung 10 bits Truyện cổ tích VN (pack riêng)

```
EM NHẬN LIT-008-STORIES — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu — không khai
báo đúng định dạng thì PR bị REJECT bất chấp CI xanh. Câu khai là văn bản
thuần, không bọc backtick.)

TRƯỚC KHI NHẬN: grep 'LIT-008-STORIES' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='LIT-008-STORIES'. Bảng quyết định: không có
dòng ⇒ NHẬN; 🟡 chờ agent nhận ⇒ NHẬN được ngay; ⏳/🚫 ⇒ không; ✅ ⇒ ĐỪNG LÀM
LẠI. Rồi đọc docs/project/AGENT-SYNC.md — tuân thủ luật liên-agent.

Bạn làm việc trong repo GitHub Pabhassaracitto/microview (Flutter — app Doman
Intelligence Bits). NHIỆM VỤ: 10 Bits realm "literature" (category
"vietnamese_fairy_tales" — truyện cổ tích VN quen thuộc: Tấm Cám, Thạch
Sanh, Cây khế, Cá chép hóa rồng, Nàng tiên cá, Sọ Dừa, Cây tre trăm đốt, Bánh
chưng bánh giầy, Con Rồng cháu Tiên, Mị Châu — Triệu Đà... PHẢI kiểm tên
không trùng tên bit đã có trong starter_pack.json — Thánh Gióng đã có rồi,
KHÔNG chọn lại; mỗi bit 3 facts tầng 1-3: tóm tắt cốt truyện + bài học).

1. Ảnh: AI generate cảnh/nhân vật TRUYỆN NỀN TRẮNG THUẦN, webp 1024×1024,
   chủ đề chiếm ~60-65% chiều cao khung, viền trắng RỘNG (gate AC-03). Lưu
   assets/bits/literature/vietnamese_fairy_tales/lit_tal_<slug>_001.webp.
2. Pack RIÊNG: assets/data/packs/literature_10.json — schema
   starter_pack.json; id dạng lit_tal_<slug>_001; realm "literature";
   category "vietnamese_fairy_tales"; audio_vi: null (gateway synth khi hợp
   nhất). KHÔNG sửa starter_pack.json.
3. CẤM sửa file nam châm: starter_pack.json, pubspec.yaml,
   seed_data_service.dart, kanban.md, AGENT-SYNC.md, lib/, scripts/,
   workflows. Kiểm chất lượng bằng script one-off chạy trực tiếp (KHÔNG lưu
   file vào scripts/).
4. Ghi log agent-logs/lit008.md; subject commit đầu "LIT-008-STORIES: ...";
   PR vào nhánh cổng arena/f249f525-microview; CI xanh trước khi ghi ✅.
   Phần "CẦN GATEWAY" là việc cổng — chỉ ghi chú trong log.
```

## PACK-9 · MÃ VIỆC `INS-009-INSECTS20` — Mở rộng Côn trùng 10→20 bits (pack riêng)

```
EM NHẬN INS-009-INSECTS20 — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu — không khai
báo đúng định dạng thì PR bị REJECT bất chấp CI xanh. Câu khai là văn bản
thuần, không bọc backtick.)

TRƯỚC KHI NHẬN: grep 'INS-009-INSECTS20' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='INS-009-INSECTS20'. Không có dòng / 🟡 chờ
agent nhận ⇒ NHẬN; ⏳/🚫 ⇒ KHÔNG; ✅ ⇒ ĐỪNG LÀM LẠI (và KHÔNG làm hộ mã khác
trên nhánh của mình). Rồi đọc docs/project/AGENT-SYNC.md.

NHIỆM VỤ: +10 Bits Côn trùng mới (danh mục insects từ 10 lên 20). NHỮNG CON
ĐÃ CÓ — KHÔNG chọn lại: kiến, ve, dế, chuồn chuồn kim, đom đóm, châu chấu,
ong mật, bọ rùa, bướm chúa, bướm phượng. Chọn 10 côn trùng trực quan, hấp
dẫn trẻ 0-6, mỗi bit 3 facts tầng 1-3 (dữ kiện chuẩn PRD D8).

1. Ảnh: webp 1024×1024 NỀN TRẮNG THUẦN, chủ đề chiếm ~60-65% khung, viền
   trắng RỘNG (gate AC-03). Lưu assets/bits/biology/insects/
   bio_insect_<slug>_001.webp.
2. Pack RIÊNG: assets/data/packs/insects_extra10.json — schema
   starter_pack.json; id bio_insect_<slug>_001 (slug KHÁC hoàn toàn 10 con
   đã có); realm "biology"; category "insects"; audio_vi: null (gateway
   synth). KHÔNG sửa starter_pack.json.
3. CẤM sửa file nam châm: starter_pack.json, pubspec.yaml,
   seed_data_service.dart, kanban.md, AGENT-SYNC.md, lib/, scripts/,
   workflows. Kiểm chất lượng bằng script one-off (không lưu vào scripts/).
4. Ghi log agent-logs/ins009.md; subject commit đầu "INS-009-INSECTS20: ...";
   PR vào arena/f249f525-microview; CI xanh trước khi ghi ✅. Phần
   "CẦN GATEWAY" chỉ ghi chú trong log.
```

## PACK-10 · MÃ VIỆC `MAM-010-MAMMALS20` — Mở rộng Động vật có vú 10→20 bits (pack riêng)

```
EM NHẬN MAM-010-MAMMALS20 — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu. Câu khai
văn bản thuần, không backtick.)

TRƯỚC KHI NHẬN: grep 'MAM-010-MAMMALS20' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='MAM-010-MAMMALS20'. Không có dòng / 🟡 ⇒
NHẬN; ⏳/🚫 ⇒ KHÔNG; ✅ ⇒ ĐỪNG LÀM LẠI. Rồi đọc docs/project/AGENT-SYNC.md.

NHIỆM VỤ: +10 Bits Động vật có vú mới (mammals 10→20). ĐÃ CÓ — KHÔNG chọn
lại (kể cả cùng con dưới tên khác): cá voi xanh, cá heo, voi, hươu cao cổ,
kangaroo, gấu trúc, gấu bắc cực, hổ, ngựa vằn. Chọn 10 loài dễ thương/gây
tò mò cho trẻ 0-6, mỗi bit 3 facts tầng 1-3.

1. Ảnh: webp 1024×1024 nền trắng thuần, chủ đề ~60-65% khung, viền trắng
   RỘNG. Lưu assets/bits/biology/mammals/bio_mammal_<slug>_001.webp.
2. Pack RIÊNG: assets/data/packs/mammals_extra10.json — schema
   starter_pack.json; id bio_mammal_<slug>_001 (slug mới hoàn toàn); realm
   "biology"; category "mammals"; audio_vi: null. KHÔNG sửa
   starter_pack.json.
3. CẤM sửa file nam châm (như PACK-9). Kiểm one-off, không lưu scripts/.
4. Ghi log agent-logs/mam010.md; subject commit đầu "MAM-010-MAMMALS20: ...";
   PR vào arena/f249f525-microview; CI xanh trước khi ghi ✅.
```

## PACK-11 · MÃ VIỆC `GEO-011-COUNTRIES20` — Mở rộng Quốc gia châu Á 10→20 bits (pack riêng)

```
EM NHẬN GEO-011-COUNTRIES20 — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu. Câu khai
văn bản thuần, không backtick.)

TRƯỚC KHI NHẬN: grep 'GEO-011-COUNTRIES20' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='GEO-011-COUNTRIES20'. Không có dòng / 🟡 ⇒
NHẬN; ⏳/🚫 ⇒ KHÔNG; ✅ ⇒ ĐỪNG LÀM LẠI. Rồi đọc docs/project/AGENT-SYNC.md.

NHIỆM VỤ: +10 Bits Quốc gia châu Á mới (countries_asia 10→20). ĐÃ CÓ —
KHÔNG chọn lại: Trung Quốc, Ấn Độ, Indonesia, Nhật Bản, Lào, Mông Cổ,
Singapore, Hàn Quốc, Thái Lan, Việt Nam. Chọn 10 nước châu Á còn lại
(Campuchia, Myanmar, Philippines, Malaysia, Nepal, Sri Lanka...), mỗi bit
3 facts tầng 1-3 (vị trí, cờ, điểm nổi bật trẻ em dễ hiểu).

1. Ảnh: quốc kỳ / biểu tượng quốc gia trên nền trắng thuần, webp 1024×1024,
   chủ đề ~60-65% khung. Lưu assets/bits/geography/countries_asia/
   geo_country_<slug>_001.webp.
2. Pack RIÊNG: assets/data/packs/countries_asia_extra10.json — schema
   starter_pack.json; id geo_country_<slug>_001 (slug mới); realm
   "geography"; category "countries_asia"; audio_vi: null. KHÔNG sửa
   starter_pack.json.
3. CẤM sửa file nam châm (như PACK-9). Kiểm one-off, không lưu scripts/.
4. Ghi log agent-logs/geo011.md; subject commit đầu "GEO-011-COUNTRIES20: ...";
   PR vào arena/f249f525-microview; CI xanh trước khi ghi ✅.
```

## PACK-12 · MÃ VIỆC `MUS-012-INSTR20` — Mở rộng Nhạc cụ 10→20 bits (pack riêng)

```
EM NHẬN MUS-012-INSTR20 — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu. Câu khai
văn bản thuần, không backtick.)

TRƯỚC KHI NHẬN: grep 'MUS-012-INSTR20' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='MUS-012-INSTR20'. Không có dòng / 🟡 ⇒ NHẬN;
⏳/🚫 ⇒ KHÔNG; ✅ ⇒ ĐỪNG LÀM LẠI. Rồi đọc docs/project/AGENT-SYNC.md.

NHIỆM VỤ: +10 Bits Nhạc cụ mới (instruments 10→20). ĐÃ CÓ — KHÔNG chọn lại
(kể cả cùng nhạc cụ dưới tên khác, ví dụ đàn tranh ≠ đàn nguyệt nhưng phải
là nhạc cụ khác thật): đàn tranh, trống, sáo ngang (flute), guitar,
harmonica, piano, sáo trúc, saxophone, trumpet, violin. Gợi ý (tự chọn 10):
cello, hạc (harp), đàn bầu, đàn nguyệt, ukulele, accordion, clarinet,
xylophone, kèn trombone... mỗi bit 3 facts tầng 1-3.

1. Ảnh: webp 1024×1024 nền trắng thuần, nhạc cụ chiếm ~60-65% khung, viền
   trắng RỘNG. Lưu assets/bits/music/instruments/
   mus_instrument_<slug>_001.webp.
2. Pack RIÊNG: assets/data/packs/instruments_extra10.json — schema
   starter_pack.json; id mus_instrument_<slug>_001 (slug mới); realm
   "music"; category "instruments"; audio_vi: null. KHÔNG sửa
   starter_pack.json.
3. CẤM sửa file nam châm (như PACK-9). Kiểm one-off, không lưu scripts/.
4. Ghi log agent-logs/mus012.md; subject commit đầu "MUS-012-INSTR20: ...";
   PR vào arena/f249f525-microview; CI xanh trước khi ghi ✅.
```

## PACK-13 · MÃ VIỆC `ART-013-PAINT20` — Mở rộng Tác phẩm hội họa 10→20 bits (pack riêng)

```
EM NHẬN ART-013-PAINT20 — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu. Câu khai
văn bản thuần, không backtick.)

TRƯỚC KHI NHẬN: grep 'ART-013-PAINT20' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='ART-013-PAINT20'. Không có dòng / 🟡 ⇒ NHẬN;
⏳/🚫 ⇒ KHÔNG; ✅ ⇒ ĐỪNG LÀM LẠI. Rồi đọc docs/project/AGENT-SYNC.md.

NHIỆM VỤ: +10 Bits Tác phẩm hội họa nổi tiếng thế giới (paintings 10→20).
ĐÃ CÓ — KHÔNG chọn lại: Mona Lisa, Đêm đầy sao, Tiếng thét, Cô gái đeo
khuyên trân châu, Sóng thần Kanagawa, Hoa súng, Bữa tối cuối cùng, Iris,
Hoa hướng dương, Chiều chủ nhật trên đảo Grande Jatte. Chọn 10 tranh nổi
tiếng, phù hợp xem cùng trẻ (The Kiss, Người gieo hạt, Dựng bánh...), mỗi
bit 3 facts tầng 1-3 (tác giả, năm, chi tiết thú vị).

1. Ảnh: vẽ lại tranh theo phong cách đơn giản/trừu tượng cho trẻ (KHÔNG
   sao chép pixel tranh gốc), webp 1024×1024 nền trắng thuần, tranh chiếm
   ~60-65% khung. Lưu assets/bits/art/paintings/art_paint_<slug>_001.webp.
2. Pack RIÊNG: assets/data/packs/paintings_extra10.json — schema
   starter_pack.json; id art_paint_<slug>_001 (slug mới); realm "art";
   category "paintings"; audio_vi: null. KHÔNG sửa starter_pack.json.
3. CẤM sửa file nam châm (như PACK-9). Kiểm one-off, không lưu scripts/.
4. Ghi log agent-logs/art013.md; subject commit đầu "ART-013-PAINT20: ...";
   PR vào arena/f249f525-microview; CI xanh trước khi ghi ✅.
```

## PACK-14 · MÃ VIỆC `HIS-014-FIGURES20` — Mở rộng Nhân vật lịch sử VN 10→20 bits (pack riêng)

```
EM NHẬN HIS-014-FIGURES20 — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu. Câu khai
văn bản thuần, không backtick.)

TRƯỚC KHI NHẬN: grep 'HIS-014-FIGURES20' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='HIS-014-FIGURES20'. Không có dòng / 🟡 ⇒
NHẬN; ⏳/🚫 ⇒ KHÔNG; ✅ ⇒ ĐỪNG LÀM LẠI. Rồi đọc docs/project/AGENT-SYNC.md.

NHIỆM VỤ: +10 Bits Nhân vật lịch sử Việt Nam (figures_vietnam 10→20). ĐÃ
CÓ — KHÔNG chọn lại (kể cả cùng người dưới tên khác, ví dụ Quang Trung =
Nguyễn Huệ chỉ được đếm là 1): Bà Triệu, Hai Bà Trưng, Lê Lợi, Lý Thường
Kiệt, Nguyễn Trãi, Quang Trung, Thánh Gióng, Trần Hưng Đạo, Vua Hùng, Ngô
Quyền; và tên "Mỵ Châu" đã dùng cho bit truyện — tránh trùng tên. Gợi ý (tự
chọn 10): Âu Cơ, Lạc Long Quân, An Dương Vương, Trần Quốc Toản, Yết Kiêu,
Lương Bà Triệu là Bà Triệu rồi — tránh; Phan Đình Phùng, Khổng Minh? (không
phải VN)... Chỉ chọn nhân vật VN thật, có sự kiện cho trẻ hiểu, mỗi bit 3
facts tầng 1-3.

1. Ảnh: chân dung dán tranh phong cách cổ tích VN, webp 1024×1024 nền trắng
   thuần, nhân vật ~60-65% khung. Lưu assets/bits/history/figures_vietnam/
   his_fig_<slug>_001.webp.
2. Pack RIÊNG: assets/data/packs/figures_vietnam_extra10.json — schema
   starter_pack.json; id his_fig_<slug>_001 (slug mới); realm "history";
   category "figures_vietnam"; audio_vi: null. KHÔNG sửa starter_pack.json.
3. CẤM sửa file nam châm (như PACK-9). Kiểm one-off, không lưu scripts/.
4. Ghi log agent-logs/his014.md; subject commit đầu "HIS-014-FIGURES20: ...";
   PR vào arena/f249f525-microview; CI xanh trước khi ghi ✅.
```

## PACK-15 · MÃ VIỆC `TIER2-015-ONDEMAND` — Tải ảnh HD on-demand cho nội dung mở rộng (code task)

```
EM NHẬN TIER2-015-ONDEMAND — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu. Câu khai
văn bản thuần, không backtick.)

TRƯỚC KHI NHẬN: grep 'TIER2-015-ONDEMAND' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='TIER2-015-ONDEMAND'. Không có dòng / 🟡 ⇒
NHẬN; ⏳/🚫 ⇒ KHÔNG; ✅ ⇒ ĐỪNG LÀM LẠI. Rồi đọc docs/project/AGENT-SYNC.md.

BỐI CẢNH: starter pack đã 110 bits (v9), assets bundled ~4.2MB — vượt ngưỡng
TIER 2 chốt ở PR #20/#22. Quyết thiết kế (cổng chốt): NỘI DUNG HIỆN CÓ (110
bits) GIỮ TIER 1 bundled nguyên trạng; mọi bits MỚI từ đợt mở rộng
(PACK-9..14) dùng TIER 2 — ảnh KHÔNG bundle, tải on-demand từ URL Pages cùng
repo, cache cục bộ.

NHIỆM VỤ (code task — được PHÉP sửa lib/ + test/, KHÔNG sửa file nam châm):
1. Tier2Service (lib/domain/tier2_service.dart): với path image bắt đầu
   "assets/tier2/" ⇒ resolve URL
   https://pabhassaracitto.github.io/microview/<path> — tải 1 lần, cache
   vào thư mục app (getTemporaryDirectory()/tier2/<tên-file>), lần sau đọc
   cache; offline + chưa tải ⇒ trả null (UI fallback hiển thị placeholder
   emoji của realm). Path khác "assets/tier2/" ⇒ trả path gốc (TIER 1
   không đổi).
2. Tier2Image widget (lib/presentation/shared/tier2_image.dart): FutureBuilder
   quanh Tier2Service; loading → placeholder; không nén/sửa ảnh (quy tắc
   "chỉ ảnh đẹp").
3. Unit test (test/tier2_service_test.dart): path tier2 → URL đúng; path
   thường → giữ nguyên; cache hit không tải lại (fake http).
4. KHÔNG sửa starter_pack.json, pubspec.yaml (TIER 1 không thêm gì), kanban,
   AGENT-SYNC, seed_data_service.dart, workflows. Ghi log agent-logs/t2-015.md
   + mục "CẦN GATEWAY": (a) deploy-web.yml thêm bước copy assets/tier2/ vào
   build/web/assets/tier2/ (KHÔNG qua pubspec); (b) wire placeholder vào
   BitCardWidget nếu cần.
5. Subject commit đầu "TIER2-015-ONDEMAND: ..."; PR vào
   arena/f249f525-microview; CI xanh trước khi ghi ✅.
```
## PACK-16 · MÃ VIỆC `BIO-016-SEA20` — Động vật biển & đại dương (10 bits TIER 2 — pack riêng)

```
EM NHẬN BIO-016-SEA20 — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu. Câu khai
văn bản thuần, không backtick.)

TRƯỚC KHI NHẬN: đọc docs/project/MAILBOX.md — nhận THƯ-16 theo quy trình
7 bước (kiểm 3 lớp chống trùng). Kiểm nhanh: grep 'BIO-016-SEA20'
docs/project/AGENT-SYNC.md + git log --oneline --all --grep='BIO-016-SEA20'.
Row 📬 / không ai giữ ⇒ NHẬN; ⏳/🚫 ⇒ KHÔNG; ✅ ⇒ ĐỪNG LÀM LẠI. Rồi đọc
docs/project/AGENT-SYNC.md — tuân thủ luật liên-agent.

Bạn làm việc trong repo GitHub Pabhassaracitto/microview (Flutter — app Doman
Intelligence Bits, vừa release Android v0.1.0). NHIỆM VỤ (đợt thư 3): 10 Bits
Động vật biển & đại dương — category MỚI "sea_creatures" (realm "biology" đã có).

GỢI Ý 10 chủ đề (tự chọn 10, phải là động vật BIỂN/ĐẠI DƯƠNG thật): Cá mập, Bạch tuộc, Sao biển, Sứa, Cá hề, Rùa biển, Tôm hùm, Cá ngựa, Cá đuối, San hô.
cá heo, cá voi xanh (đã ở category mammals) — KHÔNG chọn lại kể cả dưới tên khác. Mỗi bit 3 facts tầng 1-3 (tầng 1 nhận biết, tầng 2 chi tiết thú
vị, tầng 3 sâu hơn), mỗi fact 1 câu, dữ kiện CHUẨN XÁC (chuẩn PRD D8), tiếng
Việt chuẩn chính tả, giọng thân thiện trẻ 0-6.

1. Kiểm trùng tên bằng one-off (chạy trực tiếp, KHÔNG lưu file):
   python3 - <<'EOF'
import json, glob
mine = {'Cá mập', 'Bạch tuộc', 'Sao biển', 'Sứa', 'Cá hề', 'Rùa biển', 'Tôm hùm', 'Cá ngựa', 'Cá đuối', 'San hô'}
existing = set()
for f in ['assets/data/starter_pack.json'] + glob.glob('assets/data/packs/*.json'):
    existing |= {b['name_vi'] for b in json.load(open(f))}
print('TRÙNG TÊN:', mine & existing or 'KHÔNG ✓')
EOF
2. Ảnh: AI generate — QUY TẮC OWNER "CHỈ ẢNH ĐẸP THÔI": đẹp, sạch, dễ thương,
   KHÔNG watermark, KHÔNG chữ trên ảnh, NỀN TRẮNG THUẦN, chủ đề chiếm ~60-65%
   chiều cao khung, viền trắng RỘNG. webp 1024×1024 (quality ~85-90 — KHÔNG
   nén giảm chất lượng). Lưu assets/tier2/bits/biology/sea_creatures/bio_sea_<slug>_001.webp
   (TIER 2 — on-demand, KHÔNG bundle vào APK).
3. Pack RIÊNG: assets/data/packs/sea_creatures_10.json — schema starter_pack.json
   (id/realm/category/name_vi/name_en/image/audio_vi/intelligence_programs/
   created_at); id bio_sea_<slug>_001 (slug không dấu, KHÁC hoàn toàn
   bits đã có); realm "biology"; category "sea_creatures"; image
   "assets/tier2/bits/biology/sea_creatures/<id>.webp"; audio_vi: null (cổng synth piper khi hợp nhất);
   created_at "2026-12-10T00:00:00Z". KHÔNG sửa starter_pack.json.
4. CẤM sửa file nam châm: starter_pack.json, pubspec.yaml, kanban.md,
   README.md, lib/ (toàn bộ), scripts/, .github/workflows/*,
   docs/project/AGENT-SYNC.md, docs/project/MAILBOX.md,
   docs/project/TASK-PACKS.md, agent-logs của người khác. Việc
   "CẦN GATEWAY" (hợp nhất + synth 10 MP3 + bump version (category mới trong realm biology đã có)) là việc cổng — chỉ ghi chú trong log.
5. Ghi log agent-logs/bio016.md theo luật AGENT-SYNC (dòng đầu = Bước 0).
   Subject commit đầu "BIO-016-SEA20: ..."; gom ≤5 commit chính trước khi gửi; PR
   vào nhánh cổng arena/f249f525-microview; CI (analyze + test) xanh trước
   khi ghi ✅.
```
## PACK-17 · MÃ VIỆC `TRA-017-VEHICLES` — Xe cộ & giao thông (10 bits TIER 2 — pack riêng)

```
EM NHẬN TRA-017-VEHICLES — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu. Câu khai
văn bản thuần, không backtick.)

TRƯỚC KHI NHẬN: đọc docs/project/MAILBOX.md — nhận THƯ-17 theo quy trình
7 bước (kiểm 3 lớp chống trùng). Kiểm nhanh: grep 'TRA-017-VEHICLES'
docs/project/AGENT-SYNC.md + git log --oneline --all --grep='TRA-017-VEHICLES'.
Row 📬 / không ai giữ ⇒ NHẬN; ⏳/🚫 ⇒ KHÔNG; ✅ ⇒ ĐỪNG LÀM LẠI. Rồi đọc
docs/project/AGENT-SYNC.md — tuân thủ luật liên-agent.

Bạn làm việc trong repo GitHub Pabhassaracitto/microview (Flutter — app Doman
Intelligence Bits, vừa release Android v0.1.0). NHIỆM VỤ (đợt thư 3): 10 Bits
Xe cộ & giao thông — REALM MỚI "transport", category "vehicles".

GỢI Ý 10 chủ đề (tự chọn 10, phương tiện thực tế, dễ nhận biết cho trẻ 0-6): Xe đạp, Xe ô tô, Xe buýt, Máy bay, Trực thăng, Tàu hỏa, Thuyền buồm, Xe cứu hỏa, Xe cứu thương, Tàu ngầm.
không có bit xe cộ nào trong app — chỉ cần không trùng lặp nhau. Mỗi bit 3 facts tầng 1-3 (tầng 1 nhận biết, tầng 2 chi tiết thú
vị, tầng 3 sâu hơn), mỗi fact 1 câu, dữ kiện CHUẨN XÁC (chuẩn PRD D8), tiếng
Việt chuẩn chính tả, giọng thân thiện trẻ 0-6.

1. Kiểm trùng tên bằng one-off (chạy trực tiếp, KHÔNG lưu file):
   python3 - <<'EOF'
import json, glob
mine = {'Xe đạp', 'Xe ô tô', 'Xe buýt', 'Máy bay', 'Trực thăng', 'Tàu hỏa', 'Thuyền buồm', 'Xe cứu hỏa', 'Xe cứu thương', 'Tàu ngầm'}
existing = set()
for f in ['assets/data/starter_pack.json'] + glob.glob('assets/data/packs/*.json'):
    existing |= {b['name_vi'] for b in json.load(open(f))}
print('TRÙNG TÊN:', mine & existing or 'KHÔNG ✓')
EOF
2. Ảnh: AI generate — QUY TẮC OWNER "CHỈ ẢNH ĐẸP THÔI": đẹp, sạch, dễ thương,
   KHÔNG watermark, KHÔNG chữ trên ảnh, NỀN TRẮNG THUẦN, chủ đề chiếm ~60-65%
   chiều cao khung, viền trắng RỘNG. webp 1024×1024 (quality ~85-90 — KHÔNG
   nén giảm chất lượng). Lưu assets/tier2/bits/transport/vehicles/tra_veh_<slug>_001.webp
   (TIER 2 — on-demand, KHÔNG bundle vào APK).
3. Pack RIÊNG: assets/data/packs/vehicles_10.json — schema starter_pack.json
   (id/realm/category/name_vi/name_en/image/audio_vi/intelligence_programs/
   created_at); id tra_veh_<slug>_001 (slug không dấu, KHÁC hoàn toàn
   bits đã có); realm "transport"; category "vehicles"; image
   "assets/tier2/bits/transport/vehicles/<id>.webp"; audio_vi: null (cổng synth piper khi hợp nhất);
   created_at "2026-12-10T00:00:00Z". KHÔNG sửa starter_pack.json.
4. CẤM sửa file nam châm: starter_pack.json, pubspec.yaml, kanban.md,
   README.md, lib/ (toàn bộ), scripts/, .github/workflows/*,
   docs/project/AGENT-SYNC.md, docs/project/MAILBOX.md,
   docs/project/TASK-PACKS.md, agent-logs của người khác. Việc
   "CẦN GATEWAY" (hợp nhất + synth 10 MP3 + RealmInfo MỚI (🚗 transport) + label + bump version) là việc cổng — chỉ ghi chú trong log.
5. Ghi log agent-logs/tra017.md theo luật AGENT-SYNC (dòng đầu = Bước 0).
   Subject commit đầu "TRA-017-VEHICLES: ..."; gom ≤5 commit chính trước khi gửi; PR
   vào nhánh cổng arena/f249f525-microview; CI (analyze + test) xanh trước
   khi ghi ✅.
```
## PACK-18 · MÃ VIỆC `NAT-018-WEATHER` — Thời tiết & bầu trời (10 bits TIER 2 — pack riêng)

```
EM NHẬN NAT-018-WEATHER — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu. Câu khai
văn bản thuần, không backtick.)

TRƯỚC KHI NHẬN: đọc docs/project/MAILBOX.md — nhận THƯ-18 theo quy trình
7 bước (kiểm 3 lớp chống trùng). Kiểm nhanh: grep 'NAT-018-WEATHER'
docs/project/AGENT-SYNC.md + git log --oneline --all --grep='NAT-018-WEATHER'.
Row 📬 / không ai giữ ⇒ NHẬN; ⏳/🚫 ⇒ KHÔNG; ✅ ⇒ ĐỪNG LÀM LẠI. Rồi đọc
docs/project/AGENT-SYNC.md — tuân thủ luật liên-agent.

Bạn làm việc trong repo GitHub Pabhassaracitto/microview (Flutter — app Doman
Intelligence Bits, vừa release Android v0.1.0). NHIỆM VỤ (đợt thư 3): 10 Bits
Thời tiết & bầu trời — REALM MỚI "nature", category "weather".

GỢI Ý 10 chủ đề (tự chọn 10, hiện tượng thời tiết/bầu trời trực quan, không rùng rợn): Mưa rào, Tuyết trắng, Sấm và chớp, Đám mây, Gió, Sương mù, Cơn bão, Nhật thực, Sao băng, Dải Ngân Hà.
science/concepts đã có: Mặt Trời, Mặt Trăng, Trái Đất, Cầu vồng, Núi lửa — KHÔNG chọn lại. Mỗi bit 3 facts tầng 1-3 (tầng 1 nhận biết, tầng 2 chi tiết thú
vị, tầng 3 sâu hơn), mỗi fact 1 câu, dữ kiện CHUẨN XÁC (chuẩn PRD D8), tiếng
Việt chuẩn chính tả, giọng thân thiện trẻ 0-6.

1. Kiểm trùng tên bằng one-off (chạy trực tiếp, KHÔNG lưu file):
   python3 - <<'EOF'
import json, glob
mine = {'Mưa rào', 'Tuyết trắng', 'Sấm và chớp', 'Đám mây', 'Gió', 'Sương mù', 'Cơn bão', 'Nhật thực', 'Sao băng', 'Dải Ngân Hà'}
existing = set()
for f in ['assets/data/starter_pack.json'] + glob.glob('assets/data/packs/*.json'):
    existing |= {b['name_vi'] for b in json.load(open(f))}
print('TRÙNG TÊN:', mine & existing or 'KHÔNG ✓')
EOF
2. Ảnh: AI generate — QUY TẮC OWNER "CHỈ ẢNH ĐẸP THÔI": đẹp, sạch, dễ thương,
   KHÔNG watermark, KHÔNG chữ trên ảnh, NỀN TRẮNG THUẦN, chủ đề chiếm ~60-65%
   chiều cao khung, viền trắng RỘNG. webp 1024×1024 (quality ~85-90 — KHÔNG
   nén giảm chất lượng). Lưu assets/tier2/bits/nature/weather/nat_wea_<slug>_001.webp
   (TIER 2 — on-demand, KHÔNG bundle vào APK).
3. Pack RIÊNG: assets/data/packs/weather_10.json — schema starter_pack.json
   (id/realm/category/name_vi/name_en/image/audio_vi/intelligence_programs/
   created_at); id nat_wea_<slug>_001 (slug không dấu, KHÁC hoàn toàn
   bits đã có); realm "nature"; category "weather"; image
   "assets/tier2/bits/nature/weather/<id>.webp"; audio_vi: null (cổng synth piper khi hợp nhất);
   created_at "2026-12-10T00:00:00Z". KHÔNG sửa starter_pack.json.
4. CẤM sửa file nam châm: starter_pack.json, pubspec.yaml, kanban.md,
   README.md, lib/ (toàn bộ), scripts/, .github/workflows/*,
   docs/project/AGENT-SYNC.md, docs/project/MAILBOX.md,
   docs/project/TASK-PACKS.md, agent-logs của người khác. Việc
   "CẦN GATEWAY" (hợp nhất + synth 10 MP3 + RealmInfo MỚI (🌦️ nature) + label + bump version) là việc cổng — chỉ ghi chú trong log.
5. Ghi log agent-logs/nat018.md theo luật AGENT-SYNC (dòng đầu = Bước 0).
   Subject commit đầu "NAT-018-WEATHER: ..."; gom ≤5 commit chính trước khi gửi; PR
   vào nhánh cổng arena/f249f525-microview; CI (analyze + test) xanh trước
   khi ghi ✅.
```
## PACK-19 · MÃ VIỆC `FOOD-019-FRUITSVN` — Trái cây Việt Nam (10 bits TIER 2 — pack riêng)

```
EM NHẬN FOOD-019-FRUITSVN — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu. Câu khai
văn bản thuần, không backtick.)

TRƯỚC KHI NHẬN: đọc docs/project/MAILBOX.md — nhận THƯ-19 theo quy trình
7 bước (kiểm 3 lớp chống trùng). Kiểm nhanh: grep 'FOOD-019-FRUITSVN'
docs/project/AGENT-SYNC.md + git log --oneline --all --grep='FOOD-019-FRUITSVN'.
Row 📬 / không ai giữ ⇒ NHẬN; ⏳/🚫 ⇒ KHÔNG; ✅ ⇒ ĐỪNG LÀM LẠI. Rồi đọc
docs/project/AGENT-SYNC.md — tuân thủ luật liên-agent.

Bạn làm việc trong repo GitHub Pabhassaracitto/microview (Flutter — app Doman
Intelligence Bits, vừa release Android v0.1.0). NHIỆM VỤ (đợt thư 3): 10 Bits
Trái cây Việt Nam — REALM MỚI "food", category "fruits_vietnam".

GỢI Ý 10 chủ đề (tự chọn 10, trái cây VN quen thuộc, tươi, hấp dẫn trẻ): Xoài, Nhãn, Vải thiều, Măng cụt, Sầu riêng, Dưa hấu, Chuối, Đu đủ, Bơ, Ổi.
tranh "Giỏ táo" đã có — tránh bit tên "Táo"; "Cây khế" là bit truyện cổ tích — tránh "Khế". Mỗi bit 3 facts tầng 1-3 (tầng 1 nhận biết, tầng 2 chi tiết thú
vị, tầng 3 sâu hơn), mỗi fact 1 câu, dữ kiện CHUẨN XÁC (chuẩn PRD D8), tiếng
Việt chuẩn chính tả, giọng thân thiện trẻ 0-6.

1. Kiểm trùng tên bằng one-off (chạy trực tiếp, KHÔNG lưu file):
   python3 - <<'EOF'
import json, glob
mine = {'Xoài', 'Nhãn', 'Vải thiều', 'Măng cụt', 'Sầu riêng', 'Dưa hấu', 'Chuối', 'Đu đủ', 'Bơ', 'Ổi'}
existing = set()
for f in ['assets/data/starter_pack.json'] + glob.glob('assets/data/packs/*.json'):
    existing |= {b['name_vi'] for b in json.load(open(f))}
print('TRÙNG TÊN:', mine & existing or 'KHÔNG ✓')
EOF
2. Ảnh: AI generate — QUY TẮC OWNER "CHỈ ẢNH ĐẸP THÔI": đẹp, sạch, dễ thương,
   KHÔNG watermark, KHÔNG chữ trên ảnh, NỀN TRẮNG THUẦN, chủ đề chiếm ~60-65%
   chiều cao khung, viền trắng RỘNG. webp 1024×1024 (quality ~85-90 — KHÔNG
   nén giảm chất lượng). Lưu assets/tier2/bits/food/fruits_vietnam/foo_fru_<slug>_001.webp
   (TIER 2 — on-demand, KHÔNG bundle vào APK).
3. Pack RIÊNG: assets/data/packs/fruits_vietnam_10.json — schema starter_pack.json
   (id/realm/category/name_vi/name_en/image/audio_vi/intelligence_programs/
   created_at); id foo_fru_<slug>_001 (slug không dấu, KHÁC hoàn toàn
   bits đã có); realm "food"; category "fruits_vietnam"; image
   "assets/tier2/bits/food/fruits_vietnam/<id>.webp"; audio_vi: null (cổng synth piper khi hợp nhất);
   created_at "2026-12-10T00:00:00Z". KHÔNG sửa starter_pack.json.
4. CẤM sửa file nam châm: starter_pack.json, pubspec.yaml, kanban.md,
   README.md, lib/ (toàn bộ), scripts/, .github/workflows/*,
   docs/project/AGENT-SYNC.md, docs/project/MAILBOX.md,
   docs/project/TASK-PACKS.md, agent-logs của người khác. Việc
   "CẦN GATEWAY" (hợp nhất + synth 10 MP3 + RealmInfo MỚI (🍎 food) + label + bump version) là việc cổng — chỉ ghi chú trong log.
5. Ghi log agent-logs/foo019.md theo luật AGENT-SYNC (dòng đầu = Bước 0).
   Subject commit đầu "FOOD-019-FRUITSVN: ..."; gom ≤5 commit chính trước khi gửi; PR
   vào nhánh cổng arena/f249f525-microview; CI (analyze + test) xanh trước
   khi ghi ✅.
```
## PACK-20 · MÃ VIỆC `JOB-020-PROFESSIONS` — Nghề nghiệp (10 bits TIER 2 — pack riêng)

```
EM NHẬN JOB-020-PROFESSIONS — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu. Câu khai
văn bản thuần, không backtick.)

TRƯỚC KHI NHẬN: đọc docs/project/MAILBOX.md — nhận THƯ-20 theo quy trình
7 bước (kiểm 3 lớp chống trùng). Kiểm nhanh: grep 'JOB-020-PROFESSIONS'
docs/project/AGENT-SYNC.md + git log --oneline --all --grep='JOB-020-PROFESSIONS'.
Row 📬 / không ai giữ ⇒ NHẬN; ⏳/🚫 ⇒ KHÔNG; ✅ ⇒ ĐỪNG LÀM LẠI. Rồi đọc
docs/project/AGENT-SYNC.md — tuân thủ luật liên-agent.

Bạn làm việc trong repo GitHub Pabhassaracitto/microview (Flutter — app Doman
Intelligence Bits, vừa release Android v0.1.0). NHIỆM VỤ (đợt thư 3): 10 Bits
Nghề nghiệp — REALM MỚI "people", category "jobs".

GỢI Ý 10 chủ đề (tự chọn 10, nghề phổ biến gần gũi, giới thiệu tích cực, không định kiến giới): Bác sĩ, Giáo viên, Lính cứu hỏa, Nông dân, Phi công, Đầu bếp, Họa sĩ, Ca sĩ, Cảnh sát giao thông, Kỹ sư.
tranh "Cô gái rót sữa"/"Người gieo hạt" là tranh hội họa — tránh trùng tên; không có bit nghề nào. Mỗi bit 3 facts tầng 1-3 (tầng 1 nhận biết, tầng 2 chi tiết thú
vị, tầng 3 sâu hơn), mỗi fact 1 câu, dữ kiện CHUẨN XÁC (chuẩn PRD D8), tiếng
Việt chuẩn chính tả, giọng thân thiện trẻ 0-6.

1. Kiểm trùng tên bằng one-off (chạy trực tiếp, KHÔNG lưu file):
   python3 - <<'EOF'
import json, glob
mine = {'Bác sĩ', 'Giáo viên', 'Lính cứu hỏa', 'Nông dân', 'Phi công', 'Đầu bếp', 'Họa sĩ', 'Ca sĩ', 'Cảnh sát giao thông', 'Kỹ sư'}
existing = set()
for f in ['assets/data/starter_pack.json'] + glob.glob('assets/data/packs/*.json'):
    existing |= {b['name_vi'] for b in json.load(open(f))}
print('TRÙNG TÊN:', mine & existing or 'KHÔNG ✓')
EOF
2. Ảnh: AI generate — QUY TẮC OWNER "CHỈ ẢNH ĐẸP THÔI": đẹp, sạch, dễ thương,
   KHÔNG watermark, KHÔNG chữ trên ảnh, NỀN TRẮNG THUẦN, chủ đề chiếm ~60-65%
   chiều cao khung, viền trắng RỘNG. webp 1024×1024 (quality ~85-90 — KHÔNG
   nén giảm chất lượng). Lưu assets/tier2/bits/people/jobs/job_pro_<slug>_001.webp
   (TIER 2 — on-demand, KHÔNG bundle vào APK).
3. Pack RIÊNG: assets/data/packs/professions_10.json — schema starter_pack.json
   (id/realm/category/name_vi/name_en/image/audio_vi/intelligence_programs/
   created_at); id job_pro_<slug>_001 (slug không dấu, KHÁC hoàn toàn
   bits đã có); realm "people"; category "jobs"; image
   "assets/tier2/bits/people/jobs/<id>.webp"; audio_vi: null (cổng synth piper khi hợp nhất);
   created_at "2026-12-10T00:00:00Z". KHÔNG sửa starter_pack.json.
4. CẤM sửa file nam châm: starter_pack.json, pubspec.yaml, kanban.md,
   README.md, lib/ (toàn bộ), scripts/, .github/workflows/*,
   docs/project/AGENT-SYNC.md, docs/project/MAILBOX.md,
   docs/project/TASK-PACKS.md, agent-logs của người khác. Việc
   "CẦN GATEWAY" (hợp nhất + synth 10 MP3 + RealmInfo MỚI (🧑‍🍳 people) + label + bump version) là việc cổng — chỉ ghi chú trong log.
5. Ghi log agent-logs/job020.md theo luật AGENT-SYNC (dòng đầu = Bước 0).
   Subject commit đầu "JOB-020-PROFESSIONS: ..."; gom ≤5 commit chính trước khi gửi; PR
   vào nhánh cổng arena/f249f525-microview; CI (analyze + test) xanh trước
   khi ghi ✅.
```
## PACK-21 · MÃ VIỆC `HOM-021-HOUSEHOLD` — Đồ dùng trong nhà (10 bits TIER 2 — pack riêng)

```
EM NHẬN HOM-021-HOUSEHOLD — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu. Câu khai
văn bản thuần, không backtick.)

TRƯỚC KHI NHẬN: đọc docs/project/MAILBOX.md — nhận THƯ-21 theo quy trình
7 bước (kiểm 3 lớp chống trùng). Kiểm nhanh: grep 'HOM-021-HOUSEHOLD'
docs/project/AGENT-SYNC.md + git log --oneline --all --grep='HOM-021-HOUSEHOLD'.
Row 📬 / không ai giữ ⇒ NHẬN; ⏳/🚫 ⇒ KHÔNG; ✅ ⇒ ĐỪNG LÀM LẠI. Rồi đọc
docs/project/AGENT-SYNC.md — tuân thủ luật liên-agent.

Bạn làm việc trong repo GitHub Pabhassaracitto/microview (Flutter — app Doman
Intelligence Bits, vừa release Android v0.1.0). NHIỆM VỤ (đợt thư 3): 10 Bits
Đồ dùng trong nhà — REALM MỚI "home", category "household".

GỢI Ý 10 chủ đề (tự chọn 10, vật dụng trong nhà trẻ gặp hằng ngày, vẽ sạch đẹp): Bàn ăn, Ghế ngồi, Giường ngủ, Tủ lạnh, Máy giặt, Cây đèn, Quạt điện, Chiếc gương, Tủ quần áo, Bàn chải đánh răng.
không có bit đồ dùng nào trong app — chỉ cần không trùng lặp nhau. Mỗi bit 3 facts tầng 1-3 (tầng 1 nhận biết, tầng 2 chi tiết thú
vị, tầng 3 sâu hơn), mỗi fact 1 câu, dữ kiện CHUẨN XÁC (chuẩn PRD D8), tiếng
Việt chuẩn chính tả, giọng thân thiện trẻ 0-6.

1. Kiểm trùng tên bằng one-off (chạy trực tiếp, KHÔNG lưu file):
   python3 - <<'EOF'
import json, glob
mine = {'Bàn ăn', 'Ghế ngồi', 'Giường ngủ', 'Tủ lạnh', 'Máy giặt', 'Cây đèn', 'Quạt điện', 'Chiếc gương', 'Tủ quần áo', 'Bàn chải đánh răng'}
existing = set()
for f in ['assets/data/starter_pack.json'] + glob.glob('assets/data/packs/*.json'):
    existing |= {b['name_vi'] for b in json.load(open(f))}
print('TRÙNG TÊN:', mine & existing or 'KHÔNG ✓')
EOF
2. Ảnh: AI generate — QUY TẮC OWNER "CHỈ ẢNH ĐẸP THÔI": đẹp, sạch, dễ thương,
   KHÔNG watermark, KHÔNG chữ trên ảnh, NỀN TRẮNG THUẦN, chủ đề chiếm ~60-65%
   chiều cao khung, viền trắng RỘNG. webp 1024×1024 (quality ~85-90 — KHÔNG
   nén giảm chất lượng). Lưu assets/tier2/bits/home/household/hom_hou_<slug>_001.webp
   (TIER 2 — on-demand, KHÔNG bundle vào APK).
3. Pack RIÊNG: assets/data/packs/household_10.json — schema starter_pack.json
   (id/realm/category/name_vi/name_en/image/audio_vi/intelligence_programs/
   created_at); id hom_hou_<slug>_001 (slug không dấu, KHÁC hoàn toàn
   bits đã có); realm "home"; category "household"; image
   "assets/tier2/bits/home/household/<id>.webp"; audio_vi: null (cổng synth piper khi hợp nhất);
   created_at "2026-12-10T00:00:00Z". KHÔNG sửa starter_pack.json.
4. CẤM sửa file nam châm: starter_pack.json, pubspec.yaml, kanban.md,
   README.md, lib/ (toàn bộ), scripts/, .github/workflows/*,
   docs/project/AGENT-SYNC.md, docs/project/MAILBOX.md,
   docs/project/TASK-PACKS.md, agent-logs của người khác. Việc
   "CẦN GATEWAY" (hợp nhất + synth 10 MP3 + RealmInfo MỚI (🏠 home) + label + bump version) là việc cổng — chỉ ghi chú trong log.
5. Ghi log agent-logs/hom021.md theo luật AGENT-SYNC (dòng đầu = Bước 0).
   Subject commit đầu "HOM-021-HOUSEHOLD: ..."; gom ≤5 commit chính trước khi gửi; PR
   vào nhánh cổng arena/f249f525-microview; CI (analyze + test) xanh trước
   khi ghi ✅.
```
## PACK-22 · MÃ VIỆC `BIRD-022-BIRDS20` — Chim quanh ta (10 bits TIER 2 — pack riêng)

```
EM NHẬN BIRD-022-BIRDS20 — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu. Câu khai
văn bản thuần, không backtick.)

TRƯỚC KHI NHẬN: đọc docs/project/MAILBOX.md — nhận THƯ-22 theo quy trình
7 bước (kiểm 3 lớp chống trùng). Kiểm nhanh: grep 'BIRD-022-BIRDS20'
docs/project/AGENT-SYNC.md + git log --oneline --all --grep='BIRD-022-BIRDS20'.
Row 📬 / không ai giữ ⇒ NHẬN; ⏳/🚫 ⇒ KHÔNG; ✅ ⇒ ĐỪNG LÀM LẠI. Rồi đọc
docs/project/AGENT-SYNC.md — tuân thủ luật liên-agent.

Bạn làm việc trong repo GitHub Pabhassaracitto/microview (Flutter — app Doman
Intelligence Bits, vừa release Android v0.1.0). NHIỆM VỤ (đợt thư 3): 10 Bits
Chim quanh ta — category MỚI "birds" (realm "biology" đã có).

GỢI Ý 10 chủ đề (tự chọn 10, phải là loài CHIM thật, đa dạng môi trường sống): Chim sẻ, Chim công, Con cú, Đại bàng, Chim cánh cụt, Vẹt, Chim Hạc, Chim bồ câu, Đà điểu, Chim hồng hoàng.
côn trùng (kiến, ong, bướm...) là category insects riêng — không phải chim; không có bit chim nào. Mỗi bit 3 facts tầng 1-3 (tầng 1 nhận biết, tầng 2 chi tiết thú
vị, tầng 3 sâu hơn), mỗi fact 1 câu, dữ kiện CHUẨN XÁC (chuẩn PRD D8), tiếng
Việt chuẩn chính tả, giọng thân thiện trẻ 0-6.

1. Kiểm trùng tên bằng one-off (chạy trực tiếp, KHÔNG lưu file):
   python3 - <<'EOF'
import json, glob
mine = {'Chim sẻ', 'Chim công', 'Con cú', 'Đại bàng', 'Chim cánh cụt', 'Vẹt', 'Chim Hạc', 'Chim bồ câu', 'Đà điểu', 'Chim hồng hoàng'}
existing = set()
for f in ['assets/data/starter_pack.json'] + glob.glob('assets/data/packs/*.json'):
    existing |= {b['name_vi'] for b in json.load(open(f))}
print('TRÙNG TÊN:', mine & existing or 'KHÔNG ✓')
EOF
2. Ảnh: AI generate — QUY TẮC OWNER "CHỈ ẢNH ĐẸP THÔI": đẹp, sạch, dễ thương,
   KHÔNG watermark, KHÔNG chữ trên ảnh, NỀN TRẮNG THUẦN, chủ đề chiếm ~60-65%
   chiều cao khung, viền trắng RỘNG. webp 1024×1024 (quality ~85-90 — KHÔNG
   nén giảm chất lượng). Lưu assets/tier2/bits/biology/birds/bio_bird_<slug>_001.webp
   (TIER 2 — on-demand, KHÔNG bundle vào APK).
3. Pack RIÊNG: assets/data/packs/birds_10.json — schema starter_pack.json
   (id/realm/category/name_vi/name_en/image/audio_vi/intelligence_programs/
   created_at); id bio_bird_<slug>_001 (slug không dấu, KHÁC hoàn toàn
   bits đã có); realm "biology"; category "birds"; image
   "assets/tier2/bits/biology/birds/<id>.webp"; audio_vi: null (cổng synth piper khi hợp nhất);
   created_at "2026-12-10T00:00:00Z". KHÔNG sửa starter_pack.json.
4. CẤM sửa file nam châm: starter_pack.json, pubspec.yaml, kanban.md,
   README.md, lib/ (toàn bộ), scripts/, .github/workflows/*,
   docs/project/AGENT-SYNC.md, docs/project/MAILBOX.md,
   docs/project/TASK-PACKS.md, agent-logs của người khác. Việc
   "CẦN GATEWAY" (hợp nhất + synth 10 MP3 + bump version (category mới trong realm biology đã có)) là việc cổng — chỉ ghi chú trong log.
5. Ghi log agent-logs/bird022.md theo luật AGENT-SYNC (dòng đầu = Bước 0).
   Subject commit đầu "BIRD-022-BIRDS20: ..."; gom ≤5 commit chính trước khi gửi; PR
   vào nhánh cổng arena/f249f525-microview; CI (analyze + test) xanh trước
   khi ghi ✅.
```
## PACK-23 · MÃ VIỆC `VALID-023-PACKCHECK` — Validator nội dung bits tự động (code task — Python)

```
EM NHẬN VALID-023-PACKCHECK — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu. Câu khai
văn bản thuần, không backtick.)

TRƯỚC KHI NHẬN: đọc docs/project/MAILBOX.md — nhận THƯ-23 theo quy trình
7 bước. Kiểm nhanh: grep 'VALID-023-PACKCHECK' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='VALID-023-PACKCHECK'. Row 📬 ⇒ NHẬN; ⏳/🚫 ⇒
KHÔNG; ✅ ⇒ ĐỪNG LÀM LẠI. Rồi đọc docs/project/AGENT-SYNC.md.

Bạn làm việc trong repo GitHub Pabhassaracitto/microview (Flutter — app Doman
Intelligence Bits). NHIỆM VỤ (code task — Python, giúp cổng nghiệm thu nhanh
mỗi lần hấp thụ pack mới): viết tool/validate_packs.py:

1. Load assets/data/starter_pack.json + MỌI assets/data/packs/*.json — kiểm
   TOÀN BỘ nội dung bits (280 dòng hiện tại, sau hợp nhất 170).
2. Mỗi bit: đủ 9 field schema (id/realm/category/name_vi/name_en/image/
   audio_vi/intelligence_programs/created_at); name_vi + id KHÔNG trùng
   trên toàn bộ (báo cả trùng chéo starter↔pack) → FAIL nếu trùng; image
   tồn tại trên đĩa, đuôi .webp, PIL mở được và đúng 1024×1024 → FAIL nếu
   thiếu/sai; audio_vi là null HOẶC file .mp3 tồn tại trong
   assets/audio/bits/ → FAIL nếu path có nhưng thiếu file; đúng 3
   intelligence_programs với level 1,2,3 và fact không rỗng → FAIL;
   created_at ISO-8601 → WARN nếu lệch; id lệch mẫu
   ^[a-z]{2,4}_[a-z]{2,10}_[a-z0-9_]+_001$ → WARN (không FAIL).
3. Path image assets/tier2/... phải nằm đúng cấu trúc
   assets/tier2/bits/<realm>/<category>/<id>.webp → FAIL nếu lệch.
4. Output: thống kê realm/category + đếm bits + tổng FAIL/WARNING; có FAIL
   ⇒ exit 1, không FAIL ⇒ exit 0.
5. Chạy trên main hiện tại phải exit 0 (dán output vào log). Lưu ý một số
   bit chữ cái (Chữ A...) có id riêng — nếu WARN hợp lệ thì ghi chú.
6. CẤM sửa scripts/ (nam châm) — file duy nhất được tạo: tool/validate_packs.py
   (tool/ là nơi hợp lệ cho tool cổng — tool/ma_viec_guard.py đã có sẵn).
   KHÔNG sửa lib/, workflows, kanban.md, README, AGENT-SYNC, MAILBOX,
   TASK-PACKS, agent-logs người khác.
7. Ghi log agent-logs/val023.md (dòng đầu = Bước 0). Subject commit đầu
   "VALID-023-PACKCHECK: ..."; gom ≤5 commit; PR vào nhánh cổng
   arena/f249f525-microview; CI xanh trước khi ghi ✅.
```

## PACK-24 · MÃ VIỆC `PST-024-PROBLEMSOLVING` — Problem Solving Mode (code task — PRD 5, AC-16…20)

```
EM NHẬN PST-024-PROBLEMSOLVING — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu. Câu khai
văn bản thuần, không backtick.)

TRƯỚC KHI NHẬN: đọc docs/project/MAILBOX.md — nhận THƯ-24 theo quy trình
7 bước. Kiểm nhanh: grep 'PST-024-PROBLEMSOLVING' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='PST-024-PROBLEMSOLVING'. Row 📬 ⇒ NHẬN; ⏳/🚫
⇒ KHÔNG; ✅ ⇒ ĐỪNG LÀM LẠI. Rồi đọc docs/project/AGENT-SYNC.md.

Bạn làm việc trong repo GitHub Pabhassaracitto/microview (Flutter — app Doman
Intelligence Bits). NHIỆM VỤ (code task — P2 backlog, PRD 5): Problem Solving
Mode — ĐỌC docs/PRD_v4.md mục 5 (AC-16…20) TRƯỚC KHI LÀM, làm đúng PRD, KHÔNG
sửa PRD. Cốt lõi (kanban): quiz chọn ảnh↔tên — hiển thị 1 ảnh + 2-3 lựa chọn
tên; celebration BẤT KỂ chọn gì — KHÔNG lưu đúng/sai, KHÔNG ảnh hưởng
progress/retirement.

1. lib/domain/problem_solving_engine.dart (FILE MỚI): sinh câu hỏi từ bits
   của child (đọc qua repository/provider HIỆN CÓ — không sửa): đích random
   từ bits đã xem gần đây, 2 nhiễu ưu tiên CÙNG realm; mỗi phiên sinh lại;
   không state đúng/sai tồn tại ngoài phiên.
2. lib/presentation/screens/problem_solving/problem_solving_screen.dart +
   widget câu hỏi/celebration (FILE MỚI) — style khớp lib/core/theme và
   celebration_overlay hiện có; thành tiếng, không chữ trên ảnh.
3. test/problem_solving_engine_test.dart: ≥5 test (sinh đủ 3 lựa chọn,
   nhiễu cùng realm khi đủ dữ liệu, không trùng đáp án, celebration không
   phụ thuộc đúng/sai).
4. Route + nút vào màn = "CẦN GATEWAY" (lib/app.dart + home nam châm) —
   chỉ ghi chú trong log, KHÔNG tự wire.
5. CẤM sửa BẤT KỲ file lib/ hiện có (kể cả session_screen, bit_card_widget,
   celebration_overlay). Chỉ TẠO file mới trong lib/ + test/ như trên.
6. Ghi log agent-logs/pst024.md (dòng đầu = Bước 0). Subject commit đầu
   "PST-024-PROBLEMSOLVING: ..."; gom ≤5 commit; PR vào arena/f249f525-microview;
   CI (analyze + test) xanh trước khi ghi ✅.
```

## PACK-25 · MÃ VIỆC `PREF-025-PREFETCH` — Tier2 prefetch tải ngầm sau session (code task)

```
EM NHẬN PREF-025-PREFETCH — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu. Câu khai
văn bản thuần, không backtick.)

TRƯỚC KHI NHẬN: đọc docs/project/MAILBOX.md — nhận THƯ-25 theo quy trình
7 bước. Kiểm nhanh: grep 'PREF-025-PREFETCH' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='PREF-025-PREFETCH'. Row 📬 ⇒ NHẬN; ⏳/🚫 ⇒
KHÔNG; ✅ ⇒ ĐỪNG LÀM LẠI. Rồi đọc docs/project/AGENT-SYNC.md.

Bạn làm việc trong repo GitHub Pabhassaracitto/microview (Flutter — app Doman
Intelligence Bits). NHIỆM VỤ (code task — theo quyết kiến thiết kế 2 TIER đã
chốt trong kanban: "tải ngầm sau session + cache"): Tier2PrefetchService.

1. ĐỌC lib/domain/tier2_service.dart + tier2_cache_*.dart + test/
   tier2_service_test.dart HIỆN CÓ — tái dùng cơ chế load + cache, KHÔNG sửa.
2. lib/domain/tier2_prefetch_service.dart (FILE MỚI): method
   prefetch(List<String> imagePaths) — lọc path bắt đầu assets/tier2/, tải
   qua Tier2Service hiện có; tối đa 6 ảnh/lượt; mỗi ảnh timeout ~10s;
   offline/lỗi ⇒ nuốt im lặng (không crash, không báo lỗi người dùng);
   đã có trong cache ⇒ bỏ qua (không tải lại).
3. test/tier2_prefetch_test.dart (FILE MỚI) theo mẫu tier2_service_test.dart
   (fake http): chỉ xử lý path tier2, không vượt 6 ảnh, lỗi không crash,
   cache hit bỏ qua.
4. Wire gọi sau session = "CẦN GATEWAY" (session_screen nam châm mềm) —
   chỉ ghi chú trong log.
5. CẤM sửa file hiện có (tier2_service.dart, tier2_cache_*, bit_card_widget,
   lib/, starter_pack.json, pubspec.yaml, workflows...). Chỉ TẠO 2 file mới.
6. Ghi log agent-logs/pre025.md (dòng đầu = Bước 0). Subject commit đầu
   "PREF-025-PREFETCH: ..."; gom ≤5 commit; PR vào arena/f249f525-microview;
   CI xanh trước khi ghi ✅.
```

## PACK-26 · MÃ VIỆC `WTST-026-WIDGETTESTS` — Widget test 3 màn chính (test-only)

```
EM NHẬN WTST-026-WIDGETTESTS — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu. Câu khai
văn bản thuần, không backtick.)

TRƯỚC KHI NHẬN: đọc docs/project/MAILBOX.md — nhận THƯ-26 theo quy trình
7 bước. Kiểm nhanh: grep 'WTST-026-WIDGETTESTS' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='WTST-026-WIDGETTESTS'. Row 📬 ⇒ NHẬN; ⏳/🚫 ⇒
KHÔNG; ✅ ⇒ ĐỪNG LÀM LẠI. Rồi đọc docs/project/AGENT-SYNC.md.

Bạn làm việc trong repo GitHub Pabhassaracitto/microview (Flutter — app Doman
Intelligence Bits). NHIỆM VỤ (test-only): widget test cho 3 màn chính.

1. ĐỌC trước màn + widget_test.dart hiện có (Hive tạm) — test những gì màn
   THỰC SỰ làm, KHÔNG đoán hành vi.
2. test/home_screen_test.dart (FILE MỚI): hiển thị danh mục, slot giờ
   per-category, trạng thái hồ sơ.
3. test/intelligence_screen_test.dart (FILE MỚI): danh sách bit + level
   x/10 + progress bar; tap dòng → dialog chỉnh level (INTEL-002) mở.
4. test/session_screen_test.dart (FILE MỚI): luồng session chuẩn — preparing
   → thẻ, pause/resume giữ vị trí, cancel về idle (đối chiếu session_engine_test).
5. KHÔNG sửa lib/ BẤT KỲ file nào — widget có bug thật ⇒ ghi log mục
   "PHÁT HIỆN BUG" (file + kỳ vọng vs thực tế) cho cổng quyết.
6. Ghi log agent-logs/wtst026.md (dòng đầu = Bước 0). Subject commit đầu
   "WTST-026-WIDGETTESTS: ..."; gom ≤5 commit; PR vào arena/f249f525-microview;
   CI xanh trước khi ghi ✅.
```

## PACK-27 · MÃ VIỆC `DOC-027-INSTALLGUIDE` — Hướng dẫn cài APK cho phụ huynh (docs-only)

```
EM NHẬN DOC-027-INSTALLGUIDE — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu. Câu khai
văn bản thuần, không backtick.)

TRƯỚC KHI NHẬN: đọc docs/project/MAILBOX.md — nhận THƯ-27 theo quy trình
7 bước. Kiểm nhanh: grep 'DOC-027-INSTALLGUIDE' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='DOC-027-INSTALLGUIDE'. Row 📬 ⇒ NHẬN; ⏳/🚫 ⇒
KHÔNG; ✅ ⇒ ĐỪNG LÀM LẠI. Rồi đọc docs/project/AGENT-SYNC.md.

Bạn làm việc trong repo GitHub Pabhassaracitto/microview (Flutter — app Doman
Intelligence Bits). NHIỆM VỤ (docs-only): tạo docs/project/HUONG-DAN-CAI-DAT-APK.md —
hướng dẫn cài đặt APK cho phụ huynh KHÔNG rành kỹ thuật, tiếng Việt dễ hiểu:

1. Link release: https://github.com/Pabhassaracitto/microview/releases/tag/v0.1.0
   (MicroView-v0.1.0.apk ~54MB, universal, cài trực tiếp được).
2. Bước cài Android: tải APK → cho phép "cài từ nguồn không xác định" (ghi
   riêng cho Xiaomi/Samsung/Oppo vì chụp khác nhau) → cài → mở app.
3. Lưu ý quan trọng: APK ký debug key — khi có bản update ký khác phải GỠ
   bản cũ rồi cài lại (ghi rõ để phụ huynh không hoảng); app cần mạng cho
   ảnh HD TIER 2 lần đầu xem (cache xong xem lại offline); 110 bits TIER 1
   xem offline hoàn toàn.
4. Phương án web: https://pabhassaracitto.github.io/microview/ — Firefox
   Android chạy tốt (MP3 ghi sẵn, không cần TTS engine).
5. Troubleshooting: "Không cài được" / "Sai định dạng APK" (tải dở → tải
   lại) / "Bị Play Protect chặn" (chọn "Cài đặt vẫn").
6. CẤM sửa README.md và mọi file khác — chỉ tạo đúng 1 file docs mới này.
7. Ghi log agent-logs/doc027.md (dòng đầu = Bước 0). Subject commit đầu
   "DOC-027-INSTALLGUIDE: ..."; PR vào arena/f249f525-microview; CI xanh.
```

## PACK-28 · MÃ VIỆC `QA-028-CHECKLIST` — Checklist QA thủ công từng release (docs-only)

```
EM NHẬN QA-028-CHECKLIST — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu. Câu khai
văn bản thuần, không backtick.)

TRƯỚC KHI NHẬN: đọc docs/project/MAILBOX.md — nhận THƯ-28 theo quy trình
7 bước. Kiểm nhanh: grep 'QA-028-CHECKLIST' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='QA-028-CHECKLIST'. Row 📬 ⇒ NHẬN; ⏳/🚫 ⇒
KHÔNG; ✅ ⇒ ĐỪNG LÀM LẠI. Rồi đọc docs/project/AGENT-SYNC.md.

Bạn làm việc trong repo GitHub Pabhassaracitto/microview (Flutter — app Doman
Intelligence Bits). NHIỆM VỤ (docs-only): tạo docs/project/RELEASE-QA-CHECKLIST.md —
checklist QA thủ công DÙNG LẠI cho mọi release (web + Android APK):

1. Phần web (Pages): tạo hồ sơ lần đầu, session 800ms/thẻ (range 500-2000),
   audio MP3 phát được trên Firefox Android, ảnh TIER 2 on-demand + cache
   (offline → placeholder emoji), nhắc per-category chỉnh giờ riêng, màn
   Intelligence xem + chỉnh level.
2. Phần Android APK: cài được từ APK, first-run, máy bay mode — 110 bits
   TIER 1 chạy offline hoàn toàn (session + audio), TIER 2 cần mạng.
3. Phần khung "Kết quả QA v0.1.0": bảng checkbox TRỐNG để owner/cổng điền
   sau test thật — KHÔNG tự điền kết quả.
4. Nguồn tham chiếu: docs/PRD_v4.md (ACs) + kanban.md — KHÔNG sửa PRD,
   KHÔNG review PRD.
5. CẤM sửa README/workflows/lib — chỉ tạo đúng 1 file docs mới này.
6. Ghi log agent-logs/qa028.md (dòng đầu = Bước 0). Subject commit đầu
   "QA-028-CHECKLIST: ..."; PR vào arena/f249f525-microview; CI xanh.
```

## PACK-29 · MÃ VIỆC `AUDIT-029-DATAQA` — Kiểm duyệt 170 bits — báo cáo audit (docs-only, không sửa dữ liệu)

```
EM NHẬN AUDIT-029-DATAQA — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu. Câu khai
văn bản thuần, không backtick.)

TRƯỚC KHI NHẬN: đọc docs/project/MAILBOX.md — nhận THƯ-29 theo quy trình
7 bước. Kiểm nhanh: grep 'AUDIT-029-DATAQA' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='AUDIT-029-DATAQA'. Row 📬 ⇒ NHẬN; ⏳/🚫 ⇒
KHÔNG; ✅ ⇒ ĐỪNG LÀM LẠI. Rồi đọc docs/project/AGENT-SYNC.md.

Bạn làm việc trong repo GitHub Pabhassaracitto/microview (Flutter — app Doman
Intelligence Bits). NHIỆM VỤ (audit — BÁO CÁO, không sửa dữ liệu): kiểm duyệt
toàn bộ 170 bits trên main (assets/data/starter_pack.json):

1. Từng bit: chính tả tiếng Việt + dấu thanh; name_en đúng; facts tầng 1-3
   CHÍNH XÁC (khoa học/lịch sử/địa lý) và phù hợp trẻ 0-6 (không rùng rợn,
   không quá phức tạp, mỗi fact 1 câu).
2. Kiểm trùng gần: cùng con dưới tên khác (2 loài thật khác nhau mới OK).
3. Đánh giá ảnh↔lời theo nguyên tắc đạo cụ v3 (đọc docs/project/agent-logs/
   his014.md): ảnh có đạo cụ đặc trưng khớp fact tầng 1-2 không, đa dạng
   tư thế không.
4. Output: docs/project/audit/BAO-CAO-KIEM-DUYET-170-BITS.md (thư mục audit
   MỚI) — thống kê tổng + bảng phát hiện (bit → vấn đề → đề nghị sửa → mức
   CAO/TRUNG BÌNH/NHẸ). KHÔNG sửa starter_pack.json hay pack nào — đề nghị
   để cổng quyết.
5. CẤM sửa dữ liệu JSON + lib/ + mọi file khác — chỉ tạo đúng file báo cáo
   trong docs/project/audit/.
6. Ghi log agent-logs/aud029.md (dòng đầu = Bước 0). Subject commit đầu
   "AUDIT-029-DATAQA: ..."; PR vào arena/f249f525-microview; CI xanh.
```
## PACK-30 · MÃ VIỆC `GEO-030-EUROPE20` — Quốc gia châu Âu (10 bits TIER 2 — pack riêng)

```
EM NHẬN GEO-030-EUROPE20 — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu. Câu khai
văn bản thuần, không backtick.)

TRƯỚC KHI NHẬN: đọc docs/project/MAILBOX.md — nhận THƯ-30 theo quy trình
7 bước (kiểm 3 lớp chống trùng, bỏ qua thư 🟡 đã có người giữ). Kiểm nhanh:
grep 'GEO-030-EUROPE20' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='GEO-030-EUROPE20'. Row 📬 / không ai giữ ⇒ NHẬN;
⏳/🚫 ⇒ KHÔNG; ✅ ⇒ ĐỪNG LÀM LẠI. Rồi đọc docs/project/AGENT-SYNC.md —
tuân thủ luật liên-agent.

Bạn làm việc trong repo GitHub Pabhassaracitto/microview (Flutter — app Doman
Intelligence Bits, hiện 220 bits / v16). NHIỆM VỤ (đợt thư 4): 10 Bits
Quốc gia châu Âu — category MỚI "europe_countries" (realm "geography" đã có).

GỢI Ý 10 chủ đề (tự chọn 10, nước châu Âu thật, cờ/biểu tượng trẻ nhận ra được): Pháp, Đức, Ý, Tây Ban Nha, Hà Lan, Anh, Thụy Sĩ, Hy Lạp, Bồ Đào Nha, Nga.
10 nước châu Á đã có (Trung Quốc, Ấn Độ, Nhật Bản...) — KHÔNG chọn lại; phải là nước CHÂU ÂU. Mỗi bit 3 facts tầng 1-3 (tầng 1 nhận biết, tầng 2 chi tiết thú
vị, tầng 3 sâu hơn), mỗi fact 1 câu, dữ kiện CHUẨN XÁC (chuẩn PRD D8), tiếng
Việt chuẩn chính tả, giọng thân thiện trẻ 0-6.

1. Kiểm trùng tên bằng one-off (chạy trực tiếp, KHÔNG lưu file):
   python3 - <<'EOF'
import json, glob
mine = {'Pháp', 'Đức', 'Ý', 'Tây Ban Nha', 'Hà Lan', 'Anh', 'Thụy Sĩ', 'Hy Lạp', 'Bồ Đào Nha', 'Nga'}
existing = set()
for f in ['assets/data/starter_pack.json'] + glob.glob('assets/data/packs/*.json'):
    existing |= {b['name_vi'] for b in json.load(open(f))}
print('TRÙNG TÊN:', mine & existing or 'KHÔNG ✓')
EOF
2. Ảnh: AI generate — QUY TẮC OWNER "CHỈ ẢNH ĐẸP THÔI": đẹp, sạch, dễ thương,
   KHÔNG watermark, KHÔNG chữ trên ảnh, NỀN TRẮNG THUẦN, chủ đề chiếm ~60-65%
   chiều cao khung, viền trắng RỘNG. webp 1024×1024 (quality ~85-90 — KHÔNG
   nén giảm chất lượng). Lưu assets/tier2/bits/geography/europe_countries/geo_eur_<slug>_001.webp
   (TIER 2 — on-demand, KHÔNG bundle vào APK).
3. Pack RIÊNG: assets/data/packs/europe_countries_10.json — schema starter_pack.json
   (id/realm/category/name_vi/name_en/image/audio_vi/intelligence_programs/
   created_at); id geo_eur_<slug>_001 (slug không dấu, KHÁC hoàn toàn
   bits đã có); realm "geography"; category "europe_countries"; image
   "assets/tier2/bits/geography/europe_countries/<id>.webp"; audio_vi: null (cổng synth piper khi hợp nhất);
   created_at "2026-12-10T00:00:00Z". KHÔNG sửa starter_pack.json.
4. CẤM sửa file nam châm: starter_pack.json, pubspec.yaml, kanban.md,
   README.md, lib/ (toàn bộ), scripts/, .github/workflows/*,
   docs/project/AGENT-SYNC.md, docs/project/MAILBOX.md,
   docs/project/TASK-PACKS.md, agent-logs của người khác. Việc
   "CẦN GATEWAY" (hợp nhất + synth 10 MP3 + label "europe_countries" (RealmInfo geography đã có) + bump version) là việc cổng — chỉ ghi chú trong log.
5. Ghi log agent-logs/geo030.md theo luật AGENT-SYNC (dòng đầu = Bước 0).
   Subject commit đầu "GEO-030-EUROPE20: ..."; gom ≤5 commit chính trước khi gửi; PR
   vào nhánh cổng arena/f249f525-microview; CI (analyze + test) xanh trước
   khi ghi ✅.
```
## PACK-31 · MÃ VIỆC `LIT-031-WORLDTALES` — Truyện cổ tích thế giới (10 bits TIER 2 — pack riêng)

```
EM NHẬN LIT-031-WORLDTALES — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu. Câu khai
văn bản thuần, không backtick.)

TRƯỚC KHI NHẬN: đọc docs/project/MAILBOX.md — nhận THƯ-31 theo quy trình
7 bước (kiểm 3 lớp chống trùng, bỏ qua thư 🟡 đã có người giữ). Kiểm nhanh:
grep 'LIT-031-WORLDTALES' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='LIT-031-WORLDTALES'. Row 📬 / không ai giữ ⇒ NHẬN;
⏳/🚫 ⇒ KHÔNG; ✅ ⇒ ĐỪNG LÀM LẠI. Rồi đọc docs/project/AGENT-SYNC.md —
tuân thủ luật liên-agent.

Bạn làm việc trong repo GitHub Pabhassaracitto/microview (Flutter — app Doman
Intelligence Bits, hiện 220 bits / v16). NHIỆM VỤ (đợt thư 4): 10 Bits
Truyện cổ tích thế giới — category MỚI "world_fairy_tales" (realm "literature" đã có).

GỢI Ý 10 chủ đề (tự chọn 10, câu chuyện quen thuộc, tích cực, phù hợp trẻ 0-6; facts = tóm tắt cốt truyện + bài học): Bạch Tuyết và bảy chú lùn, Cô bé quàng khăn đỏ, Hansel và Gretel, Jack và cây đậu thần, Công chúa ngủ trong rừng, Chú lính chì kiên cường, Pinocchio, Aladdin và cây đèn thần, Ali Baba và bốn mươi tên cướp, Ba chú heo con.
Truyện VN đã có (Tấm Cám, Thạch Sanh, Nàng tiên cá...) — KHÔNG chọn lại kể cả cùng chuyện dưới tên khác; mỗi truyện thế giới phải có nguồn gốc rõ (Andersen, Grimm, nghìn lẻ một đêm...). Mỗi bit 3 facts tầng 1-3 (tầng 1 nhận biết, tầng 2 chi tiết thú
vị, tầng 3 sâu hơn), mỗi fact 1 câu, dữ kiện CHUẨN XÁC (chuẩn PRD D8), tiếng
Việt chuẩn chính tả, giọng thân thiện trẻ 0-6.

1. Kiểm trùng tên bằng one-off (chạy trực tiếp, KHÔNG lưu file):
   python3 - <<'EOF'
import json, glob
mine = {'Bạch Tuyết và bảy chú lùn', 'Cô bé quàng khăn đỏ', 'Hansel và Gretel', 'Jack và cây đậu thần', 'Công chúa ngủ trong rừng', 'Chú lính chì kiên cường', 'Pinocchio', 'Aladdin và cây đèn thần', 'Ali Baba và bốn mươi tên cướp', 'Ba chú heo con'}
existing = set()
for f in ['assets/data/starter_pack.json'] + glob.glob('assets/data/packs/*.json'):
    existing |= {b['name_vi'] for b in json.load(open(f))}
print('TRÙNG TÊN:', mine & existing or 'KHÔNG ✓')
EOF
2. Ảnh: AI generate — QUY TẮC OWNER "CHỈ ẢNH ĐẸP THÔI": đẹp, sạch, dễ thương,
   KHÔNG watermark, KHÔNG chữ trên ảnh, NỀN TRẮNG THUẦN, chủ đề chiếm ~60-65%
   chiều cao khung, viền trắng RỘNG. webp 1024×1024 (quality ~85-90 — KHÔNG
   nén giảm chất lượng). Lưu assets/tier2/bits/literature/world_fairy_tales/lit_wta_<slug>_001.webp
   (TIER 2 — on-demand, KHÔNG bundle vào APK).
3. Pack RIÊNG: assets/data/packs/world_fairy_tales_10.json — schema starter_pack.json
   (id/realm/category/name_vi/name_en/image/audio_vi/intelligence_programs/
   created_at); id lit_wta_<slug>_001 (slug không dấu, KHÁC hoàn toàn
   bits đã có); realm "literature"; category "world_fairy_tales"; image
   "assets/tier2/bits/literature/world_fairy_tales/<id>.webp"; audio_vi: null (cổng synth piper khi hợp nhất);
   created_at "2026-12-10T00:00:00Z". KHÔNG sửa starter_pack.json.
4. CẤM sửa file nam châm: starter_pack.json, pubspec.yaml, kanban.md,
   README.md, lib/ (toàn bộ), scripts/, .github/workflows/*,
   docs/project/AGENT-SYNC.md, docs/project/MAILBOX.md,
   docs/project/TASK-PACKS.md, agent-logs của người khác. Việc
   "CẦN GATEWAY" (hợp nhất + synth 10 MP3 + label "world_fairy_tales" + bump version) là việc cổng — chỉ ghi chú trong log.
5. Ghi log agent-logs/lit031.md theo luật AGENT-SYNC (dòng đầu = Bước 0).
   Subject commit đầu "LIT-031-WORLDTALES: ..."; gom ≤5 commit chính trước khi gửi; PR
   vào nhánh cổng arena/f249f525-microview; CI (analyze + test) xanh trước
   khi ghi ✅.
```
## PACK-32 · MÃ VIỆC `HIS-032-WORLDFIG` — Nhân vật nổi tiếng thế giới (10 bits TIER 2 — pack riêng)

```
EM NHẬN HIS-032-WORLDFIG — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu. Câu khai
văn bản thuần, không backtick.)

TRƯỚC KHI NHẬN: đọc docs/project/MAILBOX.md — nhận THƯ-32 theo quy trình
7 bước (kiểm 3 lớp chống trùng, bỏ qua thư 🟡 đã có người giữ). Kiểm nhanh:
grep 'HIS-032-WORLDFIG' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='HIS-032-WORLDFIG'. Row 📬 / không ai giữ ⇒ NHẬN;
⏳/🚫 ⇒ KHÔNG; ✅ ⇒ ĐỪNG LÀM LẠI. Rồi đọc docs/project/AGENT-SYNC.md —
tuân thủ luật liên-agent.

Bạn làm việc trong repo GitHub Pabhassaracitto/microview (Flutter — app Doman
Intelligence Bits, hiện 220 bits / v16). NHIỆM VỤ (đợt thư 4): 10 Bits
Nhân vật nổi tiếng thế giới — category MỚI "world_figures" (realm "history" đã có).

GỢI Ý 10 chủ đề (tự chọn 10, người thật có cống hiến cho nhân loại, sự kiện trẻ 0-6 hiểu được, giọng tôn trọng): Albert Einstein, Marie Curie, Isaac Newton, Thomas Edison, Leonardo da Vinci, Wolfgang Amadeus Mozart, Ludwig van Beethoven, Louis Pasteur, Christopher Columbus, Charles Darwin.
Nhân vật VN đã có (Bà Triệu, Hai Bà Trưng, Quang Trung...) — KHÔNG chọn lại; chỉ chọn người THẬT có đóng góp rõ ràng. Mỗi bit 3 facts tầng 1-3 (tầng 1 nhận biết, tầng 2 chi tiết thú
vị, tầng 3 sâu hơn), mỗi fact 1 câu, dữ kiện CHUẨN XÁC (chuẩn PRD D8), tiếng
Việt chuẩn chính tả, giọng thân thiện trẻ 0-6.

1. Kiểm trùng tên bằng one-off (chạy trực tiếp, KHÔNG lưu file):
   python3 - <<'EOF'
import json, glob
mine = {'Albert Einstein', 'Marie Curie', 'Isaac Newton', 'Thomas Edison', 'Leonardo da Vinci', 'Wolfgang Amadeus Mozart', 'Ludwig van Beethoven', 'Louis Pasteur', 'Christopher Columbus', 'Charles Darwin'}
existing = set()
for f in ['assets/data/starter_pack.json'] + glob.glob('assets/data/packs/*.json'):
    existing |= {b['name_vi'] for b in json.load(open(f))}
print('TRÙNG TÊN:', mine & existing or 'KHÔNG ✓')
EOF
2. Ảnh: AI generate — QUY TẮC OWNER "CHỈ ẢNH ĐẸP THÔI": đẹp, sạch, dễ thương,
   KHÔNG watermark, KHÔNG chữ trên ảnh, NỀN TRẮNG THUẦN, chủ đề chiếm ~60-65%
   chiều cao khung, viền trắng RỘNG. webp 1024×1024 (quality ~85-90 — KHÔNG
   nén giảm chất lượng). Lưu assets/tier2/bits/history/world_figures/his_wfig_<slug>_001.webp
   (TIER 2 — on-demand, KHÔNG bundle vào APK).
3. Pack RIÊNG: assets/data/packs/world_figures_10.json — schema starter_pack.json
   (id/realm/category/name_vi/name_en/image/audio_vi/intelligence_programs/
   created_at); id his_wfig_<slug>_001 (slug không dấu, KHÁC hoàn toàn
   bits đã có); realm "history"; category "world_figures"; image
   "assets/tier2/bits/history/world_figures/<id>.webp"; audio_vi: null (cổng synth piper khi hợp nhất);
   created_at "2026-12-10T00:00:00Z". KHÔNG sửa starter_pack.json.
4. CẤM sửa file nam châm: starter_pack.json, pubspec.yaml, kanban.md,
   README.md, lib/ (toàn bộ), scripts/, .github/workflows/*,
   docs/project/AGENT-SYNC.md, docs/project/MAILBOX.md,
   docs/project/TASK-PACKS.md, agent-logs của người khác. Việc
   "CẦN GATEWAY" (hợp nhất + synth 10 MP3 + label "world_figures" + bump version) là việc cổng — chỉ ghi chú trong log.
5. Ghi log agent-logs/his032.md theo luật AGENT-SYNC (dòng đầu = Bước 0).
   Subject commit đầu "HIS-032-WORLDFIG: ..."; gom ≤5 commit chính trước khi gửi; PR
   vào nhánh cổng arena/f249f525-microview; CI (analyze + test) xanh trước
   khi ghi ✅.
```
## PACK-33 · MÃ VIỆC `SCI-033-SPACE` — Vũ trụ & không gian (10 bits TIER 2 — pack riêng)

```
EM NHẬN SCI-033-SPACE — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu. Câu khai
văn bản thuần, không backtick.)

TRƯỚC KHI NHẬN: đọc docs/project/MAILBOX.md — nhận THƯ-33 theo quy trình
7 bước (kiểm 3 lớp chống trùng, bỏ qua thư 🟡 đã có người giữ). Kiểm nhanh:
grep 'SCI-033-SPACE' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='SCI-033-SPACE'. Row 📬 / không ai giữ ⇒ NHẬN;
⏳/🚫 ⇒ KHÔNG; ✅ ⇒ ĐỪNG LÀM LẠI. Rồi đọc docs/project/AGENT-SYNC.md —
tuân thủ luật liên-agent.

Bạn làm việc trong repo GitHub Pabhassaracitto/microview (Flutter — app Doman
Intelligence Bits, hiện 220 bits / v16). NHIỆM VỤ (đợt thư 4): 10 Bits
Vũ trụ & không gian — category MỚI "space" (realm "science" đã có).

GỢI Ý 10 chủ đề (tự chọn 10, vật thể/hiện tượng vũ trụ trực quan, dữ kiện thiên văn CHUẨN XÁC): Hệ Mặt Trời, Sao Hỏa, Sao Thổ, Sao chổi Halley, Thiên hà Andromeda, Vệ tinh nhân tạo, Tàu vũ trụ Apollo 11, Trạm không gian ISS, Vành đai tiểu hành tinh, Phi hành gia.
science/concepts đã có Mặt Trời, Mặt Trăng, Trái Đất, Cầu vồng, Núi lửa; nature/weather đã có Dải Ngân Hà, Sao băng — KHÔNG chọn lại các tên đó. Mỗi bit 3 facts tầng 1-3 (tầng 1 nhận biết, tầng 2 chi tiết thú
vị, tầng 3 sâu hơn), mỗi fact 1 câu, dữ kiện CHUẨN XÁC (chuẩn PRD D8), tiếng
Việt chuẩn chính tả, giọng thân thiện trẻ 0-6.

1. Kiểm trùng tên bằng one-off (chạy trực tiếp, KHÔNG lưu file):
   python3 - <<'EOF'
import json, glob
mine = {'Hệ Mặt Trời', 'Sao Hỏa', 'Sao Thổ', 'Sao chổi Halley', 'Thiên hà Andromeda', 'Vệ tinh nhân tạo', 'Tàu vũ trụ Apollo 11', 'Trạm không gian ISS', 'Vành đai tiểu hành tinh', 'Phi hành gia'}
existing = set()
for f in ['assets/data/starter_pack.json'] + glob.glob('assets/data/packs/*.json'):
    existing |= {b['name_vi'] for b in json.load(open(f))}
print('TRÙNG TÊN:', mine & existing or 'KHÔNG ✓')
EOF
2. Ảnh: AI generate — QUY TẮC OWNER "CHỈ ẢNH ĐẸP THÔI": đẹp, sạch, dễ thương,
   KHÔNG watermark, KHÔNG chữ trên ảnh, NỀN TRẮNG THUẦN, chủ đề chiếm ~60-65%
   chiều cao khung, viền trắng RỘNG. webp 1024×1024 (quality ~85-90 — KHÔNG
   nén giảm chất lượng). Lưu assets/tier2/bits/science/space/sci_spa_<slug>_001.webp
   (TIER 2 — on-demand, KHÔNG bundle vào APK).
3. Pack RIÊNG: assets/data/packs/space_10.json — schema starter_pack.json
   (id/realm/category/name_vi/name_en/image/audio_vi/intelligence_programs/
   created_at); id sci_spa_<slug>_001 (slug không dấu, KHÁC hoàn toàn
   bits đã có); realm "science"; category "space"; image
   "assets/tier2/bits/science/space/<id>.webp"; audio_vi: null (cổng synth piper khi hợp nhất);
   created_at "2026-12-10T00:00:00Z". KHÔNG sửa starter_pack.json.
4. CẤM sửa file nam châm: starter_pack.json, pubspec.yaml, kanban.md,
   README.md, lib/ (toàn bộ), scripts/, .github/workflows/*,
   docs/project/AGENT-SYNC.md, docs/project/MAILBOX.md,
   docs/project/TASK-PACKS.md, agent-logs của người khác. Việc
   "CẦN GATEWAY" (hợp nhất + synth 10 MP3 + label "space" + bump version) là việc cổng — chỉ ghi chú trong log.
5. Ghi log agent-logs/sci033.md theo luật AGENT-SYNC (dòng đầu = Bước 0).
   Subject commit đầu "SCI-033-SPACE: ..."; gom ≤5 commit chính trước khi gửi; PR
   vào nhánh cổng arena/f249f525-microview; CI (analyze + test) xanh trước
   khi ghi ✅.
```
## PACK-34 · MÃ VIỆC `BIO-034-REPTILES` — Bò sát (10 bits TIER 2 — pack riêng)

```
EM NHẬN BIO-034-REPTILES — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu. Câu khai
văn bản thuần, không backtick.)

TRƯỚC KHI NHẬN: đọc docs/project/MAILBOX.md — nhận THƯ-34 theo quy trình
7 bước (kiểm 3 lớp chống trùng, bỏ qua thư 🟡 đã có người giữ). Kiểm nhanh:
grep 'BIO-034-REPTILES' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='BIO-034-REPTILES'. Row 📬 / không ai giữ ⇒ NHẬN;
⏳/🚫 ⇒ KHÔNG; ✅ ⇒ ĐỪNG LÀM LẠI. Rồi đọc docs/project/AGENT-SYNC.md —
tuân thủ luật liên-agent.

Bạn làm việc trong repo GitHub Pabhassaracitto/microview (Flutter — app Doman
Intelligence Bits, hiện 220 bits / v16). NHIỆM VỤ (đợt thư 4): 10 Bits
Bò sát — category MỚI "reptiles" (realm "biology" đã có).

GỢI Ý 10 chủ đề (tự chọn 10, loài bò sát thật, ảnh đẹp dễ thương, facts thân thiện trẻ): Cá sấu, Thằn lằn bóng, Rùa đất, Tắc kè hoa, Kỳ đà, Rùa hộp, Thằn lằn gáy quạt, Rắn đầu rìu (facts nhẹ nhàng, không rùng rợn)... tự chọn đủ 10 loài bò sát.
Rùa biển/Rùa xanh đang được THƯ-16 giữ (động vật biển) — tránh chọn; Ếch/Cóc/Ễnh ương là LƯỠNG CƯ không phải bò sát; côn trùng thuộc category insects riêng. Mỗi bit 3 facts tầng 1-3 (tầng 1 nhận biết, tầng 2 chi tiết thú
vị, tầng 3 sâu hơn), mỗi fact 1 câu, dữ kiện CHUẨN XÁC (chuẩn PRD D8), tiếng
Việt chuẩn chính tả, giọng thân thiện trẻ 0-6.

1. Kiểm trùng tên bằng one-off (chạy trực tiếp, KHÔNG lưu file):
   python3 - <<'EOF'
import json, glob
mine = {'Cá sấu', 'Thằn lằn bóng', 'Rùa đất', 'Tắc kè hoa', 'Kỳ đà', 'Rùa hộp', 'Thằn lằn gáy quạt', 'Rắn đầu rìu (facts nhẹ nhàng', 'không rùng rợn)', 'tự chọn đủ 10 loài bò sát'}
existing = set()
for f in ['assets/data/starter_pack.json'] + glob.glob('assets/data/packs/*.json'):
    existing |= {b['name_vi'] for b in json.load(open(f))}
print('TRÙNG TÊN:', mine & existing or 'KHÔNG ✓')
EOF
2. Ảnh: AI generate — QUY TẮC OWNER "CHỈ ẢNH ĐẸP THÔI": đẹp, sạch, dễ thương,
   KHÔNG watermark, KHÔNG chữ trên ảnh, NỀN TRẮNG THUẦN, chủ đề chiếm ~60-65%
   chiều cao khung, viền trắng RỘNG. webp 1024×1024 (quality ~85-90 — KHÔNG
   nén giảm chất lượng). Lưu assets/tier2/bits/biology/reptiles/bio_rep_<slug>_001.webp
   (TIER 2 — on-demand, KHÔNG bundle vào APK).
3. Pack RIÊNG: assets/data/packs/reptiles_10.json — schema starter_pack.json
   (id/realm/category/name_vi/name_en/image/audio_vi/intelligence_programs/
   created_at); id bio_rep_<slug>_001 (slug không dấu, KHÁC hoàn toàn
   bits đã có); realm "biology"; category "reptiles"; image
   "assets/tier2/bits/biology/reptiles/<id>.webp"; audio_vi: null (cổng synth piper khi hợp nhất);
   created_at "2026-12-10T00:00:00Z". KHÔNG sửa starter_pack.json.
4. CẤM sửa file nam châm: starter_pack.json, pubspec.yaml, kanban.md,
   README.md, lib/ (toàn bộ), scripts/, .github/workflows/*,
   docs/project/AGENT-SYNC.md, docs/project/MAILBOX.md,
   docs/project/TASK-PACKS.md, agent-logs của người khác. Việc
   "CẦN GATEWAY" (hợp nhất + synth 10 MP3 + label "reptiles" + bump version) là việc cổng — chỉ ghi chú trong log.
5. Ghi log agent-logs/bio034.md theo luật AGENT-SYNC (dòng đầu = Bước 0).
   Subject commit đầu "BIO-034-REPTILES: ..."; gom ≤5 commit chính trước khi gửi; PR
   vào nhánh cổng arena/f249f525-microview; CI (analyze + test) xanh trước
   khi ghi ✅.
```
## PACK-35 · MÃ VIỆC `GEO-035-LANDMARKS` — Công trình nổi tiếng thế giới (10 bits TIER 2 — pack riêng)

```
EM NHẬN GEO-035-LANDMARKS — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu. Câu khai
văn bản thuần, không backtick.)

TRƯỚC KHI NHẬN: đọc docs/project/MAILBOX.md — nhận THƯ-35 theo quy trình
7 bước (kiểm 3 lớp chống trùng, bỏ qua thư 🟡 đã có người giữ). Kiểm nhanh:
grep 'GEO-035-LANDMARKS' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='GEO-035-LANDMARKS'. Row 📬 / không ai giữ ⇒ NHẬN;
⏳/🚫 ⇒ KHÔNG; ✅ ⇒ ĐỪNG LÀM LẠI. Rồi đọc docs/project/AGENT-SYNC.md —
tuân thủ luật liên-agent.

Bạn làm việc trong repo GitHub Pabhassaracitto/microview (Flutter — app Doman
Intelligence Bits, hiện 220 bits / v16). NHIỆM VỤ (đợt thư 4): 10 Bits
Công trình nổi tiếng thế giới — category MỚI "landmarks" (realm "geography" đã có).

GỢI Ý 10 chủ đề (tự chọn 10, công trình nổi tiếng, trẻ nhìn hình nhận ra được; facts = nước, thành phố, chi tiết thú vị): Tháp Eiffel, Tháp nghiêng Pisa, Vạn Lý Trường Thành, Tượng Nhân Sư, Kim tự tháp Giza, Taj Mahal, Cầu Golden Gate, Big Ben, Đấu trường Colosseum, Nữ thần Tự do.
Tranh hội họa đã có (Mona Lisa, Đêm đầy sao...) — không trùng; đây là CÔNG TRÌNH/kiến trúc thật ở địa điểm thật. Mỗi bit 3 facts tầng 1-3 (tầng 1 nhận biết, tầng 2 chi tiết thú
vị, tầng 3 sâu hơn), mỗi fact 1 câu, dữ kiện CHUẨN XÁC (chuẩn PRD D8), tiếng
Việt chuẩn chính tả, giọng thân thiện trẻ 0-6.

1. Kiểm trùng tên bằng one-off (chạy trực tiếp, KHÔNG lưu file):
   python3 - <<'EOF'
import json, glob
mine = {'Tháp Eiffel', 'Tháp nghiêng Pisa', 'Vạn Lý Trường Thành', 'Tượng Nhân Sư', 'Kim tự tháp Giza', 'Taj Mahal', 'Cầu Golden Gate', 'Big Ben', 'Đấu trường Colosseum', 'Nữ thần Tự do'}
existing = set()
for f in ['assets/data/starter_pack.json'] + glob.glob('assets/data/packs/*.json'):
    existing |= {b['name_vi'] for b in json.load(open(f))}
print('TRÙNG TÊN:', mine & existing or 'KHÔNG ✓')
EOF
2. Ảnh: AI generate — QUY TẮC OWNER "CHỈ ẢNH ĐẸP THÔI": đẹp, sạch, dễ thương,
   KHÔNG watermark, KHÔNG chữ trên ảnh, NỀN TRẮNG THUẦN, chủ đề chiếm ~60-65%
   chiều cao khung, viền trắng RỘNG. webp 1024×1024 (quality ~85-90 — KHÔNG
   nén giảm chất lượng). Lưu assets/tier2/bits/geography/landmarks/geo_land_<slug>_001.webp
   (TIER 2 — on-demand, KHÔNG bundle vào APK).
3. Pack RIÊNG: assets/data/packs/landmarks_10.json — schema starter_pack.json
   (id/realm/category/name_vi/name_en/image/audio_vi/intelligence_programs/
   created_at); id geo_land_<slug>_001 (slug không dấu, KHÁC hoàn toàn
   bits đã có); realm "geography"; category "landmarks"; image
   "assets/tier2/bits/geography/landmarks/<id>.webp"; audio_vi: null (cổng synth piper khi hợp nhất);
   created_at "2026-12-10T00:00:00Z". KHÔNG sửa starter_pack.json.
4. CẤM sửa file nam châm: starter_pack.json, pubspec.yaml, kanban.md,
   README.md, lib/ (toàn bộ), scripts/, .github/workflows/*,
   docs/project/AGENT-SYNC.md, docs/project/MAILBOX.md,
   docs/project/TASK-PACKS.md, agent-logs của người khác. Việc
   "CẦN GATEWAY" (hợp nhất + synth 10 MP3 + label "landmarks" + bump version) là việc cổng — chỉ ghi chú trong log.
5. Ghi log agent-logs/geo035.md theo luật AGENT-SYNC (dòng đầu = Bước 0).
   Subject commit đầu "GEO-035-LANDMARKS: ..."; gom ≤5 commit chính trước khi gửi; PR
   vào nhánh cổng arena/f249f525-microview; CI (analyze + test) xanh trước
   khi ghi ✅.
```
## PACK-36 · MÃ VIỆC `LAN-036-ALPHABET2` — Chữ cái Việt (phần 2) (10 bits TIER 2 — pack riêng)

```
EM NHẬN LAN-036-ALPHABET2 — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu. Câu khai
văn bản thuần, không backtick.)

TRƯỚC KHI NHẬN: đọc docs/project/MAILBOX.md — nhận THƯ-36 theo quy trình
7 bước (kiểm 3 lớp chống trùng, bỏ qua thư 🟡 đã có người giữ). Kiểm nhanh:
grep 'LAN-036-ALPHABET2' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='LAN-036-ALPHABET2'. Row 📬 / không ai giữ ⇒ NHẬN;
⏳/🚫 ⇒ KHÔNG; ✅ ⇒ ĐỪNG LÀM LẠI. Rồi đọc docs/project/AGENT-SYNC.md —
tuân thủ luật liên-agent.

Bạn làm việc trong repo GitHub Pabhassaracitto/microview (Flutter — app Doman
Intelligence Bits, hiện 220 bits / v16). NHIỆM VỤ (đợt thư 4): 10 Bits
Chữ cái Việt (phần 2) — category GIỮ NGUYÊN "vietnamese_alphabet" mở 10→20 (mốc Doman đầy đủ).

GỢI Ý 10 chủ đề (tự chọn 10, mỗi bit 1 chữ + ví dụ đúng chính tả): Chữ H, Chữ I, Chữ K, Chữ L, Chữ M, Chữ N, Chữ O, Chữ Ô, Chữ Ơ, Chữ P — 10 chữ kế tiếp bảng chữ cái tiếng Việt.
Đã có Chữ A, Ă, Â, B, C, D, Đ, E, Ê, G — KHÔNG chọn lại; fact gắn từ ví dụ dễ thương CÓ chữ đó và PHẢI chính xác (bài học PACK-7). Mỗi bit 3 facts tầng 1-3 (tầng 1 nhận biết, tầng 2 chi tiết thú
vị, tầng 3 sâu hơn), mỗi fact 1 câu, dữ kiện CHUẨN XÁC (chuẩn PRD D8), tiếng
Việt chuẩn chính tả, giọng thân thiện trẻ 0-6.

1. Kiểm trùng tên bằng one-off (chạy trực tiếp, KHÔNG lưu file):
   python3 - <<'EOF'
import json, glob
mine = {'Chữ H', 'Chữ I', 'Chữ K', 'Chữ L', 'Chữ M', 'Chữ N', 'Chữ O', 'Chữ Ô', 'Chữ Ơ', 'Chữ P — 10 chữ kế tiếp bảng chữ cái tiếng Việt'}
existing = set()
for f in ['assets/data/starter_pack.json'] + glob.glob('assets/data/packs/*.json'):
    existing |= {b['name_vi'] for b in json.load(open(f))}
print('TRÙNG TÊN:', mine & existing or 'KHÔNG ✓')
EOF
2. Ảnh: AI generate — QUY TẮC OWNER "CHỈ ẢNH ĐẸP THÔI": đẹp, sạch, dễ thương,
   KHÔNG watermark, KHÔNG chữ trên ảnh, NỀN TRẮNG THUẦN, chủ đề chiếm ~60-65%
   chiều cao khung, viền trắng RỘNG. webp 1024×1024 (quality ~85-90 — KHÔNG
   nén giảm chất lượng). Lưu assets/tier2/bits/language/vietnamese_alphabet/lan_alp_<slug>_001.webp
   (TIER 2 — on-demand, KHÔNG bundle vào APK).
3. Pack RIÊNG: assets/data/packs/vietnamese_alphabet_10.json — schema starter_pack.json
   (id/realm/category/name_vi/name_en/image/audio_vi/intelligence_programs/
   created_at); id lan_alp_<slug>_001 (slug không dấu, KHÁC hoàn toàn
   bits đã có); realm "language"; category "vietnamese_alphabet"; image
   "assets/tier2/bits/language/vietnamese_alphabet/<id>.webp"; audio_vi: null (cổng synth piper khi hợp nhất);
   created_at "2026-12-10T00:00:00Z". KHÔNG sửa starter_pack.json.
4. CẤM sửa file nam châm: starter_pack.json, pubspec.yaml, kanban.md,
   README.md, lib/ (toàn bộ), scripts/, .github/workflows/*,
   docs/project/AGENT-SYNC.md, docs/project/MAILBOX.md,
   docs/project/TASK-PACKS.md, agent-logs của người khác. Việc
   "CẦN GATEWAY" (hợp nhất + synth 10 MP3 + bump version (realm + category đã có, không thêm label)) là việc cổng — chỉ ghi chú trong log.
5. Ghi log agent-logs/lan036.md theo luật AGENT-SYNC (dòng đầu = Bước 0).
   Subject commit đầu "LAN-036-ALPHABET2: ..."; gom ≤5 commit chính trước khi gửi; PR
   vào nhánh cổng arena/f249f525-microview; CI (analyze + test) xanh trước
   khi ghi ✅.
```
## PACK-37 · MÃ VIỆC `SETT-037-SETTINGS` — Màn Cài đặt cho phụ huynh (code task — file mới)

```
EM NHẬN SETT-037-SETTINGS — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu. Câu khai
văn bản thuần, không backtick.)

TRƯỚC KHI NHẬN: đọc docs/project/MAILBOX.md — nhận THƯ-37 theo quy trình
7 bước. Kiểm nhanh: grep 'SETT-037-SETTINGS' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='SETT-037-SETTINGS'. Row 📬 ⇒ NHẬN; ⏳/🚫 ⇒
KHÔNG; ✅ ⇒ ĐỪNG LÀM LẠI. Rồi đọc docs/project/AGENT-SYNC.md.

Bạn làm việc trong repo GitHub Pabhassaracitto/microview (Flutter — app Doman
Intelligence Bits). NHIỆM VỤ (code task): Màn Cài đặt cho phụ huynh — chỉ TẠO
FILE MỚI, không sửa file hiện có:

1. ĐỌC TRƯỚC: lib/core/constants/doman_constants.dart (tốc độ thẻ mặc định
   800ms, range PRD 1.1 là 500-2000), lib/data/repositories/profile_repository.dart
   (settingsBox Hive đã có), lib/domain/audio_service.dart (đổ audio).
2. lib/domain/settings_service.dart (FILE MỚI): đọc/ghi Hive settingsBox ĐÃ
   CÓ — key card_display_ms (int, mặc định 800, clamp 500-2000) và
   sound_enabled (bool, mặc định true); getter/setter + stream nếu tiện.
3. lib/presentation/screens/settings/settings_screen.dart (FILE MỚI): slider
   tốc độ thẻ 500-2000ms + toggle âm thanh, style khớp lib/core/theme, nhãn
   tiếng Việt thân thiện.
4. test/settings_service_test.dart (FILE MỚI): persist đúng giá trị, clamp
   500-2000, mặc định 800 khi chưa đặt.
5. Wire vào app = "CẦN GATEWAY" (lib/app.dart route + nút Home nam châm;
   SessionEngine đọc card_display_ms khi phiên bắt đầu) — chỉ ghi chú trong
   log phần "CẦN GATEWAY", KHÔNG tự wire.
6. CẤM sửa BẤT KỲ file lib/ hiện có; không đụng pubspec/workflows/kanban/
   README/AGENT-SYNC/MAILBOX/TASK-PACKS/agent-logs người khác.
7. Ghi log agent-logs/set037.md (dòng đầu = Bước 0). Subject commit đầu
   "SETT-037-SETTINGS: ..."; gom ≤5 commit; PR vào arena/f249f525-microview;
   CI xanh trước khi ghi ✅.
```

## PACK-38 · MÃ VIỆC `STAT-038-STATS` — Dashboard thống kê thật (code task — P1-1, file mới)

```
EM NHẬN STAT-038-STATS — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu. Câu khai
văn bản thuần, không backtick.)

TRƯỚC KHI NHẬN: đọc docs/project/MAILBOX.md — nhận THƯ-38 theo quy trình
7 bước. Kiểm nhanh: grep 'STAT-038-STATS' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='STAT-038-STATS'. Row 📬 ⇒ NHẬN; ⏳/🚫 ⇒
KHÔNG; ✅ ⇒ ĐỪNG LÀM LẠI. Rồi đọc docs/project/AGENT-SYNC.md.

Bạn làm việc trong repo GitHub Pabhassaracitto/microview (Flutter — app Doman
Intelligence Bits). NHIỆM VỤ (code task — backlog P1-1 "Dashboard real-time,
Home hardcode, homeProvider không dùng"): panel thống kê ĐỌC-TỪ-DỮ-LIỆU-THẬT
— chỉ TẠO FILE MỚI:

1. ĐỌC TRƯỚC: lib/data/repositories/progress_repository.dart +
   lib/domain/bit_lifecycle_service.dart (phase 0-10🌱/11-25📖/26-30🎓/31+✅)
   + lib/presentation/screens/home/home_provider.dart — KHÔNG sửa.
2. lib/presentation/screens/dashboard/stats_panel.dart + stats_provider.dart
   (FILE MỚI): tổng lượt xem, đếm bits theo phase (🌱📖🎓✅), nhóm theo realm
   nếu tiện — tính từ Hive progress + bitsBox thật, KHÔNG hardcode số.
3. test/stats_provider_test.dart (FILE MỚI): aggregate từ dữ liệu giả — đếm
   phase đúng ngưỡng, tổng lượt xem đúng, hộp rỗng không crash.
4. Chèn vào Home = "CẦN GATEWAY" (home_screen nam châm) — chỉ ghi chú trong
   log, KHÔNG tự chèn.
5. CẤM sửa BẤT KỲ file lib/ hiện có (kể cả home_provider). Không đụng file
   nam châm khác.
6. Ghi log agent-logs/sta038.md (dòng đầu = Bước 0). Subject commit đầu
   "STAT-038-STATS: ..."; gom ≤5 commit; PR vào arena/f249f525-microview;
   CI xanh trước khi ghi ✅.
```

## PACK-39 · MÃ VIỆC `APPI-039-APPICON` — Icon app MicroView (code task — asset)

```
EM NHẬN APPI-039-APPICON — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu. Câu khai
văn bản thuần, không backtick.)

TRƯỚC KHI NHẬN: đọc docs/project/MAILBOX.md — nhận THƯ-39 theo quy trình
7 bước. Kiểm nhanh: grep 'APPI-039-APPICON' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='APPI-039-APPICON'. Row 📬 ⇒ NHẬN; ⏳/🚫 ⇒
KHÔNG; ✅ ⇒ ĐỪNG LÀM LẠI. Rồi đọc docs/project/AGENT-SYNC.md.

Bạn làm việc trong repo GitHub Pabhassaracitto/microview (Flutter — app Doman
Intelligence Bits). NHIỆM VỤ (code task — backlog "App icon thay mặc định
Flutter"): thiết kế icon app MicroView:

1. AI generate 1 icon 1024×1024 PNG: hình liên quan trẻ em học qua thẻ
   (sách/thẻ học/mặt cười trẻ), ĐẸP, nhận diện được ở cỡ nhỏ (kiểm lại khi
   thu nhỏ 48px), KHÔNG chữ, KHÔNG watermark. Icon KHÔNG cần nền trắng như
   ảnh bit — nền màu riêng được, ưu tiên đơn giản tinh tươm. Lưu
   assets/app_icon/app_icon.png.
2. Lưu thêm assets/app_icon/app_icon_foreground.png (cùng hình, nền TRONG
   SUỚT, chủ thể thu ~66% giữa — cho adaptive icon Android) nếu công cụ
   hỗ trợ PNG trong suốt; không được thì ghi chú vào log.
3. Kiểm one-off bằng PIL (kích thước 1024×1024, chạy trực tiếp không lưu
   scripts/).
4. Wire icon vào build = "CẦN GATEWAY" (pubspec.yaml thêm dev_dependencies
   flutter_launcher_icons + config, chạy generate — nam châm) — chỉ ghi chú
   trong log, KHÔNG tự sửa pubspec.
5. CẤM sửa pubspec.yaml, android/, workflows, lib/, starter_pack.json,
   kanban/README/AGENT-SYNC/MAILBOX/TASK-PACKS, agent-logs người khác. Chỉ
   tạo thư mục assets/app_icon/ + log riêng.
6. Ghi log agent-logs/app039.md (dòng đầu = Bước 0). Subject commit đầu
   "APPI-039-APPICON: ..."; gom ≤5 commit; PR vào arena/f249f525-microview;
   CI xanh trước khi ghi ✅.
```

## PACK-40 · MÃ VIỆC `EXPO-040-BACKUP` — Xuất dữ liệu backup JSON (code task — file mới)

```
EM NHẬN EXPO-040-BACKUP — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu. Câu khai
văn bản thuần, không backtick.)

TRƯỚC KHI NHẬN: đọc docs/project/MAILBOX.md — nhận THƯ-40 theo quy trình
7 bước. Kiểm nhanh: grep 'EXPO-040-BACKUP' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='EXPO-040-BACKUP'. Row 📬 ⇒ NHẬN; ⏳/🚫 ⇒
KHÔNG; ✅ ⇒ ĐỪNG LÀM LẠI. Rồi đọc docs/project/AGENT-SYNC.md.

Bạn làm việc trong repo GitHub Pabhassaracitto/microview (Flutter — app Doman
Intelligence Bits). NHIỆM VỤ (code task): service xuất dữ liệu backup — chỉ
TẠO FILE MỚI:

1. ĐỌC TRƯỚC: lib/core/database/hive_setup.dart (tên các box) +
   lib/data/models/*.dart (schema ChildProfile / ChildBitProgress).
2. lib/domain/backup_service.dart (FILE MỚI): exportToJson() gom profiles +
   progress + settings thành một Map JSON có schemaVersion + exportedAt +
   child + per-bit progress; không có dữ liệu ⇒ JSON rỗng hợp lệ, KHÔNG crash.
   KHÔNG thêm dependency mới (share/network) — export trả chuỗi/ghi file tạm
   qua path_provider ĐÃ CÓ trong project.
3. test/backup_service_test.dart (FILE MỚI): box có dữ liệu → JSON đủ field,
   box rỗng → hợp lệ, schemaVersion có mặt.
4. Nút "Xuất dữ liệu" trên UI + chia sẻ file = "CẦN GATEWAY" (đích đến màn
   Cài đặt SETT-037 khi hợp nhất) — chỉ ghi chú trong log.
5. CẤM sửa BẤT KỲ file lib/ hiện có, không đụng pubspec/workflows/kanban/
   README/AGENT-SYNC/MAILBOX/TASK-PACKS, agent-logs người khác.
6. Ghi log agent-logs/exp040.md (dòng đầu = Bước 0). Subject commit đầu
   "EXPO-040-BACKUP: ..."; gom ≤5 commit; PR vào arena/f249f525-microview;
   CI xanh trước khi ghi ✅.
```

## PACK-41 · MÃ VIỆC `DOC-041-DATAGUIDE` — Hướng dẫn soạn pack nội dung cho người mới (docs-only)

```
EM NHẬN DOC-041-DATAGUIDE — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu. Câu khai
văn bản thuần, không backtick.)

TRƯỚC KHI NHẬN: đọc docs/project/MAILBOX.md — nhận THƯ-41 theo quy trình
7 bước. Kiểm nhanh: grep 'DOC-041-DATAGUIDE' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='DOC-041-DATAGUIDE'. Row 📬 ⇒ NHẬN; ⏳/🚫 ⇒
KHÔNG; ✅ ⇒ ĐỪNG LÀM LẠI. Rồi đọc docs/project/AGENT-SYNC.md.

Bạn làm việc trong repo GitHub Pabhassaracitto/microview (Flutter — app Doman
Intelligence Bits). NHIỆM VỤ (docs-only): tạo
docs/project/HUONG-DAN-SOAN-PACK.md — hướng dẫn NGƯỜI MỚI soạn 1 pack
10 bits đúng chuẩn (tổng hợp kinh nghiệm đợt thư 3 — 5 pack đạt nghiệm thu):

1. Quy trình hòm thư: nhận THƯ, kiểm 3 lớp, PR khai báo sớm, Bước 0 xưng
   danh, gom commit, PR vào nhánh cổng.
2. Schema JSON 9 field (lấy 1 bit thật trong assets/data/packs làm ví dụ
   trích dẫn — KHÔNG dán cả file).
3. Ảnh: AI generate nền trắng thuần, chủ thể ~60-65% khung, viền trắng rộng,
   webp 1024×1024, KHÔNG chữ/watermark, quy tắc "chỉ ảnh đẹp" — KHÔNG nén.
4. Facts tầng 1-3: mỗi fact 1 câu, dữ kiện chuẩn PRD D8, kiểm chính xác.
5. Kiểm trùng tên/id bằng one-off; lỗi hay gặp (trùng tên, ảnh sai kích
   thước, đường dẫn ảnh lệch, xưng danh sai định dạng).
6. Nguồn tham chiếu: docs/project/TASK-PACKS.md (đọc thôi — KHÔNG sửa) +
   docs/project/MAILBOX.md. CẤM sửa mọi file khác — chỉ tạo đúng 1 file
   docs mới này.
7. Ghi log agent-logs/doc041.md (dòng đầu = Bước 0). Subject commit đầu
   "DOC-041-DATAGUIDE: ..."; PR vào arena/f249f525-microview; CI xanh.
```

## PACK-42 · MÃ VIỆC `AUDIT-042-IMGQA` — Kiểm duyệt 110 ảnh TIER 2 theo chuẩn ảnh đẹp (báo cáo)

```
EM NHẬN AUDIT-042-IMGQA — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu. Câu khai
văn bản thuần, không backtick.)

TRƯỚC KHI NHẬN: đọc docs/project/MAILBOX.md — nhận THƯ-42 theo quy trình
7 bước. Kiểm nhanh: grep 'AUDIT-042-IMGQA' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='AUDIT-042-IMGQA'. Row 📬 ⇒ NHẬN; ⏳/🚫 ⇒
KHÔNG; ✅ ⇒ ĐỪNG LÀM LẠI. Rồi đọc docs/project/AGENT-SYNC.md.

Bạn làm việc trong repo GitHub Pabhassaracitto/microview (Flutter — app Doman
Intelligence Bits). NHIỆM VỤ (audit — BÁO CÁO, không sửa ảnh): kiểm duyệt
TOÀN BỘ ảnh TIER 2 trong assets/tier2/bits/ (110 webp — 60 đợt cũ + 50 đợt
thư 3):

1. Bằng PIL one-off (chạy trực tiếp, KHÔNG lưu scripts/): kích thước
   1024×1024, tỉ lệ nền trắng (khung viền), ước lượng tỉ lệ chủ thể, phát
   hiện ảnh tối/vằn. Nối mỗi ảnh với tên bit qua starter_pack.json.
2. Đánh giá theo nguyên tắc OWNER "CHỈ ẢNH ĐẸP THÔI" + nguyên tắc đạo cụ v3
   (đọc docs/project/agent-logs/his014.md): ảnh có đạo cụ đặc trưng khớp
   fact, đa dạng tư thế/góc, không chữ/watermark (khiểm bằng mô tả — không
   đọc được ảnh thì ghi phương pháp).
3. Output: docs/project/audit/BAO-CAO-ANH-TIER2.md — thống kê tổng + bảng
   phát hiện (ảnh → vấn đề → đề nghị → mức CAO/TRUNG BÌNH/NHẸ). KHÔNG sửa
   ảnh, KHÔNG sửa JSON — đề nghị để cổng quyết.
4. CẤM sửa dữ liệu/ảnh/lib/mọi file khác — chỉ tạo đúng 1 file báo cáo trong
   docs/project/audit/.
5. Ghi log agent-logs/aud042.md (dòng đầu = Bước 0). Subject commit đầu
   "AUDIT-042-IMGQA: ..."; PR vào arena/f249f525-microview; CI xanh.
```

## PACK-43 · MÃ VIỆC `DOC-043-RUNBOOK` — Runbook phát hành phiên bản mới vN (docs-only)

```
EM NHẬN DOC-043-RUNBOOK — nhánh <tên-nhánh-arena-của-em>
(Lý do có Bước 0: cổng đối chiếu nhánh ↔ mã việc khi nghiệm thu. Câu khai
văn bản thuần, không backtick.)

TRƯỚC KHI NHẬN: đọc docs/project/MAILBOX.md — nhận THƯ-43 theo quy trình
7 bước. Kiểm nhanh: grep 'DOC-043-RUNBOOK' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='DOC-043-RUNBOOK'. Row 📬 ⇒ NHẬN; ⏳/🚫 ⇒
KHÔNG; ✅ ⇒ ĐỪNG LÀM LẠI. Rồi đọc docs/project/AGENT-SYNC.md.

Bạn làm việc trong repo GitHub Pabhassaracitto/microview (Flutter — app Doman
Intelligence Bits). NHIỆM VỤ (docs-only): tạo docs/project/RELEASE-RUNBOOK.md —
sổ tay phát hành phiên bản mới, dựa trên trải nghiệm thật của v0.1.0 (ngày
2026-12-10) và .github/workflows/release.yml (ĐỌC THÔI — KHÔNG sửa):

1. Các bước: (1) main tuyến tính + CI xanh; (2) bump pubspec version
   X.Y.Z+n; (3) PR cổng→main merge rebase; (4) push tag vX.Y.Z → release.yml
   tự build APK + tạo Release; (5) verify release (asset, kích thước,
   release notes); (6) cập nhật kanban + bản tin thư; (7) quét nhánh stale.
2. Bài học v0.1.0: Flutter stable mới nhất đòi Gradle mới ⇒ release.yml pin
   Flutter 3.35.5; log Actions sandbox không đọc được ⇒ đọc annotations;
   APK universal ~54MB — ghi nợ --split-per-abi; ký debug key — cài trực
   tiếp được, lên store cần keystore riêng.
3. Checklist cài lại cho LẦN PHÁT HÀNH TIẾP (checkbox trống).
4. CẤM sửa README/workflows/lib/mọi file khác — chỉ tạo đúng 1 file docs
   mới này.
5. Ghi log agent-logs/doc043.md (dòng đầu = Bước 0). Subject commit đầu
   "DOC-043-RUNBOOK: ..."; PR vào arena/f249f525-microview; CI xanh.
```

## PACK-44 · MÃ VIỆC `SLOT-044-PERCAT` — Nhắc per-category — P1-9 phần 2 (code task — file mới + wire gateway)

**Thư: THƯ-44** (đợt thư 5 — xuất 2026-12-11, main @ `aaa78ff` = 300 bits / v18).

```
Bước 0 — khai báo: EM NHẬN SLOT-044-PERCAT — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'SLOT-044-PERCAT' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='SLOT-044-PERCAT'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
P1-9 phần 2: nhắc lịch học theo **từng category** thay vì slot giờ toàn cục
hiện tại. Tạo file mới:
- `lib/domain/reminder_per_category_service.dart`: với mỗi categoryId đang có
  bits, sinh nhắc trong 3 buổi 8/14/19h (config hiện có), vòng luân chuyển
  category — mỗi buổi chọn nhóm category kế tiếp (dựa `lastRemindedAt` lưu
  settings box, KHÔNG thêm dep mới), lọc category theo `cardDisplay` config.
- `test/reminder_per_category_service_test.dart`: unit test sinh slot per
  category, biên 3 buổi, case không có category, case theo vòng luân chuyển.
- Tham khảo (chỉ ĐỌC, KHÔNG sửa): `lib/domain/reminder_slot_helper.dart`,
  `lib/domain/notification_service.dart`, `lib/data/models/session_config.dart`.

## Ràng buộc
- Chỉ 2 file mới + log `docs/project/agent-logs/slot044.md`. Không đụng file
  nam châm (main.dart, app.dart, home_screen.dart, pubspec, workflows…).
- KHÔNG thêm dependency mới (pubspec là file nam châm).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Đấu service vào `notification_service.dart` / `reminder_slot_helper.dart`
  theo thiết kế cổng chốt sau khi review.

## Nghiệm thu
- Test mới pass, CI xanh; thiết kế ghi rõ trong log (bảng category → slot).
```

---

## PACK-45 · MÃ VIỆC `VIMG-045-IMGVALID` — tool/validate_images.py — kiểm ảnh TIER 2 tồn tại + nền trắng ≥75% (code task — lấp điểm mù CI)

**Thư: THƯ-45** (đợt thư 5 — xuất 2026-12-11, main @ `aaa78ff` = 300 bits / v18).

```
Bước 0 — khai báo: EM NHẬN VIMG-045-IMGVALID — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'VIMG-045-IMGVALID' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='VIMG-045-IMGVALID'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Điểm mù CI đã gây 2 sự cố (#86 thiếu 2 ảnh vẫn xanh; 'Ba chú heo con' 74.5%
chỉ bị bắt ở CI cổng). Tạo công cụ kiểm riêng:
- `tool/validate_images.py`: quét mọi `image` trong `assets/data/starter_pack.json`
  + `assets/data/packs/*.json`: (1) file TỒN TẠI; (2) ảnh TIER 2 đo % pixel
  nền trắng (min(r,g,b) ≥ 235) — <75% ⇒ REJECT exit 1; (3) in bảng tổng kết
  theo category. Dùng Pillow — KHÔNG thêm dep Python khác.
- `tool/test_validate_images.py`: self-test với fixture tmp (ảnh trắng/pad
  thiếu/thiếu file) — phải hết lỗi ĐỎ.

## Ràng buộc
- Chỉ 2 file mới + log `docs/project/agent-logs/vimg045.md`. KHÔNG sửa
  ci.yml, validate_packs.py, validate_flashcards.py (nam châm/đã có thợ).
- Chạy được bằng `python3 tool/validate_images.py` trên repo hiện tại.

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Thêm bước chạy vào CI (ci.yml — file cổng).

## Nghiệm thu
- `python3 tool/validate_images.py` PASS trên main (300 bits — các ảnh 'nguy
  cơ' như three_little_pigs đã được pad 77.9%); self-test hết ĐỎ.
```

---

## PACK-46 · MÃ VIỆC `AUDIT-046-SUBJRATIO` — Đo % chủ thể 80 ảnh TIER 2 đợt thư 4 theo chuẩn ảnh đẹp (báo cáo — docs)

**Thư: THƯ-46** (đợt thư 5 — xuất 2026-12-11, main @ `aaa78ff` = 300 bits / v18).

```
Bước 0 — khai báo: EM NHẬN AUDIT-046-SUBJRATIO — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'AUDIT-046-SUBJRATIO' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='AUDIT-046-SUBJRATIO'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Audit THƯ-42 (BAO-CAO-ANH-TIER2.md) khuyến nghị: thân 60–65% / phẳng 55–60%
canvas, nhưng 80 ảnh mới của đợt thư 4 CHƯA đo. Tạo báo cáo
`docs/project/audit/BAO-CAO-ANH-SUBJECT-RATIO-DOT4.md` đo % chủ thể (canvas
không-trống sau khi trừ nền trắng/màu nền) cho 80 ảnh mới: sea_creatures,
europe_countries, world_figures, space, reptiles, landmarks,
vietnamese_alphabet phần 2, world_fairy_tales (mỗi mục 10 ảnh, đo bằng
Pillow — bbox vùng khác nền).

- Bảng từng ảnh: % chủ thể, loại (thân/phẳng), ĐẠT / CAO (cần pad) / THẤP
  (cần crop-zoom chủ đề).
- Chốt danh sách đề nghị re-render + công thức scale cụ thể từng ảnh.
- Đếm % đạt theo nhóm 55–60% (phẳng) và 60–65% (thân) — báo cáo cho owner
  quyết phong cách ảnh (dual-variant `image_real` CHƯA chốt — không sửa ảnh).

## Ràng buộc
- CHỈ tạo đúng 1 file báo cáo + log `docs/project/agent-logs/aud046.md`.
- KHÔNG sửa bất kỳ ảnh nào — chỉ đo và báo cáo.

## Nghiệm thu
- 80/80 ảnh có số đo, bảng đầy đủ, đề nghị hành động cụ thể từng ảnh.
```

---

## PACK-47 · MÃ VIỆC `SCI-047-CONCEPTS20` — Khái niệm khoa học 10→20 (10 bits TIER 2 — science/concepts)

**Thư: THƯ-47** (đợt thư 5 — xuất 2026-12-11, main @ `aaa78ff` = 300 bits / v18).

```
Bước 0 — khai báo: EM NHẬN SCI-047-CONCEPTS20 — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'SCI-047-CONCEPTS20' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='SCI-047-CONCEPTS20'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Mở rộng mục **Khái niệm khoa học** từ 10 → 20 bits (trọn bộ Doman): tạo pack
`assets/data/packs/concepts_10.json` gồm ĐÚNG 10 bits mới, KHÔNG trùng 10 bits cũ
(hiện có: xem 10 id `sci_con_*_001…010` trong starter_pack (category `concepts`)).

- Đặt id: `sci_con_<slug>_001` … `_010` (slug tiếng Anh không dấu, ngắn).
- Mỗi bit: `realm: "science"`, `category: "concepts"`, `name_vi` ĐỦ dài đặc trưng
  (bài học 'Ý' → 'Nước Ý' — tên 1 âm tiết/vật chung chung bị cổng chối),
  `name_en`, `intelligence_programs` đúng 3 tầng (1: mô tả nhìn thấy được —
  bé đọc hình; 2: sự thật thú vị; 3: đào sâu), `image: "assets/tier2/bits/science/concepts/<id>.webp"`,
  **`audio_vi: null`** (CỔNG điền + synth — thợ KHÔNG đặt path audio).

## Ảnh TIER 2 — 10/10 BẮT BUỘC (điểm mù CI đã bị cổng lấp)
- 1024×1024, lưu WEBP `quality=90, method=6` (không nén giảm chất lượng).
- **Nền trắng ≥75% là ngưỡng CỨNG** — CI cổng REJECT dưới 75% (nạn nhân:
  'Ba chú heo con' 74.5% đã bị đá). Chủ thể <75% khung ⇒ pad trắng
  `scale 0.80` trở lên; chủ thể tối vùng chủ đề ⇒ pixel `min(r,g,b)<235` ×0.6–0.7.
- Đề nghị chủ đề (Nam châm, trọng lực, ánh sáng, bóng tối, hơi nước, băng tan, sức nổi, độ ẩm, thời tiết 4 mùa, bóng mây) — có thể đổi nếu tìm được chủ thể đẹp hơn, miễn
  không trùng 10 bits cũ.

## Ràng buộc
- Chỉ tạo ĐÚNG các file mới: pack JSON + 10 ảnh + log
  `docs/project/agent-logs/sci047.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, seed_data_service, pubspec, workflows, MAILBOX,
  AGENT-SYNC, kanban, TASK-PACKS, log thợ khác, mọi file `lib/` hiện có.
- Chạy `python3 tool/validate_packs.py` cục bộ nếu được (PASS, thêm 10 bits).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Hợp nhất 10 bits vào `starter_pack.json`, synth 10 MP3, seed version +1.

## Nghiệm thu
- 10/10 ảnh tồn tại, nền trắng ≥75% (validator cổng chạy PASS 0 REJECT).
- Pack JSON hợp lệ: 10 bits, id unique, 3 tầng facts, audio_vi null.
- CI nhánh thợ xanh (analyze + test).
```

---

## PACK-48 · MÃ VIỆC `MATH-048-NUMBERS20` — Số & hình học 10→20 (10 bits TIER 2 — mathematics/numbers_shapes)

**Thư: THƯ-48** (đợt thư 5 — xuất 2026-12-11, main @ `aaa78ff` = 300 bits / v18).

```
Bước 0 — khai báo: EM NHẬN MATH-048-NUMBERS20 — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'MATH-048-NUMBERS20' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='MATH-048-NUMBERS20'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Mở rộng mục **Số & hình học** từ 10 → 20 bits (trọn bộ Doman): tạo pack
`assets/data/packs/numbers_shapes_10.json` gồm ĐÚNG 10 bits mới, KHÔNG trùng 10 bits cũ
(hiện có: xem 10 id `mat_num_*_001…010` trong starter_pack (category `numbers_shapes`)).

- Đặt id: `mat_num_<slug>_001` … `_010` (slug tiếng Anh không dấu, ngắn).
- Mỗi bit: `realm: "mathematics"`, `category: "numbers_shapes"`, `name_vi` ĐỦ dài đặc trưng
  (bài học 'Ý' → 'Nước Ý' — tên 1 âm tiết/vật chung chung bị cổng chối),
  `name_en`, `intelligence_programs` đúng 3 tầng (1: mô tả nhìn thấy được —
  bé đọc hình; 2: sự thật thú vị; 3: đào sâu), `image: "assets/tier2/bits/mathematics/numbers_shapes/<id>.webp"`,
  **`audio_vi: null`** (CỔNG điền + synth — thợ KHÔNG đặt path audio).

## Ảnh TIER 2 — 10/10 BẮT BUỘC (điểm mù CI đã bị cổng lấp)
- 1024×1024, lưu WEBP `quality=90, method=6` (không nén giảm chất lượng).
- **Nền trắng ≥75% là ngưỡng CỨNG** — CI cổng REJECT dưới 75% (nạn nhân:
  'Ba chú heo con' 74.5% đã bị đá). Chủ thể <75% khung ⇒ pad trắng
  `scale 0.80` trở lên; chủ thể tối vùng chủ đề ⇒ pixel `min(r,g,b)<235` ×0.6–0.7.
- Đề nghị chủ đề (Số 6, 7, 8, 9, 10, 0, hình trụ, hình nón, hình cầu, hình kim cương/rhombus) — có thể đổi nếu tìm được chủ thể đẹp hơn, miễn
  không trùng 10 bits cũ.

## Ràng buộc
- Chỉ tạo ĐÚNG các file mới: pack JSON + 10 ảnh + log
  `docs/project/agent-logs/mat048.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, seed_data_service, pubspec, workflows, MAILBOX,
  AGENT-SYNC, kanban, TASK-PACKS, log thợ khác, mọi file `lib/` hiện có.
- Chạy `python3 tool/validate_packs.py` cục bộ nếu được (PASS, thêm 10 bits).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Hợp nhất 10 bits vào `starter_pack.json`, synth 10 MP3, seed version +1.

## Nghiệm thu
- 10/10 ảnh tồn tại, nền trắng ≥75% (validator cổng chạy PASS 0 REJECT).
- Pack JSON hợp lệ: 10 bits, id unique, 3 tầng facts, audio_vi null.
- CI nhánh thợ xanh (analyze + test).
```

---

## PACK-49 · MÃ VIỆC `ANAT-049-BODYPARTS20` — Bộ phận cơ thể 10→20 (10 bits TIER 2 — anatomy/body_parts)

**Thư: THƯ-49** (đợt thư 5 — xuất 2026-12-11, main @ `aaa78ff` = 300 bits / v18).

```
Bước 0 — khai báo: EM NHẬN ANAT-049-BODYPARTS20 — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'ANAT-049-BODYPARTS20' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='ANAT-049-BODYPARTS20'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Mở rộng mục **Bộ phận cơ thể** từ 10 → 20 bits (trọn bộ Doman): tạo pack
`assets/data/packs/body_parts_10.json` gồm ĐÚNG 10 bits mới, KHÔNG trùng 10 bits cũ
(hiện có: xem 10 id `ana_body_*_001…010` trong starter_pack (category `body_parts`)).

- Đặt id: `ana_body_<slug>_001` … `_010` (slug tiếng Anh không dấu, ngắn).
- Mỗi bit: `realm: "anatomy"`, `category: "body_parts"`, `name_vi` ĐỦ dài đặc trưng
  (bài học 'Ý' → 'Nước Ý' — tên 1 âm tiết/vật chung chung bị cổng chối),
  `name_en`, `intelligence_programs` đúng 3 tầng (1: mô tả nhìn thấy được —
  bé đọc hình; 2: sự thật thú vị; 3: đào sâu), `image: "assets/tier2/bits/anatomy/body_parts/<id>.webp"`,
  **`audio_vi: null`** (CỔNG điền + synth — thợ KHÔNG đặt path audio).

## Ảnh TIER 2 — 10/10 BẮT BUỘC (điểm mù CI đã bị cổng lấp)
- 1024×1024, lưu WEBP `quality=90, method=6` (không nén giảm chất lượng).
- **Nền trắng ≥75% là ngưỡng CỨNG** — CI cổng REJECT dưới 75% (nạn nhân:
  'Ba chú heo con' 74.5% đã bị đá). Chủ thể <75% khung ⇒ pad trắng
  `scale 0.80` trở lên; chủ thể tối vùng chủ đề ⇒ pixel `min(r,g,b)<235` ×0.6–0.7.
- Đề nghị chủ đề (Răng, lưỡi, tóc, móng tay, khớp gối, cổ tay, gân, da, cột sống, lồng ngực) — có thể đổi nếu tìm được chủ thể đẹp hơn, miễn
  không trùng 10 bits cũ.

## Ràng buộc
- Chỉ tạo ĐÚNG các file mới: pack JSON + 10 ảnh + log
  `docs/project/agent-logs/ana049.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, seed_data_service, pubspec, workflows, MAILBOX,
  AGENT-SYNC, kanban, TASK-PACKS, log thợ khác, mọi file `lib/` hiện có.
- Chạy `python3 tool/validate_packs.py` cục bộ nếu được (PASS, thêm 10 bits).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Hợp nhất 10 bits vào `starter_pack.json`, synth 10 MP3, seed version +1.

## Nghiệm thu
- 10/10 ảnh tồn tại, nền trắng ≥75% (validator cổng chạy PASS 0 REJECT).
- Pack JSON hợp lệ: 10 bits, id unique, 3 tầng facts, audio_vi null.
- CI nhánh thợ xanh (analyze + test).
```

---

## PACK-50 · MÃ VIỆC `LIT-050-VNFAIRY20` — Truyện cổ tích Việt Nam 10→20 (10 bits TIER 2 — literature/vietnamese_fairy_tales)

**Thư: THƯ-50** (đợt thư 5 — xuất 2026-12-11, main @ `aaa78ff` = 300 bits / v18).

```
Bước 0 — khai báo: EM NHẬN LIT-050-VNFAIRY20 — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'LIT-050-VNFAIRY20' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='LIT-050-VNFAIRY20'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Mở rộng mục **Truyện cổ tích Việt Nam** từ 10 → 20 bits (trọn bộ Doman): tạo pack
`assets/data/packs/vietnamese_fairy_tales_10.json` gồm ĐÚNG 10 bits mới, KHÔNG trùng 10 bits cũ
(hiện có: xem 10 id `lit_tal_*_001…010` trong starter_pack (category `vietnamese_fairy_tales`)).

- Đặt id: `lit_tal_<slug>_001` … `_010` (slug tiếng Anh không dấu, ngắn).
- Mỗi bit: `realm: "literature"`, `category: "vietnamese_fairy_tales"`, `name_vi` ĐỦ dài đặc trưng
  (bài học 'Ý' → 'Nước Ý' — tên 1 âm tiết/vật chung chung bị cổng chối),
  `name_en`, `intelligence_programs` đúng 3 tầng (1: mô tả nhìn thấy được —
  bé đọc hình; 2: sự thật thú vị; 3: đào sâu), `image: "assets/tier2/bits/literature/vietnamese_fairy_tales/<id>.webp"`,
  **`audio_vi: null`** (CỔNG điền + synth — thợ KHÔNG đặt path audio).

## Ảnh TIER 2 — 10/10 BẮT BUỘC (điểm mù CI đã bị cổng lấp)
- 1024×1024, lưu WEBP `quality=90, method=6` (không nén giảm chất lượng).
- **Nền trắng ≥75% là ngưỡng CỨNG** — CI cổng REJECT dưới 75% (nạn nhân:
  'Ba chú heo con' 74.5% đã bị đá). Chủ thể <75% khung ⇒ pad trắng
  `scale 0.80` trở lên; chủ thể tối vùng chủ đề ⇒ pixel `min(r,g,b)<235` ×0.6–0.7.
- Đề nghị chủ đề (Sơn Tinh – Thủy Tinh, Sọ Dừa, Cây tre trăm đốt, Dã Tràng xe cát biển Đông, Sự tích dưa hấu, Cây vú sữa, Sự tích trầu cau, Thánh Gióng, Ông lão đánh cá và con cá vàng, Hòn đá thần (đổi được nếu chủ thể đẹp hơn)) — có thể đổi nếu tìm được chủ thể đẹp hơn, miễn
  không trùng 10 bits cũ.

## Ràng buộc
- Chỉ tạo ĐÚNG các file mới: pack JSON + 10 ảnh + log
  `docs/project/agent-logs/lit050.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, seed_data_service, pubspec, workflows, MAILBOX,
  AGENT-SYNC, kanban, TASK-PACKS, log thợ khác, mọi file `lib/` hiện có.
- Chạy `python3 tool/validate_packs.py` cục bộ nếu được (PASS, thêm 10 bits).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Hợp nhất 10 bits vào `starter_pack.json`, synth 10 MP3, seed version +1.

## Nghiệm thu
- 10/10 ảnh tồn tại, nền trắng ≥75% (validator cổng chạy PASS 0 REJECT).
- Pack JSON hợp lệ: 10 bits, id unique, 3 tầng facts, audio_vi null.
- CI nhánh thợ xanh (analyze + test).
```

---

## PACK-51 · MÃ VIỆC `INTE-051-EDITLEVELS` — AC-25 — phụ huynh sửa nội dung Intelligence levels (code task — file mới + wire gateway)

**Thư: THƯ-51** (đợt thư 5 — xuất 2026-12-11, main @ `aaa78ff` = 300 bits / v18).

```
Bước 0 — khai báo: EM NHẬN INTE-051-EDITLEVELS — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'INTE-051-EDITLEVELS' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='INTE-051-EDITLEVELS'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
AC-25: IntelligenceScreen hiện CHỈ XEM — phụ huynh cần sửa được fact từng
level (1–10) của một Bit. Tạo file mới:
- `lib/presentation/screens/intelligence/intelligence_edit_sheet.dart`:
  bottom sheet liệt kê các level của Bit, TextField cho từng fact, nút Lưu —
  ghi qua service trong chính file mới (`IntelligenceEditService` cùng file
  hoặc tách `lib/domain/intelligence_edit_service.dart`) cập nhật Hive bitsBox
  an toàn (không ghi đè field khác của Bit).
- `test/intelligence_edit_sheet_test.dart` + `test/intelligence_edit_service_test.dart`:
  test mở sheet, sửa fact, lưu, đọc lại đúng; biên fact rỗng (không cho lưu).
- Tham khảo (chỉ ĐỌC): `lib/presentation/screens/intelligence/…`,
  `lib/data/repositories/progress_repository.dart`, model Bit.

## Ràng buộc
- Chỉ tạo file mới + log `docs/project/agent-logs/intel051.md`. Không đụng
  IntelligenceScreen hiện có, pubspec, workflows.
- Ghi Hive giữ nguyên typeId/adapters — không migration.

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Chèn nút ✏️ vào IntelligenceScreen mở sheet (file nam châm).

## Nghiệm thu
- Test mới pass; lưu fact không làm mất fact các level khác; CI xanh.
```

---


---

## PACK-52 · MÃ VIỆC `BIO-052-PLANTS10` — Thực vật quanh ta (10 bits TIER 2 — biology/plants, realm mới)

**Thư: THƯ-52** (đợt thư 6 — xuất 2026-12-11, main @ `6693376` = 340 bits / v20).

```
Bước 0 — khai báo: EM NHẬN BIO-052-PLANTS10 — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'BIO-052-PLANTS10' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='BIO-052-PLANTS10'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Tạo mục mới **Thực vật quanh ta** (realm `biology`, category `plants` — mục mới hoàn toàn): pack
`assets/data/packs/plants_10.json` gồm ĐÚNG 10 bits (mốc Doman 10/10 cho bộ mới).

- Đặt id: `bio_pla_<slug>_001` … `_010` (slug tiếng Anh không dấu, ngắn).
- Mỗi bit: `realm: "biology"`, `category: "plants"`, `name_vi` ĐỦ dài đặc trưng
  (quy tắc 'Ý' → 'Nước Ý' — tên 1 âm tiết/vật chung chung bị cổng chối),
  `name_en`, `intelligence_programs` đúng 3 tầng (1: mô tả nhìn thấy được —
  bé đọc hình; 2: sự thật thú vị; 3: đào sâu), `image: "assets/tier2/bits/biology/plants/<id>.webp"`,
  **`audio_vi: null`** (CỔNG điền + synth — thợ KHÔNG đặt path audio).

## Ảnh TIER 2 — 10/10 BẮT BUỘC (điểm mù CI đã bị cổng lấp)
- 1024×1024, lưu WEBP `quality=90, method=6` (không nén giảm chất lượng).
- **Nền trắng ≥75% là ngưỡng CỨNG** — CI cổng REJECT dưới 75% (nạn nhân:
  'Ba chú heo con' 74.5% đã bị đá). Chủ thể <75% khung ⇒ pad trắng
  `scale 0.80` trở lên; chủ thể tối vùng chủ đề ⇒ pixel `min(r,g,b)<235` ×0.6–0.7.
- Đề nghị chủ đề (có thể đổi nếu tìm được chủ thể đẹp hơn): Hoa sen, Cây tre, Cây dừa, Lúa chín, Cây chuối, Hoa hồng, Hoa mai, Hoa đào, Cây phượng, Cây cau.

## Ràng buộc
- Chỉ tạo ĐÚNG các file mới: pack JSON + 10 ảnh + log
  `docs/project/agent-logs/plants052.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, seed_data_service, realm_data, pubspec, workflows,
  MAILBOX, AGENT-SYNC, kanban, TASK-PACKS, log thợ khác, mọi file `lib/` hiện có.
- Chạy `python3 tool/validate_packs.py` cục bộ nếu được (PASS, thêm 10 bits).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Hợp nhất 10 bits vào `starter_pack.json`, điền `audio_vi` + synth 10 MP3, seed version +1.
- Thêm category label 'Thực vật quanh ta' (biology/plants).

## Nghiệm thu
- 10/10 ảnh tồn tại, nền trắng ≥75% (validator cổng chạy PASS 0 REJECT).
- Pack JSON hợp lệ: 10 bits, id unique, 3 tầng facts, audio_vi null.
- CI nhánh thợ xanh (analyze + test).
```

---

## PACK-53 · MÃ VIỆC `DINO-053-DINOS10` — Khủng long (10 bits TIER 2 — biology/dinosaurs, realm mới)

**Thư: THƯ-53** (đợt thư 6 — xuất 2026-12-11, main @ `6693376` = 340 bits / v20).

```
Bước 0 — khai báo: EM NHẬN DINO-053-DINOS10 — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'DINO-053-DINOS10' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='DINO-053-DINOS10'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Tạo mục mới **Khủng long** (realm `biology`, category `dinosaurs` — mục mới hoàn toàn): pack
`assets/data/packs/dinosaurs_10.json` gồm ĐÚNG 10 bits (mốc Doman 10/10 cho bộ mới).

- Đặt id: `bio_din_<slug>_001` … `_010` (slug tiếng Anh không dấu, ngắn).
- Mỗi bit: `realm: "biology"`, `category: "dinosaurs"`, `name_vi` ĐỦ dài đặc trưng
  (quy tắc 'Ý' → 'Nước Ý' — tên 1 âm tiết/vật chung chung bị cổng chối),
  `name_en`, `intelligence_programs` đúng 3 tầng (1: mô tả nhìn thấy được —
  bé đọc hình; 2: sự thật thú vị; 3: đào sâu), `image: "assets/tier2/bits/biology/dinosaurs/<id>.webp"`,
  **`audio_vi: null`** (CỔNG điền + synth — thợ KHÔNG đặt path audio).

## Ảnh TIER 2 — 10/10 BẮT BUỘC (điểm mù CI đã bị cổng lấp)
- 1024×1024, lưu WEBP `quality=90, method=6` (không nén giảm chất lượng).
- **Nền trắng ≥75% là ngưỡng CỨNG** — CI cổng REJECT dưới 75% (nạn nhân:
  'Ba chú heo con' 74.5% đã bị đá). Chủ thể <75% khung ⇒ pad trắng
  `scale 0.80` trở lên; chủ thể tối vùng chủ đề ⇒ pixel `min(r,g,b)<235` ×0.6–0.7.
- Đề nghị chủ đề (có thể đổi nếu tìm được chủ thể đẹp hơn): Tyrannosaurus, Triceratops, Stegosaurus, Brachiosaurus, Velociraptor, Spinosaurus, Ankylosaurus, Pteranodon, Parasaurolophus, Diplodocus.
- Tên khủng long khó đọc với trẻ: `name_en` dùng tên chuẩn khoa học, `name_vi` là tên Việt hóa đủ dài (VD 'Khủng long đầu bò' thay vì 'Chú T-rex').

## Ràng buộc
- Chỉ tạo ĐÚNG các file mới: pack JSON + 10 ảnh + log
  `docs/project/agent-logs/dinos053.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, seed_data_service, realm_data, pubspec, workflows,
  MAILBOX, AGENT-SYNC, kanban, TASK-PACKS, log thợ khác, mọi file `lib/` hiện có.
- Chạy `python3 tool/validate_packs.py` cục bộ nếu được (PASS, thêm 10 bits).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Hợp nhất 10 bits vào `starter_pack.json`, điền `audio_vi` + synth 10 MP3, seed version +1.
- Thêm category label 'Khủng long' (biology/dinosaurs).

## Nghiệm thu
- 10/10 ảnh tồn tại, nền trắng ≥75% (validator cổng chạy PASS 0 REJECT).
- Pack JSON hợp lệ: 10 bits, id unique, 3 tầng facts, audio_vi null.
- CI nhánh thợ xanh (analyze + test).
```

---

## PACK-54 · MÃ VIỆC `CUL-054-FOLKGAMES` — Trò chơi dân gian Việt Nam (10 bits TIER 2 — culture/folk_games, realm mới)

**Thư: THƯ-54** (đợt thư 6 — xuất 2026-12-11, main @ `6693376` = 340 bits / v20).

```
Bước 0 — khai báo: EM NHẬN CUL-054-FOLKGAMES — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'CUL-054-FOLKGAMES' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='CUL-054-FOLKGAMES'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Tạo mục mới **Trò chơi dân gian Việt Nam** (realm `culture`, category `folk_games` — mục mới hoàn toàn): pack
`assets/data/packs/folk_games_10.json` gồm ĐÚNG 10 bits (mốc Doman 10/10 cho bộ mới).

- Đặt id: `cul_fol_<slug>_001` … `_010` (slug tiếng Anh không dấu, ngắn).
- Mỗi bit: `realm: "culture"`, `category: "folk_games"`, `name_vi` ĐỦ dài đặc trưng
  (quy tắc 'Ý' → 'Nước Ý' — tên 1 âm tiết/vật chung chung bị cổng chối),
  `name_en`, `intelligence_programs` đúng 3 tầng (1: mô tả nhìn thấy được —
  bé đọc hình; 2: sự thật thú vị; 3: đào sâu), `image: "assets/tier2/bits/culture/folk_games/<id>.webp"`,
  **`audio_vi: null`** (CỔNG điền + synth — thợ KHÔNG đặt path audio).

## Ảnh TIER 2 — 10/10 BẮT BUỘC (điểm mù CI đã bị cổng lấp)
- 1024×1024, lưu WEBP `quality=90, method=6` (không nén giảm chất lượng).
- **Nền trắng ≥75% là ngưỡng CỨNG** — CI cổng REJECT dưới 75% (nạn nhân:
  'Ba chú heo con' 74.5% đã bị đá). Chủ thể <75% khung ⇒ pad trắng
  `scale 0.80` trở lên; chủ thể tối vùng chủ đề ⇒ pixel `min(r,g,b)<235` ×0.6–0.7.
- Đề nghị chủ đề (có thể đổi nếu tìm được chủ thể đẹp hơn): Rồng rắn lên mây, Kéo co, Nhảy dây, Ô ăn quan, Bịt mắt bắt dê, Đánh chuyền, Thả diều, Đá cầu, Trốn tìm, Đi cà kheo.
- Ảnh nên có bé đang chơi (đúng luật trò chơi) — dễ phân biệt các trò với nhau.

## Ràng buộc
- Chỉ tạo ĐÚNG các file mới: pack JSON + 10 ảnh + log
  `docs/project/agent-logs/folk054.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, seed_data_service, realm_data, pubspec, workflows,
  MAILBOX, AGENT-SYNC, kanban, TASK-PACKS, log thợ khác, mọi file `lib/` hiện có.
- Chạy `python3 tool/validate_packs.py` cục bộ nếu được (PASS, thêm 10 bits).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Hợp nhất 10 bits vào `starter_pack.json`, điền `audio_vi` + synth 10 MP3, seed version +1.
- Thêm realm mới `culture` (RealmId.culture + RealmInfo 'Văn hóa' 🎭) + category label 'Trò chơi dân gian' (culture/folk_games).

## Nghiệm thu
- 10/10 ảnh tồn tại, nền trắng ≥75% (validator cổng chạy PASS 0 REJECT).
- Pack JSON hợp lệ: 10 bits, id unique, 3 tầng facts, audio_vi null.
- CI nhánh thợ xanh (analyze + test).
```

---

## PACK-55 · MÃ VIỆC `BIRD-055-BIRDS20` — Chim quanh ta 10→20 (10 bits TIER 2 — biology/birds)

**Thư: THƯ-55** (đợt thư 6 — xuất 2026-12-11, main @ `6693376` = 340 bits / v20).

```
Bước 0 — khai báo: EM NHẬN BIRD-055-BIRDS20 — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'BIRD-055-BIRDS20' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='BIRD-055-BIRDS20'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Mở rộng mục **Chim quanh ta** từ 10 → 20 bits (trọn bộ Doman): tạo pack
`assets/data/packs/birds_extra10.json` gồm ĐÚNG 10 bits mới, KHÔNG trùng 10 bits cũ
(hiện có: xem 10 id `bio_bird_*` trong starter_pack (category `birds`)).

- Đặt id: `bio_bird_<slug>_001` … `_010` (slug tiếng Anh không dấu, ngắn).
- Mỗi bit: `name_vi` ĐỦ dài đặc trưng (quy tắc 'Ý' → 'Nước Ý' — tên
  1 âm tiết/vật chung chung bị cổng chối), `name_en`,
  `intelligence_programs` đúng 3 tầng (1: mô tả nhìn thấy được — bé đọc hình;
  2: sự thật thú vị; 3: đào sâu), `image: "assets/tier2/bits/biology/birds/<id>.webp"`,
  **`audio_vi: null`** (CỔNG điền + synth — thợ KHÔNG đặt path audio).

## Ảnh TIER 2 — 10/10 BẮT BUỘC (điểm mù CI đã bị cổng lấp)
- 1024×1024, lưu WEBP `quality=90, method=6` (không nén giảm chất lượng).
- **Nền trắng ≥75% là ngưỡng CỨNG** — CI cổng REJECT dưới 75% (nạn nhân:
  'Ba chú heo con' 74.5% đã bị đá). Chủ thể <75% khung ⇒ pad trắng
  `scale 0.80` trở lên; chủ thể tối vùng chủ đề ⇒ pixel `min(r,g,b)<235` ×0.6–0.7.
- Đề nghị chủ đề (có thể đổi nếu tìm được chủ thể đẹp hơn): Chim chào mào, Chim yến, Chim họa mi, Chim chích chòe, Chim sáo, Chim bồ câu, Chim vành khuyên, Chim đại bàng, Chim hải âu, Chim bề bề (bói cá).

## Ràng buộc
- Chỉ tạo ĐÚNG các file mới: pack JSON + 10 ảnh + log
  `docs/project/agent-logs/birds055.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, seed_data_service, realm_data, pubspec, workflows,
  MAILBOX, AGENT-SYNC, kanban, TASK-PACKS, log thợ khác, mọi file `lib/` hiện có.
- Chạy `python3 tool/validate_packs.py` cục bộ nếu được (PASS, thêm 10 bits).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Hợp nhất 10 bits vào `starter_pack.json`, điền `audio_vi` + synth 10 MP3, seed version +1.

## Nghiệm thu
- 10/10 ảnh tồn tại, nền trắng ≥75% (validator cổng chạy PASS 0 REJECT).
- Pack JSON hợp lệ: 10 bits, id unique, 3 tầng facts, audio_vi null.
- CI nhánh thợ xanh (analyze + test).
```

---

## PACK-56 · MÃ VIỆC `GEO-056-VNPLACES` — Địa danh Việt Nam (10 bits TIER 2 — geography/vietnam_places, realm mới)

**Thư: THƯ-56** (đợt thư 6 — xuất 2026-12-11, main @ `6693376` = 340 bits / v20).

```
Bước 0 — khai báo: EM NHẬN GEO-056-VNPLACES — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'GEO-056-VNPLACES' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='GEO-056-VNPLACES'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Tạo mục mới **Địa danh Việt Nam** (realm `geography`, category `vietnam_places` — mục mới hoàn toàn): pack
`assets/data/packs/vietnam_places_10.json` gồm ĐÚNG 10 bits (mốc Doman 10/10 cho bộ mới).

- Đặt id: `geo_vnp_<slug>_001` … `_010` (slug tiếng Anh không dấu, ngắn).
- Mỗi bit: `realm: "geography"`, `category: "vietnam_places"`, `name_vi` ĐỦ dài đặc trưng
  (quy tắc 'Ý' → 'Nước Ý' — tên 1 âm tiết/vật chung chung bị cổng chối),
  `name_en`, `intelligence_programs` đúng 3 tầng (1: mô tả nhìn thấy được —
  bé đọc hình; 2: sự thật thú vị; 3: đào sâu), `image: "assets/tier2/bits/geography/vietnam_places/<id>.webp"`,
  **`audio_vi: null`** (CỔNG điền + synth — thợ KHÔNG đặt path audio).

## Ảnh TIER 2 — 10/10 BẮT BUỘC (điểm mù CI đã bị cổng lấp)
- 1024×1024, lưu WEBP `quality=90, method=6` (không nén giảm chất lượng).
- **Nền trắng ≥75% là ngưỡng CỨNG** — CI cổng REJECT dưới 75% (nạn nhân:
  'Ba chú heo con' 74.5% đã bị đá). Chủ thể <75% khung ⇒ pad trắng
  `scale 0.80` trở lên; chủ thể tối vùng chủ đề ⇒ pixel `min(r,g,b)<235` ×0.6–0.7.
- Đề nghị chủ đề (có thể đổi nếu tìm được chủ thể đẹp hơn): Hồ Gươm, Chùa Một Cột, Vịnh Hạ Long, Phố cổ Hội An, Tháp Chăm Ponagar, Đền Hùng, Cầu Rồng Đà Nẵng, Chợ Bến Thành, Đảo Phú Quốc, Cầu Vàng Bà Nà.
- Ảnh công trình/địa danh phải nhận ra được (đúng kiến trúc thật) — không vẽ generic.

## Ràng buộc
- Chỉ tạo ĐÚNG các file mới: pack JSON + 10 ảnh + log
  `docs/project/agent-logs/vnplaces056.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, seed_data_service, realm_data, pubspec, workflows,
  MAILBOX, AGENT-SYNC, kanban, TASK-PACKS, log thợ khác, mọi file `lib/` hiện có.
- Chạy `python3 tool/validate_packs.py` cục bộ nếu được (PASS, thêm 10 bits).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Hợp nhất 10 bits vào `starter_pack.json`, điền `audio_vi` + synth 10 MP3, seed version +1.
- Thêm category label 'Địa danh Việt Nam' (geography/vietnam_places).

## Nghiệm thu
- 10/10 ảnh tồn tại, nền trắng ≥75% (validator cổng chạy PASS 0 REJECT).
- Pack JSON hợp lệ: 10 bits, id unique, 3 tầng facts, audio_vi null.
- CI nhánh thợ xanh (analyze + test).
```

---

## PACK-57 · MÃ VIỆC `TRA-057-VEHICLES20` — Xe cộ & giao thông 10→20 (10 bits TIER 2 — transport/vehicles)

**Thư: THƯ-57** (đợt thư 6 — xuất 2026-12-11, main @ `6693376` = 340 bits / v20).

```
Bước 0 — khai báo: EM NHẬN TRA-057-VEHICLES20 — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'TRA-057-VEHICLES20' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='TRA-057-VEHICLES20'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Mở rộng mục **Xe cộ & giao thông** từ 10 → 20 bits (trọn bộ Doman): tạo pack
`assets/data/packs/vehicles_extra10.json` gồm ĐÚNG 10 bits mới, KHÔNG trùng 10 bits cũ
(hiện có: xem 10 id `tra_veh_*` trong starter_pack (category `vehicles`)).

- Đặt id: `tra_veh_<slug>_001` … `_010` (slug tiếng Anh không dấu, ngắn).
- Mỗi bit: `name_vi` ĐỦ dài đặc trưng (quy tắc 'Ý' → 'Nước Ý' — tên
  1 âm tiết/vật chung chung bị cổng chối), `name_en`,
  `intelligence_programs` đúng 3 tầng (1: mô tả nhìn thấy được — bé đọc hình;
  2: sự thật thú vị; 3: đào sâu), `image: "assets/tier2/bits/transport/vehicles/<id>.webp"`,
  **`audio_vi: null`** (CỔNG điền + synth — thợ KHÔNG đặt path audio).

## Ảnh TIER 2 — 10/10 BẮT BUỘC (điểm mù CI đã bị cổng lấp)
- 1024×1024, lưu WEBP `quality=90, method=6` (không nén giảm chất lượng).
- **Nền trắng ≥75% là ngưỡng CỨNG** — CI cổng REJECT dưới 75% (nạn nhân:
  'Ba chú heo con' 74.5% đã bị đá). Chủ thể <75% khung ⇒ pad trắng
  `scale 0.80` trở lên; chủ thể tối vùng chủ đề ⇒ pixel `min(r,g,b)<235` ×0.6–0.7.
- Đề nghị chủ đề (có thể đổi nếu tìm được chủ thể đẹp hơn): Tàu hỏa, Tàu thủy, Trực thăng, Xe buýt, Xe cứu thương, Xe cứu hỏa, Xe đua, Xe container, Ca nô, Khí cầu.

## Ràng buộc
- Chỉ tạo ĐÚNG các file mới: pack JSON + 10 ảnh + log
  `docs/project/agent-logs/veh057.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, seed_data_service, realm_data, pubspec, workflows,
  MAILBOX, AGENT-SYNC, kanban, TASK-PACKS, log thợ khác, mọi file `lib/` hiện có.
- Chạy `python3 tool/validate_packs.py` cục bộ nếu được (PASS, thêm 10 bits).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Hợp nhất 10 bits vào `starter_pack.json`, điền `audio_vi` + synth 10 MP3, seed version +1.

## Nghiệm thu
- 10/10 ảnh tồn tại, nền trắng ≥75% (validator cổng chạy PASS 0 REJECT).
- Pack JSON hợp lệ: 10 bits, id unique, 3 tầng facts, audio_vi null.
- CI nhánh thợ xanh (analyze + test).
```

---

## PACK-58 · MÃ VIỆC `NAT-058-WEATHER20` — Thời tiết & bầu trời 10→20 (10 bits TIER 2 — nature/weather)

**Thư: THƯ-58** (đợt thư 6 — xuất 2026-12-11, main @ `6693376` = 340 bits / v20).

```
Bước 0 — khai báo: EM NHẬN NAT-058-WEATHER20 — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'NAT-058-WEATHER20' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='NAT-058-WEATHER20'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Mở rộng mục **Thời tiết & bầu trời** từ 10 → 20 bits (trọn bộ Doman): tạo pack
`assets/data/packs/weather_extra10.json` gồm ĐÚNG 10 bits mới, KHÔNG trùng 10 bits cũ
(hiện có: xem 10 id `nat_wea_*` trong starter_pack (category `weather`)).

- Đặt id: `nat_wea_<slug>_001` … `_010` (slug tiếng Anh không dấu, ngắn).
- Mỗi bit: `name_vi` ĐỦ dài đặc trưng (quy tắc 'Ý' → 'Nước Ý' — tên
  1 âm tiết/vật chung chung bị cổng chối), `name_en`,
  `intelligence_programs` đúng 3 tầng (1: mô tả nhìn thấy được — bé đọc hình;
  2: sự thật thú vị; 3: đào sâu), `image: "assets/tier2/bits/nature/weather/<id>.webp"`,
  **`audio_vi: null`** (CỔNG điền + synth — thợ KHÔNG đặt path audio).

## Ảnh TIER 2 — 10/10 BẮT BUỘC (điểm mù CI đã bị cổng lấp)
- 1024×1024, lưu WEBP `quality=90, method=6` (không nén giảm chất lượng).
- **Nền trắng ≥75% là ngưỡng CỨNG** — CI cổng REJECT dưới 75% (nạn nhân:
  'Ba chú heo con' 74.5% đã bị đá). Chủ thể <75% khung ⇒ pad trắng
  `scale 0.80` trở lên; chủ thể tối vùng chủ đề ⇒ pixel `min(r,g,b)<235` ×0.6–0.7.
- Đề nghị chủ đề (có thể đổi nếu tìm được chủ thể đẹp hơn): Cầu vồng, Dông sét, Cơn bão, Sương mù, Mưa đá, Mưa phùn, Nắng nóng, Gió mạnh, Sương sớm, Sương muối.

## Ràng buộc
- Chỉ tạo ĐÚNG các file mới: pack JSON + 10 ảnh + log
  `docs/project/agent-logs/weather058.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, seed_data_service, realm_data, pubspec, workflows,
  MAILBOX, AGENT-SYNC, kanban, TASK-PACKS, log thợ khác, mọi file `lib/` hiện có.
- Chạy `python3 tool/validate_packs.py` cục bộ nếu được (PASS, thêm 10 bits).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Hợp nhất 10 bits vào `starter_pack.json`, điền `audio_vi` + synth 10 MP3, seed version +1.

## Nghiệm thu
- 10/10 ảnh tồn tại, nền trắng ≥75% (validator cổng chạy PASS 0 REJECT).
- Pack JSON hợp lệ: 10 bits, id unique, 3 tầng facts, audio_vi null.
- CI nhánh thợ xanh (analyze + test).
```

---

## PACK-59 · MÃ VIỆC `CUSB-059-CUSTOMBIT` — Custom Bit Creator MVP — phụ huynh tạo thẻ riêng (PRD 6.3, AC-26…30 — code task — file mới + wire gateway)

**Thư: THƯ-59** (đợt thư 6 — xuất 2026-12-11, main @ `6693376` = 340 bits / v20).

```
Bước 0 — khai báo: EM NHẬN CUSB-059-CUSTOMBIT — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'CUSB-059-CUSTOMBIT' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='CUSB-059-CUSTOMBIT'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Custom Bit Creator MVP *(PRD 6.3 — AC-26…30, D9; backlog kanban: "manual crop
fallback — không cần ML Kit cho MVP")*: phụ huynh tự tạo thẻ riêng cho bé.

- `lib/domain/custom_bit_service.dart` (file mới): tạo Bit custom — `name_vi` +
  `name_en`, **3 tầng facts bắt buộc đủ** (thiếu tầng nào ⇒ không cho lưu), ảnh
  chọn từ thư viện máy (image_picker do CỔNG thêm — trong test MOCK picker),
  crop vuông MANUAL (kéo khung trong screen; bỏ qua crop = fit center), id
  `cus_<slug>_<yyyyMMddHHmmss>` unique, categoryId `custom` realm `custom`.
  Lưu vào Hive cùng store Bit hiện có — KHÔNG đụng starter_pack/seed (bit
  custom chỉ tồn tại runtime, không lẫn vào nội dung nền).
- Screen tạo thẻ (file mới `lib/presentation/screens/custom/…`): form tên +
  3 tầng facts + nút chọn ảnh + khung crop vuông đơn giản (không ML Kit).
- `test/custom_bit_service_test.dart` + `test/custom_bit_screen_test.dart`:
  tạo/lưu/đọc lại đúng; biên thiếu fact ⇒ không cho lưu; id unique.

## Ràng buộc
- Chỉ tạo file mới + log `docs/project/agent-logs/custom059.md` (dòng đầu =
  Bước 0). Không đụng IntelligenceScreen, home_provider, main.dart, pubspec,
  workflows, MAILBOX, AGENT-SYNC, kanban, TASK-PACKS, log thợ khác.
- Ghi Hive giữ nguyên typeId/adapters — không migration.

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Thêm dep `image_picker`; wire route `/custom-bit` + nút ➕ trên HomeScreen;
  thêm realm `custom` (RealmId.custom + RealmInfo) + category label 'Riêng của bé'.

## Nghiệm thu
- Test mới pass; bit custom tạo xong hiện trong IntelligenceScreen (danh mục
  'Riêng của bé') và dùng được trong session; CI xanh.
```

---

## PACK-60 · MÃ VIỆC `FOOD-060-FRUITS20` — Trái cây Việt Nam 10→20 (10 bits TIER 2 — food/fruits_vietnam)

**Thư: THƯ-60** (đợt thư 7 — xuất 2026-12-13, main @ `23ac97b` = 420 bits / v22).

```
Bước 0 — khai báo: EM NHẬN FOOD-060-FRUITS20 — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'FOOD-060-FRUITS20' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='FOOD-060-FRUITS20'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Mở rộng mục **Trái cây Việt Nam** từ 10 → 20 bits (trọn bộ Doman): tạo pack
`assets/data/packs/fruits_vietnam_extra10.json` gồm ĐÚNG 10 bits mới, KHÔNG trùng
10 bits cũ (hiện có: xem 10 id `foo_fru_*` trong starter_pack — category `fruits_vietnam`).

- Đặt id: `foo_fru_<slug>_001` … `_010` (slug tiếng Anh không dấu, ngắn — theo mẫu hiện có).
- Mỗi bit: `name_vi` ĐỦ dài đặc trưng (quy tắc 'Ý' → 'Nước Ý' — tên 1 âm tiết/vật
  chung chung bị cổng chối), `name_en`, `intelligence_programs` đúng 3 tầng
  (1: mô tả nhìn thấy được — bé đọc hình; 2: sự thật thú vị; 3: đào sâu),
  `image: "assets/tier2/bits/food/fruits_vietnam/<id>.webp"`,
  **`audio_vi: null`** (CỔNG điền + synth — thợ KHÔNG đặt path audio).
- Realm `food`, category `fruits_vietnam` (GIỮ NGUYÊN — không tạo realm mới).

## Ảnh TIER 2 — 10/10 BẮT BUỘC (điểm mù CI đã bị cổng lấp)
- 1024×1024, lưu WEBP `quality=90, method=6` (không nén giảm chất lượng).
- **Nền trắng ≥75% là ngưỡng CỨNG** — CI cổng REJECT dưới 75% (nạn nhân:
  'Ba chú heo con' 74.5% đã bị đá). Chủ thể <75% khung ⇒ pad trắng
  `scale 0.80` trở lên; chủ thể tối vùng chủ đề ⇒ pixel `min(r,g,b)<235` ×0.6–0.7.
- Đề nghị chủ đề (có thể đổi nếu tìm được chủ thể đẹp hơn): Chôm chôm, Mít, Bưởi, Khế, Chanh dây, Thanh long, Na (mãng cầu ta), Hồng xiêm, Quả hồng, Mãng cầu Xiêm.

## Ràng buộc
- Chỉ tạo ĐÚNG các file mới: pack JSON + 10 ảnh + log
  `docs/project/agent-logs/fruits060.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, seed_data_service, realm_data, pubspec, workflows,
  MAILBOX, AGENT-SYNC, kanban, TASK-PACKS, PRD, log thợ khác, mọi file `lib/` hiện có.
- Chạy `python3 tool/validate_packs.py` cục bộ nếu được (PASS, thêm 10 bits).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Hợp nhất 10 bits vào `starter_pack.json`, điền `audio_vi` + synth 10 MP3, seed version +1 (v23).

## Nghiệm thu
- 10/10 ảnh tồn tại, nền trắng ≥75% (validator cổng chạy PASS 0 REJECT).
- Pack JSON hợp lệ: 10 bits, id unique, 3 tầng facts, audio_vi null.
- CI nhánh thợ xanh (analyze + test).
```

---

## PACK-61 · MÃ VIỆC `JOB-061-PROF20` — Nghề nghiệp 10→20 (10 bits TIER 2 — people/jobs)

**Thư: THƯ-61** (đợt thư 7 — xuất 2026-12-13, main @ `23ac97b` = 420 bits / v22).

```
Bước 0 — khai báo: EM NHẬN JOB-061-PROF20 — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'JOB-061-PROF20' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='JOB-061-PROF20'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Mở rộng mục **Nghề nghiệp** từ 10 → 20 bits (trọn bộ Doman): tạo pack
`assets/data/packs/jobs_extra10.json` gồm ĐÚNG 10 bits mới, KHÔNG trùng 10 bits cũ
(hiện có: xem 10 id `job_pro_*` trong starter_pack — category `jobs`).

- Đặt id: `job_pro_<slug>_001` … `_010` (slug tiếng Anh không dấu, ngắn — theo mẫu hiện có).
- Mỗi bit: `name_vi` ĐỦ dài đặc trưng (quy tắc 'Ý' → 'Nước Ý'), `name_en`,
  `intelligence_programs` đúng 3 tầng (1: mô tả nhìn thấy được; 2: sự thật thú vị;
  3: đào sâu), `image: "assets/tier2/bits/people/jobs/<id>.webp"`,
  **`audio_vi: null`** (CỔNG điền + synth — thợ KHÔNG đặt path audio).
- Realm `people`, category `jobs` (GIỮ NGUYÊN).

## Ảnh TIER 2 — 10/10 BẮT BUỘC (điểm mù CI đã bị cổng lấp)
- 1024×1024, lưu WEBP `quality=90, method=6` (không nén giảm chất lượng).
- **Nền trắng ≥75% là ngưỡng CỨNG** — CI cổng REJECT dưới 75% (nạn nhân:
  'Ba chú heo con' 74.5% đã bị đá). Chủ thể <75% khung ⇒ pad trắng
  `scale 0.80` trở lên; chủ thể tối vùng chủ đề ⇒ pixel `min(r,g,b)<235` ×0.6–0.7.
- Đề nghị chủ đề (có thể đổi nếu tìm được chủ thể đẹp hơn): Bác sĩ thú y, Phi hành gia, Thợ điện, Ngư dân, Cảnh sát, Chiến sĩ, Thợ xây, Bưu tá, Nha sĩ, Thợ cắt tóc.

## Ràng buộc
- Chỉ tạo ĐÚNG các file mới: pack JSON + 10 ảnh + log
  `docs/project/agent-logs/jobs061.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, seed_data_service, realm_data, pubspec, workflows,
  MAILBOX, AGENT-SYNC, kanban, TASK-PACKS, PRD, log thợ khác, mọi file `lib/` hiện có.
- Chạy `python3 tool/validate_packs.py` cục bộ nếu được (PASS, thêm 10 bits).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Hợp nhất 10 bits vào `starter_pack.json`, điền `audio_vi` + synth 10 MP3, seed version +1 (v23).

## Nghiệm thu
- 10/10 ảnh tồn tại, nền trắng ≥75% (validator cổng chạy PASS 0 REJECT).
- Pack JSON hợp lệ: 10 bits, id unique, 3 tầng facts, audio_vi null.
- CI nhánh thợ xanh (analyze + test).
```

---

## PACK-62 · MÃ VIỆC `HOM-062-HOUSE20` — Đồ dùng trong nhà 10→20 (10 bits TIER 2 — home/household)

**Thư: THƯ-62** (đợt thư 7 — xuất 2026-12-13, main @ `23ac97b` = 420 bits / v22).

```
Bước 0 — khai báo: EM NHẬN HOM-062-HOUSE20 — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'HOM-062-HOUSE20' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='HOM-062-HOUSE20'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Mở rộng mục **Đồ dùng trong nhà** từ 10 → 20 bits (trọn bộ Doman): tạo pack
`assets/data/packs/household_extra10.json` gồm ĐÚNG 10 bits mới, KHÔNG trùng 10 bits
cũ (hiện có: xem 10 id `hom_hou_*` trong starter_pack — category `household`).

- Đặt id: `hom_hou_<slug>_001` … `_010` — slug TIẾNG VIỆT không dấu, ngắn, theo
  MẪU HIỆN CÓ (ban_an, ghe_ngoi, may_giat…) — KHÔNG dùng slug tiếng Anh cho pack này.
- Mỗi bit: `name_vi` ĐỦ dài đặc trưng, `name_en`, `intelligence_programs` đúng 3 tầng
  (1: mô tả nhìn thấy được; 2: sự thật thú vị; 3: đào sâu),
  `image: "assets/tier2/bits/home/household/<id>.webp"`,
  **`audio_vi: null`** (CỔNG điền + synth — thợ KHÔNG đặt path audio).
- Realm `home`, category `household` (GIỮ NGUYÊN).

## Ảnh TIER 2 — 10/10 BẮT BUỘC (điểm mù CI đã bị cổng lấp)
- 1024×1024, lưu WEBP `quality=90, method=6` (không nén giảm chất lượng).
- **Nền trắng ≥75% là ngưỡng CỨNG** — CI cổng REJECT dưới 75% (nạn nhân:
  'Ba chú heo con' 74.5% đã bị đá). Chủ thể <75% khung ⇒ pad trắng
  `scale 0.80` trở lên; chủ thể tối vùng chủ đề ⇒ pixel `min(r,g,b)<235` ×0.6–0.7.
- Đề nghị chủ đề (có thể đổi nếu tìm được chủ thể đẹp hơn): Ghế sofa, Cầu thang, Cửa sổ, Máy hút bụi, Nồi cơm điện, Bàn là, Máy điều hòa, Chiếc chăn, Cái tivi, Điện thoại.

## Ràng buộc
- Chỉ tạo ĐÚNG các file mới: pack JSON + 10 ảnh + log
  `docs/project/agent-logs/house062.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, seed_data_service, realm_data, pubspec, workflows,
  MAILBOX, AGENT-SYNC, kanban, TASK-PACKS, PRD, log thợ khác, mọi file `lib/` hiện có.
- Chạy `python3 tool/validate_packs.py` cục bộ nếu được (PASS, thêm 10 bits).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Hợp nhất 10 bits vào `starter_pack.json`, điền `audio_vi` + synth 10 MP3, seed version +1 (v23).

## Nghiệm thu
- 10/10 ảnh tồn tại, nền trắng ≥75% (validator cổng chạy PASS 0 REJECT).
- Pack JSON hợp lệ: 10 bits, id unique, 3 tầng facts, audio_vi null.
- CI nhánh thợ xanh (analyze + test).
```

---

## PACK-63 · MÃ VIỆC `AC43-063-AUDIOP2` — AC-43 phần 2 — ghi âm giọng cha/mẹ cho Bit (code task — file mới + wire gateway)

**Thư: THƯ-63** (đợt thư 7 — xuất 2026-12-13, main @ `23ac97b` = 420 bits / v22).

```
Bước 0 — khai báo: EM NHẬN AC43-063-AUDIOP2 — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'AC43-063-AUDIOP2' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='AC43-063-AUDIOP2'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
AC-43 (P1-10, PR #20) chỉ mới xử lý audio THIẾU (fallback TTS → silent). Phần 2:
phụ huynh GHI ÂM giọng của mình cho nội dung Bit, app ưu tiên phát giọng cha/mẹ
trước, thiếu mới rơi về audio/TTS hiện có. MVP:

- Thêm dep `record` (hoặc package ghi âm nhẹ tương đương — ghi rõ lý do chọn).
- File mới `lib/domain/parent_audio_service.dart`: ghi âm ≤ 15 giây per bit id,
  lưu file app-directory, đường dẫn ghi vào Hive box riêng, ghi đè/xóa được.
- File mới `lib/presentation/screens/parent/parent_audio_screen.dart`: tìm Bit theo
  tên, nút ghi/dừng/phát/xóa — route `/parent-audio`, vào từ SettingsScreen
  (CHỈ thêm 1 ListTile vào màn Settings có sẵn).
- Wire phát: điểm phát audio của session ưu tiên file cha/mẹ nếu tồn tại, fallback
  về path hiện có (đụng TỐI THIỂU 1–2 file phát audio — nêu rõ trong log).
- Permission: Android `RECORD_AUDIO` + iOS `NSMicrophoneUsageDescription`
  (CHỈ thêm 2 dòng permission).

## Ràng buộc
- Được đụng: file mới + đúng danh sách tối thiểu nêu trên (pubspec, 2 permission,
  SettingsScreen, điểm phát audio). CẤM đụng: pack data, starter_pack,
  seed_data_service, realm_data, workflows, MAILBOX, AGENT-SYNC, kanban, TASK-PACKS,
  PRD, log thợ khác.
- Web/CI không ghi âm được: code phải guard platform (không crash web build;
  service test được với recorder/storage fake).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Review wire phát audio trên main — nếu nhánh cắt từ main cũ gây conflict, cổng wire lại tại main.

## Nghiệm thu
- `flutter analyze` + `flutter test` xanh; service có ít nhất 2 test (ghi → lưu path;
  ưu tiên phát cha/mẹ khi file tồn tại — fake recorder/storage).
- CI nhánh thợ xanh.
```

---

## PACK-64 · MÃ VIỆC `OPS-064-REPOCLEAN` — Dọn repo: bỏ flutter_export2605042144.txt + .idea/ (chore)

**Thư: THƯ-64** (đợt thư 7 — xuất 2026-12-13, main @ `23ac97b` = 420 bits / v22).

```
Bước 0 — khai báo: EM NHẬN OPS-064-REPOCLEAN — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'OPS-064-REPOCLEAN' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='OPS-064-REPOCLEAN'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Hai mục rác bị track trong Git dù không thuộc app:
- `flutter_export2605042144.txt` (69 KB, gốc repo) — `git rm`.
- `.idea/` (config IDE, đã có trong .gitignore nhưng file vẫn track) —
  `git rm -r --cached .idea` + xóa khỏi repo.

KHÔNG đụng bất kỳ file nào khác; KHÔNG sửa .gitignore (đã ignore sẵn); KHÔNG đổi
code. Log duy nhất `docs/project/agent-logs/repoclean064.md` (dòng đầu = Bước 0)
ghi các lệnh đã chạy + `git status` sau khi dọn.

## Ràng buộc
- Đúng 2 thay đổi: xóa flutter_export2605042144.txt + bỏ .idea/ khỏi track.

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Không có — PR thay đổi thuần xóa, cổng merge thẳng.

## Nghiệm thu
- `git status` sạch; CI nhánh thợ xanh (analyze + test không đụng gì).
```

---

## PACK-65 · MÃ VIỆC `DEP-065-CELEB` — Quyết định dep celebration: flame vs confetti (PRD 7.1 — báo cáo + áp quyết định)

**Thư: THƯ-65** (đợt thư 7 — xuất 2026-12-13, main @ `23ac97b` = 420 bits / v22).

```
Bước 0 — khai báo: EM NHẬN DEP-065-CELEB — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'DEP-065-CELEB' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='DEP-065-CELEB'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Kanban chờ quyết định: PRD 7.1 chỉ định `flame`, repo đang dùng `confetti ^0.7.0`
+ `lottie` cho celebration khi bé hoàn thành session. Nhiệm vụ:

1. So sánh NGẮN gọn 2 phương án cho đúng use-case celebration (pháo giấy 2–3 giây
   khi hoàn thành session; trẻ 1–6 tuổi; web + Android): kích thước build, API mức cao,
   mức phù hợp, rủi ro maintain.
2. QUYẾT 1 phương án — ghi rõ lý do.
3. ÁP quyết định:
   - Giữ `confetti` ⇒ sửa docs/PRD_v4.md mục 7.1 (flame → confetti + lý do 1 dòng)
     — ĐÂY là thư duy nhất được sửa PRD.
   - Chọn `flame` ⇒ thêm dep flame + thay phần celebration đang dùng confetti/lottie
     bằng hiệu ứng flame tương đương (đụng tối thiểu file celebration hiện có — nêu rõ log).
4. Báo cáo `docs/project/dep-celebration-decision.md`: bảng so sánh + quyết định +
   thay đổi đã làm (không quá ~80 dòng).

## Ràng buộc
- Được đụng: docs/PRD_v4.md (CHỈ mục 7.1), pubspec.yaml (CHỈ dep celebration),
  file celebration đang dùng confetti/lottie (nếu chọn flame), báo cáo mới, log
  `docs/project/agent-logs/depceleb065.md`. CẤM: MAILBOX, AGENT-SYNC, kanban,
  TASK-PACKS, pack data, starter, log thợ khác, mọi vùng khác.

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Cổng cập nhật ghi nhận kanban (card Dep celebration + bảng đối chiếu PRD) theo
  quyết định — thợ KHÔNG đụng kanban.md.

## Nghiệm thu
- Báo cáo có bảng so sánh + quyết định rõ ràng + thay đổi nhất quán với quyết định
  (PRD ↔ code không mâu thuẫn). CI xanh.
```

---

## PACK-66 · MÃ VIỆC `SEA-066-SEA20` — Động vật biển & đại dương 10→20 (10 bits TIER 2 — biology/sea_creatures)

**Thư: THƯ-66** (đợt thư 8 — xuất 2026-12-13, main @ `240442b` = 450 bits / v23).

```
Bước 0 — khai báo: EM NHẬN SEA-066-SEA20 — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'SEA-066-SEA20' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='SEA-066-SEA20'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Mở rộng mục đã có từ 10 → 20 bits (trọn bộ Doman): tạo pack
`assets/data/packs/sea_creatures_extra10.json` gồm ĐÚNG 10 bits mới, KHÔNG trùng 10 bits cũ
(hiện có: xem 10 id `bio_sea_*` trong starter_pack — kiểm trùng trước khi đặt tên).

- Đặt id: `bio_sea_<slug>_011` … `_020` — slug tiếng Anh không dấu, ngắn, theo mẫu hiện có.
- Mỗi bit: `name_vi` ĐỦ dài đặc trưng (quy tắc 'Ý' → 'Nước Ý' — tên 1 âm tiết/vật
  chung chung bị cổng chối), `name_en`, `intelligence_programs` đúng 3 tầng
  (1: mô tả nhìn thấy được — bé đọc hình; 2: sự thật thú vị; 3: đào sâu),
  `image: "assets/tier2/bits/biology/sea_creatures/<id>.webp"`,
  **`audio_vi: null`** (CỔNG điền + synth — thợ KHÔNG đặt path audio).
- Realm `biology`, category `sea_creatures` (GIỮ NGUYÊN — không tạo realm/category mới).

## Ảnh TIER 2 — 10/10 BẮT BUỘC (điểm mù CI đã bị cổng lấp)
- 1024×1024, lưu WEBP `quality=90, method=6` (không nén giảm chất lượng).
- **Nền trắng ≥75% là ngưỡng CỨNG** — CI cổng REJECT dưới 75% (nạn nhân:
  'Ba chú heo con' 74.5% đã bị đá). Chủ thể <75% khung ⇒ pad trắng
  `scale 0.80` trở lên; chủ thể tối vùng chủ đề ⇒ pixel `min(r,g,b)<235` ×0.6–0.7.
- **Contrast chủ thể ≥1.5:1 là ngưỡng CỨNG** (nạn nhân đợt 7: 5 ảnh đồ dùng
  pastel nhạt bị REJECT) — viền/chiến chủ thể phải tối rõ, không pastel loang.
- Đề nghị chủ đề (có thể đổi nếu tìm được chủ thể đẹp hơn): Cá voi xanh, Cá voi sát thủ, Cá đuối, Cá ngựa, Cá ngừ vây xanh, Cá hồi, Cá nóc, Tôm hùm, Cua hoàng đế, Hải quỳ.

## Ràng buộc
- Chỉ tạo ĐÚNG các file mới: pack JSON + 10 ảnh + log
  `docs/project/agent-logs/sea066.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, seed_data_service, realm_data, pubspec, workflows,
  MAILBOX, AGENT-SYNC, kanban, TASK-PACKS, PRD, log thợ khác, mọi file `lib/` hiện có.
- Chạy `python3 tool/validate_packs.py` cục bộ nếu được (PASS, thêm 10 bits).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Hợp nhất 10 bits vào `starter_pack.json`, điền `audio_vi` + synth 10 MP3, seed version +1 (v24).

## Nghiệm thu
- 10/10 ảnh tồn tại, nền trắng ≥75%, contrast ≥1.5 (validator cổng PASS 0 REJECT).
- Pack JSON hợp lệ: 10 bits, id unique, 3 tầng facts, audio_vi null.
- CI nhánh thợ xanh (analyze + test).
```

---

## PACK-67 · MÃ VIỆC `EURO-067-EUROPE20` — Quốc gia châu Âu 10→20 (10 bits TIER 2 — geography/europe_countries)

**Thư: THƯ-67** (đợt thư 8 — xuất 2026-12-13, main @ `240442b` = 450 bits / v23).

```
Bước 0 — khai báo: EM NHẬN EURO-067-EUROPE20 — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'EURO-067-EUROPE20' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='EURO-067-EUROPE20'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Mở rộng mục đã có từ 10 → 20 bits (trọn bộ Doman): tạo pack
`assets/data/packs/europe_countries_extra10.json` gồm ĐÚNG 10 bits mới, KHÔNG trùng 10 bits cũ
(hiện có: xem 10 id `geo_eur_*` trong starter_pack — kiểm trùng trước khi đặt tên).

- Đặt id: `geo_eur_<slug>_011` … `_020` — slug tiếng Anh không dấu, ngắn, theo mẫu hiện có.
- Mỗi bit: `name_vi` ĐỦ dài đặc trưng (quy tắc 'Ý' → 'Nước Ý' — tên 1 âm tiết/vật
  chung chung bị cổng chối), `name_en`, `intelligence_programs` đúng 3 tầng
  (1: mô tả nhìn thấy được — bé đọc hình; 2: sự thật thú vị; 3: đào sâu),
  `image: "assets/tier2/bits/geography/europe_countries/<id>.webp"`,
  **`audio_vi: null`** (CỔNG điền + synth — thợ KHÔNG đặt path audio).
- Realm `geography`, category `europe_countries` (GIỮ NGUYÊN — không tạo realm/category mới).

## Ảnh TIER 2 — 10/10 BẮT BUỘC (điểm mù CI đã bị cổng lấp)
- 1024×1024, lưu WEBP `quality=90, method=6` (không nén giảm chất lượng).
- **Nền trắng ≥75% là ngưỡng CỨNG** — CI cổng REJECT dưới 75% (nạn nhân:
  'Ba chú heo con' 74.5% đã bị đá). Chủ thể <75% khung ⇒ pad trắng
  `scale 0.80` trở lên; chủ thể tối vùng chủ đề ⇒ pixel `min(r,g,b)<235` ×0.6–0.7.
- **Contrast chủ thể ≥1.5:1 là ngưỡng CỨNG** (nạn nhân đợt 7: 5 ảnh đồ dùng
  pastel nhạt bị REJECT) — viền/chiến chủ thể phải tối rõ, không pastel loang.
- Đề nghị chủ đề (có thể đổi nếu tìm được chủ thể đẹp hơn): Tây Ban Nha, Hà Lan, Bồ Đào Nha, Hy Lạp, Thụy Sĩ, Thụy Điển, Na Uy, Ba Lan, Hungary, Áo.

## Ràng buộc
- Chỉ tạo ĐÚNG các file mới: pack JSON + 10 ảnh + log
  `docs/project/agent-logs/europe067.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, seed_data_service, realm_data, pubspec, workflows,
  MAILBOX, AGENT-SYNC, kanban, TASK-PACKS, PRD, log thợ khác, mọi file `lib/` hiện có.
- Chạy `python3 tool/validate_packs.py` cục bộ nếu được (PASS, thêm 10 bits).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Hợp nhất 10 bits vào `starter_pack.json`, điền `audio_vi` + synth 10 MP3, seed version +1 (v24).

## Nghiệm thu
- 10/10 ảnh tồn tại, nền trắng ≥75%, contrast ≥1.5 (validator cổng PASS 0 REJECT).
- Pack JSON hợp lệ: 10 bits, id unique, 3 tầng facts, audio_vi null.
- CI nhánh thợ xanh (analyze + test).
```

---

## PACK-68 · MÃ VIỆC `WFIG-068-WORLDFIG20` — Nhân vật nổi tiếng thế giới 10→20 (10 bits TIER 2 — history/world_figures)

**Thư: THƯ-68** (đợt thư 8 — xuất 2026-12-13, main @ `240442b` = 450 bits / v23).

```
Bước 0 — khai báo: EM NHẬN WFIG-068-WORLDFIG20 — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'WFIG-068-WORLDFIG20' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='WFIG-068-WORLDFIG20'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Mở rộng mục đã có từ 10 → 20 bits (trọn bộ Doman): tạo pack
`assets/data/packs/world_figures_extra10.json` gồm ĐÚNG 10 bits mới, KHÔNG trùng 10 bits cũ
(hiện có: xem 10 id `his_wfig_*` trong starter_pack — kiểm trùng trước khi đặt tên).

- Đặt id: `his_wfig_<slug>_011` … `_020` — slug tiếng Anh không dấu, ngắn, theo mẫu hiện có.
- Mỗi bit: `name_vi` ĐỦ dài đặc trưng (quy tắc 'Ý' → 'Nước Ý' — tên 1 âm tiết/vật
  chung chung bị cổng chối), `name_en`, `intelligence_programs` đúng 3 tầng
  (1: mô tả nhìn thấy được — bé đọc hình; 2: sự thật thú vị; 3: đào sâu),
  `image: "assets/tier2/bits/history/world_figures/<id>.webp"`,
  **`audio_vi: null`** (CỔNG điền + synth — thợ KHÔNG đặt path audio).
- Realm `history`, category `world_figures` (GIỮ NGUYÊN — không tạo realm/category mới).

## Ảnh TIER 2 — 10/10 BẮT BUỘC (điểm mù CI đã bị cổng lấp)
- 1024×1024, lưu WEBP `quality=90, method=6` (không nén giảm chất lượng).
- **Nền trắng ≥75% là ngưỡng CỨNG** — CI cổng REJECT dưới 75% (nạn nhân:
  'Ba chú heo con' 74.5% đã bị đá). Chủ thể <75% khung ⇒ pad trắng
  `scale 0.80` trở lên; chủ thể tối vùng chủ đề ⇒ pixel `min(r,g,b)<235` ×0.6–0.7.
- **Contrast chủ thể ≥1.5:1 là ngưỡng CỨNG** (nạn nhân đợt 7: 5 ảnh đồ dùng
  pastel nhạt bị REJECT) — viền/chiến chủ thể phải tối rõ, không pastel loang.
- Đề nghị chủ đề (có thể đổi nếu tìm được chủ thể đẹp hơn): Isaac Newton, Charles Darwin, Nikola Tesla, Wolfgang Mozart, Ludwig Beethoven, William Shakespeare, Leonardo da Vinci, Mahatma Gandhi, Nelson Mandela, Cleopatra.

## Ràng buộc
- Chỉ tạo ĐÚNG các file mới: pack JSON + 10 ảnh + log
  `docs/project/agent-logs/wfig068.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, seed_data_service, realm_data, pubspec, workflows,
  MAILBOX, AGENT-SYNC, kanban, TASK-PACKS, PRD, log thợ khác, mọi file `lib/` hiện có.
- Chạy `python3 tool/validate_packs.py` cục bộ nếu được (PASS, thêm 10 bits).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Hợp nhất 10 bits vào `starter_pack.json`, điền `audio_vi` + synth 10 MP3, seed version +1 (v24).

## Nghiệm thu
- 10/10 ảnh tồn tại, nền trắng ≥75%, contrast ≥1.5 (validator cổng PASS 0 REJECT).
- Pack JSON hợp lệ: 10 bits, id unique, 3 tầng facts, audio_vi null.
- CI nhánh thợ xanh (analyze + test).
```

---

## PACK-69 · MÃ VIỆC `SPACE-069-SPACE20` — Vũ trụ & không gian 10→20 (10 bits TIER 2 — science/space)

**Thư: THƯ-69** (đợt thư 8 — xuất 2026-12-13, main @ `240442b` = 450 bits / v23).

```
Bước 0 — khai báo: EM NHẬN SPACE-069-SPACE20 — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'SPACE-069-SPACE20' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='SPACE-069-SPACE20'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Mở rộng mục đã có từ 10 → 20 bits (trọn bộ Doman): tạo pack
`assets/data/packs/space_extra10.json` gồm ĐÚNG 10 bits mới, KHÔNG trùng 10 bits cũ
(hiện có: xem 10 id `sci_spa_*` trong starter_pack — kiểm trùng trước khi đặt tên).

- Đặt id: `sci_spa_<slug>_011` … `_020` — slug TIẾNG VIỆT không dấu, ngắn, theo MẪU HIỆN CÓ của pack (đừng trộn tiếng Anh).
- Mỗi bit: `name_vi` ĐỦ dài đặc trưng (quy tắc 'Ý' → 'Nước Ý' — tên 1 âm tiết/vật
  chung chung bị cổng chối), `name_en`, `intelligence_programs` đúng 3 tầng
  (1: mô tả nhìn thấy được — bé đọc hình; 2: sự thật thú vị; 3: đào sâu),
  `image: "assets/tier2/bits/science/space/<id>.webp"`,
  **`audio_vi: null`** (CỔNG điền + synth — thợ KHÔNG đặt path audio).
- Realm `science`, category `space` (GIỮ NGUYÊN — không tạo realm/category mới).

## Ảnh TIER 2 — 10/10 BẮT BUỘC (điểm mù CI đã bị cổng lấp)
- 1024×1024, lưu WEBP `quality=90, method=6` (không nén giảm chất lượng).
- **Nền trắng ≥75% là ngưỡng CỨNG** — CI cổng REJECT dưới 75% (nạn nhân:
  'Ba chú heo con' 74.5% đã bị đá). Chủ thể <75% khung ⇒ pad trắng
  `scale 0.80` trở lên; chủ thể tối vùng chủ đề ⇒ pixel `min(r,g,b)<235` ×0.6–0.7.
- **Contrast chủ thể ≥1.5:1 là ngưỡng CỨNG** (nạn nhân đợt 7: 5 ảnh đồ dùng
  pastel nhạt bị REJECT) — viền/chiến chủ thể phải tối rõ, không pastel loang.
- Đề nghị chủ đề (có thể đổi nếu tìm được chủ thể đẹp hơn): Trái Đất, Mặt Trăng, Sao Hỏa, Sao Thổ, Sao Kim, Sao Thủy, Sao Hải Vương, Tinh vân Orion, Thiên hà Andromeda, Trạm không gian ISS.

## Ràng buộc
- Chỉ tạo ĐÚNG các file mới: pack JSON + 10 ảnh + log
  `docs/project/agent-logs/space069.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, seed_data_service, realm_data, pubspec, workflows,
  MAILBOX, AGENT-SYNC, kanban, TASK-PACKS, PRD, log thợ khác, mọi file `lib/` hiện có.
- Chạy `python3 tool/validate_packs.py` cục bộ nếu được (PASS, thêm 10 bits).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Hợp nhất 10 bits vào `starter_pack.json`, điền `audio_vi` + synth 10 MP3, seed version +1 (v24).

## Nghiệm thu
- 10/10 ảnh tồn tại, nền trắng ≥75%, contrast ≥1.5 (validator cổng PASS 0 REJECT).
- Pack JSON hợp lệ: 10 bits, id unique, 3 tầng facts, audio_vi null.
- CI nhánh thợ xanh (analyze + test).
```

---

## PACK-70 · MÃ VIỆC `REP-070-REPT20` — Bò sát 10→20 (10 bits TIER 2 — biology/reptiles)

**Thư: THƯ-70** (đợt thư 8 — xuất 2026-12-13, main @ `240442b` = 450 bits / v23).

```
Bước 0 — khai báo: EM NHẬN REP-070-REPT20 — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'REP-070-REPT20' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='REP-070-REPT20'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Mở rộng mục đã có từ 10 → 20 bits (trọn bộ Doman): tạo pack
`assets/data/packs/reptiles_extra10.json` gồm ĐÚNG 10 bits mới, KHÔNG trùng 10 bits cũ
(hiện có: xem 10 id `bio_rep_*` trong starter_pack — kiểm trùng trước khi đặt tên).

- Đặt id: `bio_rep_<slug>_011` … `_020` — slug tiếng Anh không dấu, ngắn, theo mẫu hiện có.
- Mỗi bit: `name_vi` ĐỦ dài đặc trưng (quy tắc 'Ý' → 'Nước Ý' — tên 1 âm tiết/vật
  chung chung bị cổng chối), `name_en`, `intelligence_programs` đúng 3 tầng
  (1: mô tả nhìn thấy được — bé đọc hình; 2: sự thật thú vị; 3: đào sâu),
  `image: "assets/tier2/bits/biology/reptiles/<id>.webp"`,
  **`audio_vi: null`** (CỔNG điền + synth — thợ KHÔNG đặt path audio).
- Realm `biology`, category `reptiles` (GIỮ NGUYÊN — không tạo realm/category mới).

## Ảnh TIER 2 — 10/10 BẮT BUỘC (điểm mù CI đã bị cổng lấp)
- 1024×1024, lưu WEBP `quality=90, method=6` (không nén giảm chất lượng).
- **Nền trắng ≥75% là ngưỡng CỨNG** — CI cổng REJECT dưới 75% (nạn nhân:
  'Ba chú heo con' 74.5% đã bị đá). Chủ thể <75% khung ⇒ pad trắng
  `scale 0.80` trở lên; chủ thể tối vùng chủ đề ⇒ pixel `min(r,g,b)<235` ×0.6–0.7.
- **Contrast chủ thể ≥1.5:1 là ngưỡng CỨNG** (nạn nhân đợt 7: 5 ảnh đồ dùng
  pastel nhạt bị REJECT) — viền/chiến chủ thể phải tối rõ, không pastel loang.
- Đề nghị chủ đề (có thể đổi nếu tìm được chủ thể đẹp hơn): Rắn hổ mang, Tắc kè hoa, Trăn đá, Kỳ nhông, Thằn lằn, Cá sấu Mỹ, Rùa da, Rắn chuông, Kỳ ngông, Rắn cạp nong.

## Ràng buộc
- Chỉ tạo ĐÚNG các file mới: pack JSON + 10 ảnh + log
  `docs/project/agent-logs/rept070.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, seed_data_service, realm_data, pubspec, workflows,
  MAILBOX, AGENT-SYNC, kanban, TASK-PACKS, PRD, log thợ khác, mọi file `lib/` hiện có.
- Chạy `python3 tool/validate_packs.py` cục bộ nếu được (PASS, thêm 10 bits).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Hợp nhất 10 bits vào `starter_pack.json`, điền `audio_vi` + synth 10 MP3, seed version +1 (v24).

## Nghiệm thu
- 10/10 ảnh tồn tại, nền trắng ≥75%, contrast ≥1.5 (validator cổng PASS 0 REJECT).
- Pack JSON hợp lệ: 10 bits, id unique, 3 tầng facts, audio_vi null.
- CI nhánh thợ xanh (analyze + test).
```

---

## PACK-71 · MÃ VIỆC `LMK-071-LANDMARK20` — Công trình nổi tiếng thế giới 10→20 (10 bits TIER 2 — geography/landmarks)

**Thư: THƯ-71** (đợt thư 8 — xuất 2026-12-13, main @ `240442b` = 450 bits / v23).

```
Bước 0 — khai báo: EM NHẬN LMK-071-LANDMARK20 — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'LMK-071-LANDMARK20' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='LMK-071-LANDMARK20'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Mở rộng mục đã có từ 10 → 20 bits (trọn bộ Doman): tạo pack
`assets/data/packs/landmarks_extra10.json` gồm ĐÚNG 10 bits mới, KHÔNG trùng 10 bits cũ
(hiện có: xem 10 id `geo_land_*` trong starter_pack — kiểm trùng trước khi đặt tên).

- Đặt id: `geo_land_<slug>_011` … `_020` — slug tiếng Anh không dấu, ngắn, theo mẫu hiện có.
- Mỗi bit: `name_vi` ĐỦ dài đặc trưng (quy tắc 'Ý' → 'Nước Ý' — tên 1 âm tiết/vật
  chung chung bị cổng chối), `name_en`, `intelligence_programs` đúng 3 tầng
  (1: mô tả nhìn thấy được — bé đọc hình; 2: sự thật thú vị; 3: đào sâu),
  `image: "assets/tier2/bits/geography/landmarks/<id>.webp"`,
  **`audio_vi: null`** (CỔNG điền + synth — thợ KHÔNG đặt path audio).
- Realm `geography`, category `landmarks` (GIỮ NGUYÊN — không tạo realm/category mới).

## Ảnh TIER 2 — 10/10 BẮT BUỘC (điểm mù CI đã bị cổng lấp)
- 1024×1024, lưu WEBP `quality=90, method=6` (không nén giảm chất lượng).
- **Nền trắng ≥75% là ngưỡng CỨNG** — CI cổng REJECT dưới 75% (nạn nhân:
  'Ba chú heo con' 74.5% đã bị đá). Chủ thể <75% khung ⇒ pad trắng
  `scale 0.80` trở lên; chủ thể tối vùng chủ đề ⇒ pixel `min(r,g,b)<235` ×0.6–0.7.
- **Contrast chủ thể ≥1.5:1 là ngưỡng CỨNG** (nạn nhân đợt 7: 5 ảnh đồ dùng
  pastel nhạt bị REJECT) — viền/chiến chủ thể phải tối rõ, không pastel loang.
- Đề nghị chủ đề (có thể đổi nếu tìm được chủ thể đẹp hơn): Núi Phú Sĩ, Big Ben, Taj Mahal, Cầu Golden Gate, Kim tự tháp Giza, Vạn Lý Trường Thành, Quảng trường Đỏ, Đấu trường Colosseum, Bức tường Berlin, Đền Angkor Wat.

## Ràng buộc
- Chỉ tạo ĐÚNG các file mới: pack JSON + 10 ảnh + log
  `docs/project/agent-logs/land071.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, seed_data_service, realm_data, pubspec, workflows,
  MAILBOX, AGENT-SYNC, kanban, TASK-PACKS, PRD, log thợ khác, mọi file `lib/` hiện có.
- Chạy `python3 tool/validate_packs.py` cục bộ nếu được (PASS, thêm 10 bits).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Hợp nhất 10 bits vào `starter_pack.json`, điền `audio_vi` + synth 10 MP3, seed version +1 (v24).

## Nghiệm thu
- 10/10 ảnh tồn tại, nền trắng ≥75%, contrast ≥1.5 (validator cổng PASS 0 REJECT).
- Pack JSON hợp lệ: 10 bits, id unique, 3 tầng facts, audio_vi null.
- CI nhánh thợ xanh (analyze + test).
```

---

## PACK-72 · MÃ VIỆC `WTALE-072-WORLDTALE20` — Truyện cổ tích thế giới 10→20 (10 bits TIER 2 — literature/world_fairy_tales)

**Thư: THƯ-72** (đợt thư 8 — xuất 2026-12-13, main @ `240442b` = 450 bits / v23).

```
Bước 0 — khai báo: EM NHẬN WTALE-072-WORLDTALE20 — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'WTALE-072-WORLDTALE20' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='WTALE-072-WORLDTALE20'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Mở rộng mục đã có từ 10 → 20 bits (trọn bộ Doman): tạo pack
`assets/data/packs/world_fairy_tales_extra10.json` gồm ĐÚNG 10 bits mới, KHÔNG trùng 10 bits cũ
(hiện có: xem 10 id `lit_wta_*` trong starter_pack — kiểm trùng trước khi đặt tên).

- Đặt id: `lit_wta_<slug>_011` … `_020` — slug tiếng Anh không dấu, ngắn, theo mẫu hiện có.
- Mỗi bit: `name_vi` ĐỦ dài đặc trưng (quy tắc 'Ý' → 'Nước Ý' — tên 1 âm tiết/vật
  chung chung bị cổng chối), `name_en`, `intelligence_programs` đúng 3 tầng
  (1: mô tả nhìn thấy được — bé đọc hình; 2: sự thật thú vị; 3: đào sâu),
  `image: "assets/tier2/bits/literature/world_fairy_tales/<id>.webp"`,
  **`audio_vi: null`** (CỔNG điền + synth — thợ KHÔNG đặt path audio).
- Realm `literature`, category `world_fairy_tales` (GIỮ NGUYÊN — không tạo realm/category mới).

## Ảnh TIER 2 — 10/10 BẮT BUỘC (điểm mù CI đã bị cổng lấp)
- 1024×1024, lưu WEBP `quality=90, method=6` (không nén giảm chất lượng).
- **Nền trắng ≥75% là ngưỡng CỨNG** — CI cổng REJECT dưới 75% (nạn nhân:
  'Ba chú heo con' 74.5% đã bị đá). Chủ thể <75% khung ⇒ pad trắng
  `scale 0.80` trở lên; chủ thể tối vùng chủ đề ⇒ pixel `min(r,g,b)<235` ×0.6–0.7.
- **Contrast chủ thể ≥1.5:1 là ngưỡng CỨNG** (nạn nhân đợt 7: 5 ảnh đồ dùng
  pastel nhạt bị REJECT) — viền/chiến chủ thể phải tối rõ, không pastel loang.
- Đề nghị chủ đề (có thể đổi nếu tìm được chủ thể đẹp hơn): Lọ lem, Nàng tiên cá, Aladdin và cây đèn thần, Alibaba và 40 tên cướp, Pinocchio, Peter Pan, Robin Hood, Cô bé quàng khăn đỏ, Hoàng tử ếch, Hansel và Gretel.

## Ràng buộc
- Chỉ tạo ĐÚNG các file mới: pack JSON + 10 ảnh + log
  `docs/project/agent-logs/wtale072.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, seed_data_service, realm_data, pubspec, workflows,
  MAILBOX, AGENT-SYNC, kanban, TASK-PACKS, PRD, log thợ khác, mọi file `lib/` hiện có.
- Chạy `python3 tool/validate_packs.py` cục bộ nếu được (PASS, thêm 10 bits).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Hợp nhất 10 bits vào `starter_pack.json`, điền `audio_vi` + synth 10 MP3, seed version +1 (v24).

## Nghiệm thu
- 10/10 ảnh tồn tại, nền trắng ≥75%, contrast ≥1.5 (validator cổng PASS 0 REJECT).
- Pack JSON hợp lệ: 10 bits, id unique, 3 tầng facts, audio_vi null.
- CI nhánh thợ xanh (analyze + test).
```

---

## PACK-73 · MÃ VIỆC `PLA-073-PLANTS20` — Thực vật quanh ta 10→20 (10 bits TIER 2 — biology/plants)

**Thư: THƯ-73** (đợt thư 8 — xuất 2026-12-13, main @ `240442b` = 450 bits / v23).

```
Bước 0 — khai báo: EM NHẬN PLA-073-PLANTS20 — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'PLA-073-PLANTS20' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='PLA-073-PLANTS20'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Mở rộng mục đã có từ 10 → 20 bits (trọn bộ Doman): tạo pack
`assets/data/packs/plants_extra10.json` gồm ĐÚNG 10 bits mới, KHÔNG trùng 10 bits cũ
(hiện có: xem 10 id `bio_pla_*` trong starter_pack — kiểm trùng trước khi đặt tên).

- Đặt id: `bio_pla_<slug>_011` … `_020` — slug TIẾNG VIỆT không dấu, ngắn, theo MẪU HIỆN CÓ của pack (đừng trộn tiếng Anh).
- Mỗi bit: `name_vi` ĐỦ dài đặc trưng (quy tắc 'Ý' → 'Nước Ý' — tên 1 âm tiết/vật
  chung chung bị cổng chối), `name_en`, `intelligence_programs` đúng 3 tầng
  (1: mô tả nhìn thấy được — bé đọc hình; 2: sự thật thú vị; 3: đào sâu),
  `image: "assets/tier2/bits/biology/plants/<id>.webp"`,
  **`audio_vi: null`** (CỔNG điền + synth — thợ KHÔNG đặt path audio).
- Realm `biology`, category `plants` (GIỮ NGUYÊN — không tạo realm/category mới).

## Ảnh TIER 2 — 10/10 BẮT BUỘC (điểm mù CI đã bị cổng lấp)
- 1024×1024, lưu WEBP `quality=90, method=6` (không nén giảm chất lượng).
- **Nền trắng ≥75% là ngưỡng CỨNG** — CI cổng REJECT dưới 75% (nạn nhân:
  'Ba chú heo con' 74.5% đã bị đá). Chủ thể <75% khung ⇒ pad trắng
  `scale 0.80` trở lên; chủ thể tối vùng chủ đề ⇒ pixel `min(r,g,b)<235` ×0.6–0.7.
- **Contrast chủ thể ≥1.5:1 là ngưỡng CỨNG** (nạn nhân đợt 7: 5 ảnh đồ dùng
  pastel nhạt bị REJECT) — viền/chiến chủ thể phải tối rõ, không pastel loang.
- Đề nghị chủ đề (có thể đổi nếu tìm được chủ thể đẹp hơn): Hoa hồng, Hoa sen, Hoa hướng dương, Cây lúa, Cây dừa, Cây phượng, Cây lộc vừng, Cây hoa mai, Cây hoa đào, Cây bàng.

## Ràng buộc
- Chỉ tạo ĐÚNG các file mới: pack JSON + 10 ảnh + log
  `docs/project/agent-logs/plants073.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, seed_data_service, realm_data, pubspec, workflows,
  MAILBOX, AGENT-SYNC, kanban, TASK-PACKS, PRD, log thợ khác, mọi file `lib/` hiện có.
- Chạy `python3 tool/validate_packs.py` cục bộ nếu được (PASS, thêm 10 bits).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Hợp nhất 10 bits vào `starter_pack.json`, điền `audio_vi` + synth 10 MP3, seed version +1 (v24).

## Nghiệm thu
- 10/10 ảnh tồn tại, nền trắng ≥75%, contrast ≥1.5 (validator cổng PASS 0 REJECT).
- Pack JSON hợp lệ: 10 bits, id unique, 3 tầng facts, audio_vi null.
- CI nhánh thợ xanh (analyze + test).
```

---

## PACK-74 · MÃ VIỆC `DINO-074-DINOS20` — Khủng long 10→20 (10 bits TIER 2 — biology/dinosaurs)

**Thư: THƯ-74** (đợt thư 8 — xuất 2026-12-13, main @ `240442b` = 450 bits / v23).

```
Bước 0 — khai báo: EM NHẬN DINO-074-DINOS20 — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'DINO-074-DINOS20' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='DINO-074-DINOS20'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Mở rộng mục đã có từ 10 → 20 bits (trọn bộ Doman): tạo pack
`assets/data/packs/dinosaurs_extra10.json` gồm ĐÚNG 10 bits mới, KHÔNG trùng 10 bits cũ
(hiện có: xem 10 id `bio_din_*` trong starter_pack — kiểm trùng trước khi đặt tên).

- Đặt id: `bio_din_<slug>_011` … `_020` — slug tiếng Anh không dấu, ngắn, theo mẫu hiện có.
- Mỗi bit: `name_vi` ĐỦ dài đặc trưng (quy tắc 'Ý' → 'Nước Ý' — tên 1 âm tiết/vật
  chung chung bị cổng chối), `name_en`, `intelligence_programs` đúng 3 tầng
  (1: mô tả nhìn thấy được — bé đọc hình; 2: sự thật thú vị; 3: đào sâu),
  `image: "assets/tier2/bits/biology/dinosaurs/<id>.webp"`,
  **`audio_vi: null`** (CỔNG điền + synth — thợ KHÔNG đặt path audio).
- Realm `biology`, category `dinosaurs` (GIỮ NGUYÊN — không tạo realm/category mới).

## Ảnh TIER 2 — 10/10 BẮT BUỘC (điểm mù CI đã bị cổng lấp)
- 1024×1024, lưu WEBP `quality=90, method=6` (không nén giảm chất lượng).
- **Nền trắng ≥75% là ngưỡng CỨNG** — CI cổng REJECT dưới 75% (nạn nhân:
  'Ba chú heo con' 74.5% đã bị đá). Chủ thể <75% khung ⇒ pad trắng
  `scale 0.80` trở lên; chủ thể tối vùng chủ đề ⇒ pixel `min(r,g,b)<235` ×0.6–0.7.
- **Contrast chủ thể ≥1.5:1 là ngưỡng CỨNG** (nạn nhân đợt 7: 5 ảnh đồ dùng
  pastel nhạt bị REJECT) — viền/chiến chủ thể phải tối rõ, không pastel loang.
- Đề nghị chủ đề (có thể đổi nếu tìm được chủ thể đẹp hơn): Pteranodon, Styracosaurus, Iguanodon, Mosasaurus, Plesiosaurus, Gallimimus, Protoceratops, Dilophosaurus, Troodon, Therizinosaurus (name_vi theo mẫu 'Khủng long …').

## Ràng buộc
- Chỉ tạo ĐÚNG các file mới: pack JSON + 10 ảnh + log
  `docs/project/agent-logs/dinos074.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, seed_data_service, realm_data, pubspec, workflows,
  MAILBOX, AGENT-SYNC, kanban, TASK-PACKS, PRD, log thợ khác, mọi file `lib/` hiện có.
- Chạy `python3 tool/validate_packs.py` cục bộ nếu được (PASS, thêm 10 bits).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Hợp nhất 10 bits vào `starter_pack.json`, điền `audio_vi` + synth 10 MP3, seed version +1 (v24).

## Nghiệm thu
- 10/10 ảnh tồn tại, nền trắng ≥75%, contrast ≥1.5 (validator cổng PASS 0 REJECT).
- Pack JSON hợp lệ: 10 bits, id unique, 3 tầng facts, audio_vi null.
- CI nhánh thợ xanh (analyze + test).
```

---

## PACK-75 · MÃ VIỆC `FOLK-075-FOLK20` — Trò chơi dân gian Việt Nam 10→20 (10 bits TIER 2 — culture/folk_games)

**Thư: THƯ-75** (đợt thư 8 — xuất 2026-12-13, main @ `240442b` = 450 bits / v23).

```
Bước 0 — khai báo: EM NHẬN FOLK-075-FOLK20 — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'FOLK-075-FOLK20' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='FOLK-075-FOLK20'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Mở rộng mục đã có từ 10 → 20 bits (trọn bộ Doman): tạo pack
`assets/data/packs/folk_games_extra10.json` gồm ĐÚNG 10 bits mới, KHÔNG trùng 10 bits cũ
(hiện có: xem 10 id `cul_fol_*` trong starter_pack — kiểm trùng trước khi đặt tên).

- Đặt id: `cul_fol_<slug>_011` … `_020` — slug tiếng Anh không dấu, ngắn, theo mẫu hiện có. (mẫu hiện có: dragon_snake, tug_of_war…)
- Mỗi bit: `name_vi` ĐỦ dài đặc trưng (quy tắc 'Ý' → 'Nước Ý' — tên 1 âm tiết/vật
  chung chung bị cổng chối), `name_en`, `intelligence_programs` đúng 3 tầng
  (1: mô tả nhìn thấy được — bé đọc hình; 2: sự thật thú vị; 3: đào sâu),
  `image: "assets/tier2/bits/culture/folk_games/<id>.webp"`,
  **`audio_vi: null`** (CỔNG điền + synth — thợ KHÔNG đặt path audio).
- Realm `culture`, category `folk_games` (GIỮ NGUYÊN — không tạo realm/category mới).

## Ảnh TIER 2 — 10/10 BẮT BUỘC (điểm mù CI đã bị cổng lấp)
- 1024×1024, lưu WEBP `quality=90, method=6` (không nén giảm chất lượng).
- **Nền trắng ≥75% là ngưỡng CỨNG** — CI cổng REJECT dưới 75% (nạn nhân:
  'Ba chú heo con' 74.5% đã bị đá). Chủ thể <75% khung ⇒ pad trắng
  `scale 0.80` trở lên; chủ thể tối vùng chủ đề ⇒ pixel `min(r,g,b)<235` ×0.6–0.7.
- **Contrast chủ thể ≥1.5:1 là ngưỡng CỨNG** (nạn nhân đợt 7: 5 ảnh đồ dùng
  pastel nhạt bị REJECT) — viền/chiến chủ thể phải tối rõ, không pastel loang.
- Đề nghị chủ đề (có thể đổi nếu tìm được chủ thể đẹp hơn): Rước đèn trung thu, Nhảy sạp, Đánh đu, Tung vòng, Kéo cưa lừa xưa, Cái dùi cái mõ, Trò chơi nu lìn, Trò chơi sía, Trò chơi xe trấu, Trò chơi ném côn.

## Ràng buộc
- Chỉ tạo ĐÚNG các file mới: pack JSON + 10 ảnh + log
  `docs/project/agent-logs/folk075.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, seed_data_service, realm_data, pubspec, workflows,
  MAILBOX, AGENT-SYNC, kanban, TASK-PACKS, PRD, log thợ khác, mọi file `lib/` hiện có.
- Chạy `python3 tool/validate_packs.py` cục bộ nếu được (PASS, thêm 10 bits).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Hợp nhất 10 bits vào `starter_pack.json`, điền `audio_vi` + synth 10 MP3, seed version +1 (v24).

## Nghiệm thu
- 10/10 ảnh tồn tại, nền trắng ≥75%, contrast ≥1.5 (validator cổng PASS 0 REJECT).
- Pack JSON hợp lệ: 10 bits, id unique, 3 tầng facts, audio_vi null.
- CI nhánh thợ xanh (analyze + test).
```

---

## PACK-76 · MÃ VIỆC `VNP-076-VNPLACES20` — Địa danh Việt Nam 10→20 (10 bits TIER 2 — geography/vietnam_places)

**Thư: THƯ-76** (đợt thư 8 — xuất 2026-12-13, main @ `240442b` = 450 bits / v23).

```
Bước 0 — khai báo: EM NHẬN VNP-076-VNPLACES20 — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'VNP-076-VNPLACES20' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='VNP-076-VNPLACES20'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Mở rộng mục đã có từ 10 → 20 bits (trọn bộ Doman): tạo pack
`assets/data/packs/vietnam_places_extra10.json` gồm ĐÚNG 10 bits mới, KHÔNG trùng 10 bits cũ
(hiện có: xem 10 id `geo_vnp_*` trong starter_pack — kiểm trùng trước khi đặt tên).

- Đặt id: `geo_vnp_<slug>_011` … `_020` — slug TIẾNG VIỆT không dấu, ngắn, theo MẪU HIỆN CÓ của pack (đừng trộn tiếng Anh).
- Mỗi bit: `name_vi` ĐỦ dài đặc trưng (quy tắc 'Ý' → 'Nước Ý' — tên 1 âm tiết/vật
  chung chung bị cổng chối), `name_en`, `intelligence_programs` đúng 3 tầng
  (1: mô tả nhìn thấy được — bé đọc hình; 2: sự thật thú vị; 3: đào sâu),
  `image: "assets/tier2/bits/geography/vietnam_places/<id>.webp"`,
  **`audio_vi: null`** (CỔNG điền + synth — thợ KHÔNG đặt path audio).
- Realm `geography`, category `vietnam_places` (GIỮ NGUYÊN — không tạo realm/category mới).

## Ảnh TIER 2 — 10/10 BẮT BUỘC (điểm mù CI đã bị cổng lấp)
- 1024×1024, lưu WEBP `quality=90, method=6` (không nén giảm chất lượng).
- **Nền trắng ≥75% là ngưỡng CỨNG** — CI cổng REJECT dưới 75% (nạn nhân:
  'Ba chú heo con' 74.5% đã bị đá). Chủ thể <75% khung ⇒ pad trắng
  `scale 0.80` trở lên; chủ thể tối vùng chủ đề ⇒ pixel `min(r,g,b)<235` ×0.6–0.7.
- **Contrast chủ thể ≥1.5:1 là ngưỡng CỨNG** (nạn nhân đợt 7: 5 ảnh đồ dùng
  pastel nhạt bị REJECT) — viền/chiến chủ thể phải tối rõ, không pastel loang.
- Đề nghị chủ đề (có thể đổi nếu tìm được chủ thể đẹp hơn): Chùa Thiên Mụ, Lăng Bác, Sa Pa, Đèo Hải Vân, Bãi biển Nha Trang, Phố cổ Hội An, Thác Bản Giốc, Cố đô Huế, Hang Sơn Đoòng, Thánh địa Mỹ Sơn.

## Ràng buộc
- Chỉ tạo ĐÚNG các file mới: pack JSON + 10 ảnh + log
  `docs/project/agent-logs/vnp076.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, seed_data_service, realm_data, pubspec, workflows,
  MAILBOX, AGENT-SYNC, kanban, TASK-PACKS, PRD, log thợ khác, mọi file `lib/` hiện có.
- Chạy `python3 tool/validate_packs.py` cục bộ nếu được (PASS, thêm 10 bits).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Hợp nhất 10 bits vào `starter_pack.json`, điền `audio_vi` + synth 10 MP3, seed version +1 (v24).

## Nghiệm thu
- 10/10 ảnh tồn tại, nền trắng ≥75%, contrast ≥1.5 (validator cổng PASS 0 REJECT).
- Pack JSON hợp lệ: 10 bits, id unique, 3 tầng facts, audio_vi null.
- CI nhánh thợ xanh (analyze + test).
```

---

## PACK-77 · MÃ VIỆC `DOC-077-DOCSREFRESH` — Cập nhật README cho phụ huynh (docs-only)

**Thư: THƯ-77** (đợt thư 8 — xuất 2026-12-13, main @ `240442b` = 450 bits / v23).

```
Bước 0 — khai báo: EM NHẬN DOC-077-DOCSREFRESH — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'DOC-077-DOCSREFRESH' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='DOC-077-DOCSREFRESH'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
README.md đang mô tả giai đoạn đầu dự án (11–60 bits, ít realm). Cập nhật đúng
trạng thái hiện tại trên main:

- Đếm bits thật từ starter_pack.json (450) + danh sách realm hiện có
  (13 realm: biology… home, culture, custom — đọc từ lib/core/constants/realm_data.dart).
- Tính năng phụ huynh đã có: Custom Bit Creator (nút ➕ Home — route /custom-bit,
  ảnh từ thư viện, duyệt thẻ), ghi âm giọng cha/mẹ (Settings — ưu tiên phát
  cha/mẹ trước TTS), Cài đặt, Thống kê, Nhắc 3 buổi/ngày.
- Cách cài/chạy/web giữ nguyên — chỉ sửa phần mô tả sai, không bịa tính năng chưa có.
- Số liệu ĐO từ repo (đếm JSON/grep code) — mỗi khẳng định phải đối chiếu được.

## Ràng buộc
- Chỉ đụng README.md + log `docs/project/agent-logs/docs077.md` (dòng đầu = Bước 0).
- CẤM đụng: mọi file khác (kể cả docs/PRD, MAILBOX, AGENT-SYNC, kanban, TASK-PACKS).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Không có — docs-only, cổng review nội dung rồi merge.

## Nghiệm thu
- README đúng số bits/realm/tính năng trên main; không có khẳng định sai
  (cổng grep đối chiếu). CI xanh.
```

---

## PACK-78 · MÃ VIỆC `AUDIT-078-IMGQA2` — Đo % chủ thể + contrast 100 ảnh TIER 2 mới đợt 6+7 (báo cáo — docs, không sửa ảnh)

**Thư: THƯ-78** (đợt thư 8 — xuất 2026-12-13, main @ `240442b` = 450 bits / v23).

```
Bước 0 — khai báo: EM NHẬN AUDIT-078-IMGQA2 — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'AUDIT-078-IMGQA2' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='AUDIT-078-IMGQA2'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Tương tự AUDIT-046 (đã đo 80 ảnh đợt thư 4): đo 100 ảnh TIER 2 MỚI đã lên main
từ đợt 6 + đợt 7 (7 pack đợt 6: plants/dinosaurs/folk_games/vietnam_places/
birds_extra/vehicles_extra/weather_extra + 3 pack đợt 7: fruits_vietnam_extra/
jobs_extra/household_extra — đúng 10 ảnh/pack).

- Phương pháp theo AUDIT-046 (`docs/project/audit/BAO-CAO-ANH-SUBJECT-RATIO-DOT4.md`):
  Pillow, `min(R,G,B) < 215` làm mask, bbox height % — phẳng 55–60%, thân 60–65%.
- CỘNG THÊM: đo contrast theo validator PRD 2.1 (scripts/validate_flashcards.py)
  — liệt kê ảnh < 1.5:1 (nhóm chiếm phần lớn CAO/THẤP có thể fix sớm).
- Phân loại ĐẠT/THẤP/CAO + hệ số đề xuất từng ảnh; KHÔNG sửa ảnh, KHÔNG sửa pack.
- Báo cáo `docs/project/audit/BAO-CAO-ANH-MOI-DOT6-7.md` (bảng tổng hợp + từng ảnh)
  + log `docs/project/agent-logs/aud078.md` (dòng đầu = Bước 0).

## Ràng buộc
- Docs-only: đúng 2 file mới nêu trên. CẤM đụng: ảnh, pack, lib, điều phối,
  PRD, log thợ khác.

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Cổng đọc báo cáo, lập kế hoạch fix ảnh (thư sau nếu cần).

## Nghiệm thu
- Báo cáo đủ 100 ảnh (8 pack × 10? không — 10 pack × 10), phương pháp tái lập được,
  số liệu khớp khi chạy lại lệnh trong báo cáo. CI xanh.
```

---

## PACK-79 · MÃ VIỆC `ANA-079-ANAT20` — Cơ quan trong cơ thể 10→20 (10 bits TIER 2 — anatomy/body_parts)

**Thư: THƯ-79** (đợt thư 9 — xuất 2026-12-13, main @ `cff0efb` = 450 bits / v23).

```
Bước 0 — khai báo: EM NHẬN ANA-079-ANAT20 — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'ANA-079-ANAT20' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='ANA-079-ANAT20'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Mở rộng mục đã có từ 10 → 20 bits (trọn bộ Doman): tạo pack
`assets/data/packs/anatomy_extra10.json` gồm ĐÚNG 10 bits mới, KHÔNG trùng 10 bits cũ
(hiện có: xem các id `ana_body_*` trong starter_pack — kiểm trùng trước khi đặt tên).

- Đặt id: `ana_body_<slug>_011` … `_020` — slug tiếng Anh không dấu theo mẫu hiện có (eye, ear, stomach…).
- Mỗi bit: `name_vi` ĐỦ dài đặc trưng (quy tắc 'Ý' → 'Nước Ý' — tên 1 âm tiết/vật
  chung chung bị cổng chối), `name_en`, `intelligence_programs` đúng 3 tầng
  (1: mô tả nhìn thấy được — bé đọc hình; 2: sự thật thú vị; 3: đào sâu),
  `image: "assets/tier2/bits/anatomy/body_parts/<id>.webp"`,
  **`audio_vi: null`** (CỔNG điền + synth — thợ KHÔNG đặt path audio).
- Realm + category GIỮ NGUYÊN như 10 bits hiện có (không tạo realm/category mới).

## Ảnh TIER 2 — 10/10 BẮT BUỘC (điểm mù CI đã bị cổng lấp)
- 1024×1024, lưu WEBP `quality=90, method=6` (không nén giảm chất lượng).
- **Nền trắng ≥75% là ngưỡng CỨNG** — CI cổng REJECT dưới 75% (nạn nhân:
  'Ba chú heo con' 74.5% đã bị đá). Chủ thể <75% khung ⇒ pad trắng
  `scale 0.80` trở lên; chủ thể tối vùng chủ đề ⇒ pixel `min(r,g,b)<235` ×0.6–0.7.
- **Contrast chủ thể ≥1.5:1 là ngưỡng CỨNG** (nạn nhân đợt 7: 5 ảnh đồ dùng
  pastel nhạt bị REJECT) — viền/chịến chủ thể phải tối rõ, không pastel loang.
- Đề nghị chủ đề (có thể đổi nếu tìm được chủ thể đẹp hơn): Gan (liver), Thận (kidney), Máu (blood), Cơ bắp (muscle), Miệng (mouth), Khuôn mặt (face), Cổ (neck), Ngón tay (finger), Xương (bone), Khớp (joint).

## Ràng buộc
- Chỉ tạo ĐÚNG các file mới: pack JSON + 10 ảnh + log
  `docs/project/agent-logs/ana079.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, seed_data_service, realm_data, pubspec, workflows,
  MAILBOX, AGENT-SYNC, kanban, TASK-PACKS, PRD, log thợ khác, mọi file `lib/` hiện có.
- Chạy `python3 tool/validate_packs.py` cục bộ nếu được (PASS, thêm 10 bits).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Hợp nhất 10 bits vào `starter_pack.json`, điền `audio_vi` + synth 10 MP3, seed version +1.

## Nghiệm thu
- 10/10 ảnh tồn tại, nền trắng ≥75%, contrast ≥1.5 (validator cổng PASS 0 REJECT).
- Pack JSON hợp lệ: 10 bits, id unique, 3 tầng facts, audio_vi null.
- CI nhánh thợ xanh (analyze + test).
```

---

## PACK-80 · MÃ VIỆC `BODY-080-BODYP20` — Bộ phận cơ thể ngoài 10→20 (10 bits TIER 2 — anatomy/body_parts)

**Thư: THƯ-80** (đợt thư 9 — xuất 2026-12-13, main @ `cff0efb` = 450 bits / v23).

```
Bước 0 — khai báo: EM NHẬN BODY-080-BODYP20 — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'BODY-080-BODYP20' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='BODY-080-BODYP20'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Mở rộng mục đã có từ 10 → 20 bits (trọn bộ Doman): tạo pack
`assets/data/packs/body_parts_extra10.json` gồm ĐÚNG 10 bits mới, KHÔNG trùng 10 bits cũ
(hiện có: xem các id `ana_body_*` trong starter_pack — kiểm trùng trước khi đặt tên).

- Đặt id: `ana_body_<slug>_011` … `_020` — slug tiếng Anh không dấu theo mẫu hiện có (tongue, hair, knee…) — KHÔNG trùng 10 slug của anatomy_10 (cùng prefix ana_body_).
- Mỗi bit: `name_vi` ĐỦ dài đặc trưng (quy tắc 'Ý' → 'Nước Ý' — tên 1 âm tiết/vật
  chung chung bị cổng chối), `name_en`, `intelligence_programs` đúng 3 tầng
  (1: mô tả nhìn thấy được — bé đọc hình; 2: sự thật thú vị; 3: đào sâu),
  `image: "assets/tier2/bits/anatomy/body_parts/<id>.webp"`,
  **`audio_vi: null`** (CỔNG điền + synth — thợ KHÔNG đặt path audio).
- Realm + category GIỮ NGUYÊN như 10 bits hiện có (không tạo realm/category mới).

## Ảnh TIER 2 — 10/10 BẮT BUỘC (điểm mù CI đã bị cổng lấp)
- 1024×1024, lưu WEBP `quality=90, method=6` (không nén giảm chất lượng).
- **Nền trắng ≥75% là ngưỡng CỨNG** — CI cổng REJECT dưới 75% (nạn nhân:
  'Ba chú heo con' 74.5% đã bị đá). Chủ thể <75% khung ⇒ pad trắng
  `scale 0.80` trở lên; chủ thể tối vùng chủ đề ⇒ pixel `min(r,g,b)<235` ×0.6–0.7.
- **Contrast chủ thể ≥1.5:1 là ngưỡng CỨNG** (nạn nhân đợt 7: 5 ảnh đồ dùng
  pastel nhạt bị REJECT) — viền/chịến chủ thể phải tối rõ, không pastel loang.
- Đề nghị chủ đề (có thể đổi nếu tìm được chủ thể đẹp hơn): Khuỷu tay (elbow), Vai (shoulder), Môi (lip), Cằm (chin), Má (cheek), Chân mày (eyebrow), Lông mi (eyelash), Gót chân (heel), Cổ chân (ankle), Bụng (belly).

## Ràng buộc
- Chỉ tạo ĐÚNG các file mới: pack JSON + 10 ảnh + log
  `docs/project/agent-logs/body080.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, seed_data_service, realm_data, pubspec, workflows,
  MAILBOX, AGENT-SYNC, kanban, TASK-PACKS, PRD, log thợ khác, mọi file `lib/` hiện có.
- Chạy `python3 tool/validate_packs.py` cục bộ nếu được (PASS, thêm 10 bits).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Hợp nhất 10 bits vào `starter_pack.json`, điền `audio_vi` + synth 10 MP3, seed version +1.

## Nghiệm thu
- 10/10 ảnh tồn tại, nền trắng ≥75%, contrast ≥1.5 (validator cổng PASS 0 REJECT).
- Pack JSON hợp lệ: 10 bits, id unique, 3 tầng facts, audio_vi null.
- CI nhánh thợ xanh (analyze + test).
```

---

## PACK-81 · MÃ VIỆC `CON-081-CONCPT20` — Khái niệm khoa học gần gũi 10→20 (10 bits TIER 2 — science/concepts)

**Thư: THƯ-81** (đợt thư 9 — xuất 2026-12-13, main @ `cff0efb` = 450 bits / v23).

```
Bước 0 — khai báo: EM NHẬN CON-081-CONCPT20 — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'CON-081-CONCPT20' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='CON-081-CONCPT20'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Mở rộng mục đã có từ 10 → 20 bits (trọn bộ Doman): tạo pack
`assets/data/packs/concepts_extra10.json` gồm ĐÚNG 10 bits mới, KHÔNG trùng 10 bits cũ
(hiện có: xem các id `sci_con_*` trong starter_pack — kiểm trùng trước khi đặt tên).

- Đặt id: `sci_con_<slug>_011` … `_020` — slug tiếng Anh không dấu theo mẫu hiện có (gravity, buoyancy…) — KHÔNG trùng 10 slug của science_10 (cùng prefix sci_con_).
- Mỗi bit: `name_vi` ĐỦ dài đặc trưng (quy tắc 'Ý' → 'Nước Ý' — tên 1 âm tiết/vật
  chung chung bị cổng chối), `name_en`, `intelligence_programs` đúng 3 tầng
  (1: mô tả nhìn thấy được — bé đọc hình; 2: sự thật thú vị; 3: đào sâu),
  `image: "assets/tier2/bits/science/concepts/<id>.webp"`,
  **`audio_vi: null`** (CỔNG điền + synth — thợ KHÔNG đặt path audio).
- Realm + category GIỮ NGUYÊN như 10 bits hiện có (không tạo realm/category mới).

## Ảnh TIER 2 — 10/10 BẮT BUỘC (điểm mù CI đã bị cổng lấp)
- 1024×1024, lưu WEBP `quality=90, method=6` (không nén giảm chất lượng).
- **Nền trắng ≥75% là ngưỡng CỨNG** — CI cổng REJECT dưới 75% (nạn nhân:
  'Ba chú heo con' 74.5% đã bị đá). Chủ thể <75% khung ⇒ pad trắng
  `scale 0.80` trở lên; chủ thể tối vùng chủ đề ⇒ pixel `min(r,g,b)<235` ×0.6–0.7.
- **Contrast chủ thể ≥1.5:1 là ngưỡng CỨNG** (nạn nhân đợt 7: 5 ảnh đồ dùng
  pastel nhạt bị REJECT) — viền/chịến chủ thể phải tối rõ, không pastel loang.
- Đề nghị chủ đề (có thể đổi nếu tìm được chủ thể đẹp hơn): Lực (force), Năng lượng (energy), Nóng & lạnh (hot_cold), Ma sát (friction), Nhanh & chậm (speed), Thăng bằng (balance), To & nhỏ (big_small), Nhiều & ít (more_less), Đẩy & kéo (push_pull), Phản chiếu ánh sáng (light_reflection).

## Ràng buộc
- Chỉ tạo ĐÚNG các file mới: pack JSON + 10 ảnh + log
  `docs/project/agent-logs/con081.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, seed_data_service, realm_data, pubspec, workflows,
  MAILBOX, AGENT-SYNC, kanban, TASK-PACKS, PRD, log thợ khác, mọi file `lib/` hiện có.
- Chạy `python3 tool/validate_packs.py` cục bộ nếu được (PASS, thêm 10 bits).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Hợp nhất 10 bits vào `starter_pack.json`, điền `audio_vi` + synth 10 MP3, seed version +1.

## Nghiệm thu
- 10/10 ảnh tồn tại, nền trắng ≥75%, contrast ≥1.5 (validator cổng PASS 0 REJECT).
- Pack JSON hợp lệ: 10 bits, id unique, 3 tầng facts, audio_vi null.
- CI nhánh thợ xanh (analyze + test).
```

---

## PACK-82 · MÃ VIỆC `SCI-082-SCINAT20` — Hiện tượng tự nhiên quanh bé 10→20 (10 bits TIER 2 — science/concepts)

**Thư: THƯ-82** (đợt thư 9 — xuất 2026-12-13, main @ `cff0efb` = 450 bits / v23).

```
Bước 0 — khai báo: EM NHẬN SCI-082-SCINAT20 — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'SCI-082-SCINAT20' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='SCI-082-SCINAT20'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Mở rộng mục đã có từ 10 → 20 bits (trọn bộ Doman): tạo pack
`assets/data/packs/science_extra10.json` gồm ĐÚNG 10 bits mới, KHÔNG trùng 10 bits cũ
(hiện có: xem các id `sci_con_*` trong starter_pack — kiểm trùng trước khi đặt tên).

- Đặt id: `sci_con_<slug>_011` … `_020` — slug tiếng Anh không dấu theo mẫu hiện có (rainbow, volcano…) — KHÔNG trùng 10 slug của concepts_10 (cùng prefix sci_con_).
- Mỗi bit: `name_vi` ĐỦ dài đặc trưng (quy tắc 'Ý' → 'Nước Ý' — tên 1 âm tiết/vật
  chung chung bị cổng chối), `name_en`, `intelligence_programs` đúng 3 tầng
  (1: mô tả nhìn thấy được — bé đọc hình; 2: sự thật thú vị; 3: đào sâu),
  `image: "assets/tier2/bits/science/concepts/<id>.webp"`,
  **`audio_vi: null`** (CỔNG điền + synth — thợ KHÔNG đặt path audio).
- Realm + category GIỮ NGUYÊN như 10 bits hiện có (không tạo realm/category mới).

## Ảnh TIER 2 — 10/10 BẮT BUỘC (điểm mù CI đã bị cổng lấp)
- 1024×1024, lưu WEBP `quality=90, method=6` (không nén giảm chất lượng).
- **Nền trắng ≥75% là ngưỡng CỨNG** — CI cổng REJECT dưới 75% (nạn nhân:
  'Ba chú heo con' 74.5% đã bị đá). Chủ thể <75% khung ⇒ pad trắng
  `scale 0.80` trở lên; chủ thể tối vùng chủ đề ⇒ pixel `min(r,g,b)<235` ×0.6–0.7.
- **Contrast chủ thể ≥1.5:1 là ngưỡng CỨNG** (nạn nhân đợt 7: 5 ảnh đồ dùng
  pastel nhạt bị REJECT) — viền/chịến chủ thể phải tối rõ, không pastel loang.
- Đề nghị chủ đề (có thể đổi nếu tìm được chủ thể đẹp hơn): Ngày & đêm (day_night), Vi khuẩn (germs), Năm giác quan (five_senses), Nổi & chìm (float_sink), Đông đá (freezing), Bốc hơi (evaporation), Lửa (fire), Không khí (air), Cây lớn lên (plant_growth), Đàn kiến (ant_colony).

## Ràng buộc
- Chỉ tạo ĐÚNG các file mới: pack JSON + 10 ảnh + log
  `docs/project/agent-logs/sci082.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, seed_data_service, realm_data, pubspec, workflows,
  MAILBOX, AGENT-SYNC, kanban, TASK-PACKS, PRD, log thợ khác, mọi file `lib/` hiện có.
- Chạy `python3 tool/validate_packs.py` cục bộ nếu được (PASS, thêm 10 bits).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Hợp nhất 10 bits vào `starter_pack.json`, điền `audio_vi` + synth 10 MP3, seed version +1.

## Nghiệm thu
- 10/10 ảnh tồn tại, nền trắng ≥75%, contrast ≥1.5 (validator cổng PASS 0 REJECT).
- Pack JSON hợp lệ: 10 bits, id unique, 3 tầng facts, audio_vi null.
- CI nhánh thợ xanh (analyze + test).
```

---

## PACK-83 · MÃ VIỆC `LIT-083-VIETTAL20` — Truyện cổ tích Việt Nam — bộ 1 10→20 (10 bits TIER 2 — literature/vietnamese_fairy_tales)

**Thư: THƯ-83** (đợt thư 9 — xuất 2026-12-13, main @ `cff0efb` = 450 bits / v23).

```
Bước 0 — khai báo: EM NHẬN LIT-083-VIETTAL20 — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'LIT-083-VIETTAL20' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='LIT-083-VIETTAL20'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Mở rộng mục đã có từ 10 → 20 bits (trọn bộ Doman): tạo pack
`assets/data/packs/literature_extra10.json` gồm ĐÚNG 10 bits mới, KHÔNG trùng 10 bits cũ
(hiện có: xem các id `lit_tal_*` trong starter_pack — kiểm trùng trước khi đặt tên).

- Đặt id: `lit_tal_<slug>_011` … `_020` — slug không dấu theo mẫu hiện có (tam_cam, son_tinh, cay_khe…) — KHÔNG trùng 20 truyện đã có (literature_10 + vietnamese_fairy_tales_10).
- Mỗi bit: `name_vi` ĐỦ dài đặc trưng (quy tắc 'Ý' → 'Nước Ý' — tên 1 âm tiết/vật
  chung chung bị cổng chối), `name_en`, `intelligence_programs` đúng 3 tầng
  (1: mô tả nhìn thấy được — bé đọc hình; 2: sự thật thú vị; 3: đào sâu),
  `image: "assets/tier2/bits/literature/vietnamese_fairy_tales/<id>.webp"`,
  **`audio_vi: null`** (CỔNG điền + synth — thợ KHÔNG đặt path audio).
- Realm + category GIỮ NGUYÊN như 10 bits hiện có (không tạo realm/category mới).

## Ảnh TIER 2 — 10/10 BẮT BUỘC (điểm mù CI đã bị cổng lấp)
- 1024×1024, lưu WEBP `quality=90, method=6` (không nén giảm chất lượng).
- **Nền trắng ≥75% là ngưỡng CỨNG** — CI cổng REJECT dưới 75% (nạn nhân:
  'Ba chú heo con' 74.5% đã bị đá). Chủ thể <75% khung ⇒ pad trắng
  `scale 0.80` trở lên; chủ thể tối vùng chủ đề ⇒ pixel `min(r,g,b)<235` ×0.6–0.7.
- **Contrast chủ thể ≥1.5:1 là ngưỡng CỨNG** (nạn nhân đợt 7: 5 ảnh đồ dùng
  pastel nhạt bị REJECT) — viền/chịến chủ thể phải tối rõ, không pastel loang.
- Đề nghị chủ đề (có thể đổi nếu tìm được chủ thể đẹp hơn): Thằng Bờm (thang_bom), Táo Quân (tao_quan), Lạc Long Quân & Âu Cơ (lac_long_quan), Hoa mào gà (hoa_mao_ga), Sự tích con ong (con_ong), Chim chìa vôi (chia_voi), Sự tích con cua (con_cua), Sự tích tắc kè (tac_ke), Chuồn chuồn (chuon_chuon), Sự tích cây lúa (cay_lua).

## Ràng buộc
- Chỉ tạo ĐÚNG các file mới: pack JSON + 10 ảnh + log
  `docs/project/agent-logs/lit083.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, seed_data_service, realm_data, pubspec, workflows,
  MAILBOX, AGENT-SYNC, kanban, TASK-PACKS, PRD, log thợ khác, mọi file `lib/` hiện có.
- Chạy `python3 tool/validate_packs.py` cục bộ nếu được (PASS, thêm 10 bits).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Hợp nhất 10 bits vào `starter_pack.json`, điền `audio_vi` + synth 10 MP3, seed version +1.

## Nghiệm thu
- 10/10 ảnh tồn tại, nền trắng ≥75%, contrast ≥1.5 (validator cổng PASS 0 REJECT).
- Pack JSON hợp lệ: 10 bits, id unique, 3 tầng facts, audio_vi null.
- CI nhánh thợ xanh (analyze + test).
```

---

## PACK-84 · MÃ VIỆC `TAL-084-VIETTALB` — Truyện cổ tích Việt Nam — bộ 2 10→20 (10 bits TIER 2 — literature/vietnamese_fairy_tales)

**Thư: THƯ-84** (đợt thư 9 — xuất 2026-12-13, main @ `cff0efb` = 450 bits / v23).

```
Bước 0 — khai báo: EM NHẬN TAL-084-VIETTALB — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'TAL-084-VIETTALB' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='TAL-084-VIETTALB'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Mở rộng mục đã có từ 10 → 20 bits (trọn bộ Doman): tạo pack
`assets/data/packs/vietnamese_fairy_tales_extra10.json` gồm ĐÚNG 10 bits mới, KHÔNG trùng 10 bits cũ
(hiện có: xem các id `lit_tal_*` trong starter_pack — kiểm trùng trước khi đặt tên).

- Đặt id: `lit_tal_<slug>_011` … `_020` — slug không dấu theo mẫu hiện có (mai_an_tiem, thanh_giong…) — KHÔNG trùng 20 truyện đã có và KHÔNG trùng bộ 1 (PACK-83).
- Mỗi bit: `name_vi` ĐỦ dài đặc trưng (quy tắc 'Ý' → 'Nước Ý' — tên 1 âm tiết/vật
  chung chung bị cổng chối), `name_en`, `intelligence_programs` đúng 3 tầng
  (1: mô tả nhìn thấy được — bé đọc hình; 2: sự thật thú vị; 3: đào sâu),
  `image: "assets/tier2/bits/literature/vietnamese_fairy_tales/<id>.webp"`,
  **`audio_vi: null`** (CỔNG điền + synth — thợ KHÔNG đặt path audio).
- Realm + category GIỮ NGUYÊN như 10 bits hiện có (không tạo realm/category mới).

## Ảnh TIER 2 — 10/10 BẮT BUỘC (điểm mù CI đã bị cổng lấp)
- 1024×1024, lưu WEBP `quality=90, method=6` (không nén giảm chất lượng).
- **Nền trắng ≥75% là ngưỡng CỨNG** — CI cổng REJECT dưới 75% (nạn nhân:
  'Ba chú heo con' 74.5% đã bị đá). Chủ thể <75% khung ⇒ pad trắng
  `scale 0.80` trở lên; chủ thể tối vùng chủ đề ⇒ pixel `min(r,g,b)<235` ×0.6–0.7.
- **Contrast chủ thể ≥1.5:1 là ngưỡng CỨNG** (nạn nhân đợt 7: 5 ảnh đồ dùng
  pastel nhạt bị REJECT) — viền/chịến chủ thể phải tối rõ, không pastel loang.
- Đề nghị chủ đề (có thể đổi nếu tìm được chủ thể đẹp hơn): Thằng Cuội (thang_cuoi), Cây nêu (cay_neu), Bánh dày (banh_day), Chùa Một Cột (mot_cot), Sự tích con voi (con_voi), Chích choè (chich_choe), Hoa đào Tết (hoa_dao), Sự tích con tôm (con_tom), Sự tích con hổ (con_ho), Quả ổi (qua_oi).

## Ràng buộc
- Chỉ tạo ĐÚNG các file mới: pack JSON + 10 ảnh + log
  `docs/project/agent-logs/tal084.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, seed_data_service, realm_data, pubspec, workflows,
  MAILBOX, AGENT-SYNC, kanban, TASK-PACKS, PRD, log thợ khác, mọi file `lib/` hiện có.
- Chạy `python3 tool/validate_packs.py` cục bộ nếu được (PASS, thêm 10 bits).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Hợp nhất 10 bits vào `starter_pack.json`, điền `audio_vi` + synth 10 MP3, seed version +1.

## Nghiệm thu
- 10/10 ảnh tồn tại, nền trắng ≥75%, contrast ≥1.5 (validator cổng PASS 0 REJECT).
- Pack JSON hợp lệ: 10 bits, id unique, 3 tầng facts, audio_vi null.
- CI nhánh thợ xanh (analyze + test).
```

---

## PACK-85 · MÃ VIỆC `MATH-085-SHAPE20` — Hình học & khối 10→20 (10 bits TIER 2 — mathematics/numbers_shapes)

**Thư: THƯ-85** (đợt thư 9 — xuất 2026-12-13, main @ `cff0efb` = 450 bits / v23).

```
Bước 0 — khai báo: EM NHẬN MATH-085-SHAPE20 — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'MATH-085-SHAPE20' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='MATH-085-SHAPE20'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Mở rộng mục đã có từ 10 → 20 bits (trọn bộ Doman): tạo pack
`assets/data/packs/math_extra10.json` gồm ĐÚNG 10 bits mới, KHÔNG trùng 10 bits cũ
(hiện có: xem các id `mat_num_*` trong starter_pack — kiểm trùng trước khi đặt tên).

- Đặt id: `mat_num_<slug>_011` … `_020` — slug tiếng Anh theo mẫu hiện có (circle, square, sphere…) — KHÔNG trùng 20 id cũ (math_10 + numbers_shapes_10).
- Mỗi bit: `name_vi` ĐỦ dài đặc trưng (quy tắc 'Ý' → 'Nước Ý' — tên 1 âm tiết/vật
  chung chung bị cổng chối), `name_en`, `intelligence_programs` đúng 3 tầng
  (1: mô tả nhìn thấy được — bé đọc hình; 2: sự thật thú vị; 3: đào sâu),
  `image: "assets/tier2/bits/mathematics/numbers_shapes/<id>.webp"`,
  **`audio_vi: null`** (CỔNG điền + synth — thợ KHÔNG đặt path audio).
- Realm + category GIỮ NGUYÊN như 10 bits hiện có (không tạo realm/category mới).

## Ảnh TIER 2 — 10/10 BẮT BUỘC (điểm mù CI đã bị cổng lấp)
- 1024×1024, lưu WEBP `quality=90, method=6` (không nén giảm chất lượng).
- **Nền trắng ≥75% là ngưỡng CỨNG** — CI cổng REJECT dưới 75% (nạn nhân:
  'Ba chú heo con' 74.5% đã bị đá). Chủ thể <75% khung ⇒ pad trắng
  `scale 0.80` trở lên; chủ thể tối vùng chủ đề ⇒ pixel `min(r,g,b)<235` ×0.6–0.7.
- **Contrast chủ thể ≥1.5:1 là ngưỡng CỨNG** (nạn nhân đợt 7: 5 ảnh đồ dùng
  pastel nhạt bị REJECT) — viền/chịến chủ thể phải tối rõ, không pastel loang.
- Đề nghị chủ đề (có thể đổi nếu tìm được chủ thể đẹp hơn): Hình bầu dục (oval), Hình ngôi sao (star), Hình trái tim (heart), Hình lục giác (hexagon), Hình ngũ giác (pentagon), Hình thang (trapezoid), Bán nguyệt (semicircle), Khối chóp (pyramid), Khối hộp chữ nhật (cuboid), Khối vành khuyên (torus).

## Ràng buộc
- Chỉ tạo ĐÚNG các file mới: pack JSON + 10 ảnh + log
  `docs/project/agent-logs/math085.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, seed_data_service, realm_data, pubspec, workflows,
  MAILBOX, AGENT-SYNC, kanban, TASK-PACKS, PRD, log thợ khác, mọi file `lib/` hiện có.
- Chạy `python3 tool/validate_packs.py` cục bộ nếu được (PASS, thêm 10 bits).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Hợp nhất 10 bits vào `starter_pack.json`, điền `audio_vi` + synth 10 MP3, seed version +1.

## Nghiệm thu
- 10/10 ảnh tồn tại, nền trắng ≥75%, contrast ≥1.5 (validator cổng PASS 0 REJECT).
- Pack JSON hợp lệ: 10 bits, id unique, 3 tầng facts, audio_vi null.
- CI nhánh thợ xanh (analyze + test).
```

---

## PACK-86 · MÃ VIỆC `NSHA-086-NUM20` — Số 11–20 10→20 (10 bits TIER 2 — mathematics/numbers_shapes)

**Thư: THƯ-86** (đợt thư 9 — xuất 2026-12-13, main @ `cff0efb` = 450 bits / v23).

```
Bước 0 — khai báo: EM NHẬN NSHA-086-NUM20 — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'NSHA-086-NUM20' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='NSHA-086-NUM20'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Mở rộng mục đã có từ 10 → 20 bits (trọn bộ Doman): tạo pack
`assets/data/packs/numbers_shapes_extra10.json` gồm ĐÚNG 10 bits mới, KHÔNG trùng 10 bits cũ
(hiện có: xem các id `mat_num_*` trong starter_pack — kiểm trùng trước khi đặt tên).

- Đặt id: `mat_num_<slug>_011` … `_020` — slug tiếng Anh theo mẫu hiện có (one…ten, zero).
- Mỗi bit: `name_vi` ĐỦ dài đặc trưng (quy tắc 'Ý' → 'Nước Ý' — tên 1 âm tiết/vật
  chung chung bị cổng chối), `name_en`, `intelligence_programs` đúng 3 tầng
  (1: mô tả nhìn thấy được — bé đọc hình; 2: sự thật thú vị; 3: đào sâu),
  `image: "assets/tier2/bits/mathematics/numbers_shapes/<id>.webp"`,
  **`audio_vi: null`** (CỔNG điền + synth — thợ KHÔNG đặt path audio).
- Realm + category GIỮ NGUYÊN như 10 bits hiện có (không tạo realm/category mới).

## Ảnh TIER 2 — 10/10 BẮT BUỘC (điểm mù CI đã bị cổng lấp)
- 1024×1024, lưu WEBP `quality=90, method=6` (không nén giảm chất lượng).
- **Nền trắng ≥75% là ngưỡng CỨNG** — CI cổng REJECT dưới 75% (nạn nhân:
  'Ba chú heo con' 74.5% đã bị đá). Chủ thể <75% khung ⇒ pad trắng
  `scale 0.80` trở lên; chủ thể tối vùng chủ đề ⇒ pixel `min(r,g,b)<235` ×0.6–0.7.
- **Contrast chủ thể ≥1.5:1 là ngưỡng CỨNG** (nạn nhân đợt 7: 5 ảnh đồ dùng
  pastel nhạt bị REJECT) — viền/chịến chủ thể phải tối rõ, không pastel loang.
- Đề nghị chủ đề (có thể đổi nếu tìm được chủ thể đẹp hơn): Số 11 (eleven), Số 12 (twelve), Số 13 (thirteen), Số 14 (fourteen), Số 15 (fifteen), Số 16 (sixteen), Số 17 (seventeen), Số 18 (eighteen), Số 19 (nineteen), Số 20 (twenty).

## Ràng buộc
- Chỉ tạo ĐÚNG các file mới: pack JSON + 10 ảnh + log
  `docs/project/agent-logs/nsha086.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, seed_data_service, realm_data, pubspec, workflows,
  MAILBOX, AGENT-SYNC, kanban, TASK-PACKS, PRD, log thợ khác, mọi file `lib/` hiện có.
- Chạy `python3 tool/validate_packs.py` cục bộ nếu được (PASS, thêm 10 bits).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Hợp nhất 10 bits vào `starter_pack.json`, điền `audio_vi` + synth 10 MP3, seed version +1.

## Nghiệm thu
- 10/10 ảnh tồn tại, nền trắng ≥75%, contrast ≥1.5 (validator cổng PASS 0 REJECT).
- Pack JSON hợp lệ: 10 bits, id unique, 3 tầng facts, audio_vi null.
- CI nhánh thợ xanh (analyze + test).
```

---

## PACK-87 · MÃ VIỆC `PRO-087-PROF20` — Nghề nghiệp 10→20 (10 bits TIER 2 — people/jobs)

**Thư: THƯ-87** (đợt thư 9 — xuất 2026-12-13, main @ `cff0efb` = 450 bits / v23).

```
Bước 0 — khai báo: EM NHẬN PRO-087-PROF20 — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'PRO-087-PROF20' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='PRO-087-PROF20'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Mở rộng mục đã có từ 10 → 20 bits (trọn bộ Doman): tạo pack
`assets/data/packs/professions_extra10.json` gồm ĐÚNG 10 bits mới, KHÔNG trùng 10 bits cũ
(hiện có: xem các id `job_pro_*` trong starter_pack — kiểm trùng trước khi đặt tên).

- Đặt id: `job_pro_<slug>_011` … `_020` — slug tiếng Anh theo mẫu hiện có (doctor, teacher…) — KHÔNG trùng 20 id cũ (professions_10 + jobs_extra10 đợt 7: veterinarian, astronaut, electrician, fisher, police_officer, soldier, builder, postal_carrier, dentist, barber).
- Mỗi bit: `name_vi` ĐỦ dài đặc trưng (quy tắc 'Ý' → 'Nước Ý' — tên 1 âm tiết/vật
  chung chung bị cổng chối), `name_en`, `intelligence_programs` đúng 3 tầng
  (1: mô tả nhìn thấy được — bé đọc hình; 2: sự thật thú vị; 3: đào sâu),
  `image: "assets/tier2/bits/people/jobs/<id>.webp"`,
  **`audio_vi: null`** (CỔNG điền + synth — thợ KHÔNG đặt path audio).
- Realm + category GIỮ NGUYÊN như 10 bits hiện có (không tạo realm/category mới).

## Ảnh TIER 2 — 10/10 BẮT BUỘC (điểm mù CI đã bị cổng lấp)
- 1024×1024, lưu WEBP `quality=90, method=6` (không nén giảm chất lượng).
- **Nền trắng ≥75% là ngưỡng CỨNG** — CI cổng REJECT dưới 75% (nạn nhân:
  'Ba chú heo con' 74.5% đã bị đá). Chủ thể <75% khung ⇒ pad trắng
  `scale 0.80` trở lên; chủ thể tối vùng chủ đề ⇒ pixel `min(r,g,b)<235` ×0.6–0.7.
- **Contrast chủ thể ≥1.5:1 là ngưỡng CỨNG** (nạn nhân đợt 7: 5 ảnh đồ dùng
  pastel nhạt bị REJECT) — viền/chịến chủ thể phải tối rõ, không pastel loang.
- Đề nghị chủ đề (có thể đổi nếu tìm được chủ thể đẹp hơn): Y tá (nurse), Thợ sửa xe (mechanic), Thợ làm bánh (baker), Thợ may (tailor), Thủ thư (librarian), Nhà khoa học (scientist), Nhạc sĩ (musician), Vũ công (dancer), Nhiếp ảnh gia (photographer), Người làm vườn (gardener).

## Ràng buộc
- Chỉ tạo ĐÚNG các file mới: pack JSON + 10 ảnh + log
  `docs/project/agent-logs/prof087.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, seed_data_service, realm_data, pubspec, workflows,
  MAILBOX, AGENT-SYNC, kanban, TASK-PACKS, PRD, log thợ khác, mọi file `lib/` hiện có.
- Chạy `python3 tool/validate_packs.py` cục bộ nếu được (PASS, thêm 10 bits).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Hợp nhất 10 bits vào `starter_pack.json`, điền `audio_vi` + synth 10 MP3, seed version +1.

## Nghiệm thu
- 10/10 ảnh tồn tại, nền trắng ≥75%, contrast ≥1.5 (validator cổng PASS 0 REJECT).
- Pack JSON hợp lệ: 10 bits, id unique, 3 tầng facts, audio_vi null.
- CI nhánh thợ xanh (analyze + test).
```

---

## PACK-88 · MÃ VIỆC `ALP-088-DIGRAPH` — Chữ ghép tiếng Việt 10→20 (10 bits TIER 2 — language/vietnamese_alphabet)

**Thư: THƯ-88** (đợt thư 9 — xuất 2026-12-13, main @ `cff0efb` = 450 bits / v23).

```
Bước 0 — khai báo: EM NHẬN ALP-088-DIGRAPH — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'ALP-088-DIGRAPH' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='ALP-088-DIGRAPH'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Mở rộng mục đã có từ 10 → 20 bits (trọn bộ Doman): tạo pack
`assets/data/packs/language_extra10.json` gồm ĐÚNG 10 bits mới, KHÔNG trùng 10 bits cũ
(hiện có: xem các id `lan_alp_*` trong starter_pack — kiểm trùng trước khi đặt tên).

- Đặt id: `lan_alp_<slug>_011` … `_020` — name_vi dạng 'Chữ ghép CH'; ảnh = chữ ghép lớn trên thẻ màu tươi (kèm được thì vẽ 1 gợi ý: ch → con chó). KHÔNG trùng 10 chữ đã có.
- Mỗi bit: `name_vi` ĐỦ dài đặc trưng (quy tắc 'Ý' → 'Nước Ý' — tên 1 âm tiết/vật
  chung chung bị cổng chối), `name_en`, `intelligence_programs` đúng 3 tầng
  (1: mô tả nhìn thấy được — bé đọc hình; 2: sự thật thú vị; 3: đào sâu),
  `image: "assets/tier2/bits/language/vietnamese_alphabet/<id>.webp"`,
  **`audio_vi: null`** (CỔNG điền + synth — thợ KHÔNG đặt path audio).
- Realm + category GIỮ NGUYÊN như 10 bits hiện có (không tạo realm/category mới).

## Ảnh TIER 2 — 10/10 BẮT BUỘC (điểm mù CI đã bị cổng lấp)
- 1024×1024, lưu WEBP `quality=90, method=6` (không nén giảm chất lượng).
- **Nền trắng ≥75% là ngưỡng CỨNG** — CI cổng REJECT dưới 75% (nạn nhân:
  'Ba chú heo con' 74.5% đã bị đá). Chủ thể <75% khung ⇒ pad trắng
  `scale 0.80` trở lên; chủ thể tối vùng chủ đề ⇒ pixel `min(r,g,b)<235` ×0.6–0.7.
- **Contrast chủ thể ≥1.5:1 là ngưỡng CỨNG** (nạn nhân đợt 7: 5 ảnh đồ dùng
  pastel nhạt bị REJECT) — viền/chịến chủ thể phải tối rõ, không pastel loang.
- Đề nghị chủ đề (có thể đổi nếu tìm được chủ thể đẹp hơn): Chữ ghép CH (ch), GH (gh), KH (kh), NG (ng), NH (nh), PH (ph), TH (th), TR (tr), QU (qu), GI (gi).

## Ràng buộc
- Chỉ tạo ĐÚNG các file mới: pack JSON + 10 ảnh + log
  `docs/project/agent-logs/dig088.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, seed_data_service, realm_data, pubspec, workflows,
  MAILBOX, AGENT-SYNC, kanban, TASK-PACKS, PRD, log thợ khác, mọi file `lib/` hiện có.
- Chạy `python3 tool/validate_packs.py` cục bộ nếu được (PASS, thêm 10 bits).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Hợp nhất 10 bits vào `starter_pack.json`, điền `audio_vi` + synth 10 MP3, seed version +1.

## Nghiệm thu
- 10/10 ảnh tồn tại, nền trắng ≥75%, contrast ≥1.5 (validator cổng PASS 0 REJECT).
- Pack JSON hợp lệ: 10 bits, id unique, 3 tầng facts, audio_vi null.
- CI nhánh thợ xanh (analyze + test).
```

---

## PACK-89 · MÃ VIỆC `ALP-089-ALPHAFIN` — Hoàn thiện bảng chữ cái tiếng Việt 10→20 (10 bits TIER 2 — language/vietnamese_alphabet)

**Thư: THƯ-89** (đợt thư 9 — xuất 2026-12-13, main @ `cff0efb` = 450 bits / v23).

```
Bước 0 — khai báo: EM NHẬN ALP-089-ALPHAFIN — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'ALP-089-ALPHAFIN' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='ALP-089-ALPHAFIN'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Mở rộng mục đã có từ 10 → 20 bits (trọn bộ Doman): tạo pack
`assets/data/packs/vietnamese_alphabet_extra10.json` gồm ĐÚNG 10 bits mới, KHÔNG trùng 10 bits cũ
(hiện có: xem các id `lan_alp_*` trong starter_pack — kiểm trùng trước khi đặt tên).

- Đặt id: `lan_alp_<slug>_011` … `_020` — slug theo mẫu hiện có (a, aw, acirc, dd, ocirc, ohorn…) — name_vi 'Chữ Q'… 'Chữ W'.
- Mỗi bit: `name_vi` ĐỦ dài đặc trưng (quy tắc 'Ý' → 'Nước Ý' — tên 1 âm tiết/vật
  chung chung bị cổng chối), `name_en`, `intelligence_programs` đúng 3 tầng
  (1: mô tả nhìn thấy được — bé đọc hình; 2: sự thật thú vị; 3: đào sâu),
  `image: "assets/tier2/bits/language/vietnamese_alphabet/<id>.webp"`,
  **`audio_vi: null`** (CỔNG điền + synth — thợ KHÔNG đặt path audio).
- Realm + category GIỮ NGUYÊN như 10 bits hiện có (không tạo realm/category mới).

## Ảnh TIER 2 — 10/10 BẮT BUỘC (điểm mù CI đã bị cổng lấp)
- 1024×1024, lưu WEBP `quality=90, method=6` (không nén giảm chất lượng).
- **Nền trắng ≥75% là ngưỡng CỨNG** — CI cổng REJECT dưới 75% (nạn nhân:
  'Ba chú heo con' 74.5% đã bị đá). Chủ thể <75% khung ⇒ pad trắng
  `scale 0.80` trở lên; chủ thể tối vùng chủ đề ⇒ pixel `min(r,g,b)<235` ×0.6–0.7.
- **Contrast chủ thể ≥1.5:1 là ngưỡng CỨNG** (nạn nhân đợt 7: 5 ảnh đồ dùng
  pastel nhạt bị REJECT) — viền/chịến chủ thể phải tối rõ, không pastel loang.
- Đề nghị chủ đề (có thể đổi nếu tìm được chủ thể đẹp hơn): Chữ Q (q), R (r), S (s), T (t), U (u), Ư (uhorn), V (v), X (x), Y (y), W (w — mượn, dùng trong từ ngoại).

## Ràng buộc
- Chỉ tạo ĐÚNG các file mới: pack JSON + 10 ảnh + log
  `docs/project/agent-logs/alp089.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, seed_data_service, realm_data, pubspec, workflows,
  MAILBOX, AGENT-SYNC, kanban, TASK-PACKS, PRD, log thợ khác, mọi file `lib/` hiện có.
- Chạy `python3 tool/validate_packs.py` cục bộ nếu được (PASS, thêm 10 bits).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Hợp nhất 10 bits vào `starter_pack.json`, điền `audio_vi` + synth 10 MP3, seed version +1.

## Nghiệm thu
- 10/10 ảnh tồn tại, nền trắng ≥75%, contrast ≥1.5 (validator cổng PASS 0 REJECT).
- Pack JSON hợp lệ: 10 bits, id unique, 3 tầng facts, audio_vi null.
- CI nhánh thợ xanh (analyze + test).
```

---

## PACK-90 · MÃ VIỆC `FEAT-090-CROPFALL` — AC-26: fallback manual crop cho Custom Bit Creator (PRD — code task)

**Thư: THƯ-90** (đợt thư 9 — xuất 2026-12-13, main @ `cff0efb` = 450 bits / v23).

```
Bước 0 — khai báo: EM NHẬN FEAT-090-CROPFALL — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'FEAT-090-CROPFALL' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='FEAT-090-CROPFALL'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
AC-26 (docs/PRD_v4.md): 'Background removal ≥80% accuracy (fallback: manual crop)'.
Custom Bit Creator (route /custom-bit, PRD 6.3) hiện cho phụ huynh chọn ảnh + render base64
nhưng CHƯA có fallback crop thủ công. Thêm bước crop thủ công:

- Sau khi chọn ảnh, hiện màn crop vuông: khung cắt kéo được (resize/move) trên ảnh,
  xuất ảnh vuông đã crop làm ảnh thẻ (base64) trước khi lưu bit.
- Fallback: khi xử lý nền tự động không khả dụng/bé muốn tự chỉnh ⇒ dùng crop này;
  nút 'Chỉnh khung' cho mở lại crop từ xem trước.
- Code task: file MỚI trong `lib/features/custom_bit/` (crop widget/controller) + wire
  vào route hiện có + widget test (crop→preview render, không đụng engine thật).

## Ràng buộc
- Chỉ tạo/sửa file trong `lib/features/custom_bit/` + wire route hiện có + test mới
  + log `docs/project/agent-logs/crop090.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, pack JSON, pubspec (KHÔNG thêm package — crop tự viết),
  docs điều phối (MAILBOX/AGENT-SYNC/kanban/TASK-PACKS/PRD), log thợ khác.

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Review UX crop + nghiệm thu theo PRD AC-26; bump không cần seed.

## Nghiệm thu
- Flow chọn ảnh → crop → preview → lưu bit chạy được; test widget PASS.
- CI nhánh thợ xanh (analyze + test); không broken bất kỳ test hiện có.
```

---

## PACK-91 · MÃ VIỆC `FEAT-091-PARPREV` — AC-24: phụ huynh xem trước cả 10 levels (PRD — code task)

**Thư: THƯ-91** (đợt thư 9 — xuất 2026-12-13, main @ `cff0efb` = 450 bits / v23).

```
Bước 0 — khai báo: EM NHẬN FEAT-091-PARPREV — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'FEAT-091-PARPREV' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='FEAT-091-PARPREV'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
AC-24 (docs/PRD_v4.md): 'Parent có thể XEM TRƯỚC tất cả 10 levels (edit mode)'.
Màn Intelligence hiện hiển thị Level hiện tại x/10 (QA A9) nhưng phụ huynh chưa xem
trước được toàn bộ 10 levels. Thêm chế độ xem trước cho phụ huynh:

- Nút 'Xem trước' (trên màn Intelligence — chỉ dành phụ huynh, không phải chế độ học
  của bé): duyệt tuần tự 10 levels của danh mục đang chọn — thẻ + facts từng level,
  có điều hướng prev/next và chỉ số 'Xem trước n/10'.
- KHÔNG tính progress/xem thưởng/đổi level thật của bé — xem trước chỉ đọc.
- Vào được từ màn Intelligence hoặc Settings (chọn 1 cách rõ, ghi log lý do).
- Code task: file MỚI `lib/features/intelligence/` (preview screen/widget) + wire
  + widget test (mở preview, lướt đủ 10 levels, không đổi progress).

## Ràng buộc
- Chỉ tạo/sửa file trong `lib/features/intelligence/` + wire + test mới
  + log `docs/project/agent-logs/prev091.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, pack JSON, pubspec, docs điều phối, log thợ khác.

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Review UX xem trước + nghiệm thu theo PRD AC-24.

## Nghiệm thu
- Xem trước đủ 10 levels, không tác động progress; test PASS; CI nhánh xanh.
```

---

## PACK-92 · MÃ VIỆC `BRAND-092-APPICON` — App icon Android/iOS/web (master 1024 + script gen — không thêm package)

**Thư: THƯ-92** (đợt thư 9 — xuất 2026-12-13, main @ `cff0efb` = 450 bits / v23).

```
Bước 0 — khai báo: EM NHẬN BRAND-092-APPICON — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'BRAND-092-APPICON' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='BRAND-092-APPICON'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
App chưa có icon riêng (đang icon mặc định). Tạo bộ launcher icon:

- Icon master 1024×1024 (PNG, nền đủ tương phản — chủ đề thẻ flashcard học
  Doman + chữ 'M'; đề nghị: thẻ vàng-cam viền tối trên nền gradient xanh dương,
  có thể đổi nếu đẹp hơn).
- Script `tool/gen_icons.py` (Pillow — KHÔNG thêm package Dart): resize master ra
  đúng các size hiện có và GHI ĐÈ: `android/app/src/main/res/mipmap-*/ic_launcher.png`
  (+ foreground nếu có adaptive), iOS `ios/Runner/Assets.xcassets/AppIcon.appiconset/`
  (đúng tên file trong Contents.json), web `web/favicon.png` + `web/icons/Icon-*.png`.
- Master icon lưu `assets/icon/master_icon.png` (không khai báo pubspec assets —
  file chỉ dùng khi sinh icon).

## Ràng buộc
- Chỉ tạo/sửa: `assets/icon/master_icon.png`, `tool/gen_icons.py`, các file icon
  nêu trên + log `docs/project/agent-logs/icon092.md` (dòng đầu = Bước 0).
- CẤM đụng pubspec/lock, `lib/`, docs điều phối, log thợ khác.

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Review thẩm mỹ icon + quyết định giữ/sửa trước merge.

## Nghiệm thu
- Đủ size icon mọi nền tảng theo danh sách trong Contents.json/mipmap; script chạy lại được
  (python3 tool/gen_icons.py). CI nhánh thợ xanh.
```

---

## PACK-93 · MÃ VIỆC `CHORE-093-LOTTIE` — Dọn dependency lottie không dùng (chore — pubspec)

**Thư: THƯ-93** (đợt thư 9 — xuất 2026-12-13, main @ `cff0efb` = 450 bits / v23).

```
Bước 0 — khai báo: EM NHẬN CHORE-093-LOTTIE — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'CHORE-093-LOTTIE' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='CHORE-093-LOTTIE'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
`lottie: ^3.1.0` nằm trong pubspec.yaml nhưng lib/ KHÔNG dùng (grep 'lottie' lib/ = 0 match).
Dọn dep chết:

- Xác nhận lại: `grep -rn 'lottie' lib/ test/` = 0 match (ghi kết quả vào log).
- Xóa dòng lottie khỏi pubspec.yaml, chạy `flutter pub get` cập nhật pubspec.lock.
- Chạy `flutter analyze` + `flutter test` — xanh, không hư gì.

## Ràng buộc
- Chỉ đụng: pubspec.yaml, pubspec.lock + log `docs/project/agent-logs/lottie093.md`
  (dòng đầu = Bước 0).
- CẤM đụng: mọi file lib/, assets, docs điều phối, log thợ khác.

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Không có — chore nhỏ, cổng review diff rồi merge.

## Nghiệm thu
- pubspec.yaml không còn lottie; pubspec.lock sạch; analyze + test xanh.
```

---

## PACK-94 · MÃ VIỆC `DOC-094-THOGUIDE` — Hướng dẫn thợ mới 1 trang (docs-only)

**Thư: THƯ-94** (đợt thư 9 — xuất 2026-12-13, main @ `cff0efb` = 450 bits / v23).

```
Bước 0 — khai báo: EM NHẬN DOC-094-THOGUIDE — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'DOC-094-THOGUIDE' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='DOC-094-THOGUIDE'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Quy trình nhận thư đang nằm rải rác trong MAILBOX + từng letter. Gom thành 1 trang
cho thợ mới: tạo `docs/project/HUONG-DAN-THO.md` (~1 trang, tiếng Việt):

- Quy trình nhận thư 7 bước (tóm tắt từ MAILBOX.md — Bước 0 khai báo, nhánh mới từ
  gate branch, PR về main, giữ chỗ bằng PUSH).
- Luật giữ chỗ: khai báo + PUSH trong 2 phiên liền; quá hạn cổng thu hồi mở lại 📬.
- Checklist trước khi mở PR: pack JSON list top-level + 10 bits + audio_vi null;
  10 ảnh 1024² WEBP q90 m6, nền trắng ≥75%, contrast chủ thể ≥1.5 (ngưỡng CỨNG);
  log agent-logs đúng tên; flutter analyze + test xanh.
- Cách kiểm tranh chấp: grep mã trong AGENT-SYNC + git log --grep.
- Ví dụ log Bước 0 ngắn.

## Ràng buộc
- Chỉ tạo `docs/project/HUONG-DAN-THO.md` + log
  `docs/project/agent-logs/doc094.md` (dòng đầu = Bước 0).
- CẤM đụng: mọi file khác (kể cả MAILBOX, TASK-PACKS, PRD, README).

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Không có — docs-only, cổng review nội dung rồi merge.

## Nghiệm thu
- Nội dung khớp 100% với MAILBOX.md/TASK-PACKS.md hiện hành (cổng đối chiếu), không
  bịa quy trình mới; không trùng lặp quá mức (dẫn chiếu MAILBOX thay vì chép cả bảng).
```

---

## PACK-95 · MÃ VIỆC `AUDIT-095-DATAQA` — Audit dữ liệu 450 bits: trùng/tồn tại/facts/realm (báo cáo — docs)

**Thư: THƯ-95** (đợt thư 9 — xuất 2026-12-13, main @ `cff0efb` = 450 bits / v23).

```
Bước 0 — khai báo: EM NHẬN AUDIT-095-DATAQA — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'AUDIT-095-DATAQA' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='AUDIT-095-DATAQA'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Audit chất lượng DỮ LIỆU toàn bộ starter_pack.json (450 bits trên main hiện tại) —
báo cáo docs-only, KHÔNG sửa dữ liệu:

- Kiểm: id unique toàn cục; name_vi trùng chính xác; image path tồn tại trên disk;
  audio_vi path tồn tại (bit nào null — thống kê); intelligence_programs đủ 3 tầng
  không rỗng; realm/category khớp danh sách realm_data.dart; created_at hợp lệ.
- Báo cáo `docs/project/audit/BAO-CAO-DATA-QA.md`: số liệu từng hạng mục, bảng
  vi phạm (id + hạng mục + chi tiết), method tái lập được (lệnh/grep đúng như báo cáo),
  kết luận ưu tiên fix. Method tham khảo AUDIT-046 trong
  docs/project/audit/BAO-CAO-ANH-SUBJECT-RATIO-DOT4.md (cách viết method).

## Ràng buộc
- Chỉ tạo `docs/project/audit/BAO-CAO-DATA-QA.md` + log
  `docs/project/agent-logs/dataqa095.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, pack JSON, mọi file lib/, docs điều phối, log thợ khác.

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Cổng đọc báo cáo, lập kế hoạch fix dữ liệu (thư sau nếu cần).

## Nghiệm thu
- Báo cáo đủ 450 bits, số liệu khớp khi chạy lại lệnh trong báo cáo. CI xanh.
```

---

## PACK-96 · MÃ VIỆC `AUDIT-096-IMGQA3` — Audit 220 ảnh TIER 2 mới đợt 8+9: % chủ thể + contrast (báo cáo — docs, không sửa ảnh)

**Thư: THƯ-96** (đợt thư 10 — xuất 2026-12-13, main @ `3a2611e` = 670 bits / v26).

```
Bước 0 — khai báo: EM NHẬN AUDIT-096-IMGQA3 — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'AUDIT-096-IMGQA3' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='AUDIT-096-IMGQA3'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Đo % chủ thể (nền trắng) + contrast của 220 ảnh TIER 2 thêm trong đợt 8+9
(packs *_extra10.json đã vào starter_pack.json — image path bắt đầu
`assets/tier2/bits/...` của các pack: sea_creatures, europe_countries, world_figures,
space, reptiles, landmarks, world_fairy_tales, plants, dinosaurs, folk_games,
vietnam_places, anatomy, body_parts, concepts, science, literature, vietnamese_fairy_tales,
math, numbers_shapes, language, professions, vietnamese_alphabet — mỗi pack 10 ảnh mới,
id suffix _011.._020 trừ math dùng _001).

- Phương pháp AUDIT-046 (docs/project/audit/BAO-CAO-ANH-SUBJECT-RATIO-DOT4.md):
  mask min(R,G,B)<215 + bbox height; ngưỡng chấm theo validator PRD 2.1
  (nền trắng ≥75%, contrast ≥1.5 — ngưỡng CỨNG).
- Báo cáo `docs/project/audit/BAO-CAO-ANH-MOI-DOT8-9.md`: số liệu từng pack,
  bảng ảnh <ngưỡng, method tái lập được, kết luận ưu tiên fix.

## Ràng buộc
- Chỉ tạo `docs/project/audit/BAO-CAO-ANH-MOI-DOT8-9.md` + log
  `docs/project/agent-logs/aud096.md` (dòng đầu = Bước 0).
- CẤM đụng: ảnh, pack, starter, mọi file khác.

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Cổng đọc báo cáo, lập kế hoạch fix ảnh (thư sau nếu cần).

## Nghiệm thu
- Báo cáo đủ 220 ảnh (22 pack × 10), số liệu khớp khi chạy lại lệnh trong báo cáo. CI xanh.
```

---

## PACK-97 · MÃ VIỆC `FEAT-097-SESAUTOPAUSE` — AC-46: session interrupted → auto-pause + resume từ Bit tiếp theo (code task)

**Thư: THƯ-97** (đợt thư 10 — xuất 2026-12-13, main @ `3a2611e` = 670 bits / v26).

```
Bước 0 — khai báo: EM NHẬN FEAT-097-SESAUTOPAUSE — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'FEAT-097-SESAUTOPAUSE' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='FEAT-097-SESAUTOPAUSE'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
AC-46 (docs/PRD_v4.md bảng lỗi 'Session interrupted (call/app switch)': Auto-pause,
resume từ Bit tiếp theo). TRƯỚC KHI LÀM: grep lib/ đã có lifecycle pause chưa
(AppLifecycleState paused/inactive) — nếu đã có ghi vào log phần đã có + làm phần thiếu.

- Session học đang chạy khi app bị phone call/app khác giành foreground ⇒ AUTO-PAUSE
  (timer + audio + animation dừng đúng trạng thái, KHÔNG tính lượt xem dở dang).
- Quay lại app ⇒ hiện overlay 'Tiếp tục học?' [Tiếp tục / Kết thúc phiên]; Tiếp tục
  ⇒ resume từ Bit tiếp theo (không lặp lại bit đang dở).
- Code task: file MỚI trong `lib/features/session/` hoặc mở rộng widget session hiện có
  + widget test (lifecycle pause→resume, kiểm đếm lượt không sai).

## Ràng buộc
- Chỉ tạo/sửa file trong `lib/` vùng session + test mới + log
  `docs/project/agent-logs/ses097.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, pack JSON, pubspec, docs điều phối, log thợ khác.

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Review UX pause/resume + nghiệm thu theo AC-46.

## Nghiệm thu
- Phone call lúc học ⇒ timer/audio dừng; quay lại hỏi tiếp tục; resume đúng bit kế.
- Test PASS; CI nhánh xanh; không broken test hiện có.
```

---

## PACK-98 · MÃ VIỆC `FEAT-098-LOWBATT` — AC-47: toast pin yếu <10% khi vào session (code task nhỏ)

**Thư: THƯ-98** (đợt thư 10 — xuất 2026-12-13, main @ `3a2611e` = 670 bits / v26).

```
Bước 0 — khai báo: EM NHẬN FEAT-098-LOWBATT — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'FEAT-098-LOWBATT' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='FEAT-098-LOWBATT'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
AC-47 (docs/PRD_v4.md bảng lỗi 'Low battery <10%': Toast 'Pin yếu - nên sạc trước
khi học'). TRƯỚC KHI LÀM: grep lib/ + pubspec đã có battery package chưa — ghi kết
quả vào log; nếu pubspec chưa có `battery_plus` ⇒ ĐƯỢC PHÉP thêm ĐÚNG package này
(và chỉ nó) + ghi rõ vào log + pubspec.lock cập nhật.

- Khi BẮT ĐẦU session học: đọc pin; nếu <10% hiện SnackBar/Toast 3s
  'Pin yếu - nên sạc trước khi học' (không chặn session).
- Không spam: chỉ 1 lần/phiên học.

## Ràng buộc
- Chỉ tạo/sửa: 1 service/widget nhỏ trong `lib/` vùng session + pubspec(+lock nếu thêm
  battery_plus) + test + log `docs/project/agent-logs/bat098.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, pack JSON, docs điều phối, log thợ khác.

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Review + nghiệm thu theo AC-47.

## Nghiệm thu
- Pin <10% ⇒ toast đúng 1 lần/phiên; test PASS (mock battery); CI nhánh xanh.
```

---

## PACK-99 · MÃ VIỆC `FEAT-099-IMGPLACEHOLDER` — AC-42: ảnh corrupt/missing → placeholder + tên, session tiếp tục (code task)

**Thư: THƯ-99** (đợt thư 10 — xuất 2026-12-13, main @ `3a2611e` = 670 bits / v26).

```
Bước 0 — khai báo: EM NHẬN FEAT-099-IMGPLACEHOLDER — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'FEAT-099-IMGPLACEHOLDER' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='FEAT-099-IMGPLACEHOLDER'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
AC-42 (docs/PRD_v4.md bảng lỗi 'Image corrupt/missing': Placeholder màu + tên text,
session tiếp tục — mức Warning). TRƯỚC KHI LÀM: grep lib/ đã có errorBuilder cho
Image chưa — ghi vào log phần đã có + làm phần thiếu.

- Thẻ flashcard render ảnh từ path: nếu file thiếu/decode lỗi ⇒ HIỂN THỊ placeholder
  (khối màu pastel + tên bit lớn ở giữa) — session CHẠY TIẾP, không crash, không dừng.
- Log warning vào console (debugPrint) khi placeholder xuất hiện.
- Widget test: path không tồn tại ⇒ placeholder + tên hiển thị; session tiến tới bit kế.

## Ràng buộc
- Chỉ tạo/sửa: widget thẻ/session trong `lib/` + test + log
  `docs/project/agent-logs/img099.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, pack JSON, pubspec, docs điều phối, log thợ khác.

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Review + nghiệm thu theo AC-42.

## Nghiệm thu
- Ảnh lỗi không làm session crash; placeholder có tên bit; test PASS; CI nhánh xanh.
```

---

## PACK-100 · MÃ VIỆC `FEAT-100-SKIPDAY` — AC-35: option 'Bỏ qua hôm nay' (no penalty) (code task)

**Thư: THƯ-100** (đợt thư 10 — xuất 2026-12-13, main @ `3a2611e` = 670 bits / v26).

```
Bước 0 — khai báo: EM NHẬN FEAT-100-SKIPDAY — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'FEAT-100-SKIPDAY' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='FEAT-100-SKIPDAY'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
AC-35 (docs/PRD_v4.md): 'Không dạy khi trẻ không thoải mái' → UI option
'Bỏ qua hôm nay' (no penalty). TRƯỚC KHI LÀM: grep lib/ phần reminder/notification
và dashboard đã có gì — ghi vào log phần đã có + làm phần thiếu.

- Nút 'Bỏ qua hôm nay' trên màn hình nhắc (notification tap → dashboard banner
  hoặc ngay trên prompt buổi học): bấm ⇒ toàn bộ buổi học hôm nay của danh mục
  đang chọn được bỏ qua KHÔNG phạt (không streak break, không đếm lỗi, thống kê
  ghi 'skipped' minh bạch); hôm sau tự trở lại bình thường.
- Toggle per-category: parent có thể bỏ qua 1 danh mục mà không ảnh hưởng danh mục khác.

## Ràng buộc
- Chỉ tạo/sửa: file trong `lib/` vùng reminder/dashboard/session + test + log
  `docs/project/agent-logs/ski100.md` (dòng đầu = Bước 0).
- CẤM đụng: starter_pack, pack JSON, pubspec, docs điều phối, log thợ khác.

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Review UX + nghiệm thu theo AC-35.

## Nghiệm thu
- Bỏ qua hôm nay không phạt + minh bạch trong thống kê; test PASS; CI nhánh xanh.
```

---

## PACK-101 · MÃ VIỆC `DOC-101-RELEASEQA` — Chạy RELEASE-QA-CHECKLIST cho v0.2.0 → báo cáo QA (docs)

**Thư: THƯ-101** (đợt thư 10 — xuất 2026-12-13, main @ `3a2611e` = 670 bits / v26).

```
Bước 0 — khai báo: EM NHẬN DOC-101-RELEASEQA — nhánh <tên-nhánh-arena-của-em>

Nhận thư theo quy trình 7 bước trong docs/project/MAILBOX.md. Kiểm nhanh:
grep 'DOC-101-RELEASEQA' docs/project/AGENT-SYNC.md +
git log --oneline --all --grep='DOC-101-RELEASEQA'. Row 📬 ⇒ NHẬN; ⏳/🔴/✅ ⇒ KHÔNG.
NHÁNH MỚI cắt từ origin/arena/f249f525-microview MỚI NHẤT — không tái dùng nhánh cũ.

## Việc
Release v0.2.0 (APK 58.5 MB trên GitHub Releases) vừa phát hành — chạy bộ kiểm thử
thủ công `docs/project/RELEASE-QA-CHECKLIST.md` VÀO BẢN MỚI NHẤT trên main
(670 bits / v26 — web deploy của main):

- Đi từng dòng checklist A1..A9+ (theo file), điền ✅/❌ + ghi chú ngắn quan sát được
  (số liệu màn hình, hành vi thật).
- Phát hiện ❌ bất kỳ ⇒ ghi rõ bước tái hiện + đề xuất fix (KHÔNG tự sửa code).
- Xuất `docs/project/release/BAO-CAO-QA-v0.2.0.md` (bảng kết quả + tổng kết
  + đề xuất cho v0.2.1).

## Ràng buộc
- Chỉ tạo `docs/project/release/BAO-CAO-QA-v0.2.0.md` + log
  `docs/project/agent-logs/rel101.md` (dòng đầu = Bước 0).
- CẤM đụng: mọi file khác.

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Cổng đọc báo cáo, lập thư fix (đợt sau nếu cần).

## Nghiệm thu
- Báo cáo đủ từng dòng checklist với kết quả thật (không cop định dạng thôi);
  mỗi ❌ có bước tái hiện. CI xanh.
```
