import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/study_session_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionState = ref.watch(studySessionProvider);
    final notifier = ref.read(studySessionProvider.notifier);

    // Provide haptic feedback when distracted
    if (sessionState.state == SessionState.distracted) {
      HapticFeedback.vibrate();
    }

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        child: _buildBody(context, sessionState, notifier),
      ),
    );
  }

  Widget _buildBody(
      BuildContext context, StudySessionState state, StudySessionNotifier notifier) {
    switch (state.state) {
      case SessionState.idle:
        return _buildIdle(context, state, notifier);
      case SessionState.waitingToStart:
        return _buildWaiting(context);
      case SessionState.studying:
        return _buildStudying(context, state);
      case SessionState.distracted:
        return _buildDistracted(context, notifier);
    }
  }

  Widget _buildIdle(
      BuildContext context, StudySessionState state, StudySessionNotifier notifier) {
    return Center(
      key: const ValueKey('idle'),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.psychology, size: 100, color: Colors.deepPurple),
            const SizedBox(height: 24),
            Text(
              'Focus Time',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Total Focus Today: ${_formatDuration(state.totalFocusedTime)}\n'
              'Distractions: ${state.distractionCount}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 48),
            FilledButton.icon(
              icon: const Icon(Icons.play_arrow),
              label: const Text('Start Study Session', style: TextStyle(fontSize: 18)),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
              onPressed: () {
                notifier.startPreparation();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWaiting(BuildContext context) {
    return Container(
      key: const ValueKey('waiting'),
      width: double.infinity,
      color: Colors.amber.shade100,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.screen_rotation, size: 80, color: Colors.amber),
          const SizedBox(height: 24),
          Text(
            'Ready when you are!',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          const Text(
            'Place your phone face down\non the table to begin.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18),
          ),
        ],
      ),
    );
  }

  Widget _buildStudying(BuildContext context, StudySessionState state) {
    // A dark screen so that it saves battery and is less distracting
    return Container(
      key: const ValueKey('studying'),
      width: double.infinity,
      color: Colors.black, // true black for AMOLED
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.lock_clock, size: 60, color: Colors.white24),
          const SizedBox(height: 20),
          Text(
            _formatDuration(state.elapsed),
            style: const TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.w300,
              color: Colors.white54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDistracted(BuildContext context, StudySessionNotifier notifier) {
    return Container(
      key: const ValueKey('distracted'),
      width: double.infinity,
      color: Colors.red.shade100,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.warning_amber_rounded, size: 100, color: Colors.red),
            const SizedBox(height: 24),
            Text(
              'Distraction Detected!',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Colors.red.shade900,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            const Text(
              'You picked up the phone. Keep it face down to stay focused!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 48),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                OutlinedButton(
                  onPressed: () {
                    notifier.stopSession();
                  },
                  child: const Text('End Session'),
                ),
                FilledButton(
                  onPressed: () {
                    notifier.resumeFromDistraction();
                  },
                  child: const Text('Resume Focus'),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "${twoDigits(duration.inHours)}:$twoDigitMinutes:$twoDigitSeconds";
  }
}
