import '../typedefs.dart';

/// Small helpers for tolerant JSON parsing across the (partly-inferred) API.
abstract final class JsonParse {
  /// First non-null value among [keys], or null.
  static Object? pick(DataMap json, List<String> keys) {
    for (final k in keys) {
      final v = json[k];
      if (v != null) return v;
    }
    return null;
  }

  static String str(DataMap json, List<String> keys, {String fallback = ''}) {
    final v = pick(json, keys);
    return v?.toString() ?? fallback;
  }

  /// Como [str], mas devolve null quando o campo não existe ou está vazio —
  /// para campos que o backend deixa nulo de propósito (explicação do quiz,
  /// categoria que ainda não tem taxonomia). Evita inventar um valor.
  static String? strOrNull(DataMap json, List<String> keys) {
    final v = pick(json, keys);
    if (v == null) return null;
    final s = v.toString().trim();
    return s.isEmpty ? null : s;
  }

  /// Reads an integer number of centavos. Accepts an int directly, or a
  /// numeric/decimal value which is interpreted as reais and converted.
  static int cents(DataMap json, List<String> keys, {int fallback = 0}) {
    final v = pick(json, keys);
    if (v == null) return fallback;
    if (v is int) return v;
    if (v is double) return (v * 100).round();
    final asInt = int.tryParse(v.toString());
    if (asInt != null) return asInt;
    final asDouble = double.tryParse(v.toString().replaceAll(',', '.'));
    if (asDouble != null) return (asDouble * 100).round();
    return fallback;
  }

  static int? intOrNull(DataMap json, List<String> keys) {
    final v = pick(json, keys);
    if (v == null) return null;
    if (v is int) return v;
    if (v is double) return v.round();
    return int.tryParse(v.toString());
  }

  static bool boolean(DataMap json, List<String> keys, {bool fallback = false}) {
    final v = pick(json, keys);
    if (v is bool) return v;
    if (v is String) return v.toLowerCase() == 'true' || v == '1';
    if (v is num) return v != 0;
    return fallback;
  }

  static DateTime? date(DataMap json, List<String> keys) {
    final v = pick(json, keys);
    if (v == null) return null;
    return DateTime.tryParse(v.toString());
  }

  /// Extracts a list of maps from a payload that may be a bare list or a
  /// wrapped object like `{ data: [...] }` / `{ items: [...] }`.
  static List<DataMap> list(Object? payload) {
    final raw = switch (payload) {
      List() => payload,
      DataMap() => (payload['data'] ??
          payload['items'] ??
          payload['results'] ??
          payload['content'] ??
          const []),
      _ => const [],
    };
    if (raw is! List) return const [];
    return raw.whereType<DataMap>().toList();
  }
}
