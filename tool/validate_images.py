#!/usr/bin/env python3
"""validate_images — kiểm ảnh TIER 2: file tồn tại + nền trắng ≥75%.

PACK-45 · MÃ VIỆC `VIMG-045-IMGVALID` (THƯ-45 — hòm thư nội bộ).

Chạy TỪ REPO ROOT (hoặc truyền --root):
    python3 tool/validate_images.py
    python3 tool/validate_images.py --root /đường/dẫn/repo

Nguồn quét — mọi `image` trong:
    assets/data/starter_pack.json
    assets/data/packs/*.json

Kiểm (mỗi ảnh, đếm 1 lần theo đường dẫn):
  [1] TỒN TẠI — file ảnh phải có trên đĩa và PIL mở được.
  [2] NỀN TRẮNG — ảnh TIER 2 (`assets/tier2/…`) đo % pixel nền trắng
      (min(r,g,b) ≥ 235, resize 256² — cùng cách chấm của
      scripts/validate_flashcards.py); < 75% ⇒ REJECT. Ảnh thường
      (`assets/bits/…`) chỉ kiểm tồn tại, không áp ngưỡng nền.
  [3] BẢNG TỔNG KẾT theo category: số bit, số ảnh TIER 2, % trắng TB/min,
      số FAIL.

Output: bảng text + GitHub annotations (::error / ::warning).
EXIT:   0 sạch · 1 có FAIL · 2 môi trường (thiếu Pillow / sai root).

Chỉ dùng Pillow — KHÔNG thêm dep Python khác.
"""

import argparse
import glob
import json
import os
import sys
import warnings

try:
    from PIL import Image
except ImportError:  # pragma: no cover
    Image = None

STARTER = "assets/data/starter_pack.json"
PACK_GLOB = "assets/data/packs/*.json"
TIER2_PREFIX = "assets/tier2/"
WHITE_TOL = 235   # min(r,g,b) ≥ 235 tính là trắng
WHITE_MIN = 0.75  # ngưỡng CỨNG — dưới 75% ⇒ REJECT
WHITE_WARN = 0.90  # dưới 90% ⇒ WARNING (AC-03: cân nhắc viền trắng)
SAMPLE = 256


class EnvError(Exception):
    """Lỗi môi trường — không phải lỗi nội dung (exit 2)."""


def is_tier2(image_path):
    return image_path.startswith(TIER2_PREFIX)


def white_ratio(path):
    """Trả về tỷ lệ pixel nền trắng (0..1) của ảnh trên mẫu 256²."""
    with Image.open(path) as im:
        small = im.convert("RGB").resize((SAMPLE, SAMPLE))
        with warnings.catch_warnings():
            warnings.simplefilter("ignore", DeprecationWarning)
            pixels = list(small.getdata())
    white = sum(
        1 for r, g, b in pixels
        if r >= WHITE_TOL and g >= WHITE_TOL and b >= WHITE_TOL
    )
    return white / len(pixels)


class Report:
    def __init__(self):
        self.fails = []          # [(where, message)]
        self.warns = []          # [(where, message)]
        self.rows = 0            # số dòng đã quét (gồm dòng trùng pack)
        self.images = 0          # số ảnh duy nhất
        self.tier2 = 0           # số ảnh TIER 2 đã đo
        self.categories = {}     # category -> {bits, tier2, ratios, fails}

    def fail(self, where, msg):
        self.fails.append((where, msg))

    def warn(self, where, msg):
        self.warns.append((where, msg))

    def category(self, name):
        return self.categories.setdefault(
            name, {"bits": 0, "tier2": 0, "ratios": [], "fails": 0}
        )


def source_files(root):
    return [os.path.join(root, STARTER)] + sorted(
        glob.glob(os.path.join(root, PACK_GLOB))
    )


def load_rows(root, rep):
    """Nạp mọi dòng bit từ starter + packs; lỗi nguồn ghi vào rep."""
    rows = []
    for path in source_files(root):
        rel = os.path.relpath(path, root)
        if not os.path.isfile(path):
            rep.fail(rel, "file nguồn không tồn tại")
            continue
        try:
            with open(path, encoding="utf-8") as f:
                data = json.load(f)
        except (OSError, ValueError) as exc:
            rep.fail(rel, f"JSON không đọc được: {exc}")
            continue
        if not isinstance(data, list):
            rep.fail(rel, "JSON gốc không phải list")
            continue
        for bit in data:
            if not isinstance(bit, dict):
                rep.fail(rel, "dòng không phải object")
                continue
            rows.append((rel, bit))
    return rows


def check(root):
    """Quét và kiểm toàn bộ ảnh; trả về Report. EnvError ⇒ exit 2."""
    if Image is None:
        raise EnvError("thiếu Pillow — cài: pip3 install pillow")
    if not os.path.isfile(os.path.join(root, STARTER)):
        raise EnvError(
            f"không thấy {STARTER} trong root '{root}' — chạy từ repo root "
            f"hoặc truyền --root"
        )

    rep = Report()
    rows = load_rows(root, rep)
    rep.rows = len(rows)

    seen = set()
    for source, bit in rows:
        bid = bit.get("id", "(thiếu id)")
        image = bit.get("image")
        if not isinstance(image, str) or not image.strip():
            rep.fail(source, f"[{bid}] thiếu field 'image' hoặc không đúng dạng")
            continue
        image = image.strip()
        if image in seen:
            continue
        seen.add(image)
        rep.images += 1

        cat = bit.get("category") or "(không category)"
        slot = rep.category(cat)
        slot["bits"] += 1

        abs_path = image if os.path.isabs(image) else os.path.join(root, image)
        if not os.path.isfile(abs_path):
            rep.fail(image, f"[{bid}] ảnh không tồn tại: {image}")
            slot["fails"] += 1
            continue
        try:
            ratio = white_ratio(abs_path)
        except Exception as exc:  # ảnh hỏng / sai định dạng
            rep.fail(image, f"[{bid}] không mở được ảnh: {exc}")
            slot["fails"] += 1
            continue

        if not is_tier2(image):
            continue
        rep.tier2 += 1
        slot["tier2"] += 1
        slot["ratios"].append(ratio)
        if ratio < WHITE_MIN:
            rep.fail(
                image,
                f"[{bid}] nền trắng {ratio:.1%} < {WHITE_MIN:.0%} (ảnh TIER 2)",
            )
            slot["fails"] += 1
        elif ratio < WHITE_WARN:
            rep.warn(
                image,
                f"[{bid}] nền trắng {ratio:.1%} < {WHITE_WARN:.0%} — "
                f"cân nhắc chèn viền trắng",
            )
    return rep


def fmt_pct(x):
    return f"{100 * x:.1f}%"


def print_report(rep, out=None):
    if out is None:
        out = sys.stdout
    for where, msg in rep.warns:
        print(f"::warning file={where}::{msg}", file=out)
    for where, msg in rep.fails:
        print(f"::error file={where}::{msg}", file=out)

    header = (
        f"{'category':<24}{'bits':>6}{'tier2':>7}"
        f"{'trắng-TB':>10}{'trắng-min':>11}{'FAIL':>6}"
    )
    print(file=out)
    print(header, file=out)
    print("-" * len(header), file=out)
    for cat in sorted(rep.categories):
        s = rep.categories[cat]
        if s["ratios"]:
            avg = sum(s["ratios"]) / len(s["ratios"])
            avg_s, min_s = fmt_pct(avg), fmt_pct(min(s["ratios"]))
        else:
            avg_s = min_s = "—"
        print(
            f"{cat:<24}{s['bits']:>6}{s['tier2']:>7}"
            f"{avg_s:>10}{min_s:>11}{s['fails']:>6}",
            file=out,
        )
    print(file=out)
    print(
        f"--- validate_images: {rep.rows} dòng quét · {rep.images} ảnh · "
        f"{rep.tier2} ảnh TIER 2 — {len(rep.fails)} FAIL, "
        f"{len(rep.warns)} WARNING",
        file=out,
    )
    if rep.fails:
        print(f"::error::validate_images REJECT {len(rep.fails)} vấn đề", file=out)


def main(argv=None):
    ap = argparse.ArgumentParser(
        description="Kiểm ảnh TIER 2: tồn tại + nền trắng ≥75%."
    )
    ap.add_argument(
        "--root",
        default=None,
        help="repo root (mặc định: thư mục cha của tool/)",
    )
    args = ap.parse_args(argv)
    root = args.root or os.path.dirname(
        os.path.dirname(os.path.abspath(__file__))
    )
    try:
        rep = check(root)
    except EnvError as exc:
        print(f"::error::{exc}", file=sys.stderr)
        return 2
    print_report(rep)
    return 1 if rep.fails else 0


if __name__ == "__main__":
    sys.exit(main())
