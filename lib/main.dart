import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:microview/app.dart';
import 'package:microview/domain/notification_service.dart';

import 'package:microview/core/database/hive_setup.dart';
import 'package:microview/core/data/seed_data_service.dart';
import 'package:microview/core/providers/repository_providers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive and Adapters
  await HiveSetup.initialize();

  // Initialize Services
  await NotificationService.initialize();

  runApp(
    const ProviderScope(
      child: MicroViewBootstrap(),
    ),
  );
}

class MicroViewBootstrap extends ConsumerStatefulWidget {
  const MicroViewBootstrap({super.key});

  @override
  ConsumerState<MicroViewBootstrap> createState() => _MicroViewBootstrapState();
}

class _MicroViewBootstrapState extends ConsumerState<MicroViewBootstrap> {
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    print("--- Khởi tạo Ứng dụng ---");

    final bitRepo = ref.read(bitRepositoryProvider);
    final profileRepo = ref.read(profileRepositoryProvider);
    final seedService = SeedDataService(bitRepo, profileRepo);

    print("Trước khi seed - Bits: ${bitRepo.totalCount}");
    print("Trước khi seed - Profiles: ${profileRepo.getAll().length}");

    if (!seedService.isSeeded) {
      await seedService.loadStarterPack();
    }

    // Đảm bảo Profile luôn được seed nếu trống
    await seedService.seedProfileIfEmpty(profileRepo);

    print("Sau khi seed - Bits: ${bitRepo.totalCount}");
    print("Sau khi seed - Profiles: ${profileRepo.getAll().length}");

    setState(() => _isInitialized = true);
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const MaterialApp(
        home: Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    return const MicroView();
  }
}
