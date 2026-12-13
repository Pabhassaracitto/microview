EM NHẬN EURO-067-EUROPE20 — nhánh arena/6b5d1622-microview (hấp thụ qua cổng)

# EURO-067-EUROPE20 — Quốc gia châu Âu 10→20

## Phạm vi

- Thêm `assets/data/packs/europe_countries_extra10.json` với đúng 10 quốc gia mới: Phần Lan, Đan Mạch, Ireland, Bỉ, Séc, Croatia, Na Uy, Ba Lan, Hungary và Áo. Không lặp 10 quốc gia trong pack hiện có.
- ID theo đúng dải được giao: `geo_eur_<slug>_011`…`_020`; realm/category giữ nguyên `geography/europe_countries`; `audio_vi: null`; mỗi bit có ba tầng facts.
- Thêm 10 WEBP 1024×1024, quality 90 / method 6. 4 ảnh là mô hình kiến trúc studio; 6 ảnh còn lại là minh họa vector riêng, cùng nền trắng và nét đậm để giữ tương phản.
- Chỉ dùng file log này, pack mới và 10 ảnh mới cho phần nội dung; các thay đổi MAILBOX, AGENT-SYNC, kanban là cập nhật giữ chỗ do `tool/mv_thu.py` thực hiện.

## Audit ảnh

Đo nền trắng bằng quy tắc validator (RGB ≥235 trên mẫu 256×256); contrast là tỷ lệ WCAG giữa trắng và median luminance các pixel chủ thể (min RGB <235).

| ID | Quốc gia | Nền trắng | Contrast |
|---|---|---:|---:|
| `geo_eur_finland_011` | Phần Lan | 93.2% | 6.87:1 |
| `geo_eur_denmark_012` | Đan Mạch | 86.4% | 5.73:1 |
| `geo_eur_ireland_013` | Ireland | 91.0% | 4.58:1 |
| `geo_eur_belgium_014` | Bỉ | 89.4% | 2.55:1 |
| `geo_eur_czechia_015` | Séc | 88.6% | 2.46:1 |
| `geo_eur_croatia_016` | Croatia | 87.6% | 3.10:1 |
| `geo_eur_norway_017` | Na Uy | 82.6% | 12.56:1 |
| `geo_eur_poland_018` | Ba Lan | 83.6% | 5.64:1 |
| `geo_eur_hungary_019` | Hungary | 82.0% | 3.21:1 |
| `geo_eur_austria_020` | Áo | 83.8% | 4.44:1 |

Tất cả 10 ảnh vượt ngưỡng cứng nền trắng ≥75% và contrast ≥1.5:1; nhỏ nhất lần lượt 82.0% và 2.46:1.

## Kiểm tra

- `.venv/bin/python tool/validate_packs.py` — PASS, 0 FAIL; category `europe_countries` có 20 bits sau khi tính pack mới.
- `.venv/bin/python tool/validate_images.py` — exit 0, 0 FAIL; các cảnh báo dưới mức khuyến nghị 90% là advisory, không ảnh mới nào dưới 75%.
- `python3 tool/test_mv_thu.py` — 17/17 PASS.
- `python3 tool/test_ma_viec_guard.py` — 14/14 PASS.
- Đã kiểm tra ID pack mới không trùng starter hoặc các pack hiện có; 10 ảnh đều mở được, đúng kích thước và đúng định dạng.
- Chạy thử thêm `validate_packs.py --strict`: chế độ strict toàn repo báo các bản sao hấp thụ cũ giữa starter và nhiều pack khác; đó là dữ liệu nền đã có, không nằm trong pack mới. Các cảnh báo mẫu ID `_001` không áp dụng cho dải `_011`…`_020` được yêu cầu.

## Trạng thái

Đã nhận và triển khai thư 67; PR #144 đã mở tới nhánh cổng `arena/f249f525-microview` để nghiệm thu. CI đang chạy; không tự merge.
