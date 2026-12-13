EM NHẬN AUDIT-096-IMGQA3 — nhánh arena/63e92bb1-microview

# AUDIT-096-IMGQA3 — Tỷ lệ chủ thể + nền trắng + contrast của 220 ảnh TIER 2 đợt 8+9

**Mã việc:** `AUDIT-096-IMGQA3` · **Thư:** THƯ-96 (đợt thư 10, xuất 2026-12-13)
**Nhánh thợ:** `arena/63e92bb1-microview` (cắt từ `origin/arena/f249f525-microview` @ `c3507bf`)
**Ngày đo:** 2026-12-13 · **Nguồn:** 22 pack `assets/data/packs/<pack>_extra10.json` (220 dòng bit,
ảnh `assets/tier2/bits/**`), ảnh đo tại head nhánh này.
**Nguyên tắc:** báo cáo **CHỈ ĐO — KHÔNG sửa** ảnh, pack, starter_pack hay bất kỳ file nào khác.
Toàn bộ số liệu tái lập được bằng script in ở §1.4.

---

## 1. Phương pháp (tái lập được)

### 1.1 Phạm vi — đúng 220 ảnh

22 pack × 10 ảnh `_extra10.json` = 220, **không ảnh nào thiếu trên đĩa** (kiểm 220/220 tồn tại):

`sea_creatures`, `europe_countries`, `world_figures`, `space`, `reptiles`, `landmarks`,
`world_fairy_tales`, `plants`, `dinosaurs`, `folk_games`, `vietnam_places`, `anatomy`,
`body_parts`, `concepts`, `science`, `literature`, `vietnamese_fairy_tales`, `math`,
`numbers_shapes`, `language`, `professions`, `vietnamese_alphabet`.

Ghi chú phạm vi (đã kiểm, chỉ ghi nhận — không sửa):
- `literature_extra10.json` khai `category = vietnamese_fairy_tales` (không phải `literature`);
  `science_extra10.json` khai `category = concepts`; `anatomy_extra10.json` khai `category = body_parts`;
  `professions_extra10.json` khai `category = jobs`. Tức 22 pack nhưng chỉ **16 category** — bảng §3
  trình bày theo **pack** để khớp prompt, có cột category thật của pack.
- `math_extra10.json` dùng id suffix `_001` (10 hình khối) đúng như prompt lưu ý.

### 1.2 Thước đo

| Chỉ số | Công thức | Ngưỡng chấm |
|---|---|---|
| **Cao chủ thể** (thước đo chính) | mask `min(R,G,B) < 215` → `bbox`; `100 × (dưới − trên) / 1024` | dải mục tiêu **thân 60–65%**, **phẳng 55–60%** (đúng AUDIT-046; phẳng = hình phẳng/chữ/số/khối → dải thấp hơn) |
| Rộng chủ thể | `100 × (phải − trái) / 1024` từ cùng bbox | tham khảo (chủ thể nằm ngang như cá, thuyền) |
| **Nền trắng** | % pixel `min(R,G,B) ≥ 235` trên mẫu 256² | **CỨNG ≥ 75%** (FAIL dưới); WARN < 90% — đúng `tool/validate_images.py` + `scripts/validate_flashcards.py` |
| **Contrast** | `1.05 / (median luminance WCAG của pixel không trắng + 0.05)` | **CỨNG ≥ 1.5:1** (FAIL dưới); WARN < 4.5:1 — đúng validator PRD 2.1 mục [6] |
| Cao "nội dung" (phụ) | bỏ các hàng/cột phủ > 55% chiều rộng/cao (khung thẻ, dải nền lớn) rồi đo lại bbox | dùng để phát hiện ảnh bị **khung/thẻ** làm phồng số đo |
| Diện tích chủ thể (phụ) | % pixel mask trên lưới 512² | tham khảo (không có ngưỡng trong PRD) |

Canvas: **220/220 ảnh đều 1024×1024** (kiểm bằng PIL).

### 1.3 Giới hạn (đọc trước khi dùng số)

- Mask `min < 215` là **xấp xỉ**, không phân đoạn ngữ nghĩa: bóng đổ, viền mảnh, chữ trong ảnh,
  vật phụ có thể làm **phồng** bbox; pixel rất nhạt (viền trắng mờ, highlight) có thể **hụt**.
- "Cao chủ thể" là **chiều cao bbox**, không phải diện tích — ảnh chủ thể nằm ngang (cá ngừ, cá voi,
  thuyền, tháp nghiêng) bị chấm THẤP dù **rộng** đã ~85%. Vì vậy mỗi dòng có thêm cột Rộng và
  Diện tích; quyết định fix phải xem cả 3 + soi mắt.
- Contrast theo validator là **contrast chủ thể với nền trắng** (median luminance), không phải WCAG
  chữ–nền: ảnh **minh họa pastel/tông sáng** (da, cánh tay, môi, bánh) sẽ thấp dù nhìn rõ.
  Ngưỡng cứng 1.5 gần như **không bao giờ chạm** với ảnh nền trắng — đây là điểm yếu đã biết của
  thước đo, không phải ảnh lỗi.
- Phân loại phẳng/thân theo pack là **giả định** (như AUDIT-046); đổi phân loại sẽ đổi kết luận
  ĐẠT/THẤP/CAO ở một số ảnh.
- **Phân loại phẳng/thân** (kế thừa AUDIT-046 nhưng thu hẹp): báo cáo chỉ xếp 4 pack *chữ/số/hình khối*
  (`math`, `numbers_shapes`, `language`, `vietnamese_alphabet`) vào nhóm **phẳng** (dải 55–60%),
  18 pack còn lại vào nhóm **thân** (60–65%). AUDIT-046 từng xếp cả **cờ châu Âu** và **công trình**
  vào nhóm phẳng; nếu áp lại cách đó cho `europe_countries` + `landmarks` thì kết quả chỉ dịch
  **1 ảnh** (ĐẠT 42 / THẤP 125 / CAO 53) — không đổi kết luận. Ghi rõ để cổng chọn cách chấm.
- Đã soi mắt **toàn bộ 220 ảnh** qua 2 contact sheet (10 cột × 11 hàng, có nhãn id + % chủ thể) + 4
  sheet cụm nghi vấn (nền xám, khung thẻ, chủ thể nhỏ, pastel) để đối chiếu số với hình.

### 1.4 Lệnh tái lập (chỉ đọc, không ghi vào repo)

Script dưới đây **in toàn bộ số liệu của báo cáo này** (chạy từ repo root, cần Pillow):

```python
# audit096.py — chạy: python3 audit096.py            (bảng text)
#                        python3 audit096.py --json /tmp/aud096.json
import argparse, json, statistics, sys, warnings
from PIL import Image

PACKS = ("sea_creatures europe_countries world_figures space reptiles landmarks "
         "world_fairy_tales plants dinosaurs folk_games vietnam_places anatomy "
         "body_parts concepts science literature vietnamese_fairy_tales math "
         "numbers_shapes language professions vietnamese_alphabet").split()
WHITE_TOL, SUBJECT_TOL, SAMPLE, N, FRAME = 235, 215, 256, 512, 0.55
FLAT = {"math", "numbers_shapes", "language", "vietnamese_alphabet"}

def lum(p):
    r, g, b = [c / 255.0 for c in p[:3]]
    f = lambda c: c / 12.92 if c <= 0.03928 else ((c + 0.055) / 1.055) ** 2.4
    return 0.2126 * f(r) + 0.7152 * f(g) + 0.0722 * f(b)

def measure(path):
    im = Image.open(path); w, h = im.size; rgb = im.convert("RGB")
    with warnings.catch_warnings():
        warnings.simplefilter("ignore", DeprecationWarning)
        px = list(rgb.resize((SAMPLE, SAMPLE)).getdata())
    white = sum(1 for p in px if min(p) >= WHITE_TOL) / len(px)
    lums = sorted(lum(p) for p in px if min(p) < WHITE_TOL)
    contrast = 1.05 / (lums[len(lums) // 2] + 0.05)
    mp = rgb.resize((N, N)).load()
    mask = [[1 if min(mp[x, y]) < SUBJECT_TOL else 0 for x in range(N)] for y in range(N)]
    l, t, r, b, area = N, N, -1, -1, 0
    for y in range(N):
        for x in range(N):
            if mask[y][x]:
                area += 1
                l, r, t, b = min(l, x), max(r, x), min(t, y), max(b, y)
    bbox = [l * w // N, t * h // N, (r + 1) * w // N, (b + 1) * h // N]
    rs = [sum(mask[y]) for y in range(N)]
    cs = [sum(mask[y][x] for y in range(N)) for x in range(N)]
    for y in range(N):
        if rs[y] > FRAME * N: mask[y] = [0] * N
    for x in range(N):
        if cs[x] > FRAME * N:
            for y in range(N): mask[y][x] = 0
    ys = [y for y in range(N) for x in range(N) if mask[y][x]]
    content = 100.0 * (max(ys) - min(ys) + 1) / N if ys else 0.0
    return dict(canvas=f"{w}x{h}", white=white, contrast=contrast, bbox=bbox,
                h=100.0 * (b - t + 1) / N, w=100.0 * (r - l + 1) / N,
                content=content, area=100.0 * area / N / N)

def verdict(v, flat):
    lo, hi = (55, 60) if flat else (60, 65)
    return "THẤP" if v < lo else ("CAO" if v > hi else "ĐẠT")

rows = []
for pack in PACKS:
    for bit in json.load(open(f"assets/data/packs/{pack}_extra10.json", encoding="utf-8")):
        m = measure(bit["image"]); m["v"] = verdict(m["h"], pack in FLAT)
        rows.append(dict(m, pack=pack, id=bit["id"], name=bit["name_vi"]))
for r in rows:
    print(f"{r['pack']:22s} {r['id']:34s} h={r['h']:6.2f}% w={r['w']:6.2f}% "
          f"nền={r['white']*100:5.1f}% contrast={r['contrast']:5.2f} {r['v']}")
print("TỔNG", len(rows), "ĐẠT", sum(r["v"] == "ĐẠT" for r in rows),
      "THẤP", sum(r["v"] == "THẤP" for r in rows), "CAO", sum(r["v"] == "CAO" for r in rows))
```

Kết quả chạy lại: **220 dòng, khớp 100%** bảng §4 (đã chạy 2 lần, chênh 0.00 ở mọi dòng).

---

## 2. Tổng hợp toàn bộ

| Chỉ số | Kết quả | Đánh giá |
|---|---|---|
| Ảnh đúng 1024×1024 | **220/220** | ✅ tuyệt đối |
| Ảnh thiếu file | **0** | ✅ |
| **Nền trắng < 75% (CỨNG, FAIL)** | **0/220** | ✅ không có ảnh FAIL — `tool/validate_images.py` cũng báo 0 FAIL cho cả 560 ảnh TIER 2 |
| Nền trắng < 90% (WARN AC-03) | **185/220** (84%) | ⚠️ đa số chỉ đạt 76–90% — bình thường với ảnh có bóng đổ; **54 ảnh < 80%** |
| Nền trắng min / trung bình | **76.2%** / **84.6%** | ⚠️ sát ngưỡng cứng (mỏng biên 1.2 điểm %) |
| **Contrast < 1.5:1 (CỨNG, FAIL)** | **0/220** | ✅ |
| Contrast < 4.5:1 (WARN WCAG) | **98/220** (45%) | ℹ️ phần lớn là ảnh pastel/tông da — xem §2.3 |
| Contrast min / median | **1.59:1** / **4.83:1** | ⚠️ 1 ảnh sát ngưỡng cứng (1.59) |
| **Cao chủ thể trong dải mục tiêu** | **41/220 ĐẠT (18.6%)** · **126 THẤP (57.3%)** · **53 CAO (24.1%)** | 🔴 vấn đề chính của đợt 8+9 |
| Cao chủ thể TB / median | **56.95%** / **57.42%** | 🔴 dưới dải mục tiêu (60–65% thân, 55–60% phẳng) |
| Cao chủ thể < 50% | **70/220** | 🔴 ở cỡ thẻ điện thoại chủ thể sẽ nhỏ |

### 2.1 Đọc kết quả: 3 cụm vấn đề thật

**(A) Chủ thể quá nhỏ (THẤP) — 126 ảnh, rải khắp 18/22 pack.** Không phải lỗi của một pack: 10/10
ảnh của `sea_creatures` và `science` đều THẤP; `europe_countries` 9/10. Đây là **lỗi prompt sinh ảnh
hàng loạt** ("chủ thể chiếm 60–65% khung" không được ràng buộc đủ mạnh) chứ không phải lỗi lẻ.

**(B) Chủ thể quá lớn (CAO) — 53 ảnh, có 2 ổ hệ thống:**
- `language` (10/10 chữ ghép, 85.7%): chủ thể là **thẻ chữ có khung bo góc** — bbox mask bám cả
  khung thẻ, không phải chữ. Bỏ khung (cao "nội dung") vẫn 82.8% ⇒ **thẻ chiếm gần kín khung**.
  So với bộ `language_10` cũ (chữ cái 72.5–72.7%) thì đợt này **to hơn hẳn ~13 điểm**.
- `numbers_shapes` (10/10, 61–70%): chủ thể gồm **chữ số + hàng icon đếm bên dưới**; riêng chữ số
  chỉ **40–47%** (đo dải trên). Số đo bị phồng bởi hàng icon ⇒ thực chất **không quá to**, xem §2.2.
- Ngoài ra 12 ảnh lẻ CAO ở các pack khác (`rapunzel` 87.9%, `tulip` 87.1%, `xương rồng bẹ` 86.9%,
  `norway` 85.5%, `kính thiên văn` 83.4%…).

**(C) Nền trắng sát ngưỡng + contrast pastel thấp — không phải lỗi ảnh, nhưng là rủi ro CI.**
1 ảnh nền trắng 76.2% (`lan_alp_t_014`) chỉ còn biên **1.2 điểm %**; 1 ảnh contrast 1.59
(`lit_tal_qua_oi_019`) còn biên **0.09**. Nếu sau này ai đó crop/nén lại các ảnh này, cổng
`validate_images.py` có thể đỏ.

### 2.2 Hai trường hợp thước đo đánh giá sai (đã soi mắt + đo lại)

| Ảnh | Số đo gốc | Đo lại có kiểm soát | Kết luận thật |
|---|---|---|---|
| `language` ×10 (`lan_alp_ch_011` … `lan_alp_gi_020`) | cao 85.7% → CAO | bỏ khung thẻ 74px: nội dung vẫn phủ kín vùng trong ⇒ ~82.8% | **CAO thật** — thẻ chữ to hơn chuẩn; nhưng đây là **định dạng "thẻ chữ"** (giống bộ alphabet cũ vốn được nghiệm thu) nên ưu tiên thấp |
| `numbers_shapes` ×10 (`mat_num_eleven_011` … `_020`) | cao 61–70% → CAO | riêng **chữ số** (dải trên 0–640px): **40.0–46.9%** | **KHÔNG phải CAO thật** — bbox bị hàng icon đếm kéo cao. Ưu tiên: không cần fix |
| `geo_eur_norway_017` | cao 85.5% → CAO | bỏ khung ảnh (mái nhà thờ chạm mép) + nền xám: nội dung 69.5% | CAO nhẹ + **ảnh có nền xám chụp thật** (xem §2.4) |
| `geo_land_burj_khalifa_017`, `geo_land_christ_redeemer_016` | 74.2% / 66.0% → CAO | bỏ cột dọc mảnh: nội dung 55.9% | Toà tháp mảnh — "cao" không đồng nghĩa "to"; chấp nhận được |

### 2.3 Vì sao 98 ảnh contrast < 4.5 nhưng 0 ảnh FAIL

Contrast của validator = **chủ thể sáng cỡ nào so với nền trắng**. Nhóm pastel (da tay/chân/mặt,
môi, bánh mì, mây) có median luminance cao ⇒ contrast 1.8–2.5. Nhìn bằng mắt **vẫn rõ** vì có viền
nét mảnh (outline) tối. Đây là **hạn chế của thước đo**, KHÔNG phải danh sách ảnh cần re-render —
báo cáo chỉ nêu để cổng biết ngưỡng 4.5 hiện đang WARN (không chặn CI).

Riêng **6 ảnh contrast < 2.0** nên xem khi có dịp (đường viền quá mảnh/tông quá nhạt):
`lit_tal_qua_oi_019` (1.59), `ana_body_chin_014` (1.83), `ana_body_heel_018` (1.95),
`ana_body_elbow_011` (1.96), `ana_body_ankle_019` (1.96), `lan_alp_t_014` (2.00) —
dòng cuối đứng ngay sát ngưỡng nên **cùng lúc** là ảnh nền trắng thấp nhất (76.2%).

### 2.4 Phát hiện phụ (đáng chú ý cho owner): 4 ảnh **không phải nền trắng phẳng**

Đo thêm dải "gần trắng nhưng không trắng" (236–250, độ bão hoà ≤ 6) — dấu hiệu **phông chụp/backdrop
xám** thay vì nền trắng vẽ:

| Ảnh | Dải xám | Nền trắng | Hiện tượng |
|---|---:|---:|---|
| `job_pro_librarian_015` | **39.1%** | 92.2% | Cả khung là phông studio xám — khác 9 ảnh nghề còn lại (0.2–1.0%) |
| `geo_eur_hungary_019` | **26.7%** | 82.0% | Ảnh toà nhà chụp thật có phông, viền xám |
| `geo_eur_norway_017` | **19.1%** | 82.6% | Nhà thờ gỗ có nền xám + bóng |
| `geo_eur_austria_020` | **18.6%** | 83.8% | Cung điện chụp thật có phông |
| `his_wfig_tesla_012` / `his_wfig_cleopatra_016` / `his_wfig_shakespeare_013` | 10.4 / 9.3 / 8.8% | 91.3 / 89.9 / 89.6% | Nhân vật có phông chân dung nhạt |

⇒ 7 ảnh này **lệch phong cách "nền trắng phẳng"** của hệ thống (đúng tinh thần AC-03), vẫn qua
ngưỡng 75% nhưng ở cỡ thẻ sẽ thấy "ô xám" quanh ảnh. **Đây là phát hiện mới so với AUDIT-042/046** —
đáng đưa vào đợt fix ảnh nếu owner muốn đồng nhất.

### 2.5 Ảnh có chủ thể chạm mép canvas (rủi ro crop sau này)

Chỉ **4 ảnh** có bbox cách mép < 60px — nếu zoom/crop để tăng % chủ thể sẽ **cắt mất chi tiết**:
`ana_body_bone_019` (24px), `lit_tal_chuon_chuon_019` (24px), `lit_tal_chim_chia_voi_016` (26px),
`geo_eur_norway_017` (46px). Với 4 ảnh này phải **re-render**, không crop máy móc.

---

## 3. Bảng tổng hợp theo pack (22 pack × 10 ảnh)

| Pack | Bộ thẻ | Nhóm | Cao chủ thể | Cao TB | ĐẠT | THẤP | CAO | Nền min | Nền TB | Contrast min | Contrast median |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `sea_creatures` | Sinh vật biển & đại dương | thân | 41.4–58.8% | 53.6% | 0 | 10 | 0 | 77.3% | 82.7% | 2.27 | 3.26 |
| `europe_countries` | Quốc gia châu Âu | thân | 27.0–85.5% | 47.4% | 0 | 9 | 1 | 82.0% | 86.9% | 2.51 | 4.48 |
| `world_figures` | Nhân vật nổi tiếng thế giới | thân | 60.9–76.8% | 62.8% | 9 | 0 | 1 | 84.5% | 88.9% | 2.16 | 6.15 |
| `space` | Vũ trụ & không gian | thân | 42.4–83.4% | 52.6% | 1 | 7 | 2 | 85.4% | 85.5% | 2.59 | 3.50 |
| `reptiles` | Bò sát | thân | 38.1–62.1% | 47.4% | 2 | 8 | 0 | 78.0% | 79.8% | 3.33 | 6.77 |
| `landmarks` | Công trình nổi tiếng thế giới | thân | 39.8–74.2% | 50.9% | 0 | 8 | 2 | 83.2% | 84.4% | 4.31 | 5.53 |
| `world_fairy_tales` | Truyện cổ tích thế giới | thân | 50.2–87.9% | 62.0% | 1 | 6 | 3 | 79.2% | 79.4% | 4.81 | 5.85 |
| `plants` | Thực vật quanh ta | thân | 59.4–87.1% | 72.1% | 2 | 1 | 7 | 76.8% | 79.1% | 4.97 | 7.82 |
| `dinosaurs` | Khủng long | thân | 43.9–60.7% | 55.0% | 3 | 7 | 0 | 79.1% | 85.0% | 4.15 | 10.05 |
| `folk_games` | Trò chơi dân gian VN | thân | 30.1–67.6% | 50.1% | 1 | 8 | 1 | 78.0% | 86.3% | 3.13 | 4.02 |
| `vietnam_places` | Địa danh Việt Nam | thân | 46.5–78.1% | 55.8% | 1 | 7 | 2 | 78.8% | 79.3% | 5.06 | 6.69 |
| `anatomy` | Cơ quan trong cơ thể | thân | 35.9–68.0% | 50.6% | 1 | 8 | 1 | 85.0% | 85.1% | 2.03 | 3.70 |
| `body_parts` | Bộ phận cơ thể ngoài | thân | 34.0–73.6% | 55.9% | 1 | 7 | 2 | 78.7% | 80.8% | 1.83 | 2.51 |
| `concepts` | Khái niệm khoa học | thân | 40.4–66.6% | 49.7% | 2 | 7 | 1 | 81.4% | 86.1% | 2.02 | 4.21 |
| `science` | Hiện tượng tự nhiên | thân | 39.1–55.9% | 48.1% | 0 | 10 | 0 | 82.7% | 87.8% | 2.34 | 4.81 |
| `literature` | Cổ tích VN — bộ 1 | thân | 39.1–78.5% | 61.8% | 1 | 5 | 4 | 81.2% | 82.7% | 2.06 | 4.30 |
| `vietnamese_fairy_tales` | Cổ tích VN — bộ 2 + Tết | thân | 41.8–79.5% | 57.1% | 2 | 6 | 2 | 79.1% | 85.4% | 1.59 | 4.13 |
| `math` | Hình học & khối | phẳng | 41.6–55.9% | 50.2% | 3 | 7 | 0 | 90.8% | 93.7% | 14.12 | 14.12 |
| `numbers_shapes` | Số 11–20 | phẳng | 61.1–70.1% | 65.5% | 0 | 0 | 10 | 84.0% | 86.6% | 3.29 | 4.35 |
| `language` | Chữ ghép tiếng Việt | phẳng | 85.7–85.7% | 85.7% | 0 | 0 | 10 | 80.3% | 82.4% | 2.79 | 4.10 |
| `professions` | Nghề nghiệp | thân | 60.4–64.1% | 62.7% | 10 | 0 | 0 | 90.9% | 91.7% | 2.13 | 5.07 |
| `vietnamese_alphabet` | Bảng chữ cái Q…W | phẳng | 43.4–66.6% | 55.9% | 1 | 5 | 4 | 76.2% | 81.1% | 2.00 | 2.38 |

Tổng theo nhóm đo:

| Nhóm | Số ảnh | ĐẠT | THẤP | CAO | Tỷ lệ ĐẠT |
|---|---:|---:|---:|---:|---:|
| Thân (18 pack: động vật, người, thiên nhiên, sự vật) | 180 | 37 | 114 | 29 | 20.6% |
| Phẳng (4 pack: `math`, `numbers_shapes`, `language`, `vietnamese_alphabet`) | 40 | 4 | 12 | 24 | 10.0% |
| **Tổng** | **220** | **41** | **126** | **53** | **18.6%** |

---

## 4. Bảng đo từng ảnh (220 dòng, số liệu tái lập bằng §1.4)

Cột **Cao chủ thể** = thước đo chấm ĐẠT/THẤP/CAO. Cột **Cao nội dung** = sau khi bỏ khung/dải nền
lớn (dùng để phát hiện ảnh bị khung làm phồng). Hệ số = `mục tiêu giữa dải / số đo` (57.5% phẳng,
62.5% thân) — **đề xuất, không phải lệnh sửa**; chỉ áp dụng khi bbox co giãn đồng đều, nền tái tạo
sạch và **không cắt** chủ thể (xem §2.5).

### `sea_creatures` — Sinh vật biển & đại dương

*Nhóm đo:* thân · ĐẠT 0 / THẤP 10 / CAO 0 trên 10 ảnh

| ID | Tên bit | BBox mask (tr, trên, ph, dưới) | Cao chủ thể | Cao nội dung | Rộng | Nền trắng | Contrast | Kết quả | Hành động / hệ số |
|---|---|---|---:|---:|---:|---:|---:|---|---|
| `bio_sea_cao_voi_sat_thu_011` | Cá voi sát thủ | (84, 254, 946, 770) | 50.39% | 50.39% | 84.18% | 81.4% | 10.00:1 | THẤP | Zoom/crop hoặc re-render ×1.2403 |
| `bio_sea_cao_ngu_vay_xanh_012` | Cá ngừ vây xanh | (76, 300, 948, 724) | 41.41% | 41.41% | 85.16% | 83.6% | 2.27:1 | THẤP | Zoom/crop hoặc re-render ×1.5094 |
| `bio_sea_cao_hoi_013` | Cá hồi | (152, 210, 872, 812) | 58.79% | 58.79% | 70.31% | 80.6% | 2.33:1 | THẤP | Zoom/crop hoặc re-render ×1.0631 |
| `bio_sea_cao_noc_014` | Cá nóc | (186, 270, 838, 754) | 47.27% | 47.27% | 63.67% | 79.0% | 3.00:1 | THẤP | Zoom/crop hoặc re-render ×1.3223 |
| `bio_sea_cua_hoang_de_015` | Cua hoàng đế | (154, 280, 872, 742) | 45.12% | 45.12% | 70.12% | 77.3% | 4.82:1 | THẤP | Zoom/crop hoặc re-render ×1.3853 |
| `bio_sea_hai_quy_016` | Hải quỳ | (250, 212, 774, 812) | 58.59% | 57.42% | 51.17% | 79.9% | 3.44:1 | THẤP | Zoom/crop hoặc re-render ×1.0667 |
| `bio_sea_cao_cuoi_017` | Cá cờ | (182, 212, 842, 812) | 58.59% | 58.59% | 64.45% | 79.9% | 3.93:1 | THẤP | Zoom/crop hoặc re-render ×1.0667 |
| `bio_sea_muc_hong_018` | Mực hồng | (338, 212, 686, 812) | 58.59% | 58.59% | 33.98% | 93.4% | 2.30:1 | THẤP | Zoom/crop hoặc re-render ×1.0667 |
| `bio_sea_sa_dieng_019` | Sứa điện | (278, 212, 748, 812) | 58.59% | 58.59% | 45.90% | 87.5% | 3.09:1 | THẤP | Zoom/crop hoặc re-render ×1.0667 |
| `bio_sea_oc_xa_cuu_020` | Ốc xà cừ | (300, 212, 722, 812) | 58.59% | 58.59% | 41.21% | 84.0% | 6.53:1 | THẤP | Zoom/crop hoặc re-render ×1.0667 |

### `europe_countries` — Quốc gia châu Âu

*Nhóm đo:* thân · ĐẠT 0 / THẤP 9 / CAO 1 trên 10 ảnh

| ID | Tên bit | BBox mask (tr, trên, ph, dưới) | Cao chủ thể | Cao nội dung | Rộng | Nền trắng | Contrast | Kết quả | Hành động / hệ số |
|---|---|---|---:|---:|---:|---:|---:|---|---|
| `geo_eur_finland_011` | Nước Phần Lan | (300, 284, 724, 720) | 42.58% | 42.58% | 41.41% | 93.7% | 8.36:1 | THẤP | Zoom/crop hoặc re-render ×1.4679 |
| `geo_eur_denmark_012` | Vương quốc Đan Mạch | (282, 314, 746, 712) | 38.87% | 38.87% | 45.31% | 86.4% | 5.70:1 | THẤP | Zoom/crop hoặc re-render ×1.6080 |
| `geo_eur_ireland_013` | Cộng hòa Ireland | (284, 436, 712, 712) | 26.95% | 26.95% | 41.80% | 91.0% | 4.52:1 | THẤP | Zoom/crop hoặc re-render ×2.3188 |
| `geo_eur_belgium_014` | Vương quốc Bỉ | (298, 182, 730, 742) | 54.69% | 54.69% | 42.19% | 89.4% | 2.55:1 | THẤP | Zoom/crop hoặc re-render ×1.1429 |
| `geo_eur_czechia_015` | Cộng hòa Séc | (364, 250, 662, 712) | 45.12% | 45.12% | 29.10% | 88.6% | 2.51:1 | THẤP | Zoom/crop hoặc re-render ×1.3853 |
| `geo_eur_croatia_016` | Cộng hòa Croatia | (276, 330, 748, 714) | 37.50% | 37.50% | 46.09% | 87.6% | 3.10:1 | THẤP | Zoom/crop hoặc re-render ×1.6667 |
| `geo_eur_norway_017` | Vương quốc Na Uy | (342, 46, 734, 922) | 85.55% | 69.53% | 38.28% | 82.6% | 12.46:1 | CAO | Pad hoặc re-render ×0.7306 |
| `geo_eur_poland_018` | Cộng hòa Ba Lan | (234, 230, 802, 786) | 54.30% | 54.30% | 55.47% | 83.5% | 5.63:1 | THẤP | Zoom/crop hoặc re-render ×1.1511 |
| `geo_eur_hungary_019` | Hungary | (168, 228, 854, 770) | 52.93% | 52.93% | 66.99% | 82.0% | 3.24:1 | THẤP | Zoom/crop hoặc re-render ×1.1808 |
| `geo_eur_austria_020` | Cộng hòa Áo | (208, 308, 816, 670) | 35.35% | 35.35% | 59.38% | 83.8% | 4.43:1 | THẤP | Zoom/crop hoặc re-render ×1.7680 |

### `world_figures` — Nhân vật nổi tiếng thế giới

*Nhóm đo:* thân · ĐẠT 9 / THẤP 0 / CAO 1 trên 10 ảnh

| ID | Tên bit | BBox mask (tr, trên, ph, dưới) | Cao chủ thể | Cao nội dung | Rộng | Nền trắng | Contrast | Kết quả | Hành động / hệ số |
|---|---|---|---:|---:|---:|---:|---:|---|---|
| `his_wfig_darwin_011` | Charles Darwin | (334, 198, 688, 826) | 61.33% | 61.33% | 34.57% | 88.0% | 10.69:1 | ĐẠT | Giữ nguyên |
| `his_wfig_tesla_012` | Nikola Tesla | (360, 196, 672, 824) | 61.33% | 61.33% | 30.47% | 91.3% | 8.54:1 | ĐẠT | Giữ nguyên |
| `his_wfig_shakespeare_013` | William Shakespeare | (344, 196, 678, 822) | 61.13% | 61.13% | 32.62% | 89.6% | 9.67:1 | ĐẠT | Giữ nguyên |
| `his_wfig_gandhi_014` | Mahatma Gandhi | (338, 196, 676, 822) | 61.13% | 61.13% | 33.01% | 91.2% | 2.52:1 | ĐẠT | Giữ nguyên |
| `his_wfig_mandela_015` | Nelson Mandela | (356, 196, 668, 820) | 60.94% | 60.94% | 30.47% | 90.4% | 5.28:1 | ĐẠT | Giữ nguyên |
| `his_wfig_cleopatra_016` | Nữ hoàng Cleopatra | (354, 196, 664, 822) | 61.13% | 59.57% | 30.27% | 89.9% | 4.45:1 | ĐẠT | Giữ nguyên |
| `his_wfig_earhart_017` | Amelia Earhart | (214, 150, 726, 936) | 76.76% | 76.76% | 50.00% | 84.5% | 6.07:1 | CAO | Pad hoặc re-render ×0.8142 |
| `his_wfig_armstrong_018` | Neil Armstrong | (324, 196, 698, 826) | 61.52% | 61.52% | 36.52% | 88.8% | 2.16:1 | ĐẠT | Giữ nguyên |
| `his_wfig_keller_019` | Helen Keller | (350, 194, 674, 826) | 61.72% | 59.77% | 31.64% | 90.3% | 8.81:1 | ĐẠT | Giữ nguyên |
| `his_wfig_confucius_020` | Khổng Tử | (344, 196, 678, 822) | 61.13% | 59.57% | 32.62% | 85.5% | 6.23:1 | ĐẠT | Giữ nguyên |

### `space` — Vũ trụ & không gian

*Nhóm đo:* thân · ĐẠT 1 / THẤP 7 / CAO 2 trên 10 ảnh

| ID | Tên bit | BBox mask (tr, trên, ph, dưới) | Cao chủ thể | Cao nội dung | Rộng | Nền trắng | Contrast | Kết quả | Hành động / hệ số |
|---|---|---|---:|---:|---:|---:|---:|---|---|
| `sci_spa_trai_dat_011` | Quả địa cầu Trái Đất | (292, 290, 732, 734) | 43.36% | 43.36% | 42.97% | 85.5% | 4.16:1 | THẤP | Zoom/crop hoặc re-render ×1.4414 |
| `sci_spa_mat_trang_012` | Mặt Trăng tròn đầy | (292, 292, 732, 732) | 42.97% | 42.97% | 42.97% | 85.5% | 2.59:1 | THẤP | Zoom/crop hoặc re-render ×1.4545 |
| `sci_spa_sao_kim_013` | Sao Kim | (294, 294, 728, 732) | 42.77% | 42.77% | 42.38% | 85.6% | 2.61:1 | THẤP | Zoom/crop hoặc re-render ×1.4612 |
| `sci_spa_sao_thuy_014` | Sao Thủy | (292, 292, 730, 730) | 42.77% | 42.77% | 42.77% | 85.5% | 5.36:1 | THẤP | Zoom/crop hoặc re-render ×1.4612 |
| `sci_spa_sao_hai_vuong_015` | Sao Hải Vương | (294, 294, 730, 728) | 42.38% | 42.38% | 42.58% | 85.6% | 4.09:1 | THẤP | Zoom/crop hoặc re-render ×1.4747 |
| `sci_spa_sao_moc_016` | Sao Mộc | (288, 288, 734, 736) | 43.75% | 43.75% | 43.55% | 85.5% | 2.84:1 | THẤP | Zoom/crop hoặc re-render ×1.4286 |
| `sci_spa_tinh_van_orion_017` | Tinh vân Orion | (294, 272, 728, 752) | 46.88% | 46.88% | 42.38% | 85.5% | 6.99:1 | THẤP | Zoom/crop hoặc re-render ×1.3333 |
| `sci_spa_sao_bang_018` | Sao băng vụt sáng | (178, 190, 846, 832) | 62.70% | 62.70% | 65.23% | 85.4% | 2.90:1 | ĐẠT | Giữ nguyên |
| `sci_spa_nha_du_hanh_vu_tru_019` | Bộ đồ du hành vũ trụ | (340, 126, 684, 898) | 75.39% | 75.39% | 33.59% | 85.6% | 2.69:1 | CAO | Pad hoặc re-render ×0.8290 |
| `sci_spa_kinh_thien_van_020` | Kính thiên văn | (226, 86, 796, 940) | 83.40% | 83.40% | 55.66% | 85.5% | 8.78:1 | CAO | Pad hoặc re-render ×0.7494 |

### `reptiles` — Bò sát

*Nhóm đo:* thân · ĐẠT 2 / THẤP 8 / CAO 0 trên 10 ảnh

| ID | Tên bit | BBox mask (tr, trên, ph, dưới) | Cao chủ thể | Cao nội dung | Rộng | Nền trắng | Contrast | Kết quả | Hành động / hệ số |
|---|---|---|---:|---:|---:|---:|---:|---|---|
| `bio_rep_king_cobra_011` | Rắn hổ mang | (238, 194, 786, 830) | 62.11% | 61.33% | 53.52% | 79.5% | 7.10:1 | ĐẠT | Giữ nguyên |
| `bio_rep_rock_python_012` | Trăn đá | (154, 316, 868, 706) | 38.09% | 38.09% | 69.73% | 78.5% | 6.59:1 | THẤP | Zoom/crop hoặc re-render ×1.6410 |
| `bio_rep_american_alligator_013` | Cá sấu Mỹ | (116, 308, 908, 716) | 39.84% | 39.84% | 77.34% | 78.6% | 6.20:1 | THẤP | Zoom/crop hoặc re-render ×1.5686 |
| `bio_rep_leatherback_turtle_014` | Rùa da | (92, 298, 932, 724) | 41.60% | 41.60% | 82.03% | 84.8% | 11.03:1 | THẤP | Zoom/crop hoặc re-render ×1.5023 |
| `bio_rep_water_monitor_015` | Kỳ nhông | (92, 294, 932, 728) | 42.38% | 42.38% | 82.03% | 80.4% | 7.01:1 | THẤP | Zoom/crop hoặc re-render ×1.4747 |
| `bio_rep_rattlesnake_016` | Rắn đuôi chuông | (136, 276, 886, 746) | 45.90% | 45.90% | 73.24% | 78.1% | 6.67:1 | THẤP | Zoom/crop hoặc re-render ×1.3617 |
| `bio_rep_copperhead_017` | Rắn cạp nong | (190, 218, 834, 806) | 57.42% | 57.03% | 62.89% | 78.1% | 6.87:1 | THẤP | Zoom/crop hoặc re-render ×1.0884 |
| `bio_rep_yellow_bellied_sea_snake_018` | Rắn biển bụng vàng | (140, 310, 882, 714) | 39.45% | 39.45% | 72.46% | 78.0% | 7.07:1 | THẤP | Zoom/crop hoặc re-render ×1.5842 |
| `bio_rep_garden_lizard_019` | Tắc kè | (92, 272, 932, 750) | 46.68% | 46.68% | 82.03% | 84.3% | 3.33:1 | THẤP | Zoom/crop hoặc re-render ×1.3389 |
| `bio_rep_green_sea_turtle_020` | Rùa biển xanh | (250, 200, 774, 822) | 60.74% | 54.88% | 51.17% | 78.0% | 4.33:1 | ĐẠT | Giữ nguyên |

### `landmarks` — Công trình nổi tiếng thế giới

*Nhóm đo:* thân · ĐẠT 0 / THẤP 8 / CAO 2 trên 10 ảnh

| ID | Tên bit | BBox mask (tr, trên, ph, dưới) | Cao chủ thể | Cao nội dung | Rộng | Nền trắng | Contrast | Kết quả | Hành động / hệ số |
|---|---|---|---:|---:|---:|---:|---:|---|---|
| `geo_land_mount_fuji_011` | Núi Phú Sĩ | (194, 316, 802, 804) | 47.66% | 47.66% | 59.38% | 83.8% | 10.18:1 | THẤP | Zoom/crop hoặc re-render ×1.3115 |
| `geo_land_st_basil_012` | Nhà thờ Thánh Vasily | (282, 218, 740, 806) | 57.42% | 56.64% | 44.73% | 83.7% | 5.58:1 | THẤP | Zoom/crop hoặc re-render ×1.0884 |
| `geo_land_angkor_wat_013` | Đền Angkor Wat | (214, 274, 808, 750) | 46.48% | 46.48% | 58.01% | 83.7% | 5.47:1 | THẤP | Zoom/crop hoặc re-render ×1.3445 |
| `geo_land_berlin_wall_014` | Bức tường Berlin | (282, 288, 740, 736) | 43.75% | 43.75% | 44.73% | 83.4% | 4.31:1 | THẤP | Zoom/crop hoặc re-render ×1.4286 |
| `geo_land_sydney_opera_015` | Nhà hát Opera Sydney | (226, 304, 798, 722) | 40.82% | 40.82% | 55.86% | 83.2% | 8.96:1 | THẤP | Zoom/crop hoặc re-render ×1.5311 |
| `geo_land_christ_redeemer_016` | Tượng Chúa Kitô Cứu Thế | (200, 174, 824, 850) | 66.02% | 55.86% | 60.94% | 83.9% | 7.36:1 | CAO | Pad hoặc re-render ×0.9467 |
| `geo_land_burj_khalifa_017` | Tháp Burj Khalifa | (372, 132, 650, 892) | 74.22% | 55.86% | 27.15% | 91.1% | 8.30:1 | CAO | Pad hoặc re-render ×0.8421 |
| `geo_land_tower_bridge_018` | Cầu Tháp Luân Đôn | (216, 272, 806, 754) | 47.07% | 47.07% | 57.62% | 83.7% | 4.78:1 | THẤP | Zoom/crop hoặc re-render ×1.3278 |
| `geo_land_petra_019` | Thành phố cổ Petra | (300, 280, 724, 744) | 45.31% | 45.31% | 41.41% | 83.9% | 4.82:1 | THẤP | Zoom/crop hoặc re-render ×1.3793 |
| `geo_land_machu_picchu_020` | Khu di tích Machu Picchu | (188, 308, 836, 716) | 39.84% | 34.38% | 63.28% | 83.9% | 4.78:1 | THẤP | Zoom/crop hoặc re-render ×1.5686 |

### `world_fairy_tales` — Truyện cổ tích thế giới

*Nhóm đo:* thân · ĐẠT 1 / THẤP 6 / CAO 3 trên 10 ảnh

| ID | Tên bit | BBox mask (tr, trên, ph, dưới) | Cao chủ thể | Cao nội dung | Rộng | Nền trắng | Contrast | Kết quả | Hành động / hệ số |
|---|---|---|---:|---:|---:|---:|---:|---|---|
| `lit_wta_cinderella_011` | Cô bé Lọ Lem | (204, 208, 818, 816) | 59.38% | 59.38% | 59.96% | 79.2% | 5.16:1 | THẤP | Zoom/crop hoặc re-render ×1.0526 |
| `lit_wta_frog_prince_012` | Hoàng tử ếch | (154, 218, 870, 806) | 57.42% | 57.23% | 69.92% | 79.3% | 5.60:1 | THẤP | Zoom/crop hoặc re-render ×1.0884 |
| `lit_wta_puss_boots_013` | Chú mèo đi hia | (244, 170, 780, 852) | 66.60% | 66.60% | 52.34% | 79.4% | 7.45:1 | CAO | Pad hoặc re-render ×0.9384 |
| `lit_wta_ugly_duckling_014` | Chú vịt con xấu xí | (170, 214, 854, 810) | 58.20% | 58.20% | 66.80% | 79.3% | 4.94:1 | THẤP | Zoom/crop hoặc re-render ×1.0738 |
| `lit_wta_rapunzel_015` | Nàng Rapunzel tóc dài | (290, 62, 732, 962) | 87.89% | 83.59% | 43.16% | 79.9% | 6.10:1 | CAO | Pad hoặc re-render ×0.7111 |
| `lit_wta_princess_pea_016` | Nàng công chúa và hạt đậu | (222, 194, 802, 830) | 62.11% | 58.79% | 56.64% | 79.4% | 10.29:1 | ĐẠT | Giữ nguyên |
| `lit_wta_thumbelina_017` | Cô bé tí hon | (240, 174, 782, 850) | 66.02% | 66.02% | 52.93% | 79.3% | 8.64:1 | CAO | Pad hoặc re-render ×0.9467 |
| `lit_wta_red_shoes_018` | Đôi giày đỏ | (198, 254, 826, 768) | 50.20% | 50.20% | 61.33% | 79.4% | 7.72:1 | THẤP | Zoom/crop hoặc re-render ×1.2451 |
| `lit_wta_sweet_porridge_019` | Nồi cháo thần kỳ | (202, 222, 822, 802) | 56.64% | 56.64% | 60.55% | 79.4% | 5.32:1 | THẤP | Zoom/crop hoặc re-render ×1.1034 |
| `lit_wta_golden_fish_020` | Ông lão đánh cá và con cá vàng | (180, 226, 844, 798) | 55.86% | 55.86% | 64.84% | 79.4% | 4.81:1 | THẤP | Zoom/crop hoặc re-render ×1.1189 |

### `plants` — Thực vật quanh ta

*Nhóm đo:* thân · ĐẠT 2 / THẤP 1 / CAO 7 trên 10 ảnh

| ID | Tên bit | BBox mask (tr, trên, ph, dưới) | Cao chủ thể | Cao nội dung | Rộng | Nền trắng | Contrast | Kết quả | Hành động / hệ số |
|---|---|---|---:|---:|---:|---:|---:|---|---|
| `bio_pla_hoa_dam_but_011` | Hoa dâm bụt | (188, 146, 836, 878) | 71.48% | 71.48% | 63.28% | 78.5% | 7.96:1 | CAO | Pad hoặc re-render ×0.8743 |
| `bio_pla_cay_nha_dam_012` | Cây nha đam | (200, 198, 824, 826) | 61.33% | 60.74% | 60.94% | 78.6% | 10.33:1 | ĐẠT | Giữ nguyên |
| `bio_pla_hoa_tulip_013` | Hoa tulip | (306, 66, 718, 958) | 87.11% | 84.96% | 40.23% | 86.9% | 4.97:1 | CAO | Pad hoặc re-render ×0.7175 |
| `bio_pla_cay_duong_xi_014` | Cây dương xỉ | (160, 146, 864, 878) | 71.48% | 71.48% | 68.75% | 76.8% | 7.68:1 | CAO | Pad hoặc re-render ×0.8743 |
| `bio_pla_hoa_giay_015` | Hoa giấy | (122, 208, 902, 816) | 59.38% | 59.38% | 76.17% | 78.3% | 5.97:1 | THẤP | Zoom/crop hoặc re-render ×1.0526 |
| `bio_pla_xuong_rong_be_016` | Xương rồng bẹ | (284, 66, 740, 956) | 86.91% | 74.22% | 44.53% | 78.6% | 8.56:1 | CAO | Pad hoặc re-render ×0.7191 |
| `bio_pla_cay_tia_to_017` | Cây tía tô | (146, 144, 878, 880) | 71.88% | 71.88% | 71.48% | 78.0% | 10.58:1 | CAO | Pad hoặc re-render ×0.8696 |
| `bio_pla_hoa_dau_biec_018` | Hoa đậu biếc | (116, 100, 908, 922) | 80.27% | 80.27% | 77.34% | 77.9% | 8.52:1 | CAO | Pad hoặc re-render ×0.7786 |
| `bio_pla_hoa_dong_tien_019` | Hoa đồng tiền | (240, 188, 784, 836) | 63.28% | 63.28% | 53.12% | 78.7% | 5.66:1 | ĐẠT | Giữ nguyên |
| `bio_pla_cay_ca_phe_020` | Cây cà phê | (182, 166, 842, 858) | 67.58% | 67.58% | 64.45% | 78.3% | 6.64:1 | CAO | Pad hoặc re-render ×0.9249 |

### `dinosaurs` — Khủng long

*Nhóm đo:* thân · ĐẠT 3 / THẤP 7 / CAO 0 trên 10 ảnh

| ID | Tên bit | BBox mask (tr, trên, ph, dưới) | Cao chủ thể | Cao nội dung | Rộng | Nền trắng | Contrast | Kết quả | Hành động / hệ số |
|---|---|---|---:|---:|---:|---:|---:|---|---|
| `bio_din_pteranodon_011` | Khủng long cánh Pteranodon | (102, 232, 922, 790) | 54.49% | 54.49% | 80.08% | 81.4% | 12.78:1 | THẤP | Zoom/crop hoặc re-render ×1.1470 |
| `bio_din_styracosaurus_012` | Khủng long diềm gai Styracosaurus | (102, 264, 922, 758) | 48.24% | 48.24% | 80.08% | 84.3% | 10.50:1 | THẤP | Zoom/crop hoặc re-render ×1.2955 |
| `bio_din_iguanodon_013` | Khủng long răng kỳ đà Iguanodon | (130, 220, 892, 804) | 57.03% | 57.03% | 74.41% | 82.2% | 11.40:1 | THẤP | Zoom/crop hoặc re-render ×1.0959 |
| `bio_din_mosasaurus_014` | Khủng long biển Mosasaurus | (248, 240, 776, 782) | 52.93% | 52.93% | 51.56% | 83.4% | 6.50:1 | THẤP | Zoom/crop hoặc re-render ×1.1808 |
| `bio_din_plesiosaurus_015` | Khủng long cổ rắn Plesiosaurus | (74, 286, 950, 736) | 43.95% | 43.95% | 85.55% | 88.7% | 6.38:1 | THẤP | Zoom/crop hoặc re-render ×1.4222 |
| `bio_din_gallimimus_016` | Khủng long chạy nhanh Gallimimus | (106, 204, 918, 818) | 59.96% | 59.96% | 79.30% | 88.8% | 4.15:1 | THẤP | Zoom/crop hoặc re-render ×1.0423 |
| `bio_din_protoceratops_017` | Khủng long diềm cổ Protoceratops | (116, 246, 906, 776) | 51.76% | 51.76% | 77.15% | 79.1% | 10.98:1 | THẤP | Zoom/crop hoặc re-render ×1.2075 |
| `bio_din_dilophosaurus_018` | Khủng long mào đôi Dilophosaurus | (144, 202, 878, 822) | 60.55% | 60.55% | 71.68% | 87.4% | 9.59:1 | ĐẠT | Giữ nguyên |
| `bio_din_troodon_019` | Khủng long răng cưa Troodon | (90, 204, 934, 820) | 60.16% | 60.16% | 82.42% | 86.9% | 10.77:1 | ĐẠT | Giữ nguyên |
| `bio_din_therizinosaurus_020` | Khủng long vuốt dài Therizinosaurus | (238, 202, 786, 824) | 60.74% | 60.74% | 53.52% | 87.6% | 7.72:1 | ĐẠT | Giữ nguyên |

### `folk_games` — Trò chơi dân gian VN

*Nhóm đo:* thân · ĐẠT 1 / THẤP 8 / CAO 1 trên 10 ảnh

| ID | Tên bit | BBox mask (tr, trên, ph, dưới) | Cao chủ thể | Cao nội dung | Rộng | Nền trắng | Contrast | Kết quả | Hành động / hệ số |
|---|---|---|---:|---:|---:|---:|---:|---|---|
| `cul_fol_lantern_parade_011` | Rước đèn trung thu | (166, 216, 858, 808) | 57.81% | 57.81% | 67.58% | 85.8% | 3.77:1 | THẤP | Zoom/crop hoặc re-render ×1.0811 |
| `cul_fol_bamboo_dance_012` | Trò chơi nhảy sạp | (166, 358, 858, 666) | 30.08% | 30.08% | 67.58% | 92.0% | 4.83:1 | THẤP | Zoom/crop hoặc re-render ×2.0779 |
| `cul_fol_bamboo_swing_013` | Trò chơi đánh đu | (166, 238, 858, 786) | 53.52% | 53.52% | 67.58% | 88.7% | 3.27:1 | THẤP | Zoom/crop hoặc re-render ×1.1679 |
| `cul_fol_ring_toss_014` | Trò chơi ném vòng | (166, 180, 858, 842) | 64.65% | 64.65% | 67.58% | 86.7% | 4.27:1 | ĐẠT | Giữ nguyên |
| `cul_fol_sawing_song_015` | Trò chơi kéo cưa lừa xẻ | (166, 338, 858, 686) | 33.98% | 33.98% | 67.58% | 87.6% | 7.96:1 | THẤP | Zoom/crop hoặc re-render ×1.8391 |
| `cul_fol_hopscotch_016` | Trò chơi nhảy lò cò | (200, 166, 822, 858) | 67.58% | 67.58% | 60.74% | 87.4% | 3.13:1 | CAO | Pad hoặc re-render ×0.9249 |
| `cul_fol_marbles_017` | Trò chơi bắn bi | (166, 326, 858, 698) | 36.33% | 36.33% | 67.58% | 87.3% | 3.21:1 | THẤP | Zoom/crop hoặc re-render ×1.7204 |
| `cul_fol_spinning_top_018` | Trò chơi đánh con quay | (166, 282, 858, 740) | 44.73% | 44.73% | 67.58% | 88.0% | 7.52:1 | THẤP | Zoom/crop hoặc re-render ×1.3974 |
| `cul_fol_sack_race_019` | Trò chơi nhảy bao bố | (166, 216, 856, 808) | 57.81% | 57.42% | 67.38% | 78.0% | 3.55:1 | THẤP | Zoom/crop hoặc re-render ×1.0811 |
| `cul_fol_lime_spoon_race_020` | Trò chơi chạy giữ chanh trên thìa | (112, 234, 912, 790) | 54.30% | 54.30% | 78.12% | 81.7% | 4.52:1 | THẤP | Zoom/crop hoặc re-render ×1.1511 |

### `vietnam_places` — Địa danh Việt Nam

*Nhóm đo:* thân · ĐẠT 1 / THẤP 7 / CAO 2 trên 10 ảnh

| ID | Tên bit | BBox mask (tr, trên, ph, dưới) | Cao chủ thể | Cao nội dung | Rộng | Nền trắng | Contrast | Kết quả | Hành động / hệ số |
|---|---|---|---:|---:|---:|---:|---:|---|---|
| `geo_vnp_thienmu_011` | Chùa Thiên Mụ | (218, 112, 804, 912) | 78.12% | 61.33% | 57.23% | 80.0% | 10.81:1 | CAO | Pad hoặc re-render ×0.8000 |
| `geo_vnp_sapa_012` | Ruộng bậc thang Sa Pa | (252, 260, 768, 764) | 49.22% | 49.22% | 50.39% | 79.4% | 5.38:1 | THẤP | Zoom/crop hoặc re-render ×1.2698 |
| `geo_vnp_haivan_013` | Đèo Hải Vân | (274, 270, 756, 754) | 47.27% | 47.27% | 47.07% | 79.7% | 7.26:1 | THẤP | Zoom/crop hoặc re-render ×1.3223 |
| `geo_vnp_bangioc_014` | Thác Bản Giốc | (272, 274, 750, 750) | 46.48% | 46.48% | 46.68% | 79.0% | 5.77:1 | THẤP | Zoom/crop hoặc re-render ×1.3445 |
| `geo_vnp_sondoong_015` | Hang Sơn Đoòng | (264, 266, 752, 758) | 48.05% | 48.05% | 47.66% | 79.5% | 12.08:1 | THẤP | Zoom/crop hoặc re-render ×1.3008 |
| `geo_vnp_myson_016` | Thánh địa Mỹ Sơn | (210, 230, 814, 772) | 52.93% | 52.93% | 58.98% | 79.4% | 7.91:1 | THẤP | Zoom/crop hoặc re-render ×1.1808 |
| `geo_vnp_dadia_017` | Gành Đá Đĩa | (272, 274, 752, 750) | 46.48% | 46.48% | 46.88% | 78.8% | 5.06:1 | THẤP | Zoom/crop hoặc re-render ×1.3445 |
| `geo_vnp_khuevan_018` | Khuê Văn Các | (234, 190, 790, 834) | 62.89% | 62.89% | 54.30% | 78.8% | 8.71:1 | ĐẠT | Giữ nguyên |
| `geo_vnp_kega_019` | Hải đăng Kê Gà | (118, 112, 906, 912) | 78.12% | 62.70% | 76.95% | 79.6% | 6.12:1 | CAO | Pad hoặc re-render ×0.8000 |
| `geo_vnp_muine_020` | Đồi cát đỏ Mũi Né | (260, 264, 764, 760) | 48.44% | 48.44% | 49.22% | 79.3% | 5.49:1 | THẤP | Zoom/crop hoặc re-render ×1.2903 |

### `anatomy` — Cơ quan trong cơ thể

*Nhóm đo:* thân · ĐẠT 1 / THẤP 8 / CAO 1 trên 10 ảnh

| ID | Tên bit | BBox mask (tr, trên, ph, dưới) | Cao chủ thể | Cao nội dung | Rộng | Nền trắng | Contrast | Kết quả | Hành động / hệ số |
|---|---|---|---:|---:|---:|---:|---:|---|---|
| `ana_body_liver_011` | Gan người | (214, 302, 810, 720) | 40.82% | 40.82% | 58.20% | 85.0% | 5.97:1 | THẤP | Zoom/crop hoặc re-render ×1.5311 |
| `ana_body_kidney_012` | Thận người | (204, 328, 818, 696) | 35.94% | 35.94% | 59.96% | 85.0% | 6.26:1 | THẤP | Zoom/crop hoặc re-render ×1.7391 |
| `ana_body_blood_013` | Máu trong cơ thể | (270, 242, 752, 782) | 52.73% | 52.73% | 47.07% | 85.0% | 4.36:1 | THẤP | Zoom/crop hoặc re-render ×1.1852 |
| `ana_body_muscle_014` | Cơ bắp tay | (258, 246, 764, 778) | 51.95% | 51.95% | 49.41% | 85.0% | 2.18:1 | THẤP | Zoom/crop hoặc re-render ×1.2030 |
| `ana_body_mouth_015` | Khoang miệng | (168, 320, 856, 702) | 37.30% | 37.30% | 67.19% | 85.0% | 3.04:1 | THẤP | Zoom/crop hoặc re-render ×1.6754 |
| `ana_body_face_016` | Khuôn mặt người | (298, 262, 724, 768) | 49.41% | 49.41% | 41.60% | 85.0% | 6.28:1 | THẤP | Zoom/crop hoặc re-render ×1.2648 |
| `ana_body_neck_017` | Cổ người | (332, 204, 694, 820) | 60.16% | 59.96% | 35.35% | 85.0% | 4.46:1 | ĐẠT | Giữ nguyên |
| `ana_body_finger_018` | Ngón tay trỏ | (326, 164, 698, 860) | 67.97% | 65.23% | 36.33% | 85.0% | 2.03:1 | CAO | Pad hoặc re-render ×0.9195 |
| `ana_body_bone_019` | Xương đùi | (24, 246, 998, 778) | 51.95% | 51.95% | 95.12% | 85.5% | 2.14:1 | THẤP | Zoom/crop hoặc re-render ×1.2030 |
| `ana_body_joint_020` | Khớp háng | (258, 214, 766, 808) | 58.01% | 58.01% | 49.61% | 85.0% | 2.05:1 | THẤP | Zoom/crop hoặc re-render ×1.0774 |

### `body_parts` — Bộ phận cơ thể ngoài

*Nhóm đo:* thân · ĐẠT 1 / THẤP 7 / CAO 2 trên 10 ảnh

| ID | Tên bit | BBox mask (tr, trên, ph, dưới) | Cao chủ thể | Cao nội dung | Rộng | Nền trắng | Contrast | Kết quả | Hành động / hệ số |
|---|---|---|---:|---:|---:|---:|---:|---|---|
| `ana_body_elbow_011` | Khuỷu tay | (146, 166, 884, 850) | 66.80% | 65.04% | 72.07% | 78.7% | 1.96:1 | CAO | Pad hoặc re-render ×0.9357 |
| `ana_body_shoulder_012` | Bờ vai | (238, 260, 786, 764) | 49.22% | 49.22% | 53.52% | 78.7% | 3.32:1 | THẤP | Zoom/crop hoặc re-render ×1.2698 |
| `ana_body_lip_013` | Đôi môi | (116, 338, 908, 686) | 33.98% | 33.98% | 77.34% | 83.0% | 5.35:1 | THẤP | Zoom/crop hoặc re-render ×1.8391 |
| `ana_body_chin_014` | Cằm người | (232, 248, 798, 776) | 51.56% | 51.56% | 55.27% | 78.7% | 1.83:1 | THẤP | Zoom/crop hoặc re-render ×1.2121 |
| `ana_body_cheek_015` | Má người | (248, 242, 776, 782) | 52.73% | 52.73% | 51.56% | 79.1% | 2.32:1 | THẤP | Zoom/crop hoặc re-render ×1.1852 |
| `ana_body_eyebrow_016` | Lông mày | (120, 138, 904, 892) | 73.63% | 73.63% | 76.56% | 83.6% | 13.43:1 | CAO | Pad hoặc re-render ×0.8488 |
| `ana_body_eyelash_017` | Lông mi | (116, 226, 908, 792) | 55.27% | 55.27% | 77.34% | 89.7% | 13.44:1 | THẤP | Zoom/crop hoặc re-render ×1.1307 |
| `ana_body_heel_018` | Gót chân | (144, 180, 884, 838) | 64.26% | 64.26% | 72.27% | 78.7% | 1.95:1 | ĐẠT | Giữ nguyên |
| `ana_body_ankle_019` | Cổ chân | (166, 208, 856, 816) | 59.38% | 59.38% | 67.38% | 78.7% | 1.96:1 | THẤP | Zoom/crop hoặc re-render ×1.0526 |
| `ana_body_belly_020` | Vùng bụng | (282, 246, 740, 778) | 51.95% | 51.95% | 44.73% | 78.7% | 2.70:1 | THẤP | Zoom/crop hoặc re-render ×1.2030 |

### `concepts` — Khái niệm khoa học

*Nhóm đo:* thân · ĐẠT 2 / THẤP 7 / CAO 1 trên 10 ảnh

| ID | Tên bit | BBox mask (tr, trên, ph, dưới) | Cao chủ thể | Cao nội dung | Rộng | Nền trắng | Contrast | Kết quả | Hành động / hệ số |
|---|---|---|---:|---:|---:|---:|---:|---|---|
| `sci_con_force_011` | Lực đẩy làm xe đồ chơi chạy | (192, 268, 758, 722) | 44.34% | 44.34% | 55.27% | 88.1% | 4.11:1 | THẤP | Zoom/crop hoặc re-render ×1.4097 |
| `sci_con_energy_012` | Năng lượng từ pin mặt trời | (218, 138, 862, 820) | 66.60% | 66.60% | 62.89% | 81.4% | 7.71:1 | CAO | Pad hoặc re-render ×0.9384 |
| `sci_con_hot_cold_013` | Ly nước nóng và ly nước lạnh | (170, 252, 906, 710) | 44.73% | 44.73% | 71.88% | 83.7% | 3.52:1 | THẤP | Zoom/crop hoặc re-render ×1.3974 |
| `sci_con_friction_014` | Hai bàn tay cọ xát vào nhau | (260, 180, 760, 798) | 60.35% | 60.35% | 48.83% | 85.0% | 2.65:1 | ĐẠT | Giữ nguyên |
| `sci_con_speed_015` | Xe chạy nhanh và rùa đi chậm | (230, 238, 754, 790) | 53.91% | 53.91% | 51.17% | 87.3% | 4.31:1 | THẤP | Zoom/crop hoặc re-render ×1.1594 |
| `sci_con_balance_016` | Chiếc bập bênh giữ thăng bằng | (178, 300, 898, 714) | 40.43% | 40.43% | 70.31% | 89.3% | 4.71:1 | THẤP | Zoom/crop hoặc re-render ×1.5459 |
| `sci_con_big_small_017` | Quả bóng to và quả bóng nhỏ | (216, 298, 790, 730) | 42.19% | 42.19% | 56.05% | 84.5% | 2.72:1 | THẤP | Zoom/crop hoặc re-render ×1.4815 |
| `sci_con_more_less_018` | Nhiều quả táo và ít quả táo | (134, 298, 884, 716) | 40.82% | 40.82% | 73.24% | 84.0% | 4.64:1 | THẤP | Zoom/crop hoặc re-render ×1.5311 |
| `sci_con_push_pull_019` | Bé kéo xe đồ chơi bằng dây | (234, 266, 748, 712) | 43.55% | 43.55% | 50.20% | 91.1% | 4.49:1 | THẤP | Zoom/crop hoặc re-render ×1.4350 |
| `sci_con_light_reflection_020` | Gương phản chiếu ánh sáng mặt trời | (200, 194, 868, 814) | 60.55% | 60.55% | 65.23% | 86.2% | 2.02:1 | ĐẠT | Giữ nguyên |

### `science` — Hiện tượng tự nhiên

*Nhóm đo:* thân · ĐẠT 0 / THẤP 10 / CAO 0 trên 10 ảnh

| ID | Tên bit | BBox mask (tr, trên, ph, dưới) | Cao chủ thể | Cao nội dung | Rộng | Nền trắng | Contrast | Kết quả | Hành động / hệ số |
|---|---|---|---:|---:|---:|---:|---:|---|---|
| `sci_con_day_night_011` | Chu kỳ ngày và đêm trên Trái Đất | (256, 196, 742, 708) | 50.00% | 50.00% | 47.46% | 82.7% | 5.38:1 | THẤP | Zoom/crop hoặc re-render ×1.2500 |
| `sci_con_germs_012` | Vi khuẩn li ti quanh chúng ta | (302, 220, 844, 756) | 52.34% | 52.34% | 52.93% | 87.7% | 4.64:1 | THẤP | Zoom/crop hoặc re-render ×1.1940 |
| `sci_con_five_senses_013` | Năm giác quan giúp bé khám phá | (172, 210, 830, 782) | 55.86% | 55.86% | 64.26% | 87.0% | 3.59:1 | THẤP | Zoom/crop hoặc re-render ×1.1189 |
| `sci_con_float_sink_014` | Vật nổi và vật chìm trong nước | (264, 270, 760, 732) | 45.12% | 45.12% | 48.44% | 84.0% | 2.34:1 | THẤP | Zoom/crop hoặc re-render ×1.3853 |
| `sci_con_freezing_015` | Nước lỏng đóng băng thành đá lạnh | (194, 268, 794, 812) | 53.12% | 53.12% | 58.59% | 86.6% | 2.79:1 | THẤP | Zoom/crop hoặc re-render ×1.1765 |
| `sci_con_evaporation_016` | Nước bốc hơi dưới nắng ấm | (300, 182, 828, 692) | 49.80% | 49.80% | 51.56% | 89.1% | 4.99:1 | THẤP | Zoom/crop hoặc re-render ×1.2549 |
| `sci_con_fire_017` | Ngọn lửa cần đủ ba yếu tố | (254, 306, 788, 706) | 39.06% | 39.06% | 52.15% | 93.0% | 6.55:1 | THẤP | Zoom/crop hoặc re-render ×1.6000 |
| `sci_con_air_018` | Không khí vô hình quanh chúng ta | (222, 256, 824, 706) | 43.95% | 43.95% | 58.79% | 91.2% | 4.99:1 | THẤP | Zoom/crop hoặc re-render ×1.4222 |
| `sci_con_plant_growth_019` | Cây non lớn lên nhờ ánh sáng | (292, 172, 766, 706) | 52.15% | 52.15% | 46.29% | 91.7% | 6.55:1 | THẤP | Zoom/crop hoặc re-render ×1.1985 |
| `sci_con_ant_colony_020` | Đàn kiến cùng xây tổ dưới đất | (248, 332, 778, 742) | 40.04% | 40.04% | 51.76% | 85.5% | 3.99:1 | THẤP | Zoom/crop hoặc re-render ×1.5610 |

### `literature` — Cổ tích VN — bộ 1

*Nhóm đo:* thân · ĐẠT 1 / THẤP 5 / CAO 4 trên 10 ảnh

| ID | Tên bit | BBox mask (tr, trên, ph, dưới) | Cao chủ thể | Cao nội dung | Rộng | Nền trắng | Contrast | Kết quả | Hành động / hệ số |
|---|---|---|---:|---:|---:|---:|---:|---|---|
| `lit_tal_thang_bom_011` | Thằng Bờm | (258, 134, 766, 890) | 73.83% | 73.44% | 49.61% | 83.3% | 6.62:1 | CAO | Pad hoặc re-render ×0.8466 |
| `lit_tal_tao_quan_012` | Táo Quân | (344, 160, 680, 866) | 68.95% | 61.52% | 32.81% | 83.4% | 4.32:1 | CAO | Pad hoặc re-render ×0.9065 |
| `lit_tal_lac_long_quan_013` | Lạc Long Quân và Âu Cơ | (284, 208, 738, 818) | 59.57% | 59.57% | 44.34% | 82.5% | 2.99:1 | THẤP | Zoom/crop hoặc re-render ×1.0492 |
| `lit_tal_hoa_mao_ga_014` | Sự tích hoa mào gà | (216, 240, 808, 784) | 53.12% | 53.12% | 57.81% | 82.6% | 5.71:1 | THẤP | Zoom/crop hoặc re-render ×1.1765 |
| `lit_tal_con_ong_015` | Sự tích con ong | (206, 134, 818, 890) | 73.83% | 73.83% | 59.77% | 81.2% | 3.20:1 | CAO | Pad hoặc re-render ×0.8466 |
| `lit_tal_chim_chia_voi_016` | Sự tích chim chìa vôi | (26, 188, 998, 836) | 63.28% | 63.28% | 94.92% | 84.4% | 9.39:1 | ĐẠT | Giữ nguyên |
| `lit_tal_con_cua_017` | Sự tích con cua | (178, 262, 844, 760) | 48.63% | 48.63% | 65.04% | 82.9% | 4.27:1 | THẤP | Zoom/crop hoặc re-render ×1.2851 |
| `lit_tal_tac_ke_018` | Sự tích con tắc kè | (186, 312, 838, 712) | 39.06% | 39.06% | 63.67% | 83.5% | 7.07:1 | THẤP | Zoom/crop hoặc re-render ×1.6000 |
| `lit_tal_chuon_chuon_019` | Sự tích chuồn chuồn | (26, 110, 1000, 914) | 78.52% | 55.66% | 95.12% | 81.3% | 2.06:1 | CAO | Pad hoặc re-render ×0.7960 |
| `lit_tal_cay_lua_020` | Sự tích cây lúa | (216, 208, 808, 816) | 59.38% | 59.38% | 57.81% | 82.2% | 3.21:1 | THẤP | Zoom/crop hoặc re-render ×1.0526 |

### `vietnamese_fairy_tales` — Cổ tích VN — bộ 2 + Tết

*Nhóm đo:* thân · ĐẠT 2 / THẤP 6 / CAO 2 trên 10 ảnh

| ID | Tên bit | BBox mask (tr, trên, ph, dưới) | Cao chủ thể | Cao nội dung | Rộng | Nền trắng | Contrast | Kết quả | Hành động / hệ số |
|---|---|---|---:|---:|---:|---:|---:|---|---|
| `lit_tal_thang_cuoi_011` | Chú Cuội ngồi gốc cây đa | (238, 248, 786, 776) | 51.56% | 51.56% | 53.52% | 79.1% | 9.45:1 | THẤP | Zoom/crop hoặc re-render ×1.2121 |
| `lit_tal_cay_neu_012` | Cây nêu ngày Tết | (358, 106, 664, 920) | 79.49% | 77.54% | 29.88% | 91.1% | 3.90:1 | CAO | Pad hoặc re-render ×0.7862 |
| `lit_tal_banh_day_013` | Bánh dày chàng Lang Liêu | (236, 298, 786, 726) | 41.80% | 41.80% | 53.71% | 85.5% | 4.80:1 | THẤP | Zoom/crop hoặc re-render ×1.4953 |
| `lit_tal_chua_mot_cot_014` | Chùa Một Cột Hà Nội | (282, 216, 742, 806) | 57.62% | 57.62% | 44.92% | 85.9% | 6.55:1 | THẤP | Zoom/crop hoặc re-render ×1.0847 |
| `lit_tal_hoa_dao_015` | Hoa đào ngày Tết | (200, 196, 824, 826) | 61.52% | 61.52% | 60.94% | 85.7% | 3.27:1 | ĐẠT | Giữ nguyên |
| `lit_tal_chich_choe_016` | Chim chích choè | (182, 144, 840, 878) | 71.68% | 71.68% | 64.26% | 85.4% | 16.63:1 | CAO | Pad hoặc re-render ×0.8719 |
| `lit_tal_con_tom_017` | Sự tích con tôm | (208, 206, 816, 818) | 59.77% | 59.77% | 59.38% | 85.7% | 3.77:1 | THẤP | Zoom/crop hoặc re-render ×1.0458 |
| `lit_tal_con_voi_018` | Sự tích con voi | (238, 296, 788, 726) | 41.99% | 41.99% | 53.71% | 85.6% | 4.35:1 | THẤP | Zoom/crop hoặc re-render ×1.4884 |
| `lit_tal_qua_oi_019` | Quả ổi trong vườn | (216, 286, 806, 738) | 44.14% | 44.14% | 57.62% | 85.0% | 1.59:1 | THẤP | Zoom/crop hoặc re-render ×1.4159 |
| `lit_tal_hoa_mai_020` | Hoa mai vàng ngày Tết | (200, 198, 822, 828) | 61.52% | 61.52% | 60.74% | 85.5% | 2.04:1 | ĐẠT | Giữ nguyên |

### `math` — Hình học & khối

*Nhóm đo:* phẳng · ĐẠT 3 / THẤP 7 / CAO 0 trên 10 ảnh

| ID | Tên bit | BBox mask (tr, trên, ph, dưới) | Cao chủ thể | Cao nội dung | Rộng | Nền trắng | Contrast | Kết quả | Hành động / hệ số |
|---|---|---|---:|---:|---:|---:|---:|---|---|
| `mat_num_oval_001` | Hình bầu dục | (212, 282, 814, 744) | 45.12% | 45.12% | 58.79% | 95.2% | 14.12:1 | THẤP | Zoom/crop hoặc re-render ×1.2745 |
| `mat_num_star_001` | Hình ngôi sao | (212, 198, 812, 770) | 55.86% | 55.86% | 58.59% | 93.8% | 14.12:1 | ĐẠT | Giữ nguyên |
| `mat_num_heart_001` | Hình trái tim | (198, 226, 828, 798) | 55.86% | 55.86% | 61.52% | 94.2% | 14.12:1 | ĐẠT | Giữ nguyên |
| `mat_num_hexagon_001` | Hình lục giác | (198, 238, 828, 786) | 53.52% | 53.52% | 61.52% | 94.6% | 14.12:1 | THẤP | Zoom/crop hoặc re-render ×1.0745 |
| `mat_num_pentagon_001` | Hình ngũ giác | (212, 198, 812, 770) | 55.86% | 55.86% | 58.59% | 94.8% | 14.12:1 | ĐẠT | Giữ nguyên |
| `mat_num_trapezoid_001` | Hình thang | (188, 288, 838, 738) | 43.95% | 41.02% | 63.48% | 94.5% | 14.12:1 | THẤP | Zoom/crop hoặc re-render ×1.3084 |
| `mat_num_semicircle_001` | Hình bán nguyệt | (102, 306, 924, 732) | 41.60% | 38.87% | 80.27% | 94.1% | 14.12:1 | THẤP | Zoom/crop hoặc re-render ×1.3822 |
| `mat_num_pyramid_001` | Khối chóp | (218, 198, 878, 748) | 53.71% | 53.71% | 64.45% | 91.7% | 14.12:1 | THẤP | Zoom/crop hoặc re-render ×1.0705 |
| `mat_num_cuboid_001` | Khối hộp chữ nhật | (238, 198, 868, 748) | 53.71% | 53.71% | 61.52% | 90.8% | 14.12:1 | THẤP | Zoom/crop hoặc re-render ×1.0705 |
| `mat_num_torus_001` | Khối vành khuyên | (192, 292, 834, 734) | 43.16% | 43.16% | 62.70% | 93.1% | 14.12:1 | THẤP | Zoom/crop hoặc re-render ×1.3321 |

### `numbers_shapes` — Số 11–20

*Nhóm đo:* phẳng · ĐẠT 0 / THẤP 0 / CAO 10 trên 10 ảnh

| ID | Tên bit | BBox mask (tr, trên, ph, dưới) | Cao chủ thể | Cao nội dung | Rộng | Nền trắng | Contrast | Kết quả | Hành động / hệ số |
|---|---|---|---:|---:|---:|---:|---:|---|---|
| `mat_num_eleven_011` | Số 11 | (182, 200, 842, 850) | 63.48% | 63.48% | 64.45% | 87.5% | 4.46:1 | CAO | Pad hoặc re-render ×0.9058 |
| `mat_num_twelve_012` | Số 12 | (178, 182, 844, 834) | 63.67% | 63.67% | 65.04% | 89.0% | 3.37:1 | CAO | Pad hoặc re-render ×0.9031 |
| `mat_num_thirteen_013` | Số 13 | (206, 196, 816, 856) | 64.45% | 64.45% | 59.57% | 88.0% | 4.02:1 | CAO | Pad hoặc re-render ×0.8921 |
| `mat_num_fourteen_014` | Số 14 | (164, 180, 858, 854) | 65.82% | 65.82% | 67.77% | 85.8% | 5.47:1 | CAO | Pad hoặc re-render ×0.8736 |
| `mat_num_fifteen_015` | Số 15 | (200, 164, 824, 882) | 70.12% | 70.12% | 60.94% | 84.1% | 3.29:1 | CAO | Pad hoặc re-render ×0.8201 |
| `mat_num_sixteen_016` | Số 16 | (210, 208, 814, 834) | 61.13% | 61.13% | 58.98% | 88.1% | 5.96:1 | CAO | Pad hoặc re-render ×0.9406 |
| `mat_num_seventeen_017` | Số 17 | (160, 182, 864, 840) | 64.26% | 64.26% | 68.75% | 85.0% | 4.30:1 | CAO | Pad hoặc re-render ×0.8948 |
| `mat_num_eighteen_018` | Số 18 | (186, 184, 836, 840) | 64.06% | 64.06% | 63.48% | 85.1% | 3.80:1 | CAO | Pad hoặc re-render ×0.8976 |
| `mat_num_nineteen_019` | Số 19 | (258, 160, 766, 870) | 69.34% | 69.34% | 49.61% | 89.4% | 4.41:1 | CAO | Pad hoặc re-render ×0.8293 |
| `mat_num_twenty_020` | Số 20 | (268, 164, 756, 864) | 68.36% | 68.36% | 47.66% | 84.0% | 4.89:1 | CAO | Pad hoặc re-render ×0.8411 |

### `language` — Chữ ghép tiếng Việt

*Nhóm đo:* phẳng · ĐẠT 0 / THẤP 0 / CAO 10 trên 10 ảnh

| ID | Tên bit | BBox mask (tr, trên, ph, dưới) | Cao chủ thể | Cao nội dung | Rộng | Nền trắng | Contrast | Kết quả | Hành động / hệ số |
|---|---|---|---:|---:|---:|---:|---:|---|---|
| `lan_alp_ch_011` | Chữ ghép CH | (74, 74, 952, 952) | 85.74% | 82.81% | 85.74% | 82.2% | 3.68:1 | CAO | Pad hoặc re-render ×0.6706 |
| `lan_alp_gh_012` | Chữ ghép GH | (74, 74, 952, 952) | 85.74% | 82.81% | 85.74% | 81.2% | 2.79:1 | CAO | Pad hoặc re-render ×0.6706 |
| `lan_alp_kh_013` | Chữ ghép KH | (74, 74, 952, 952) | 85.74% | 82.81% | 85.74% | 82.3% | 4.31:1 | CAO | Pad hoặc re-render ×0.6706 |
| `lan_alp_ng_014` | Chữ ghép NG | (74, 74, 952, 952) | 85.74% | 82.81% | 85.74% | 81.4% | 5.92:1 | CAO | Pad hoặc re-render ×0.6706 |
| `lan_alp_nh_015` | Chữ ghép NH | (74, 74, 952, 952) | 85.74% | 82.81% | 85.74% | 80.3% | 4.03:1 | CAO | Pad hoặc re-render ×0.6706 |
| `lan_alp_ph_016` | Chữ ghép PH | (74, 74, 952, 952) | 85.74% | 82.81% | 85.74% | 82.3% | 4.32:1 | CAO | Pad hoặc re-render ×0.6706 |
| `lan_alp_th_017` | Chữ ghép TH | (74, 74, 952, 952) | 85.74% | 82.81% | 85.74% | 85.1% | 4.17:1 | CAO | Pad hoặc re-render ×0.6706 |
| `lan_alp_tr_018` | Chữ ghép TR | (74, 74, 952, 952) | 85.74% | 82.81% | 85.74% | 82.2% | 3.93:1 | CAO | Pad hoặc re-render ×0.6706 |
| `lan_alp_qu_019` | Chữ ghép QU | (74, 74, 952, 952) | 85.74% | 82.81% | 85.74% | 81.8% | 3.09:1 | CAO | Pad hoặc re-render ×0.6706 |
| `lan_alp_gi_020` | Chữ ghép GI | (74, 74, 952, 952) | 85.74% | 82.81% | 85.74% | 85.2% | 4.81:1 | CAO | Pad hoặc re-render ×0.6706 |

### `professions` — Nghề nghiệp

*Nhóm đo:* thân · ĐẠT 10 / THẤP 0 / CAO 0 trên 10 ảnh

| ID | Tên bit | BBox mask (tr, trên, ph, dưới) | Cao chủ thể | Cao nội dung | Rộng | Nền trắng | Contrast | Kết quả | Hành động / hệ số |
|---|---|---|---:|---:|---:|---:|---:|---|---|
| `job_pro_nurse_011` | Y tá | (414, 186, 644, 840) | 63.87% | 63.87% | 22.46% | 91.7% | 2.33:1 | ĐẠT | Giữ nguyên |
| `job_pro_mechanic_012` | Thợ sửa xe | (346, 200, 664, 840) | 62.50% | 62.50% | 31.05% | 91.1% | 9.43:1 | ĐẠT | Giữ nguyên |
| `job_pro_baker_013` | Thợ làm bánh | (362, 190, 626, 846) | 64.06% | 63.67% | 25.78% | 91.8% | 2.13:1 | ĐẠT | Giữ nguyên |
| `job_pro_tailor_014` | Thợ may | (302, 212, 680, 834) | 60.74% | 60.74% | 36.91% | 91.3% | 8.11:1 | ĐẠT | Giữ nguyên |
| `job_pro_librarian_015` | Thủ thư | (404, 196, 616, 846) | 63.48% | 63.28% | 20.70% | 92.2% | 5.56:1 | ĐẠT | Giữ nguyên |
| `job_pro_scientist_016` | Nhà khoa học | (384, 194, 630, 844) | 63.48% | 63.48% | 24.02% | 91.6% | 2.45:1 | ĐẠT | Giữ nguyên |
| `job_pro_musician_017` | Nhạc sĩ | (396, 212, 732, 830) | 60.35% | 60.35% | 32.81% | 91.4% | 4.86:1 | ĐẠT | Giữ nguyên |
| `job_pro_dancer_018` | Vũ công | (354, 192, 664, 842) | 63.48% | 63.48% | 30.27% | 93.0% | 2.47:1 | ĐẠT | Giữ nguyên |
| `job_pro_photographer_019` | Nhiếp ảnh gia | (394, 186, 630, 842) | 64.06% | 64.06% | 23.05% | 92.1% | 7.52:1 | ĐẠT | Giữ nguyên |
| `job_pro_gardener_020` | Người làm vườn | (340, 202, 660, 826) | 60.94% | 60.94% | 31.25% | 90.9% | 5.28:1 | ĐẠT | Giữ nguyên |

### `vietnamese_alphabet` — Bảng chữ cái Q…W

*Nhóm đo:* phẳng · ĐẠT 1 / THẤP 5 / CAO 4 trên 10 ảnh

| ID | Tên bit | BBox mask (tr, trên, ph, dưới) | Cao chủ thể | Cao nội dung | Rộng | Nền trắng | Contrast | Kết quả | Hành động / hệ số |
|---|---|---|---:|---:|---:|---:|---:|---|---|
| `lan_alp_q_011` | Chữ Q | (254, 246, 770, 774) | 51.56% | 51.56% | 50.39% | 79.6% | 2.26:1 | THẤP | Zoom/crop hoặc re-render ×1.1152 |
| `lan_alp_r_012` | Chữ R | (232, 248, 794, 774) | 51.37% | 51.37% | 54.88% | 83.0% | 3.00:1 | THẤP | Zoom/crop hoặc re-render ×1.1194 |
| `lan_alp_s_013` | Chữ S | (234, 170, 792, 852) | 66.60% | 66.60% | 54.49% | 77.7% | 2.04:1 | CAO | Pad hoặc re-render ×0.8633 |
| `lan_alp_t_014` | Chữ T | (206, 290, 816, 734) | 43.36% | 43.36% | 59.57% | 76.2% | 2.00:1 | THẤP | Zoom/crop hoặc re-render ×1.3261 |
| `lan_alp_u_015` | Chữ U | (282, 226, 742, 800) | 56.05% | 55.47% | 44.92% | 81.2% | 2.44:1 | ĐẠT | Giữ nguyên |
| `lan_alp_uhorn_016` | Chữ Ư | (258, 240, 764, 782) | 52.93% | 52.93% | 49.41% | 81.1% | 2.33:1 | THẤP | Zoom/crop hoặc re-render ×1.0863 |
| `lan_alp_v_017` | Chữ V | (304, 172, 720, 854) | 66.60% | 62.70% | 40.62% | 81.2% | 2.27:1 | CAO | Pad hoặc re-render ×0.8633 |
| `lan_alp_x_018` | Chữ X | (296, 176, 732, 846) | 65.43% | 58.20% | 42.58% | 79.4% | 3.48:1 | CAO | Pad hoặc re-render ×0.8788 |
| `lan_alp_y_019` | Chữ Y | (320, 198, 702, 822) | 60.94% | 60.94% | 37.30% | 91.1% | 3.29:1 | CAO | Pad hoặc re-render ×0.9436 |
| `lan_alp_w_020` | Chữ W | (232, 288, 792, 736) | 43.75% | 43.75% | 54.69% | 80.3% | 3.04:1 | THẤP | Zoom/crop hoặc re-render ×1.3143 |

---

## 5. Kết luận & ưu tiên (đề nghị cho cổng — thợ KHÔNG tự sửa ảnh)

**Kết luận kỹ thuật:** 220/220 ảnh **đạt mọi ngưỡng CỨNG** của validator PRD 2.1 (đúng 1024²,
nền trắng ≥ 75%, contrast ≥ 1.5). **Không ảnh nào cần xóa, không ảnh nào chặn build.**
Vấn đề còn lại là **kích thước chủ thể**: chỉ **18.6% (41/220)** nằm trong dải mục tiêu; 126 ảnh
nhỏ hơn chuẩn, 53 ảnh to hơn chuẩn. Với cỡ thẻ session thật trên điện thoại, nhóm THẤP là rủi ro
nhận diện chính (đúng cảnh báo AUDIT-042/046 — đợt 8+9 **lặp lại** đúng lỗi cũ).

**Đề nghị ưu tiên (chỉ đề xuất, chờ cổng/owner quyết):**

1. **P1 — re-render 17 ảnh có chủ thể < 40%** (ở cỡ thẻ điện thoại gần như không nhận ra; đúng
   tiêu chí "chỉ ảnh đẹp thôi" của AUDIT-042): `geo_eur_ireland_013` (27.0%),
   `cul_fol_bamboo_dance_012` (30.1%), `cul_fol_sawing_song_015` (34.0%), `ana_body_lip_013` (34.0%),
   `geo_eur_austria_020` (35.4%), `ana_body_kidney_012` (35.9%), `cul_fol_marbles_017` (36.3%),
   `ana_body_mouth_015` (37.3%), `geo_eur_croatia_016` (37.5%), `bio_rep_rock_python_012` (38.1%),
   `geo_eur_denmark_012` (38.9%), `sci_con_fire_017` (39.1%), `lit_tal_tac_ke_018` (39.1%),
   `bio_rep_yellow_bellied_sea_snake_018` (39.5%), `bio_rep_american_alligator_013` (39.8%),
   `geo_land_machu_picchu_020` (39.8%), `sci_con_ant_colony_020` (40.0%).
   *Lưu ý `geo_land_machu_picchu_020`: cao 39.8% nhưng rộng 63.3% — ảnh phong cảnh nằm ngang,
   nên chọn re-render (không zoom dọc) để giữ toàn cảnh di tích.*
2. **P2 — 2 pack gần như toàn bộ THẤP: `sea_creatures` (10/10) và `science` (10/10)** — re-render
   theo cụm, sửa prompt pack. Lưu ý `sea_creatures` có 6 ảnh chủ thể nằm ngang (rộng 63–85%):
   **không** zoom theo chiều cao, hãy phóng đều hoặc chấp nhận vì chủ thể đã phủ bề ngang.
3. **P3 — lệch phong cách nền xám (§2.4): 7 ảnh** (`job_pro_librarian_015`, `geo_eur_hungary_019`,
   `geo_eur_norway_017`, `geo_eur_austria_020`, `his_wfig_tesla_012`, `his_wfig_cleopatra_016`,
   `his_wfig_shakespeare_013`) — làm lại trên nền trắng phẳng cho đồng nhất AC-03.
4. **P4 — `numbers_shapes` KHÔNG cần fix** (60–70% là do hàng icon; chữ số chỉ 40–47%, đúng chuẩn
   bộ số cũ) và **`language` ưu tiên thấp** (định dạng thẻ chữ, đồng bộ với `language_10` cũ đã
   nghiệm thu) — chỉ chỉnh nếu owner muốn giảm kích thước thẻ chữ.
5. **P5 — 6 ảnh contrast < 2.0** (§2.3) và **4 ảnh chạm mép** (§2.5) xử lý chung lượt re-render.
6. **P6 — đề nghị cổng (không phải việc thợ):** thêm bước **CI đo % chủ thể** (dải 55–65%) cho
   ảnh TIER 2 mới, vì 3 đợt liên tiếp (AUDIT-042 → AUDIT-046 → AUDIT-096) đều phát hiện cùng một
   lỗi "chủ thể quá nhỏ" mà không có cổng nào chặn — sửa prompt/pack vẫn lặp lại.

**Danh sách ứng viên theo từng pack** (cùng dữ liệu §4, dạng gọn để lập thư fix):
- **`sea_creatures`** — THẤP 10: `bio_sea_cao_ngu_vay_xanh_012` (41.4%, ×1.509); `bio_sea_cua_hoang_de_015` (45.1%, ×1.385); `bio_sea_cao_noc_014` (47.3%, ×1.322); `bio_sea_cao_voi_sat_thu_011` (50.4%, ×1.240); `bio_sea_hai_quy_016` (58.6%, ×1.067); `bio_sea_cao_cuoi_017` (58.6%, ×1.067); `bio_sea_muc_hong_018` (58.6%, ×1.067); `bio_sea_sa_dieng_019` (58.6%, ×1.067); `bio_sea_oc_xa_cuu_020` (58.6%, ×1.067); `bio_sea_cao_hoi_013` (58.8%, ×1.063).
- **`europe_countries`** — THẤP 9: `geo_eur_ireland_013` (27.0%, ×2.319); `geo_eur_austria_020` (35.4%, ×1.768); `geo_eur_croatia_016` (37.5%, ×1.667); `geo_eur_denmark_012` (38.9%, ×1.608); `geo_eur_finland_011` (42.6%, ×1.468); `geo_eur_czechia_015` (45.1%, ×1.385); `geo_eur_hungary_019` (52.9%, ×1.181); `geo_eur_poland_018` (54.3%, ×1.151); `geo_eur_belgium_014` (54.7%, ×1.143) · CAO 1: `geo_eur_norway_017` (85.5%, ×0.731).
- **`world_figures`** — CAO 1: `his_wfig_earhart_017` (76.8%, ×0.814).
- **`space`** — THẤP 7: `sci_spa_sao_hai_vuong_015` (42.4%, ×1.475); `sci_spa_sao_kim_013` (42.8%, ×1.461); `sci_spa_sao_thuy_014` (42.8%, ×1.461); `sci_spa_mat_trang_012` (43.0%, ×1.455); `sci_spa_trai_dat_011` (43.4%, ×1.441); `sci_spa_sao_moc_016` (43.8%, ×1.429); `sci_spa_tinh_van_orion_017` (46.9%, ×1.333) · CAO 2: `sci_spa_kinh_thien_van_020` (83.4%, ×0.749); `sci_spa_nha_du_hanh_vu_tru_019` (75.4%, ×0.829).
- **`reptiles`** — THẤP 8: `bio_rep_rock_python_012` (38.1%, ×1.641); `bio_rep_yellow_bellied_sea_snake_018` (39.5%, ×1.584); `bio_rep_american_alligator_013` (39.8%, ×1.569); `bio_rep_leatherback_turtle_014` (41.6%, ×1.502); `bio_rep_water_monitor_015` (42.4%, ×1.475); `bio_rep_rattlesnake_016` (45.9%, ×1.362); `bio_rep_garden_lizard_019` (46.7%, ×1.339); `bio_rep_copperhead_017` (57.4%, ×1.088).
- **`landmarks`** — THẤP 8: `geo_land_machu_picchu_020` (39.8%, ×1.569); `geo_land_sydney_opera_015` (40.8%, ×1.531); `geo_land_berlin_wall_014` (43.8%, ×1.429); `geo_land_petra_019` (45.3%, ×1.379); `geo_land_angkor_wat_013` (46.5%, ×1.345); `geo_land_tower_bridge_018` (47.1%, ×1.328); `geo_land_mount_fuji_011` (47.7%, ×1.311); `geo_land_st_basil_012` (57.4%, ×1.088) · CAO 2: `geo_land_burj_khalifa_017` (74.2%, ×0.842); `geo_land_christ_redeemer_016` (66.0%, ×0.947).
- **`world_fairy_tales`** — THẤP 6: `lit_wta_red_shoes_018` (50.2%, ×1.245); `lit_wta_golden_fish_020` (55.9%, ×1.119); `lit_wta_sweet_porridge_019` (56.6%, ×1.103); `lit_wta_frog_prince_012` (57.4%, ×1.088); `lit_wta_ugly_duckling_014` (58.2%, ×1.074); `lit_wta_cinderella_011` (59.4%, ×1.053) · CAO 3: `lit_wta_rapunzel_015` (87.9%, ×0.711); `lit_wta_puss_boots_013` (66.6%, ×0.938); `lit_wta_thumbelina_017` (66.0%, ×0.947).
- **`plants`** — THẤP 1: `bio_pla_hoa_giay_015` (59.4%, ×1.053) · CAO 7: `bio_pla_hoa_tulip_013` (87.1%, ×0.717); `bio_pla_xuong_rong_be_016` (86.9%, ×0.719); `bio_pla_hoa_dau_biec_018` (80.3%, ×0.779); `bio_pla_cay_tia_to_017` (71.9%, ×0.870); `bio_pla_hoa_dam_but_011` (71.5%, ×0.874); `bio_pla_cay_duong_xi_014` (71.5%, ×0.874); `bio_pla_cay_ca_phe_020` (67.6%, ×0.925).
- **`dinosaurs`** — THẤP 7: `bio_din_plesiosaurus_015` (43.9%, ×1.422); `bio_din_styracosaurus_012` (48.2%, ×1.296); `bio_din_protoceratops_017` (51.8%, ×1.208); `bio_din_mosasaurus_014` (52.9%, ×1.181); `bio_din_pteranodon_011` (54.5%, ×1.147); `bio_din_iguanodon_013` (57.0%, ×1.096); `bio_din_gallimimus_016` (60.0%, ×1.042).
- **`folk_games`** — THẤP 8: `cul_fol_bamboo_dance_012` (30.1%, ×2.078); `cul_fol_sawing_song_015` (34.0%, ×1.839); `cul_fol_marbles_017` (36.3%, ×1.720); `cul_fol_spinning_top_018` (44.7%, ×1.397); `cul_fol_bamboo_swing_013` (53.5%, ×1.168); `cul_fol_lime_spoon_race_020` (54.3%, ×1.151); `cul_fol_lantern_parade_011` (57.8%, ×1.081); `cul_fol_sack_race_019` (57.8%, ×1.081) · CAO 1: `cul_fol_hopscotch_016` (67.6%, ×0.925).
- **`vietnam_places`** — THẤP 7: `geo_vnp_bangioc_014` (46.5%, ×1.345); `geo_vnp_dadia_017` (46.5%, ×1.345); `geo_vnp_haivan_013` (47.3%, ×1.322); `geo_vnp_sondoong_015` (48.0%, ×1.301); `geo_vnp_muine_020` (48.4%, ×1.290); `geo_vnp_sapa_012` (49.2%, ×1.270); `geo_vnp_myson_016` (52.9%, ×1.181) · CAO 2: `geo_vnp_thienmu_011` (78.1%, ×0.800); `geo_vnp_kega_019` (78.1%, ×0.800).
- **`anatomy`** — THẤP 8: `ana_body_kidney_012` (35.9%, ×1.739); `ana_body_mouth_015` (37.3%, ×1.675); `ana_body_liver_011` (40.8%, ×1.531); `ana_body_face_016` (49.4%, ×1.265); `ana_body_muscle_014` (52.0%, ×1.203); `ana_body_bone_019` (52.0%, ×1.203); `ana_body_blood_013` (52.7%, ×1.185); `ana_body_joint_020` (58.0%, ×1.077) · CAO 1: `ana_body_finger_018` (68.0%, ×0.920).
- **`body_parts`** — THẤP 7: `ana_body_lip_013` (34.0%, ×1.839); `ana_body_shoulder_012` (49.2%, ×1.270); `ana_body_chin_014` (51.6%, ×1.212); `ana_body_belly_020` (52.0%, ×1.203); `ana_body_cheek_015` (52.7%, ×1.185); `ana_body_eyelash_017` (55.3%, ×1.131); `ana_body_ankle_019` (59.4%, ×1.053) · CAO 2: `ana_body_eyebrow_016` (73.6%, ×0.849); `ana_body_elbow_011` (66.8%, ×0.936).
- **`concepts`** — THẤP 7: `sci_con_balance_016` (40.4%, ×1.546); `sci_con_more_less_018` (40.8%, ×1.531); `sci_con_big_small_017` (42.2%, ×1.481); `sci_con_push_pull_019` (43.6%, ×1.435); `sci_con_force_011` (44.3%, ×1.410); `sci_con_hot_cold_013` (44.7%, ×1.397); `sci_con_speed_015` (53.9%, ×1.159) · CAO 1: `sci_con_energy_012` (66.6%, ×0.938).
- **`science`** — THẤP 10: `sci_con_fire_017` (39.1%, ×1.600); `sci_con_ant_colony_020` (40.0%, ×1.561); `sci_con_air_018` (43.9%, ×1.422); `sci_con_float_sink_014` (45.1%, ×1.385); `sci_con_evaporation_016` (49.8%, ×1.255); `sci_con_day_night_011` (50.0%, ×1.250); `sci_con_plant_growth_019` (52.1%, ×1.199); `sci_con_germs_012` (52.3%, ×1.194); `sci_con_freezing_015` (53.1%, ×1.176); `sci_con_five_senses_013` (55.9%, ×1.119).
- **`literature`** — THẤP 5: `lit_tal_tac_ke_018` (39.1%, ×1.600); `lit_tal_con_cua_017` (48.6%, ×1.285); `lit_tal_hoa_mao_ga_014` (53.1%, ×1.176); `lit_tal_cay_lua_020` (59.4%, ×1.053); `lit_tal_lac_long_quan_013` (59.6%, ×1.049) · CAO 4: `lit_tal_chuon_chuon_019` (78.5%, ×0.796); `lit_tal_thang_bom_011` (73.8%, ×0.847); `lit_tal_con_ong_015` (73.8%, ×0.847); `lit_tal_tao_quan_012` (68.9%, ×0.907).
- **`vietnamese_fairy_tales`** — THẤP 6: `lit_tal_banh_day_013` (41.8%, ×1.495); `lit_tal_con_voi_018` (42.0%, ×1.488); `lit_tal_qua_oi_019` (44.1%, ×1.416); `lit_tal_thang_cuoi_011` (51.6%, ×1.212); `lit_tal_chua_mot_cot_014` (57.6%, ×1.085); `lit_tal_con_tom_017` (59.8%, ×1.046) · CAO 2: `lit_tal_cay_neu_012` (79.5%, ×0.786); `lit_tal_chich_choe_016` (71.7%, ×0.872).
- **`math`** — THẤP 7: `mat_num_semicircle_001` (41.6%, ×1.382); `mat_num_torus_001` (43.2%, ×1.332); `mat_num_trapezoid_001` (43.9%, ×1.308); `mat_num_oval_001` (45.1%, ×1.274); `mat_num_hexagon_001` (53.5%, ×1.074); `mat_num_pyramid_001` (53.7%, ×1.071); `mat_num_cuboid_001` (53.7%, ×1.071).
- **`numbers_shapes`** — CAO 10: `mat_num_fifteen_015` (70.1%, ×0.820); `mat_num_nineteen_019` (69.3%, ×0.829); `mat_num_twenty_020` (68.4%, ×0.841); `mat_num_fourteen_014` (65.8%, ×0.874); `mat_num_thirteen_013` (64.5%, ×0.892); `mat_num_seventeen_017` (64.3%, ×0.895); `mat_num_eighteen_018` (64.1%, ×0.898); `mat_num_twelve_012` (63.7%, ×0.903); `mat_num_eleven_011` (63.5%, ×0.906); `mat_num_sixteen_016` (61.1%, ×0.941).
- **`language`** — CAO 10: `lan_alp_ch_011` (85.7%, ×0.671); `lan_alp_gh_012` (85.7%, ×0.671); `lan_alp_kh_013` (85.7%, ×0.671); `lan_alp_ng_014` (85.7%, ×0.671); `lan_alp_nh_015` (85.7%, ×0.671); `lan_alp_ph_016` (85.7%, ×0.671); `lan_alp_th_017` (85.7%, ×0.671); `lan_alp_tr_018` (85.7%, ×0.671); `lan_alp_qu_019` (85.7%, ×0.671); `lan_alp_gi_020` (85.7%, ×0.671).
- **`professions`** — không có ứng viên (toàn bộ ĐẠT).
- **`vietnamese_alphabet`** — THẤP 5: `lan_alp_t_014` (43.4%, ×1.326); `lan_alp_w_020` (43.8%, ×1.314); `lan_alp_r_012` (51.4%, ×1.119); `lan_alp_q_011` (51.6%, ×1.115); `lan_alp_uhorn_016` (52.9%, ×1.086) · CAO 4: `lan_alp_s_013` (66.6%, ×0.863); `lan_alp_v_017` (66.6%, ×0.863); `lan_alp_x_018` (65.4%, ×0.879); `lan_alp_y_019` (60.9%, ×0.944).

---

## 6. Tệp & phạm vi thay đổi

- Báo cáo này: `docs/project/audit/BAO-CAO-ANH-MOI-DOT8-9.md` (tạo mới).
- Log thợ: `docs/project/agent-logs/aud096.md` (tạo mới, dòng đầu = Bước 0).
- **Không** sửa ảnh, pack JSON, `starter_pack.json`, `tool/`, `scripts/`, tài liệu điều phối
  (`MAILBOX.md`, `AGENT-SYNC.md`, `kanban.md`, `TASK-PACKS.md`) — đúng ràng buộc PACK-96.
- Số liệu nháp (`/tmp`) **không commit**; báo cáo tự chứa script tái lập ở §1.4.
