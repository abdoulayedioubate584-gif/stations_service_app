import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/firebase_service.dart';

class DemoUsersNotifier extends AsyncNotifier<List<Map<String, dynamic>>> {
  Future<List<Map<String, dynamic>>> _load() async {
    return FirebaseAuthService.getAllUsers();
  }

  @override
  Future<List<Map<String, dynamic>>> build() async {
    return _load();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_load);
  }

  Future<void> createUser({
    required String email,
    required String password,
    required String displayName,
    required String role,
    String? phone,
  }) async {
    await FirebaseAuthService.adminCreateUser(
      email: email,
      password: password,
      displayName: displayName,
      role: role,
      phone: phone,
    );
    await refresh();
  }

  Future<void> updateUser({
    required String email,
    String? displayName,
    String? role,
    String? phone,
    bool? active,
  }) async {
    await FirebaseAuthService.adminUpdateUser(
      email: email,
      displayName: displayName,
      role: role,
      phone: phone,
      active: active,
    );
    await refresh();
  }

  Future<void> deleteUser(String email) async {
    await FirebaseAuthService.adminDeleteUser(email);
    await refresh();
  }
}

final demoUsersProvider =
    AsyncNotifierProvider<DemoUsersNotifier, List<Map<String, dynamic>>>(
  DemoUsersNotifier.new,
);
