EM NHẬN SPACE-069-SPACE20 — nhánh arena/198b3489-microview (hấp thụ qua cổng)

# SPACE-069-SPACE20 — Agent log

- Nhận từ hòm thư nội bộ `docs/project/MAILBOX.md` — **THƯ-69** (đợt 8, xuất
  2026-12-13, main @ `240442b` = 450 bits / v23); prompt PACK-69 trong
  `docs/project/TASK-PACKS.md:2945`.
- Kiểm 3 lớp chống trùng (trước khi nhận):
  - Lớp 1: `gh api repos/Pabhassaracitto/microview/contents/docs/project/MAILBOX.md?ref=main`
    → THƯ-69 = 📬 CHỜ NHẬN; AGENT-SYNC cùng lúc = 📬 trống.
  - Lớp 2: `gh pr list --state open --search 'SPACE-069-SPACE20'` → rỗng.
  - Lớp 3: `git log --oneline --all --grep='SPACE-069-SPACE20'` → rỗng.
  - ⇒ NHẬN (chưa ai giữ).
- Giữ chỗ: PUSH nhánh này + mở PR sớm (PR = chứng nhận công khai; nhánh
  `arena/198b3489-microview` là nhánh Arena của session — không cắt nhánh mới).
- **KHÔNG tự merge PR** — luật mới của đợt 8: PR là CỔNG nghiệm thu, cổng
  hấp thụ bằng rebase-merge. Thợ chỉ push + mở PR + báo cáo log.

## Nội dung (PACK-69)

Mở rộng mục **Vũ trụ & không gian** từ 10 → 20 bits (trọn bộ Doman):
- Pack mới `assets/data/packs/space_extra10.json` — ĐÚNG 10 bits mới,
  realm `science`, category `space`, `audio_vi: null` (cổng synth),
  `created_at: 2026-12-13T00:00:00Z`.
- 10 bit cũ (giữ nguyên, KHÔNG trùng): Hệ Mặt Trời, Sao Hỏa, Sao Thổ,
  Sao chổi Halley, Thiên hà Andromeda, Vệ tinh nhân tạo, Tàu vũ trụ Apollo 11,
  Trạm không gian ISS, Vành đai tiểu hành tinh, Phi hành gia.
- 10 bit mới (id đánh số `_011`…`_020` theo luật thư; slug tiếng Việt không dấu,
  ngắn — theo mẫu hiện có của pack):

  | id | name_vi | name_en |
  |---|---|---|
  | `sci_spa_trai_dat_011` | Quả địa cầu Trái Đất | Earth Globe |
  | `sci_spa_mat_trang_012` | Mặt Trăng tròn đầy | Full Moon |
  | `sci_spa_sao_kim_013` | Sao Kim | Venus |
  | `sci_spa_sao_thuy_014` | Sao Thủy | Mercury |
  | `sci_spa_sao_hai_vuong_015` | Sao Hải Vương | Neptune |
  | `sci_spa_sao_moc_016` | Sao Mộc | Jupiter |
  | `sci_spa_tinh_van_orion_017` | Tinh vân Orion | Orion Nebula |
  | `sci_spa_sao_bang_018` | Sao băng vụt sáng | Meteor Shower |
  | `sci_spa_nha_du_hanh_vu_tru_019` | Bộ đồ du hành vũ trụ | Space Suit |
  | `sci_spa_kinh_thien_van_020` | Kính thiên văn | Telescope |

- `image: "assets/tier2/bits/science/space/<id>.webp"`, 1024×1024 WEBP
  `quality=90, method=6`, nền trắng + contrast chủ thể đạt ngưỡng CỨNG.

### 4 ca trùng `name_vi` đã xử lý (validator bắt trước khi push)
`validate_packs.py` FAIL 4 dòng vì tên đụng bit khác id đã có trên main — đổi
tên cho đủ dài ĐẶC TRƯNG (đúng quy tắc 'Ý' → 'Nước Ý'):

| Bit mới | Đụng với | Tên chốt |
|---|---|---|
| `sci_spa_trai_dat_011` | `sci_con_earth_001` (science/concepts) | **Quả địa cầu Trái Đất** — Earth Globe (mô hình, khác "Trái Đất" thiên thể) |
| `sci_spa_mat_trang_012` | `sci_con_moon_001` (science/concepts) | **Mặt Trăng tròn đầy** — Full Moon (đêm rằm) |
| `sci_spa_sao_bang_018` | `nat_wea_shooting_star_001` (nature/weather) | **Sao băng vụt sáng** — Meteor Shower |
| `sci_spa_nha_du_hanh_vu_tru_019` | `job_pro_astronaut_001` (people/jobs) | **Bộ đồ du hành vũ trụ** — Space Suit (bộ áo, khác nghề) |

Kèm theo: tầng 1 (mô tả nhìn thấy được) của 4 bit này viết lại cho khớp ảnh
thật — không lặp mô tả của bit cũ.

## Kết quả đo (đúng công thức CI)

| # | File ảnh | Ảnh | Nền trắng | Contrast |
|---|---|---|---|---|
| 011 | `sci_spa_trai_dat_011.webp` | 1024×1024 | 85.5% | 4.16:1 |
| 012 | `sci_spa_mat_trang_012.webp` | 1024×1024 | 85.5% | 2.59:1 |
| 013 | `sci_spa_sao_kim_013.webp` | 1024×1024 | 85.6% | 2.61:1 |
| 014 | `sci_spa_sao_thuy_014.webp` | 1024×1024 | 85.5% | 5.36:1 |
| 015 | `sci_spa_sao_hai_vuong_015.webp` | 1024×1024 | 85.6% | 4.09:1 |
| 016 | `sci_spa_sao_moc_016.webp` | 1024×1024 | 85.5% | 2.84:1 |
| 017 | `sci_spa_tinh_van_orion_017.webp` | 1024×1024 | 85.5% | 6.99:1 |
| 018 | `sci_spa_sao_bang_018.webp` | 1024×1024 | 85.4% | 2.90:1 |
| 019 | `sci_spa_nha_du_hanh_vu_tru_019.webp` | 1024×1024 | 85.6% | 2.69:1 |
| 020 | `sci_spa_kinh_thien_van_020.webp` | 1024×1024 | 85.5% | 8.78:1 |

- Đo bằng `scripts/validate_flashcards.py` (resize 256², `min(r,g,b) ≥ 235`;
  contrast `1.05/(median luminance + 0.05)`) — cùng cách `tool/validate_images.py`.
- Minh bạch: nền trắng 85.5% là **chủ đích thiết kế** (dưới ngưỡng WARNING 90%
  của AC-03, trên ngưỡng CỨNG 75%) để chủ thể to, rõ — đúng cảnh báo "cân nhắc
  chèn viền trắng" của PACK-69 khi thu nhỏ ảnh; contrast vượt xa ngưỡng cứng
  1.5:1 (thấp nhất 2.59:1).
- Ảnh sinh bằng prompt tả chủ thể + nền trắng trơn, KHÔNG logo/nhãn hiệu/chữ;
  sau đó chuẩn hoá: crop sát chủ thể, canh giữa khung 1024², nền trắng hoá
  ≥85%, hạ sáng pixel chủ thể để nâng contrast, lưu WEBP `quality=90, method=6`.

## Log tiến độ

| Mốc | Trạng thái |
|---|---|
| Khai báo + giữ chỗ (push nhánh + PR) | ✅ đã push (41676ac) |
| 10/10 ảnh TIER 2 | ✅ 0 REJECT (`validate_images.py` · contrast 2.59–8.78) |
| Pack JSON + validator | ✅ `validate_packs.py` FAIL 0 · `validate_flashcards.py` FAIL 0 |
| PR | [#143](https://github.com/Pabhassaracitto/microview/pull/143) → `main` |
| CI xanh | ✅ analyze + test PASS (run 49106375832) |
| Nghiệm thu | ⏳ CHỜ CỔNG — **thợ KHÔNG tự merge** (luật đợt 8) |

## Bàn giao cho CỔNG (phần CẦN GATEWAY — thợ không làm)

- Hợp nhất 10 bits `sci_spa_*_011…020` vào `assets/data/starter_pack.json`.
- Điền `audio_vi = assets/audio/bits/<id>.mp3` + synth 10 MP3 giọng Việt.
- Seed version +1 → **v24 · 560 bits** khi hấp thụ đủ 11 pack đợt 8.
- Xoá/giữ file log này tuỳ cổng; nhánh `arena/198b3489-microview` KHÔNG
  force-push sau mốc CI xanh (37db979).
