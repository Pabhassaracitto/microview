class SessionConfig {
  final String childProfileId;
  final String categoryId;
  final List<String> bitIds;
  final int speedMs;
  final int maxCards;
  final bool isHandsFreeMode;

  /// AC-12: đọc tên Bit khi thẻ xuất hiện (TTS fallback, AC-28).
  final bool withAudio;

  const SessionConfig({
    required this.childProfileId,
    required this.categoryId,
    required this.bitIds,
    required this.speedMs,
    required this.maxCards,
    this.isHandsFreeMode = true,
    this.withAudio = true,
  });
}
