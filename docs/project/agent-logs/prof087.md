EM NHẬN PRO-087-PROF20 — nhánh arena/52f38e0d-microview (hấp thụ qua cổng)

## Khai báo
- THƯ-87 / PACK-87 — bổ sung 10 nghề mới trong realm `people`, category `jobs`.
- Nhánh `arena/52f38e0d-microview`, từ base `d77fd2c1147fa25dbe8c44f604b225bc7190c0eb`.
- Kiểm 3 lớp nhận việc: MAILBOX/AGENT-SYNC đang 📬 trống đợt 9; `gh pr list --search PRO-087` không có kết quả; `git log --all --grep PRO-087` không có commit trước ⇒ NHẬN.

## Kết quả
- Tạo `assets/data/packs/professions_extra10.json`, đúng 10 bits, đủ 9 trường schema, realm/category giữ nguyên, `audio_vi: null`, mỗi bit có đúng 3 levels.
- IDs và đường dẫn ảnh theo đúng dải task yêu cầu `_011`…`_020`.
- Ghi chú validator: `tool/validate_packs.py` hiện chỉ WARN (không FAIL) các id không kết thúc `_001`; vẫn giữ dải `_011`…`_020` theo yêu cầu PACK-87, không đổi spec để né warning.

## Danh sách bits
1. `job_pro_nurse_011` — Y tá (Nurse)
2. `job_pro_mechanic_012` — Thợ sửa xe (Auto Mechanic)
3. `job_pro_baker_013` — Thợ làm bánh (Baker)
4. `job_pro_tailor_014` — Thợ may (Tailor)
5. `job_pro_librarian_015` — Thủ thư (Librarian)
6. `job_pro_scientist_016` — Nhà khoa học (Scientist)
7. `job_pro_musician_017` — Nhạc sĩ (Musician)
8. `job_pro_dancer_018` — Vũ công (Dancer)
9. `job_pro_photographer_019` — Nhiếp ảnh gia (Photographer)
10. `job_pro_gardener_020` — Người làm vườn (Gardener)

## Ảnh TIER 2
- 10/10 WEBP 1024×1024, lưu `assets/tier2/bits/people/jobs/<id>.webp`, encoder Pillow `quality=90, method=6`.
- Tạo một phong cách nhân vật 3D thiếu nhi, toàn thân căn giữa, nền trắng, không watermark/chữ; crop vuông trung tâm và pad trắng để nhân vật chiếm khoảng 60–65% chiều cao.
- Đạo cụ nhận diện theo nghề: y tá (bảng kẹp + nhiệt kế), thợ sửa xe (cờ lê), thợ bánh (khay bánh mì), thợ may (kéo + thước dây), thủ thư (chồng sách), nhà khoa học (ống nghiệm), nhạc sĩ (violin + vĩ), vũ công (tư thế múa), nhiếp ảnh gia (máy ảnh), người làm vườn (bình tưới).

## Kiểm tra trùng
- So với 840 dòng nguồn cũ trên 40 file starter/packs: 10/10 id, 10/10 tên Việt, 30/30 facts không trùng; không có id/name/fact conflict.
- Bộ dữ liệu cũ có 450 id và tên Việt duy nhất; tất cả fact mới là một câu.

## Validation
- `python3 tool/validate_packs.py` — PASS, exit 0, 0 FAIL; 48 WARN tổng cộng (10 WARN mẫu id `_001` cho dải `_011`…`_020` theo spec; 38 cảnh báo sẵn có), 39 INFO về các pack đã được hấp thụ vào starter.
- `python3 tool/validate_images.py` — exit 0, 0 FAIL; có 205 WARN ở toàn repo, nhưng không ảnh mới nào WARN. 10 ảnh mới đều vượt cả ngưỡng nền trắng cứng 75% lẫn ngưỡng mục tiêu 90%.
- `python3 tool/test_ma_viec_guard.py` — 14/14 PASS; `python3 tool/ma_viec_guard.py` — OK (95 mã khớp lệnh 4 chỗ).
- Đo trên ảnh 256×256 theo cùng công thức repo; tất cả ảnh 1024×1024 WEBP:

| ID | Nền trắng | Contrast |
|---|---:|---:|
| `job_pro_nurse_011` | 91.7% | 2.33:1 |
| `job_pro_mechanic_012` | 91.1% | 9.43:1 |
| `job_pro_baker_013` | 91.8% | 2.13:1 |
| `job_pro_tailor_014` | 91.3% | 8.11:1 |
| `job_pro_librarian_015` | 92.2% | 5.56:1 |
| `job_pro_scientist_016` | 91.6% | 2.45:1 |
| `job_pro_musician_017` | 91.4% | 4.86:1 |
| `job_pro_dancer_018` | 93.0% | 2.47:1 |
| `job_pro_photographer_019` | 92.1% | 7.52:1 |
| `job_pro_gardener_020` | 90.9% | 5.28:1 |

## CẦN GATEWAY (thợ KHÔNG tự làm)
- Hợp nhất 10 bits vào `assets/data/starter_pack.json`, điền `audio_vi`, synth 10 MP3 và tăng seed version +1.
- Không cần thêm RealmInfo/nhãn category (realm `people` + category `jobs` đã có).
