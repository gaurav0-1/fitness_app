class SleepData {
  final String id;
  final DateTime date;
  final double sleepHours;
  final int sleepQuality; // 1-10 scale
  final int bedTimeHour; // 0-23
  final int wakeTimeHour; // 0-23
  final int deepSleepMinutes;
  final int remSleepMinutes;
  final int lightSleepMinutes;
  final String notes;

  SleepData({
    required this.id,
    required this.date,
    required this.sleepHours,
    required this.sleepQuality,
    required this.bedTimeHour,
    required this.wakeTimeHour,
    required this.deepSleepMinutes,
    required this.remSleepMinutes,
    required this.lightSleepMinutes,
    this.notes = '',
  }) : assert(id.isNotEmpty, 'ID cannot be empty'),
       assert(sleepHours >= 0 && sleepHours <= 24, 'Sleep hours must be between 0 and 24'),
       assert(sleepQuality >= 1 && sleepQuality <= 10, 'Sleep quality must be between 1 and 10'),
       assert(bedTimeHour >= 0 && bedTimeHour <= 23, 'Bed time hour must be between 0 and 23'),
       assert(wakeTimeHour >= 0 && wakeTimeHour <= 23, 'Wake time hour must be between 0 and 23'),
       assert(deepSleepMinutes >= 0, 'Deep sleep minutes cannot be negative'),
       assert(remSleepMinutes >= 0, 'REM sleep minutes cannot be negative'),
       assert(lightSleepMinutes >= 0, 'Light sleep minutes cannot be negative');

  factory SleepData.fromJson(Map<String, dynamic> json) {
    try {
      return SleepData(
        id: json['id']?.toString() ?? '',
        date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
        sleepHours: (json['sleepHours'] is double) 
            ? json['sleepHours'] 
            : double.tryParse(json['sleepHours']?.toString() ?? '7.0') ?? 7.0,
        sleepQuality: (json['sleepQuality'] is int) 
            ? json['sleepQuality'] 
            : int.tryParse(json['sleepQuality']?.toString() ?? '7') ?? 7,
        bedTimeHour: (json['bedTimeHour'] is int) 
            ? json['bedTimeHour'] 
            : int.tryParse(json['bedTimeHour']?.toString() ?? '22') ?? 22,
        wakeTimeHour: (json['wakeTimeHour'] is int) 
            ? json['wakeTimeHour'] 
            : int.tryParse(json['wakeTimeHour']?.toString() ?? '6') ?? 6,
        deepSleepMinutes: (json['deepSleepMinutes'] is int) 
            ? json['deepSleepMinutes'] 
            : int.tryParse(json['deepSleepMinutes']?.toString() ?? '90') ?? 90,
        remSleepMinutes: (json['remSleepMinutes'] is int) 
            ? json['remSleepMinutes'] 
            : int.tryParse(json['remSleepMinutes']?.toString() ?? '90') ?? 90,
        lightSleepMinutes: (json['lightSleepMinutes'] is int) 
            ? json['lightSleepMinutes'] 
            : int.tryParse(json['lightSleepMinutes']?.toString() ?? '240') ?? 240,
        notes: json['notes']?.toString() ?? '',
      );
    } catch (e) {
      print('SleepData.fromJson: Error parsing sleep data JSON: $e');
      print('SleepData.fromJson: JSON data: $json');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'sleepHours': sleepHours,
      'sleepQuality': sleepQuality,
      'bedTimeHour': bedTimeHour,
      'wakeTimeHour': wakeTimeHour,
      'deepSleepMinutes': deepSleepMinutes,
      'remSleepMinutes': remSleepMinutes,
      'lightSleepMinutes': lightSleepMinutes,
      'notes': notes,
    };
  }

  // Calculate sleep efficiency (actual sleep time / time in bed)
  double get sleepEfficiency {
    final timeInBed = _calculateTimeInBed();
    if (timeInBed == 0) return 0.0;
    return (sleepHours / timeInBed).clamp(0.0, 1.0);
  }

  // Calculate time in bed based on bed time and wake time
  double _calculateTimeInBed() {
    int bedTime = bedTimeHour;
    int wakeTime = wakeTimeHour;
    
    // Handle overnight sleep (bed time after midnight)
    if (bedTime > wakeTime) {
      return (24 - bedTime + wakeTime).toDouble();
    } else {
      return (wakeTime - bedTime).toDouble();
    }
  }

  // Get sleep quality description
  String get sleepQualityDescription {
    if (sleepQuality >= 9) return 'Excellent';
    if (sleepQuality >= 7) return 'Good';
    if (sleepQuality >= 5) return 'Fair';
    if (sleepQuality >= 3) return 'Poor';
    return 'Very Poor';
  }

  // Get sleep quality color
  String get sleepQualityColor {
    if (sleepQuality >= 9) return 'green';
    if (sleepQuality >= 7) return 'blue';
    if (sleepQuality >= 5) return 'orange';
    if (sleepQuality >= 3) return 'red';
    return 'darkred';
  }
}

