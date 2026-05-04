class SessionConfig {
  final String childProfileId;
  final String categoryId;
  final List<String> bitIds;
  final int speedMs;
  final int maxCards;
  final bool isHandsFreeMode;

  const SessionConfig({
    required this.childProfileId,
    required this.categoryId,
    required this.bitIds,
    required this.speedMs,
    required this.maxCards,
    this.isHandsFreeMode = true,
  });
}
