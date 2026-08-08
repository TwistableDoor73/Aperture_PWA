import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/user_model.dart';
import '../repositories/user_repository.dart';
import '../services/api_client.dart';

class SearchProvider extends ChangeNotifier {
  SearchProvider(this._userRepository);

  final UserRepository _userRepository;

  List<UserModel> _results = [];
  bool _loading = false;
  String _query = '';
  String? _error;
  Timer? _debounce;

  List<UserModel> get results => _results;
  bool get loading => _loading;
  String get query => _query;
  String? get error => _error;

  void onQueryChanged(String query) {
    _query = query;
    _debounce?.cancel();

    if (query.trim().isEmpty) {
      _results = [];
      _loading = false;
      _error = null;
      notifyListeners();
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 280), () {
      search(_query);
    });
  }

  Future<void> search(String query) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _results = await _userRepository.searchUsers(query);
    } on ApiException catch (e) {
      _error = e.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
