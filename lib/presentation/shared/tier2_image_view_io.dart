import 'dart:io';

import 'package:flutter/material.dart';

/// Bản NATIVE: `resolved` có thể là URL (chưa cache được) hoặc đường dẫn file
/// đã tải về (`Tier2Service.resolve` trả path trong thư mục cache).
Widget buildTier2ImageView(
  String resolved, {
  required BoxFit fit,
  required WidgetBuilder onError,
}) {
  final isNetwork =
      resolved.startsWith('http://') || resolved.startsWith('https://');
  if (isNetwork) {
    return Image.network(
      resolved,
      fit: fit,
      errorBuilder: (context, error, stackTrace) => onError(context),
    );
  }
  return Image.file(
    File(resolved),
    fit: fit,
    errorBuilder: (context, error, stackTrace) => onError(context),
  );
}
