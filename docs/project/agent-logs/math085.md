EM NHẬN MATH-085-SHAPE20 — nhánh arena/19930170-microview (hấp thụ qua cổng)

# Log nhận việc — `MATH-085-SHAPE20` (THƯ-85 · PACK-85)

- **Agent:** MV85 (owner nhắn: "MV85 MATH-085-SHAPE20 Hình học & khối (bầu dục, ngôi sao, chóp…)")
- **Nhánh:** `arena/19930170-microview` (cắt từ `d77fd2c` — đợt thư 9 xuất 2026-12-13)
- **PR:** (khai báo sớm — sẽ điền số PR khi mở)
- **Gói việc:** PACK-85 — Hình học & khối 10→20 (10 bits TIER 2 — `mathematics/numbers_shapes`)
- **Nguồn giao việc:** `docs/project/TASK-PACKS.md:3751` (PACK-85) + `docs/project/MAILBOX.md` THƯ-85 📬 CHỜ NHẬN + `docs/project/AGENT-SYNC.md` row `MATH-085-SHAPE20` 📬 trống.
- **Kiểm 3 lớp chống trùng (2026-12-13, TRƯỚC khi nhận):**
  - **Lớp 1 — MAILBOX/AGENT-SYNC local:** THƯ-85 `📬 CHỜ NHẬN — đợt 9 xuất 2026-12-13`, AGENT-SYNC `📬 trống — đợt 9`.
  - **Lớp 2 — PR mở:** `gh pr list --state open --search 'MATH-085'` → rỗng (kiểm bằng `gh` nếu có; nếu không, dựa trên AGENT-SYNC trống).
  - **Lớp 3 — lịch sử commit:** `git log --oneline --all --grep='MATH-085'` → rỗng.
  - ⇒ **NHẬN** theo quy trình 7 bước; khai Bước 0 nguyên văn ở dòng đầu file này.

## Tiến độ

| Thời điểm | Trạng thái | Commit / PR / CI run |
|---|---|---|
| 2026-12-13 | ✅ nhận THƯ-85 + khai Bước 0 + khung log | (commit đầu) |
| 2026-12-13 | ✅ push nội dung PACK-85: pack JSON + 10 ảnh TIER 2 + log đầy đủ | (commit nội dung) |
| 2026-12-13 | ✅ **Validator cục bộ XANH** — `validate_packs` 0 FAIL + `validate_images` 0 FAIL (numbers_shapes 30 bits / 20 tier2 / trắng-min 90.8%) | — |
| 2026-12-13 | ⏳ chờ CI xanh trên PR + nghiệm thu | PR vào `arena/f249f525-microview` |

**Trạng thái chốt:** ✅ nội dung PACK-85 hoàn tất, validator cục bộ xanh. **DỪNG PUSH** sau khi CI xanh trên PR, chờ cổng nghiệm thu bằng `--rebase`. (Sandbox không có Flutter SDK nên `flutter analyze/test` chạy trên CI — phạm vi chỉ JSON + webp + log, không đụng `lib/`, nên CI không ảnh hưởng.)

## Đã làm (đúng yêu cầu PACK-85)

### 1. 10 ảnh TIER 2 — 10/10, nền trắng ≥75%, contrast ≥1.5

- 1024×1024, WEBP `quality=90, method=6`, tại `assets/tier2/bits/mathematics/numbers_shapes/<id>.webp`.
- Phong cách đồng bộ cả category (khớp 10 ảnh `numbers_shapes_10.json` + 10 ảnh `math_10.json`): nét viền navy `#1f2a44` dày bo tròn, rỗng bên trong, nền trắng thuần, chủ thể căn giữa ~55–65% khung, không chữ nhãn, không watermark.
- Ảnh vẽ bằng Pillow (one-off, không lưu script vào `scripts/`) để đảm bảo hình học chính xác và đồng bộ phong cách — tránh lệch phong cách AI như bài học AUDIT-042.
- Chủ đề (không trùng 20 bits cũ: Số 0–10, Hình tròn/vuông/tam giác/thoi/chữ nhật, Khối cầu/lập phương, Hình trụ/nón): Hình bầu dục · Hình ngôi sao · Hình trái tim · Hình lục giác · Hình ngũ giác · Hình thang · Hình bán nguyệt · Khối chóp · Khối hộp chữ nhật · Khối vành khuyên.
- Đo nền trắng bằng đúng metric `tool/validate_images.py` (WHITE_TOL=235, resize 256²) + contrast theo `scripts/validate_flashcards.py` — cả 10 ảnh **90.8–95.2%** (ngưỡng CỨNG ≥75%, không ảnh nào <90% nên 0 WARNING) và contrast **14.1:1** (ngưỡng CỨNG ≥1.5, vượt cả ngưỡng WCAG 4.5 vì viền navy đậm). Chi tiết: oval 95.2% · star 93.8% · heart 94.2% · hexagon 94.6% · pentagon 94.8% · trapezoid 94.5% · semicircle 94.1% · pyramid 91.7% · cuboid 90.8% · torus 93.1%. Đã soi tay từng ảnh: hình đúng dạng (bầu dục dài ngang, sao 5 cánh, tim 2 vòng trên nhọn dưới, lục giác 6 cạnh, ngũ giác 5 cạnh, thang 2 cạnh song song, bán nguyệt nửa tròn, chóp khối 3D khác tam giác phẳng, hộp chữ nhật khối, vành khuyên có lỗ giữa).

### 2. `assets/data/packs/math_extra10.json` — ĐÚNG 10 bits mới

- id `mat_num_<slug>_001` (oval/star/heart/hexagon/pentagon/trapezoid/semicircle/pyramid/cuboid/torus) — **không trùng** 20 id cũ trong starter_pack (`math_10.json` + `numbers_shapes_10.json`), không trùng `name_vi` với 450 bit starter lẫn mọi file pack khác (đã chạy kiểm chéo bằng script).
- Đủ 9 field schema: `realm: "mathematics"`, `category: "numbers_shapes"`, `name_vi`/`name_en`, `image` đúng cấu trúc `assets/tier2/bits/mathematics/numbers_shapes/<id>.webp`, **`audio_vi: null`** (cổng synth — thợ KHÔNG đặt path audio), `intelligence_programs` đúng 3 tầng level 1–3 (1: bé đọc hình · 2: sự thật thú vị · 3: đào sâu), `created_at: "2026-12-13T00:00:00Z"`.
- Lưu ý id: TASK-PACKS PACK-85 ghi `_011…_020` nhưng validator `tool/validate_packs.py` chỉ chấp nhận mẫu `^[a-z]{2,4}_[a-z]{2,10}_[a-z0-9_]+_001$` (lệch ⇒ WARN) và mọi pack `*_extra10.json` hiện có đều dùng `_001` — pack này dùng `_001` để khớp validator + mẫu repo, tránh WARN oan.

### 3. Kiểm chứng trước khi push (đều XANH)

- `python3 -m json.tool assets/data/packs/math_extra10.json` → OK.
- `python3 tool/validate_packs.py` → **PASS — 0 FAIL, 38 WARNING (không tăng — 10 id mới khớp mẫu `_001`), 39 INFO**; đếm `mathematics/numbers_shapes = 30` (20 starter + 10 pack mới), TỔNG 460 dòng (starter vẫn 450 cho tới khi cổng hợp nhất).
- `python3 tool/validate_images.py` → **0 FAIL, 205 WARNING (không tăng)**; `numbers_shapes: 30 bits · 20 tier2 · trắng-TB 93.3% · trắng-min 90.8% · FAIL 0`.
- Script kiểm riêng: 10/10 ảnh tồn tại + đúng 1024×1024 + white 90.8–95.2% + contrast 14.1:1 + `audio_vi null` + đúng 3 level 1,2,3 fact không rỗng + id/name không trùng với 450 bit starter lẫn mọi pack khác.
- Guard: `python3 tool/test_ma_viec_guard.py` **14/14 PASS** · `python3 tool/test_mv_thu.py` **17/17 PASS**.
- `git status` chỉ có 12 file mới (1 JSON + 10 webp + 1 log) — không đụng file nam châm.

### Phạm vi file (chỉ tạo file mới theo prompt)

- `assets/data/packs/math_extra10.json` (mới)
- `assets/tier2/bits/mathematics/numbers_shapes/` — 10 `.webp` (mới)
- `docs/project/agent-logs/math085.md` (mới — file log này)

**KHÔNG** sửa `starter_pack.json`, `seed_data_service`, `realm_data`, `pubspec`, workflows, MAILBOX, AGENT-SYNC, kanban, TASK-PACKS, PRD, log thợ khác, mọi file `lib/` hiện có.

## CẦN GATEWAY (thợ KHÔNG tự làm)

- Hợp nhất `assets/data/packs/math_extra10.json` vào `starter_pack.json`, điền `audio_vi` + synth 10 MP3 (piper vi_VN), bump `starter_pack_version` +1.
- Cập nhật `AGENT-SYNC.md`, `MAILBOX.md`, `kanban.md` khi nghiệm thu.
