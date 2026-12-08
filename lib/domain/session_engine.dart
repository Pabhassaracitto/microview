import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:microview/core/constants/doman_constants.dart';
import 'package:microview/core/providers/repository_providers.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/data/models/session_config.dart';
import 'package:microview/domain/tts_service.dart';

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

  SessionEngine(this._ref)
      : super(const SessionProgress(
          currentIndex: 0,
          totalCards: 0,
          state: SessionState.idle,
        ));

  Timer? _timer;
  List<Bit> _bits = [];
  SessionConfig? _config;

  void startSession(List<Bit> bits, [SessionConfig? config]) {
    if (bits.isEmpty) return;

    _config = config;
    // AC-10: xáo trộn thứ tự thẻ mỗi buổi (Doman tr.51).
    _bits = bits.toList()..shuffle();

    if (_config != null && _config!.maxCards < _bits.length) {
      _bits = _bits.sublist(0, _config!.maxCards);
    }

    state = SessionProgress(
      currentIndex: 0,
      totalCards: _bits.length,
      currentBit: _bits[0],
      state: SessionState.running,
    );
    _speakCurrent();
    _scheduleNext();
  }

  /// AC-12: audio đồng thời với thẻ xuất hiện (fire-and-forget, ≤50ms).
  /// TTS là fallback theo AC-28 — ghi âm giọng cha/mẹ sẽ làm sau (P2).
  void _speakCurrent() {
    if (_config?.withAudio != true) return;
    final bit = state.currentBit;
    if (bit != null) {
      TtsService.speak(bit.nameVi);
    }
  }

  /// PRD 4.3 — Hands-Free Mode: [⏸ Tạm dừng] là điều khiển DUY NHẤT
  /// (không Skip, không Replay).
  void pause() {
    if (state.state != SessionState.running) return;
    _timer?.cancel();
    TtsService.stop();
    state = SessionProgress(
      currentIndex: state.currentIndex,
      totalCards: state.totalCards,
      currentBit: state.currentBit,
      state: SessionState.paused,
    );
  }

  void resume() {
    if (state.state != SessionState.paused) return;
    state = SessionProgress(
      currentIndex: state.currentIndex,
      totalCards: state.totalCards,
      currentBit: state.currentBit,
      state: SessionState.running,
    );
    _speakCurrent();
    _scheduleNext();
  }

  /// PRD 4.3 — Hands-Free Mode: [⏸ Tạm dừng] là điều khiển DUY NHẤT
  /// (không Skip, không Replay).
  void pause() {
    if (state.state != SessionState.running) return;
    _timer?.cancel();
    state = SessionProgress(
      currentIndex: state.currentIndex,
      totalCards: state.totalCards,
      currentBit: state.currentBit,
      state: SessionState.paused,
    );
  }

  void resume() {
    if (state.state != SessionState.paused) return;
    state = SessionProgress(
      currentIndex: state.currentIndex,
      totalCards: state.totalCards,
      currentBit: state.currentBit,
      state: SessionState.running,
    );
    _scheduleNext();
  }

  void _scheduleNext() {
    _timer?.cancel();
    final speed = _config?.speedMs ?? DomanConstants.defaultCardDisplayMs;
    _timer = Timer(Duration(milliseconds: speed), () {
      _advance();
    });
  }

  void _advance() async {
    TtsService.stop();
    final currentBit = state.currentBit;
    final config = _config;

    if (currentBit != null && config != null) {
      final progressRepo = _ref.read(progressRepositoryProvider);
      await progressRepo.recordView(config.childProfileId, currentBit.id);
    }
    final nextIndex = state.currentIndex + 1;

    if (nextIndex >= state.totalCards) {
      if (_config != null) {
        final profileRepo = _ref.read(profileRepositoryProvider);
        await profileRepo.updateStreak(_config!.childProfileId);
      }

      state = SessionProgress(
        currentIndex: state.totalCards,
        totalCards: state.totalCards,
        currentBit: null,
        state: SessionState.completed,
      );
      TtsService.stop();
      return;
    }

    state = SessionProgress(
      currentIndex: nextIndex,
      totalCards: state.totalCards,
      currentBit: _bits[nextIndex],
      state: SessionState.running,
    );
    _speakCurrent();
    _scheduleNext();
  }

  @override
  void dispose() {
    _timer?.cancel();
    TtsService.stop();
    super.dispose();
  }
}

final sessionEngineProvider =
    StateNotifierProvider<SessionEngine, SessionProgress>(
        (ref) => SessionEngine(ref));
