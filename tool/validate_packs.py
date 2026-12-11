#!/usr/bin/env python3
"""validate_packs — validator nội dung bits tự động cho MicroView.

PACK-23 · MÃ VIỆC `VALID-023-PACKCHECK` (THƯ-23 — hòm thư nội bộ).

Chạy TỪ REPO ROOT:
    python3 tool/validate_packs.py             # mode thường (exit 0 trên main)
    python3 tool/validate_packs.py --strict    # mode đúng chữ PACK-23 (literal)
Yêu cầu: Python 3.8+, Pillow (`pip install pillow`).

NGUỒN DỮ LIỆU
    assets/data/starter_pack.json   — nguồn gốc (170 bits, bản hợp nhất)
    assets/data/packs/*.json        — các pack đã hấp thụ (110 dòng)
    ⇒ 280 dòng kiểm toàn bộ · sau hợp nhất 170 bit (110 dòng trùng hấp thụ).

KIỂM TRA (mỗi dòng)
    [1] schema 9 field: id/realm/category/name_vi/name_en/image/audio_vi/
        intelligence_programs/created_at — thiếu field hoặc rỗng ⇒ FAIL
        (audio_vi được phép null).
    [2] trùng lặp — "báo cả trùng chéo starter↔pack":
        · name_vi hoặc id của 2 bit KHÁC NHAU (khác id) ⇒ FAIL
        · id trùng ngay trong 1 file ⇒ FAIL
        · id trùng chéo starter↔pack: nội dung giống, HOẶC lệch duy nhất ở
          audio_vi một bên null (bản pack trước khi cổng synth) ⇒ TRÙNG
          HẤP THỤ (INFO — trạng thái bình thường của main); lệch nội dung
          khác ⇒ FAIL (drift starter↔pack).
        · --strict: mọi dòng trùng chéo starter↔pack ⇒ FAIL (đúng chữ PACK-23).
    [3] image: tồn tại trên đĩa, đuôi .webp, PIL mở được, đúng 1024×1024
        ⇒ thiếu/sai ⇒ FAIL.
    [4] path image phải khớp cấu trúc
        assets/tier2/bits/<realm>/<category>/<id>.webp (ảnh tier2) hoặc
        assets/bits/<realm>/<category>/<id>.webp (ảnh thường) ⇒ lệch ⇒ FAIL.
    [5] audio_vi: null OK; khác ⇒ bắt buộc .mp3 nằm trong assets/audio/bits/
        và file tồn tại ⇒ thiếu/sai ⇒ FAIL.
    [6] intelligence_programs: list, ≥3 chương, đủ level 1,2,3 (mỗi level
        đúng 1 lần), fact không rỗng, level nguyên trong 1..10 ⇒ vi phạm ⇒
        FAIL; nhiều hơn 3 chương ⇒ WARN (PRD AC-24 cho phép tới 10 levels —
        main có 2 bit dạng này; --strict: đúng 3 mới qua).
    [7] created_at ISO-8601 ⇒ lệch ⇒ WARN; id lệch mẫu
        ^[a-z]{2,4}_[a-z]{2,10}_[a-z0-9_]+_001$ ⇒ WARN (không FAIL).

OUTPUT: thống kê realm/category + đếm bits + tổng FAIL/WARNING.
EXIT:   có FAIL ⇒ 1 · không FAIL ⇒ 0 · thiếu Pillow/file nguồn ⇒ 2.

TẠI SAO MODE THƯỜNG KHÔNG FAIL 110 DÒNG TRÙNG CHÉO NGAY TRÊN MAIN:
    main hiện có 11 pack file đã hấp thụ (starter là bản hợp nhất của chúng —
    "280 dòng hiện tại, sau hợp nhất 170"). Those 110 rows are the absorbed
    copies, NOT content bugs — mode thường đếm ở nhóm INFO. Xung đột THẬT
    (nội dung lệch, name_vi đụng id khác, trùng trong 1 file) vẫn FAIL.
    Cổng muốn đúng chữ PACK-23 (mọi trùng chéo ⇒ FAIL) ⇒ chạy --strict.
"""

import argparse
import collections
import datetime
import glob
import json
import os
import re
import sys

STARTER = "assets/data/starter_pack.json"
PACK_GLOB = "assets/data/packs/*.json"
AUDIO_DIR = "assets/audio/bits/"
TIER2_DIR = "assets/tier2/bits/"
BASE_DIR = "assets/bits/"
IMAGE_SIZE = (1024, 1024)

REQUIRED_FIELDS = (
    "id",
    "realm",
    "category",
    "name_vi",
    "name_en",
    "image",
    "audio_vi",
    "intelligence_programs",
    "created_at",
)
TEXT_FIELDS = ("id", "realm", "category", "name_vi", "name_en", "image", "created_at")

ID_PATTERN = re.compile(r"^[a-z]{2,4}_[a-z]{2,10}_[a-z0-9_]+_001$")
ISO_8601 = re.compile(
    r"^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(?:\.\d+)?(?:Z|[+-]\d{2}:\d{2})$"
)

try:
    from PIL import Image
except ImportError:  # pragma: no cover
    Image = None


# ---------------------------------------------------------------------------
# Báo cáo
# ---------------------------------------------------------------------------
class Report:
    def __init__(self):
        self.fails = []
        self.warns = []
        self.infos = []

    def fail(self, where, msg):
        self.fails.append("%s: %s" % (where, msg))

    def warn(self, where, msg):
        self.warns.append("%s: %s" % (where, msg))

    def info(self, where, msg):
        self.infos.append("%s: %s" % (where, msg))


# ---------------------------------------------------------------------------
# Nạp dữ liệu
# ---------------------------------------------------------------------------
def load_rows(path, report):
    """Trả về list (source, index, bit) — chỉ các dòng hợp lệ về kiểu."""
    if not os.path.isfile(path):
        report.fail(path, "file không tồn tại (chạy từ repo root?)")
        return []
    try:
        with open(path, encoding="utf-8") as fh:
            data = json.load(fh)
    except (ValueError, OSError) as exc:
        report.fail(path, "JSON không đọc được: %s" % exc)
        return []
    if not isinstance(data, list):
        report.fail(path, "phải là list bit")
        return []
    rows = []
    for idx, bit in enumerate(data):
        if not isinstance(bit, dict):
            report.fail("%s[%d]" % (path, idx), "dòng không phải object JSON")
            continue
        rows.append((path, idx, bit))
    return rows


def load_all(report):
    rows = load_rows(STARTER, report)
    pack_files = sorted(glob.glob(PACK_GLOB))
    for path in pack_files:
        rows.extend(load_rows(path, report))
    return rows, pack_files


# ---------------------------------------------------------------------------
# Kiểm tra từng dòng
# ---------------------------------------------------------------------------
def check_schema(where, bit, report):
    """[1] 9 field — trả về False nếu schema hỏng (bỏ qua kiểm tra phụ)."""
    ok = True
    missing = [f for f in REQUIRED_FIELDS if f not in bit]
    if missing:
        report.fail(where, "thiếu field: %s" % ", ".join(missing))
        ok = False
    for field in TEXT_FIELDS:
        if field in bit and (not isinstance(bit[field], str) or not bit[field].strip()):
            report.fail(where, "%s phải là chuỗi không rỗng" % field)
            ok = False
    if "audio_vi" in bit and not (
        bit["audio_vi"] is None
        or (isinstance(bit["audio_vi"], str) and bit["audio_vi"].strip())
    ):
        report.fail(where, "audio_vi phải là null hoặc chuỗi không rỗng")
        ok = False
    if "intelligence_programs" in bit and not isinstance(bit["intelligence_programs"], list):
        report.fail(where, "intelligence_programs phải là list")
        ok = False
    if "created_at" in bit and not isinstance(bit["created_at"], str):
        report.fail(where, "created_at phải là chuỗi")
        ok = False
    return ok


def expected_image_path(bit):
    realm, category, bid = bit.get("realm"), bit.get("category"), bit.get("id")
    if not all(isinstance(v, str) and v for v in (realm, category, bid)):
        return None
    prefix = TIER2_DIR if str(bit.get("image", "")).startswith("assets/tier2/") else BASE_DIR
    return "%s%s/%s/%s.webp" % (prefix, realm, category, bid)


def image_error(path, cache):
    """[3] Trả về thông điệp lỗi (None = đạt) — cache theo path."""
    if path in cache:
        return cache[path]
    err = None
    if not path.endswith(".webp"):
        err = "đuôi file phải là .webp"
    elif not os.path.isfile(path):
        err = "file ảnh không tồn tại trên đĩa"
    elif Image is None:
        err = "thiếu Pillow — pip install pillow"
    else:
        try:
            with Image.open(path) as img:
                img.load()
                if tuple(img.size) != IMAGE_SIZE:
                    err = "kích thước %dx%d — phải 1024x1024" % img.size
        except Exception as exc:  # PIL ném nhiều loại lỗi khác nhau
            err = "PIL không mở được: %s" % exc
    cache[path] = err
    return err


def check_image(where, bit, report, cache):
    """[3] + [4] image tồn tại/.webp/PIL/1024 + [4] cấu trúc path."""
    image = bit.get("image")
    if not isinstance(image, str) or not image:
        return  # schema đã báo
    err = image_error(image, cache)
    if err:
        report.fail(where, "image %s — %s" % (image, err))
    expected = expected_image_path(bit)
    if expected is not None and image != expected:
        report.fail(where, "path image lệch cấu trúc: %s (phải là %s)" % (image, expected))


def check_audio(where, bit, report):
    """[5] audio_vi null OK — nếu có path thì phải là .mp3 trong assets/audio/bits/ tồn tại."""
    audio = bit.get("audio_vi")
    if audio is None:
        return
    if not isinstance(audio, str):
        return  # schema đã báo
    if not audio.endswith(".mp3"):
        report.fail(where, "audio_vi phải là file .mp3: %s" % audio)
    elif not audio.startswith(AUDIO_DIR):
        report.fail(where, "audio_vi phải nằm trong %s: %s" % (AUDIO_DIR, audio))
    elif not os.path.isfile(audio):
        report.fail(where, "file audio không tồn tại: %s" % audio)


def check_programs(where, bit, report, strict):
    """[6] ≥3 chương, đủ level 1,2,3, fact không rỗng; >3 ⇒ WARN (FAIL ở --strict)."""
    programs = bit.get("intelligence_programs")
    if not isinstance(programs, list):
        return  # schema đã báo
    if len(programs) < 3:
        report.fail(where, "chỉ có %d intelligence_programs — cần tối thiểu 3" % len(programs))
        return
    levels = []
    bad = False
    for item in programs:
        if not isinstance(item, dict):
            report.fail(where, "intelligence_programs có mục không phải object")
            bad = True
            continue
        level, fact = item.get("level"), item.get("fact")
        if not isinstance(level, int) or isinstance(level, bool) or not 1 <= level <= 10:
            report.fail(where, "level không hợp lệ (phải là int 1..10): %r" % (level,))
            bad = True
            continue
        levels.append(level)
        if not isinstance(fact, str) or not fact.strip():
            report.fail(where, "level %d có fact rỗng" % level)
            bad = True
    if len(levels) != len(set(levels)):
        report.fail(where, "trùng level trong intelligence_programs: %s" % sorted(levels))
        bad = True
    for required in (1, 2, 3):
        if levels.count(required) != 1:
            report.fail(where, "thiếu hoặc nhân bản level %d" % required)
            bad = True
    if bad:
        return
    if len(programs) != 3:
        if strict:
            report.fail(where, "có %d chương — PACK-23 yêu cầu đúng 3" % len(programs))
        else:
            report.warn(
                where,
                "có %d chương (level %s) — khác 'đúng 3' của PACK-23; "
                "PRD AC-24/model IntelligenceProgram cho phép tới 10 levels"
                % (len(programs), ",".join(str(x) for x in sorted(levels))),
            )


def check_created_at(where, bit, report):
    """[7] created_at ISO-8601 ⇒ lệch ⇒ WARN."""
    value = bit.get("created_at")
    if not isinstance(value, str):
        return  # schema đã báo
    if not ISO_8601.match(value):
        report.warn(where, "created_at không phải ISO-8601: %r" % value)
        return
    try:
        datetime.datetime.fromisoformat(value.replace("Z", "+00:00"))
    except ValueError:
        report.warn(where, "created_at không parse được: %r" % value)


def check_id_pattern(where, bit, report):
    """[7] mẫu id ⇒ lệch ⇒ WARN (không FAIL)."""
    bid = bit.get("id")
    if isinstance(bid, str) and bid and not ID_PATTERN.match(bid):
        report.warn(where, "id lệch mẫu %s: %r" % (ID_PATTERN.pattern, bid))


# ---------------------------------------------------------------------------
# Trùng lặp — gộp starter ↔ pack
# ---------------------------------------------------------------------------
def audio_is_pending(a, b):
    """Hai bản lệch ĐÚNG ở audio_vi và một bên là null (pack trước khi synth)."""
    diffs = {f for f in set(a) | set(b) if a.get(f) != b.get(f)}
    if diffs != {"audio_vi"}:
        return False
    values = (a.get("audio_vi"), b.get("audio_vi"))
    return None in values and values[0] != values[1]


def check_duplicates(rows, report, strict):
    """[2] id/name trùng — trả về (catalog, absorbed_by_file)."""
    catalog = {}  # id -> (source, bit)
    name_map = {}  # name_vi -> (id, source)
    absorbed = collections.defaultdict(list)  # source -> [id, ...]
    conflicts = 0
    absorbed_count = 0

    for source, idx, bit in rows:
        bid = bit.get("id")
        where = "%s[%d] id=%s" % (source, idx, bid if isinstance(bid, str) else "?")
        if not isinstance(bid, str) or not bid:
            continue  # schema đã báo

        if bid in catalog:
            prev_source, prev_bit = catalog[bid]
            if prev_source == source:
                report.fail(where, "id trùng ngay trong file (dòng đã thấy ở %s)" % source)
                conflicts += 1
                continue
            # trùng chéo starter↔pack
            if strict:
                report.fail(
                    where,
                    "trùng id chéo %s ↔ %s (PACK-23 --strict: mọi trùng chéo là FAIL)"
                    % (prev_source, source),
                )
                conflicts += 1
            elif prev_bit == bit:
                absorbed[source].append(bid)
                absorbed_count += 1
            elif audio_is_pending(bit, prev_bit):
                absorbed[source].append(bid)
                absorbed_count += 1
            else:
                diff = sorted(
                    f for f in set(prev_bit) | set(bit) if prev_bit.get(f) != bit.get(f)
                )
                report.fail(
                    where,
                    "trùng id chéo %s ↔ %s nhưng NỘI DUNG LỆCH ở: %s"
                    % (prev_source, source, ", ".join(diff)),
                )
                conflicts += 1
            continue

        # name_vi đụng id khác
        if bit.get("name_vi") in name_map:
            other_id, other_source = name_map[bit["name_vi"]]
            if other_id != bid:
                report.fail(
                    where,
                    "name_vi %r đã dùng cho id %r (%s) — name_vi không được trùng "
                    "giữa 2 bit khác id" % (bit["name_vi"], other_id, other_source),
                )
                conflicts += 1
        catalog[bid] = (source, bit)
        if isinstance(bit.get("name_vi"), str) and bit["name_vi"]:
            name_map.setdefault(bit["name_vi"], (bid, source))

    for source, ids in sorted(absorbed.items()):
        report.info(
            source,
            "%d/%d dòng trùng hấp thụ với starter (id: %s)"
            % (len(ids), sum(1 for s, _, _ in rows if s == source), ", ".join(ids)),
        )
    return catalog, absorbed_count, conflicts


# ---------------------------------------------------------------------------
# Thống kê + in kết quả
# ---------------------------------------------------------------------------
def print_stats(catalog):
    stats = collections.Counter()
    for _, bit in catalog.values():
        stats[(bit.get("realm", "?"), bit.get("category", "?"))] += 1
    print("--- Thống kê realm/category (%d bit sau hợp nhất) ---" % len(catalog))
    width = max((len(r) for r, _ in stats), default=0)
    current_realm = None
    for realm, category in sorted(stats):
        if realm != current_realm:
            current_realm = realm
            print("  %s" % realm)
        print("    %-*s  %3d" % (width + 2, category, stats[(realm, category)]))
    print("  TỔNG: %d" % len(catalog))


def main(argv=None):
    parser = argparse.ArgumentParser(
        description="Validator nội dung bits MicroView (PACK-23 · VALID-023-PACKCHECK)"
    )
    parser.add_argument(
        "--strict",
        action="store_true",
        help="đúng chữ PACK-23: mọi trùng chéo starter↔pack và mọi số chương != 3 đều FAIL",
    )
    args = parser.parse_args(argv)

    if Image is None:
        print("LỖI: cần Pillow để kiểm ảnh — chạy: pip install pillow", file=sys.stderr)
        return 2

    report = Report()
    print("=== MicroView validate_packs — PACK-23 · VALID-023-PACKCHECK ===")
    print("Mode: %s" % ("--strict (literal PACK-23)" if args.strict else "thường"))
    print("Nguồn: %s + %s" % (STARTER, PACK_GLOB))

    rows, pack_files = load_all(report)
    starter_rows = sum(1 for s, _, _ in rows if s == STARTER)
    pack_rows = len(rows) - starter_rows
    print(
        "Nạp: %d dòng (%s: %d · %d pack file: %d)"
        % (len(rows), STARTER, starter_rows, len(pack_files), pack_rows)
    )

    # [1][3][4][5][6][7] — kiểm mọi dòng
    cache = {}
    stats = collections.Counter()
    for source, idx, bit in rows:
        where = "%s[%d] id=%s" % (
            source,
            idx,
            bit.get("id", "?") if isinstance(bit.get("id"), str) else "?",
        )
        if check_schema(where, bit, report):
            stats["schema_ok"] += 1
        check_image(where, bit, report, cache)
        check_audio(where, bit, report)
        check_programs(where, bit, report, args.strict)
        check_created_at(where, bit, report)
        check_id_pattern(where, bit, report)
        if bit.get("audio_vi") is None:
            stats["audio_null"] += 1
        else:
            stats["audio_path"] += 1

    good_images = sum(1 for err in cache.values() if err is None)
    print(
        "Ảnh duy nhất: %d path (%d đạt 1024x1024/.webp/PIL, %d lỗi)"
        % (len(cache), good_images, len(cache) - good_images)
    )
    print("Audio: %d đường dẫn (kiểm tồn tại trong %s) · %d null (bản pack trước synth)"
          % (stats["audio_path"], AUDIO_DIR, stats["audio_null"]))

    # [2] trùng lặp
    catalog, absorbed_count, conflicts = check_duplicates(rows, report, args.strict)
    print(
        "Trùng lặp: %d dòng sau hợp nhất · %d trùng hấp thụ starter↔pack · %d xung đột"
        % (len(catalog), absorbed_count, conflicts)
    )
    print()

    if report.infos:
        print("--- INFO (trùng hấp thụ — KHÔNG tính FAIL) ---")
        for line in report.infos:
            print("  [INFO] %s" % line)
        print()
    if report.warns:
        print("--- WARNING (%d) ---" % len(report.warns))
        for line in report.warns:
            print("  [WARN] %s" % line)
        print()
    if report.fails:
        print("--- FAIL (%d) ---" % len(report.fails))
        for line in report.fails:
            print("  [FAIL] %s" % line)
        print()

    print_stats(catalog)
    print()
    print("--- Tổng ---")
    print("FAIL: %d · WARNING: %d · INFO: %d" % (
        len(report.fails), len(report.warns), len(report.infos)))
    if report.fails:
        print("KẾT LUẬN: FAIL — exit 1")
        return 1
    print("KẾT LUẬN: PASS — exit 0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
