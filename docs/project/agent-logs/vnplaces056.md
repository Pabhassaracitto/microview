EM NHẬN GEO-056-VNPLACES — nhánh arena/9e90a2b0-microview

## Bàn giao
- Pack `assets/data/packs/vietnam_places_10.json`: 10 bit, 3 tầng, audio_vi null.
- 10 minh họa AI WEBP 1024×1024, quality 90/method 6, tại `assets/tier2/bits/geography/vietnam_places/`. Minh họa có thể sai chi tiết kiến trúc so với công trình thật; cần người duyệt đối chiếu trước khi phát hành, đặc biệt Ngọ Môn, Tháp Rùa và Chùa Cầu.
- Không sửa starter pack, nhãn category, seed hay audio: dành cho gateway.

## Kiểm tra
- `python3 tool/validate_packs.py`: PASS, 0 FAIL, 11 WARNING. Trong đó 9 cảnh báo ID do thư yêu cầu hậu tố tuần tự 002–010, trong khi validator hiện đòi hậu tố 001.
- `python3 tool/validate_images.py`: PASS, 0 FAIL; category mới trắng tối thiểu 76,5%, 10/10 ảnh đạt ngưỡng 75%. Một số ảnh cảnh báo dưới 90%.
- Chưa chạy Flutter analyze/test: môi trường không có Flutter/Dart; CI chưa được xác nhận.
- Đã tìm `GEO-056-VNPLACES` và `Địa danh Việt Nam` trên Notion nhưng không tìm thấy trang tương ứng; dùng yêu cầu trong `docs/project/TASK-PACKS.md` của repository.
