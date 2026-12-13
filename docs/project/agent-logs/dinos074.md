EM NHẬN DINO-074-DINOS20 — nhánh arena/21f2d725-microview

## Phạm vi
PACK-74: Khủng long 10→20 — 10 bit TIER 2 mới (`bio_din_*_011`…`_020`) +
10 ảnh WEBP 1024², realm `biology`, category `dinosaurs` (giữ nguyên).
`audio_vi: null` — CẦN GATEWAY điền + synth MP3.

## Kiểm 3 lớp chống trùng (trước khi nhận)
- Lớp 1: `gh api …/MAILBOX.md?ref=main` → THƯ-74 📬 CHỜ NHẬN, không có ai giữ.
- Lớp 2: `gh pr list --state all --search` → không có PR nào mang
  `DINO-074-DINOS20` (các thư 66–73, 76 đều đã có PR mở → bỏ qua).
- Lớp 3: `git log --oneline --all --grep='DINO-074-DINOS20'` → rỗng.

## Việc cần làm
- [ ] Tạo `assets/data/packs/dinosaurs_extra10.json` — đúng 10 bit mới, 3 tầng
      Intelligence Programs, id `bio_din_<slug>_011`…`_020`, không trùng 10 bit
      cũ (Tyrannosaurus, Triceratops, Stegosaurus, Brachiosaurus, Velociraptor,
      Spinosaurus, Ankylosaurus, Allosaurus, Parasaurolophus, Diplodocus).
- [ ] 10 ảnh WEBP 1024×1024 quality=90 method=6: nền trắng ≥75% (CỨNG) +
      contrast chủ thể ≥1.5:1 (CỨNG — pastel nhạt bị REJECT).
- [ ] `tool/validate_packs.py` PASS + `tool/validate_images.py` 0 FAIL mới.
- [ ] CI nhánh xanh (analyze + test).

## Ghi chú điều phối
- KHÔNG tự merge PR — PR là CỔNG nghiệm thu (owner chốt 2026-12-13).
- CẦN GATEWAY: hợp nhất vào `starter_pack.json`, điền audio + synth 10 MP3,
  seed version +1 (v24).

## Kết quả
_(chờ nội dung + CI)_
