EM NHẬN DINO-074-DINOS20 — nhánh arena/7f3de009-microview

# DINO-074 · Khủng long 10→20

Đã nhận THƯ-74; trước khi nhận, kiểm tra remote `main` xác nhận task còn 📬 và không có PR trùng.

## Deliverables

- `assets/data/packs/dinosaurs_extra10.json`: đúng 10 bit mới, ID `_011`–`_020`, realm `biology`, category `dinosaurs`, mỗi bit có ba tầng facts và `audio_vi: null`.
- Thêm đúng 10 ảnh WEBP 1024×1024, quality 90 / method 6, dưới `assets/tier2/bits/biology/dinosaurs/`.
- Bộ ảnh là minh họa vector nguyên bản, tô màu bão hòa, viền tối rõ và nền trắng. Bộ sinh ảnh đã chạm giới hạn lượt trong turn này nên dùng minh họa vector thay vì ảnh photorealistic.

## QA

- Pixel audit 256×256: nền trắng mới thấp nhất **78.1%** (ngưỡng 75%); độ tương phản nền trắng với độ sáng trung bình vùng chủ thể thấp nhất **2.58:1** (ngưỡng 1.5:1).
- `.venv/bin/python tool/validate_packs.py`: **PASS**, 0 FAIL, 48 WARNING, 39 INFO. Mười cảnh báo mẫu ID `_001` là do validator hiện chỉ khớp hậu tố `_001`; task này yêu cầu `_011`–`_020`.
- `.venv/bin/python tool/validate_images.py`: **PASS**, 0 FAIL; `dinosaurs` hiện có 20 bits / 20 ảnh TIER 2, nền trắng TB 84.4%, min 78.1%. Cảnh báo `<90%` chỉ là mức khuyến nghị, không phải REJECT.
- `python3 tool/test_ma_viec_guard.py`: 14/14 PASS; `python3 tool/test_mv_thu.py`: 17/17 PASS; `.venv/bin/python tool/test_validate_images.py`: 9/9 PASS; `git diff --check`: PASS.
- Flutter/Dart SDK không có trong môi trường local. GitHub Actions của PR #148 sau khi cập nhật lên Gate mới nhất: `analyze` PASS, `test` PASS. Lượt CI đầu dùng merge ref cũ còn log SEA-066; sau khi đồng bộ Gate, guard và cả hai job đều xanh.

## Ranh giới Gateway

Không sửa `starter_pack.json`, audio, seed version, realm/category hay ứng dụng. Cổng/Gateway tiếp nhận 10 bit mới, điền `audio_vi`, synth và tăng seed version khi hợp nhất.
