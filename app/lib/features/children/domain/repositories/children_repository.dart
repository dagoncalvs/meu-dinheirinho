import '../../../../core/typedefs.dart';
import '../entities/child.dart';

/// Parameters for creating/updating a child.
class ChildDraft {
  const ChildDraft({
    required this.name,
    this.birthDate,
    this.avatarColorHex,
  });

  final String name;
  final DateTime? birthDate;
  final String? avatarColorHex;
}

abstract interface class ChildrenRepository {
  ResultFuture<List<Child>> getChildren();
  ResultFuture<Child> getChild(String id);
  ResultFuture<Child> createChild(ChildDraft draft);
  ResultFuture<Child> updateChild(String id, ChildDraft draft);
  ResultVoid deleteChild(String id);
}
