import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_mvvm/models/user.dart';
import 'package:flutter_mvvm/repositories/user_repository.dart';
import 'package:flutter_mvvm/viewmodels/user_directory_viewmodel.dart';

class FakeUserRepository extends UserRepository {
  FakeUserRepository(this._fetchUsers);

  final Future<List<User>> Function() _fetchUsers;

  @override
  Future<List<User>> fetchUsers() => _fetchUsers();
}

void main() {
  group('UserDirectoryViewModel', () {
    test('emits data state when users are loaded', () async {
      final viewModel = UserDirectoryViewModel(
        repository: FakeUserRepository(
          () async => const [
            User(
              id: '1',
              fullName: 'Ada Lovelace',
              email: 'ada@example.com',
              role: 'Mathématicienne',
            ),
          ],
        ),
      );

      await viewModel.loadUsers();

      expect(viewModel.viewState, UserListViewState.data);
      expect(viewModel.users, hasLength(1));
    });

    test('emits empty state when no users are returned', () async {
      final viewModel = UserDirectoryViewModel(
        repository: FakeUserRepository(() async => const []),
      );

      await viewModel.loadUsers();

      expect(viewModel.viewState, UserListViewState.empty);
      expect(viewModel.users, isEmpty);
    });

    test('keeps data state when search has no results', () async {
      final viewModel = UserDirectoryViewModel(
        repository: FakeUserRepository(
          () async => const [
            User(
              id: '1',
              fullName: 'Ada Lovelace',
              email: 'ada@example.com',
              role: 'Mathématicienne',
            ),
          ],
        ),
      );

      await viewModel.loadUsers();
      viewModel.updateSearch('zzz');

      expect(viewModel.viewState, UserListViewState.data);
      expect(viewModel.users, isEmpty);
    });

    test('emits error state when repository fails', () async {
      final viewModel = UserDirectoryViewModel(
        repository: FakeUserRepository(
          () async => throw Exception('Failed to load users'),
        ),
      );

      await viewModel.loadUsers();

      expect(viewModel.viewState, UserListViewState.error);
      expect(viewModel.errorMessage, isNotEmpty);
    });
  });
}
