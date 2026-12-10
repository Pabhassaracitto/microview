# ANAT-006-BODY — PACK-6: 10 bits Cơ thể người

- Khai báo: EM NHẬN ANAT-006-BODY — nhánh arena/4e9650a7-microview
- Trạng thái: ✅ đã push — PR #37 CI xanh (run `48498624317`, analyze + test).
- Commits đã push: `3fa1110` — `ANAT-006-BODY: add 10 anatomy bits and images`; `5480ec3` — `ANAT-006-BODY: record initial push status`.
- Nội dung: pack riêng `assets/data/packs/anatomy_10.json`, 10 bits `anatomy/body_parts`, mỗi bit có facts level 1–3 và `audio_vi: null`; 10 ảnh WebP nền trắng trong `assets/bits/anatomy/body_parts/`.
- Kiểm tra one-off: PASS — JSON/schema, 10 ID/tên duy nhất (không trùng starter pack), levels 1–3, ảnh WebP 1024×1024, bốn góc trắng thuần; chủ thể chiếm 60.8–64.1% chiều cao.
- Kiểm tra dữ liệu hiện có: `scripts/validate_flashcards.py` PASS trên starter pack (70 bits, 0 FAIL, 64 WARNING hiện có).
- CẦN GATEWAY: khai báo thư mục ảnh trong `pubspec.yaml`, hợp nhất pack vào `starter_pack.json`, synth `audio_vi`, cập nhật AGENT-SYNC/kanban và chạy nghiệm thu/CI sau khi PR được cổng nhận.
