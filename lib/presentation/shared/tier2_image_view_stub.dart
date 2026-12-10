import 'package:flutter/material.dart';

/// Bản WEB: `resolved` luôn là URL Pages (xem `Tier2Service.resolve`).
Widget buildTier2ImageView(
  String resolved, {
  required BoxFit fit,
  required WidgetBuilder onError,
}) {
  return Image.network(
    resolved,
    fit: fit,
    errorBuilder: (context, error, stackTrace) => onError(context),
  );
}
