#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""MV-THU — bộ điều phối hòm thư MicroView (MV = Micro View).

Owner nhắn cho agent mới CHỈ 1 từ:
  • "MV38"        → agent chạy: python3 tool/mv_thu.py MV38
  • "MV - Nhận thư" → agent chạy: python3 tool/mv_thu.py MV-NHẬN --nhanh arena/<id>-microview

Lệnh:
  MV38                          xem thư THƯ-38 (mã, prompt, trạng thái, cách nhận)
  MV38 --nhanh <nhánh>          nhận thẳng thư 38
  MV-NHẬN --nhanh <nhánh>       tự chọn thư 📬 CHỜ NHẬN có số NHỎ NHẤT + giữ chỗ
  MV-NHẬN                       chỉ xem thư trống nhỏ nhất (không giữ chỗ)
  MV-DS                         danh sách toàn bộ thư + trạng thái

Vòng đời: 📬 CHỜ NHẬN → 🔨 ĐANG LÀM → ⏳ CHỜ CỔNG (PR #N) → ✅ ĐÃ ĐÓNG
                              ↘ 🔴 CẦN FIX (PR #N) → (fix xong → ⏳)
Luật: PR đã MỞ (⏳ hoặc 🔴) = thợ TỰ DO nhận thư mới trên NHÁNH MỚI.
"""
import argparse
import datetime
import os
import re
import subprocess
import sys

GATE_BRANCH = "arena/f249f525-microview"
MAILBOX = "docs/project/MAILBOX.md"
SYNC = "docs/project/AGENT-SYNC.md"
KANBAN = "kanban.md"
TASK_PACKS = "docs/project/TASK-PACKS.md"

ROW_RE = re.compile(
    r"^\| (THƯ-(\d+)) \| `([^`]+)` \| ([^|]+) \| ([^|]+) \|"
)

# Trạng thái
OPEN, BUSY, WAIT_GATE, NEED_FIX, DONE, CANCEL, UNKNOWN = (
    "OPEN", "BUSY", "WAIT_GATE", "NEED_FIX", "DONE", "CANCEL", "UNKNOWN")

VN = {OPEN: "📬 CHỜ NHẬN", BUSY: "🔨 ĐANG LÀM", WAIT_GATE: "⏳ CHỜ CỔNG",
      NEED_FIX: "🔴 CẦN FIX", DONE: "✅ ĐÃ ĐÓNG", CANCEL: "🚫 HỦY",
      UNKNOWN: "? KHÔNG RÕ"}


def classify(status):
    if "✅" in status:
        return DONE
    if "🚫" in status:
        return CANCEL
    if "⏳" in status:
        return WAIT_GATE
    if "🔴" in status:
        return NEED_FIX
    if "🔨" in status or "🟡" in status:
        return BUSY
    if "📬" in status:
        return OPEN
    return UNKNOWN


class Letter:
    def __init__(self, thu, nn, ma, desc, status, path, line_no):
        self.thu, self.nn, self.ma = thu, nn, ma
        self.desc, self.status = desc.strip(), status.strip()
        self.path, self.line_no = path, line_no

    @property
    def st(self):
        return classify(self.status)

    def __repr__(self):
        return f"<{self.thu} {self.ma} {VN[self.st]}>"


def read_letters(root):
    letters = []
    p = os.path.join(root, MAILBOX)
    with open(p, encoding="utf-8") as f:
        for i, line in enumerate(f, 1):
            m = ROW_RE.match(line)
            if m:
                letters.append(Letter(m.group(1), int(m.group(2)), m.group(3),
                                      m.group(4), m.group(5), p, i))
    return letters


def by_ma(letters):
    return {l.ma: l for l in letters}


def prompt_hint(root, ma):
    """Vị trí prompt trong TASK-PACKS.md (nếu có)."""
    p = os.path.join(root, TASK_PACKS)
    if not os.path.exists(p):
        return None
    with open(p, encoding="utf-8") as f:
        for i, line in enumerate(f, 1):
            if f"`{ma}`" in line and line.startswith("## PACK"):
                return f"{TASK_PACKS}:{i}"
    return None


def _split_row(line):
    return line.rstrip("\n").split("|")


def _set_cell(line, idx, value):
    cells = _split_row(line)
    cells[idx] = f" {value} "
    return "|".join(cells) + "\n"


def edit_mailbox_status(root, ma, new_status):
    p = os.path.join(root, MAILBOX)
    with open(p, encoding="utf-8") as f:
        lines = f.readlines()
    hit = 0
    for i, line in enumerate(lines):
        m = ROW_RE.match(line)
        if m and m.group(3) == ma:
            lines[i] = _set_cell(line, 4, new_status)
            hit += 1
    assert hit == 1, f"MAILBOX: mã {ma} xuất hiện {hit} lần (phải là 1)"
    with open(p, "w", encoding="utf-8") as f:
        f.writelines(lines)


def edit_sync_row(root, ma, new_status, desc=None):
    """NÂNG CẤP dòng sẵn có (guard [2] cấm 2 dòng cùng mã); thiếu thì thêm."""
    p = os.path.join(root, SYNC)
    with open(p, encoding="utf-8") as f:
        lines = f.readlines()
    hit = 0
    for i, line in enumerate(lines):
        if re.match(r"^\| [^|]+\| `" + re.escape(ma) + r"` \|", line):
            lines[i] = _set_cell(line, 4, new_status)
            hit += 1
    if hit == 0:
        row = (f"| — | `{ma}` | {desc or '—'} | {new_status} | — | — | — |\n")
        # chèn sau hàng bảng cuối cùng của file
        last = max(i for i, l in enumerate(lines) if l.startswith("| "))
        lines.insert(last + 1, row)
        hit = 1
    assert hit == 1, f"AGENT-SYNC: mã {ma} xuất hiện {hit} lần (phải là 1)"
    with open(p, "w", encoding="utf-8") as f:
        f.writelines(lines)


def edit_kanban_note(root, ma, note):
    p = os.path.join(root, KANBAN)
    with open(p, encoding="utf-8") as f:
        lines = f.readlines()
    hit = 0
    for i, line in enumerate(lines):
        if f"`{ma}`" in line and line.lstrip().startswith("- ["):
            base = re.sub(r"\s*\*\([^)]*\)\*\s*$", "", line.rstrip("\n"))
            lines[i] = f"{base} *({note})*\n"
            hit += 1
    assert hit == 1, f"kanban: mã {ma} xuất hiện {hit} thẻ (phải là 1)"
    with open(p, "w", encoding="utf-8") as f:
        f.writelines(lines)


def worker_active_letters(root, branch):
    """Thư nhánh này đang giữ (🔨/🔴) — cấm nhận thêm bằng CÙNG nhánh."""
    out = []
    for l in read_letters(root):
        if l.st in (BUSY, NEED_FIX) and branch in l.status:
            out.append(l)
    return out


def validate_branch(branch):
    if not re.match(r"^arena/[A-Za-z0-9_-]+-microview$", branch):
        raise SystemExit(
            f"[MV] nhánh '{branch}' sai định dạng — phải là arena/<id>-microview")


def claim(root, letter, branch, today=None):
    """Giữ chỗ 1 thư: sửa MAILBOX + AGENT-SYNC + kanban. Ném SystemExit nếu cấm."""
    validate_branch(branch)
    if letter.st != OPEN:
        raise SystemExit(
            f"[MV] {letter.thu} ({letter.ma}) đang {VN[letter.st]} — KHÔNG nhận được.\n"
            f"     Chạy 'MV-DS' để chọn thư 📬 khác.")
    clash = [l for l in worker_active_letters(root, branch) if l.ma != letter.ma]
    if clash:
        ds = ", ".join(f"{l.thu}·{l.ma}" for l in clash)
        raise SystemExit(
            f"[MV] nhánh {branch} còn giữ {ds} ở trạng thái 🔨/🔴.\n"
            f"     Mở PR xanh cho thư đó (→⏳) hoặc dùng NHÁNH MỚI cắt từ "
            f"origin/{GATE_BRANCH} mới nhất cho thư này.")
    today = today or datetime.date.today().isoformat()
    edit_mailbox_status(root, letter.ma,
                        f"🔨 đang làm ({branch} — MV-NHẬN {today})")
    edit_sync_row(root, letter.ma, f"🔨 giữ chỗ — {branch} (MV-NHẬN {today})",
                  desc=letter.desc)
    edit_kanban_note(root, letter.ma, f"🔨 {branch} — MV-NHẬN {today}")
    return letter


def next_steps(root, letter, branch):
    return f"""[MV] ĐÃ GIỮ CHỖ {letter.thu} · {letter.ma} — nhánh {branch}
[MV] Prompt: {prompt_hint(root, letter.ma) or 'xem MAILBOX.md hàng ' + letter.thu}
[MV] Việc cần làm NGAY (giữ chỗ chỉ có hiệu lực sau khi PUSH):
  1. git fetch origin && git switch -c {branch} origin/{GATE_BRANCH}
     (NHÁNH MỚI từ cổng mới nhất — không tái dùng nhánh cũ, tránh guard [6] lệch nhánh)
  2. Tạo log  docs/project/agent-logs/<ten>.md  với dòng đầu:
       EM NHẬN {letter.ma} — nhánh {branch}
  3. Commit '<MÃ>: khai báo + khung log' → push → mở PR vào {GATE_BRANCH}
     (PR khai báo sớm = chứng nhận giữ chỗ; timestamp GitHub là thứ bậc tranh chấp)
  4. Làm theo prompt; PR xanh ⇒ chạy lại: python3 tool/mv_thu.py MV-NHẬN --nhanh <nhánh-mới>
     (PR đã mở = tự do nhận thư kế — KHÔNG cần chờ merge)"""


def show(root, letters, nn, branch=None, do_claim=False):
    hit = [l for l in letters if l.nn == nn]
    if not hit:
        nums = sorted(l.nn for l in letters)
        raise SystemExit(f"[MV] không có THƯ-{nn}. Số hợp lệ: {nums[0]}..{nums[-1]}")
    l = hit[0]
    print(f"[MV] {l.thu} ({'MV'+str(l.nn)}) · {l.ma}")
    print(f"[MV] Gói việc: {l.desc.strip()}")
    print(f"[MV] Trạng thái: {l.status}  ({VN[l.st]})")
    print(f"[MV] Prompt: {prompt_hint(root, l.ma) or MAILBOX}")
    if l.st == DONE:
        print("[MV] Thư đã đóng — đừng làm lại. Chọn thư khác (MV-DS).")
        return
    if l.st in (BUSY, NEED_FIX, WAIT_GATE):
        print(f"[MV] Đã có thợ giữ ({'PR đang mở' if l.st != BUSY else 'đang làm'})"
              f" — đừng nhận trùng. Xem MV-DS để chọn thư 📬.")
        return
    if do_claim:
        if not branch:
            raise SystemExit("[MV] --nhan cần --nhanh arena/<id>-microview")
        claim(root, l, branch)
        print(next_steps(root, l, branch))
    else:
        print(f"[MV] Nhận luôn:  python3 tool/mv_thu.py MV{nn} --nhan "
              f"--nhanh arena/<id>-microview")
        print(f"[MV] Hoặc tự chọn thư trống nhỏ nhất:  python3 tool/mv_thu.py "
              f"MV-NHẬN --nhanh arena/<id>-microview")


def auto_pick(letters):
    open_ = [l for l in letters if l.st == OPEN]
    if not open_:
        waiting = sorted((l for l in letters if l.st in (WAIT_GATE, NEED_FIX)),
                         key=lambda l: l.nn)
        print("[MV] Hết thư 📬 — hộp thư trống, chờ cổng xuất thư mới.")
        if waiting:
            print("[MV] Đang chờ cổng xử lý: "
                  + ", ".join(f"{l.thu}·{l.ma}({VN[l.st].split()[0]})" for l in waiting))
        raise SystemExit(2)
    return min(open_, key=lambda l: l.nn)


def listing(letters):
    print("[MV] HÒM THƯ MICROVIEW — " + str(len(letters)) + " thư")
    for l in sorted(letters, key=lambda l: l.nn):
        pr = ""
        m = re.search(r"PR (#\d+)", l.status)
        if m:
            pr = " " + m.group(1)
        print(f"  MV{l.nn:<3} {l.ma:<24} {VN[l.st]}{pr}")


def main(argv=None):
    ap = argparse.ArgumentParser(add_help=True)
    ap.add_argument("lenh", help="MV38 | MV-NHẬN (MV-NHAN) | MV-DS")
    ap.add_argument("--nhanh", "--nhan", dest="nhanh", default=None,
                    help="nhánh của bạn arena/<id>-microview")
    ap.add_argument("--commit", action="store_true",
                    help="tự commit 3 file điều phối sau khi giữ chỗ")
    a = ap.parse_args(argv)
    root = os.getcwd()
    letters = read_letters(root)
    if not letters:
        raise SystemExit("[MV] không đọc được hàng thư nào trong " + MAILBOX)
    cmd = a.lenh.strip().upper().replace("MV-NHAN-THU", "MV-NHAN")
    if cmd == "MV-DS":
        listing(letters)
        return 0
    if cmd in ("MV-NHẬN", "MV-NHAN"):
        if not a.nhanh:
            # chỉ xem, không giữ chỗ
            l = auto_pick(letters)
            print(f"[MV] Thư trống nhỏ nhất: {l.thu} ({'MV'+str(l.nn)}) · {l.ma}")
            print(f"[MV] Nhận: python3 tool/mv_thu.py MV-NHẬN --nhanh arena/<id>-microview")
            return 0
        l = auto_pick(letters)
        claim(root, l, a.nhanh)
        print(next_steps(root, l, a.nhanh))
        if a.commit:
            subprocess.run(["git", "add", MAILBOX, SYNC, KANBAN], check=True)
            subprocess.run(["git", "commit", "-m",
                            f"MV-NHẬN {l.thu}: {l.ma} — {a.nhanh} giữ chỗ"], check=True)
            print("[MV] Đã commit — PUSH NGAY để giữ chỗ có hiệu lực: git push origin <nhánh-bạn>")
        return 0
    m = re.match(r"^MV(\d+)$", cmd)
    if not m:
        raise SystemExit("[MV] lệnh không rõ: %s — dùng MV38 / MV-NHẬN / MV-DS" % a.lenh)
    show(root, letters, int(m.group(1)), branch=a.nhanh, do_claim=bool(a.nhanh))
    return 0


if __name__ == "__main__":
    sys.exit(main())
