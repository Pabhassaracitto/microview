EM NHẬN DINO-053-DINOS10 — nhánh arena/c4bb0627-microview

# Log nhận việc — `DINO-053-DINOS10` (THƯ-53 · PACK-53)

- **Agent:** MV53
- **Nhánh:** `arena/c4bb0627-microview` (base `aec24dce24df4c0c4a1d36e2fae366065454deec`)
- **Phạm vi:** 10 thẻ TIER 2 cho danh mục mới `biology/dinosaurs`.
- **Kiểm tra trước khi nhận:** dòng `DINO-053-DINOS10` trong `docs/project/AGENT-SYNC.md` và `kanban.md` đang ở trạng thái 📬; không có commit/nhận việc trước đó trên nhánh hiện tại.

## Đã làm

1. Tạo `assets/data/packs/dinosaurs_10.json` gồm đúng 10 bit, mỗi bit có ID `bio_din_<slug>_001`, 3 tầng thông tin tiếng Việt và `audio_vi: null` để gateway bổ sung âm thanh khi hấp thụ.
2. Tạo 10 ảnh flashcard riêng biệt, nền trắng, 1024×1024 WEBP quality 90 tại `assets/tier2/bits/biology/dinosaurs/`.
3. Dùng 9 chủ đề khủng long được đề xuất trong thư và thay Pteranodon (bò sát bay, không phải khủng long) bằng Allosaurus để danh mục `dinosaurs` chính xác về khoa học.
4. Chạy kiểm tra JSON, ID/tên trùng, schema, dimensions, ảnh và ngưỡng nền trắng bằng `tool/validate_packs.py` và `tool/validate_images.py` sau khi chuẩn hóa ảnh.
5. Chỉ thêm pack, 10 ảnh và log theo phạm vi thư; không sửa starter pack, seed/version, nhãn category hay file ứng dụng.

## CẦN GATEWAY

- Hợp nhất 10 bit vào `assets/data/starter_pack.json`, synth MP3 và điền `audio_vi`.
- Tăng `starter_pack_version`.
- Thêm nhãn `'dinosaurs': 'Khủng long'` vào `kCategoryLabels`.

## Kiểm tra

- `.venv/bin/python tool/validate_packs.py` → PASS: 640 dòng quét, 360 ảnh duy nhất, 0 FAIL; 2 cảnh báo có sẵn về các bit voi và Việt Nam có 10 levels.
- `.venv/bin/python tool/validate_images.py` → 0 FAIL; category `dinosaurs` có 10 ảnh TIER 2, nền trắng trung bình 85.5%, thấp nhất 79.9% (cả 10 đều đạt ngưỡng cứng 75%). Cảnh báo dưới 90% là ngưỡng mềm của validator.
- JSON hợp lệ; 10 ID/tên duy nhất; cả 10 ảnh tồn tại, đúng 1024×1024 WEBP.
- Flutter SDK không có trong runner, nên chưa chạy được `flutter analyze` / `flutter test`.

## Trạng thái

- ✅ Hoàn tất pack TIER 2 trong phạm vi thư.
- **CI/PR:** chưa tạo trong lượt nhận việc này.
