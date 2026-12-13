EM NHẬN CUL-054-FOLKGAMES — nhánh arena/911ff464-microview

# THƯ-54 — Trò chơi dân gian Việt Nam

- Tạo `assets/data/packs/folk_games_10.json`: 10 bit mới `culture/folk_games`, mỗi bit có 3 facts và `audio_vi: null`.
- Tạo 10 ảnh minh họa AI TIER 2, WebP 1024×1024, quality 90, method 6. Mô tả luật trò chơi chỉ là một biến thể; nhiều trò có cách chơi khác nhau theo địa phương.
- Kiểm tra bằng Python với Pillow trong môi trường ảo:
  - `python tool/validate_packs.py`: PASS, exit 0, 0 FAIL, 2 WARNING trên toàn kho.
  - `python tool/validate_images.py`: PASS, exit 0; folk_games 10 ảnh, trắng trung bình 92,9%, thấp nhất 88,2%, 0 FAIL (1 cảnh báo dưới 90%).
- Chưa chạy Flutter analyze/test: môi trường không có Flutter SDK.
- Gateway cần hợp nhất pack, tạo audio và đăng ký realm/category mới; pack chưa xuất hiện trong ứng dụng cho đến khi tích hợp.
