import 'package:supabase_flutter/supabase_flutter.dart';

class AuthSupa {

  final supaAuth=Supabase.instance.client.auth;

  Future<AuthResponse> signUp(String email, String pass) async {
    return await supaAuth.signUp(
      email: email,
      password: pass,
    );
  }

  Future<AuthResponse> login(String email, String pass) async {
    return await supaAuth.signInWithPassword(
      email: email,
      password: pass,
    );
  }

  Future<void> logout() async {
    await supaAuth.signOut();
  }


}