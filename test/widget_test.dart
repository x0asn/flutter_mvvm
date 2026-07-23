import 'package:flutter/material.dart';
import 'package:flutter_mvvm/main.dart';
import 'package:flutter_mvvm/models/user.dart';
import 'package:flutter_mvvm/repositories/user_repository.dart';
import 'package:flutter_test/flutter_test.dart';

class TestUserRepository extends UserRepository {
  @override
  Future<List<User>> fetchUsers() async {
    return const [
      User(
        id: '1',
        fullName: 'Ada Lovelace',
        email: 'ada@example.com',
        role: 'Mathématicienne',
      ),
      User(
        id: '2',
        fullName: 'Grace Hopper',
        email: 'grace@example.com',
        role: 'Informaticienne',
      ),
    ];
  }
}

void main() {
  testWidgets('shows users and filters by search', (tester) async {
    await tester.pumpWidget(MyApp(repository: TestUserRepository()));
    await tester.pumpAndSettle();

    expect(find.text('Annuaire d’utilisateurs'), findsOneWidget);
    expect(find.text('Ada Lovelace'), findsOneWidget);
    expect(find.text('Grace Hopper'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Ada');
    await tester.pumpAndSettle();

    expect(find.text('Ada Lovelace'), findsOneWidget);
    expect(find.text('Grace Hopper'), findsNothing);
  });
}
