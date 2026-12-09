import 'package:flutter_test/flutter_test.dart';
import 'package:microview/domain/validation_service.dart';

void main() {
  group('ValidationService — P1-5 (PRD 2.1)', () {
    test('[3] tên đặc trưng ✅ / chung chung ❌', () {
      expect(ValidationService.validateBitName('Bọ rùa bảy chấm'), isTrue);
      expect(ValidationService.validateBitName('Chuồn chuồn'), isTrue);
      expect(ValidationService.validateBitName('con vật'), isFalse);
      expect(ValidationService.validateBitName('cái'), isFalse);
      expect(ValidationService.validateBitName(''), isFalse);
      expect(ValidationService.validateBitName('a'), isFalse);
    });

    test('[4] MỚI MẺ: ngoài 7 ngày = mới', () {
      final now = DateTime(2026, 12, 9);
      expect(ValidationService.isNewEnough(null, now), isTrue);
      expect(
        ValidationService.isNewEnough(now.subtract(const Duration(days: 8)), now),
        isTrue,
      );
      expect(
        ValidationService.isNewEnough(now.subtract(const Duration(days: 6)), now),
        isFalse,
      );
    });

    test('[6] contrast trên nền trắng', () {
      // L=0.0 (đen) → 1.05/0.05 = 21:1
      expect(ValidationService.contrastOnWhite(0.0), closeTo(21.0, 0.01));
      // Đối tượng trung tính L≈0.1833 → đúng 4.5:1
      expect(
        ValidationService.contrastOnWhite(0.1833),
        closeTo(4.5, 0.01),
      );
      expect(ValidationService.isClearEnough(0.0), isTrue);
      expect(ValidationService.isClearEnough(0.5), isFalse);
    });

    test('AC-01: failedCriteria chỉ rõ từng tiêu chí fail', () {
      final result = ValidationService.validateCustomBit(
        name: 'đồ vật',
        imageWidth: 512,
        imageHeight: 512,
        whiteRatio: 0.5,
        objectLuminance: 0.5,
        hasComplexBackground: true,
      );
      expect(result.isValid, isFalse);
      expect(result.failedCriteria, containsAll(<String>[
        '[1] CHÍNH XÁC: ảnh < 1024px',
        '[2] RIÊNG LẺ: nền > 10% non-white',
        '[3] CỤ THỂ: tên chưa đặc trưng',
        '[6] RÕ RÀNG: contrast < 4.5:1',
      ]));
    });

    test('AC-02: custom bit hợp lệ → isValid', () {
      final result = ValidationService.validateCustomBit(
        name: 'Bọ rùa hai chấm',
        imageWidth: 1024,
        imageHeight: 1024,
        whiteRatio: 0.95,
        objectLuminance: 0.1,
      );
      expect(result.isValid, isTrue);
    });

    test('AC-03: nền 75-90% → warning, không block', () {
      final result = ValidationService.validateCustomBit(
        name: 'Gấu trúc',
        imageWidth: 1024,
        imageHeight: 1024,
        whiteRatio: 0.80,
        objectLuminance: 0.1,
      );
      expect(result.isValid, isTrue);
      expect(result.warningMessage, isNotNull);
    });
  });
}
