# Runbook phát hành MicroView vN (Android APK)

> **Phạm vi:** phát hành APK Android bằng GitHub Release. Đây là quy trình cho lần phát hành kế tiếp và các lần sau; không phải bằng chứng rằng release nào đã được QA. Web deploy có workflow riêng.
>
> **Nguồn sự thật:** `.github/workflows/release.yml` (trigger, build, tên APK, tạo Release), `.github/workflows/ci.yml` (CI), `pubspec.yaml` (version), `docs/project/RELEASE-QA-CHECKLIST.md` (QA thủ công). Runbook này ghi lại trạng thái workflow tại v0.1.0; nếu workflow được thay đổi, cổng phải rà soát và cập nhật runbook.

## Nguyên tắc và phân vai

- Luồng dự án: agent → PR vào nhánh cổng `arena/f249f525-microview` → cổng kiểm tra/hợp nhất → PR cổng → `main`. Không đẩy thẳng vào `main`.
- `main` phải giữ lịch sử tuyến tính: PR được **rebase-merge**, không tạo merge commit. Không phát hành từ nhánh agent hoặc nhánh cổng.
- Chỉ phát hành commit đã nằm trên `main`, đã qua CI và có đúng version trong `pubspec.yaml`. Tag là mốc công khai, không di chuyển hoặc force-push tag đã phát hành.
- Version trong `pubspec.yaml` có dạng `X.Y.Z+n`; tag/release dùng `vX.Y.Z` (không có `+n`). Phần `X.Y.Z` phải khớp chính xác; `n` là số build, tăng theo quy ước dự án và không tái sử dụng.
- Người vận hành/cổng là người sửa version, mở PR cổng → `main`, tạo tag, cập nhật bảng tiến độ và dọn nhánh. Agent phụ không sửa các file cổng quản lý hoặc bảng nghiệm thu.
- Chưa có keystore phát hành riêng: APK hiện ký bằng **debug key**. Có thể cài trực tiếp để thử nghiệm/phân phối nội bộ; **không dùng APK này để phát hành lên Google Play**. Muốn lên store phải thiết lập signing key riêng, bảo vệ bằng secrets và kiểm thử quy trình ký trước.

## Quy trình phát hành

### 1. Chốt phạm vi và xác nhận nhánh sạch

1. Chốt phiên bản mục tiêu `vX.Y.Z`, build number `+n`, nội dung phát hành, người QA và thời điểm phát hành. Kiểm tra chưa có tag/release cùng version; không tái sử dụng tag đã tồn tại.
2. Cổng xác nhận các PR dự kiến đã được nghiệm thu vào `arena/f249f525-microview`, nhánh cổng dựa trên `main` mới nhất, không còn thay đổi phát hành dang dở và lịch sử đi vào `main` vẫn tuyến tính. Không dùng merge commit để “sửa nhanh” lịch sử.
3. Chạy/kiểm tra CI xanh trên commit ứng viên. Workflow `CI` chạy analyze và test; không coi một lần chạy cũ trên commit khác là đủ. Dùng checklist QA thủ công ở dưới trước khi công bố, đặc biệt trên thiết bị Android thật.

Lệnh kiểm tra tham khảo (chạy trong checkout sạch; thay placeholder bằng version thật):

```bash
git fetch origin --prune --tags
git status --short
git log --graph --oneline --decorate --first-parent origin/main -20
git ls-remote --tags origin 'refs/tags/vX.Y.Z' 'refs/tags/vX.Y.Z^{}'
```

`git status --short` phải rỗng trước khi tạo tag; lệnh `ls-remote` phải không trả về tag mục tiêu. Nếu version/tag đã tồn tại hoặc có nghi vấn về commit nguồn, dừng lại để cổng/owner quyết định — không ghi đè.

### 2. Bump version trên nhánh cổng

1. Cổng cập nhật dòng `version:` trong `pubspec.yaml` thành `X.Y.Z+n` cho release đã thống nhất. Không sửa workflow để đổi Flutter/Gradle trong một lượt bump version thông thường.
2. Soát lại: phần `X.Y.Z` khớp tag dự kiến `vX.Y.Z`; build number `n` tăng theo lịch sử phát hành; thay đổi nằm trên nhánh cổng, không commit trực tiếp vào `main`.
3. Chờ CI chạy trên commit có version mới. Nếu có lỗi, xử lý trước khi mở PR phát hành; không tag một commit chưa xanh.

### 3. Đưa ứng viên lên `main` bằng rebase

1. Cổng mở PR từ `arena/f249f525-microview` vào `main`, nêu rõ version/tag mục tiêu và phạm vi release.
2. Chờ tất cả checks trên đúng PR/commit xanh, review nội dung và xác nhận không có file ngoài phạm vi.
3. Cổng merge bằng **rebase**. Sau merge, fetch lại `main`, xác nhận commit cuối trên `main` chứa đúng `pubspec.yaml` version và CI của commit đó xanh. Tag sẽ gắn vào commit `main` này — không gắn vào nhánh cổng trước khi merge.

### 4. Push tag để build APK và tạo GitHub Release

Từ checkout sạch, chọn đúng commit `origin/main` vừa được duyệt; thay `vX.Y.Z` bằng version thật:

```bash
git fetch origin --prune --tags
git switch main
git pull --ff-only origin main
git show -s --format='%H %s' HEAD
git tag -a vX.Y.Z -m "MicroView vX.Y.Z"
git push origin vX.Y.Z
```

Trước khi push, kiểm tra lại `HEAD` là commit release trên `main`, working tree sạch, `pubspec.yaml` có version `X.Y.Z+n`, và remote chưa có tag đó. Chỉ push **tag** sau khi PR cổng → `main` đã merge và CI xanh.

Theo `.github/workflows/release.yml`, push tag `v*` sẽ tự chạy workflow **Release Android** trên Ubuntu: checkout tag, cài JDK 17, dùng Flutter stable **3.35.5**, `flutter pub get`, `flutter test`, rồi `flutter build apk --release`. Workflow đổi tên APK thành `MicroView-vX.Y.Z.apk` và dùng `softprops/action-gh-release@v2` tạo GitHub Release kèm generated release notes. Không cần build tay hay tải APK lên trước.

`workflow_dispatch` cũng được khai báo trong workflow, nhưng đường chuẩn là push tag. Nếu cần chạy thủ công để khôi phục một lần chạy lỗi, chọn đúng tag `vX.Y.Z` làm ref và xác nhận trang run đang nhắm đúng tag; không dispatch từ một nhánh bất kỳ để giả lập phát hành.

### 5. Kiểm tra kết quả trên GitHub trước khi thông báo

Đợi run **Release Android** của đúng tag hoàn tất. Xác nhận cả bước test, build APK và tạo Release đều thành công; Release gắn đúng tag và có đúng một asset APK tên `MicroView-vX.Y.Z.apk`. Mở/download asset để kiểm tra file tải được, kích thước hợp lý và không phải file rỗng/hỏng. Ghi kích thước chính xác của bản mới; khoảng **54 MB** là mốc tham khảo của APK universal v0.1.0, không phải ngưỡng cố định.

Review phần release notes do GitHub tự tạo (`generate_release_notes: true`): tiêu đề/tag, các thay đổi, liên kết và nội dung hướng tới người dùng phải đúng; không công bố chi tiết nội bộ không cần thiết. Không thông báo release nếu tag, asset, notes hoặc run không khớp.

Nếu log runner không đọc được từ sandbox, mở **Annotations** của run/check trên GitHub trước — workflow được thiết kế để đưa lỗi build/test ra annotations. Không suy đoán nguyên nhân chỉ từ trạng thái đỏ. Sửa qua quy trình PR; nếu tag đã được công bố, không di chuyển/force-update tag hoặc âm thầm thay asset. Dừng phát hành và xin quyết định của owner/cổng về cách tạo bản sửa tiếp theo.

### 6. QA, cập nhật tiến độ và bản tin

1. Tải APK từ chính trang Release, thử cài và mở trên thiết bị Android mục tiêu; chạy các mục áp dụng trong `docs/project/RELEASE-QA-CHECKLIST.md` (first-run, nội dung offline TIER 1, TIER 2 khi online/offline, các màn chính). Ghi model/OS, ngày, kết quả và bằng chứng. Chỉ đánh dấu PASS những mục đã thực sự chạy; nếu có blocker, dừng thông báo “đã QA đạt” và mở việc sửa.
2. Cổng cập nhật `kanban.md` và bản tin thư/thông báo dự án sau khi có kết quả thật. Ghi tối thiểu: version + build, tag/commit, ngày, URL Release, tên và kích thước asset, kết quả CI, kết quả QA (hoặc còn chờ), vấn đề/nợ kỹ thuật. Không ghi “QA PASS” thay cho kiểm tra thực tế.
3. Với người dùng nâng cấp từ APK debug-signed, nhắc rằng Android có thể không cho cài đè nếu bản mới được ký bằng key khác; cần cân nhắc dữ liệu local trước khi gỡ/cài lại. Không hứa cập nhật đè cho tới khi đã kiểm tra chữ ký trên máy thật.

### 7. Quét nhánh stale sau phát hành

- Rà danh sách PR mở/đóng và nhánh remote sau khi release đã được xác minh. Xóa chỉ nhánh agent đã hoàn tất/được hấp thụ, không còn PR mở, không còn việc chưa hợp nhất, và không còn người/session đang dùng.
- **Không xóa** `main`, nhánh cổng `arena/f249f525-microview`, hoặc nhánh gắn với PR mở/công việc đang làm. Vì PR được rebase-merge, không dựa riêng vào phép kiểm tổ tiên commit để kết luận một nhánh đã được hấp thụ; đối chiếu trạng thái PR và nội dung thực tế.
- Ghi nhận nhánh giữ lại hoặc nhánh chưa thể dọn và lý do. Nếu không chắc, để nguyên và hỏi cổng/owner; không force-delete.

## Bài học từ release v0.1.0 (2026-12-10)

- Flutter stable mới hơn yêu cầu Gradle mới (tại thời điểm phát hành yêu cầu Gradle ≥ 9.3.1), trong khi template Android của dự án dùng Gradle 8.14 + AGP 8.11.1. Để không kéo theo nâng cấp Android template trong release, `release.yml` pin Flutter **3.35.5**. Không bỏ pin theo thói quen; nâng Flutter/Gradle/AGP cần một thay đổi riêng, có review và kiểm tra build.
- Log Actions raw không đọc được thuận tiện từ sandbox. Xem **Annotations** của workflow/check để đọc lỗi được trích xuất; workflow hiện phát lỗi build APK thành annotations.
- `flutter build apk --release` hiện tạo APK universal; v0.1.0 khoảng **54 MB**. Ghi nợ tối ưu `--split-per-abi` nếu cần giảm dung lượng tải; chưa triển khai trong runbook này và không tự đổi cách phát hành giữa một release.
- APK hiện ký bằng debug key: cài trực tiếp cho thử nghiệm được, nhưng không phải signing setup cho Play Store. Muốn lên store phải có keystore riêng và quy trình lưu secrets an toàn; không commit key/secret vào repo.

## Checklist cho lần phát hành kế tiếp

> **Mẫu trống:** để nguyên các ô chưa đánh dấu cho tới khi release kế tiếp thực sự được thực hiện. Copy/ghi kết quả theo từng version; không dùng checklist này để khẳng định đã phát hành.

### Trước khi tag

- [ ] Chốt `vX.Y.Z`, build `+n`, phạm vi, người phụ trách và lịch phát hành.
- [ ] Xác nhận tag chưa tồn tại; không tái sử dụng một tag cũ.
- [ ] Tất cả thay đổi phát hành đã được nghiệm thu vào nhánh cổng; nhánh cổng cập nhật từ `main`, history `main` tuyến tính.
- [ ] Cổng đã bump `pubspec.yaml` thành `X.Y.Z+n`; version khớp tag và build number không bị tái sử dụng.
- [ ] CI xanh trên đúng ứng viên có version mới; PR cổng → `main` được review và rebase-merge.
- [ ] `main` sau merge có CI xanh; working tree sạch và tag sẽ trỏ đúng commit `main`.
- [ ] Các mục QA thủ công cần thiết trong `RELEASE-QA-CHECKLIST.md` đã được chạy thật hoặc có lý do/blocker được ghi rõ.

### Build và xác minh GitHub Release

- [ ] Push tag `vX.Y.Z` lên `origin` sau khi merge/CI hoàn tất.
- [ ] Workflow **Release Android** chạy trên đúng tag; test, build và tạo Release đều xanh.
- [ ] Release gắn đúng tag `vX.Y.Z`; asset `MicroView-vX.Y.Z.apk` tồn tại, tải được, mở/kiểm tra được và có kích thước ghi nhận.
- [ ] Generated release notes đã được đọc và khớp với nội dung phát hành.
- [ ] APK tải từ Release đã cài/mở thử trên thiết bị mục tiêu; ghi thiết bị, Android version và kết quả.
- [ ] Kết quả QA thực tế, ngoại lệ và vấn đề tồn đọng được lưu; không tự đánh dấu PASS cho mục chưa kiểm.

### Sau phát hành

- [ ] Cập nhật `kanban.md` và bản tin thư/thông báo dự án với version, tag, URL, asset/size, CI, QA và nợ kỹ thuật.
- [ ] Thông báo người dùng chỉ sau khi asset và kết quả cần thiết đã xác minh; nêu rõ lưu ý ký debug nếu còn áp dụng.
- [ ] Rà PR/nhánh stale; chỉ dọn nhánh đã hoàn tất và không còn người sử dụng; giữ lại nhánh cổng, PR mở và công việc chưa nghiệm thu.
- [ ] Ghi lại điều chỉnh cần làm cho release kế tiếp (ví dụ split-per-ABI hoặc signing Play Store) thay vì thay đổi luồng phát hành ngoài kế hoạch.

## Mẫu ghi nhận release

| Trường | Ghi nhận |
|---|---|
| Version / build | `vX.Y.Z` / `+n` |
| Tag / commit trên `main` |  |
| Ngày phát hành (UTC) |  |
| GitHub Release |  |
| Asset / kích thước | `MicroView-vX.Y.Z.apk` /  |
| CI / workflow run |  |
| QA (thiết bị, OS, kết quả) |  |
| Nợ kỹ thuật / follow-up |  |
