import 'package:flutter/material.dart';

import '../models/user.dart';
import '../repositories/user_repository.dart';
import '../viewmodels/user_directory_viewmodel.dart';

class UserDirectoryPage extends StatefulWidget {
  const UserDirectoryPage({super.key, this.repository});

  final UserRepository? repository;

  @override
  State<UserDirectoryPage> createState() => _UserDirectoryPageState();
}

class _UserDirectoryPageState extends State<UserDirectoryPage> {
  late final UserDirectoryViewModel _viewModel;
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _viewModel = UserDirectoryViewModel(repository: widget.repository);
    _viewModel.loadUsers();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Annuaire d’utilisateurs'),
        centerTitle: true,
      ),
      body: AnimatedBuilder(
        animation: _viewModel,
        builder: (context, _) {
          if (_viewModel.selectedUser != null) {
            return _buildDetailView(context);
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  decoration: const InputDecoration(
                    labelText: 'Rechercher',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: _viewModel.updateSearch,
                ),
              ),
              Expanded(child: _buildContent(context)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    switch (_viewModel.viewState) {
      case UserListViewState.loading:
        return const Center(child: CircularProgressIndicator());
      case UserListViewState.data:
        final users = _viewModel.users;
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('${users.length} utilisateur(s) trouvé(s)'),
              ),
            ),
            const SizedBox(height: 8),
            if (_viewModel.hasNoSearchResults)
              const Expanded(
                child: Center(
                  child: Text('Aucun résultat pour votre recherche.'),
                ),
              )
            else
              Expanded(
                child: ListView.separated(
                  itemCount: users.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final user = users[index];
                    final initials = user.fullName
                        .split(' ')
                        .take(2)
                        .map((word) => word.isNotEmpty ? word[0] : '')
                        .join()
                        .toUpperCase();

                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(
                          context,
                        ).colorScheme.primaryContainer,
                        child: Text(initials),
                      ),
                      title: Text(user.fullName),
                      subtitle: Text('${user.role} • ${user.email}'),
                      onTap: () => _viewModel.selectUser(user),
                    );
                  },
                ),
              ),
          ],
        );
      case UserListViewState.empty:
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text('Aucun utilisateur disponible.'),
          ),
        );
      case UserListViewState.error:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48),
                const SizedBox(height: 12),
                Text(_viewModel.errorMessage, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _viewModel.loadUsers,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Réessayer'),
                ),
              ],
            ),
          ),
        );
    }
  }

  Widget _buildDetailView(BuildContext context) {
    final user = _viewModel.selectedUser;
    if (user == null) {
      return const SizedBox.shrink();
    }

    if (_nameController.text != _viewModel.editedName) {
      _nameController.value = TextEditingValue(
        text: _viewModel.editedName,
        selection: TextSelection.collapsed(
          offset: _viewModel.editedName.length,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            onPressed: _viewModel.clearSelection,
            icon: const Icon(Icons.arrow_back),
          ),
          const SizedBox(height: 12),
          Text(user.fullName, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(user.email),
          const SizedBox(height: 4),
          Text(user.role),
          const SizedBox(height: 24),
          TextField(
            decoration: const InputDecoration(
              labelText: 'Nom complet',
              border: OutlineInputBorder(),
            ),
            controller: _nameController,
            onChanged: _viewModel.updateEditedName,
          ),
          const SizedBox(height: 16),
          if (_viewModel.errorMessage.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                _viewModel.errorMessage,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          FilledButton.icon(
            onPressed: _viewModel.isSaving ? null : _viewModel.saveUserName,
            icon: _viewModel.isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save),
            label: Text(
              _viewModel.isSaving ? 'Enregistrement...' : 'Enregistrer',
            ),
          ),
        ],
      ),
    );
  }
}
