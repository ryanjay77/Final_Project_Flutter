/// Authenticated user domain entity.
class AppUser {
  final String uid;
  final String email;
  final String displayName;

  const AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
  });

  String get effectiveName =>
      displayName.trim().isNotEmpty ? displayName.trim() : email.split('@').first;
}
