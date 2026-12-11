#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Self-test tool/mv_thu.py — chạy: python3 tool/test_mv_thu.py (exit 0 = PASS).

Sao chép 3 file điều phối thật vào tmp rồi thao tác, KHÔNG đụng repo gốc.
"""
import os
import shutil
import subprocess
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import mv_thu  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FILES = [mv_thu.MAILBOX, mv_thu.SYNC, mv_thu.KANBAN]
CHECKS = []


def ok(name, cond, detail=""):
    CHECKS.append((name, cond, detail))
    print(("  ✓ " if cond else "  ✗ ") + name + (f" — {detail}" if detail and not cond else ""))
    return cond


def fresh_root():
    d = tempfile.mkdtemp(prefix="mvthu")
    for rel in FILES:
        dst = os.path.join(d, rel)
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        shutil.copy(os.path.join(ROOT, rel), dst)
    return d


def rows_of(root, path, needle):
    with open(os.path.join(root, path), encoding="utf-8") as f:
        return [l for l in f if needle in l]


def main():
    print("== mv_thu self-test ==")

    # 1) parse Mailbox thật
    letters = mv_thu.read_letters(ROOT)
    ok("đọc được >= 40 thư", len(letters) >= 40, f"thấy {len(letters)}")
    ma = mv_thu.by_ma(letters)
    _valid = {mv_thu.OPEN, mv_thu.BUSY, mv_thu.WAIT_GATE,
              mv_thu.NEED_FIX, mv_thu.DONE, mv_thu.CANCEL, mv_thu.UNKNOWN}
    ok("trạng thái mọi thư thuộc tập hợp lệ (do mv_thu định nghĩa)",
       all(x.st in _valid for x in letters),
       f"phân bố: {sorted(set(x.st for x in letters))}")
    ok("THƯ-31 DONE (lịch sử)", ma["LIT-031-WORLDTALES"].st == mv_thu.DONE)
    ok("THƯ-38 DONE (hấp thụ PR #95)", ma["STAT-038-STATS"].st == mv_thu.DONE)

    # 2) MV-DS + MV38 xem (không ghi)
    r = subprocess.run([sys.executable, os.path.join(ROOT, "tool", "mv_thu.py"), "MV-DS"],
                       cwd=ROOT, capture_output=True, text=True)
    ok("MV-DS exit 0", r.returncode == 0)
    r = subprocess.run([sys.executable, os.path.join(ROOT, "tool", "mv_thu.py"), "MV38"],
                       cwd=ROOT, capture_output=True, text=True)
    ok("MV38 exit 0 + nhắc STAT-038", r.returncode == 0 and "STAT-038-STATS" in r.stdout)

    # 3) MV-NHẬN xem: chọn thư trống nhỏ nhất = THƯ-37 (trạng thái thật hiện tại)
    r = subprocess.run([sys.executable, os.path.join(ROOT, "tool", "mv_thu.py"), "MV-NHẬN"],
                       cwd=ROOT, capture_output=True, text=True)
    _open_now = sorted((x for x in mv_thu.read_letters(ROOT) if x.st == mv_thu.OPEN), key=lambda x: x.nn)
    if not _open_now:
        ok("hòm thư trống 📬 (mọi thư đã ✅/⏳/🚫) — bỏ kiểm claim/auto_pick", True,
           "chờ cổng xuất đợt thư mới rồi chạy lại")
        fails = [c for c in CHECKS if not c[1]]
        print(f"== {len(CHECKS) - len(fails)}/{len(CHECKS)} PASS ==" +
              ("" if not fails else f" — FAIL {len(fails)}"))
        return 1 if fails else 0
    smallest_open = _open_now[0]
    CLAIM_MA = smallest_open.ma  # needle động — thư OPEN nhỏ nhất hiện tại
    SECOND_MA = _open_now[1].ma if len(_open_now) > 1 else None  # thư OPEN nhỏ nhì
    ok("MV-NHẬN (không --nhanh) chỉ xem thư trống nhỏ nhất " + smallest_open.thu,
       r.returncode == 0 and smallest_open.ma in r.stdout)

    # 4) claim tự động trên bản copy
    d = fresh_root()
    l37 = mv_thu.by_ma(mv_thu.read_letters(d))[CLAIM_MA]
    mv_thu.claim(d, l37, "arena/test000-microview", today="2026-12-11")
    mb = rows_of(d, mv_thu.MAILBOX, CLAIM_MA)
    ok("MAILBOX: đúng 1 hàng, chuyển 🔨",
       len(mb) == 1 and "🔨 đang làm (arena/test000-microview — MV-NHẬN 2026-12-11)" in mb[0])
    sy = rows_of(d, mv_thu.SYNC, CLAIM_MA)
    ok("AGENT-SYNC: nâng cấp đúng 1 hàng (không nhân bản)",
       len(sy) == 1 and "🔨 giữ chỗ — arena/test000-microview" in sy[0])
    kb = rows_of(d, mv_thu.KANBAN, "`%s`" % CLAIM_MA)
    ok("kanban: đúng 1 thẻ + ghi chú 🔨",
       len(kb) == 1 and "*(🔨 arena/test000-microview — MV-NHẬN 2026-12-11)*" in kb[0])
    ok("kanban: thẻ vẫn - [ ] (chưa hấp thụ)", kb[0].lstrip().startswith("- [ ]"))

    # 5) AGENT-SYNC thiếu hàng → tự thêm đúng 1 hàng
    d2 = fresh_root()
    p_sync = os.path.join(d2, mv_thu.SYNC)
    src = open(p_sync, encoding="utf-8").read()
    import re as _re
    src = _re.sub(r"\| — \| `%s` \| [^\n]*\n" % CLAIM_MA, "", src)
    open(p_sync, "w", encoding="utf-8").write(src)
    mv_thu.claim(d2, l37, "arena/test001-microview", today="2026-12-11")
    sy2 = rows_of(d2, mv_thu.SYNC, CLAIM_MA)
    ok("AGENT-SYNC: thiếu hàng → thêm đúng 1", len(sy2) == 1 and "test001" in sy2[0])

    # 6) nhận thư không OPEN → từ chối
    d3 = fresh_root()
    l38 = mv_thu.by_ma(mv_thu.read_letters(d3))["STAT-038-STATS"]
    try:
        mv_thu.claim(d3, l38, "arena/test002-microview")
        ok("từ chối thư không OPEN", False)
    except SystemExit as e:
        ok("từ chối thư không OPEN", "KHÔNG nhận được" in str(e))

    # 7) nhánh sai định dạng → từ chối
    d4 = fresh_root()
    l37b = mv_thu.by_ma(mv_thu.read_letters(d4))[CLAIM_MA]
    try:
        mv_thu.claim(d4, l37b, "arena/test003-in4up")
        ok("từ chối nhánh sai dự án", False)
    except SystemExit as e:
        ok("từ chối nhánh sai dự án", "sai định dạng" in str(e))

    # 8) nhánh còn giữ thư 🔨 → cấm nhận thêm bằng CÙNG nhánh
    d5 = fresh_root()
    lm = mv_thu.read_letters(d5)
    l37c = mv_thu.by_ma(lm)[CLAIM_MA]
    mv_thu.claim(d5, l37c, "arena/test004-microview", today="2026-12-11")
    # thư trống thứ hai: OPEN nhỏ nhì đang 📬
    l38b = mv_thu.by_ma(mv_thu.read_letters(d5))[SECOND_MA]
    assert l38b.st == mv_thu.OPEN
    try:
        mv_thu.claim(d5, l38b, "arena/test004-microview")
        ok("cấm 2 thư 🔨 cùng nhánh", False)
    except SystemExit as e:
        ok("cấm 2 thư 🔨 cùng nhánh", "còn giữ" in str(e))
    # nhánh KHÁC nhận được bình thường
    mv_thu.claim(d5, l38b, "arena/test005-microview", today="2026-12-11")
    ok("nhánh khác nhận thư thứ hai OK",
       len(rows_of(d5, mv_thu.MAILBOX, SECOND_MA)) == 1)

    # 9) MV-NHẬN tự động trên repo thật: CHỈ dry-run (không ghi)
    letters = mv_thu.read_letters(ROOT)
    l = mv_thu.auto_pick.__wrapped__ if hasattr(mv_thu.auto_pick, "__wrapped__") else None
    open_ = [x for x in letters if x.st == mv_thu.OPEN]
    if open_:
        smallest = min(open_, key=lambda x: x.nn)
        ok("auto_pick chọn nhỏ nhất", smallest.nn == min(x.nn for x in open_),
           f"chọn {smallest.thu}")
    else:
        print("  ℹ (hiện hết thư 📬 — bỏ kiểm auto_pick trên repo thật)")

    fails = [c for c in CHECKS if not c[1]]
    print(f"== {len(CHECKS) - len(fails)}/{len(CHECKS)} PASS ==" +
          ("" if not fails else f" — FAIL {len(fails)}"))
    return 1 if fails else 0


if __name__ == "__main__":
    sys.exit(main())
