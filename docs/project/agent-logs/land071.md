EM NHẬN LMK-071-LANDMARK20 — nhánh arena/840690ab-microview (hấp thụ qua cổng)

- Cơ sở: `364c9fd` (cổng `arena/f249f525-microview`, main tương ứng) — trạng thái khi bắt đầu: PR chưa có cho `LMK-071-LANDMARK20` (đã kiểm 3 lớp: mailbox cổng + `gh pr list --state all` + `git log --all --grep`), THƯ-70 (REP-070) và THƯ-72 (WTALE-072) đã có PR mở nên không nhận trùng; thư 📬 cổ nhất còn TRỐNG THẬT là THƯ-71.
- Phạm vi theo PACK-71: pack `assets/data/packs/landmarks_extra10.json` + 10 ảnh TIER 2 + log này. KHÔNG sửa starter_pack / điều phối / lib / tool / PRD.
- Không tự merge PR: PR chỉ để CỔNG nghiệm thu (đợt 8 — luật owner).

## Kết quả

- **Pack** `assets/data/packs/landmarks_extra10.json` — đúng 10 bit mới:
  `geo_land_mount_fuji_011` Núi Phú Sĩ · `geo_land_st_basil_012` Nhà thờ Thánh Vasily ·
  `geo_land_angkor_wat_013` Đền Angkor Wat · `geo_land_berlin_wall_014` Bức tường Berlin ·
  `geo_land_sydney_opera_015` Nhà hát Opera Sydney · `geo_land_christ_redeemer_016` Tượng Chúa Kitô Cứu Thế ·
  `geo_land_burj_khalifa_017` Tháp Burj Khalifa · `geo_land_tower_bridge_018` Cầu Tháp Luân Đôn ·
  `geo_land_petra_019` Thành phố cổ Petra · `geo_land_machu_picchu_020` Khu di tích Machu Picchu.
  Không trùng 10 bit cũ (Eiffel/Pisa/Vạn Lý/Nhân Sư/Giza/Taj Mahal/Golden Gate/Big Ben/Colosseum/Nữ thần Tự do);
  `audio_vi: null` (cổng điền + synth); facts đủ 3 tầng (1 nhìn thấy được · 2 sự thật thú vị · 3 đào sâu).
- **Ảnh** 10/10 `assets/tier2/bits/geography/landmarks/<id>.webp` — 1024×1024, WebP q90 method 6:
  nền trắng **83.2–91.1%** (ngưỡng cứng 75%), contrast chủ thể **4.31–10.18:1** (ngưỡng cứng 1.5),
  đo bằng đúng công thức `scripts/validate_flashcards.py` (median luminance vùng không-trắng).
- **Validate cục bộ:** `tool/validate_packs.py` = PASS (460 dòng, **0 FAIL**);
  `tool/validate_images.py` = **0 FAIL** (86 WARNING toàn nền trắng <90% — toàn repo, không REJECT);
  `tool/ma_viec_guard.py` = 78 mã OK; self-test `ma_viec_guard` 14/14 · `mv_thu` 17/17 · `validate_images` 9/9.
- **Không đụng** starter_pack / điều phối / lib / tool / PRD / log thợ khác — đúng phạm vi PACK-71.
- **CẦN GATEWAY:** hợp nhất 10 bits vào `starter_pack.json`, điền `audio_vi` + synth 10 MP3, seed version +1 (v24).
- **PR #146** mở vào `arena/f249f525-microview` — KHÔNG tự merge (luật đợt 8: PR là CỔNG nghiệm thu).

## Ghi chú kỹ thuật (tái lập được)

- 9 ảnh sinh từ model ảnh ("soft 3D plush, viền đậm"), 1 ảnh (Machu Picchu) vẽ vector cùng tông
  vì hạn mức 10 ảnh model/lượt đã chạm. Cả 10 ảnh đều qua cùng một bước hậu kỳ:
  ép nền trắng thuần (ngưỡng ≥235–244), crop sát chủ thể, scale để **diện tích mực ≈16% khung**
  (trần cao 74% / rộng 78%), dán giữa canvas 1024² trắng, lưu WebP q90 method 6.
- Lệnh đo lại (chạy từ repo root) in đúng bảng số trong log này — xem mục Kết quả.

## CI & tranh chấp cổng (2026-12-13)

- Lần push đầu (base `364c9fd`) CI đỏ ở guard [6]: cổng bị **force-rewind** sang `d77fd2c`
  (đợt 9) trong lúc PR mở ⇒ diff PR kéo theo `docs/project/agent-logs/sea066.md` (log của
  thợ `arena/64180a0b-microview`, commit `c017187` bị bỏ khỏi cổng nhưng còn trong nhánh tôi)
  ⇒ báo lệch nhánh. Cùng lỗi này làm đỏ PR #137/#138/#140/#141/#144 — lỗi hạ tầng, không phải nội dung.
- Khắc phục: `git fetch origin '+refs/heads/*:refs/remotes/origin/*'` (refspec sandbox chỉ theo
  `main` + nhánh mình nên gate local cũ), rồi `git rebase --onto origin/arena/f249f525-microview
  <commit SEA-066>` — bỏ hẳn commit không thuộc việc mình. Force-with-lease CHỈ trên nhánh mình.
- Kết quả: guard 95 mã OK (cả mode PR logs lẫn fallback) · CI **analyze PASS 1m10s + test PASS 57s**
  trên head `26830fe` (run 49107253330). PR #146 vẫn để **CỔNG** nghiệm thu — không tự merge.
