import 'package:flutter/material.dart';

import '../constants/app_string.dart';

class AppValidation {
  AppValidation._();

  static final emailRegexp = RegExp(r'^[^@]+@[^@]+\.[^@]+$');

  static final passRegExp = RegExp(r'^(?=.*[a-zA-Z])(?=.*\d).{6,}$');

  static String? required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return AppString.thisFieldIsRequired;
    }
    return null;
  }

  static String? email(String? value) {
    final error = required(value);
    if (error != null) return error;

    if (!emailRegexp.hasMatch(value!)) {
      return AppString.enterValidEmail;
    }
    return null;
  }

  static String? password(String? value) {
    final error = required(value);
    if (error != null) return error;
    if (!passRegExp.hasMatch(value!)) {
      return AppString.passwordMustBeeEightCharacters;
    }
    return null;
  }

  /// Strong password check used on Sign Up, Create (reset) Password and
  /// Change Password. Every rule in [PasswordRules.all] must pass.
  static String? strongPassword(String? value) {
    final error = required(value);
    if (error != null) return error;
    if (!PasswordRules.isStrong(value!)) {
      return AppString.passwordNotStrong;
    }
    return null;
  }

  static String? confirmPassword(
    String? value,
    TextEditingController passwordController,
  ) {
    final error = required(value);
    if (error != null) return error;

    if (value != passwordController.text) {
      return AppString.thePasswordDoesNotMatch;
    }
    return null;
  }
}

/// One requirement a password must meet, e.g. "At least 8 characters".
class PasswordRule {
  PasswordRule(this.label, this._test);

  final String label;
  final bool Function(String password) _test;

  bool isMet(String password) => _test(password.trim());
}

/// The single source of truth for password strength. The checklist UI
/// (PasswordRequirements) and the form validator both read from here.
class PasswordRules {
  PasswordRules._();

  static const int minLength = 8;

  static final List<PasswordRule> all = [
    PasswordRule(
      'At least $minLength characters',
      (p) => p.length >= minLength,
    ),
    PasswordRule(
      'One uppercase letter (A-Z)',
      (p) => p.contains(RegExp(r'[A-Z]')),
    ),
    PasswordRule(
      'One lowercase letter (a-z)',
      (p) => p.contains(RegExp(r'[a-z]')),
    ),
    PasswordRule(
      'One number (0-9)',
      (p) => p.contains(RegExp(r'[0-9]')),
    ),
    PasswordRule(
      r'One special character (!@#$%^&*)',
      (p) => p.contains(RegExp(r'[^A-Za-z0-9\s]')),
    ),
  ];

  static int metCount(String password) =>
      all.where((rule) => rule.isMet(password)).length;

  static bool isStrong(String password) => metCount(password) == all.length;
}
