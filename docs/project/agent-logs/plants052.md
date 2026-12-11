EM NHẬN BIO-052-PLANTS10 — nhánh arena/968ef321-microview

# Log nhận việc — `BIO-052-PLANTS10` (THƯ-52 · PACK-52)

- **Agent:** MV52
- **Nhánh:** `arena/968ef321-microview` (base `arena/f249f525-microview` @ `aec24dc`)
- **PR:** [#118](https://github.com/Pabhassaracitto/microview/pull/118) (base `arena/f249f525-microview`)
- **Gói việc:** PACK-52 — 10 bits Thực vật quanh ta (TIER 2 — `biology/plants`, mục mới)
- **Kiểm 3 lớp chống trùng (trước khi nhận):**
  - Lớp 1 — `gh api …/MAILBOX.md?ref=main` → THƯ-52 còn `📬 CHỜ NHẬN`; AGENT-SYNC: `📬 trống — chưa ai nhận`; không có nhánh/PR nào ghi nhận.
  - Lớp 2 — `gh pr list --state open --search 'BIO-052-PLANTS10'` → rỗng (toàn bộ danh sách PR mở cũng rỗng).
  - Lớp 3 — `git log --oneline --all --grep='BIO-052-PLANTS10'` → rỗng.
  - ⇒ Theo bảng quyết định: việc còn trống ⇒ **NHẬN** (`python3 tool/mv_thu.py MV52 --nhanh arena/968ef321-microview`).

## Đã làm

1. **Kiểm trùng one-off** (chạy trực tiếp, không lưu file): 10 `name_vi` + 10 `id` `bio_pla_*` đều mới so với
   `starter_pack.json` (340 bits) và toàn bộ `assets/data/packs/*.json`; category `plants` chưa tồn tại
   (`TRÙNG TÊN/ID: KHÔNG ✓`). Đã né các chủ đề đã có ở category khác: **Hoa hướng dương / Hoa súng / Hoa Iris**
   (tranh hội họa), **Chuối** (trái cây VN) — nên chọn **Cây chuối** và bộ 10 loài khác.
2. **10 ảnh AI** — minh họa thực vật bán-thật (cùng một ngôn ngữ hình cho cả pack), nền trắng, không chữ,
   không watermark, 1024×1024 `.webp` q90 method 6, lưu tại `assets/tier2/bits/biology/plants/` (TIER 2 — không bundle):
   - `bio_pla_cay_tre_001` — Cây tre (Bamboo)
   - `bio_pla_hoa_sen_001` — Hoa sen (Lotus)
   - `bio_pla_cay_dua_001` — Cây dừa (Coconut Palm)
   - `bio_pla_lua_chin_001` — Lúa chín (Ripe Rice)
   - `bio_pla_cay_chuoi_001` — Cây chuối (Banana Plant)
   - `bio_pla_hoa_hong_001` — Hoa hồng (Rose)
   - `bio_pla_hoa_mai_001` — Hoa mai (Yellow Apricot Blossom)
   - `bio_pla_hoa_dao_001` — Hoa đào (Peach Blossom)
   - `bio_pla_cay_phuong_001` — Cây phượng (Flamboyant Tree)
   - `bio_pla_cay_cau_001` — Cây cau (Areca Palm)
3. **Chuẩn hóa ảnh (one-off PIL, không lưu script):** cắt bbox chủ thể → scale về **62% chiều cao khung**
   (trần 80% chiều rộng) → dán giữa nền trắng `#FFFFFF` 1024×1024 (đúng chuẩn "chủ thể ~60–65%" của
   HUONG-DAN-SOAN-PACK §3.1). Với 2 cây dừa/cau đã cắt dải cát–cỏ ở gốc (nền trắng sạch, chủ thể tự đứng).
   Kết quả đo: chiều cao chủ thể **62.0%** cả 10/10; nền trắng **77.7–91.3%** (trung bình 84.7%) — trên ngưỡng
   CỨNG 75%, 7 ảnh dưới 90% chỉ là WARNING AC-03 (giống phần lớn ảnh TIER 2 hiện có).
4. **Pack riêng** `assets/data/packs/plants_10.json` — 10 bit, schema 9 field như `starter_pack.json`:
   `realm: "biology"`, `category: "plants"`, 3 tầng facts 1→2→3 (mỗi fact 1 câu, dữ kiện thực vật/VN đúng),
   `audio_vi: null` (CỔNG synth Piper), `created_at: "2026-12-11T00:00:00Z"`.
5. **Không đụng file nam châm:** `starter_pack.json`, `pubspec.yaml`, `kanban.md`, `README.md`, `lib/`,
   `scripts/`, `.github/workflows/*`, `MAILBOX.md`, `AGENT-SYNC.md`, `TASK-PACKS.md`, log agent khác.
   Ngoại lệ duy nhất: 3 dòng "giữ chỗ" do `tool/mv_thu.py` tự sửa theo đúng quy trình nhận thư (MAILBOX +
   AGENT-SYNC + kanban) — có trong commit khai báo đầu tiên.

## Tự kiểm (trước khi chờ CI)

- `python3 tool/validate_packs.py` → **PASS, exit 0 · 0 FAIL · 2 WARNING (2 WARN cũ của main, không thuộc pack này)
  · 360 bit sau hợp nhất (340 + 10 plants + 10 trùng pack khác)**.
- `python3 tool/validate_images.py` → **0 FAIL, exit 0**; category `plants`: 10 bit / 10 ảnh TIER 2, trắng TB 84.7%,
  trắng-min **77.7% ≥ 75%**.
- `python3 tool/ma_viec_guard.py` → OK (59 mã việc khớp lệnh 4 chỗ); `test_ma_viec_guard.py` **14/14**,
  `test_mv_thu.py` **17/17**, `test_validate_images.py` **OK 9/9**.
- `python3 scripts/validate_flashcards.py` (chỉ quét starter_pack — pack riêng chưa hợp nhất) → 0 FAIL.
- Không có Flutter/Dart SDK trong sandbox ⇒ chưa chạy `analyze`/`test` cục bộ; PR chỉ thêm JSON + ảnh + log
  nên không ảnh hưởng code — chờ CI của PR #118.
- One-off tái kiểm trùng tên/id sau khi sinh pack → **KHÔNG ✓**; pack JSON hợp lệ, đủ 10 bit, mỗi bit đúng 3 tầng.

## CẦN GATEWAY (thợ KHÔNG tự làm)

- Hợp nhất 10 bits vào `assets/data/starter_pack.json` (340 → 350 bits) và `starter_pack_version` +1.
- Điền `audio_vi` + synth 10 MP3 giọng Việt (Piper `vi_VN-vais1000-medium`) cho 10 bit mới.
- Thêm nhãn category **'Thực vật quanh ta'** cho `biology/plants` vào `kCategoryLabels`
  (`lib/presentation/screens/home/category_labels.dart`).
- Cập nhật `AGENT-SYNC.md`, `MAILBOX.md`, `kanban.md` theo quy trình nghiệm thu.

## Trạng thái

- ✅ Đã push đủ pack + 10 ảnh TIER 2 + log. **CI xanh** trên PR #118
  (run [48849109836](https://github.com/Pabhassaracitto/microview/actions/runs/48849109836)):
  `analyze` **pass** 1m14s · `test` **pass** 1m3s.
- Commit đã push: `ec9032a` (khai báo + khung log), `994ece0` (pack 10 bits + 10 ảnh WebP TIER 2).
- ⏳ Chờ CỔNG nghiệm thu (rebase-merge) — KHÔNG push thêm nội dung.

**HÀNG ĐỢI TIẾP:** (không — PR đang ⏳; thư kế nếu nhận sẽ dùng nhánh MỚI cắt từ cổng mới nhất).
