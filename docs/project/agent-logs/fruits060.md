EM NHẬN FOOD-060-FRUITS20 — nhánh arena/e2bc0397-microview

## Phạm vi
PACK-60: 10 thẻ trái cây mới + 10 ảnh TIER 2.

## Kiểm tra giữ chỗ
- Remote main: THƯ-60 chờ nhận; không có PR mở hoặc commit trùng mã.
- CẦN GATEWAY: hợp nhất starter, audio và tăng seed version.

## Hoàn tất PACK-60
- Tạo `fruits_vietnam_extra10.json`: đúng 10 id mới, không trùng 10 trái cây cũ; 3 tầng kiến thức/thẻ; audio_vi null.
- 10 ảnh minh họa do AI tạo riêng từng quả; RGB 1024×1024 WEBP quality=90, method=6; pad trắng scale 0.80 trước khi xuất cuối.
- Nền trắng đo trên file WEBP cuối: chôm chôm 97.61%, mít 81.34%, bưởi 82.19%, khế 79.61%, chanh dây 84.96%, thanh long 84.42%, na 82.26%, hồng xiêm 84.40%, hồng 92.99%, mãng cầu Xiêm 82.47%.
- `tool/validate_packs.py`: PASS, 430 bits unique, 0 FAIL (29 WARNING).
- `tool/validate_images.py`: 430 ảnh, 0 FAIL (195 WARNING; ngưỡng cảnh báo 90%, ngưỡng cứng 75%).
- `tool/test_ma_viec_guard.py`: 14/14 PASS; `ma_viec_guard.py`: OK.
- Flutter SDK không có cục bộ; analyze/test xác nhận bằng GitHub Actions trên PR.
- CẦN GATEWAY: hợp nhất 10 bits vào starter, điền audio_vi + synth MP3, tăng seed version; không sửa các file nam châm.
