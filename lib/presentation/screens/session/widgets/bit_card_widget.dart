import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/domain/tier2_service.dart';
import 'package:microview/presentation/shared/tier2_image.dart';

/// Thẻ Bit full-screen, nền trắng theo Doman (PRD 2.2).
/// Hỗ trợ cả asset cục bộ (Asset Schema 7.3) và URL mạng (web preview).
/// Ảnh TIER 2 (`assets/tier2/…`, PACK-15) đi qua [Tier2Image]: tải
/// on-demand, placeholder emoji realm khi đang tải/offline (AC-42).
class BitCardWidget extends StatelessWidget {
  final Bit bit;
  const BitCardWidget({super.key, required this.bit});

  bool get _isNetwork =>
      bit.imagePath.startsWith('http://') ||
      bit.imagePath.startsWith('https://');

  @override
  Widget build(BuildContext context) {
    final Widget image;
    if (bit.imagePath.startsWith('data:image/png;base64,')) {
      Widget decoded = const _PlaceholderIcon();
      try {
        decoded = Image.memory(base64Decode(bit.imagePath.split(',').last),
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const _PlaceholderIcon());
      } on FormatException {
        // base64 hỏng → giữ placeholder
      }
      image = decoded;
    } else if (Tier2Service.isTier2Path(bit.imagePath)) {
      image = Tier2Image(imagePath: bit.imagePath);
    } else if (_isNetwork) {
      image = Image.network(
        bit.imagePath,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const _PlaceholderIcon(),
      );
    } else {
      image = Image.asset(
        bit.imagePath,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const _PlaceholderIcon(),
      );
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: image,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 40.0),
            child: Text(
              bit.nameVi,
              style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333)),
            ),
          ),
        ],
      ),
    );
  }
}

/// AC-42: ảnh hỏng/thiếu → placeholder màu + tên text, session vẫn chạy.
class _PlaceholderIcon extends StatelessWidget {
  const _PlaceholderIcon();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Icon(Icons.image_outlined, size: 120, color: Color(0xFFBDBDBD)),
    );
  }
}
