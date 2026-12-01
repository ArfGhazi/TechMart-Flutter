import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class AuthService extends GetxService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  StreamSubscription<User?>? _authSubscription;

  final RxBool isLoggedIn = false.obs;
  final RxString userName = ''.obs;
  final RxString userEmail = ''.obs;
  final RxString currentUserEmail = ''.obs;
  final RxString currentUserId = ''.obs;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  bool get isAuthenticated => _auth.currentUser != null;

  Future<AuthService> init() async {
    _updateUser(_auth.currentUser);

    _authSubscription = authStateChanges.listen(_updateUser);

    return this;
  }

  void _updateUser(User? user) {
    isLoggedIn.value = user != null;

    userName.value = user?.displayName ?? user?.email?.split('@').first ?? '';

    userEmail.value = user?.email ?? '';
    currentUserEmail.value = user?.email ?? '';
    currentUserId.value = user?.uid ?? '';
  }

  Future<UserCredential> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    await credential.user?.updateDisplayName(name.trim());
    await credential.user?.reload();

    _updateUser(_auth.currentUser);

    return credential;
  }

  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    _updateUser(credential.user);

    return credential;
  }

  Future<void> logout() async {
    await _auth.signOut();

    _updateUser(null);
  }

  Future<void> sendPasswordResetEmail({required String email}) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  String getErrorMessage(FirebaseAuthException error) {
    switch (error.code) {
      case 'user-not-found':
        return 'Akun dengan email tersebut tidak ditemukan.';

      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi salah.';

      case 'email-already-in-use':
        return 'Email sudah digunakan.';

      case 'invalid-email':
        return 'Format email tidak valid.';

      case 'weak-password':
        return 'Kata sandi terlalu lemah.';

      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi nanti.';

      case 'network-request-failed':
        return 'Periksa koneksi internet kamu.';

      case 'operation-not-allowed':
        return 'Metode autentikasi belum diaktifkan di Firebase.';

      default:
        return error.message ?? 'Terjadi kesalahan autentikasi.';
    }
  }

  @override
  void onClose() {
    _authSubscription?.cancel();
    super.onClose();
  }
}
