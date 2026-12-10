import 'package:flutter/material.dart';
import 'package:microview/domain/tier2_service.dart';
import 'package:microview/presentation/shared/tier2_image_view.dart';

/// Ảnh Bit TIER 2 (nội dung mở rộng PACK-9..14) — tải on-demand qua
/// [Tier2Service], không bundle vào app.
///
/// Ba trạng thái, cùng một khung để layout không nhảy:
/// 1. Đang tải ⇒ placeholder emoji realm (không spinner ầm ĩ — trẻ không bị
///    phân tán, PRD 2.2 nền trắng Doman).
/// 2. Không tải được (offline + chưa cache) ⇒ placeholder emoji realm (AC-42:
///    session vẫn chạy, không chặn).
/// 3. Có nguồn ⇒ ảnh NGUYÊN BẢN (`BoxFit.contain`, không nén/không crop).
class Tier2Image extends StatefulWidget {
  /// Path ảnh (`assets/tier2/...`) hoặc bất kỳ path TIER 1 nào.
  final String imagePath;

  /// Emoji của realm — hiện khi đang tải hoặc khi không tải được.
  final String fallbackEmoji;

  final BoxFit fit;

  /// Tiêm service khác (test/ảnh hưởng cục bộ); mặc định dùng instance chung.
  final Tier2Service? service;

  const Tier2Image({
    super.key,
    required this.imagePath,
    this.fallbackEmoji = '🖼️',
    this.fit = BoxFit.contain,
    this.service,
  });

  @override
  State<Tier2Image> createState() => _Tier2ImageState();
}

class _Tier2ImageState extends State<Tier2Image> {
  late Future<String?> _resolved;

  Tier2Service get _service => widget.service ?? defaultTier2Service;

  @override
  void initState() {
    super.initState();
    _resolved = _service.resolve(widget.imagePath);
  }

  @override
  void didUpdateWidget(Tier2Image oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imagePath != widget.imagePath ||
        oldWidget.service != widget.service) {
      _resolved = _service.resolve(widget.imagePath);
    }
  }

  Widget _placeholder({required bool loading}) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(widget.fallbackEmoji, style: const TextStyle(fontSize: 96)),
          if (loading)
            const Padding(
              padding: EdgeInsets.only(top: 12.0),
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _resolved,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _placeholder(loading: true);
        }
        final resolved = snapshot.data;
        if (resolved == null || resolved.isEmpty) {
          return _placeholder(loading: false);
        }
        return buildTier2ImageView(
          resolved,
          fit: widget.fit,
          onError: (context) => _placeholder(loading: false),
        );
      },
    );
  }
}
