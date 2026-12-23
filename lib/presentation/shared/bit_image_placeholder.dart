import 'package:flutter/material.dart';

/// AC-42 — ảnh Bit corrupt/thiếu: **khối màu pastel + TÊN Bit lớn ở giữa**.
///
/// Thay cho icon xám trơ trọi: trẻ vẫn đọc được tên Bit và buổi học CHẠY TIẾP
/// (PRD bảng lỗi: mức Warning — không chặn session, không crash).
///
/// Chỉ dùng `Container` + `Text` (không asset/ảnh mới, không package mới) nên
/// hiển thị được cả khi bộ asset hỏng hoặc đang offline.
class BitImagePlaceholder extends StatelessWidget {
  /// Tên Bit hiển thị LỚN ở giữa khối màu (tiếng Việt).
  final String name;

  /// Emoji realm (vd 🦋, 🧮) — trang trí, cùng tinh thần placeholder của TIER 2.
  final String emoji;

  /// Nguồn chọn màu — cùng seed ⇒ cùng màu giữa các lần build/chuyển thẻ
  /// (thường truyền `bit.id`), tránh nhấp nháy màu khi rebuild.
  final String seed;

  /// Bảng màu pastel cố định (nền sáng, dịu — không chói, hợp nền trắng Doman).
  static const List<Color> pastels = <Color>[
    Color(0xFFFFF3E0), // cam đào
    Color(0xFFE3F2FD), // xanh dương nhạt
    Color(0xFFE8F5E9), // xanh lá nhạt
    Color(0xFFF3E5F5), // tím nhạt
    Color(0xFFFFF8E1), // vàng nhạt
    Color(0xFFE0F7FA), // xanh ngọc nhạt
  ];

  const BitImagePlaceholder({
    super.key,
    required this.name,
    this.emoji = '🖼️',
    this.seed = '',
  });

  /// Màu pastel ổn định theo [seed] (tổng mã ký tự mod số màu — thuần, test
  /// được, KHÔNG dùng `hashCode` vì không đảm bảo ổn định giữa các lần chạy).
  static Color pastelFor(String seed) {
    if (seed.isEmpty) return pastels.first;
    var sum = 0;
    for (final unit in seed.codeUnits) {
      sum = (sum + unit) % pastels.length;
    }
    return pastels[sum];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: pastelFor(seed),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      padding: const EdgeInsets.all(16),
      // FittedBox: khung ảnh có thể thấp (web/màn nhỏ) — co đều thay vì
      // RenderFlex overflow; ConstrainedBox cho tên xuống dòng đẹp ở khung lớn.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 56)),
              const SizedBox(height: 12),
              Text(
                name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4E342E),
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
