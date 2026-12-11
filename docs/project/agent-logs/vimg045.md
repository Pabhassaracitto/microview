EM NHẬN VIMG-045-IMGVALID — nhánh arena/e17d23dc-microview

# Log nhận việc — `VIMG-045-IMGVALID` (THƯ-45 · PACK-45)

- **Agent:** MV45
- **Nhánh:** `arena/e17d23dc-microview`
- **PR:** (mở ngay sau commit khai báo — chứng nhận nhận việc công khai)
- **Gói việc:** PACK-45 — `tool/validate_images.py`: quét mọi `image` trong `starter_pack.json` + `assets/data/packs/*.json`, kiểm (1) file TỒN TẠI, (2) ảnh TIER 2 nền trắng ≥75% (min(r,g,b) ≥ 235), (3) in bảng tổng kết theo category. Kèm `tool/test_validate_images.py` self-test.
- **Kiểm 3 lớp chống trùng (trước khi nhận):**
  - Lớp 1 (`gh api repos/Pabhassaracitto/microview/contents/docs/project/MAILBOX.md?ref=main`): THƯ-45 = 📬 CHỜ NHẬN, không ai giữ
  - Lớp 2 (`gh pr list --state open --search 'VIMG-045-IMGVALID'`): rỗng
  - Lớp 3 (`git log --oneline --all --grep='VIMG-045-IMGVALID'`): rỗng
  - `grep 'VIMG-045-IMGVALID' docs/project/AGENT-SYNC.md` → dòng 📬 đợt thư 5 chờ thợ nhận ⇒ NHẬN (đúng bảng quyết định)

## Đã làm

1. Đọc đúng hòm NỘI BỘ (`head -3` → `type=NOI-BO`), `MAILBOX.md`, `MA-VIEC-KHOP-LENH.md`, `AGENT-SYNC.md`, PACK-45 trong `TASK-PACKS.md`. Khai báo Bước 0 + log riêng này ngay, commit đầu chứa mã việc.

## CẦN GATEWAY (việc cổng — thợ chỉ ghi chú)

- Thêm bước chạy `python3 tool/validate_images.py` vào CI (`ci.yml` — file cổng).

## Trạng thái

- 🟡 mới nhận — đang làm.
