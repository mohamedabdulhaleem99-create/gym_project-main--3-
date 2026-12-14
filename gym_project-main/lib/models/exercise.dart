import 'exercise_set.dart';

// Describes an exercise and the set records currently attached to it.
class Exercise {
  final String name;
  final String targetMuscle;
  final String imageUrl;
  final String instructions;
  final List<ExerciseSet> sets;

  Exercise({
    required this.name,
    required this.targetMuscle,
    required this.imageUrl,
    required this.instructions,
    required this.sets,
  });

  // Makes a workout copy with fresh default sets, so marking sets complete in
  // one workout does not modify the recommendation library's exercise.
  Exercise clone() {
    return Exercise(
      name: name,
      targetMuscle: targetMuscle,
      imageUrl: imageUrl,
      instructions: instructions,
      sets: [
        ExerciseSet(setNumber: 1, weight: null, reps: null),
        ExerciseSet(setNumber: 2, weight: null, reps: null),
        ExerciseSet(setNumber: 3, weight: null, reps: null),
      ],
    );
  }
}
