import '../../../../core/typedefs.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/child.dart';
import '../repositories/children_repository.dart';

class GetChildren implements UseCaseNoParams<List<Child>> {
  const GetChildren(this._repo);
  final ChildrenRepository _repo;

  @override
  ResultFuture<List<Child>> call() => _repo.getChildren();
}

class GetChild implements UseCase<Child, String> {
  const GetChild(this._repo);
  final ChildrenRepository _repo;

  @override
  ResultFuture<Child> call(String id) => _repo.getChild(id);
}

class CreateChild implements UseCase<Child, ChildDraft> {
  const CreateChild(this._repo);
  final ChildrenRepository _repo;

  @override
  ResultFuture<Child> call(ChildDraft params) => _repo.createChild(params);
}

class UpdateChildParams {
  const UpdateChildParams({required this.id, required this.draft});
  final String id;
  final ChildDraft draft;
}

class UpdateChild implements UseCase<Child, UpdateChildParams> {
  const UpdateChild(this._repo);
  final ChildrenRepository _repo;

  @override
  ResultFuture<Child> call(UpdateChildParams params) =>
      _repo.updateChild(params.id, params.draft);
}

class DeleteChild implements UseCase<void, String> {
  const DeleteChild(this._repo);
  final ChildrenRepository _repo;

  @override
  ResultVoid call(String id) => _repo.deleteChild(id);
}
