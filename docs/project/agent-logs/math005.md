# MATH-005-NUMBERS — Agent log

- Khai báo: EM NHẬN MATH-005-NUMBERS — nhánh arena/39d684aa-microview
- Trạng thái: ⏳ đã push commit nội dung `bce679a` — chờ CI xanh trên PR.
- Commit đầu: `2e77483` — `MATH-005-NUMBERS: khai báo + khung log agent`.
- Kiểm mã trùng: `grep 'MATH-005-NUMBERS' docs/project/AGENT-SYNC.md` → dòng `🟡 mới phân công — chờ agent nhận`; `git log --oneline --all --grep='MATH-005-NUMBERS'` → không có commit nào ⇒ theo bảng quyết định được nhận ngay.
- Đã đọc `docs/project/AGENT-SYNC.md` và `docs/project/MA-VIEC-KHOP-LENH.md`: agent phụ chỉ tạo file riêng, không đụng file nam châm xung đột; không ghi ✅ khi CI chưa xanh.
- Nội dung đã push: `assets/data/packs/math_10.json` (10 bits `mathematics` / `numbers_shapes`, 3 facts level 1–3/bit, `audio_vi: null`, `created_at` 2026-12-10) + 10 ảnh WebP 1024×1024 trong `assets/bits/mathematics/numbers_shapes/`.
- Ảnh: nền trắng thuần (4 góc `#FFFFFF`), chủ thể ~61,9–64,1% chiều cao khung, nền trắng 91,5–96,8%, contrast 12,9–13,2:1 — vượt gate AC-03 (bài học 78% khung ở đợt trước không lặp lại). 9 ảnh sinh AI trực tiếp; ảnh `mat_num_square_001.webp` được dựng lại theo cùng pipeline nét đậm/ruột trắng từ chính ô vuông trong ảnh AI `Số 4` vì lượt này chạm hạn mức 10 lượt generate. Nếu cổng muốn ảnh AI chuyên biệt cho `Hình vuông`, em sẽ sinh thay ở lượt tiếp theo.
- Kiểm chất lượng one-off (chạy trực tiếp, KHÔNG lưu vào `scripts/`): PASS — JSON/schema đúng starter_pack, 10 id dạng `mat_num_<slug>_001`, đường dẫn ảnh khớp id, không trùng id/tên với `starter_pack.json` và `science_10.json`, đúng 3 levels, mỗi fact đúng 1 câu, đủ 10 ảnh WebP 1024×1024, nền/contrast/tỉ lệ chủ thể đạt AC-03.
- `python3 scripts/validate_flashcards.py`: 0 FAIL trên starter pack (64 WARNING hiện có của dữ liệu cũ); `python3 tool/test_ma_viec_guard.py`: 12/12 PASS; giả lập `GITHUB_HEAD_REF` + `MA_VIEC_PR_LOGS=math005.md` cho guard [6]: xanh. `git diff --name-only 983e5de..HEAD` chỉ có log riêng + pack/ảnh mới — không đụng file nam châm.
- CẦN GATEWAY (chỉ ghi chú, KHÔNG làm ở nhánh này): khai báo thư mục `assets/bits/mathematics/numbers_shapes/` trong `pubspec.yaml`, bổ sung `RealmInfo` + label cho realm `mathematics` / category `numbers_shapes`, hợp nhất pack vào `starter_pack.json`, synth audio bằng piper, version bump.
