EM NHẬN WFIG-068-WORLDFIG20 — nhánh arena/46560e3b-microview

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
