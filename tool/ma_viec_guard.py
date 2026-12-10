#!/usr/bin/env python3
"""ma_viec_guard — CỔNG MÁY kiểm mã việc khớp lệnh (kế thừa In4Up).

Chạy TRONG CI trên mọi push (không lọc path), ngay sau checkout — trước
mọi bước cần Flutter: đỏ sau ~1 giây thay vì sau 25 phút.

6 phép kiểm:
  [1] MÃ SAI DỮ  — mọi mã `<VÙNG>-<SỐ>-<VIỆC>` trong 3 file phải khớp
                   chuẩn ^[A-Z]{2,10}-\\d{3}-[A-Z0-9-]+$
  [2] MÃ TRÙNG   — mỗi mã chỉ được 1 dòng bảng trong AGENT-SYNC +
                   đúng 1 tiêu đề PACK trong TASK-PACKS
  [3] MÃ MỒ CÔI  — mã có PACK nhưng thiếu dòng bảng AGENT-SYNC (và ngược lại)
  [4] PROMPT THIẾU CÂU XƯNG DANH — mỗi PACK phải chứa nguyên văn
                   `EM NHẬN <MÃ> — nhánh <...>` (Bước 0 KHAI BÁO DANH TÍNH)
  [5] KANBAN THIẾU CARD — 4 chỗ khớp lệnh: mỗi mã PACK phải có trong kanban.md
  [6] KHAI BÁO LỆCH NHÁNH PR — trong PR (GITHUB_HEAD_REF), chỉ log do PR NÀY
      đem về (MA_VIEC_PR_LOGS — ci.yml lấy từ API pulls/files) buộc phải chứa
      `EM NHẬN <MÃ> — nhánh <nhánh-PR-thật>`; log lịch sử của thợ khác
      (nhánh đã hấp thụ — struck-through trong AGENT-SYNC) là đúng của nó,
      KHÔNG phải lỗi của PR này (fix false-positive do TEST-004 phát hiện).
      Fallback khi không có MA_VIEC_PR_LOGS: mọi DECL phải khớp head_ref hoặc
      thuộc nhánh đã hấp thụ.

Thiết kế an toàn:
- File khung (AGENT-SYNC/TASK-PACKS/kanban) KHÔNG tồn tại ở nhánh đó
  ⇒ exit 0 (không tự tạo file, không đỏ oan nhánh chưa có khung).
- Không có GITHUB_HEAD_REF (push thường/local) ⇒ bỏ qua phép [6].
"""
import os
import re
import sys

FILES = {
    "sync": "docs/project/AGENT-SYNC.md",
    "packs": "docs/project/TASK-PACKS.md",
    "kanban": "kanban.md",
}

CODE_STRICT = re.compile(r"^[A-Z]{2,10}-\d{3}-[A-Z0-9-]+$")
# Rộng hơn chuẩn: bắt cả mã rác để kiểm sai dạng (nhưng bỏ SHA/hash mọi loại)
CODE_LOOSE = re.compile(r"(?<![\w/@-])([A-Za-z]{2,10}-\d{1,4}-[A-Za-z0-9\-]{1,40})")
PACK_TITLE = re.compile(r"^## PACK-\d+ · MÃ VIỆC `([A-Za-z0-9-]+)`", re.M)
DECL = re.compile(r"EM NHẬN ([A-Za-z0-9-]+) — nhánh (\S+)")
TABLE_CODE = re.compile(
    r"^\|\s*(?:~{2}`arena/[^`]*`~{2}|`arena/[^`]*`|—)[^|]*\|\s*`([A-Za-z0-9-]+)`\s*\|",
    re.M,
)

errors = []


def fail(msg):
    print(f"::error::{msg}")
    errors.append(msg)


def load(name):
    path = FILES[name]
    if not os.path.exists(path):
        return None
    with open(path, encoding="utf-8") as f:
        return f.read()


def main():
    docs = {k: load(k) for k in FILES}
    missing = [k for k, v in docs.items() if v is None]
    if missing:
        print(f"::notice::ma_viec_guard: thiếu {missing} ở nhánh này — bỏ qua (không đỏ oan).")
        return 0

    packs_src, sync_src, kanban_src = docs["packs"], docs["sync"], docs["kanban"]

    # [1] MÃ SAI DỮ — mọi mã bắt được trong 3 file phải khớp chuẩn
    for name, src in (("TASK-PACKS", packs_src), ("AGENT-SYNC", sync_src), ("kanban", kanban_src)):
        for m in CODE_LOOSE.finditer(src):
            code = m.group(1)
            if not CODE_STRICT.match(code):
                fail(f"[1] MÃ SAI DỮ: '{code}' trong {name} không khớp "
                     f"^[A-Z]{{2,10}}-\\d{{3}}-[A-Z0-9-]+$")

    # PACK + mã
    pack_titles = PACK_TITLE.findall(packs_src)
    if not pack_titles:
        fail("[2] TASK-PACKS không có tiêu đề PACK nào (## PACK-n · MÃ VIỆC `...`)")

    # [2] MÃ TRÙNG trong tiêu đề PACK
    seen = {}
    for code in pack_titles:
        seen[code] = seen.get(code, 0) + 1
    for code, n in seen.items():
        if n > 1:
            fail(f"[2] MÃ TRÙNG: '{code}' xuất hiện {n} tiêu đề PACK (phải đúng 1)")

    # [4] PROMPT THIẾU CÂU XƯNG DANH — mỗi block PACK chứa DECL đúng mã của nó
    blocks = re.split(r"^## PACK-\d+ · MÃ VIỆC `[A-Za-z0-9-]+`", packs_src, flags=re.M)[1:]
    for title, block in zip(pack_titles, blocks):
        if not re.search(rf"EM NHẬN {re.escape(title)} — nhánh", block):
            fail(f"[4] THIẾU CÂU XƯNG DANH: PACK '{title}' không chứa "
                 f"'EM NHẬN {title} — nhánh <...>' (Bước 0)")

    # [3] MÃ MỒ CÔI — bảng AGENT-SYNC ↔ PACK (2 chiều)
    table_codes = TABLE_CODE.findall(sync_src)
    dup = {}
    for code in table_codes:
        dup[code] = dup.get(code, 0) + 1
    for code, n in dup.items():
        if n > 1:
            fail(f"[2] MÃ TRÙNG: '{code}' có {n} dòng bảng AGENT-SYNC (phải đúng 1)")
    for code in sorted(set(pack_titles) - set(table_codes)):
        fail(f"[3] MÃ MỒ CÔI: '{code}' có PACK nhưng KHÔNG có dòng bảng AGENT-SYNC")
    for code in sorted(set(table_codes) - set(pack_titles)):
        fail(f"[3] MÃ MỒ CÔI: '{code}' có dòng bảng AGENT-SYNC nhưng không có PACK")

    # [5] KANBAN THIẾU CARD — mỗi mã PACK phải xuất hiện trong kanban.md
    for code in set(pack_titles):
        if code not in kanban_src:
            fail(f"[5] KANBAN THIẾU CARD: mã '{code}' không xuất hiện trong kanban.md "
                 f"(khớp lệnh 4 chỗ)")

    # [6] KHAI BÁO LỆCH NHÁNH PR — chỉ chạy khi có context PR
    # Phạm vi chính xác: chỉ log do PR này đem về (MA_VIEC_PR_LOGS, do ci.yml
    # tính từ API pulls/files) phải khai báo đúng nhánh PR. Log của thợ khác
    # trong merge tree khai nhánh khác là BÌNH THƯỜNG (họ chạy PR riêng) —
    # không đỏ oan. Nhánh đã hấp thụ (struck-through trong AGENT-SYNC) = lịch
    # sử, miễn kiểm.
    head_ref = os.environ.get("GITHUB_HEAD_REF", "").strip()
    if head_ref:
        logs_dir = "docs/project/agent-logs"
        if os.path.isdir(logs_dir):
            sync_src = docs.get("sync") or ""
            absorbed = set(re.findall(r"~{2}`(arena/[^`\s]+)`~{2}", sync_src))
            pr_logs_env = os.environ.get("MA_VIEC_PR_LOGS")
            pr_logs = (
                set(s.strip() for s in pr_logs_env.split(",") if s.strip())
                if pr_logs_env is not None
                else None
            )
            for fname in os.listdir(logs_dir):
                if not fname.endswith(".md") or fname == "README.md":
                    continue
                with open(os.path.join(logs_dir, fname), encoding="utf-8") as f:
                    log_src = f.read()
                decls = DECL.findall(log_src)
                if not decls:
                    fail(f"[6] LOG KHÔNG XƯNG DANH: '{fname}' không có câu "
                         f"'EM NHẬN <MÃ> — nhánh <...>' nào")
                elif pr_logs is not None:
                    # Danh sách file đổi có mặt ⇒ ngữ cảnh PR thật.
                    # OK nếu log khai ĐÚNG nhánh PR, HOẶC mọi nhánh khai đều
                    # đã hấp thụ (log lịch sử của thợ cũ — nhánh cổng tổng
                    # hợp commit thợ qua rebase nên log thợ nằm trong diff
                    # PR cổng→main: đó là LỊCH SỬ, không phải lệch nhánh.
                    # Bằng chứng thật: PR #41 đỏ oan 4 log PACK-5..8).
                    branches = {b for _, b in decls}
                    if head_ref not in branches and not branches <= absorbed:
                        fail(f"[6] KHAI BÁO LỆCH NHÁNH: '{fname}' (log PR này "
                             f"đem về) khai báo "
                             f"{sorted(branches)} nhưng PR thật "
                             f"chạy trên '{head_ref}'")
                else:
                    # Fallback (không có danh sách file đổi): bảo thủ hơn —
                    # mọi DECL phải khớp head_ref hoặc là nhánh đã hấp thụ.
                    for _code, branch in decls:
                        if branch != head_ref and branch not in absorbed:
                            fail(f"[6] KHAI BÁO LỆCH NHÁNH: '{fname}' khai báo "
                                 f"nhánh '{branch}' nhưng PR thật chạy trên "
                                 f"'{head_ref}'")
                for code, _branch in decls:
                    if code not in set(pack_titles) and not CODE_STRICT.match(code):
                        fail(f"[6] MÃ RÁC trong log '{fname}': '{code}'")

    if errors:
        print(f"--- ma_viec_guard: {len(errors)} lỗi — EXIT 1")
        return 1
    print(f"--- ma_viec_guard: OK ({len(pack_titles)} mã việc khớp lệnh 4 chỗ)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
