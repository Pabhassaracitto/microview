EM NHẬN NSHA-086-NUM20 — nhánh arena/9169b63a-microview

# NSHA-086-NUM20 · THƯ-86 · Số 11–20

- Nhánh: `arena/9169b63a-microview`.
- Phạm vi: `assets/data/packs/numbers_shapes_extra10.json`, 10 ảnh WEBP TIER 2, log này.
- Kiểm tra nhận việc: hòm thư `main` qua GitHub và PR mở đều chưa có người nhận; `git log --all --grep=NSHA-086-NUM20` chưa có commit nhận; AGENT-SYNC local ghi 📬.
- Kiểm tra dữ liệu: `starter_pack.json` có 20 bit `mat_num_*` (số 0–10, các hình và khối); không có số 11–20. Giữ nguyên realm `mathematics` và category `numbers_shapes`.
- Gateway: hợp nhất 10 bit vào `starter_pack.json`, điền `audio_vi`, synth 10 MP3 và tăng seed version; không sửa trong nhánh thợ.
