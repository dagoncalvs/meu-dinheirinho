import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injector.dart';
import '../../domain/usecases/auth_usecases.dart';

/// Exposes one-shot auth usecases (fetched from get_it) to the presentation
/// layer. Screens keep their own transient loading state and call these.
final changePasswordUseCaseProvider =
    Provider<ChangePassword>((ref) => sl<ChangePassword>());
