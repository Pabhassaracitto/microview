EM NHẬN AUDIT-029-DATAQA — nhánh arena/9e448bd1-microview

# BÁO CÁO KIỂM DUYỆT 170 BITS — `AUDIT-029-DATAQA` (THƯ-29 · PACK-29)

> **Báo cáo audit — KHÔNG sửa dữ liệu.** Toàn bộ phát hiện dưới đây là **đề nghị
> để cổng/owner quyết**; không bit nào trong `assets/data/starter_pack.json`
> bị sửa trong lượt này (đúng ràng buộc PACK-29).

## 1. Phạm vi & phương pháp

- **Đối tượng:** toàn bộ **170 bits** trên `assets/data/starter_pack.json`
  (10 realms · 11 categories · 110 ảnh TIER 1 `assets/bits/` + 60 ảnh TIER 2
  `assets/tier2/bits/`).
- **4 tiêu chí kiểm** (theo PACK-29):
  1. Chính tả tiếng Việt + dấu thanh; `name_en` đúng — đọc từng dòng name/fact.
  2. Facts tầng 1–3 (và L4–10 khi có) **chính xác** (khoa học/lịch sử/địa lý),
     phù hợp trẻ 0–6 (không rùng rợn, không quá phức tạp), mỗi fact 1 câu —
     đối chiếu tri thức nền; 2 mốc lịch sử tranh cãi đã tra cứu nguồn trực
     tuyến (UNESCO/Nguyễn Du, VN gia nhập LHQ).
  3. Trùng gần: cùng con dưới tên khác — quét name_vi/name_en tự động
     (difflib) + đọc chéo facts.
  4. Ảnh ↔ lời theo **nguyên tắc đạo cụ v3** (đọc `agent-logs/his014.md`):
     đạo cụ đặc trưng khớp fact tầng 1–2, đa dạng tư thế, không "đồng phục" —
     xem 170/170 ảnh qua 9 contact sheet + zoom 5 ảnh nghi vấn ở độ phân giải
     đầy đủ.
- **Kiểm bổ sung (để có số liệu thống kê):** id unique, đường dẫn ảnh/audio
  tồn tại, quy tắc "mỗi fact 1 câu", dấu chấm cuối câu, cấu trúc số facts/bit.

## 2. Thống kê tổng

| Chỉ số | Giá trị |
|---|---|
| Bits đã kiểm | **170/170** (4/4 tiêu chí) |
| Tổng facts | **524** (168 bit × 3 + 2 bit × 10) |
| Ảnh đã xem | **170/170** (9 sheet + 5 zoom) |
| Đường dẫn ảnh/audio tồn tại | 170/170 ảnh ✅ · 170/170 audio ✅ (ngoài phạm vi validator THƯ-23) |
| Id unique, prefix khớp realm | ✅ 170/170 |
| Fact vi phạm "mỗi fact 1 câu" | 1 (#4 L10 — dạng bảng phân loại học) |
| Fact thiếu dấu chấm cuối | 254/524 (bits cũ — lỗi phong cách) |
| **Tổng phát hiện** | **41** — **4 CAO · 14 TRUNG BÌNH · 23 NHỂ** |
| Số bit có phát hiện | 33 bit + 6 phát hiện cấp bộ/set |

## 3. Bảng phát hiện

### Mức CAO — sai sự thật / sai nhãn nghiêm trọng, cần sửa trước khi release

| # | Bit | Vấn đề | Đề nghị sửa |
|---|---|---|---|
| F01 | `geo_country_vietnam_001` L10 | "Việt Nam là quốc gia thứ 2 ở Đông Nam Á gia nhập Liên Hợp Quốc" — **SAI**. VN gia nhập 20/9/1977 (thành viên thứ **149**); trước đó ĐNÁ đã có Philippines (1945), Thái Lan (1946), Indonesia (1950), Campuchia/Lào (1955), Malaysia (1957), Singapore (1965) | "Ngày 20 tháng 9 năm 1977, Việt Nam trở thành thành viên thứ 149 của Liên Hợp Quốc" |
| F02 | `his_fig_batrieu_001` L2 | "Năm 248, Bà Triệu nổi dậy ở vùng Quảng Nam" — **SAI địa danh**: cuộc nổi dậy ở Cửu Chân (Thanh Hóa), căn cứ núi Nưa — Quảng Nam không liên quan thế kỷ 3 | "Năm 248, Bà Triệu nổi dậy ở vùng Cửu Chân (Thanh Hóa ngày nay)" |
| F03 | `his_fig_nguyendu_001` L3 | "UNESCO vinh danh năm 1965" — **SAI đơn vị + sai mốc**: 1965 là **Hội đồng Hòa bình thế giới** (Berlin) kỷ niệm 200 năm sinh; UNESCO vinh danh bằng **Nghị quyết 37C/15 ngày 25/10/2013** (đợt 2014–2015). Đã tra cứu nguồn | "Truyện Kiều có 3254 câu thơ lục bát; UNESCO vinh danh Nguyễn Du là Danh nhân văn hóa thế giới năm 2013" |
| F04 | `lit_tal_nang_tien_ca_001` | "Nàng tiên cá" là truyện **Andersen (Đan Mạch)** nhưng nằm trong bộ `vietnamese_fairy_tales` — sai nhãn nguồn gốc văn hóa (bộ chỉ có truyện VN, 9/10 còn lại đều đúng) | Thay bằng truyện cổ tích VN thật (vd *Sự tích hoa sen*, *Chú Cuội cung trăng*, *Mai An Tiêm — Sự tích dưa hấu*); hoặc đổi category + ghi rõ "truyện nước ngoài" |

### Mức TRUNG BÌNH — sai lệch nội dung / ảnh lỗi, cần sửa

| # | Bit | Vấn đề | Đề nghị sửa |
|---|---|---|---|
| F05 | `bio_insect_cicada_001` (ảnh) | Ảnh là **ve thường xanh-nâu**, không phải ve sầu định kỳ (*Magicicada*: thân đen, **mắt đỏ**, chân cam) — ảnh ↔ tên sai loài | Regenerate ảnh ve sầu định kỳ đúng đặc trưng (mắt đỏ/thân đen) |
| F06 | `bio_mammal_elephant_001` L3, L5 | L3 "Voi sống ở châu Phi và châu Á" trộn 2 loài cho bit "Voi châu Phi"; L5 "Voi có ngà làm từ ngà voi" — **vòng lặp vô nghĩa** | L3: "Voi châu Phi sống trên đồng cỏ và rừng châu Phi"; L5: "Ngà voi thực ra là hai chiếc răng cửa mọc dài ra" |
| F07 | `bio_mammal_tiger_001` L3 | "Hổ chỉ sống ở châu Á, từ rừng Siberia… đến Đông Nam Á" — **hổ Đông Dương** (*P. t. corbetti*) không sống Siberia (hổ Amur là phân loài khác) — cùng lỗi "trộn phạm vi" như F06 | "Hổ Đông Dương sống trong rừng rậm và đồng cỏ Đông Nam Á" |
| F08 | `bio_insect_dragonfly_001` L3 | "**Ư**u trùng chuồn chuồn…" — lỗi chính tả, phải là "**Ấ**u trùng" | Sửa "Ưu trùng" → "Ấu trùng" |
| F09 | `geo_country_china_001` L1 | "Trung Quốc là nước có dân số đông nhất thế giới" — hết đúng từ 2023 (Ấn Độ vượt) | "Trung Quốc là một trong hai nước đông dân nhất thế giới" |
| F10 | `geo_country_indonesia_001` L2 + (ảnh) | L2 "Thủ đô của Indonesia là Jakarta" — theo Luật IKN 2022, thủ đô đã chuyển về **Nusantara** (Jakarta là trung tâm kinh tế); **ảnh cờ mất nửa trắng** — hiện là khối đỏ đặc trên nền trắng, không nhận diện được cờ | L2: "Thủ đô của Indonesia là Nusantara, còn Jakarta là thành phố lớn nhất"; ảnh: thêm viền mảnh/đổi nền cho cờ |
| F11 | `geo_country_singapore_001` L3 | "vườn chim Gardens by the Bay" — **sai loại vườn**: Gardens by the Bay là vườn thực vật/công viên sinh thái (nổi tiếng Supertrees); vườn chim là Bird Paradise/Jurong | "vườn thực vật Gardens by the Bay rực rỡ" |
| F12 | `bio_insect_swallowtail_001` L2, L3 | L2 "họ bướm lớn nhất" — **sai** (họ Nymphalidae mới lớn nhất; Papilionidae ~550–600 loài); L3 "sâu bướm có lông màu xanh và đỏ để báo hiệu độc" — không phải đặc trưng bướm phượng (dấu hiệu thật: cơ quan sừng cam tiết mùi, ngụy trang) | L2: "là một trong những họ bướm lớn với hơn 550 loài"; L3 thay bằng chi tiết osmeterium/ngụy trang |
| F13 | `his_fig_tranhungdao_001` L1 | "ba lần đánh thắng quân xâm lược" — **mâu thuẫn nội bộ** với `his_fig_trannhantong_001` L2 ("hai lần … 1285 và 1288"); theo sử: 1258 do Trần Thái Tông/Trần Thủ Độ chỉ huy | "…nhà Trần ba lần đánh thắng quân Nguyên — Mông, trong đó ông trực tiếp chỉ huy hai lần 1285 và 1288" |
| F14 | `bio_insect_caterpillar_001` + `sci_con_butterfly_001` | **Trùng gần**: "Sâu bướm" và "Bướm" là cùng một con qua 2 giai đoạn (vi phạm "2 loài thật khác nhau mới OK"); thêm nữa L3 #134 "nằm yên trong **kén**" **sai thuật ngữ** (bướm tạo **nhộng**/chrysalis — kén là của bướm đêm), mâu thuẫn #67 "Trong **nhộng**…" | Đổi #134 sang góc nhìn riêng (ăn lá/lột xác/đa dạng màu sắc) để tách khỏi vòng đời #67; sửa "kén" → "nhộng" |
| F15 | `sci_con_butterfly_001` (ảnh) | Ảnh "Bướm" tổng quát lại dùng **chính loài monarch** như `bio_insect_monarch_001` — "cùng con dưới tên khác" ở cả ảnh | Regenerate ảnh #067 bằng loài khác (vd bướm trắng Pieris) hoặc minh họa trọn vòng đời |
| F16 | `bio_mammal_bluewhale_001` (ảnh) | Ảnh có **nhãn chữ tiếng Anh chèn sẵn** ("BLUE WHALE / Balaenoptera musculus / Length: Up to 30m…") — nhiễu thị giác, sai chuẩn ảnh thẻ Doman của cả bộ | Regenerate ảnh sạch không chữ |
| F17 | `his_fig_anduongvuong_001` (ảnh) | Đạo cụ cầm **cung thường**, fact L2 nói **nỏ thần** (nỏ = crossbow bắn nhiều mũi tên); bảng đạo cụ v3 (his014) yêu cầu "**nỏ đồng** đang giương" | Regenerate ảnh với nỏ đồng giương + giữ tháp Cổ Loa xoáy ốc (đạo cụ này đã đúng) |
| F18 | `art_paint_thekiss_001` … `art_paint_rousseau_001` (10 bit extras) | 10 tranh extras là **bản vẽ lại stylized**, trong khi 10 tranh đầu dùng **nguyên tác** — không đồng nhất trong cùng category; riêng #154 "Ba nhạc công" rời xa nguyên tác Lập thể (nhân vật hoạt hình) | Dùng ảnh nguyên tác cho tác phẩm đã thuộc phạm vi công cộng (151 Klimt, 152 Millet, 153 Vermeer, 155 Cézanne, 158 Mondrian, 159 Kandinsky, 160 Rousseau); giữ bản vẽ lại cho 154 Picasso / 156 Magritte / 157 Dalí (còn bản quyền) và ghi chú trong fact là "tranh được minh họa lại" |

### Mức NHỂ — chính tả/viết tắt/phong cách, sửa khi tiện

| # | Bit | Vấn đề | Đề nghị sửa |
|---|---|---|---|
| F19 | `bio_insect_cicada_001` L2 | "Ve trưởng thành không ăn gì" — ve trưởng thành vẫn hút nhựa cây (xylem) | "Ve trưởng thành hầu như không ăn, chỉ hút ít nhựa cây" |
| F20 | `bio_insect_ladybug_001` L1–L2 | "rầy" không phải con mồi chính (bọ rùa ăn **rệp**/aphid — khớp `bio_insect_aphid_001`); "hàng trăm con trong một ngày" hơi cao (thực tế ~50–100/ngày) | Đổi "rầy" → "rệp"; "hàng chục đến gần trăm con rệp mỗi ngày" |
| F21 | `his_fig_quangtrung_001` L3 | "…và tốc hành quân thần tốc" — lặp từ, câu ấu trĩ | "…và những cuộc hành quân thần tốc" |
| F22 | `bio_mammal_dolphin_001` L2 | "tiếng lách nhấp nhô" — từ ghép không rõ nghĩa | "tiếng lách cách và tiếng huýt" |
| F23 | `ana_body_tooth_001` L1 | "Răng giúp chúng ta cắn và nhai" — **răng hàm** chỉ nhai nghiền, "cắn" là răng cửa | "Răng hàm giúp chúng ta nhai nghiền thức ăn" |
| F24 | `bio_insect_mantis_001` L2 | "quay đầu gần như tròn một vòng" — bọ ngựa xoay được ~180° (gần **nửa** vòng) | "có thể quay đầu gần nửa vòng (khoảng 180 độ)" |
| F25 | `geo_country_nepal_001` L3 | Everest "nằm trên lãnh thổ Nepal" — đỉnh nằm trên **biên giới Nepal – Trung Quốc** | "Núi Everest, đỉnh núi cao nhất thế giới, nằm trên dãy Himalaya thuộc biên giới Nepal và Trung Quốc" |
| F26 | `geo_country_myanmar_001` L1 · `geo_country_pakistan_001` L1 | Danh sách biên giới thiếu: Myanmar thiếu Bangladesh; Pakistan thiếu Iran | Bổ sung cho đủ danh sách |
| F27 | `bio_mammal_monkey_001` | name_en "Monkey" thiếu "nâu" so với name_vi "Khỉ nâu" | name_en → "Brown Monkey" |
| F28 | `art_paint_kandinsky_001` | name_vi "Những vòng tròn đồng tâm" bỏ sót "ô vuông" của name_en "Squares with Concentric Circles" | "Các ô vuông vòng tròn đồng tâm" (hoặc tương đương) |
| F29 | `mus_instrument_dantranh_001` · `mus_instrument_danbau_001` · `mus_instrument_danguyet_001` | name_en không thống nhất chính sách: "Dan Tranh" (thoát âm), "Đàn Bầu"/"Đàn Nguyệt" (**nguyên dấu tiếng Việt** trong field tiếng Anh) | Chuẩn hóa: "Dan Tranh (16-string Zither)" / "Dan Bau (Monochord)" / "Dan Nguyet (Moon Lute)" |
| F30 | Nhiều bit (tên) | Danh xưng name_vi hỗn tạp: "Đàn Piano"/"Kèn Saxophone"/"Sáo Flute"/"Lục Lạc Maracas"/"Chiếc Trống"/"Con Dế"/"Bà Mona Lisa" | Quy ước đặt tên thống nhất cho cả bộ (vd "Đàn dương cầm (Piano)", "Mona Lisa") |
| F31 | `lan_alp_d_001` | Chữ D minh họa "Dâu" nhưng facts mô tả **dâu tây** (dâu = mulberry) | Đổi từ khóa thành "Dâu tây" cho khớp facts + ảnh |
| F32 | `his_fig_auco_001` L2 · `lit_tal_con_rong_chau_tien_001` L2 | Cách kể không thống nhất: "một trăm người con **trai**" vs "trăm người con" | Chốt một cách kể (bản phổ biến: trăm người con trai) |
| F33 | `geo_country_mongolia_001` L3 | "Đế quốc Mông Cổ lớn nhất lịch sử" — đế quốc Anh rộng hơn nếu tính thuộc địa hải ngoại | "đế quốc lục địa liền mạch lớn nhất lịch sử" |
| F34 | `bio_mammal_kangaroo_001` (ảnh) | Chưa thấy **túi da nuôi con** — đạo cụ khớp fact L1 | Regenerate ảnh có con non trong túi |
| F35 | `lit_tal_tam_cam_001` (ảnh) | Đạo cụ "bát cơm" yếu, không neo fact nào của Tấm Cám (gợi nhớ chuẩn: **cá bống** hoặc **quả thị**) | Đổi đạo cụ sang cá bống/quả thị |
| F36 | Toàn bộ facts cũ | 254/524 câu thiếu dấu chấm cuối (bits đời đầu) — 168 bit mới đều có | Chuẩn hóa dấu chấm cuối câu khi chạm bit |
| F37 | `bio_mammal_elephant_001` · `geo_country_vietnam_001` | Cấu trúc không đồng nhất: 2 bit có 10 facts (L4–L10), 168 bit có 3 facts; riêng #4 L10 dạng bảng phân loại học ("Lớp: Thú \| Bộ:…") vi phạm "mỗi fact 1 câu" + quá mức 0–6 | Thống nhất số facts/bit; bỏ hoặc viết lại #4 L10 thành một câu đơn giản |
| F38 | `mat_num_*` L3 (10 bit) | L3 dùng khái niệm trừu tượng (số nguyên tố, bình phương, tổng góc 180°, đơn vị phép nhân) — vượt nhận thức 0–6 thông thường (phương pháp Doman có thể chấp nhận khái niệm cao) | Quyết định giữ hay hạ ngôn ngữ là của owner/cổng — audit ghi nhận để chủ động |
| F39 | `geo_country_vietnam/japan/south_korea_001` | Ảnh cờ nhưng facts L1–3 không nhắc cờ (bộ extras 111–120 xử lý tốt hơn: L2 mô tả cờ khớp ảnh) | Thêm fact cờ ở L4+ hoặc đổi ảnh ↔ fact cho khớp |
| F40 | Toàn bộ (metadata) | `created_at` 3 mốc lẫn lộn (2024-01-01 ×60, 2026-12-09 ×10, 2026-12-10 ×100) | Đồng bộ metadata khi hợp nhất (không ảnh hưởng hiển thị) |
| F41 | `his_fig_haibatrung_001` · `his_fig_batrieu_001` | 2/20 nhân vật cùng cưỡi voi — chấp nhận theo sử liệu nhưng giảm "đa dạng tư thế" | Có thể để Bà Triệu đứng thúc voi để phân biệt Hai Bà Trưng |

## 4. Đánh giá ảnh ↔ lời theo nguyên tắc đạo cụ v3 (set-level)

| Bộ (set) | Kết quả |
|---|---|
| 20 figures_vietnam | ✅ Đạo cụ v3 khớp tốt: 121 giỏ trăm trứng · 122 kiếm vàng + rồng · 124 cờ lau + cưỡi trâu · 125 sen vàng trên tay mở · 126 bóp nát cam · 127 sóng nước + giáo · 128 sách + bia tiến sĩ · 129 bút lông + đàn nguyệt + ngồi · 130 gậy tre + cờ đỏ — **đúng 9/10 bảng his014**; ngoại lệ #123 (F17); tư thế đa dạng (đứng/ngồi/cưỡi/ngắm bắn) ✅ |
| 20 paintings | ⚠️ 10 nguyên tác + 10 bản vẽ lại (F18); props của bản vẽ lại khớp facts tốt (152 gieo hạt, 153 rót sữa, 155 giỏ táo + chai lệch, 156 táo che mặt, 157 đồng hồ tan chảy, 159 mười hai ô tròn) |
| 20 countries_asia | ✅ Extras 111–120: cờ khớp chính xác fact L2 (mô tả cờ) — cặp ảnh↔lời mẫu mực; 3 bit gốc xem F39 |
| 10 science + 10 anatomy | ✅ Mô hình cắt dọc khớp fact L2–3 (đồng tử/thủy tinh thể, 4 ngăn tim, rễ non trước chồi non, dây bán kính/khối cầu) — mạnh nhất bộ |
| 10 literature | ✅ Đạo cụ neo truyện tốt (83 chim lạ + khế, 84 cá chép + rồng, 88 bánh chưng bánh giầy, 89 rồng + tiên + bọc trứng, 90 nỏ thần); ngoại lệ #81 (F35) |
| 20 mammals | ✅ Đúng loài đúng màu (sóc đỏ, cáo đỏ, khỉ nâu, gấu nâu…); #29 thiếu túi con (F34) |
| 20 insects | ✅ Đúng bộ phận đặc trưng (sừng bọ hung, đuôi bướm Luna, vằn ong ruồi vàng, khiên bọ xít); ngoại lệ #001 sai loài (F05) |
| 20 instruments | ✅ Đủ chi tiết khớp fact (16 dây đàn tranh, 1 dây đàn bầu + cần, trượt trombone, cặp maracas) |
| 10 letters + 10 math | ✅ Ảnh khớp từ khóa (Áo/Ăn/Âm nhạc…) và khớp fact hình học (tâm + bán kính, 8 đỉnh 12 cạnh) |

## 5. Ưu tiên xử lý gợi ý (để cổng quyết)

1. **Trước release:** 4 CAO (F01–F04) — sai sự thật lịch sử/văn hóa, trẻ học là nhớ.
2. **Sớm:** F05–F18 (sai lệch nội dung + 5 ảnh lỗi/regenerate: #001, #038, #039, #123, #067).
3. **Gom đợt sửa lẻ:** 23 NHỂ (F19–F41) — sửa cùng các lần chạm bit tới cho đỡ nhiễu commit.

## 6. Ghi chú

- Báo cáo này **không sửa** `starter_pack.json`, không sửa pack nào, không đụng
  `lib/`, `README`, `kanban.md`, `workflows` — đúng ràng buộc PACK-29. Mọi
  thay đổi dữ liệu (nếu có) do **cổng quyết định** sau khi duyệt báo cáo.
- Phạm vi ngoài của audit (thuộc validator THƯ-23 `VALID-023-PACKCHECK`): độ
  phân giải/contrast/nền trắng ảnh, unique asset name — không lặp lại ở đây.
- Phương pháp ảnh: 9 contact sheet 5×4 theo đúng thứ tự `starter_pack.json`
  + zoom độ phân giải đầy đủ cho 5 ảnh nghi vấn; ảnh audit chỉ là file tạm
  ngoài repo, không commit.
