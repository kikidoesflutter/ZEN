import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
//import 'package:circular_countdown_timer/circular_countdown_timer.dart';
import '../providers/timer_provider.dart';

class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Focus Timer'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _showTimerSettings,
          ),
        ],
      ),
      body: Consumer<TimerProvider>(
        builder: (context, timerProvider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildTimerTypeSelector(timerProvider),
                const SizedBox(height: 32),
                _buildTimerDisplay(timerProvider),
                const SizedBox(height: 32),
                _buildTimerControls(timerProvider),
                const SizedBox(height: 32),
                _buildSessionStats(timerProvider),
                const SizedBox(height: 24),
                _buildTodayStats(timerProvider),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimerTypeSelector(TimerProvider timerProvider) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: TimerType.values.map((type) {
          final isSelected = timerProvider.currentType == type;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                if (!timerProvider.isRunning) {
                  switch (type) {
                    case TimerType.work:
                      timerProvider.switchToWork();
                      break;
                    case TimerType.shortBreak:
                      timerProvider.switchToShortBreak();
                      break;
                    case TimerType.longBreak:
                      timerProvider.switchToLongBreak();
                      break;
                  }
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected 
                      ? type.color.withOpacity(0.2)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: isSelected 
                      ? Border.all(color: type.color, width: 2)
                      : null,
                ),
                child: Text(
                  type.displayName,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? type.color : null,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTimerDisplay(TimerProvider timerProvider) {
    return Container(
      width: 280,
      height: 280,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: timerProvider.progress,
            strokeWidth: 8,
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(
              timerProvider.currentType.color,
            ),
          ),
          Container(
            width: 240,
            height: 240,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Theme.of(context).colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  timerProvider.formattedTime,
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: timerProvider.currentType.color,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  timerProvider.currentType.displayName,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                if (timerProvider.isRunning) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: timerProvider.currentType.color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Running',
                      style: TextStyle(
                        color: timerProvider.currentType.color,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimerControls(TimerProvider timerProvider) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        if (timerProvider.isRunning) ...[
          _buildControlButton(
            icon: Icons.pause,
            label: 'Pause',
            color: Colors.orange,
            onPressed: timerProvider.pauseTimer,
          ),
          _buildControlButton(
            icon: Icons.stop,
            label: 'Stop',
            color: Colors.red,
            onPressed: timerProvider.stopTimer,
          ),
        ] else ...[
          _buildControlButton(
            icon: timerProvider.isPaused ? Icons.play_arrow : Icons.play_arrow,
            label: timerProvider.isPaused ? 'Resume' : 'Start',
            color: Colors.green,
            onPressed: timerProvider.startTimer,
          ),
          if (timerProvider.isPaused)
            _buildControlButton(
              icon: Icons.stop,
              label: 'Stop',
              color: Colors.red,
              onPressed: timerProvider.stopTimer,
            ),
        ],
        _buildControlButton(
          icon: Icons.refresh,
          label: 'Reset',
          color: Colors.grey,
          onPressed: timerProvider.resetSession,
        ),
      ],
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Column(
      children: [
        ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            shape: const CircleBorder(),
            padding: const EdgeInsets.all(20),
          ),
          child: Icon(icon, size: 28),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildSessionStats(TimerProvider timerProvider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Current Session',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'Completed',
                    '${timerProvider.completedPomodoros}',
                    Icons.check_circle,
                    Colors.green,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Focus Time',
                    timerProvider.todayFocusTime,
                    Icons.timer,
                    Colors.blue,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTodayStats(TimerProvider timerProvider) {
    final stats = timerProvider.getSessionStats();
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Today\'s Progress',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: (timerProvider.completedPomodoros / 8).clamp(0.0, 1.0),
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(
                Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${timerProvider.completedPomodoros}/8 Pomodoros completed',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'Total Sessions',
                    '${stats['completedPomodoros']}',
                    Icons.repeat,
                    Colors.purple,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Avg. Session',
                    '${(stats['averageSessionLength'] / 60).toStringAsFixed(0)}m',
                    Icons.trending_up,
                    Colors.orange,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  void _showTimerSettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Timer Settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.work),
              title: const Text('Work Duration'),
              subtitle: const Text('25 minutes'),
              trailing: const Icon(Icons.edit),
              onTap: () => _showCustomTimeDialog('Work', 25),
            ),
            ListTile(
              leading: const Icon(Icons.coffee),
              title: const Text('Short Break'),
              subtitle: const Text('5 minutes'),
              trailing: const Icon(Icons.edit),
              onTap: () => _showCustomTimeDialog('Short Break', 5),
            ),
            ListTile(
              leading: const Icon(Icons.free_breakfast),
              title: const Text('Long Break'),
              subtitle: const Text('15 minutes'),
              trailing: const Icon(Icons.edit),
              onTap: () => _showCustomTimeDialog('Long Break', 15),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showCustomTimeDialog(String type, int defaultMinutes) {
    final controller = TextEditingController(text: defaultMinutes.toString());
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Set $type Duration'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Minutes',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final minutes = int.tryParse(controller.text);
              if (minutes != null && minutes > 0) {
                context.read<TimerProvider>().setCustomTime(minutes);
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              }
            },
            child: const Text('Set'),
          ),
        ],
      ),
    );
  }
}
