import 'package:flutter/material.dart';

import 'repositories/user_repository.dart';
import 'views/user_directory_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.repository});

  final UserRepository? repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Annuaire d’utilisateurs',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: UserDirectoryPage(repository: repository),
    );
  }
}
