class TimeSignature {
  final int numerator; // beats per measure
  final int denominator; // note value (4 = quarter, 8 = eighth)

  const TimeSignature({
    this.numerator = 4,
    this.denominator = 4,
  });

  @override
  String toString() => '$numerator/$denominator';

  @override
  bool operator ==(Object other) =>
      other is TimeSignature &&
      other.numerator == numerator &&
      other.denominator == denominator;

  @override
  int get hashCode => numerator.hashCode ^ denominator.hashCode;

  Map<String, dynamic> toMap() => {
        'numerator': numerator,
        'denominator': denominator,
      };

  factory TimeSignature.fromMap(Map<String, dynamic> map) => TimeSignature(
        numerator: map['numerator'] as int,
        denominator: map['denominator'] as int,
      );

  static const List<TimeSignature> common = [
    TimeSignature(numerator: 2, denominator: 4),
    TimeSignature(numerator: 3, denominator: 4),
    TimeSignature(numerator: 4, denominator: 4),
    TimeSignature(numerator: 5, denominator: 4),
    TimeSignature(numerator: 6, denominator: 8),
    TimeSignature(numerator: 7, denominator: 8),
    TimeSignature(numerator: 9, denominator: 8),
    TimeSignature(numerator: 12, denominator: 8),
  ];
}
