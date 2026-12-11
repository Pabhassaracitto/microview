EM NHẬN BIRD-055-BIRDS20 — nhánh arena/0e189ffc-microview

# BIRD-055-BIRDS20 — Agent log

- Nhận từ hòm thư nội bộ `docs/project/MAILBOX.md` — **THƯ-55** (đợt 6, xuất
  2026-12-11); prompt PACK-55 trong `docs/project/TASK-PACKS.md`.
- Kiểm 3 lớp chống trùng (trước khi nhận):
  - Lớp 1: `docs/project/MAILBOX.md` → THƯ-55 = 📬 CHỜ NHẬN; `AGENT-SYNC.md`
    → dòng `BIRD-055-BIRDS20` = 📬 trống — chưa ai nhận.
  - Lớp 2: `gh pr list --state all --search 'BIRD-055-BIRDS20'` → chỉ PR #117
    (PR xuất thư của cổng), KHÔNG có PR thợ nào nhận việc.
  - Lớp 3: `git log --oneline --all --grep='BIRD-055-BIRDS20'` → rỗng.

## Nội dung

- Pack MỚI `assets/data/packs/birds_extra10.json` — 10 bits mở rộng **Chim
  quanh ta** 10 → 20 (realm `biology`, category `birds`), schema y hệt
  `assets/data/starter_pack.json`, **`audio_vi: null`** (cổng điền + synth).
- 10 bit mới (KHÔNG trùng 10 bit cũ `chim_se/chim_cong/con_cu/dai_bang/
  chim_canh_cut/vet/chim_hac/chim_bo_cau/da_dieu/chim_hong_hoang`):
  1. `bio_bird_chim_chao_mao_001` — Chào mào (Red-whiskered Bulbul)
  2. `bio_bird_chim_yen_001` — Chim yến (Edible-nest Swiftlet)
  3. `bio_bird_chim_hoa_mi_001` — Chim họa mi (Chinese Hwamei)
  4. `bio_bird_chim_chich_cho_e_001` — Chích chòe (Oriental Magpie-Robin)
  5. `bio_bird_chim_sao_001` — Chim sáo (Common Myna)
  6. `bio_bird_chim_vanh_khuyen_001` — Vành khuyên (Japanese White-eye)
  7. `bio_bird_chim_hai_au_001` — Chim hải âu (Seagull)
  8. `bio_bird_chim_boi_ca_001` — Chim bói cá (Common Kingfisher)
  9. `bio_bird_chim_go_kien_001` — Chim gõ kiến (Great Spotted Woodpecker)
  10. `bio_bird_chim_bo_nong_001` — Chim bồ nông (Pelican)

  Mỗi bit 3 tầng facts: [1] mô tả nhìn thấy được (bé đọc hình) · [2] sự thật
  thú vị · [3] đào sâu. Tên `name_vi` đủ dài đặc trưng (không tên 1 âm tiết).

- Ảnh TIER 2: 10/10 webp 1024×1024 `quality=90, method=6`, nền trắng thuần
  (pixel `min(r,g,b)≥235` gán 255), chủ thể chiếm ~70% khung, tại
  `assets/tier2/bits/biology/birds/<id>.webp`. Đo lại sau khi ghi:
  % nền trắng 80.7–93.4% (ngưỡng cứng ≥75%) — chi tiết:

  | id | nền trắng | KB |
  |---|---|---|
  | chim_chao_mao | 88.6% | 43 |
  | chim_yen | 92.9% | 20 |
  | chim_hoa_mi | 92.4% | 35 |
  | chim_chich_cho_e | 85.8% | 44 |
  | chim_sao | 85.9% | 42 |
  | chim_vanh_khuyen | 90.0% | 37 |
  | chim_hai_au | 84.5% | 42 |
  | chim_boi_ca | 93.4% | 34 |
  | chim_go_kien | 80.7% | 81 |
  | chim_bo_nong | 93.3% | 30 |

## Kiểm cục bộ (Pillow trong venv tạm — không thêm dep repo)

- `python3 tool/validate_packs.py` → **PASS — FAIL 0**, 640 dòng nạp
  (starter 340 + 30 pack 300 đã tính cả pack mới), 360 bit sau hợp nhất,
  `birds 20`; 2 WARNING + 28 INFO đều có sẵn từ trước (không do pack này).
- `python3 tool/validate_images.py` → **exit 0 — 0 FAIL**, 360 ảnh · 250 ảnh
  TIER 2 (birds 20, 10 ảnh mới đều qua ngưỡng nền trắng).
- `python3 scripts/validate_flashcards.py` → **0 FAIL** (409 WARNING có sẵn
  của các pack cũ; pack mới chưa nằm trong starter nên chưa được quét).
- `python3 tool/test_ma_viec_guard.py` → 14/14 PASS ·
  `python3 tool/test_mv_thu.py` → 17/17 PASS ·
  `python3 tool/test_validate_images.py` → 9 test OK.
- Không đụng file cấm: starter_pack, seed_data_service, realm_data, pubspec,
  workflows, MAILBOX, AGENT-SYNC, kanban, TASK-PACKS, `lib/`, log thợ khác.

## CẦN GATEWAY (thợ KHÔNG tự làm)

- Hợp nhất 10 bits vào `assets/data/starter_pack.json` (birds 10 → 20),
  điền `audio_vi` + synth 10 MP3 piper, seed version +1 (v20 → v21).
- Không cần thêm realm/category label mới (birds đã có); ảnh TIER 2 không
  bundle nên không cần sửa pubspec.

## Trạng thái

- Đã push nhánh `arena/0e189ffc-microview` + PR
  [#120](https://github.com/Pabhassaracitto/microview/pull/120) vào nhánh cổng
  `arena/f249f525-microview`.
- **CI xanh** — analyze pass (56s) + test pass (1m2s), run
  [48848629580](https://github.com/Pabhassaracitto/microview/actions/runs/48848629580).
- Commit: `f5c603e` (log khai báo + pack + 10 ảnh) — tổng ≤5 commit.
- Chờ cổng nghiệm thu bằng rebase-merge (CẦN GATEWAY ở trên).
