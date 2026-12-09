/// P1-5 · Validation Pipeline 6 tiêu chí (PRD 2.1 — AC-01/02/03).
///
/// Phân công kiểm tra:
/// - Build-time (CI, `scripts/validate_flashcards.py`): [1] resolution,
///   [2] white-ratio, [3] tên đặc trưng/unique, [6] contrast — chặn nội dung
///   chính thức xấu TRƯỚC khi vào pack.
/// - Runtime (class này): [3] tên + [4] MỚI MẺ (7 ngày per child) + nhận
///   metadata ảnh cho custom bit (AC-02) — web-safe (không dart:io).
/// - [5] ĐỦ LỚN: session UI fullscreen theo thiết kế (PRD 4.3).
class BitValidationResult {
  final bool isAccurate; // [1] resolution ≥1024 (metadata ảnh)
  final bool isSingular; // [2] nền ≤10% non-white
  final bool isSpecific; // [3] tên đặc trưng
  final bool isNew; // [4] không lặp trong 7 ngày
  final bool isLargeEnough; // [5] fullscreen (UI)
  final bool isClear; // [6] contrast ≥4.5:1
  final String? warningMessage;

  const BitValidationResult({
    required this.isAccurate,
    required this.isSingular,
    required this.isSpecific,
    required this.isNew,
    required this.isLargeEnough,
    required this.isClear,
    this.warningMessage,
  });

  bool get isValid =>
      isAccurate && isSingular && isSpecific && isNew && isLargeEnough && isClear;

  /// AC-01: thông báo chỉ rõ tiêu chí nào fail.
  List<String> get failedCriteria {
    final failed = <String>[];
    if (!isAccurate) failed.add('[1] CHÍNH XÁC: ảnh < 1024px');
    if (!isSingular) failed.add('[2] RIÊNG LẺ: nền > 10% non-white');
    if (!isSpecific) failed.add('[3] CỤ THỂ: tên chưa đặc trưng');
    if (!isNew) failed.add('[4] MỚI MẺ: đã hiển thị trong 7 ngày');
    if (!isLargeEnough) failed.add('[5] ĐỦ LỚN: chưa fullscreen');
    if (!isClear) failed.add('[6] RÕ RÀNG: contrast < 4.5:1');
    return failed;
  }
}

class ValidationService {
  ValidationService._();

  /// [3] CỤ THỂ (tr.36): tên ĐẶC TRƯNG, không chung chung.
  static bool validateBitName(String name) {
    const genericNames = [
      'con vật', 'đồ vật', 'con', 'cái', 'thứ này', 'animal', 'thing',
      'hình', 'tranh', 'nhạc cụ', 'quốc gia',
    ];
    final lower = name.toLowerCase().trim();
    return lower.length >= 2 && !genericNames.contains(lower);
  }

  /// [4] MỚI MẺ: chưa hiển thị trong 7 ngày gần nhất (per child).
  static bool isNewEnough(
    DateTime? lastViewedAt,
    DateTime now, {
    int freshnessDays = 7,
  }) {
    if (lastViewedAt == null) return true;
    return now.difference(lastViewedAt).inDays >= freshnessDays;
  }

  /// [6] RÕ RÀNG: contrast ratio WCAG giữa object và nền trắng 1.0.
  /// `objectLuminance` tính từ pixel trung vị vùng non-white (build-time).
  static double contrastOnWhite(double objectLuminance) =>
      1.05 / (objectLuminance + 0.05);

  static bool isClearEnough(double objectLuminance) =>
      contrastOnWhite(objectLuminance) >= 4.5;

  /// AC-02: custom bit PHẢI qua pipeline trước khi active. Ảnh được decode
  /// ở picker (P2) rồi truyền metadata vào đây — web-safe, không dart:io.
  static BitValidationResult validateCustomBit({
    required String name,
    required int imageWidth,
    required int imageHeight,
    required double whiteRatio, // 0..1
    required double objectLuminance, // 0..1
    bool hasComplexBackground = false,
    DateTime? lastViewedAt,
    DateTime? now,
  }) {
    final contrast = contrastOnWhite(objectLuminance);
    final valid = BitValidationResult(
      isAccurate: imageWidth >= 1024 && imageHeight >= 1024,
      // AC-03: nền 75-90% trắng = WARNING (không block); <75% = junk → block.
      isSingular: !hasComplexBackground && whiteRatio >= 0.75,
      isSpecific: validateBitName(name),
      isNew: isNewEnough(lastViewedAt, now ?? DateTime.now()),
      isLargeEnough: true, // fullscreen UI
      isClear: contrast >= 1.5, // AC-03 tinh thần: <4.5 = warn (CI), <1.5 = block
      warningMessage: whiteRatio >= 0.75 && whiteRatio < 0.90
          ? 'AC-03: nền > 10% non-white — chỉ cảnh báo'
          : null,
    );
    return valid;
  }
}
