import '../../../../core/typedefs.dart';
import '../../../../core/utils/repository_guard.dart';
import '../../domain/entities/child.dart';
import '../../domain/repositories/children_repository.dart';
import '../datasources/children_remote_datasource.dart';
import '../models/child_model.dart';

class ChildrenRepositoryImpl with RepositoryGuard implements ChildrenRepository {
  ChildrenRepositoryImpl(this._remote);

  final ChildrenRemoteDataSource _remote;

  @override
  ResultFuture<List<Child>> getChildren() =>
      // .cast so the list's runtime element type is Child (not ChildModel);
      // otherwise `firstWhere(orElse: () => children.first)` in the screens
      // fails a covariance check at runtime.
      guard(() async => (await _remote.getChildren()).cast<Child>());

  @override
  ResultFuture<Child> getChild(String id) =>
      guard(() async => await _remote.getChild(id));

  @override
  ResultFuture<Child> createChild(ChildDraft draft) => guard(
        () async => _remote.createChild(
          // A cor vai junto: ela é escolhida no mesmo formulário que o nome, e
          // mandá-la só no editar fazia a escolha do cadastro ser perdida.
          ChildModel.draftToJson(
            name: draft.name,
            birthDate: draft.birthDate,
            avatarColorHex: draft.avatarColorHex,
          ),
        ),
      );

  @override
  ResultFuture<Child> updateChild(String id, ChildDraft draft) => guard(
        () async => _remote.updateChild(
          id,
          ChildModel.draftToJson(
            name: draft.name,
            birthDate: draft.birthDate,
            avatarColorHex: draft.avatarColorHex,
          ),
        ),
      );

  @override
  ResultVoid deleteChild(String id) =>
      guardVoid(() => _remote.deleteChild(id));
}
