import 'package:uuid/uuid.dart';
import 'time_signature.dart';
import 'subdivision.dart';

class Song {
  final String id;
  String name;
  double bpm;
  TimeSignature timeSignature;
  SubdivisionType subdivision;
  List<bool> accentPattern;
  int? bars; // null = infinite

  Song({
    String? id,
    required this.name,
    this.bpm = 120,
    this.timeSignature = const TimeSignature(),
    this.subdivision = SubdivisionType.none,
    List<bool>? accentPattern,
    this.bars,
  })  : id = id ?? const Uuid().v4(),
        accentPattern = accentPattern ??
            List.generate(
              4,
              (i) => i == 0, // first beat accented by default
            );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'bpm': bpm,
        'timeSignature': timeSignature.toMap(),
        'subdivision': subdivision.index,
        'accentPattern': accentPattern.map((e) => e ? 1 : 0).toList(),
        'bars': bars,
      };

  factory Song.fromMap(Map<String, dynamic> map) => Song(
        id: map['id'] as String,
        name: map['name'] as String,
        bpm: (map['bpm'] as num).toDouble(),
        timeSignature: TimeSignature.fromMap(
          map['timeSignature'] as Map<String, dynamic>,
        ),
        subdivision: SubdivisionType.values[map['subdivision'] as int],
        accentPattern:
            (map['accentPattern'] as List).map((e) => e == 1).toList(),
        bars: map['bars'] as int?,
      );
}

class Setlist {
  final String id;
  String name;
  List<Song> songs;

  Setlist({
    String? id,
    required this.name,
    List<Song>? songs,
  })  : id = id ?? const Uuid().v4(),
        songs = songs ?? [];

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'songs': songs.map((s) => s.toMap()).toList(),
      };

  factory Setlist.fromMap(Map<String, dynamic> map) => Setlist(
        id: map['id'] as String,
        name: map['name'] as String,
        songs: (map['songs'] as List)
            .map((s) => Song.fromMap(s as Map<String, dynamic>))
            .toList(),
      );
}
