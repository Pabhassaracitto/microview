EM NHẬN NAT-058-WEATHER20 — nhánh arena/fff8dea7-microview

# NAT-058-WEATHER20 — PACK-58: Thời tiết & bầu trời 10→20

- Trạng thái: ✅ nội dung pack + ảnh hoàn tất; CI `analyze` và `test` xanh trên commit `83954b5` (run [48849080457](https://github.com/Pabhassaracitto/microview/actions/runs/48849080457)); PR [#119](https://github.com/Pabhassaracitto/microview/pull/119) chờ cổng nghiệm thu.
- Kiểm nhận THƯ-58: MAILBOX từ `main` còn 📬; `gh pr list --state open --search 'NAT-058-WEATHER20'` rỗng và `git log --all --grep='NAT-058-WEATHER20'` rỗng trước khai báo. PR khai báo sớm #119 đã được mở vào `arena/f249f525-microview`.
- 10 bit weather cũ được giữ nguyên: Mưa rào, Tuyết trắng, Sấm và chớp, Đám mây, Gió, Sương mù, Cơn bão, Nhật thực, Sao băng, Dải Ngân Hà.

## 10 bit mới

`assets/data/packs/weather_extra10.json` — realm `nature`, category `weather`; đủ 3 tầng facts/bit, `audio_vi: null`, ảnh TIER 2 theo đúng đường dẫn. Đã quét 630 bản ghi hiện có: không trùng ID hoặc `name_vi`.

| ID | Tên tiếng Việt | Ảnh WebP · nền trắng |
|---|---|---:|
| `nat_wea_hail_001` | Mưa đá lộp bộp | 83.9% |
| `nat_wea_drizzle_001` | Mưa phùn li ti | 90.2% |
| `nat_wea_heatwave_001` | Đợt nắng nóng | 91.0% |
| `nat_wea_dew_001` | Giọt sương buổi sớm | 79.4% |
| `nat_wea_hoarfrost_001` | Sương muối phủ cành | 85.8% |
| `nat_wea_aurora_001` | Cực quang phương Bắc | 90.3% |
| `nat_wea_solar_halo_001` | Quầng sáng Mặt Trời | 89.99% |
| `nat_wea_tornado_001` | Lốc xoáy hình phễu | 88.5% |
| `nat_wea_monsoon_001` | Gió mùa mùa hè | 86.2% |
| `nat_wea_sunset_glow_001` | Ráng chiều đỏ rực | 89.1% |

## Kiểm tra

- `python3 -m json.tool assets/data/packs/weather_extra10.json` — PASS; 10 ID/tên duy nhất, mỗi bit có level 1–3 và audio null.
- `./.venv/bin/python tool/validate_packs.py` — PASS, 0 FAIL; 360 bit duy nhất sau khi nhận diện các pack đã hấp thụ, gồm 10 bit weather mới.
- `./.venv/bin/python tool/validate_images.py` — PASS, 0 FAIL/REJECT; cả 10 ảnh là WebP 1024×1024, quality 90/method 6, nền trắng thấp nhất 79.4% (ngưỡng cứng 75%). Validator toàn repo có 148 WARNING tư vấn dưới 90%, không có ảnh bị loại.
- Đã kiểm tra thủ công minh họa: nét vector thân thiện trẻ nhỏ, nền trắng, không chữ/watermark; 10 PNG tạm đã được chuyển sang WebP và sẽ không đưa vào Git.
- Commit khai báo: `962da03` — `NAT-058-WEATHER20: khai báo + khung log`.

## Phạm vi gateway

Chỉ thêm pack JSON, 10 WebP và log này. Không sửa `starter_pack.json`, audio, seed/version, `pubspec`, `lib/`, workflow, bảng điều phối hay kanban. Cổng cần hợp nhất 10 bit, điền `audio_vi` + synth 10 MP3 và bump seed version khi nghiệm thu.
