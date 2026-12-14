import 'package:flutter/material.dart';

import '../models/workout_session.dart';

class ProgressScreen extends StatelessWidget {
  final List<WorkoutSession> completedWorkouts;

  const ProgressScreen({super.key, required this.completedWorkouts});

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) return '${hours}h ${minutes}m';
    if (minutes > 0) return '${minutes}m ${seconds}s';
    return '${seconds}s';
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';
    return '${date.day} ${months[date.month - 1]} ${date.year} · '
        '$hour:$minute $period';
  }

  String _formatWeight(double? weight) {
    if (weight == null) return '—';
    return weight == weight.roundToDouble()
        ? weight.toStringAsFixed(0)
        : weight.toStringAsFixed(1);
  }

  Widget _statCard({
    required BuildContext context,
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 8),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey[400]
                      : Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _setResultTile(WorkoutSetResult set) {
    final value = set.weight == null && set.reps == null
        ? 'No weight/reps entered'
        : '${_formatWeight(set.weight)} kg × ${set.reps ?? '—'} reps';

    return ListTile(
      dense: true,
      leading: Icon(
        set.isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
        color: set.isCompleted ? Colors.green : Colors.grey,
      ),
      title: Text('Set ${set.setNumber}: $value'),
      subtitle: Text(set.isCompleted ? 'Completed' : 'Not completed'),
      trailing: set.volumeKg > 0
          ? Text(
              '${_formatWeight(set.volumeKg)} kg volume',
              style: const TextStyle(fontWeight: FontWeight.w600),
            )
          : null,
    );
  }

  Widget _workoutCard(BuildContext context, WorkoutSession workout) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final progress = workout.totalSets == 0
        ? 0.0
        : workout.completedSets / workout.totalSets;

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Column(
        children: [
          ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primary
                  .withValues(alpha: 0.15),
              child: Icon(
                Icons.fitness_center,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            title: Text(
              workout.workoutName,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(_formatDate(workout.completedAt)),
            trailing: Text(
              '${_formatWeight(workout.totalVolumeKg)} kg',
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${workout.completedSets}/${workout.totalSets} sets',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    Text(_formatDuration(workout.duration)),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress.clamp(0.0, 1.0),
                    minHeight: 7,
                    backgroundColor: isDark ? Colors.white12 : Colors.black12,
                  ),
                ),
              ],
            ),
          ),
          ExpansionTile(
            title: const Text('Previous weights and reps'),
            tilePadding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              for (final exercise in workout.exerciseResults)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListTile(
                      dense: true,
                      title: Text(
                        exercise.exerciseName,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    for (final set in exercise.sets) _setResultTile(set),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalSets = completedWorkouts.fold<int>(
      0,
      (total, workout) => total + workout.completedSets,
    );
    final totalVolume = completedWorkouts.fold<double>(
      0,
      (total, workout) => total + workout.totalVolumeKg,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Progress',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: completedWorkouts.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.insights,
                      size: 64,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Your progress starts here',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Finish a workout to see your history and statistics.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.grey[400]
                            : Colors.grey[600],
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'YOUR ACTIVITY',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Keep getting stronger.',
                  style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _statCard(
                      context: context,
                      icon: Icons.fitness_center,
                      label: 'Workouts',
                      value: '${completedWorkouts.length}',
                    ),
                    _statCard(
                      context: context,
                      icon: Icons.check_circle_outline,
                      label: 'Sets',
                      value: '$totalSets',
                    ),
                    _statCard(
                      context: context,
                      icon: Icons.scale_outlined,
                      label: 'Total kg',
                      value: _formatWeight(totalVolume),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text(
                  'Workout History',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                for (final workout in completedWorkouts)
                  _workoutCard(context, workout),
              ],
            ),
    );
  }
}
