# LANG-007-ALPHABET — Agent log

EM NHẬN LANG-007-ALPHABET — nhánh arena/f95ba7fb-microview

- Kiểm mã trùng trước khi nhận: grep AGENT-SYNC (🟡 mới phân công — chờ agent nhận ⇒ NHẬN) + git log --all --grep (không có commit) — bảng quyết định: NHẬN.
- Trạng thái: ✅ đã push; PR CI xanh (analyze + test, run [48501915459](https://github.com/Pabhassaracitto/microview/actions/runs/48501915459)).
- PR vào nhánh cổng: [#39](https://github.com/Pabhassaracitto/microview/pull/39).
- Nội dung: pack riêng `assets/data/packs/language_10.json` — 10 bits realm "language", category "vietnamese_alphabet" (A, Ă, Â, B, C, D, Đ, E, Ê, G), mỗi bit 3 facts tầng 1–3 gắn từ ví dụ dễ thương và chính xác từng chữ: A: Áo · Ă: Ăn · Â: Âm nhạc · B: Bánh · C: Cam · D: Dâu · Đ: Đào · E: Em bé · Ê: Ếch · G: Gà (L1 mở đầu theo dạng "X: Từ — …"); `audio_vi: null` đúng quy ước; KHÔNG sửa starter_pack.json.
- Ảnh: 10 ảnh AI generate chữ in hoa nổi bật trên nền trắng thuần + 1 hình minh họa từ ví dụ nhỏ góc dưới phải, webp 1024×1024 tại `assets/bits/language/vietnamese_alphabet/lan_alp_<slug>_001.webp` (slug a/aw/acirc/b/c/d/dd/e/ecirc/g đúng bảng ASCII giao). Chữ chiếm 56% khung (trong khoảng 55–60%), viền trắng rộng; letterform kiểm tra mắt từng chữ — Ă dấu breve, Â/Ê dấu mũ, Đ gạch ngang đều đúng.
- Kiểm tra pack riêng (script one-off chạy trực tiếp, KHÔNG lưu vào scripts/): PASS — JSON/schema đúng thứ tự trường starter_pack, 10 id `lan_alp_<slug>_001` không trùng (trong pack lẫn starter), tên "Chữ X" đặc trưng không trùng starter, ảnh tồn tại đúng path, định dạng webp 1024×1024, audio null, levels [1,2,3] đủ và mỗi fact gắn từ ví dụ; metric nền trắng/contrast theo đúng thuật toán validate_flashcards.py.
- Metric ảnh (thuật toán validate_flashcards): nền trắng 80.8–89.7% — 10/10 vượt hard gate AC-03 (FAIL <75%), nằm trong phân phối hiện có của dự án (starter 70 bits: min 75.8%, median 89.6%, 37 bits <90%); contrast 4.97–14.02:1 (toàn bộ ≥ 4.5 — không có warn contrast). 10 WARNING AC-03 mức warn (<90%) do chữ in hoa nét đậm chiếm ~15% khung; nếu cổng muốn đạt mức warn-free ≥90% thì cần regenerate chữ nét medium-weight (giới hạn 10 ảnh/turn đã chặn phần này trong session — xem ghi chú CẦN GATEWAY).
- `python3 scripts/validate_flashcards.py`: script CI chỉ đọc starter_pack.json nên không áp lên pack riêng; kiểm one-off mirror metric đã PASS như trên.
- Không sửa bất kỳ file nam châm nào (starter_pack.json, pubspec.yaml, seed_data_service.dart, kanban.md, AGENT-SYNC.md, lib/, scripts/, workflows).
- CẦN GATEWAY: khai báo `assets/bits/language/vietnamese_alphabet/` trong `pubspec.yaml` (Flutter không đệ quy), hợp nhất `language_10.json` vào `starter_pack.json` + seed data, synth audio_vi khi nghiệm thu.
- CẦN GATEWAY (tuỳ chọn chất lượng): nếu muốn 10 ảnh đạt ngưỡng warn ≥90% nền trắng, regenerate chữ cái nét medium-weight rồi dựng lại bố cục (pipeline one-off của thợ: tách chữ + minh họa từ ảnh AI → ghép khung 1024×1024); nội dung chữ/fact giữ nguyên.
