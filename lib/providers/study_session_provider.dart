import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../services/sensor_service.dart';

enum SessionState { idle, waitingToStart, studying, distracted }

class StudySessionState {
  final SessionState state;
  final Duration elapsed;
  final Duration totalFocusedTime;
  final int distractionCount;

  const StudySessionState({
    this.state = SessionState.idle,
    this.elapsed = Duration.zero,
    this.totalFocusedTime = Duration.zero,
    this.distractionCount = 0,
  });

  StudySessionState copyWith({
    SessionState? state,
    Duration? elapsed,
    Duration? totalFocusedTime,
    int? distractionCount,
  }) {
    return StudySessionState(
      state: state ?? this.state,
      elapsed: elapsed ?? this.elapsed,
      totalFocusedTime: totalFocusedTime ?? this.totalFocusedTime,
      distractionCount: distractionCount ?? this.distractionCount,
    );
  }
}

class StudySessionNotifier extends Notifier<StudySessionState> {
  Timer? _timer;
  late SensorService _sensorService;

  @override
  StudySessionState build() {
    _sensorService = ref.watch(sensorServiceProvider);
    
    ref.onDispose(() {
      _stopTimer();
      _sensorService.stopListening();
    });

    return const StudySessionState();
  }

  void startPreparation() {
    _sensorService.startListening(_onSensorStateChanged);
    WakelockPlus.enable(); // Keep screen awake
    state = state.copyWith(state: SessionState.waitingToStart);
  }

  void _onSensorStateChanged(bool isReadyToStudy) {
    if (state.state == SessionState.waitingToStart && isReadyToStudy) {
      // User placed phone down, start studying
      state = state.copyWith(state: SessionState.studying);
      _startTimer();
    } else if (state.state == SessionState.studying && !isReadyToStudy) {
      // User was studying but picked up the phone
      _stopTimer();
      state = state.copyWith(
        state: SessionState.distracted,
        distractionCount: state.distractionCount + 1,
      );
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      state = state.copyWith(
        elapsed: state.elapsed + const Duration(seconds: 1),
        totalFocusedTime: state.totalFocusedTime + const Duration(seconds: 1),
      );
    });
  }

  void _stopTimer() {
    _timer?.cancel();
  }

  void stopSession() {
    _stopTimer();
    _sensorService.stopListening();
    WakelockPlus.disable();
    state = state.copyWith(state: SessionState.idle, elapsed: Duration.zero);
  }

  void resumeFromDistraction() {
    state = state.copyWith(state: SessionState.waitingToStart);
  }


}

final studySessionProvider = NotifierProvider<StudySessionNotifier, StudySessionState>(() {
  return StudySessionNotifier();
});
