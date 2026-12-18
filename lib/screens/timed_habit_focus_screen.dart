import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_forge/models/habit.dart';
import 'package:habit_forge/providers/habit_provider.dart';
import 'package:habit_forge/utils/app_colors.dart';

class TimedHabitFocusScreen extends ConsumerStatefulWidget {
  final Habit habit;

  const TimedHabitFocusScreen({super.key, required this.habit});

  @override
  ConsumerState<TimedHabitFocusScreen> createState() =>
      _TimedHabitFocusScreenState();
}

class _TimedHabitFocusScreenState extends ConsumerState<TimedHabitFocusScreen> {
  late Timer _timer;
  late int _remainingSeconds;
  bool _isRunning = false;
  late final HabitNotifier habitNotifier;

  @override
  void initState() {
    super.initState();
    habitNotifier = ref.read(habitNotifierProvider.notifier);
    _remainingSeconds =
        (widget.habit.durationInMinutes! * 60) -
        widget.habit.currentProgress.toInt();
    _startTimer();
  }

  void _startTimer() {
    if (!_isRunning) {
      setState(() {
        _isRunning = true;
      });
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_remainingSeconds > 0) {
          setState(() {
            _remainingSeconds--;
          });
        } else {
          _timer.cancel();
          setState(() {
            _isRunning = false;
          });
          _markHabitAsDone();
        }
      });
    }
  }

  void _pauseTimer() {
    if (_isRunning) {
      _timer.cancel();
      setState(() {
        _isRunning = false;
      });
    }
  }

  void _toggleTimer() {
    if (_isRunning) {
      _pauseTimer();
    } else {
      _startTimer();
    }
  }

  void _markHabitAsDone() {
    habitNotifier.updateHabitProgress(
      widget.habit.id,
      (widget.habit.durationInMinutes! * 60).toDouble(),
    );
    // TODO: Play alarm sound
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _saveProgress() async {
    final elapsedSeconds =
        (widget.habit.durationInMinutes! * 60) - _remainingSeconds;
    await habitNotifier.updateHabitProgress(
      widget.habit.id,
      elapsedSeconds.toDouble(),
    );
  }

  void _saveProgressAndExit() async {
    _pauseTimer();
    await _saveProgress();
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  String _formatTime(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) async {
        if (didPop) {
          return;
        }
        _pauseTimer();
        await _saveProgress();
        if (mounted) {
          // ignore: use_build_context_synchronously
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.center,
              radius: 1.5,
              colors: [
                AppColors.darkBrown,
                Color(0xFF3E2723), // Darker brown
                AppColors.darkBrown,
              ],
              stops: [0.0, 0.6, 1.0],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                AppBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  leading: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: _saveProgressAndExit,
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: _toggleTimer,
                    behavior: HitTestBehavior.opaque,
                    child: SizedBox.expand(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _formatTime(_remainingSeconds),
                              style: const TextStyle(
                                fontSize: 80,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                            const SizedBox(height: 20),
                            Icon(
                              _isRunning
                                  ? Icons.pause_circle_filled
                                  : Icons.play_circle_filled,
                              color: Colors.white54,
                              size: 60,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
