# TASK-PACKS — Prompt điều phối sẵn cho agent phụ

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
