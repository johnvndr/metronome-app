class PracticeSession {
  final int? id;
  final DateTime date;
  final int durationSeconds;
  final int bpm;
  final String? instrument;
  final String? notes;

  PracticeSession({
    this.id,
    required this.date,
    required this.durationSeconds,
    required this.bpm,
    this.instrument,
    this.notes,
  });

  double get durationMinutes => durationSeconds / 60.0;
  double get durationHours => durationSeconds / 3600.0;

  Map<String, dynamic> toMap() => {
        'id': id,
        'date': date.toIso8601String(),
        'durationSeconds': durationSeconds,
        'bpm': bpm,
        'instrument': instrument,
        'notes': notes,
      };

  factory PracticeSession.fromMap(Map<String, dynamic> map) => PracticeSession(
        id: map['id'] as int?,
        date: DateTime.parse(map['date'] as String),
        durationSeconds: map['durationSeconds'] as int,
        bpm: map['bpm'] as int,
        instrument: map['instrument'] as String?,
        notes: map['notes'] as String?,
      );
}
