import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:microview/domain/settings_service.dart';
import 'package:microview/presentation/screens/settings/settings_screen.dart';

/// Widget tests run with fake async; keep disk I/O out of the widget binding.
/// Persistence with a real Hive box is covered by settings_service_test.dart.
class _MemoryBox extends Fake implements Box<dynamic> {
  final Map<dynamic, dynamic> _values = {};

  @override
  dynamic get(dynamic key, {dynamic defaultValue}) =>
      _values.containsKey(key) ? _values[key] : defaultValue;

  @override
  Future<void> put(dynamic key, dynamic value) async {
    _values[key] = value;
  }
}

void main() {
  testWidgets('hiển thị và lưu thay đổi tốc độ và âm thanh', (tester) async {
    final box = _MemoryBox();
    final service = SettingsService(settingsBox: box);
    await tester.pumpWidget(MaterialApp(home: SettingsScreen(service: service)));
    expect(find.text('800 mili giây'), findsOneWidget);
    expect(tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value, isTrue);

    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    expect(service.soundEnabled, isFalse);

    await tester.drag(find.byType(Slider), const Offset(500, 0));
    await tester.pumpAndSettle();
    expect(service.cardDisplayMs, 2000);
    expect(find.text('2000 mili giây'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(MaterialApp(home: SettingsScreen(service: service)));
    expect(find.text('2000 mili giây'), findsOneWidget);
    expect(tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value, isFalse);
  });
}
