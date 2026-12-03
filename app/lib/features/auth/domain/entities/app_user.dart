/// The authenticated responsible (parent/guardian).
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
  });

  final String id;
  final String name;
  final String email;

  /// Best available label: the name, else the email's local part, else a
  /// generic fallback. (The login API returns no name; the profile endpoint
  /// that would provide it is still pending.)
  String get displayName {
    if (name.trim().isNotEmpty) return name.trim();
    if (email.contains('@')) return email.split('@').first;
    return 'Responsável';
  }

  AppUser copyWith({String? name, String? email}) => AppUser(
        id: id,
        name: name ?? this.name,
        email: email ?? this.email,
      );
}
