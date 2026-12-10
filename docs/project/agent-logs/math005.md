# MATH-005-NUMBERS — Agent log

- Khai báo: EM NHẬN MATH-005-NUMBERS — nhánh arena/39d684aa-microview
- Trạng thái: 🟡 mới nhận — chưa có commit
- Kiểm mã trùng: `grep 'MATH-005-NUMBERS' docs/project/AGENT-SYNC.md` → dòng `🟡 mới phân công — chờ agent nhận`; `git log --oneline --all --grep='MATH-005-NUMBERS'` → không có commit nào ⇒ theo bảng quyết định được nhận ngay.
- Đã đọc `docs/project/AGENT-SYNC.md` và `docs/project/MA-VIEC-KHOP-LENH.md`: agent phụ chỉ tạo file riêng, không đụng file nam châm xung đột; không ghi ✅ khi CI chưa xanh.
- Phạm vi: 10 bits realm `mathematics` / category `numbers_shapes`, mỗi bit 3 facts level 1–3, `audio_vi: null`; ảnh nền trắng thuần WebP 1024×1024, chủ đề chiếm ~60–65% chiều cao khung, viền trắng rộng (gate AC-03).
- CẦN GATEWAY (chỉ ghi chú, KHÔNG làm ở nhánh này): khai báo thư mục asset mới trong `pubspec.yaml`, bổ sung `RealmInfo` + label cho realm `mathematics`, hợp nhất pack vào `starter_pack.json`, synth audio bằng piper, version bump.
