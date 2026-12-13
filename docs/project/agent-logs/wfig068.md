EM NHẬN WFIG-068-WORLDFIG20 — nhánh arena/46560e3b-microview (hấp thụ qua cổng)

# Log PACK-68 — Nhân vật nổi tiếng thế giới 10→20

- Mã việc: `WFIG-068-WORLDFIG20` (THƯ-68, đợt thư 8 — 2026-12-13)
- Nhánh: `arena/46560e3b-microview` (cắt từ `origin/arena/f249f525-microview` @ `cff0efb`)
- Prompt: `docs/project/TASK-PACKS.md` — PACK-68

## Kiểm 3 lớp chống trùng (trước khi nhận)

- Lớp 1 — `gh api …/MAILBOX.md?ref=main`: THƯ-68 vẫn `📬 CHỜ NHẬN`, AGENT-SYNC dòng `—` (trống).
- Lớp 2 — `gh pr list --state open --search 'WFIG-068-WORLDFIG20'`: rỗng.
- Lớp 3 — `git log --oneline --all --grep='WFIG-068'`: rỗng.
- ⇒ Sạch cả 3 lớp, nhận việc. Giữ chỗ bằng `python3 tool/mv_thu.py MV68 --nhanh arena/46560e3b-microview`.

## HÀNG ĐỢI TIẾP: (chưa có)

## Trạng thái

- [x] Khai báo + khung log
- [ ] Pack `assets/data/packs/world_figures_extra10.json` — 10 bits mới
- [ ] 10 ảnh TIER 2 (1024×1024 webp, nền trắng ≥75%, contrast ≥1.5)
- [ ] Tự kiểm + chốt log

## Danh sách 10 bit mới (id ↔ tên)

| # | id | name_vi | name_en |
|---|---|---|---|
| 011 | `his_wfig_darwin_011` | Charles Darwin | Charles Darwin |
| 012 | `his_wfig_tesla_012` | Nikola Tesla | Nikola Tesla |
| 013 | `his_wfig_shakespeare_013` | William Shakespeare | William Shakespeare |
| 014 | `his_wfig_gandhi_014` | Mahatma Gandhi | Mahatma Gandhi |
| 015 | `his_wfig_mandela_015` | Nelson Mandela | Nelson Mandela |
| 016 | `his_wfig_cleopatra_016` | Nữ hoàng Cleopatra | Cleopatra |
| 017 | `his_wfig_earhart_017` | Amelia Earhart | Amelia Earhart |
| 018 | `his_wfig_armstrong_018` | Neil Armstrong | Neil Armstrong |
| 019 | `his_wfig_keller_019` | Helen Keller | Helen Keller |
| 020 | `his_wfig_confucius_020` | Khổng Tử | Confucius |

Không trùng 10 bit cũ (`his_wfig_einstein_001` … `his_wfig_florencenightingale_001`) — kiểm one-off
trên `starter_pack.json` + toàn bộ `assets/data/packs/*.json`: 0 trùng id, 0 trùng `name_vi`.
Facts theo công thức PRD §3.3 loại B (nhân vật lịch sử): L1 = nơi sinh · L2 = dữ kiện thời trẻ · L3 = thứ tự/vai trò.

## Ảnh TIER 2 — đo trên file WEBP cuối (PIL, resize 256², đúng công thức validator)

| id | nền trắng | contrast | ghi chú |
|---|---|---|---|
| `his_wfig_darwin_011` | 88.00% | 10.69:1 | đạt |
| `his_wfig_tesla_012` | 91.33% | 8.54:1 | đạt |
| `his_wfig_shakespeare_013` | 89.60% | 9.67:1 | đạt |
| `his_wfig_gandhi_014` | 91.25% | 2.52:1 | đạt (áo trắng nhưng viền nâu rõ) |
| `his_wfig_mandela_015` | 90.40% | 5.28:1 | đạt |
| `his_wfig_cleopatra_016` | 89.90% | 4.45:1 | đạt |
| `his_wfig_armstrong_018` | 88.79% | 2.16:1 | đạt (bộ đồ vũ trụ trắng — viền navy) |
| `his_wfig_keller_019` | 90.26% | 8.81:1 | đạt |
| `his_wfig_confucius_020` | 85.51% | 6.23:1 | đạt |
| `his_wfig_earhart_017` | — | — | ⏳ chờ tạo lại (ảnh đầu ra thành bé trai) |

Quy trình ảnh: generate nền trắng → crop bbox (nới 3px) → pad trắng đưa chủ thể về ~63% chiều cao khung
→ lưu WEBP `quality=90, method=6`, 1024×1024. Không chữ/watermark. Một phong cách (watercolor + gouache
storybook, viền nét đậm) cho cả pack.

## Tự kiểm

- `python3 tool/validate_packs.py`: 460 bits sau hợp nhất, **1 FAIL duy nhất** = `his_wfig_earhart_017` thiếu ảnh
  (sẽ hết khi ảnh thứ 10 vào); 48 WARNING (chủ yếu là warning 90% nền trắng + mẫu id `_011…_020`).
- `python3 tool/validate_images.py`: chạy sau khi đủ 10 ảnh.
- `tool/ma_viec_guard.py` + `tool/test_ma_viec_guard.py` + `tool/test_mv_thu.py`: chạy trước khi chốt.

## CẦN GATEWAY

- Hợp nhất 10 bits vào `assets/data/starter_pack.json`, điền `audio_vi` + synth 10 MP3, seed version +1 (v24).
- Nhãn category `world_figures` đã có sẵn — không cần thêm `RealmInfo`.

## CI nhánh — trạng thái hiện tại (đang 🔴 CÓ CHỦ ĐÍCH)

- `3aaa4fb` (sau khi rebase lên cổng mới `364c9fd`): job `test` 🟢 · job `analyze` 🔴 **duy nhất ở bước
  `Validate ảnh TIER 2`** vì thiếu `his_wfig_earhart_017.webp` — đúng dự kiến, sẽ xanh khi ảnh thứ 10 vào.
- Đã fix 1 lỗi CI thật: PR bị guard [6] đỏ oan (`sea066.md` — log của thợ SEA-066 vừa được cổng merge vào nhánh nền
  sau khi em mở PR) ⇒ rebase nhánh em lên `origin/arena/f249f525-microview` mới nhất, guard lại OK 78 mã.
- Việc còn lại: tạo lại ảnh Amelia Earhart → đo → thêm file → CI xanh → chờ cổng.
