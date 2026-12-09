# TASK-PACKS — Prompt điều phối sẵn cho agent phụ (owner copy-paste)

> **Cách dùng cho owner:** mở session Arena agent mới (mỗi session tự có nhánh
> riêng), dán đúng một PACK bên dưới vào tin nhắn đầu tiên. Agent phụ làm việc
> độc lập, push + PR vào nhánh cổng `arena/f249f525-microview`, ghi log đúng
> luật AGENT-SYNC. Cổng (session điều phối) sẽ hợp nhất + nghiệm thu + cập nhật
> bảng tiến độ. Owner chỉ cần dán prompt → theo dõi AGENT-SYNC.md.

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
