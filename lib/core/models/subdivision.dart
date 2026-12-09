enum SubdivisionType {
  none, // just the beat
  eighth, // 2 per beat
  triplet, // 3 per beat
  sixteenth, // 4 per beat
  quintuplet, // 5 per beat
  sextuplet, // 6 per beat
}

extension SubdivisionTypeExtension on SubdivisionType {
  int get clicksPerBeat {
    switch (this) {
      case SubdivisionType.none:
        return 1;
      case SubdivisionType.eighth:
        return 2;
      case SubdivisionType.triplet:
        return 3;
      case SubdivisionType.sixteenth:
        return 4;
      case SubdivisionType.quintuplet:
        return 5;
      case SubdivisionType.sextuplet:
        return 6;
    }
  }

  String get displayName {
    switch (this) {
      case SubdivisionType.none:
        return 'Quarter';
      case SubdivisionType.eighth:
        return 'Eighth';
      case SubdivisionType.triplet:
        return 'Triplet';
      case SubdivisionType.sixteenth:
        return 'Sixteenth';
      case SubdivisionType.quintuplet:
        return 'Quintuplet';
      case SubdivisionType.sextuplet:
        return 'Sextuplet';
    }
  }

  String get symbol {
    switch (this) {
      case SubdivisionType.none:
        return '♩';
      case SubdivisionType.eighth:
        return '♪♪';
      case SubdivisionType.triplet:
        return '♪♪♪';
      case SubdivisionType.sixteenth:
        return '♬';
      case SubdivisionType.quintuplet:
        return '5';
      case SubdivisionType.sextuplet:
        return '6';
    }
  }
}
