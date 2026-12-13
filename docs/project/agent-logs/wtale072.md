EM NHẬN WTALE-072-WORLDTALE20 — nhánh arena/813d889f-microview (hấp thụ qua cổng)

## THƯ-72 · PACK-72 · Truyện cổ tích thế giới 10 → 20

PR giữ chỗ [#137](https://github.com/Pabhassaracitto/microview/pull/137) → `arena/f249f525-microview`.

- Đối chiếu 10 truyện cũ trong starter. Thêm 10 truyện mới trong `assets/data/packs/world_fairy_tales_extra10.json`, mỗi truyện có tên Việt/Anh và ba tầng thông tin. Giữ `audio_vi: null` cho CỔNG.
- Minh họa 011–017 tạo bằng AI, 018–020 tự vẽ vector. Xuất WebP 1024 × 1024, quality 90, method 6.
- `python3 tool/validate_packs.py`: PASS, 460 bits, 20 truyện thế giới. Mười cảnh báo ID do mẫu cũ yêu cầu `_001`; giữ `_011`…`_020` theo PACK-72.
- `python3 tool/validate_images.py`: 460 ảnh, 0 FAIL. Cả 10 ảnh mới vượt 75% trắng nhưng dưới mức khuyến nghị 90%.
- Đo trên WebP đã giải mã theo `scripts/validate_flashcards.py` (256², nền min RGB ≥ 235, độ chói trung vị chủ thể).

| Số | Nền trắng | Tương phản |
| --- | ---: | ---: |
| 011 | 79.2% | 5.16:1 |
| 012 | 79.3% | 5.60:1 |
| 013 | 79.4% | 7.45:1 |
| 014 | 79.3% | 4.94:1 |
| 015 | 79.9% | 6.10:1 |
| 016 | 79.4% | 10.29:1 |
| 017 | 79.3% | 8.64:1 |
| 018 | 79.4% | 7.72:1 |
| 019 | 79.4% | 5.32:1 |
| 020 | 79.4% | 4.81:1 |
