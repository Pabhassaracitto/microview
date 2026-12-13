import 'dart:convert';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/material.dart';
import 'package:microview/core/constants/realm_data.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/domain/tier2_service.dart';
import 'package:microview/presentation/shared/bit_image_placeholder.dart';
import 'package:microview/presentation/shared/tier2_image.dart';

/// Thẻ Bit full-screen, nền trắng theo Doman (PRD 2.2).
/// Hỗ trợ cả asset cục bộ (Asset Schema 7.3) và URL mạng (web preview).
/// Ảnh TIER 2 (`assets/tier2/…`, PACK-15) đi qua [Tier2Image]: tải
/// on-demand, placeholder emoji realm khi đang tải/offline (AC-42).
///
/// AC-42 (PACK-99): mọi nguồn ảnh lỗi/thiếu ⇒ [BitImagePlaceholder] — khối
/// màu pastel + TÊN Bit lớn ở giữa, log warning `debugPrint` đúng 1 lần/Bit;
/// session CHẠY TIẾP, không crash, không dừng.
class BitCardWidget extends StatefulWidget {
  final Bit bit;
  const BitCardWidget({super.key, required this.bit});

  @override
  State<BitCardWidget> createState() => _BitCardWidgetState();
}

class _BitCardWidgetState extends State<BitCardWidget> {
  /// Bit hiện tại đã rơi về placeholder CHƯA (null = chưa rơi).
  ///
  /// Lưu theo id Bit thay vì bool ⇒ tự reset khi chuyển thẻ, KHÔNG cần
  /// `setState` trong `didUpdateWidget` (gán cờ trong lúc build là lỗi).
  String? _placeholderBitId;

  /// Bit đã log warning AC-42 CHƯA (chống spam console khi errorBuilder/
  /// rebuild gọi lại nhiều lần cho cùng một Bit).
  String? _warningBitId;

  Bit get bit => widget.bit;

  bool get _placeholderShown => _placeholderBitId == bit.id;

  bool get _isNetwork =>
      bit.imagePath.startsWith('http://') ||
      bit.imagePath.startsWith('https://');

  /// Emoji realm của Bit (tra trong [kAllRealms]; custom/không khớp ⇒ 🖼️).
  String get _realmEmoji {
    for (final realm in kAllRealms) {
      if (realm.id.name == bit.realmId) return realm.emoji;
    }
    return '🖼️';
  }

  /// AC-42: log warning (debug) đúng MỘT lần/Bit; đổi UI ở frame kế tiếp
  /// (hàm có thể chạy trong build/errorBuilder ⇒ không setState đồng bộ).
  void _onImageError(Object error) {
    if (_warningBitId != bit.id) {
      _warningBitId = bit.id;
      // Mức Warning theo PRD — chỉ log, KHÔNG ném FlutterError (session chạy tiếp).
      debugPrint('AC-42: ảnh lỗi/thiếu (Bit ${bit.id}, '
          'path "${bit.imagePath}") ⇒ placeholder + tên, session tiếp tục. '
          'Chi tiết: $error');
    }
    if (_placeholderShown) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_placeholderShown) {
        setState(() => _placeholderBitId = bit.id);
      }
    });
  }

  Widget _placeholderWidget() => BitImagePlaceholder(
        name: bit.nameVi,
        emoji: _realmEmoji,
        seed: bit.id,
      );

  /// Placeholder cho lỗi phát hiện ngay trong build (base64 hỏng, path rỗng,
  /// `errorBuilder` của [Image]).
  Widget _placeholderWith(Object error) {
    _onImageError(error);
    return _placeholderWidget();
  }

  Widget _buildImage() {
    if (bit.imagePath.isEmpty) return _placeholderWith('imagePath rỗng');

    if (bit.imagePath.startsWith('data:image/png;base64,')) {
      try {
        final bytes = base64Decode(bit.imagePath.split(',').last);
        return Image.memory(
          bytes,
          fit: BoxFit.contain,
          // Ảnh decode lỗi (byte hợp lệ base64 nhưng không phải PNG).
          errorBuilder: (_, error, __) => _placeholderWith(error),
        );
      } on FormatException catch (e) {
        // base64 hỏng ⇒ placeholder + tên (trước đây chỉ giữ icon xám).
        return _placeholderWith(e);
      }
    }

    if (Tier2Service.isTier2Path(bit.imagePath)) {
      return Tier2Image(
        imagePath: bit.imagePath,
        fallbackEmoji: _realmEmoji,
        fallbackName: bit.nameVi,
        // Tier2Image báo MỘT lần khi rơi vào placeholder (lỗi/offline) ⇒
        // ẩn nhãn tên dưới ảnh (tên đã nằm trong placeholder pastel).
        onFallbackShown: _onImageError,
      );
    }

    if (_isNetwork) {
      return Image.network(
        bit.imagePath,
        fit: BoxFit.contain,
        errorBuilder: (_, error, __) => _placeholderWith(error),
      );
    }

    return Image.asset(
      bit.imagePath,
      fit: BoxFit.contain,
      errorBuilder: (_, error, __) => _placeholderWith(error),
    );
  }

  @override
  Widget build(BuildContext context) {
    final image = _buildImage();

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
          // AC-42: placeholder đã chứa tên LỚN ⇒ ẩn nhãn này để tên không lặp.
          if (!_placeholderShown)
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
