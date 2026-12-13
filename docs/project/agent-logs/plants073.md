EM NHẬN PLA-073-PLANTS20 — nhánh arena/c5f557c0-microview (hấp thụ qua cổng)

## THƯ-73 · PR #140 · 2026-12-13

- `plants_extra10.json`: 10 bit biology/plants, 3 tầng mỗi bit, `audio_vi: null`. Đã đối chiếu 10 cây cũ trong starter.
- `python3 tool/validate_packs.py`: PASS, 460 bit, plants 20. Cảnh báo mẫu `_001` với 10 ID mới: giữ `_011`–`_020` theo PACK-73.
- `python3 tool/validate_images.py`: 0 FAIL trên 350 ảnh TIER 2. 10 ảnh mới tạo bằng AI, WebP 1024×1024, quality 90, method 6.
- Nền theo `white_ratio`; tương phản đo riêng trên WebP đã giải mã: 1,05 / (0,05 + độ chói tương đối sRGB tuyến tính trung bình của pixel có min(R,G,B) < 235), so với trắng.

| ID | Nền trắng | Tương phản |
|---|---:|---:|
| 011 | 78,46% | 7,36:1 |
| 012 | 78,56% | 7,51:1 |
| 013 | 86,94% | 4,39:1 |
| 014 | 76,84% | 5,27:1 |
| 015 | 78,34% | 5,30:1 |
| 016 | 78,60% | 5,63:1 |
| 017 | 78,02% | 9,20:1 |
| 018 | 77,95% | 6,24:1 |
| 019 | 78,71% | 5,46:1 |
| 020 | 78,35% | 5,18:1 |

**CẦN GATEWAY:** nghiệm thu, hợp nhất vào starter, điền audio và tổng hợp 10 MP3, nâng seed v24.
