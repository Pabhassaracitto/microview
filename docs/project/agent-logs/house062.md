EM NHẬN HOM-062-HOUSE20 — nhánh arena/99e893e5-microview

# HOM-062-HOUSE20 — Agent log

- Nhận từ hòm thư nội bộ `docs/project/MAILBOX.md` — **THƯ-62** (đợt 7, xuất
  2026-12-13); prompt PACK-62 trong `docs/project/TASK-PACKS.md`.
- Kiểm 3 lớp chống trùng (trước khi nhận):
  - Lớp 1: `gh api repos/Pabhassaracitto/microview/contents/docs/project/MAILBOX.md?ref=main`
    → THƯ-62 = 📬 CHỜ NHẬN.
  - Lớp 2: `gh pr list --state open --search 'HOM-062-HOUSE20'` → rỗng.
  - Lớp 3: `git log --oneline --all --grep='HOM-062-HOUSE20'` → rỗng.
  - `AGENT-SYNC.md`: 📬 trống — chưa ai nhận → NHẬN.
- Giữ chỗ: `python3 tool/mv_thu.py MV62 --nhanh arena/99e893e5-microview`
  (sửa MAILBOX + AGENT-SYNC + kanban, 2026-12-13).
- PR khai báo sớm: [#131](https://github.com/Pabhassaracitto/microview/pull/131)
  vào `main` (push 256e97d).

## Nội dung (PACK-62)

Mở rộng mục **Đồ dùng trong nhà** từ 10 → 20 bits (trọn bộ Doman):
- Pack mới `assets/data/packs/household_extra10.json` — 10 bits mới,
  realm `home`, category `household`, `audio_vi: null` (cổng synth),
  `created_at: 2026-12-13T00:00:00Z`.
- 10 bit cũ giữ nguyên: Bàn ăn, Ghế ngồi, Giường ngủ, Tủ lạnh, Máy giặt,
  Cây đèn, Quạt điện, Chiếc gương, Tủ quần áo, Bàn chải đánh răng.
- 10 bit mới (slug tiếng Việt không dấu, theo mẫu hiện có):

  | id | name_vi | name_en |
  |---|---|---|
  | `hom_hou_ghe_sofa_001` | Ghế sofa | Sofa |
  | `hom_hou_cau_thang_001` | Cầu thang | Staircase |
  | `hom_hou_cua_so_001` | Cửa sổ | Window |
  | `hom_hou_may_hut_bui_001` | Máy hút bụi | Vacuum Cleaner |
  | `hom_hou_noi_com_dien_001` | Nồi cơm điện | Rice Cooker |
  | `hom_hou_ban_la_001` | Bàn là quần áo | Ironing Board |
  | `hom_hou_may_dieu_hoa_001` | Máy điều hòa | Air Conditioner |
  | `hom_hou_chiec_chan_001` | Chiếc chăn | Blanket |
  | `hom_hou_cai_tivi_001` | Cái tivi | Television |
  | `hom_hou_dien_thoai_001` | Điện thoại | Telephone |

  Mỗi bit 3 tầng facts: [1] mô tả nhìn thấy được · [2] sự thật thú vị ·
  [3] đào sâu. Tên `name_vi` đủ dài đặc trưng (không tên 1 âm tiết).

- Ảnh TIER 2: 10/10 webp 1024×1024 `quality=90, method=6`, nền trắng
  thuần, chủ thể ~60-65% khung, tại
  `assets/tier2/bits/home/household/<id>.webp`. Đo lại sau khi ghi:

  | id | nền trắng | KB |
  |---|---|---:|
  | ghe_sofa | 84.6% | 34 |
  | cau_thang | 91.1% | 15 |
  | cua_so | 85.2% | 15 |
  | may_hut_bui | 93.8% | 22 |
  | noi_com_dien | 93.5% | 14 |
  | ban_la | 93.4% | 18 |
  | may_dieu_hoa | 92.6% | 14 |
  | chiec_chan | 86.1% | 24 |
  | cai_tivi | 86.0% | 30 |
  | dien_thoai | 87.8% | 15 |

  Tất cả ≥75% (ngưỡng cứng CI), xử lý pad trắng `scale 0.80` trên canvas
  trắng 1024².

## Kiểm cục bộ

- `python3 tool/validate_packs.py` → **PASS — FAIL 0**, 430 bit sau hợp nhất,
  `household 20`; WARNING/INFO có sẵn từ trước.
- `python3 tool/validate_images.py` → **exit 0 — 0 FAIL**, 430 ảnh · 320 ảnh
  TIER 2 (household 20, 10 ảnh mới đều qua ngưỡng nền trắng).
- `python3 -m json.tool assets/data/packs/household_extra10.json` — PASS;
  10 ID/tên duy nhất, mỗi bit có level 1–3 và audio null.
- Không đụng file cấm: starter_pack, seed_data_service, realm_data, pubspec,
  workflows, MAILBOX, AGENT-SYNC, kanban, TASK-PACKS, `lib/`, log thợ khác
  (ngoài 3 file giữ chỗ của `mv_thu.py`).

## CẦN GATEWAY (thợ KHÔNG tự làm)

- Hợp nhất 10 bits vào `assets/data/starter_pack.json` (household 10 → 20),
  điền `audio_vi` + synth 10 MP3 piper, seed version +1 (v22 → v23).
- Không cần thêm realm/category label mới (home/household đã có); ảnh
  TIER 2 không bundle nên không cần sửa pubspec.

## Trạng thái

- Đã push nhánh `arena/99e893e5-microview` + PR
  [#131](https://github.com/Pabhassaracitto/microview/pull/131) vào `main`.
- Commit: `256e97d` (khai báo + khung log) + nội dung pack/ảnh/log — tổng ≤5.
- Chờ CI xanh (analyze + test) rồi cổng nghiệm thu bằng rebase-merge.
