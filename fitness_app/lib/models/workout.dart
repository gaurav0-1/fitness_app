import 'exercise.dart';

class Workout {
  final String muscle;
  final String name;
  final String desc;
  final List<Exercise> exercises;

  Workout({
    required this.muscle,
    required this.name,
    required this.desc,
    required this.exercises,
  }) : assert(muscle.isNotEmpty, 'Muscle group cannot be empty'),
       assert(name.isNotEmpty, 'Workout name cannot be empty'),
       assert(desc.isNotEmpty, 'Workout description cannot be empty'),
       assert(exercises.isNotEmpty, 'Workout must have at least one exercise');

  factory Workout.fromJson(Map<String, dynamic> json) {
    try {
      return Workout(
        muscle: json['muscle']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        desc: json['desc']?.toString() ?? '',
        exercises: (json['exercises'] as List?)
            ?.map((e) => Exercise.fromJson(e))
            .toList() ?? [],
      );
    } catch (e) {
      print('Workout.fromJson: Error parsing workout JSON: $e');
      print('Workout.fromJson: JSON data: $json');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'muscle': muscle,
      'name': name,
      'desc': desc,
      'exercises': exercises.map((e) => e.toJson()).toList(),
    };
  }
}