#!/usr/bin/env python3
"""P1-5 · Validation Pipeline 6 tiêu chí (PRD 2.1 — AC-01/02/03).

Gate BUILD-TIME cho nội dung chính thức: chạy trong CI trên toàn bộ
starter_pack.json. Tiêu chí kiểm tự động được:

  [1] CHÍNH XÁC  — ảnh ≥ 1024×1024px                       → FAIL
  [2] RIÊNG LẺ   — nền trắng ≥ 90% (AC-03: <90% = warning)  → FAIL nếu <75%
  [3] CỤ THỂ     — tên đặc trưng, không chung chung, không trùng → FAIL
  [6] RÕ RÀNG    — contrast ≥ 4.5:1 (AC-03 tinh thần: warn)  → FAIL nếu <1.5

  [4] MỚI MẺ     — per-child runtime (ValidationService Dart, 7 ngày)
  [5] ĐỦ LỚN     — session UI fullscreen (thiết kế PRD 4.3)

Ngoài ra: ảnh + audio trong JSON phải tồn tại (chặn sai đường dẫn).
Lỗi in ra GitHub annotations (::error / ::warning) — exit 1 khi có FAIL.
"""
import json
import os
import sys

try:
    from PIL import Image
except ImportError:
    print("Cần pillow: pip3 install pillow")
    sys.exit(2)

GENERIC_NAMES = {
    "con vật", "đồ vật", "con", "cái", "thứ này", "animal", "thing",
    "hình", "tranh", "nhạc cụ", "quốc gia",
}
WHITE_TOL = 235  # r,g,b ≥ 235 tính là trắng
RES_MIN = 1024
WHITE_FAIL = 0.75
WHITE_WARN = 0.90
CONTRAST_FAIL = 1.5
CONTRAST_WARN = 4.5


def luminance(px):
    r, g, b = [c / 255.0 for c in px[:3]]
    def lin(c):
        return c / 12.92 if c <= 0.03928 else ((c + 0.055) / 1.055) ** 2.4
    return 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b)


def main():
    bits = json.load(open("assets/data/starter_pack.json"))
    failures, warnings = [], []

    # [3] tên không trùng trong toàn pack
    names = {}
    for b in bits:
        names.setdefault(b["name_vi"].strip().lower(), []).append(b["id"])

    for b in bits:
        bid = b["id"]

        # Tồn tại ảnh + audio (chặn sai path)
        if not os.path.exists(b["image"]):
            failures.append(f"[{bid}] thiếu file ảnh: {b['image']}")
            continue
        av = b.get("audio_vi")
        if av and not os.path.exists(av):
            failures.append(f"[{bid}] thiếu file audio: {av}")

        # [1] CHÍNH XÁC — độ phân giải
        img = Image.open(b["image"]).convert("RGB")
        if img.size[0] < RES_MIN or img.size[1] < RES_MIN:
            failures.append(
                f"[{bid}] [1] ảnh {img.size[0]}x{img.size[1]} < {RES_MIN}px")

        # [2] RIÊNG LẺ — tỷ lệ nền trắng + [6] contrast
        small = img.resize((256, 256))
        pixels = list(small.getdata())
        white = [p for p in pixels if p[0] >= WHITE_TOL and p[1] >= WHITE_TOL and p[2] >= WHITE_TOL]
        obj = [p for p in pixels if not (p[0] >= WHITE_TOL and p[1] >= WHITE_TOL and p[2] >= WHITE_TOL)]
        white_ratio = len(white) / len(pixels)
        if white_ratio < WHITE_FAIL:
            failures.append(
                f"[{bid}] [2] nền trắng chỉ {white_ratio:.0%} (< {WHITE_FAIL:.0%})")
        elif white_ratio < WHITE_WARN:
            warnings.append(
                f"[{bid}] [2/AC-03] nền trắng {white_ratio:.0%} (< {WHITE_WARN:.0%}) — cân nhắc chèn viền trắng")

        if obj:
            lums = sorted(luminance(p) for p in obj)
            med = lums[len(lums) // 2]
            contrast = 1.05 / (med + 0.05)
            if contrast < CONTRAST_FAIL:
                failures.append(
                    f"[{bid}] [6] contrast {contrast:.2f}:1 quá thấp (< {CONTRAST_FAIL}:1)")
            elif contrast < CONTRAST_WARN:
                warnings.append(
                    f"[{bid}] [6] contrast {contrast:.2f}:1 (< {CONTRAST_WARN}:1 WCAG)")

        # [3] CỤ THỂ — tên đặc trưng
        name = b["name_vi"].strip().lower()
        if len(name) < 2 or name in GENERIC_NAMES:
            failures.append(f"[{bid}] [3] tên không đặc trưng: '{b['name_vi']}'")
        if len(names[name]) > 1:
            failures.append(f"[{bid}] [3] tên trùng: '{b['name_vi']}' → {names[name]}")

    for w in warnings:
        print(f"::warning::{w}")
    for f_ in failures:
        print(f"::error::{f_}")
    print(f"--- Validation Pipeline: {len(bits)} bits — "
          f"{len(failures)} FAIL, {len(warnings)} WARNING (PRD 2.1)")
    if failures:
        print(f"::error::Validation Pipeline REJECT {len(failures)} vấn đề")
        sys.exit(1)


if __name__ == "__main__":
    main()
