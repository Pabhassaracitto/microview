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

## Việc (PACK-62)

Mở rộng mục **Đồ dùng trong nhà** từ 10 → 20 bits (trọn bộ Doman):
- Pack mới `assets/data/packs/household_extra10.json` — 10 bits mới,
  realm `home`, category `household`, `audio_vi: null` (cổng synth).
- 10 bit cũ giữ nguyên: Bàn ăn, Ghế ngồi, Giường ngủ, Tủ lạnh, Máy giặt,
  Cây đèn, Quạt điện, Chiếc gương, Tủ quần áo, Bàn chải đánh răng.
- 10 chủ đề mới (theo gợi ý PACK-62): Ghế sofa, Cầu thang, Cửa sổ,
  Máy hút bụi, Nồi cơm điện, Bàn là, Máy điều hòa, Chiếc chăn, Cái tivi,
  Điện thoại — id `hom_hou_<slug-vietnamese>_001`.
- Ảnh TIER 2: 10/10 webp 1024×1024 `quality=90, method=6`, nền trắng
  ≥75% (ngưỡng cứng CI), tại `assets/tier2/bits/home/household/<id>.webp`.

## Trạng thái

- 🟡 mới nhận — chưa có commit nội dung; PR khai báo sớm đang mở.
- CẦN GATEWAY: hợp nhất vào starter_pack.json + synth 10 MP3 + seed v23.
