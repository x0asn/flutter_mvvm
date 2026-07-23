import '../models/user.dart';
import '../services/user_service.dart';

class UserRepository {
  UserRepository({UserService? service}) : _service = service ?? UserService();

  final UserService _service;

  Future<List<User>> fetchUsers() async {
    final dtoList = await _service.fetchUsers();
    return dtoList.map(User.fromDto).toList();
  }
}
