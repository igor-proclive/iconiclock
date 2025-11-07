// In a new file, e.g., lib/models/alarm.dart
class Alarm {
  String time;
  bool isEnabled;

  Alarm({required this.time, this.isEnabled = true});

  // Methods to convert to and from JSON for shared_preferences
  factory Alarm.fromJson(Map<String, dynamic> json) {
    return Alarm(
      time: json['time'] as String,
      isEnabled: json['isEnabled'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'time': time,
      'isEnabled': isEnabled,
    };
  }
}
