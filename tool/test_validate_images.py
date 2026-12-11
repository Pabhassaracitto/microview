#!/usr/bin/env python3
"""test_validate_images — self-test validate_images bằng fixture tmp.

PACK-45 · MÃ VIỆC `VIMG-045-IMGVALID` (THƯ-45 — hòm thư nội bộ).

Chạy:  python3 tool/test_validate_images.py

Case kp.ng:
  · ảnh TIER 2 trắng 100%                  ⇒ PASS
  · ảnh TIER 2 nền trắng 50% (pad thiếu)   ⇒ REJECT (exit 1)
  · đường dẫn ảnh không tồn tại            ⇒ REJECT (exit 1)
  · ảnh thường (assets/bits/…)             ⇒ chỉ kiểm tồn tại, không đo nền
  · bit thiếu field 'image'                ⇒ REJECT
  · file .webp hỏng                        ⇒ REJECT
  · dòng trùng giữa starter ↔ pack         ⇒ đếm 1 lần
  · bảng tổng kết theo category            ⇒ đúng số bit / ảnh TIER 2 / min
"""

import io
import json
import os
import shutil
import sys
import tempfile
import unittest
from contextlib import redirect_stdout

try:
    from PIL import Image, ImageDraw
except ImportError:  # pragma: no cover
    Image = None

TOOL_DIR = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, TOOL_DIR)
import validate_images  # noqa: E402


def write_json(path, rows):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        json.dump(rows, f, ensure_ascii=False)


def make_image(path, color, band=None, size=(1024, 1024)):
    """Tạo ảnh RGB; band = (y0, y1, màu) vẽ dải ngang đè lên."""
    os.makedirs(os.path.dirname(path), exist_ok=True)
    im = Image.new("RGB", size, color)
    if band is not None:
        ImageDraw.Draw(im).rectangle([0, band[0], size[0], band[1]], fill=band[2])
    im.save(path, "WEBP", quality=90)


def bit(bid, image, category="test"):
    return {
        "id": bid,
        "category": category,
        "image": image,
        "name_vi": bid,
        "name_en": bid,
    }


@unittest.skipIf(Image is None, "thiếu Pillow — cài: pip3 install pillow")
class ValidateImagesTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.mkdtemp(prefix="vimg045-")
        self.addCleanup(shutil.rmtree, self.tmp, True)

    # -- helpers ---------------------------------------------------------
    def path(self, rel):
        return os.path.join(self.tmp, rel)

    def check(self):
        return validate_images.check(self.tmp)

    def run_main(self):
        buf = io.StringIO()
        with redirect_stdout(buf):
            code = validate_images.main(["--root", self.tmp])
        return code, buf.getvalue()

    # -- ca kiểm --------------------------------------------------------
    def test_anh_trang_tier2_pass(self):
        img = "assets/tier2/bits/test/cat/white.webp"
        make_image(self.path(img), (255, 255, 255))
        write_json(self.path("assets/data/starter_pack.json"), [bit("t2_001", img)])

        rep = self.check()
        self.assertEqual(rep.fails, [])
        self.assertEqual(rep.images, 1)
        self.assertEqual(rep.tier2, 1)
        self.assertEqual(rep.categories["test"]["ratios"], [1.0])

        code, out = self.run_main()
        self.assertEqual(code, 0)
        self.assertIn("validate_images:", out)
        self.assertIn("test", out)

    def test_pad_thieu_tier2_reject(self):
        img = "assets/tier2/bits/test/cat/low.webp"
        # nền trắng nhưng chủ thể đen phủ 50% khung ⇒ nền trắng 50% < 75%
        make_image(self.path(img), (255, 255, 255), band=(0, 512, (0, 0, 0)))
        write_json(self.path("assets/data/starter_pack.json"), [bit("t2_002", img)])

        rep = self.check()
        self.assertTrue(rep.fails)
        self.assertIn("nền trắng", rep.fails[0][1])
        self.assertEqual(rep.categories["test"]["fails"], 1)

        code, _ = self.run_main()
        self.assertEqual(code, 1)

    def test_thieu_file_reject(self):
        img = "assets/tier2/bits/test/cat/missing.webp"  # không tạo file
        write_json(self.path("assets/data/starter_pack.json"), [bit("t2_003", img)])

        rep = self.check()
        self.assertTrue(rep.fails)
        self.assertIn("không tồn tại", rep.fails[0][1])

        code, _ = self.run_main()
        self.assertEqual(code, 1)

    def test_tier1_chi_kiem_ton_tai(self):
        # ảnh thường nền đen hoàn toàn: chỉ kiểm tồn tại, không áp ngưỡng
        # nền trắng (PACK-45 quy định đo nền trắng cho ảnh TIER 2).
        img = "assets/bits/test/cat/black.webp"
        make_image(self.path(img), (0, 0, 0))
        write_json(self.path("assets/data/starter_pack.json"), [bit("t1_001", img)])

        rep = self.check()
        self.assertEqual(rep.fails, [])
        self.assertEqual(rep.tier2, 0)
        self.assertEqual(rep.categories["test"]["ratios"], [])

        code, _ = self.run_main()
        self.assertEqual(code, 0)

    def test_thieu_field_image_reject(self):
        write_json(
            self.path("assets/data/starter_pack.json"),
            [{"id": "bad_001", "category": "test"}],
        )
        rep = self.check()
        self.assertTrue(rep.fails)
        self.assertIn("image", rep.fails[0][1])

        code, _ = self.run_main()
        self.assertEqual(code, 1)

    def test_anh_hong_reject(self):
        img = "assets/tier2/bits/test/cat/corrupt.webp"
        os.makedirs(os.path.dirname(self.path(img)), exist_ok=True)
        with open(self.path(img), "w", encoding="utf-8") as f:
            f.write("khong phai anh")
        write_json(self.path("assets/data/starter_pack.json"), [bit("t2_004", img)])

        rep = self.check()
        self.assertTrue(rep.fails)
        self.assertIn("không mở được", rep.fails[0][1])

        code, _ = self.run_main()
        self.assertEqual(code, 1)

    def test_dong_trung_chi_dem_mot_lan(self):
        img = "assets/tier2/bits/test/cat/white.webp"
        make_image(self.path(img), (255, 255, 255))
        rows = [bit("t2_005", img)]
        write_json(self.path("assets/data/starter_pack.json"), rows)
        write_json(self.path("assets/data/packs/extra.json"), rows)  # trùng

        rep = self.check()
        self.assertEqual(rep.rows, 2)       # quét 2 dòng
        self.assertEqual(rep.images, 1)     # nhưng chỉ 1 ảnh duy nhất
        self.assertEqual(rep.fails, [])

    def test_bang_tong_ket_theo_category(self):
        white_a = "assets/tier2/bits/test/alpha/white_a.webp"
        white_b = "assets/tier2/bits/test/alpha/white_b.webp"
        grey = "assets/tier2/bits/test/beta/grey.webp"
        make_image(self.path(white_a), (255, 255, 255))
        make_image(self.path(white_b), (255, 255, 255))
        make_image(self.path(grey), (255, 255, 255), band=(0, 400, (0, 0, 0)))
        write_json(
            self.path("assets/data/starter_pack.json"),
            [
                bit("a_001", white_a, category="alpha"),
                bit("a_002", white_b, category="alpha"),
                bit("b_001", grey, category="beta"),
            ],
        )

        rep = self.check()
        self.assertEqual(rep.categories["alpha"]["bits"], 2)
        self.assertEqual(rep.categories["alpha"]["tier2"], 2)
        self.assertEqual(rep.categories["beta"]["bits"], 1)
        # grey: dải đen 400/1024 ⇒ nền trắng ~60.9% < 75% ⇒ FAIL
        self.assertLess(min(rep.categories["beta"]["ratios"]), 0.75)
        self.assertEqual(rep.categories["beta"]["fails"], 1)

        code, out = self.run_main()
        self.assertEqual(code, 1)
        self.assertIn("alpha", out)
        self.assertIn("beta", out)

    def test_sai_root_exit_2(self):
        buf = io.StringIO()
        with redirect_stdout(buf):
            code = validate_images.main(["--root", self.tmp + "-khong-co"])
        self.assertEqual(code, 2)


if __name__ == "__main__":
    unittest.main(verbosity=2)
