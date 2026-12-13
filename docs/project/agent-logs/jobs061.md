EM NHẬN JOB-061-PROF20 — nhánh arena/3e3ae823-microview

## Khai báo
- Thư: THƯ-61 / PACK-61 — Nghề nghiệp 10→20.
- Nhánh: `arena/3e3ae823-microview`; khai báo đã push và PR #130 mở về `main`.
- THƯ-60 đã có PR #129 nên nhận thư kế tiếp còn trống theo quy trình chống trùng.

## Hoàn thành
- Tạo `assets/data/packs/jobs_extra10.json` với đúng 10 nghề mới, không trùng 10 id cũ; mỗi bit có ba cấp độ thông tin, `audio_vi: null`, realm `people`, category `jobs`.
- Tạo 10 ảnh WEBP 1024×1024 (`quality=90`, `method=6`) cho các id mới; kiểm đếm sau giải mã WEBP cho thấy 86.5%–91.7% pixel có RGB≥245 mỗi ảnh.
- Chạy `.venv/bin/python tool/validate_packs.py`: sau khi đổi tên trùng lặp thành “Nhà du hành vũ trụ”, không còn FAIL mới; còn 20 cảnh báo đã có sẵn trong dữ liệu main (10 cấp ở hai bit và mẫu id của vietnam_places).

## Nghiệm thu
- 10/10 id duy nhất, 10/10 tên Việt duy nhất, đúng ba chương mỗi bit, audio null.
- 10/10 đường dẫn ảnh tồn tại; 1024×1024 WEBP; nền trắng trên 75%.
