import 'package:flutter/material.dart';
import 'package:microview/domain/tier2_service.dart';
import 'package:microview/presentation/shared/bit_image_placeholder.dart';
import 'package:microview/presentation/shared/tier2_image_view.dart';

/// Ảnh Bit TIER 2 (nội dung mở rộng PACK-9..14) — tải on-demand qua
/// [Tier2Service], không bundle vào app.
///
/// Ba trạng thái, cùng một khung để layout không nhảy:
/// 1. Đang tải ⇒ placeholder emoji realm (không spinner ầm ĩ — trẻ không bị
///    phân tán, PRD 2.2 nền trắng Doman).
/// 2. Không tải được (offline + chưa cache) ⇒ placeholder emoji realm (AC-42:
///    session vẫn chạy, không chặn); nếu có [fallbackName] ⇒ khối pastel +
///    TÊN Bit lớn ở giữa (PACK-99) thay cho emoji trơ.
/// 3. Có nguồn ⇒ ảnh NGUYÊN BẢN (`BoxFit.contain`, không nén/không crop).
class Tier2Image extends StatefulWidget {
  /// Path ảnh (`assets/tier2/...`) hoặc bất kỳ path TIER 1 nào.
  final String imagePath;

  /// Emoji của realm — hiện khi đang tải hoặc khi không tải được.
  final String fallbackEmoji;

  /// Tên Bit (AC-42/PACK-99) — có thì placeholder = pastel + tên lớn ở giữa.
  final String? fallbackName;

  /// Gọi MỘT lần khi đã rơi vào trạng thái không-tải-được (không còn ảnh để
  /// hiện). Thẻ cha dùng để ẩn nhãn tên dưới ảnh (tên đã nằm trong placeholder).
  final void Function(Object error)? onFallbackShown;

  final BoxFit fit;

  /// Tiêm service khác (test/ảnh hưởng cục bộ); mặc định dùng instance chung.
  final Tier2Service? service;

  const Tier2Image({
    super.key,
    required this.imagePath,
    this.fallbackEmoji = '🖼️',
    this.fallbackName,
    this.onFallbackShown,
    this.fit = BoxFit.contain,
    this.service,
  });

  @override
  State<Tier2Image> createState() => _Tier2ImageState();
}

class _Tier2ImageState extends State<Tier2Image> {
  late Future<String?> _resolved;

  /// Đã báo [Tier2Image.onFallbackShown] cho path hiện tại chưa (dedupe).
  bool _reportedFallback = false;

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
      _reportedFallback = false;
    }
  }

  void _reportFallback(Object error) {
    if (_reportedFallback) return;
    _reportedFallback = true;
    widget.onFallbackShown?.call(error);
  }

  Widget _placeholder({required bool loading}) {
    if (loading) {
      // Đang tải ⇒ emoji + spinner nhỏ (giữ như cũ, không đổi hành vi).
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(widget.fallbackEmoji, style: const TextStyle(fontSize: 96)),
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

    // KHÔNG tải được ⇒ AC-42: pastel + tên lớn (nếu cha truyền tên),
    // ngược lại giữ placeholder emoji như cũ (caller cũ không đổi hành vi).
    if (widget.fallbackName != null && widget.fallbackName!.isNotEmpty) {
      return BitImagePlaceholder(
        name: widget.fallbackName!,
        emoji: widget.fallbackEmoji,
        seed: widget.imagePath,
      );
    }
    return Center(
      child: Text(widget.fallbackEmoji, style: const TextStyle(fontSize: 96)),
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
          // Offline/chưa cache/HTTP lỗi ⇒ placeholder (báo 1 lần cho thẻ cha).
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _reportFallback('Tier2Service.resolve trả null');
          });
          return _placeholder(loading: false);
        }
        return buildTier2ImageView(
          resolved,
          fit: widget.fit,
          onError: (context) {
            _reportFallback('không giải mã được ảnh TIER 2 ($resolved)');
            return _placeholder(loading: false);
          },
        );
      },
    );
  }
}
