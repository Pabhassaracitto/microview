# MÃ VIỆC KHỚP LỆNH — Giao thức điều phối (chỉ CỔNG vận hành)

> Kế thừa từ dự án In4Up (`docs/project/MA-VIEC-KHOP-LENH.md`) — chuẩn hóa cách
> một "mã việc" gắn chặt việc ↔ nhánh ↔ PR ↔ log ↔ kanban, chống nhiễu khi có
> hàng chục nhánh `arena/*` cùng sống.

## 1. Định dạng mã việc: `<VÙNG>-<SỐ>-<VIỆC>`

- `RMND-001-PER-CATEGORY` — nhắc nhở per-category (vùng RMND = reminder)
- `INTEL-002-EDIT-LEVELS` — parent chỉnh Intelligence Level
- `SCI-003-SCIENCE-PACK` — pack 10 bits Khoa học
- `TEST-004-ENGINE` — unit test engine/lifecycle

**Mã việc phải xuất hiện GIỐNG HỆT TỪNG KÝ TỰ ở 4 chỗ:**

1. Tiêu đề prompt (TASK-PACKS.md) — owner copy-paste cho agent phụ
2. Subject commit ĐẦU TIÊN của agent phụ: `<MÃ VIỆC>: khai báo + khung log`
3. Cột "Mã việc" trong `docs/project/AGENT-SYNC.md`
4. (Khi cần) Card tương ứng trong `kanban.md`

## 2. BƯỚC 0 — KHAI BÁO DANH TÍNH (áp cho mọi agent phụ)

Câu BẮT BUỘC, NGUYÊN VĂN, là câu **ĐẦU TIÊN trong báo cáo đầu tiên** của mọi thợ:

```
EM NHẬN <MÃ VIỆC> — nhánh <tên-nhánh-arena-của-em>
```

- Nhúng ngay đầu mỗi TASK-PACK, **trước cả bước đọc AGENT-SYNC** — thợ chưa
  xưng danh thì chưa được đụng code.
- **Lý do** (ghi ngay trong prompt để thợ không tự bỏ qua): cổng đối chiếu
  nhánh ↔ mã việc khi nghiệm thu; không khai báo đúng định dạng ⇒ PR bị
  REJECT bất chấp CI xanh.

## 3. Agent tự kiểm mã trùng (2 lệnh trước khi nhận việc)

```bash
grep '<MÃ VIỆC>' docs/project/AGENT-SYNC.md
git log --oneline --all --grep='<MÃ VIỆC>'
```

**Bảng quyết định nhận việc:**

| Kết quả grep | Ý nghĩa | Hành động |
|---|---|---|
| Không có dòng ở đâu cả | Việc còn trống | **NHẬN** |
| 🟡 mới nhận / ⏳ đang làm / 🚫 bị chặn | Đã có người làm | **KHÔNG nhận** |
| ✅ đã push (CI xanh) | Đã xong | **Đừng làm lại** |
| 😴 im lặng quá 24h | Bỏ dở | **Nhận lại được** (ghi đè dòng, giữ mã) |

## 4. Quy trình đóng việc (CHỈ CỔNG được làm — agent phụ không mở/đóng nhánh)

1. Agent phụ khai báo (Bước 0) → làm trên nhánh riêng → push → PR vào
   `arena/f249f525-microview` → ghi log `agent-logs/<tên-ngắn>.md`.
2. Cổng: gh pr list → đối chiếu **mã việc** (subject commit đầu + log) ↔
   nhánh → review → merge → nghiệm thu nội dung (pack nội dung: hợp nhất +
   synth audio + version bump) → CI đầy đủ → deploy → **đóng mã việc**:
   cột AGENT-SYNC đổi `✅ đã nghiệm thu` + SHA + CI run.
3. Chống nhiễu: quét `git branch -r | grep arena/` — nhánh đã nghiệm thu trọn
   hoặc quá 48h không hoạt động ⇒ cổng ghi `😴/✅` vào AGENT-SYNC rồi **xóa
   nhánh remote** (`git push origin --delete <nhánh>`). PR stale đã nằm trọn
   trong nhánh cổng ⇒ đóng.
4. Mọi thay đổi trạng thái bảng AGENT-SYNC **chỉ do cổng ghi** — agent phụ
   chỉ ghi file log của mình.

## 5. MAIN LUÔN TUYẾN TÍNH (quy tắc cứng — 2026-12-09)

- **main KHÔNG nhận merge commit.** Mọi PR vào main phải `gh pr merge --rebase`
  (hoặc --squash) — lịch sử main là một chuỗi thẳng, không phân nhánh.
- Worker PR → nhánh cổng cũng `--rebase` (cổng không phình history merge).
- Lý do đặt ở giao thức (không phải setting repo — token cổng không có quyền
  admin PATCH repo): kỷ luật cổng là người duy nhất được merge; mọi lệnh
  `gh pr merge --merge` bị CẤM trong dự án này.
- Không rewrite main. main chỉ tiến về phía trước; nếu rebase-merge replay
  delta commit, nội dung main == nội dung nhánh cổng (đối chiếu bằng diff).
- Kiểm nhanh tuyến tính: `git log origin/main --oneline --graph` — phải là
  một cột `*` duy nhất, không có `|\`.
