import 'dart:async';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:microview/data/models/models.dart';
import 'package:microview/core/constants/doman_constants.dart';

enum SessionState { idle, running, paused, completed }

class SessionProgress {
  final int currentIndex;
  final int totalCards;
  final Bit? currentBit;
  final SessionState state;

  const SessionProgress({
    required this.currentIndex,
    required this.totalCards,
    this.currentBit,
    required this.state,
  });
}

class SessionEngine extends StateNotifier<SessionProgress> {
  final Ref _ref;

  SessionEngine(this._ref) : super(const SessionProgress(
    currentIndex: 0,
    totalCards: 0,
    state: SessionState.idle,
  ));

  Timer? _timer;
  List<Bit> _bits = [];
  SessionConfig? _config;

  void startSession(List<Bit> bits, [SessionConfig? config]) {
    _bits = bits;
    _config = config;
    state = SessionProgress(
      currentIndex: 0,
      totalCards: bits.length,
      currentBit: bits[0],
      state: SessionState.running,
    );
    _scheduleNext();
  }

  void _scheduleNext() {
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: DomanConstants.defaultCardDisplayMs), () {
      _advance();
    });
  }

  void _advance() async {
    final nextIndex = state.currentIndex + 1;

    // TODO: Record view in ProgressRepository if implemented

    if (nextIndex >= state.totalCards) {
      if (_config != null) {
        final profileRepo = _ref.read(profileRepositoryProvider);
        await profileRepo.updateStreak(_config!.childProfileId);
      }

      state = SessionProgress(
        currentIndex: state.totalCards,
        totalCards: state.totalCards,
        state: SessionState.completed,
      );
      return;
    }

    state = SessionProgress(
      currentIndex: nextIndex,
      totalCards: state.totalCards,
      currentBit: _bits[nextIndex],
      state: SessionState.running,
    );
    _scheduleNext();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final sessionEngineProvider = StateNotifierProvider<SessionEngine, SessionProgress>((ref) => SessionEngine(ref));
