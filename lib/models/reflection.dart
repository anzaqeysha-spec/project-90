/// The user's nightly check-in. Scores are 1..5.
class Reflection {
  final int energy;
  final int mood;
  final int motivation;
  final String challenge;

  const Reflection({
    this.energy = 3,
    this.mood = 3,
    this.motivation = 3,
    this.challenge = '',
  });

  bool get isEmpty => challenge.isEmpty && energy == 0 && mood == 0 && motivation == 0;
  double get average => (energy + mood + motivation) / 3.0;

  Reflection copyWith({int? energy, int? mood, int? motivation, String? challenge}) => Reflection(
        energy: energy ?? this.energy,
        mood: mood ?? this.mood,
        motivation: motivation ?? this.motivation,
        challenge: challenge ?? this.challenge,
      );

  Map<String, dynamic> toMap() => {
        'energy': energy,
        'mood': mood,
        'motivation': motivation,
        'challenge': challenge,
      };

  factory Reflection.fromMap(Map map) => Reflection(
        energy: (map['energy'] as num?)?.toInt() ?? 3,
        mood: (map['mood'] as num?)?.toInt() ?? 3,
        motivation: (map['motivation'] as num?)?.toInt() ?? 3,
        challenge: map['challenge'] as String? ?? '',
      );
}
