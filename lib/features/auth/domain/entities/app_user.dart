class AppUser {
  final String id;
  final String fullName;
  final String email;
  final String role;
  final String department;
  final String position;

  const AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    required this.department,
    required this.position,
  });
}