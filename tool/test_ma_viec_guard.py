#!/usr/bin/env python3
"""test_ma_viec_guard — TỰ KIỂM CỔNG TRƯỚC KHI TIN CỔNG (kế thừa MicroGems).

14 ca: bản sạch · thiếu file AGENT-SYNC · thiếu file TASK-PACKS · 6 kiểu phá
([1] mã lệch 1 ký tự, [2] nhân đôi tiêu đề PACK, [2] nhân đôi dòng bảng,
[3] mồ côi, [4] xoá câu xưng danh, [5] xoá card kanban) · khai sai nhánh [6] ·
khai đúng + log lịch sử absorbed được miễn (2 mode) · cổng không tự tạo file ·
log lịch sử absorbed trong PR cổng→main (mode PR logs) · log sai nhánh không
absorbed (mode PR logs).

"Cổng chỉ xanh trên bản sạch là cổng chưa được kiểm" — chạy TRƯỚC cổng trong
CI (bước ngay sau checkout), đúng pattern MicroGems chia lại 2026-12-03.
"""
import os
import shutil
import subprocess
import sys
import tempfile

GUARD = os.path.join(os.path.dirname(os.path.abspath(__file__)), "ma_viec_guard.py")

HEAD = "arena/head-branch"      # nhánh PR giả định (thợ đang làm)
OLD = "arena/old-branch"        # nhánh lịch sử của thợ khác (đã hấp thụ)
CODE = "TEST-004-ENGINE"
CODE_OLD = "RMND-001-DEMO"


def packs_src(code=CODE, code_old=CODE_OLD, with_decl=True, dup_pack=False):
    decl = f"EM NHẬN {code} — nhánh {HEAD}" if with_decl else "(không có câu xưng danh)"
    one = f"## PACK-1 · MÃ VIỆC `{code}`\nNội dung pack 1.\n{decl}\n\n"
    two = f"## PACK-2 · MÃ VIỆC `{code_old}`\nNội dung pack 2.\nEM NHẬN {code_old} — nhánh {OLD}\n\n"
    return "# TASK-PACKS\n\n" + (one + one if dup_pack else one) + two


def sync_src(code=CODE, code_old=CODE_OLD, old_absorbed=True, dup_row=False,
             drop_code_row=False):
    row1 = f"| `{HEAD}` | `{code}` | việc 1 | ⏳ | — | — | — |\n"
    style = f"~~`{OLD}`~~ (đã xóa remote — hấp thụ trọn)" if old_absorbed else f"`{OLD}`"
    row2 = f"| {style} | `{code_old}` | việc 2 | ✅ | abc1234 | 🟢 | — |\n"
    if drop_code_row:
        row1 = ""
    if dup_row:
        row1 += row1
    return (
        "# AGENT-SYNC\n\n"
        "| Nhánh | Mã việc | Việc | Trạng thái | Commit | CI | Chặn bởi |\n"
        "|---|---|---|---|---|---|---|\n"
        + row1 + row2
    )


def kanban_src(code=CODE, code_old=CODE_OLD, drop_code_card=False):
    card1 = f"- [ ] `{code}` — demo\n"
    if drop_code_card:
        card1 = ""
    return f"# kanban\n\n{card1}- [x] `{code_old}` — demo cũ\n"


def logs_src():
    return {
        "test004.md": f"# log thợ\n\nEM NHẬN {CODE} — nhánh {HEAD}\n",
        "rmnd001.md": f"# log thợ cũ\n\nEM NHẬN {CODE_OLD} — nhánh {OLD}\n",
    }


def build(ws, *, code=CODE, old_absorbed=True, with_decl=True, dup_pack=False,
          dup_row=False, drop_code_row=False, drop_code_card=False, logs=True):
    os.makedirs(os.path.join(ws, "docs", "project", "agent-logs"), exist_ok=True)
    with open(os.path.join(ws, "docs", "project", "TASK-PACKS.md"), "w",
              encoding="utf-8") as f:
        f.write(packs_src(code=code, with_decl=with_decl, dup_pack=dup_pack))
    with open(os.path.join(ws, "docs", "project", "AGENT-SYNC.md"), "w",
              encoding="utf-8") as f:
        f.write(sync_src(code=code, old_absorbed=old_absorbed, dup_row=dup_row,
                         drop_code_row=drop_code_row))
    with open(os.path.join(ws, "kanban.md"), "w", encoding="utf-8") as f:
        f.write(kanban_src(code=code, drop_code_card=drop_code_card))
    if logs:
        for fname, content in logs_src().items():
            with open(os.path.join(ws, "docs", "project", "agent-logs", fname),
                      "w", encoding="utf-8") as f:
                f.write(content)


def run_guard(ws, env_extra):
    env = {k: v for k, v in os.environ.items()
           if k not in ("GITHUB_HEAD_REF", "MA_VIEC_PR_LOGS")}
    env.update(env_extra)
    return subprocess.run([sys.executable, GUARD], cwd=ws, env=env,
                          capture_output=True, text=True)


def main():
    failures = []
    cases = []  # (tên, hàm(ws) -> None, raise AssertionError nếu sai)

    def t(name):
        def deco(fn):
            cases.append((name, fn))
            return fn
        return deco

    @t("01 bản sạch → xanh")
    def _(ws):
        build(ws)
        r = run_guard(ws, {})
        assert r.returncode == 0, r.stdout + r.stderr
        assert "::error::" not in r.stdout, r.stdout

    @t("02 thiếu AGENT-SYNC → bỏ qua (exit 0, có notice)")
    def _(ws):
        build(ws)
        os.remove(os.path.join(ws, "docs", "project", "AGENT-SYNC.md"))
        r = run_guard(ws, {})
        assert r.returncode == 0, r.stdout + r.stderr
        assert "::notice::" in r.stdout, r.stdout

    @t("03 thiếu TASK-PACKS → bỏ qua (exit 0)")
    def _(ws):
        build(ws)
        os.remove(os.path.join(ws, "docs", "project", "TASK-PACKS.md"))
        r = run_guard(ws, {})
        assert r.returncode == 0, r.stdout + r.stderr

    @t("04 phá [1]: mã lệch 1 ký tự (lowercase) → ĐỎ")
    def _(ws):
        build(ws, code="test-004-engine")
        r = run_guard(ws, {})
        assert r.returncode == 1, r.stdout + r.stderr
        assert "[1]" in r.stdout and "MÃ SAI DỮ" in r.stdout, r.stdout

    @t("05 phá [2]: nhân đôi tiêu đề PACK → ĐỎ")
    def _(ws):
        build(ws, dup_pack=True)
        r = run_guard(ws, {})
        assert r.returncode == 1, r.stdout + r.stderr
        assert "[2]" in r.stdout and "MÃ TRÙNG" in r.stdout, r.stdout

    @t("06 phá [2]: nhân đôi dòng bảng AGENT-SYNC → ĐỎ")
    def _(ws):
        build(ws, dup_row=True)
        r = run_guard(ws, {})
        assert r.returncode == 1, r.stdout + r.stderr
        assert "[2]" in r.stdout, r.stdout

    @t("07 phá [3]: PACK không có dòng bảng (mồ côi) → ĐỎ")
    def _(ws):
        build(ws, drop_code_row=True)
        r = run_guard(ws, {})
        assert r.returncode == 1, r.stdout + r.stderr
        assert "[3]" in r.stdout and "MÃ MỒ CÔI" in r.stdout, r.stdout

    @t("08 phá [4]: xoá câu xưng danh → ĐỎ")
    def _(ws):
        build(ws, with_decl=False)
        r = run_guard(ws, {})
        assert r.returncode == 1, r.stdout + r.stderr
        assert "[4]" in r.stdout and "XƯNG DANH" in r.stdout, r.stdout

    @t("09 phá [5]: xoá card kanban → ĐỎ")
    def _(ws):
        build(ws, drop_code_card=True)
        r = run_guard(ws, {})
        assert r.returncode == 1, r.stdout + r.stderr
        assert "[5]" in r.stdout and "KANBAN THIẾU CARD" in r.stdout, r.stdout

    @t("10 phá [6]: khai sai nhánh (fallback, không absorbed) → ĐỎ")
    def _(ws):
        build(ws, old_absorbed=False)
        r = run_guard(ws, {"GITHUB_HEAD_REF": HEAD})
        assert r.returncode == 1, r.stdout + r.stderr
        assert "[6]" in r.stdout and "KHAI BÁO LỆCH NHÁNH" in r.stdout, r.stdout
        assert "rmnd001.md" in r.stdout, r.stdout

    @t("11 khai đúng + log lịch sử absorbed được miễn (2 mode) → xanh")
    def _(ws):
        build(ws, old_absorbed=True)
        # Fallback: không MA_VIEC_PR_LOGS — log cũ khai OLD nhưng OLD đã hấp thụ.
        r = run_guard(ws, {"GITHUB_HEAD_REF": HEAD})
        assert r.returncode == 0, r.stdout + r.stderr
        assert "::error::" not in r.stdout, r.stdout
        # Mode PR thật: log PR đem về (test004.md) khai đúng HEAD.
        r = run_guard(ws, {"GITHUB_HEAD_REF": HEAD,
                           "MA_VIEC_PR_LOGS": "test004.md"})
        assert r.returncode == 0, r.stdout + r.stderr
        assert "::error::" not in r.stdout, r.stdout

    @t("12 cổng không tự tạo file (thư mục trống → exit 0, rỗng như cũ)")
    def _(ws):
        r = run_guard(ws, {})
        assert r.returncode == 0, r.stdout + r.stderr
        assert os.listdir(ws) == [], f"guard tự tạo file: {os.listdir(ws)}"

    @t("13 log lịch sử absorbed trong PR cổng→main (mode PR logs) → xanh")
    def _(ws):
        # PR cổng→main đem log thợ cũ khai nhánh ĐÃ HẤP THỤ — là lịch sử
        # (bằng chứng thật: PR #41 đỏ oan 4 log PACK-5..8).
        build(ws, old_absorbed=True)
        os.remove(os.path.join(ws, "docs", "project", "agent-logs", "test004.md"))
        r = run_guard(ws, {"GITHUB_HEAD_REF": "arena/gateway-branch",
                           "MA_VIEC_PR_LOGS": "rmnd001.md"})
        assert r.returncode == 0, r.stdout + r.stderr
        assert "::error::" not in r.stdout, r.stdout

    @t("14 log khai nhánh KHÔNG absorbed + khác head_ref (mode PR logs) → ĐỎ")
    def _(ws):
        build(ws, old_absorbed=False)
        os.remove(os.path.join(ws, "docs", "project", "agent-logs", "test004.md"))
        r = run_guard(ws, {"GITHUB_HEAD_REF": "arena/gateway-branch",
                           "MA_VIEC_PR_LOGS": "rmnd001.md"})
        assert r.returncode == 1, r.stdout + r.stderr
        assert "[6]" in r.stdout and "KHAI BÁO LỆCH NHÁNH" in r.stdout, r.stdout

    tmp_root = tempfile.mkdtemp(prefix="guard_selftest_")
    try:
        for i, (name, fn) in enumerate(cases, 1):
            ws = os.path.join(tmp_root, f"case{i:02d}")
            os.makedirs(ws)
            try:
                fn(ws)
                print(f"PASS {i:02d}/{len(cases)} — {name}")
            except AssertionError as e:
                msg = str(e).strip()[:400]
                failures.append(f"{name}: {msg}")
                print(f"FAIL {i:02d}/{len(cases)} — {name}\n    {msg}")
    finally:
        shutil.rmtree(tmp_root, ignore_errors=True)

    if failures:
        print(f"--- test_ma_viec_guard: {len(failures)} ca FAIL")
        return 1
    print(f"--- test_ma_viec_guard: {len(cases)}/{len(cases)} PASS")
    return 0


if __name__ == "__main__":
    sys.exit(main())
