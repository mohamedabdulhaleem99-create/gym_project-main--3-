import 'exercise.dart';

// A named workout plan containing the exercises shown on a workout day.
class WorkoutDay {
  final String title;
  final String subtitle;
  final List<Exercise> exercises;

  WorkoutDay({
    required this.title,
    required this.subtitle,
    required this.exercises,
  });
}
