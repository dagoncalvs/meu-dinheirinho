/// A child managed by the responsible. Money fields are integer centavos.
class Child {
  const Child({
    required this.id,
    required this.name,
    required this.birthDate,
    required this.balanceCents,
    this.avatarColorHex,
    this.activeGoal,
  });

  final String id;
  final String name;
  final DateTime? birthDate;

  /// Derived balance from the backend ledger (never mutated locally).
  final int balanceCents;

  /// Optional custom avatar color as a hex string like "#2563EB".
  final String? avatarColorHex;

  /// A snapshot of the child's primary/active goal, when the API includes it
  /// in the child payload (used by the dashboard card).
  final ChildGoalSummary? activeGoal;

  /// Age in whole years derived from [birthDate], or null when unknown.
  int? get ageYears {
    final b = birthDate;
    if (b == null) return null;
    final now = DateTime.now();
    var age = now.year - b.year;
    if (now.month < b.month || (now.month == b.month && now.day < b.day)) {
      age--;
    }
    return age < 0 ? null : age;
  }
}

/// Lightweight goal snapshot embedded in a child summary.
class ChildGoalSummary {
  const ChildGoalSummary({
    required this.title,
    required this.emoji,
    required this.currentCents,
    required this.targetCents,
  });

  final String title;
  final String emoji;
  final int currentCents;
  final int targetCents;

  double get progress =>
      targetCents <= 0 ? 0 : (currentCents / targetCents).clamp(0.0, 1.0);
}
