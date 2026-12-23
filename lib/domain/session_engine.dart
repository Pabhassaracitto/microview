import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:microview/core/constants/doman_constants.dart';
import 'package:microview/core/providers/repository_providers.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/data/models/session_config.dart';
import 'package:microview/domain/audio_service.dart';
import 'package:microview/domain/tts_service.dart';

enum SessionState { idle, preparing, running, paused, completed }

class SessionProgress {
  final int currentIndex;
  final int totalCards;
  final Bit? currentBit;
  final SessionState state;
  final bool interrupted;

  const SessionProgress({
    required this.currentIndex,
    required this.totalCards,
    this.currentBit,
    required this.state,
    this.interrupted = false,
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

  /// Danh sách bits của session hiện tại — cho màn hình preload ảnh (web).
  List<Bit> get sessionBits => List.unmodifiable(_bits);

  void startSession(List<Bit> bits, [SessionConfig? config]) {
    if (bits.isEmpty) return;

    _timer?.cancel();
    _config = config;
    // AC-10: xáo trộn thứ tự thẻ mỗi buổi (Doman tr.51).
    _bits = bits.toList()..shuffle();

    if (_config != null && _config!.maxCards < _bits.length) {
      _bits = _bits.sublist(0, _config!.maxCards);
    }

    // Trạng thái `preparing`: màn session tải sẵn (precache) toàn bộ ảnh
    // TRƯỚC khi bấm giờ — trên web ảnh tải qua mạng, nếu chạy 800ms/thẻ
    // ngay thì ảnh chưa kịp hiện (bug user báo). Xong preload → startPlayback().
    state = SessionProgress(
      currentIndex: 0,
      totalCards: _bits.length,
      currentBit: _bits[0],
      state: SessionState.preparing,
    );
  }

  /// Bắt đầu auto-play sau khi ảnh đã tải xong (gọi từ SessionScreen).
  void startPlayback() {
    if (state.state != SessionState.preparing) return;
    state = SessionProgress(
      currentIndex: state.currentIndex,
      totalCards: state.totalCards,
      currentBit: state.currentBit,
      state: SessionState.running,
    );
    _speakCurrent();
    _scheduleNext();
  }

  /// AC-12: audio đồng thời với thẻ xuất hiện (fire-and-forget, ≤50ms).
  /// Ưu tiên audio ghi sẵn (AC-28 — assets/audio/bits/{id}.mp3), không có
  /// → TTS fallback (Web Speech API trên web / flutter_tts trên native).
  void _speakCurrent() {
    if (_config?.withAudio != true) return;
    final bit = state.currentBit;
    if (bit == null) return;
    AudioService.playBit(bit.id, bit.audioPathVi, bit.nameVi);
  }

  /// PRD 4.3 — Hands-Free Mode: [⏸ Tạm dừng] là điều khiển DUY NHẤT
  /// (không Skip, không Replay).
  /// [interrupted] = true khi hệ thống tự tạm dừng do cuộc gọi / app khác giành
  /// foreground (AC-46): timer + audio dừng ngay, KHÔNG tính lượt xem dở dang.
  void pause({bool interrupted = false}) {
    if (state.state != SessionState.running) return;
    stopMediaAndTimer();
    state = SessionProgress(
      currentIndex: state.currentIndex,
      totalCards: state.totalCards,
      currentBit: state.currentBit,
      state: SessionState.paused,
      interrupted: interrupted,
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

  /// AC-46: Tiếp tục sau khi phiên bị ngắt (cuộc gọi / chuyển app) — nhảy sang
  /// Bit tiếp theo, không lặp lại và không tính lượt xem cho bit đang dở.
  Future<void> resumeFromNextBit() async {
    if (state.state != SessionState.paused) return;
    final nextIndex = state.currentIndex + 1;

    if (nextIndex >= state.totalCards) {
      if (_config != null) {
        final profileRepo = _ref.read(profileRepositoryProvider);
        await profileRepo.updateStreak(_config!.childProfileId);
        if (!mounted || state.state != SessionState.paused) return;
      }

      state = SessionProgress(
        currentIndex: state.totalCards,
        totalCards: state.totalCards,
        currentBit: null,
        state: SessionState.completed,
      );
      stopMediaAndTimer();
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

  void _scheduleNext() {
    _timer?.cancel();
    final speed = _config?.speedMs ?? DomanConstants.defaultCardDisplayMs;
    _timer = Timer(Duration(milliseconds: speed), () {
      _advance();
    });
  }

  void _advance() async {
    TtsService.stop();
    AudioService.stop();
    final currentBit = state.currentBit;
    final config = _config;

    if (currentBit != null && config != null) {
      final progressRepo = _ref.read(progressRepositoryProvider);
      await progressRepo.recordView(config.childProfileId, currentBit.id);
      if (!mounted || state.state != SessionState.running) return;
    }
    final nextIndex = state.currentIndex + 1;

    if (nextIndex >= state.totalCards) {
      if (_config != null) {
        final profileRepo = _ref.read(profileRepositoryProvider);
        await profileRepo.updateStreak(_config!.childProfileId);
        if (!mounted || state.state != SessionState.running) return;
      }

      state = SessionProgress(
        currentIndex: state.totalCards,
        totalCards: state.totalCards,
        currentBit: null,
        state: SessionState.completed,
      );
      TtsService.stop();
      AudioService.stop();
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

  /// Dừng timer và audio ngay lập tức mà không mutate provider state
  /// (an toàn khi gọi từ Widget.dispose trong BuildOwner.finalizeTree).
  void stopMediaAndTimer() {
    _timer?.cancel();
    _timer = null;
    TtsService.stop();
    AudioService.stop();
  }

  @override
  void dispose() {
    stopMediaAndTimer();
    super.dispose();
  }

  /// P1-10 (AC-46 tinh thần): dừng hẳn session khi user thoát giữa chừng —
  /// hủy timer + audio; view/dữ liệu đã ghi vẫn giữ. Trả engine về idle.
  ///
  /// Quyết cổng theo phát hiện TEST-004 (BUG #3): giữ `_bits` — `sessionBits`
  /// chỉ dùng preload cho session đang chạy và `startSession` luôn gán lại,
  /// nên về `idle` + hủy timer là đủ theo pack.
  void cancel() {
    stopMediaAndTimer();
    state = const SessionProgress(
      currentIndex: 0,
      totalCards: 0,
      currentBit: null,
      state: SessionState.idle,
    );
  }
}

final sessionEngineProvider =
    StateNotifierProvider<SessionEngine, SessionProgress>(
        (ref) => SessionEngine(ref));
