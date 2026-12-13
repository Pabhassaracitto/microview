EM NHẬN SPACE-069-SPACE20 — nhánh arena/198b3489-microview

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
  | `sci_spa_trai_dat_011` | Trái Đất | Earth |
  | `sci_spa_mat_trang_012` | Mặt Trăng | Moon |
  | `sci_spa_sao_kim_013` | Sao Kim | Venus |
  | `sci_spa_sao_thuy_014` | Sao Thủy | Mercury |
  | `sci_spa_sao_hai_vuong_015` | Sao Hải Vương | Neptune |
  | `sci_spa_sao_moc_016` | Sao Mộc | Jupiter |
  | `sci_spa_tinh_van_orion_017` | Tinh vân Orion | Orion Nebula |
  | `sci_spa_sao_bang_018` | Sao băng | Shooting Star |
  | `sci_spa_nha_du_hanh_vu_tru_019` | Nhà du hành vũ trụ | Cosmonaut |
  | `sci_spa_kinh_thien_van_020` | Kính thiên văn | Telescope |

- `image: "assets/tier2/bits/science/space/<id>.webp"`, 1024×1024 WEBP
  `quality=90, method=6`, nền trắng + contrast chủ thể đạt ngưỡng CỨNG.

## Log tiến độ

| Mốc | Trạng thái |
|---|---|
| Khai báo + giữ chỗ (push nhánh + PR) | 🟡 đã push |
| 10/10 ảnh TIER 2 | ⏳ đang làm |
| Pack JSON + validator | ⏳ đang làm |
| CI xanh | ⏳ chờ |
