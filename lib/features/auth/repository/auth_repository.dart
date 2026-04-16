import '../models/user_model.dart';

class AuthRepository {
  Future<UserModel> login(String email, String password) async {
    await Future.delayed(const Duration(seconds: 2)); // simulate API call

    if (email == 'test@test.com' && password == '123456') {
      return UserModel(id: '1', name: 'Test User', email: email);
    }
    throw Exception('Invalid email or password');
  }

  Future<UserModel> register(String name, String email, String password) async {
    await Future.delayed(const Duration(seconds: 2));

    if (email == 'taken@test.com') {
      throw Exception('Email already in use');
    }
    return UserModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      email: email,
    );
  }

  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 500));
  }
}