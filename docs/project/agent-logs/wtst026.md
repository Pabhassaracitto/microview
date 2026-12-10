EM NHẬN WTST-026-WIDGETTESTS — nhánh arena/4ea82479-microview

# WTST-026-WIDGETTESTS — Agent log (THƯ-26, PACK-26)

- **Thư:** THƯ-26 (`docs/project/MAILBOX.md` — `type=NOI-BO`), gói việc **PACK-26**.
- **Nhánh:** `arena/4ea82479-microview` (rebase trên nhánh cổng `arena/f249f525-microview` @ `c345e35`).
- **PR:** [#80](https://github.com/Pabhassaracitto/microview/pull/80) (`MERGEABLE` / `CLEAN`, **3 commit** gọn theo bước 5).
- **Trạng thái:** ✅ đã push — CI xanh (`analyze` 0 lỗi/0 cảnh báo + `test` pass toàn bộ suite; run xác thực trước khi chốt log: [`48650584612`](https://github.com/Pabhassaracitto/microview/actions/runs/48650584612) + run trên commit cuối của PR #80).
- **Kiểm 3 lớp chống trùng trước khi nhận (2026-12-10):**
  1. `MAILBOX.md` trên `main` / cổng: `THƯ-26` `📬 CHỜ NHẬN` (các thư `THƯ-16..25` đã có PR mở `#66..#77`).
  2. `gh pr list --state open --search 'WTST-026-WIDGETTESTS'`: rỗng.
  3. `git log --oneline --all --grep='WTST-026-WIDGETTESTS'`: rỗng.

## Đã làm — chỉ thêm 3 file trong `test/`, KHÔNG sửa `lib/` hay file nam châm

> **Ghi chú kỹ thuật môi trường `testWidgets` + Hive:** Bên trong `testWidgets`,
> Flutter chạy trên `FakeAsync`; nếu mở Hive box trên đĩa thật thì các lệnh ghi
> phát sinh từ tương tác UI (`createProfile`, `skipToday`, `addCategory`,
> `setIntelligenceLevel`, `recordView`, `setRemindersEnabled`) sẽ chờ
> `RandomAccessFile` I/O ngoài `FakeAsync` và gây treo test. Cả 3 file widget
> test đều mở Hive với `bytes: Uint8List(0)` (`StorageBackendMemory` chính chủ
> của Hive) + `HiveSetup.clearAll()` mỗi test ⇒ chạy hoàn toàn trong RAM, độc
> lập tuyệt đối và hoàn tất nhanh trên CI.

### 1. `test/home_screen_test.dart` (6 `testWidgets`, trong đó 1 `skip` cho BUG #2)
- **Trạng thái chưa có hồ sơ:** hiện thẻ `'Chưa có hồ sơ nào cho bé'`, nút `'Tạo hồ sơ cho bé'`, `'Danh sách đang học (trống)'`; ẩn chip thống kê phase và tiến độ buổi học.
- **Tạo hồ sơ từ dialog trên `HomeScreen`:** mở `AlertDialog`, nhập tên + số tháng tuổi, bấm `'Tạo'` → cập nhật ngay header bé, 4 chip phase (`🌱 0` / `📖 0` / `🎓 0` / `✅ 0`), tiến độ `'✅ Đã học: 0/3 buổi'`.
- **Hồ sơ có tiến độ 4 phase, streak & "Bỏ qua hôm nay" (AC-11 / AC-35):** hiển thị đúng `🌱 1`, `📖 1`, `🎓 1`, `✅ 1`, chuỗi `'🔥 4 ngày'`, `'5 Bits đã học'`; bấm `'Bỏ qua hôm nay'` hiện thông báo nghỉ không mất streak.
- **Hiển thị danh mục & thêm danh mục (AC-07 / AC-22):** hiển thị đúng nhãn danh mục tiếng Việt, tên realm, số lượng Bit, mức `🌿 Level TB 2.0/10 🔓` khi level > 1.05; mở bottom sheet `'Chọn danh mục để thêm'` → chọn danh mục mới ghi đúng vào Hive + cập nhật danh sách `'Thêm danh mục (3/10)'` (kèm 1 test `skip: true` ghi nhận BUG #2 bên dưới).
- **Slot giờ per-category (`HomeScreen` → `ScheduleScreen`):** kiểm tra dòng `'⏰ Buổi tiếp theo:'` trên Home, bấm icon `Icons.schedule` trên AppBar sang màn `'Lịch học & nhắc nhở'` hiển thị đúng 3 mốc giờ độc lập cho từng danh mục (`06:00 / 11:00 / 18:00` cho Côn trùng và `09:00 / 15:00 / 21:00` cho Nhạc cụ), và gạt tắt công tắc `'Nhắc nhở học Bits'` lưu xuống Hive.

### 2. `test/intelligence_screen_test.dart` (3 `testWidgets`)
- **Chưa có hồ sơ:** hiện `'Chương trình thông minh'` và `'Chưa có hồ sơ'`.
- **Danh sách bit theo danh mục active + Level `x/10` + progress bar (AC-24):** điều hướng từ `HomeScreen` qua icon `Icons.school`, hiển thị đúng danh mục active (ẩn danh mục chưa active), bit chưa học mặc định `'🌿 Level 1/10 • 0 lượt xem'` (`LinearProgressIndicator.value == 0.1`), bit đã học hiện `'🌿 Level 5/10 • 18 lượt xem'` (`value == 0.5`) và số dữ kiện của thẻ.
- **Dialog chỉnh Level (AC-25 / INTEL-002):** tap dòng bit mở `AlertDialog` `'Chỉnh Level: Con kiến'` kèm `Slider` 1..10; kéo `Slider` rồi bấm `'Hủy'` giữ nguyên dữ liệu cũ; mở lại kéo lên `Level 10/10` rồi bấm `'Lưu'` cập nhật ngay text trên màn hình, `LinearProgressIndicator.value == 1.0` và bản ghi trong `ProgressRepository`.

### 3. `test/session_screen_test.dart` (5 `testWidgets`, trong đó 1 `skip` cho BUG #1)
- **Trạng thái `idle`:** mở `SessionScreen` khi chưa `startSession` hiện thông báo `'Session chưa được bắt đầu\nHãy quay lại màn hình chính'`, có nút đóng `Icons.close`, không hiện FAB pause/play.
- **Luồng session chuẩn (`preparing` → thẻ `running` → `completed`):** ngay khi mở hiện overlay `'Đang chuẩn bị thẻ …'` (ẩn FAB); hoàn tất preload chuyển sang `running` ở thẻ 0 với nút điều khiển duy nhất `Icons.pause` (PRD 4.3); tự động chuyển tuần tự qua từng thẻ theo `speedMs`; hết thẻ cuối chuyển sang `completed` và hiện `CelebrationOverlay` (`'Bé rất tuyệt vời!'`, nút `'Xong'`).
- **Pause / Resume giữ vị trí (FAB + lifecycle AC-46):** bấm `Icons.pause` ở thẻ index 1 đổi icon sang `Icons.play_arrow`, chờ 3s vị trí không trôi; bấm `Icons.play_arrow` tiếp tục ở đúng index 1; kiểm chứng thêm `AppLifecycleState.paused` → tự pause và `AppLifecycleState.resumed` → tự resume giữ nguyên index 1 trước khi sang index 2.
- **Cancel về `idle`:** gọi `engine.cancel()` khi đang chạy đưa màn hình về giao diện `idle`, ẩn FAB và hủy hẳn timer (chờ thêm 2s vẫn giữ `idle`).
- **Thoát giữa chừng bằng `Icons.close`:** có sẵn test hồi quy (`skip: true`) chờ cổng sửa BUG #1 để un-skip.

## PHÁT HIỆN BUG (KHÔNG tự sửa `lib/` theo đúng luật mục 5 PACK-26)

### BUG #1 (Mức CAO): `_SessionScreenState.dispose()` gọi `ref.read(...).cancel()` sau khi widget đã unmount và trước `super.dispose()`
- **File:** `lib/presentation/screens/session/session_screen.dart` (dòng 33–38).
- **Hiện trạng code:**
  ```dart
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    ref.read(sessionEngineProvider.notifier).cancel();
    super.dispose();
  }
  ```
- **Kỳ vọng (P1-10 / AC-43 / AC-46):** khi người dùng thoát màn `SessionScreen` giữa chừng (ví dụ bấm nút `Icons.close`), màn hình dispose sạch không ném ngoại lệ và `SessionEngine.cancel()` được thực thi để dừng timer + audio, đưa engine về `idle`.
- **Thực tế (đã tái hiện trên CI run `48649468041`):** trong Flutter + `flutter_riverpod` `2.6.1`, `StatefulElement.unmount()` đánh dấu element đã unmount (`mounted = false`) **trước** khi gọi `state.dispose()`, đồng thời cây widget đang khóa trong `BuildOwner.finalizeTree()`. Do đó:
  1. `ref.read(...)` ném `StateError: Cannot use "ref" after the widget was disposed`.
  2. Vì dòng `ref.read(...)` đặt trước `super.dispose()`, ngoại lệ làm `super.dispose()` bị bỏ qua → Flutter ném tiếp `FlutterError: _SessionScreenState.dispose failed to call super.dispose`.
  3. Hệ quả nghiệp vụ: `.cancel()` **không bao giờ chạy tới** khi đóng màn hình, khiến timer chuyển thẻ và audio tiếp tục chạy ngầm sau khi đã thoát session.
- **Đề xuất sửa cho cổng:** gọi `ref.read(sessionEngineProvider.notifier).cancel()` ngay tại sự kiện thoát (`onPressed` của `Icons.close` trước `Navigator.pop(context)` + `PopScope` cho nút Back hệ thống), hoặc giữ tham chiếu `late final SessionEngine _engine = ref.read(sessionEngineProvider.notifier);` từ `initState()` để hủy timer/audio an toàn mà không gọi `ref.read` hay mutate provider state đồng bộ trong `dispose()`, và luôn đảm bảo gọi `super.dispose()`. Sau khi sửa có thể bỏ `skip: true` ở test cuối của `test/session_screen_test.dart`.

### BUG #2 (Mức TRUNG BÌNH): `HomeNotifier.addCategory` truyền biến `profile` cũ vào `_loadData(profile)` nên UI không cập nhật ngay
- **File:** `lib/presentation/screens/home/home_provider.dart` (dòng 346–356).
- **Hiện trạng code:**
  ```dart
  await _profileRepo.update(_copyProfileWith(
    profile,
    activeCategoryIds: [...profile.activeCategoryIds, categoryId],
  ));
  await _loadData(profile); // `profile` vẫn là bản cũ chưa có `categoryId`!
  ```
- **Kỳ vọng (AC-22):** chọn thêm danh mục từ bottom sheet `"Chọn danh mục để thêm"` thì danh mục mới xuất hiện ngay trên `HomeScreen` và bộ đếm tăng `(2/10)` → `(3/10)`.
- **Thực tế (đã tái hiện trên CI run `48649468041`):** Hive đã lưu danh mục mới (`_profileRepo.getActive()!.activeCategoryIds` có đủ 3 mục), nhưng `_loadData(profile)` đọc `profile.activeCategoryIds` của đối tượng cũ trước khi copy, nên màn hình chính vẫn giữ `(2/10)` cho tới khi phụ huynh bấm nút `Icons.refresh` hoặc mở lại app.
- **Đề xuất sửa cho cổng:** gán `final updatedProfile = _copyProfileWith(profile, activeCategoryIds: [...profile.activeCategoryIds, categoryId]);`, lưu `updatedProfile` rồi truyền `await _loadData(updatedProfile);` ở dòng 355. Sau khi sửa có thể bỏ `skip: true` ở test hồi quy trong `test/home_screen_test.dart`.

### BUG #3 (Mức NHẸ — ghi nhận thêm khi đọc màn):
- **`lib/presentation/screens/session/session_screen.dart` (`_preloadImages`, dòng 71–83):**
  1. Chưa phân nhánh cho ảnh TIER 2 (`assets/tier2/...` — đang rơi vào `AssetImage` thay vì `Tier2Service`), khiến bước preload không tải trước ảnh TIER 2.
  2. `precacheImage(provider, context)` không truyền `onError: (_, __) {}` — trong Flutter SDK, khi ảnh lỗi, `precacheImage` không throw vào `catch (_)` mà gọi thẳng `FlutterError.reportError`.
- **`lib/presentation/screens/home/home_provider.dart` (`_nextSlotLabel`, dòng 261–267):** nhãn `'⏰ Buổi tiếp theo:'` trên `HomeScreen` vẫn dùng mảng cứng `const slots = [8, 14, 19]` thay vì hợp nhất các slot giờ per-category của hồ sơ đang active.

## CẦN GATEWAY

- Không cần wire bắt buộc để merge PR #80 (chỉ thêm 3 file test mới trong `test/`, CI xanh).
- Tuỳ cổng quyết định: sửa BUG #1 (`session_screen.dart:36`) và BUG #2 (`home_provider.dart:355`) rồi gỡ `skip: true` cho 2 test hồi quy tương ứng.

HÀNG ĐỢI TIẾP: QA-028-CHECKLIST
