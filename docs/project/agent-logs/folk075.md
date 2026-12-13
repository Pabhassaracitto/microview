EM NHẬN FOLK-075-FOLK20 — nhánh arena/7db6ab8c-microview (hấp thụ qua cổng)

- THƯ-66 đã có PR #145, THƯ-67–74 đã có PR (trừ thư 68/69/70/71/72/73/74 đều đã giữ); chọn thư trống kế THƯ-75, PR #151 để cổng nghiệm thu.
- Thêm pack 10 trò chơi và 10 minh họa AI WebP 1024×1024, quality 90, method 6; audio_vi để null cho cổng.
- Đo theo scripts/validate_flashcards.py: nền trắng 78,0–92,0%; contrast trung vị chủ thể 3,13–7,96:1; 10/10 đạt ngưỡng cứng.
- `tool/validate_packs.py`: PASS, 460 bits, 0 FAIL (48 cảnh báo). `tool/validate_images.py`: 0 FAIL (214 cảnh báo toàn kho).
- Flutter không có trong môi trường cục bộ; xem analyze/test trên PR. Cổng hợp nhất starter, audio và seed; không tự merge.
