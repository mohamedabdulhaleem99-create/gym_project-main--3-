import 'package:flutter_test/flutter_test.dart';
import 'package:gym_project/models/workout_session.dart';

void main() {
  group('WorkoutSetResult', () {
    test('calculates volume for a completed set with entered values', () {
      const set = WorkoutSetResult(
        setNumber: 1,
        weight: 40,
        reps: 8,
        isCompleted: true,
      );

      expect(set.volumeKg, 320);
    });

    test('does not count incomplete or missing set values as volume', () {
      const incomplete = WorkoutSetResult(
        setNumber: 1,
        weight: 40,
        reps: 8,
        isCompleted: false,
      );
      const missingWeight = WorkoutSetResult(
        setNumber: 2,
        weight: null,
        reps: 8,
        isCompleted: true,
      );
      const missingReps = WorkoutSetResult(
        setNumber: 3,
        weight: 40,
        reps: null,
        isCompleted: true,
      );

      expect(incomplete.volumeKg, 0);
      expect(missingWeight.volumeKg, 0);
      expect(missingReps.volumeKg, 0);
    });
  });

  test('aggregates only completed set volume in a workout session', () {
    final session = WorkoutSession(
      workoutName: 'Upper A',
      completedAt: DateTime(2026, 12, 13),
      duration: const Duration(minutes: 35),
      exerciseResults: [
        WorkoutExerciseResult(
          exerciseName: 'Bench Press',
          sets: const [
            WorkoutSetResult(
              setNumber: 1,
              weight: 50,
              reps: 10,
              isCompleted: true,
            ),
            WorkoutSetResult(
              setNumber: 2,
              weight: 50,
              reps: 8,
              isCompleted: false,
            ),
          ],
        ),
      ],
    );

    expect(session.totalVolumeKg, 500);
    expect(session.completedSets, 1);
    expect(session.totalSets, 2);
    expect(session.completedExercises, 0);
  });
}
