import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:microview/app.dart';
import 'package:microview/core/database/hive_setup.dart';
import 'package:microview/core/data/seed_data_service.dart';
import 'package:microview/core/providers/repository_providers.dart';
import 'package:microview/domain/notification_service.dart';
import 'package:microview/presentation/screens/home/category_labels.dart';

void main() {
  // Bản release web không hiển thị lỗi runtime (chỉ màn hình trắng/xám).
  // Mọi lỗi được đưa ra console + màn hình boot để dễ chẩn đoán.
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    debugPrint('FlutterError: ${details.exception}');
  };
  runZonedGuarded(() {
    runApp(const ProviderScope(child: MicroViewBootstrap()));
  }, (error, stack) {
    debugPrint('Uncaught zone error: $error');
  });
}

class MicroViewBootstrap extends ConsumerStatefulWidget {
  const MicroViewBootstrap({super.key});

  @override
  ConsumerState<MicroViewBootstrap> createState() => _MicroViewBootstrapState();
}

class _MicroViewBootstrapState extends ConsumerState<MicroViewBootstrap> {
  bool _isInitialized = false;
  String? _bootError;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // 1. Hive — bắt buộc. Thất bại/treo (vd. IndexedDB bị chặn) → hiện lỗi
    //    lên màn hình thay vì màn hình trắng vĩnh viễn.
    try {
      await HiveSetup.initialize().timeout(const Duration(seconds: 12));
    } catch (e) {
      if (mounted) {
        setState(() => _bootError =
            'Hive khởi tạo thất bại (web cần IndexedDB):\n$e');
      }
      return;
    }

    // 2. Notification — không chặn (đã guard kIsWeb bên trong).
    try {
      await NotificationService.initialize();
    } catch (e) {
      debugPrint('NotificationService lỗi (không chặn): $e');
    }

    // 3. Seed dữ liệu ban đầu — không chặn: lỗi seed vẫn cho vào app.
    //    ensureSeeded(): seed lần đầu / seed đè khi version cũ / dọn bits
    //    legacy (ảnh URL mạng chết) rồi nạp lại — máy user tự chữa lành.
    try {
      final bitRepo = ref.read(bitRepositoryProvider);
      final profileRepo = ref.read(profileRepositoryProvider);
      final seedService = SeedDataService(bitRepo);
      await seedService.ensureSeeded(profileRepo);
      await seedService.seedProfileIfEmpty(profileRepo);
    } catch (e, s) {
      debugPrint('Seed lỗi (không chặn): $e\n$s');
      SeedDataService.lastError ??= '$e';
    }

    // 4. Nhắc lịch 3 buổi/ngày (P1-9, PRD 6.5) — đặt lại mỗi lần mở app
    //    (kể cả sau khi "Bỏ qua hôm nay" đã cancelAll ở phiên trước).
    try {
      final profileRepo = ref.read(profileRepositoryProvider);
      final profile = profileRepo.getActive();
      if (profile != null && profileRepo.getRemindersEnabled()) {
        // RMND-001 hợp nhất (gateway wire): nhắc PER-CATEGORY — mỗi danh mục
        // active có 3 slot giờ riêng ( ScheduleScreen chỉnh từng mục).
        await NotificationService.scheduleRemindersPerCategory(
          profileRepo.getReminderSlotsByCategory(),
          categoryLabels: kCategoryLabels,
        );
      }
    } catch (e) {
      debugPrint('Nhắc lịch lỗi (không chặn): $e');
    }

    if (mounted) setState(() => _isInitialized = true);
  }

  @override
  Widget build(BuildContext context) {
    if (_bootError != null) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: const Color(0xFFF8F9FA),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('⚠️', style: TextStyle(fontSize: 48)),
                  const SizedBox(height: 12),
                  const Text('MicroView không khởi động được',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(_bootError!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xFF757575))),
                  const SizedBox(height: 16),
                  const Text('Chụp màn hình này gửi chủ dự án để xử lý.',
                      style:
                          TextStyle(fontSize: 12, color: Color(0xFF4CAF50))),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (!_isInitialized) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: Color(0xFFF8F9FA),
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return const MicroView();
  }
}
