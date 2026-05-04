class DomanConstants {
  DomanConstants._();

  // === SESSION ENGINE ===
  static const int defaultCardDisplayMs = 800;
  static const int minCardDisplayMs = 500;
  static const int maxCardDisplayMs = 2000;

  static const int defaultCardsPerSession = 10;
  static const int maxCardsPerSession = 30;
  static const int sessionsPerDay = 3;

  // === BIT LIFECYCLE ===
  static const int defaultViewsToRetire = 30;
  static const int fastLearnerViewsToRetire = 15;
  static const int reintroduceCooldownDays = 30;

  // === VIEWING DISTANCE ===
  static const double recommendedDistanceCm = 45.0;
}
