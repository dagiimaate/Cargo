import 'package:flutter/material.dart';

import '../models/shipment.dart';
import '../core/rules.dart';

class AuthProvider extends ChangeNotifier {
  Role? role;
  String? phone;

  bool get isLoggedIn => role != null;
  bool get isAdmin => role == Role.admin;

  final Map<String, String> users = {'99000000': 'Admin123'};

  bool register(String name, String phone, String password) {
    if (name.trim().isEmpty ||
        !validPhone(phone) ||
        !validPassword(password) ||
        users.containsKey(phone)) {
      return false;
    }

    users[phone] = password;
    return true;
  }

  bool login(String phone, String password) {
    if (users[phone] != password) return false;

    this.phone = phone;
    role = phone == '99000000' ? Role.admin : Role.customer;
    notifyListeners();
    return true;
  }

  void logout() {
    phone = null;
    role = null;
    notifyListeners();
  }
}
