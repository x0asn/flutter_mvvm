import '../dtos/user_dto.dart';

class User {
  const User({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
  });

  final String id;
  final String fullName;
  final String email;
  final String role;

  factory User.fromDto(UserDto dto) {
    return User(
      id: dto.id,
      fullName: dto.fullName,
      email: dto.email,
      role: dto.role,
    );
  }
}
