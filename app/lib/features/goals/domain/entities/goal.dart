enum GoalStatus {
  /// In progress.
  active,

  /// Reached 100% but not yet redeemed.
  completed,

  /// Redeemed — value withdrawn from the child's balance.
  redeemed,
}

/// A savings goal for a child. Money in centavos.
class Goal {
  const Goal({
    required this.id,
    required this.childId,
    required this.title,
    required this.emoji,
    required this.currentCents,
    required this.targetCents,
    required this.status,
  });

  final String id;
  final String childId;
  final String title;
  final String emoji;
  final int currentCents;
  final int targetCents;
  final GoalStatus status;

  double get progress =>
      targetCents <= 0 ? 0 : (currentCents / targetCents).clamp(0.0, 1.0);

  int get remainingCents =>
      (targetCents - currentCents) < 0 ? 0 : targetCents - currentCents;

  bool get isComplete =>
      status == GoalStatus.completed || progress >= 1.0 || status == GoalStatus.redeemed;

  bool get isRedeemed => status == GoalStatus.redeemed;
}
