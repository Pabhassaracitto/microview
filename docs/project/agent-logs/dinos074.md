EM NHẬN DINO-074-DINOS20 — nhánh arena/21f2d725-microview (hấp thụ qua cổng)

## Phạm vi
PACK-74: Khủng long 10→20 — 10 bit TIER 2 mới (`bio_din_*_011`…`_020`) +
10 ảnh WEBP 1024², realm `biology`, category `dinosaurs` (giữ nguyên).
`audio_vi: null` — CẦN GATEWAY điền + synth MP3.

## Kiểm 3 lớp chống trùng (trước khi nhận)
- Lớp 1: `gh api …/MAILBOX.md?ref=main` → THƯ-74 📬 CHỜ NHẬN, không ai giữ.
- Lớp 2: `gh pr list --state all --search` → **không** có PR nào mang
  `DINO-074-DINOS20`. Các thư 66, 67, 68, 69, 70, 71, 72, 73, 76 đều đã có
  PR mở (139/144/138/143/142/146/137/140/141) ⇒ bỏ qua, chọn thư kế.
- Lớp 3: `git log --oneline --all --grep='DINO-074-DINOS20'` → rỗng.

## Đã làm
1. `assets/data/packs/dinosaurs_extra10.json` — đúng 10 bit mới, 3 tầng
   Intelligence Programs mỗi bit, `audio_vi: null`, id `bio_din_<slug>_011…020`:
   Pteranodon · Styracosaurus · Iguanodon · Mosasaurus · Plesiosaurus ·
   Gallimimus · Protoceratops · Dilophosaurus · Troodon · Therizinosaurus.
   Không trùng 10 bit cũ (Tyrannosaurus, Triceratops, Stegosaurus,
   Brachiosaurus, Velociraptor, Spinosaurus, Ankylosaurus, Allosaurus,
   Parasaurolophus, Diplodocus).
2. 10/10 ảnh TIER 2 — 1024×1024 WEBP quality=90 method=6, chuẩn hóa
   chủ thể ~44–61% chiều cao khung, pad trắng đều 4 phía.
   ```text
   id                          nền trắng  contrast  cao chủ thể
   bio_din_pteranodon_011        81.4%     12.83:1     54.7%
   bio_din_styracosaurus_012     84.3%     10.63:1     48.4%
   bio_din_iguanodon_013         82.2%     11.70:1     57.0%
   bio_din_mosasaurus_014        83.4%      6.65:1     53.1%
   bio_din_plesiosaurus_015      88.7%      6.39:1     44.1%
   bio_din_gallimimus_016        88.8%      4.41:1     60.2%
   bio_din_protoceratops_017     79.1%     11.17:1     52.0%
   bio_din_dilophosaurus_018     87.4%      9.89:1     60.9%
   bio_din_troodon_019           86.9%     11.05:1     60.2%
   bio_din_therizinosaurus_020   87.6%      7.97:1     60.9%
   ```
   Đo bằng PIL (one-off, cùng công thức `scripts/validate_flashcards.py`:
   trắng = `min(r,g,b) ≥ 235` trên mẫu 256²; contrast = `1.05/(median_L+0.05)`
   trên pixel chủ thể `min < 215`). **Tất cả ≥75% trắng và ≥1.5:1 contrast.**
3. Ảnh Mosasaurus render lại lần 2 dạng cuộn C (lần 1 bị bè ngang, cao chủ
   thể 34.4% — dưới sàn 40% cho chủ thể bè ngang nên bị loại, không đưa vào
   pack). Bản cuộn C: cao 53.1%, trắng 83.4%, contrast 6.65:1 — đạt.

## Kiểm tra cục bộ (đủ 10 ảnh)
- `tool/validate_packs.py` → **PASS, 0 FAIL** (460 dòng quét, 48 WARNING — trong
  đó 10 WARNING id `_011…_020` là **mẫu chung của mọi pack extra10**, regex
  `_001` là mẫu đời đầu, không phải lỗi riêng của pack này).
- `tool/validate_images.py` → **0 FAIL**; category `dinosaurs` 20 bit / 20 ảnh
  TIER 2, nền trắng TB 85.2% — min 79.1% (cả 10 ảnh mới đều > 75% ngưỡng cứng).
- `scripts/validate_flashcards.py` → 0 FAIL (chỉ chấm 450 bit starter — pack
  chưa hợp nhất theo đúng luật "cổng hợp nhất").
- `tool/ma_viec_guard.py` → OK (78 mã việc khớp lệnh 4 chỗ);
  `tool/test_mv_thu.py` → 17/17 PASS; `tool/test_validate_images.py` → 9/9 OK.
- Đo contrast bằng PIL đúng công thức validator: **10/10 ảnh ≥ 4.41:1**
  (ngưỡng CỨNG 1.5:1) — không có ảnh pastel nhạt như 5 nạn nhân đợt 7.

## CẦN GATEWAY
- Hợp nhất 10 bit vào `assets/data/starter_pack.json`, điền `audio_vi` +
  synth 10 MP3 piper, `starter_pack_version` +1 → **v24 / 560 bits**
  (cùng đợt 8 với 10 pack khác).

## Trạng thái
- ✅ ĐỦ 10/10 bit + 10/10 ảnh — mọi validator cục bộ PASS, 0 FAIL.
- **PR #147** (`arena/21f2d725-microview` → `arena/f249f525-microview`) là CỔNG
  nghiệm thu — thợ **KHÔNG tự merge** (luật owner 2026-12-13).
