import 'package:flutter/foundation.dart';

import '../models/user.dart';
import '../repositories/user_repository.dart';

enum UserListViewState { loading, data, empty, error }

class UserDirectoryViewModel extends ChangeNotifier {
  UserDirectoryViewModel({UserRepository? repository})
    : _repository = repository ?? UserRepository();

  final UserRepository _repository;

  List<User> _allUsers = [];
  List<User> _filteredUsers = [];
  UserListViewState _viewState = UserListViewState.loading;
  String _searchText = '';
  String _errorMessage = '';
  User? _selectedUser;
  String _editedName = '';
  bool _isSaving = false;
  bool _isSavingError = false;

  List<User> get users => _filteredUsers;
  bool get isLoading => _viewState == UserListViewState.loading;
  UserListViewState get viewState => _viewState;
  String get searchText => _searchText;
  String get errorMessage => _errorMessage;
  User? get selectedUser => _selectedUser;
  String get editedName => _editedName;
  bool get isSaving => _isSaving;
  bool get isSavingError => _isSavingError;
  bool get hasNoSearchResults =>
      _searchText.trim().isNotEmpty &&
      _filteredUsers.isEmpty &&
      _allUsers.isNotEmpty;

  Future<void> loadUsers() async {
    _viewState = UserListViewState.loading;
    _errorMessage = '';
    notifyListeners();

    try {
      _allUsers = await _repository.fetchUsers();
      _applyFilter();
      _viewState = _allUsers.isEmpty
          ? UserListViewState.empty
          : UserListViewState.data;
    } catch (error) {
      _errorMessage =
          'Impossible de charger les utilisateurs. Veuillez reessayer plus tard.';
      _viewState = UserListViewState.error;
    }

    notifyListeners();
  }

  void updateSearch(String value) {
    _searchText = value;
    _applyFilter();
  }

  void selectUser(User user) {
    _selectedUser = user;
    _editedName = user.fullName;
    notifyListeners();
  }

  void updateEditedName(String value) {
    _editedName = value;
    notifyListeners();
  }

  Future<void> saveUserName() async {
    if (_selectedUser == null) return;

    final trimmed = _editedName.trim();
    if (trimmed.isEmpty || trimmed.length < 2) {
      _errorMessage = 'Le nom doit contenir au moins 2 caractères.';
      _isSavingError = true;
      notifyListeners();
      return;
    }

    _isSaving = true;
    _isSavingError = false;
    _errorMessage = '';
    notifyListeners();

    try {
      await Future<void>.delayed(const Duration(milliseconds: 300));

      final updatedUser = User(
        id: _selectedUser!.id,
        fullName: trimmed,
        email: _selectedUser!.email,
        role: _selectedUser!.role,
      );

      _allUsers = _allUsers.map((user) {
        return user.id == updatedUser.id ? updatedUser : user;
      }).toList();
      _applyFilter();
      _selectedUser = updatedUser;
    } catch (error) {
      _errorMessage = 'La sauvegarde a échoué. Veuillez réessayer.';
      _isSavingError = true;
    }

    _isSaving = false;
    notifyListeners();
  }

  void clearSelection() {
    _selectedUser = null;
    _editedName = '';
    _errorMessage = '';
    _isSavingError = false;
    notifyListeners();
  }

  void _applyFilter() {
    final query = _searchText.trim().toLowerCase();

    if (query.isEmpty) {
      _filteredUsers = List.from(_allUsers);
      _viewState = _allUsers.isEmpty
          ? UserListViewState.empty
          : UserListViewState.data;
      notifyListeners();
      return;
    }

    _filteredUsers = _allUsers.where((user) {
      return user.fullName.toLowerCase().contains(query) ||
          user.email.toLowerCase().contains(query) ||
          user.role.toLowerCase().contains(query);
    }).toList();

    if (_allUsers.isEmpty) {
      _viewState = UserListViewState.empty;
    } else {
      _viewState = UserListViewState.data;
    }

    notifyListeners();
  }
}
