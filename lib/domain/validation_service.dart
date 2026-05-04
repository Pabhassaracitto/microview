import 'dart:io';

class BitValidationResult {
  final bool isAccurate;
  final bool isSingular;
  final bool isSpecific;
  final bool isNew;
  final bool isLargeEnough;
  final bool isClear;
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

  bool get isValid => isAccurate && isSingular && isSpecific && isNew && isLargeEnough && isClear;
}

class ValidationService {
  bool validateBitName(String name) {
    if (name.trim().isEmpty) return false;
    const genericNames = ['con vật', 'đồ vật', 'con', 'cái', 'thứ này', 'animal', 'thing'];
    final lowerName = name.toLowerCase().trim();
    return !genericNames.contains(lowerName) && name.length >= 2;
  }

  BitValidationResult validateCustomBit({
    required String name,
    required File? imageFile,
    bool hasComplexBackground = false,
  }) {
    return BitValidationResult(
      isAccurate: imageFile != null,
      isSingular: !hasComplexBackground,
      isSpecific: validateBitName(name),
      isNew: true,
      isLargeEnough: true,
      isClear: true,
    );
  }
}
