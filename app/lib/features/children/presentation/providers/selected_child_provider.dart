import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The child currently selected in the Tasks / Goals tabs. Null means
/// "resolve to the first child" — screens fall back to the first loaded child.
final selectedChildIdProvider = StateProvider<String?>((ref) => null);
