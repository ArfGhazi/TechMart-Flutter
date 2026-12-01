import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:e_commerce/app/data/local/auth_service.dart';
import 'package:e_commerce/app/routes/app_pages.dart';

class LoginController extends GetxController {
  final formKey = GlobalKey<FormState>();

  late final TextEditingController emailController;
  late final TextEditingController passwordController;

  final isPasswordHidden = true.obs;
  final isLoading = false.obs;
  final isResetLoading = false.obs;

  final AuthService _authService = Get.find<AuthService>();

  String destination = Routes.HOME;

  @override
  void onInit() {
    super.onInit();

    emailController = TextEditingController();
    passwordController = TextEditingController();

    final arguments = Get.arguments;

    if (arguments is String) {
      destination = arguments;
    } else if (arguments is Map) {
      destination = arguments['destination'] as String? ?? Routes.HOME;

      final email = arguments['email'] as String?;
      if (email != null) {
        emailController.text = email;
      }
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  void togglePasswordVisibility() {
    isPasswordHidden.value = !isPasswordHidden.value;
  }

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Alamat email wajib diisi';
    }

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(value.trim())) {
      return 'Format email tidak valid';
    }

    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Kata sandi wajib diisi';
    }

    if (value.length < 6) {
      return 'Kata sandi minimal 6 karakter';
    }

    return null;
  }

  Future<void> login() async {
    if (!formKey.currentState!.validate()) return;

    isLoading.value = true;

    try {
      await _authService.login(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      Get.snackbar(
        'Login Berhasil',
        'Selamat datang kembali!',
        snackPosition: SnackPosition.BOTTOM,
      );

      Get.offAllNamed(destination);
    } on FirebaseAuthException catch (error) {
      Get.snackbar(
        'Login Gagal',
        _authService.getErrorMessage(error),
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (error) {
      Get.snackbar(
        'Terjadi Kesalahan',
        'Tidak dapat melakukan login. Silakan coba lagi.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    final trimmedEmail = email.trim();

    if (trimmedEmail.isEmpty) {
      Get.snackbar(
        'Email Kosong',
        'Masukkan alamat email terlebih dahulu.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (validateEmail(trimmedEmail) != null) {
      Get.snackbar(
        'Email Tidak Valid',
        'Masukkan alamat email dengan format yang benar.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    isResetLoading.value = true;

    try {
      await _authService.sendPasswordResetEmail(email: trimmedEmail);

      Get.snackbar(
        'Email Terkirim',
        'Silakan cek email untuk mengatur ulang kata sandi.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } on FirebaseAuthException catch (error) {
      Get.snackbar(
        'Gagal Mengirim Email',
        _authService.getErrorMessage(error),
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (error) {
      Get.snackbar(
        'Terjadi Kesalahan',
        'Gagal mengirim email reset password.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isResetLoading.value = false;
    }
  }
}
