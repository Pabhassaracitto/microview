# HƯỚNG DẪN SOẠN PACK NỘI DUNG 10 BITS — DÀNH CHO NGƯỜI MỚI

> **Tổng hợp kinh nghiệm nghiệm thu đợt thư 3** (PACK-16…22 — 5 pack nội dung
> đầu tiên đạt nghiệm thu: `sea_creatures`, `vehicles`, `weather`,
> `fruits_vietnam`, `professions`, `birds`) + audit 110 ảnh TIER 2
> (AUDIT-042) + luật vận hành hòm thư. Làm đúng theo tài liệu này thì pack
> của bạn đi thẳng tới CI xanh mà không phải làm lại.
>
> **Phạm vi file của thợ soạn pack:** 1 file JSON pack MỚI + 10 ảnh + 1 file
> log riêng của mình. CẤM sửa mọi file khác (xem mục 6).

---

## 1. Quy trình hòm thư — nhận việc đúng luật

### 1.1 Đọc đúng hòm

- Giao việc nội bộ (mã `THƯ-NN` / `PACK-*`) nằm ở **`docs/project/MAILBOX.md`**
  (hòm NỘI BỘ). Trao đổi đa dự án (`HUB-THƯ-NN` / `SKILL-*`) nằm ở
  `docs/hub/HUB-MAILBOX.md` — **đừng đọc nhầm**. Kiểm nhanh bằng
  `head -3 docs/project/MAILBOX.md` — dòng máy đọc được đầu phải là
  `type=NOI-BO`.
- Chọn thư 📬 **CHỜ NHẬN cổ nhất** còn trống (hoặc thư owner chỉ định).

### 1.2 Bước 0 — KHAI BÁO DANH TÍNH (bắt buộc, làm TRƯỚC khi code)

Câu **đầu tiên** trong log/ báo cáo đầu tiên của bạn, **nguyên văn, văn bản
thuần (không backtick)**:

```
EM NHẬN <MÃ VIỆC> — nhánh <tên-nhánh-arena-của-em>
```

Ví dụ: `EM NHẬN DOC-041-DATAGUIDE — nhánh arena/ee3b8176-microview`

- Thiếu/sai định dạng ⇒ PR bị REJECT bất chấp CI xanh.
- Cổng đối chiếu **nhánh ↔ mã việc** khi nghiệm thu (guard phép [6]) —
  câu khai phải trùng khớp nhánh PR thật từng ký tự.

### 1.3 Kiểm 3 lớp chống trùng (mọi lớp phải SẠCH mới nhận)

```bash
# Lớp 1 — bảng hòm qua API remote (KHÔNG tin bản local):
gh api repos/Pabhassaracitto/microview/contents/docs/project/MAILBOX.md?ref=main \
  --jq '.content' | base64 -d | grep '<MÃ VIỆC>'
# Lớp 2 — không có PR mở nào đã nhận mã:
gh pr list --repo Pabhassaracitto/microview --state open --search '<MÃ VIỆC>'
# Lớp 3 — không có commit nào ghi nhận mã:
git log --oneline --all --grep='<MÃ VIỆC>'
# Kèm: dòng bảng trạng thái
grep '<MÃ VIỆC>' docs/project/AGENT-SYNC.md
```

Bảng quyết định:

| Kết quả | Ý nghĩa | Hành động |
|---|---|---|
| Không có dòng ở đâu cả · 📬 chờ nhận · `chờ agent nhận` | Việc còn trống | **NHẬN** |
| 🟡 đang làm · ⏳ · 🚫 | Đã có người làm | **KHÔNG nhận** — chọn thư kế |
| ✅ | Đã xong | **Đừng làm lại** |
| 😴 im lặng quá 24h | Bỏ dở | Nhận lại được |

Vướng lớp nào ⇒ KHÔNG nhận thư đó. Tranh chấp hi hữu: cổng giữ PR tạo
**SỚM hơn** (timestamp GitHub là thứ bậc).

### 1.4 PR KHAI BÁO SỚM = chứng nhận nhận việc

Ngay sau khi nhận (trước khi làm nội dung):

1. Tạo log riêng `docs/project/agent-logs/<tên-ngắn>.md` — dòng đầu = Bước 0.
2. Commit đầu tiên: **`<MÃ VIỆC>: khai báo + khung log`**.
3. Push nhánh của mình + **mở PR vào nhánh cổng `arena/f249f525-microview`**
   ngay — tiêu đề PR bắt đầu bằng mã việc.

### 1.5 Làm nội dung, gom commit, chờ nghiệm thu

- **Một nhánh = một việc tại một thời điểm.** Không push thêm lên nhánh đã
  có PR mở (muốn đổi ⇒ gom rồi push --force-with-lease một lần).
- Gom commit lẻ còn **≤5 commit chính** trước khi gửi:
  ```bash
  git fetch origin arena/f249f525-microview
  git reset --soft origin/arena/f249f525-microview
  # commit lại theo cụm: khai báo / nội dung chính / log chốt CI
  git push --force-with-lease   # CHỈ trên nhánh của mình — không bao giờ force nhánh khác
  ```
- CI xanh (`analyze` + `test`) ⇒ **dừng push**, chờ cổng nghiệm thu bằng
  **rebase-merge**. Không ghi ✅ khi CI chưa xanh.
- Sau khi PR merge: bước 7 — `git reset --hard origin/arena/f249f525-microview`
  rồi mới nhận thư kế (ghi sẵn `HÀNG ĐỢI TIẾP: <MÃ>` trong log được, nhưng
  không code việc kế trước khi việc hiện tại merge).

---

## 2. Schema JSON — 9 field cho mỗi bit

- **File pack:** `assets/data/packs/<category>_10.json` (pack mới) hoặc
  `<category>_extra10.json` (mở rộng 10→20 của category đã có) — một **mảng
  JSON gồm đúng 10 object**.
- **KHÔNG sửa `assets/data/starter_pack.json`** — đó là file nam châm; cổng
  tự hợp nhất pack của bạn khi nghiệm thu.

9 field bắt buộc (validator `tool/validate_packs.py` kiểm từng field — thiếu
hoặc rỗng ⇒ FAIL):

| # | Field | Quy tắc |
|---|---|---|
| 1 | `id` | Chuẩn `^[a-z]{2,4}_[a-z]{2,10}_[a-z0-9_]+_001$`: `<prefix>_<category>_<slug>_<001>` — prefix theo realm (`bio_`, `tra_`, `nat_`, `geo_`…), slug tiếng Việt **không dấu**, viết liền (`chim_se`). Id duy nhất toàn repo. |
| 2 | `realm` | Đúng realm đã có trong `lib/core/constants/realm_data.dart`. Realm **mới** ⇒ ghi mục `CẦN GATEWAY` trong log (cổng thêm `RealmInfo`) — không tự sửa `realm_data.dart`. |
| 3 | `category` | Slug category (`sea_creatures`, `vehicles`…). Category mới trong realm cũ thì chỉ cần thêm nhãn khi hợp nhất (ghi CẦN GATEWAY). |
| 4 | `name_vi` | Tên tiếng Việt của bit — **duy nhất toàn repo** (xem mục 5). |
| 5 | `name_en` | Tên tiếng Anh tương ứng, đúng thuật ngữ. |
| 6 | `image` | `assets/tier2/bits/<realm>/<category>/<id>.webp` (TIER 2 — on-demand, **KHÔNG** bundle pubspec, không cần khai báo). Đường dẫn phải khớp **nguyên văn** id và cấu trúc folder (validator [4]). |
| 7 | `audio_vi` | Luôn **`null`** trong pack — cổng synth Piper khi hợp nhất. Không tự thêm file audio. |
| 8 | `intelligence_programs` | Mảng **đúng 3 chương**, `level` = 1, 2, 3 (mỗi level đúng 1 lần), `fact` không rỗng — xem mục 4. |
| 9 | `created_at` | ISO-8601, ví dụ `2026-12-10T00:00:00Z`. |

**Ví dụ 1 bit thật** (trích từ `assets/data/packs/birds_10.json` — chỉ một
bit, không dán cả file):

```json
{
  "id": "bio_bird_chim_se_001",
  "realm": "biology",
  "category": "birds",
  "name_vi": "Chim sẻ",
  "name_en": "Eurasian Tree Sparrow",
  "image": "assets/tier2/bits/biology/birds/bio_bird_chim_se_001.webp",
  "audio_vi": null,
  "intelligence_programs": [
    { "level": 1, "fact": "Chim sẻ nhỏ bé, có bộ lông nâu ấm và đôi má trắng điểm đốm đen rất dễ nhận ra" },
    { "level": 2, "fact": "Chim sẻ thường sống thành đàn gần nhà người và nhảy lò cò trên mặt đất để tìm hạt" },
    { "level": 3, "fact": "Chim sẻ giúp nông dân bắt sâu bọ để nuôi chim non vào mùa sinh sản" }
  ],
  "created_at": "2026-12-10T00:00:00Z"
}
```

---

## 3. Ảnh — quy tắc "CHỈ ẢNH ĐẸP THÔI"

Mỗi bit 1 ảnh, **10 ảnh/pack**, đặt tại `assets/tier2/bits/<realm>/<category>/`.

### 3.1 Thông số bắt buộc

| Hạng mục | Chuẩn |
|---|---|
| Kích thước | **1024×1024** (đúng — validator FAIL nếu lệch) |
| Định dạng | `.webp`, quality 88–90 — **KHÔNG nén giảm chất** (không resize nhỏ lại để "né warning") |
| Nền | Trắng thuần `#FFFFFF` ở cả khung viền — đo được ≥75% pixel trắng ở viền (ngưỡng FAIL), phấn đấu ≥90% |
| Viền trắng | **RỘNG** — chủ thể không chạm mép |
| Chủ thể | **~60–65% chiều cao khung**; chủ thể bè ngang (cờ, mây, dải ngân hà…) bị giới hạn theo chiều rộng thì chấp nhận cao <60%, nhưng **tuyệt đối không để <40%** |
| Chữ / watermark | **KHÔNG** — không chữ, không logo, không chữ ký AI |
| Nguồn | AI generate (nền trắng, phong cách minh họa thiếu nhi dễ thương — thống nhất trong pack) |

### 3.2 Nguyên tắc "đạo cụ v3" (ảnh ↔ lời là một cặp gợi nhớ)

- **Đạo cụ/chi tiết đặc trưng khớp fact** của bit (xem `agent-logs/his014.md`):
  mỗi bit có chi tiết thị giác riêng, không "đồng phục" cả bộ.
- **Đa dạng tư thế/góc** trong một pack (đứng/ngồi/cưỡi/ngắm…) — đừng 10 ảnh
  cùng một pose.
- **Một pack một phong cách** — không trộn 3D, bán-thật, flat-icon trong cùng
  pack (bài học audit AUDIT-042: lệch phong cách là vấn đề lớn nhất hệ thống).

### 3.3 Bài học từ audit 110 ảnh (AUDIT-042 — đừng lặp lại)

- 🔴 3 ảnh bị chấm "vô hình" (`milky_way` 29%, `caterpillar` 26%, `fog` 29%):
  chủ thể quá nhỏ/trừu tượng ⇒ **khó nhận ra ở cỡ thẻ thật trên điện thoại**.
  Sau khi generate, hãy *nhìn lại* từng ảnh với câu hỏi: "trẻ 3 tuổi nhìn
  tấm thẻ có nhận ra đây là gì không?"
- 🟠 Cụm cờ quốc gia chỉ chiếm 24–48% khung ⇒ khó phân biệt — hình phẳng
  dễ scale thì nên đẩy chủ thể lên ~55–60%.
- Đo bằng PIL **one-off** (chạy trực tiếp, KHÔNG lưu script vào `scripts/` —
  `scripts/` là file nam châm): kích thước, % trắng viền, % chủ thể (bbox),
  contrast. Tham chiếu: `scripts/validate_flashcards.py` (chỉ đọc — không sửa).
- Ảnh tối có mean_L thấp không phải lỗi nếu là chủ thể màu đậm tự nhiên —
  đừng "sửa" cho trắng bệnh.

---

## 4. Facts tầng 1–3 — chuẩn PRD D8

- **PRD D8 (Locked):** `Intelligence: Level 1-3 MVP` — mỗi bit **đúng 3
  facts**, level 1, 2, 3 (không thêm/bớt; validator [6] FAIL nếu sai).
- **Mỗi fact đúng 1 câu** — không câu ghép dài dòng, không đoạn văn.
- Giọng: tiếng Việt chuẩn, thân thiện trẻ **0–6 tuổi**; dữ kiện **chuẩn PRD**
  (mục 3.3 — công thức theo realm), kiểm lại độ chính xác trước khi chốt
  (tên riêng, số liệu, sự kiện — **không bịa**).
- Cấu trúc tăng dần theo tinh thần Doman: **tầng 1 = nhận biết** (dữ kiện
  thú vị/nổi bật nhất) → **tầng 2 = chi tiết** → **tầng 3 = sâu hơn**.
- Công thức theo loại bit (trích PRD §3.3 — xem PRD bản đầy đủ):

| Loại | Level 1 | Level 2 | Level 3 |
|---|---|---|---|
| A. Sinh vật (chim, bò sát, côn trùng…) | Dữ kiện thú vị / nổi bật nhất | Thức ăn | Nơi sinh sống |
| B. Nhân vật lịch sử | Nơi sinh | Dữ kiện thú vị thời trẻ | Thứ tự / vai trò |
| C. Địa lý (quốc gia) | Sự kiện thú vị | Vị trí địa lý | Thủ đô |
| D. Nhạc cụ | Loại nhạc cụ (dây/hơi/gõ) | Thông tin đặc biệt | Cách chơi |
| E. Hội họa | Tên họa sĩ | Nơi sáng tác | Loại tranh |
| F. Toán học (hình) | Số cạnh | Số góc trong | Đặc điểm cạnh |
| G. Giải phẫu | (xem PRD) | | |

- Fact **không trùng ý tưởng** với bit đã có trong repo (cùng 1 sự kiện thì
  chọn góc khác cho bit của bạn).

---

## 5. Kiểm trùng tên/id bằng one-off + lỗi hay gặp

### 5.1 Kiểm trùng — one-off, KHÔNG lưu file

Chạy trực tiếp bằng `python3 -c "..."` (hoặc snippet tạm trong terminal) —
**không** tạo file trong `scripts/`, `tool/` hay đâu cả (nam châm). Soi toàn
bộ `assets/data/starter_pack.json` + `assets/data/packs/*.json` của bạn:

- Trùng `name_vi` hoặc `id` với **bất kỳ bit nào khác** (khác id) ⇒ FAIL.
- Trùng `id` ngay trong file pack của bạn ⇒ FAIL.
- Chú ý **"bí danh"**: Quang Trung ≡ Nguyễn Huệ chỉ tính 1; "Mỵ Châu" đã dùng
  cho bit truyện ⇒ không chọn lại cho nhân vật lịch sử.
- Chủ đề đã có ở category khác (Mặt Trời, Cầu vồng…) ⇒ **né**, chọn chủ đề
  thật sự mới cho pack của bạn.

Ví dụ cách kiểm (one-off — chạy rồi bỏ, không lưu):

```bash
python3 - <<'EOF'
import json, glob
mine = json.load(open('assets/data/packs/<file-pack-cua-ban>.json'))
old = json.load(open('assets/data/starter_pack.json'))
for f in glob.glob('assets/data/packs/*.json'):
    old += [b for b in json.load(open(f)) if b['id'] != f.split('/')[-1]]
ids = {b['id'] for b in old}; names = {b['name_vi'] for b in old}
for b in mine:
    assert b['id'] not in ids, f"TRÙNG ID: {b['id']}"
    assert b['name_vi'] not in names, f"TRÙNG TÊN: {b['name_vi']}"
print("TRÙNG TÊN/ID: KHÔNG ✓")
EOF
```

### 5.2 Bảng lỗi hay gặp (từ nghiệm thu thật)

| # | Lỗi | Vì sao bị reject | Cách tránh |
|---|---|---|---|
| 1 | **Trùng tên/id** bit khác (kể cả bí danh) | validator [2] FAIL | One-off mục 5.1 trước khi chốt |
| 2 | **Ảnh sai kích thước** (không 1024²), nền không trắng, chủ thể quá nhỏ | validator [3] FAIL / audit chấm lại | Đo PIL sau generate; chủ thể ≥55% (nhắm 60–65%) |
| 3 | **Đường dẫn ảnh lệch** (id ≠ tên file, thiếu `<realm>/<category>/`, ghi nhầm `assets/bits/` thay vì `assets/tier2/bits/`) | validator [4] FAIL | Copy nguyên `image` từ `id`; pack mới → luôn `assets/tier2/bits/...` |
| 4 | **Xưng danh sai định dạng** (thiếu Bước 0, sai kiểu dấu `—`, lệch tên nhánh) | guard [6] ⇒ REJECT | Câu `EM NHẬN <MÃ> — nhánh <nhánh>` nguyên văn, đầu log |
| 5 | **Level sai** (thiếu 1 trong 1/2/3, level trùng, fact rỗng) | validator [6] FAIL | Đúng 3 chương, level 1→2→3 mỗi cái 1 lần |
| 6 | **`audio_vi` sai quy ước** (trỏ file không có, không phải `.mp3` trong `assets/audio/bits/`) | validator [5] FAIL | Để `null` |
| 7 | **`created_at` sai ISO** | validator [7] WARN | `2026-12-10T00:00:00Z` |
| 8 | **Sửa file nam châm** (starter, pubspec, README, kanban, MAILBOX, TASK-PACKS, AGENT-SYNC, lib/, scripts/, workflows, log agent khác) | REJECT bất chấp CI xanh | Chỉ tạo: pack JSON + 10 ảnh + log của mình |
| 9 | **Đọc nhầm hòm** (hòm HUB vs nội bộ) | sai việc ngay từ đầu | `head -3` dòng `type=` trước khi hành động |
| 10 | **Đẩy lẻ tẻ / >5 commit / push khi PR đã mở** | mất kỷ luật lịch sử | Gom `reset --soft` + 1 lần `push --force-with-lease` |

---

## 6. Nguồn tham chiếu & phạm vi file

### ĐỌC được (tham khảo)

- `docs/project/TASK-PACKS.md` — prompt chi tiết từng PACK (**đọc thôi — CẤM
  sửa**; file nam châm của cổng).
- `docs/project/MAILBOX.md` — hòm thư nội bộ, quy trình 7 bước.
- `docs/PRD_v4.md` — quyết định D8 (facts 1–3) + §3.3 công thức theo realm.
- `docs/project/AGENT-SYNC.md` — trạng thái việc (cổng ghi).
- `docs/project/agent-logs/his014.md` — nguyên tắc đạo cụ v3 cho ảnh.
- `docs/project/audit/BAO-CAO-ANH-TIER2.md` — chuẩn "chỉ ảnh đẹp".
- `tool/validate_packs.py` — đọc docstring để biết validator kiểm gì.

### CẤM sửa (file nam châm — chỉ CỔNG được sửa)

`starter_pack.json` · `TASK-PACKS.md` · `MAILBOX.md` · `AGENT-SYNC.md` ·
`kanban.md` · `README.md` · `pubspec.yaml` · `lib/**` · `scripts/**` ·
`.github/workflows/**` · log của agent khác · `docs/hub/HUB-MAILBOX.md`

### Phạm vi của một pack (đúng 3 thứ)

1. `assets/data/packs/<tên>_10.json` — 10 bit schema 9 field.
2. 10 ảnh `.webp` trong `assets/tier2/bits/<realm>/<category>/`.
3. Log riêng `docs/project/agent-logs/<tên>.md` (dòng đầu = Bước 0).

---

## 7. Log — commit — PR — CI

### 7.1 Log

- File: `docs/project/agent-logs/<tên-ngắn>.md`, dòng **đầu tiên** là câu
  Bước 0 nguyên văn (xem 1.2).
- Nội dung tối thiểu: mã việc + nhánh + kết quả kiểm 3 lớp; danh sách 10 bit
  (id ↔ tên); ghi chú ảnh; kết quả tự kiểm; mục **`CẦN GATEWAY`** (những việc
  cổng làm khi nghiệm thu: hợp nhất pack vào starter, synth MP3, thêm
  `RealmInfo`/nhãn category nếu realm/category mới, bump version, cập nhật
  bảng); (tuỳ chọn) `HÀNG ĐỢI TIẾP: <MÃ>`.

### 7.2 Commit

- Commit **đầu tiên**: `DOC-…` / `<MÃ VIỆC>: khai báo + khung log`.
- Commit nội dung: `<MÃ VIỆC>: thêm pack 10 bits <tên> (realm/category) + 10 ảnh WebP`.
- Tổng **≤5 commit chính** — gom bằng `reset --soft` (mục 1.5).

### 7.3 PR

- Vào nhánh cổng **`arena/f249f525-microview`**, tiêu đề **bắt đầu bằng mã
  việc** (vd: `DOC-041-DATAGUIDE: …`).
- PR khai báo mở **sớm ngay khi nhận** — đừng chờ xong nội dung mới mở.

### 7.4 Tự kiểm trước khi chờ CI

```bash
python3 tool/test_ma_viec_guard.py    # 14/14 PASS
python3 tool/ma_viec_guard.py         # mã việc khớp lệnh 4 chỗ
python3 tool/validate_packs.py        # 0 FAIL (đọc starter + các pack)
# + one-off kiểm trùng tên/id (mục 5.1) + đo ảnh (mục 3.3)
```

CI phải xanh (`analyze` + `test`) rồi mới ghi trạng thái; CI đỏ ⇒ ghi
`🔴 CI đỏ` + tên job, không được ghi ✅.

---

**Tóm lại một dòng:** nhận thư sớm → khai Bước 0 → kiểm 3 lớp → 10 bit
schema 9 field (audio `null`, facts 1–3 mỗi cái 1 câu) → 10 ảnh 1024² nền
trắng chủ thể ~60–65% không chữ → one-off kiểm trùng + đo ảnh → log +
`CẦN GATEWAY` → commit gọn (≤5) → PR vào nhánh cổng → CI xanh → chờ
rebase-merge.
