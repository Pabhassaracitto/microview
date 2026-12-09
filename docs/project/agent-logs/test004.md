# TEST-004-ENGINE — Agent log (PACK-4 · unit test engine/lifecycle)

EM NHẬN TEST-004-ENGINE — nhánh arena/1e164320-microview

- **Mã việc:** `TEST-004-ENGINE` (PACK-4)
- **Nhánh:** `arena/1e164320-microview` (base `main` @ `279e6c8`)
- **PR đích:** `arena/f249f525-microview` (nhánh cổng)
- **Kiểm mã trùng trước khi nhận:**
  - `grep 'TEST-004-ENGINE' docs/project/AGENT-SYNC.md` → `🟡 mới phân công — chờ agent nhận`
  - `git log --oneline --all --grep='TEST-004-ENGINE'` → rỗng
  - ⇒ **NHẬN** (bảng quyết định trong `docs/project/MA-VIEC-KHOP-LENH.md`).

## Tiến độ

| Thời điểm | Trạng thái | Commit |
|---|---|---|
| bắt đầu | 🟡 mới nhận — chưa có commit | — |

## Ghi chú môi trường

Sandbox này **không tải được Flutter/Dart SDK cục bộ** (chặn
`storage.googleapis.com` + `pub.dev`) ⇒ không chạy `flutter test` tại máy.
CI GitHub Actions (`.github/workflows/ci.yml`) là trạng thái chân lý — đúng
thiết kế của repo ("CI thay cho việc chạy SDK cục bộ").

## Đã làm

_(cập nhật ở commit kế)_

## PHÁT HIỆN BUG

_(cập nhật ở commit kế)_

## CI

- ⏳ chờ chạy CI trên nhánh.

## CẦN GATEWAY WIRE

- Không có — PACK-4 chỉ **thêm `test/`**, không đụng `lib/`.
