EM NHẬN REP-070-REPT20 — nhánh arena/0d569cb6-microview

# Log thợ — THƯ-70 / PACK-70: Bò sát 10→20 (10 bits TIER 2 — biology/reptiles)

- **Agent:** MV70
- **Nhánh:** `arena/0d569cb6-microview` (base `arena/f249f525-microview` @ `049137b`)
- **PR:** [#142](https://github.com/Pabhassaracitto/microview/pull/142) (base `arena/f249f525-microview`)
- **Gói việc:** PACK-70 — mở rộng `biology/reptiles` từ 10 → 20 bits (10 bits mới)
- **Prompt:** `docs/project/TASK-PACKS.md:2997` (PACK-70)

## Kiểm 3 lớp chống trùng (trước khi nhận)

- Lớp 1 — `gh api …/MAILBOX.md?ref=main` + `?ref=arena/f249f525-microview` → THƯ-70 còn `📬 CHỜ NHẬN`.
- Lớp 2 — `gh pr list --state open --search 'REP-070-REPT20'` → rỗng (cả `--state all` rỗng).
- Lớp 3 — `git log --oneline --all --grep='REP-070-REPT20'` → rỗng.
- AGENT-SYNC: `📬 trống — đợt 8 xuất 2026-12-13`.
- ⇒ **NHẬN** (`python3 tool/mv_thu.py MV70 --nhanh arena/0d569cb6-microview`).

## Đã làm

1. **Kiểm trùng one-off**: 10 `name_vi` + 10 `id` `bio_rep_*` đều mới so với `starter_pack.json`
   (450 bits) và toàn bộ `assets/data/packs/*.json` — `TRÙNG TÊN/ID: KHÔNG ✓`.
2. **Pack** `assets/data/packs/reptiles_extra10.json` — 10 bit, schema 9 field, `audio_vi: null`,
   `created_at: 2026-12-13T00:00:00Z`. 10 bit:

   | # | id | name_vi | name_en |
   |---|---|---|---|
   | 011 | `bio_rep_king_cobra_011` | Rắn hổ mang | King Cobra |
   | 012 | `bio_rep_rock_python_012` | Trăn đá | Indian Rock Python |
   | 013 | `bio_rep_american_alligator_013` | Cá sấu Mỹ | American Alligator |
   | 014 | `bio_rep_leatherback_turtle_014` | Rùa da | Leatherback Sea Turtle |
   | 015 | `bio_rep_water_monitor_015` | Kỳ nhông | Asian Water Monitor |
   | 016 | `bio_rep_rattlesnake_016` | Rắn đuôi chuông | Western Diamondback Rattlesnake |
   | 017 | `bio_rep_copperhead_017` | Rắn cạp nong | Copperhead |
   | 018 | `bio_rep_yellow_bellied_sea_snake_018` | Rắn biển bụng vàng | Yellow-bellied Sea Snake |
   | 019 | `bio_rep_garden_lizard_019` | Tắc kè | Oriental Garden Lizard |
   | 020 | `bio_rep_green_sea_turtle_020` | Rùa biển xanh | Green Sea Turtle |

3. **10 ảnh TIER 2** — minh họa thiếu nhi (cùng phong cách), 1024×1024, WEBP `quality=90, method=6`,
   `assets/tier2/bits/biology/reptiles/`. Chuẩn hóa one-off PIL: cắt bbox chủ thể → co vừa khung
   (chủ thể ~38–63% chiều cao, trần rộng 82%) → dán giữa nền trắng `#FFFFFF` 1024².
   Đo theo đúng thuật toán `scripts/validate_flashcards.py` (nền trắng ≥75% FAIL, contrast ≥1.5 FAIL):

   | id | chủ thể | nền trắng | contrast |
   |---|---|---|---|
   | king_cobra_011 | 63.2%h | 79.5% | 7.13 |
   | rock_python_012 | 38.0%h | 78.6% | 6.61 |
   | american_alligator_013 | 40.5%h | 78.6% | 6.18 |
   | leatherback_turtle_014 | 42.3%h | 84.8% | 11.04 |
   | water_monitor_015 | 43.3%h | 80.4% | 7.03 |
   | rattlesnake_016 | 46.8%h | 78.1% | 6.68 |
   | copperhead_017 | 58.2%h | 78.1% | 6.89 |
   | yellow_bellied_sea_snake_018 | 39.5%h | 78.0% | 7.10 |
   | garden_lizard_019 | 47.6%h | 84.3% | 3.32 |
   | green_sea_turtle_020 | 61.8%h | 78.0% | 4.33 |

   Ảnh bề ngang (trăn đá, cá sấu, rùa da, kỳ nhông, rắn biển) chủ thể 38–43%h — dưới mốc khuyến nghị
   60–65% nhưng vẫn ≥40% trần an toàn; vòng tròn đỏ là 2 ngưỡng CỨNG nền trắng ≥75% + contrast ≥1.5.
4. **Không đụng file nam châm:** chỉ tạo pack JSON + 10 ảnh + log; 3 dòng giữ chỗ do `tool/mv_thu.py`
   tự sửa (MAILBOX + AGENT-SYNC + kanban) nằm trong commit khai báo đầu tiên.

## Tự kiểm (trước khi chờ CI)

- `python3 tool/validate_packs.py` → **PASS, exit 0 · 0 FAIL · 48 WARNING** (10 WARN của pack này chỉ là
  `id lệch mẫu …_001` vì thư yêu cầu đặt `_011…_020`; 38 WARN cũ của main). Tổng 460 bit sau hợp nhất.
- `python3 tool/validate_images.py` → **0 FAIL, exit 0**; category `reptiles`: 20 bit / 20 ảnh TIER 2,
  trắng TB **82.8%**, trắng-min **78.0% ≥ 75%**.
- `python3 tool/ma_viec_guard.py` → OK (78 mã việc khớp lệnh 4 chỗ);
  `test_ma_viec_guard.py` **14/14**, `test_mv_thu.py` **17/17**, `test_validate_images.py` **OK 9/9**.
- One-off tái kiểm trùng tên/id sau khi sinh pack → **KHÔNG ✓**; pack JSON hợp lệ, đủ 10 bit,
  mỗi bit đúng 3 tầng, `audio_vi: null`, đường dẫn ảnh khớp id.

## CẦN GATEWAY (thợ KHÔNG tự làm)

- Hợp nhất 10 bits vào `assets/data/starter_pack.json` (450 → 460 bits), điền `audio_vi` +
  synth 10 MP3, seed version +1 (v24).
- Cập nhật `AGENT-SYNC.md`, `MAILBOX.md`, `kanban.md` theo quy trình nghiệm thu.

## Trạng thái

- ✅ Đã push đủ pack + 10 ảnh TIER 2 + log. Chờ CI trên PR #142 xanh ⇒ chờ CỔNG nghiệm thu
  (rebase-merge). **Không tự merge**.
