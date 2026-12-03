import '../../../../core/typedefs.dart';
import '../../domain/entities/app_user.dart';

/// JSON mapping for [AppUser]. Accepts both English and pt-BR field names so
/// it tolerates small backend contract differences.
class AppUserModel extends AppUser {
  const AppUserModel({
    required super.id,
    required super.name,
    required super.email,
  });

  factory AppUserModel.fromJson(DataMap json) {
    return AppUserModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      name: (json['name'] ?? json['nome'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
    );
  }

  DataMap toJson() => {'id': id, 'name': name, 'email': email};
}
