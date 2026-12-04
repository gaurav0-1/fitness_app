class Exercise {
  final String name;
  final int sets;
  final int reps;

  Exercise({required this.name, required this.sets, required this.reps})
      : assert(name.isNotEmpty, 'Exercise name cannot be empty'),
        assert(sets > 0, 'Exercise sets must be positive'),
        assert(reps > 0, 'Exercise reps must be positive');

  factory Exercise.fromJson(Map<String, dynamic> json) {
    try {
      return Exercise(
        name: json['name']?.toString() ?? '',
        sets: (json['sets'] is int) ? json['sets'] : int.tryParse(json['sets']?.toString() ?? '0') ?? 0,
        reps: (json['reps'] is int) ? json['reps'] : int.tryParse(json['reps']?.toString() ?? '0') ?? 0,
      );
    } catch (e) {
      print('Exercise.fromJson: Error parsing exercise JSON: $e');
      print('Exercise.fromJson: JSON data: $json');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'sets': sets,
      'reps': reps,
    };
  }
}
