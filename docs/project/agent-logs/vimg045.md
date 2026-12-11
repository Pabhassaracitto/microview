EM NHẬN VIMG-045-IMGVALID — nhánh arena/e17d23dc-microview

# Log nhận việc — `VIMG-045-IMGVALID` (THƯ-45 · PACK-45)

- **Agent:** MV45
- **Nhánh:** `arena/e17d23dc-microview` (cắt từ `origin/arena/f249f525-microview` @ `f47f3450`)
- **PR:** [#107](https://github.com/Pabhassaracitto/microview/pull/107) — base `arena/f249f525-microview`, mở ngay sau commit khai báo (chứng nhận nhận việc công khai)
- **Gói việc:** PACK-45 — `tool/validate_images.py`: quét mọi `image` trong `starter_pack.json` + `assets/data/packs/*.json`, kiểm (1) file TỒN TẠI, (2) ảnh TIER 2 nền trắng ≥75% (min(r,g,b) ≥ 235), (3) bảng tổng kết theo category; kèm `tool/test_validate_images.py` self-test.
- **Kiểm 3 lớp chống trùng (trước khi nhận):**
  - Lớp 1 (`gh api repos/Pabhassaracitto/microview/contents/docs/project/MAILBOX.md?ref=main`): THƯ-45 = 📬 CHỜ NHẬN, không ai giữ
  - Lớp 2 (`gh pr list --state open --search 'VIMG-045-IMGVALID'`): rỗng
  - Lớp 3 (`git log --oneline --all --grep='VIMG-045-IMGVALID'`): rỗng
  - `grep 'VIMG-045-IMGVALID' docs/project/AGENT-SYNC.md` → dòng 📬 đợt thư 5 chờ thợ nhận ⇒ NHẬN (đúng bảng quyết định)

## Đã làm

1. Đọc đúng hòm NỘI BỘ (`head -3` → `type=NOI-BO`), `MAILBOX.md`, `MA-VIEC-KHOP-LENH.md`, `AGENT-SYNC.md`, PACK-45 trong `TASK-PACKS.md`. Khai báo Bước 0 + log riêng này ngay, commit đầu chứa mã việc, push + mở PR #107.
2. **`tool/validate_images.py`** (mới) — quét `assets/data/starter_pack.json` + `assets/data/packs/*.json`:
   - **[1] TỒN TẠI** — mọi `image` phải có trên đĩa và PIL mở được (ảnh hỏng ⇒ FAIL).
   - **[2] NỀN TRẮNG** — ảnh TIER 2 (`assets/tier2/…`) đo % pixel `min(r,g,b) ≥ 235` trên mẫu 256² (cùng cách chấm `scripts/validate_flashcards.py`); **< 75% ⇒ REJECT exit 1**; < 90% ⇒ WARNING (AC-03). Ảnh thường (`assets/bits/…`) chỉ kiểm tồn tại — đúng chữ PACK-45 ("ảnh TIER 2 đo nền trắng").
   - **[3] BẢNG TỔNG KẾT** theo category: `bits / tier2 / trắng-TB / trắng-min / FAIL`.
   - Dòng trùng giữa starter ↔ pack chỉ đếm 1 lần (theo đường dẫn ảnh); vẫn báo `rows` đã quét.
   - Chỉ dùng **Pillow**, không thêm dep Python khác. `python3 tool/validate_images.py [--root DIR]`; exit 0 sạch / 1 có FAIL / 2 môi trường.
3. **`tool/test_validate_images.py`** (mới) — 9 ca self-test bằng fixture tmp: ảnh trắng PASS · pad thiếu (nền 49.6%) REJECT · thiếu file REJECT · thiếu field `image` REJECT · file `.webp` hỏng REJECT · ảnh thường chỉ kiểm tồn tại · dòng trùng đếm 1 lần · bảng category (bits/tier2/min) · sai `--root` exit 2. **9/9 OK**.
4. **Chạy trên repo hiện tại (acceptance PACK-45):** `python3 tool/validate_images.py` → **0 FAIL, exit 0** — `540 dòng quét · 300 ảnh · 190 ảnh TIER 2` (123 WARNING <90% là khuyến nghị AC-03, không phải FAIL). Ảnh 'nguy cơ' `three_little_pigs` = **77.4% ≥ 75%** ⇒ đạt, không còn điểm mù CI.
5. Tự kiểm cổng máy: `python3 tool/test_ma_viec_guard.py` → 14/14 PASS; `python3 tool/test_mv_thu.py` → 17/17 PASS; `MA_VIEC_PR_LOGS=vimg045.md GITHUB_HEAD_REF=arena/e17d23dc-microview python3 tool/ma_viec_guard.py` → OK (51 mã việc khớp lệnh 4 chỗ, khai báo khớp nhánh PR).
6. **Không đụng file nam châm:** `ci.yml`, `validate_packs.py`, `validate_flashcards.py`, `starter_pack.json`, `pubspec.yaml`, `AGENT-SYNC.md`, `MAILBOX.md`, `kanban.md`, `lib/`, log thợ khác. Chỉ thêm đúng 2 file tool + log riêng này.

## CẦN GATEWAY (việc cổng — thợ chỉ ghi chú)

- Thêm bước vào CI (`ci.yml`): `python3 tool/validate_images.py` (Pillow đã được cài sẵn ở bước "Validate chất lượng flashcard") — nên chạy ngay sau bước đó; có thể thêm `python3 tool/test_validate_images.py`.
- Nghiệm thu bằng `--rebase`; sau khi hợp thụ, mọi pack mới bắt buộc chạy cổng này trước khi lên main.

## Trạng thái

- ✅ push đủ 2 file tool + log, CI (analyze + test) chờ chạy trên PR #107; `validate_images` PASS trên repo hiện tại.
- **HÀNG ĐỢI TIẾP (nếu owner đồng ý):** thư 📬 cổ nhất còn trống là `THƯ-044` (`SLOT-044-PERCAT`) — không tự nhận khi chưa được chỉ định.
