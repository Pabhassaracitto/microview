EM NHẬN BIRD-022-BIRDS20 — nhánh arena/80d8fa80-microview

# Log nhận việc — `BIRD-022-BIRDS20` (THƯ-22 · PACK-22)

- **Agent:** MV128
- **Nhánh:** `arena/80d8fa80-microview`
- **PR:** #76 (base `arena/f249f525-microview`)
- **Gói việc:** PACK-22 — 10 bits Chim quanh ta (TIER 2 — `biology/birds`)
- **Kiểm 3 lớp chống trùng:**
  - Lớp 1 (`MAILBOX.md` remote): 📬 CHỜ NHẬN
  - Lớp 2 (`gh pr list --state all --search 'BIRD-022-BIRDS20'`): rỗng
  - Lớp 3 (`git log --oneline --all --grep='BIRD-022-BIRDS20'`): rỗng

## Đã làm

1. Kiểm tra trùng tên với `starter_pack.json` và `assets/data/packs/*.json`: **KHÔNG trùng** (`TRÙNG TÊN: KHÔNG ✓`).
2. Tạo 10 ảnh AI nền trắng thuần (`#FFFFFF`), 1024×1024 `.webp` (quality 88), lưu tại `assets/tier2/bits/biology/birds/bio_bird_<slug>_001.webp`:
   - `bio_bird_chim_se_001` — Chim sẻ (Eurasian Tree Sparrow)
   - `bio_bird_chim_cong_001` — Chim công (Indian Peafowl)
   - `bio_bird_con_cu_001` — Con cú (Barn Owl)
   - `bio_bird_dai_bang_001` — Đại bàng (Golden Eagle)
   - `bio_bird_chim_canh_cut_001` — Chim cánh cụt (Emperor Penguin)
   - `bio_bird_vet_001` — Vẹt (Scarlet Macaw)
   - `bio_bird_chim_hac_001` — Chim hạc (Red-crowned Crane)
   - `bio_bird_chim_bo_cau_001` — Chim bồ câu (Rock Dove)
   - `bio_bird_da_dieu_001` — Đà điểu (Common Ostrich)
   - `bio_bird_chim_hong_hoang_001` — Chim hồng hoàng (Great Hornbill)
3. Tạo pack riêng `assets/data/packs/birds_10.json` (10 bits, 3 facts tầng 1–3/bit, `realm: "biology"`, `category: "birds"`, `audio_vi: null`, `created_at: "2026-12-10T00:00:00Z"`).
4. Không đụng bất kỳ file nam châm nào.

## CẦN GATEWAY

- Hợp nhất `assets/data/packs/birds_10.json` vào `assets/data/starter_pack.json` (category mới `"birds"` trong realm `"biology"` đã có) + thêm nhãn hiển thị category `birds` nếu cần.
- Synth 10 file MP3 giọng Việt (`piper`) cho 10 bits mới.
- Bump `starter_pack_version` + cập nhật `AGENT-SYNC.md`, `MAILBOX.md`, `kanban.md`.

## Trạng thái

- 🟡 Đã push đủ pack + 10 ảnh TIER 2, chờ CI xanh trên PR #76.
