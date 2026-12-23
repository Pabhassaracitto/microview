# BÁO CÁO QA — MicroView v0.2.0

> Chạy `docs/project/RELEASE-QA-CHECKLIST.md` trên bản mới nhất của `main`
> (670 bits / v26 — web deploy của main) · Mã việc `DOC-101-RELEASEQA` (THƯ-101 / PACK-101).

## 1. Thông tin bản phát hành

| Trường | Giá trị |
|---|---|
| Phiên bản | `v0.2.0` (build: `0.2.0+2` — `pubspec.yaml`) |
| Commit / tag | tag `v0.2.0` → `3a2611e`; deploy Pages chạy `main` @ `c3507bf` (nội dung tree = nhánh kiểm) |
| Ngày kiểm | 2026-12-13 |
| Người kiểm | Agent Arena — thợ `DOC-101-RELEASEQA`, nhánh `arena/8eaf5439-microview` |
| Thiết bị web | **Không có** — kiểm trong sandbox (không có trình duyệt truy cập được deploy; xem §2) |
| Thiết bị Android | **Không có** — không có máy/emulator trong sandbox |
| APK tham chiếu | `MicroView-v0.2.0.apk` — 61.301.158 bytes (**58.5 MB**) trên Release `v0.2.0` ✓ khớp mô tả đợt thư |
| Kết quả tổng | **`BLOCKED`** — release/CI/deploy đạt, nhưng 15/15 dòng checklist cần tương tác thiết bị chưa chạy tay được trong sandbox (§4) |

**Chú giải kết quả:** `✅` đạt và đã kiểm thật (phương pháp ghi rõ) · `❌` không đạt (kèm tái hiện + đề xuất fix) · `⛔` **chưa kiểm được trong sandbox** — không có điều kiện chạy tay, chỉ thu được bằng chứng gián tiếp; điền trung thực theo chính luật checklist: *“Không tự điền ‘đạt’ khi chưa chạy thật trên thiết bị.”*

**Tóm tắt:** `✅ 0` · `⛔ 15/15 dòng` · `❌ 3 phát hiện` (F1–F3, tài liệu/PWA — §5) · CI PR #177 **xanh**.

## 2. Phạm vi & phương pháp — vì sao `BLOCKED`

Sandbox Arena giới hạn outbound đúng 6 host (`github.com`, `api.github.com`, `codeload.github.com`, `registry.npmjs.org`, `pypi.org`, `files.pythonhosted.org`). Đo thật (2026-12-13):

- **Chặn TLS** (`SSL_ERROR_SYSCALL`): `pabhassaracitto.github.io` (deploy), `objects.githubusercontent.com` (tải APK), `pub.dev` + `storage.googleapis.com` (Flutter SDK/Dart SDK/pub), `deb.debian.org`, `raw.githubusercontent.com`.
- **Không có** Flutter SDK / Dart / Java / Android SDK / trình duyệt sẵn có trong máy ảo → **không build được** web hay APK (kể cả cài SDK cũng không được vì pub.dev bị chặn), **không cài/emulate Android**.
- ⇒ Các dòng A1–A10 (cần trình duyệt tương tác) và B1–B5 (cần máy Android) **không thể chạy tay** trong phạm vi này.

**Đã chạy thật trong sandbox** (tất cả đều là kết quả đo/execute, không phải sao chép định dạng):

1. **Toàn bộ khâu CI-equivalent chạy local** (cùng lệnh với `ci.yml`): guard `test_ma_viec_guard.py` **14/14 PASS**, `test_mv_thu.py` **17/17 PASS**; JSON + 670 bits hợp lệ (id duy nhất, image/audio tồn tại, thư mục khai báo pubspec); `validate_flashcards.py` **0 FAIL / 835 WARNING**; `validate_images.py` **670 ảnh · 560 TIER 2 — 0 FAIL / 390 WARNING**.
2. **CI thật trên PR #177** (code = main): `analyze` **pass** (59s) · `test` **pass** (56s) — gồm `dart analyze` sạch và toàn bộ suite (~132 `test`/`testWidget` đếm tĩnh) xanh.
3. **Bằng chứng deploy thật** (qua `api.github.com` + công cụ fetch nền tảng, vì sandbox không vào được github.io — §3.2).
4. **Truy vết code + test cho từng AC** của từng dòng checklist (§4) — dẫn chứng `file:dòng` và tên test cụ thể.

## 3. Bằng chứng đã thu thập

### 3.1 Release & CI

| Hạng mục | Kết quả đo được |
|---|---|
| Tag/phiên bản | `refs/tags/v0.2.0` → `3a2611e`; `pubspec.yaml` = `0.2.0+2` |
| APK trên Release | `MicroView-v0.2.0.apk` = **61.301.158 bytes (58.5 MB)**, đúng tên mẫu `MicroView-vX.Y.Z.apk` (release.yml đổi tên tự động) |
| Nội dung bundle | **670 bits** = **110 TIER 1** (`assets/bits/` — 110 webp) + 560 TIER 2; **670/670 bit có `audio_vi`** (670 mp3 trong `assets/audio/bits/`) |
| TIER 2 không bundle | `grep tier2 pubspec.yaml` → **0** (đúng thiết kế PACK-15: tải on-demand) |
| CI PR #177 | `analyze` pass · `test` pass (chạy lại local cho kết quả trùng khớp) |

### 3.2 Deploy Pages (bản web thật của `main`)

- Run **Deploy Web** `49155893002` (2026-12-13T19:51:52Z): `head_sha = c3507bf` = `main` hiện tại, **15/15 bước `success`** — trong đó **`Build web`** (base-href `/microview/`, `--pwa-strategy=none`), **`Verify bundled webp`** (đối chiếu từng ảnh/audio TIER 1 với `starter_pack.json`), **`Copy TIER 2 images`**, `Deploy to GitHub Pages`.
- Fetch nền tảng (ngoài sandbox) vào được **`https://pabhassaracitto.github.io/microview/`**: title `MicroView`, body loader “Đang tải MicroView…” — trang app thật, không phải trang lỗi.
- **`/microview/manifest.json`** phục vụ được (và lộ lỗi F2 §5). **Điều khiển404**: `/microview/this-path-must-404-doc101.md` → fetch lỗi đúng như kỳ vọng (chứng minh probe không “thắng tất”).
- **Probe ảnh TIER 2**: URL thật (`…/assets/tier2/bits/geography/countries_asia/geo_country_cambodia_001.webp`) cho lỗi **khác** URL bịa (HTTP 500 xử lý binary vs lỗi fetch) → tín hiệu gián tiếp file tồn tại; công cụ không đọc được binary nên **chỉ là suy đoán mạnh, chưa phải kết luận** — cần xác nhận lại bằng trình duyệt thật (A6).

## 4. Bảng kết quả từng dòng checklist

Legend: `⛔` = chưa kiểm tay trong sandbox · bằng chứng gián tiếp ghi ở cột Ghi chú.

### A. Web (GitHub Pages)

| # | Hạng mục | Kết quả | Ghi chú / Bằng chứng (đã thu trong sandbox) | Việc còn thiếu để chốt |
|---|---|---|---|---|
| A1 | Tải app lần đầu | ⛔ | Deploy serve HTML shell thật (§3.2, title `MicroView`, loader; điều khiển404 đúng); deploy run15/15 success; code chống màn hình trắng: `lib/main.dart:16–32` — `FlutterError.onError` + `runZonedGuarded` + Hive timeout 12s → hiện màn boot lỗi thay vì trắng; `web/index.html` meta description đúng; `--pwa-strategy=none` (không service worker cũ). *Giới hạn: sandbox chặn github.io nên không mở được JS/console.* | Mở URL trên trình duyệt sạch (ẩn danh) → kiểm render + console không có lỗi chặn |
| A2 | Tạo hồ sơ lần đầu | ⛔ | `home_screen.dart:100–159`: empty-state “Tạo hồ sơ để bắt đầu hành trình học Bits” → dialog → `createProfile(name, months)`; `home_provider.dart:181` (P1-8, MVP 1 hồ sơ); CI `home_screen_test` xanh | Thao tác tạo hồ sơ thật trên deploy → vào màn chính |
| A3 | Session 800ms/thẻ (range 500–2000) | ⛔ | `doman_constants.dart:5–7`: `defaultCardDisplayMs=800`, `min=500`, `max=2000`; `session_engine.dart:118–119`: `speed = speedMs ?? 800` → `Timer(Duration(ms))`; `settings_service.dart:17–28` **clamp [500,2000] khi đọc/ghi**; `settings_screen.dart:91–92` slider min/max đúng; `session_screen.dart:15,83` chờ ảnh preload (timeout 8s) trước khi bấm giờ → thẻ không chớp khi ảnh chưa tải | Đếm nhịp/quan sát cảm giác trên deploy thật (ưu tiên Firefox Android) |
| A4 | Thứ tự thẻ xáo trộn | ⛔ | `session_engine.dart:49` `..shuffle()`; test CI: *“AC-10: hai lần startSession cho thứ tự khác nhau”*, *“shuffle giữ nguyên tập bit”* — suite xanh | Chạy 2 buổi liên tiếp cùng bộ thẻ trên deploy, đối chiếu thứ tự |
| A5 | Audio MP3 trên **Firefox Android** | ⛔ | `pubspec.yaml`: `just_audio: ^0.9.38`; `lib/domain/audio_service.dart`: `setAsset → play` (+`fallbackText`); 670/670 mp3 bundle (CI coverage PASS). just_audio web = HTML5 `<audio>` (Firefox hỗ trợ MP3) — **lý luận code, chưa nghe thật** | **Bắt buộc** mở session có audio trên Firefox Android, bật âm lượng, nghe thật |
| A6 | Ảnh TIER 2 on-demand tải được | ⛔ | `tier2_service.dart:11–14`: `kTier2PathPrefix='assets/tier2/'`, `kTier2BaseUrl='https://pabhassaracitto.github.io/microview/'`; test *“path TIER 2 → URL Pages của repo, đúng tiền tố base-href”*, *“cache miss ⇒ tải đúng URL 1 lần, ghi cache”*; deploy bước `Copy TIER 2 images` success (560 webp); probe phân biệt được URL có/không tồn tại (§3.2) | Mở bit TIER 2 khi có mạng trên trình duyệt thật → ảnh HD hiện |
| A7 | TIER 2 cache + offline → placeholder | ⛔ | `tier2_service.dart:19–20`: trả `null` (offline chưa cache / HTTP lỗi / cache fail) → UI hiện **placeholder emoji realm, session vẫn chạy (AC-42)**; `tier2_cache_store.dart`; tests CI: *“offline + chưa cache ⇒ null (UI hiện placeholder emoji realm)”*, *“cache hit ⇒ KHÔNG tải lại lần hai”*, *“ghi cache thất bại ⇒ null”* | Quy trình thật: xem bit TIER 2 → bật máy bay → mở lại (1 đã cache / 1 chưa cache) |
| A8 | Nhắc per-category — giờ riêng | ⛔ | `schedule_screen.dart:15–63`: mỗi danh mục 1 section, **mặc định 8:00/14:00/19:00**, `_pickSlot(categoryId, index)` riêng, lưu `setReminderSlotsByCategory`; `reminder_slot_helper.dart`: khóa Hive `reminder_slots_<categoryId>`, chuẩn hóa 0–23, tối đa 3 slot, ID notification ổn định; tests: *“danh mục chưa chỉnh → mặc định 8/14/19, độc lập từng danh mục”*, *“đặt giờ danh mục này KHÔNG ảnh hưởng danh mục khác”*, *“kế thừa slot toàn cục cũ nếu user đã tùy chỉnh”* — CI xanh | Vào màn Lịch nhắc trên deploy → chỉnh giờ 1 danh mục → lưu → mở lại → kiểm giá trị giữ + danh mục khác không đổi |
| A9 | Màn Intelligence — xem | ⛔ | `intelligence_screen.dart:105,127`: hiển thị `🌿 Level $level/10 • $views lượt xem`; `:154` progress bar `(level/10).clamp(0,1)`; test `intelligence_screen_test` xanh | Mở màn 🎓 trên deploy, chọn danh mục có bit → đọc level + lượt xem |
| A10 | Màn Intelligence — chỉnh level | ⛔ | `intelligence_screen.dart:178–229`: dialog `Slider` 1–10 (divisions 9) → `setIntelligenceLevel(childId, bitId, level)` → refresh; lỗi → SnackBar “Không thể lưu Level. Vui lòng thử lại.”; `progress_repository.dart:88` persist; tests `intelligence_edit_service_test` + `progress_repository_test` xanh | Chỉnh level thật → quay lại/mở lại → xác nhận giữ nguyên, không crash |

### B. Android APK

| # | Hạng mục | Kết quả | Ghi chú / Bằng chứng (đã thu trong sandbox) | Việc còn thiếu để chốt |
|---|---|---|---|---|
| B1 | Cài được từ APK | ⛔ | Release `v0.2.0` có asset đúng: `MicroView-v0.2.0.apk` = **58.5 MB** (§3.1); sandbox **không tải được** (chặn host tải asset) và **không có Android** để cài. **⚠ Kèm ❌ F1/F3**: checklist dòng 60 + hướng dẫn cài vẫn trỏ `MicroView-v0.1.0.apk` | Tải APK từ trang Release v0.2.0 → cho phép cài nguồn không xác định → cài → mở (theo hướng dẫn, **đổi link sang v0.2.0 trước** — F3) |
| B2 | First-run tạo hồ sơ | ⛔ | Cùng code A2 (không phân platform); CI widget tests xanh; không chạy được trên máy | Data sạch → tạo hồ sơ → vào màn chính, không crash |
| B3 | Máy bay — 110 bits TIER 1 offline hoàn toàn | ⛔ | **Bundle tĩnh xác nhận**: `assets/bits/` khai báo pubspec + **110 webp TIER 1** tồn tại; **670 mp3** trong `assets/audio/bits/` (khai báo pubspec) — CI “Validate JSON dữ liệu” assert mọi `image`/`audio_vi` tồn tại + thư mục được khai báo → PASS; đếm offline = **110 TIER 1 / 560 TIER 2** khớp chính xác con số checklist | Bật máy bay thật → chạy session TIER 1 đủ 110 bit, ảnh + audio phát, không cần mạng |
| B4 | TIER 2 cần mạng | ⛔ | `grep tier2 pubspec.yaml` → **0** (không bundle); code placeholder như A7; deploy `Copy TIER 2 images` success | Máy bay → mở TIER 2 chưa cache (placeholder, không crash) → bật mạng → mở lại (ảnh tải) |
| B5 | Không hồi quy crash màn chính | ⛔ | 5 màn tồn tại (`home/session/schedule/intelligence/settings` + dashboard/parent/problem_solving/custom); ~132 test (`session_screen_test`, `home_screen_test`, `intelligence_screen_test`, `settings_screen_test`, `widget_test`…) — **CI `test` job pass** | Duyệt tay Home → danh mục → Session → Lịch nhắc → Intelligence trên thiết bị, không crash/kẹt |

### C. Khung “Kết quả QA” trong checklist

Không điền vào `RELEASE-QA-CHECKLIST.md` (bị CẤM đụng file khác theo PACK-101; khung C vốn dĩ chỉ dành cho owner/cổng). Báo cáo này thay thế khung C cho lần chạy v0.2.0.

## 5. Lỗi phát hiện (❌) — tái hiện + đề xuất fix (KHÔNG tự sửa code)

| # | Vị trí | Mức | Mô tả | Bước tái hiện | Đề xuất fix (v0.2.1) |
|---|---|---|---|---|---|
| F1 | `docs/project/RELEASE-QA-CHECKLIST.md` | minor | Checklist còn **khóa cứng v0.1.0**: dòng 27–29 “Link tham chiếu bản hiện tại (v0.1.0)” + APK `MicroView-v0.1.0.apk` ~54MB; dòng 60 (B1) dặn “Tải `MicroView-v0.1.0.apk`”; dòng 66; khối C (70–87) cố định “QA v0.1.0”. Chạy checklist cho v0.2.0 thì B1 trỏ sai file. | Mở file → `grep -n "v0.1.0" docs/project/RELEASE-QA-CHECKLIST.md` → 7 dòng (27, 29, 60, 66, 70, 75, 79, 87…) | Thay bằng placeholder `MicroView-vX.Y.Z.apk` + link release đang kiểm; đổi tiêu đề khối C thành “Khung Kết quả QA (điền theo từng release)” |
| F2 | `web/manifest.json` (deploy Pages phục vụ nguyên trạng) | minor | `"description": "A new Flutter project."` — mô tả Flutter mặc định, trong khi `web/index.html:11` đã có meta đúng (“MicroView — Glenn Doman Intelligence Bits System”). PWA/metadata hiển thị sai. | Mở `https://pabhassaracitto.github.io/microview/manifest.json` → `description` = “A new Flutter project.” (fetch nền tảng xác nhận 2026-12-13) | Sửa `web/manifest.json` → description giống meta description của index.html; build/deploy lại ở v0.2.1 |
| F3 | `docs/project/HUONG-DAN-CAI-DAT-APK.md` | minor | Hướng dẫn cài cho phụ huynh **khóa hoàn toàn v0.1.0**: tiêu đề dòng 1, link release dòng 7–8, tên file + “~54 MB” dòng 10, cảnh báo Play Protect dòng 31, mục lỗi dòng 53. Phụ huynh bám hướng dẫn sẽ **tải bản cũ** thay vì v0.2.0 (58.5 MB) — trong khi checklist B1 (dòng 60) lại trỏ vào đúng hướng dẫn này (nhân đôi sai lệch). | Mở file → `grep -n "v0.1.0\|54 MB" docs/project/HUONG-DAN-CAI-DAT-APK.md` | Cập nhật link/tên file/kích thước sang v0.2.0, hoặc làm version-agnostic (“bản mới nhất trong Releases”) để không phải sửa mỗi release |

**Không phát hiện ❌ nào ở tầng code/hành vi trong phạm vi kiểm được** — mọi AC đối chiếu đều có implementation + test CI đi kèm và suite xanh; các dòng runtime vẫn ⛔ như §4 (chưa đủ bằng chứng để kết luận đạt/không đạt).

## 6. Quan sát & đề xuất cho v0.2.1

1. **Chốt phần BLOCKED**: chạy tay §4 trên **1 deploy Pages thật (Firefox Android + Chrome desktop)** cho A1–A10 và **1 máy Android** cho B1–B5; ghi model/OS + bằng chứng vào khung C của checklist. Đây chính là nội dung còn mở của issue **#4 [P0-4] “Chạy thử end-to-end trên thiết bị”**.
2. **Housekeeping issue**: issue **#2 [P0-2] “Assets rỗng (assets/bits, assets/audio)” đã lỗi thời** — hiện 110 webp TIER 1 + 670 mp3 + 560 webp TIER 2 tồn tại và CI validate pass → nên đóng hoặc cập nhật.
3. **`kTier2BaseUrl` hardcode** (`tier2_service.dart:14`) trỏ thẳng Pages gốc: ổn cho bản deploy chính nhưng sẽ “kéo ảnh prod” khi chạy local/fork và vỡ nếu đổi tên repo → cân nhắc đọc base-href động ở bản sau.
4. **Chất lượng ảnh/cảnh báo**: `validate_flashcards` 835 WARNING (ngưỡng trắng 90% / contrast 4.5) + `validate_images` 390 WARNING, **0 FAIL** — không chặn release, nhưng nếu muốn “sạch warning” thì cần đợt tinh chỉnh ảnh riêng (không thuộc v0.2.0).
5. **APK 58.5 MB** gồm 670 MP3 (kể cả 560 MP3 của TIER 2 vốn ảnh không bundle) — nếu muốn nhẹ hơn, xem xét lazy-load audio TIER 2 như ảnh (ghi nợ `--split-per-abi` đã có trong runbook).
6. **Release notes tự sinh** trộn PR điều phối/docs với thay đổi người dùng — nếu cần bản phát hành “dễ đọc cho phụ huynh”, soạn tay phần “Thay đổi chính” ở v0.2.1.

## 7. Tổng kết

- **Release v0.2.0 đạt các cổng tĩnh:** tag/version/asset APK đúng (58.5 MB), nội dung 670 bits / 670 MP3 / 110 TIER 1 bundle đầy đủ, TIER 2 on-demand đúng thiết kế, deploy Pages của `main` build + verify + deploy thành công 15/15, **CI xanh** (analyze + test trên PR #177, chạy lại local trùng khớp).
- **Nhưng `RELEASE-QA-CHECKLIST` chưa thể đóng PASS trong sandbox:** 15/15 dòng cần trình duyệt tương tác / máy Android mà môi trường không có (chặn github.io + không build được + không có thiết bị) → điền `⛔` trung thực, kèm bằng chứng gián tiếp và “việc còn thiếu” cho từng dòng.
- **3 ❌ phát hiện** (F1–F3) đều là tài liệu/PWA metadata, có tái hiện + đề xuất fix ở §5 — **không tự sửa** theo quy định PACK-101; cổng đọc báo cáo rồi lập thư fix (đợt sau nếu cần).
- **Điều kiện để tuyên bố “QA đạt v0.2.0”:** hoàn tất cột “Việc còn thiếu” §4 trên thiết bị thật (A5 bắt buộc Firefox Android; B1–B5 máy Android) rồi cập nhật khung C checklist — gợi ý gộp thành thư fix v0.2.1 (F1–F3 + đóng issue #2) chạy song song.

---
*Phương tiện kiểm: local `python3` validators + `gh api` (release/deploy/CI) + fetch nền tảng (deploy Pages) + truy vết `lib/`·`test/`·workflow. Không có dòng nào được điền ✅ mà không chạy thật.*
