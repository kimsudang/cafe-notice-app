enum Day { mon, tue, wed, thu, fri, sat, sun }

const List<Day> kAllDays = Day.values;

extension DayCode on Day {
  String get code => name;

  static Day fromCode(String code) =>
      Day.values.firstWhere((d) => d.name == code);
}

class Schedule {
  final String id;
  final String time; // "HH:mm"
  final String message;
  final List<Day> days;
  final bool enabled;

  const Schedule({
    required this.id,
    required this.time,
    required this.message,
    required this.days,
    required this.enabled,
  });

  factory Schedule.fromMap(Map<String, dynamic> map) {
    return Schedule(
      id: map['id'] as String,
      time: map['time'] as String,
      message: map['message'] as String,
      days: (map['days'] as List)
          .map((d) => DayCode.fromCode(d as String))
          .toList(),
      enabled: map['enabled'] as bool,
    );
  }

  Schedule copyWith({
    String? time,
    String? message,
    List<Day>? days,
    bool? enabled,
  }) {
    return Schedule(
      id: id,
      time: time ?? this.time,
      message: message ?? this.message,
      days: days ?? this.days,
      enabled: enabled ?? this.enabled,
    );
  }
}

class TTSSettings {
  final String voiceName;
  final double rate;
  final double volume;

  const TTSSettings({
    required this.voiceName,
    required this.rate,
    required this.volume,
  });

  TTSSettings copyWith({String? voiceName, double? rate, double? volume}) {
    return TTSSettings(
      voiceName: voiceName ?? this.voiceName,
      rate: rate ?? this.rate,
      volume: volume ?? this.volume,
    );
  }
}

class PresetItem {
  final String id;
  final String message;

  const PresetItem({required this.id, required this.message});
}
