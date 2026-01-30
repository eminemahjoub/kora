import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../api/api_client.dart';

class AuthUser {
  final String id;
  final String email;
  final String name;
  final String role;

  AuthUser({required this.id, required this.email, required this.name, required this.role});
}

final authStateProvider = StateNotifierProvider<AuthNotifier, AsyncValue<AuthUser?>>((ref) {
  return AuthNotifier();
});

class AuthNotifier extends StateNotifier<AsyncValue<AuthUser?>> {
  AuthNotifier() : super(const AsyncValue.loading()) {
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final token = await ApiClient.getToken();
    if (token == null) {
      state = const AsyncValue.data(null);
      return;
    }
    try {
      final res = await ApiClient.instance.dio.get('/users/profile');
      final d = res.data as Map<String, dynamic>;
      state = AsyncValue.data(AuthUser(
        id: d['id'] as String,
        email: d['email'] as String,
        name: d['name'] as String,
        role: d['role'] as String? ?? 'player',
      ));
    } catch (_) {
      await ApiClient.clearToken();
      state = const AsyncValue.data(null);
    }
  }

  Future<void> login(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final res = await ApiClient.instance.dio.post('/auth/login', data: {'email': email, 'password': password});
      final d = res.data as Map<String, dynamic>;
      await ApiClient.saveToken(d['token'] as String);
      final u = d['user'] as Map<String, dynamic>;
      state = AsyncValue.data(AuthUser(
        id: u['id'] as String,
        email: u['email'] as String,
        name: u['name'] as String,
        role: u['role'] as String? ?? 'player',
      ));
    } on DioException catch (e) {
      final msg = (e.response?.data as Map<String, dynamic>?)?['error'] ?? 'Login failed';
      state = AsyncValue.error(msg, StackTrace.current);
    }
  }

  Future<void> register(String email, String password, String name, {String? phone}) async {
    state = const AsyncValue.loading();
    try {
      final res = await ApiClient.instance.dio.post('/auth/register', data: {
        'email': email,
        'password': password,
        'name': name,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
      });
      final d = res.data as Map<String, dynamic>;
      await ApiClient.saveToken(d['token'] as String);
      final u = d['user'] as Map<String, dynamic>;
      state = AsyncValue.data(AuthUser(
        id: u['id'] as String,
        email: u['email'] as String,
        name: u['name'] as String,
        role: u['role'] as String? ?? 'player',
      ));
    } on DioException catch (e) {
      final msg = (e.response?.data as Map<String, dynamic>?)?['error'] ?? 'Registration failed';
      state = AsyncValue.error(msg, StackTrace.current);
    }
  }

  Future<void> logout() async {
    await ApiClient.clearToken();
    state = const AsyncValue.data(null);
  }

  void refresh() => _checkAuth();
}
