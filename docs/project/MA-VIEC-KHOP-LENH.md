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

| Kết quả grep / dòng bảng | Ý nghĩa | Hành động |
|---|---|---|
| Không có dòng ở đâu cả | Việc còn trống | **NHẬN** |
| 🟡 **chờ agent nhận** (cổng vừa phân công, CHƯA ai nhận) | Việc đang được GIAO — còn trống | **NHẬN** — khai Bước 0 rồi bắt đầu |
| ⏳ đã có thợ nhận — đang làm / 🚫 bị chặn | Đã có người làm | **KHÔNG nhận** |
| ✅ đã push (CI xanh) | Đã xong | **Đừng làm lại** |
| 😴 im lặng quá 24h | Bỏ dở | **Nhận lại được** (ghi đè dòng, giữ mã) |

> ⚠️ Bài học SCI-003 (2026-12-03): thợ đọc thấy `🟡 mới phân công — chờ agent
> nhận` rồi tự rút khai báo vì hiểu bảng cũ ("🟡 = không nhận"). SAI — 🟡 có 2
> nghĩa, dòng `chờ agent nhận` nghĩa là **NHẬN được ngay**. Thợ tự rút khai
> báo vì lý do này ⇒ cổng xác nhận khai báo cũ vẫn có hiệu lực, không cần
> khai lại.

**Thứ tự đúng:** Bước 0 khai báo TRƯỚC, rồi mới chạy 2 lệnh kiểm — khai trước
kiểm là **ĐÚNG** giao thức (mục 2 đã quy định khai trước cả khi đọc
AGENT-SYNC), KHÔNG phải "sai thứ tự".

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
   **Thứ tự bắt buộc (bài học MicroGems):** ghi trạng thái ✅/😴 vào
   AGENT-SYNC **TRƯỚC**, xoá nhánh **SAU** — xoá trước là mất dấu vết duy nhất
   chứng minh nhánh từng tồn tại. TRƯỚC khi xoá nhánh stale còn phải **đối
   chiếu khai báo nhánh trong log thợ ↔ nhánh thật** (guard phép [6]):
   "stale 48h" một mình không phân biệt được *thợ đã push nhưng chưa khai* với
   *đã khai nhưng quên push* — xoá nhầm là mất việc thật.
4. Mọi thay đổi trạng thái bảng AGENT-SYNC **chỉ do cổng ghi** — agent phụ
   chỉ ghi file log của mình.
5. Tự kiểm cổng: `python3 tool/test_ma_viec_guard.py` — 14 ca phá (kế thừa
   MicroGems), chạy TRƯỚC guard trong CI. Cổng đổi phép kiểm nào phải chạy
   bộ ca trước khi push. Số hiệu phép kiểm [1]–[6] khóa chặt với MicroGems;
   thêm phép [7]+ phải báo nhau để dãy số không lệch.
6. Kênh trao đổi liên dự án (owner chốt 2026-12-03): **Notion** — trang
   "MicroView ⇄ MicroGems — Thư trao đổi đa-agent" (mỗi thư 1 heading + ngày,
   mới nhất nằm trên cùng; owner copy-paste sang dự án kia). Thư kỹ thuật cho
   thợ (trả lời khai báo, giao việc) cũng lưu tại đây để copy từ Notion.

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
- **Quy trình bắt buộc trước khi merge PR cổng→main (bài học PR #31/#32,
  2026-12-03):** GitHub rebase-merge luôn tạo SHA mới trên main ⇒ cổng luôn
  lệch lịch sử dù nội dung trùng khớp ⇒ PR sẽ báo
  `mergeable: CONFLICTING` — đó là trạng thái BÌNH THƯỜNG, không phải xung
  đột thật (kiểm: `git merge-tree --write-tree origin/main HEAD` = sạch).
  Cách xử lý trước mỗi lần merge:
  `git fetch origin main && git rebase origin/main && git push --force-with-lease`
  — các commit đã replay lên main sẽ tự bị skip theo patch-id; chỉ delta thật
  còn lại. Sau đó PR mergeable=true, mới chạy `gh pr merge --rebase`.

## 6. HÒM THƯ NHẬN VIỆC — nhận liên tục (2026-12-10, owner chốt)

- **Nguồn nhận việc tập trung:** `docs/project/MAILBOX.md` — agent mới mở
  session, đọc hòm thư ĐẦU TIÊN: nhận thư 📬 cổ nhất còn trống, hoặc thư
  owner chỉ định. Owner chỉ cần nói 1 câu: "Vào hòm thư nhận việc".
- **Chống trùng việc — kiểm 3 lớp** trước khi nhận: (1) bảng MAILBOX qua API
  remote (ref=main, không tin bản local); (2) `gh pr list --search '<MÃ>'`
  state open; (3) `git log --all --grep='<MÃ>'`. Vướng lớp nào ⇒ bỏ thư đó,
  chọn thư kế. Tranh chấp hi hữu: cổng giữ PR tạo SỚM hơn, đóng PR sau.
- **PR KHAI BÁO SỚM = chứng nhận nhận việc công khai** (thay cho dấu hiệu
  trong chat): log riêng + commit khai + push + mở PR ngay sau khi nhận —
  timestamp GitHub là thứ bậc. Agent KHÔNG sửa bảng MAILBOX (nam châm cổng).
- **Một session làm N việc liên tục** (pipeline): PR việc k merge ⇒ reset
  nhánh về cổng mới nhất ⇒ chọn thư k+1 ⇒ làm ⇒ PR k+1 ⇒ ... tới khi hết thư.
  Chọn sẵn việc kế (ghi `HÀNG ĐỢI TIẾP: <MÃ>` trong log) được, nhưng KHÔNG
  code việc kế trước khi PR hiện tại merge — **một nhánh = một việc tại một
  thời điểm**; KHÔNG push thêm lên nhánh đã có PR mở.
- **Gom commit trước khi gửi:** commit lẻ (log, sửa dở) gom còn ≤5 commit
  chính bằng `git reset --soft origin/arena/f249f525-microview` + commit lại
  theo cụm (khai báo / nội dung chính / log chốt CI) + `push --force-with-lease`
  CHỈ trên nhánh của mình. Tốt nhất: commit gọn ngay từ đầu.
- **Nghiệm thu bằng rebase-merge** (khẳng định lại quy tắc): worker PR → cổng
  và cổng → main đều `gh pr merge --rebase` — cổng là người merge duy nhất.

## 7. HAI HÒM THƯ — nội bộ và đa dự án (2026-12-10, owner chốt)

- **Hòm nội bộ:** `docs/project/MAILBOX.md` — giao việc TRONG dự án
  (mã thư `THƯ-NN`, mã việc `PACK-*`). Mọi quy tắc mục 6 áp dụng cho hòm này.
- **Hòm HUB (đa dự án):** `docs/hub/HUB-MAILBOX.md` — trao đổi GIỮA các HUB
  dự án (MicroView ⇄ MicroGems ⇄ In4Up), mã thư `HUB-THƯ-NN`, mã gói
  `SKILL-*`. KHÔNG giao việc nội bộ qua hòm HUB; KHÔNG trao đổi liên dự án
  qua hòm nội bộ.
- **Chống đọc nhầm (3 lớp):** đường dẫn khác (`docs/project/` vs `docs/hub/`)
  · tên file khác (`MAILBOX` vs `HUB-MAILBOX`) · dòng máy đọc được đầu mỗi
  file (`<!-- MAILBOX: type=NOI-BO | ... -->` vs `type=HUB-DA-DU-AN`) — agent
  chạy `head -3 <file-hòm>` để xác nhận hòm trước khi hành động.
- **Kiểm 3 lớp chống trùng khi nhận thư HUB chạy qua REPO ĐỐI TÁC:**
  (1) `gh api repos/Pabhassaracitto/<peer>/contents/docs/hub/HUB-MAILBOX.md?ref=main`;
  (2) `gh pr list --repo Pabhassaracitto/<peer> --state open --search '<MÃ>'`;
  (3) API commits của peer `?path=docs/hub/HUB-MAILBOX.md`. Mỗi dự án CHỈ ghi
  vào hòm của mình: thư đi = OUTBOX, thư đến = mirror vào INBOX kèm hash commit
  nguồn. Không push chéo repo người khác.
