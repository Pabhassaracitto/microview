EM NHẬN NSHA-086-NUM20 — nhánh arena/9169b63a-microview (hấp thụ qua cổng)

# NSHA-086-NUM20 · THƯ-86 · Số 11–20

- Nhánh: `arena/9169b63a-microview`.
- PR khai báo: [#157](https://github.com/Pabhassaracitto/microview/pull/157) → `arena/f249f525-microview`.
- Phạm vi: `assets/data/packs/numbers_shapes_extra10.json`, 10 ảnh WEBP TIER 2, log này.
- Kiểm tra nhận việc: hòm thư `main` qua GitHub và PR mở đều chưa có người nhận; `git log --all --grep=NSHA-086-NUM20` chưa có commit nhận trước khai báo; AGENT-SYNC local ghi 📬.
- Kiểm tra dữ liệu: `starter_pack.json` có 20 bit `mat_num_*` (số 0–10, các hình và khối); không có số 11–20. Giữ nguyên realm `mathematics` và category `numbers_shapes`.

## Nội dung

- 10 bit mới: `mat_num_eleven_011` … `mat_num_twenty_020` (đúng hậu tố 011–020 theo thư); không trùng ID hoặc tên với starter và các pack khác.
- Mỗi bit có đúng 3 tầng facts (1: đếm hình; 2: ví dụ hoặc tính chất; 3: phép tính hoặc giá trị hàng); `audio_vi: null` cho cả 10.
- 10 ảnh 1024×1024, WEBP `quality=90, method=6`, nền trắng, chữ số viền navy rỗng bên trong, không chữ nhãn hay watermark; đệm trắng theo tỉ lệ 0,80.
- Đếm thủ công từng ảnh: 11 táo (6+5), 12 sao (6+6), 13 bóng bay (7+6), 14 dâu tây (7+7), 15 hoa (5+5+5), 16 bóng tròn (8+8), 17 bướm (6+6+5), 18 lá (6+6+6), 19 bút chì (7+6+6), 20 khối vuông (5+5+5+5).

## Kiểm tra cục bộ

- `python3 tool/validate_packs.py`: PASS, 0 FAIL, 0 xung đột; 460 bit duy nhất, `mathematics/numbers_shapes` = 30 (20 cũ + 10 mới). 48 WARNING: 38 đã có trong repo và 10 hậu tố 011–020 bị regex cũ chỉ nhận `_001`; giữ đúng hậu tố theo thư.
- `python3 tool/validate_images.py`: 0 FAIL; 10 ảnh mới đều đạt ngưỡng cứng 75%; 10 WARNING mới dưới mức khuyến nghị 90% (215 WARNING toàn repo).
- Đo riêng từng ảnh theo metric `scripts/validate_flashcards.py`: nền trắng 84,0–89,4%; contrast 3,29–5,96:1 (ngưỡng 1,5:1).
- Kiểm riêng: 10/10 ID/tên không trùng, 30 facts, đúng đường dẫn, đúng 1024×1024, `audio_vi: null`.
- `python3 tool/test_ma_viec_guard.py`: 14/14 PASS; `python3 tool/test_mv_thu.py`: 17/17 PASS; guard với `GITHUB_HEAD_REF=arena/9169b63a-microview MA_VIEC_PR_LOGS=nsha086.md`: OK (95 mã).
- CI `analyze`/`test`: theo PR #157; sandbox không có Flutter SDK cục bộ.

## CẦN GATEWAY

- Hợp nhất 10 bit vào `starter_pack.json`, điền `audio_vi`, synth 10 MP3 và tăng seed version; không sửa trong nhánh thợ.
