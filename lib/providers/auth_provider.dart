import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/shipment.dart';
import '../core/rules.dart';

class AuthProvider extends ChangeNotifier {
  FirebaseAuth get _auth => FirebaseAuth.instance;

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  Role? role;
  String? phone;
  String? name;
  String? uid;
  String? error;

  bool loading = false;

  bool get isLoggedIn => uid != null && role != null;

  bool get isAdmin => role == Role.admin;

  String _email(String phone) {
    return '$phone@cargo.example.com';
  }

  Future<void> _loadUser(User user) async {
    final snapshot = await _db
        .collection('users')
        .doc(user.uid)
        .get(const GetOptions(source: Source.server));

    final data = snapshot.data();

    if (data == null) {
      throw StateError('Хэрэглэгчийн мэдээлэл олдсонгүй');
    }

    if (data['role'] != 'admin' && data['role'] != 'customer') {
      throw StateError('Хэрэглэгчийн эрх буруу байна');
    }

    final userPhone = data['phone'] as String;
    final userName = data['name'] as String;

    uid = user.uid;
    name = userName;
    phone = userPhone;

    role = data['role'] == 'admin' ? Role.admin : Role.customer;
  }

  Future<void> restoreSession() async {
    final user = _auth.currentUser;

    if (user == null) return;

    try {
      await _loadUser(user);
    } catch (_) {
      error = 'Бүртгэлийн мэдээлэл ачаалж чадсангүй';
    }

    notifyListeners();
  }

  Future<bool> register(String name, String phone, String password) async {
    if (loading) return false;

    if (name.trim().isEmpty) {
      error = 'Нэрээ оруулна уу';
      return false;
    }

    if (!validPhone(phone)) {
      error = 'Утасны дугаар буруу байна';
      return false;
    }

    if (!validPassword(password)) {
      error = 'Нууц үг хамгийн багадаа 6 тэмдэгт байна';
      return false;
    }

    loading = true;
    error = null;
    notifyListeners();

    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: _email(phone),
        password: password,
      );

      final user = credential.user!;

      await _db.collection('users').doc(user.uid).set({
        'name': name.trim(),
        'phone': phone,
        'role': 'customer',
      });

      await _auth.signOut();

      return true;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'email-already-in-use':
          error = 'Утасны дугаар бүртгэлтэй байна';
          break;
        case 'weak-password':
          error = 'Нууц үг хэтэрхий сул байна';
          break;
        case 'network-request-failed':
          error = 'Интернэт холболтоо шалгана уу';
          break;
        default:
          error = 'Бүртгэл үүсгэхэд алдаа гарлаа';
      }

      return false;
    } catch (_) {
      error = 'Хэрэглэгчийн мэдээлэл хадгалахад алдаа гарлаа';
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String phone, String password) async {
    if (loading) return false;

    if (!validPhone(phone.trim()) || password.isEmpty) {
      error = 'Утас, нууц үгээ зөв оруулна уу';
      return false;
    }

    loading = true;
    error = null;
    notifyListeners();

    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: _email(phone.trim()),
        password: password,
      );

      await _loadUser(credential.user!);

      return true;
    } on FirebaseAuthException catch (e) {
      debugPrint('Firebase error: ${e.code}');

      switch (e.code) {
        case 'invalid-credential':
        case 'wrong-password':
        case 'user-not-found':
          error = 'Утас эсвэл нууц үг буруу байна';
          break;
        case 'network-request-failed':
          error = 'Интернэт холболтоо шалгана уу';
          break;
        case 'too-many-requests':
          error = 'Түр хүлээгээд дахин оролдоно уу';
          break;
        case 'user-disabled':
          error = 'Бүртгэл идэвхгүй байна';
          break;
        default:
          error = 'Нэвтрэхэд алдаа гарлаа';
      }

      return false;
    } catch (e) {
      debugPrint('Login error: $e');
      error = 'Хэрэглэгчийн мэдээлэл уншихад алдаа гарлаа';
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<String?> updateName(String newName) async {
    final value = newName.trim();

    if (value.isEmpty || value.length > 50) {
      return 'Нэр 1-50 тэмдэгттэй байна';
    }

    final user = _auth.currentUser;

    if (user == null || user.uid != uid) {
      return 'Дахин нэвтэрнэ үү';
    }

    try {
      await _db.collection('users').doc(user.uid).update({'name': value});

      if (uid == user.uid) {
        name = value;
        notifyListeners();
      }

      return null;
    } catch (_) {
      return 'Нэр шинэчлэхэд алдаа гарлаа';
    }
  }

  Future<String?> changePassword(String oldPassword, String newPassword) async {
    final user = _auth.currentUser;

    if (user == null || user.email == null || user.uid != uid) {
      return 'Дахин нэвтэрнэ үү';
    }

    if (oldPassword.isEmpty) {
      return 'Одоогийн нууц үгээ оруулна уу';
    }

    if (!validPassword(newPassword)) {
      return 'Шинэ нууц үг хамгийн багадаа 6 тэмдэгт байна';
    }

    if (oldPassword == newPassword) {
      return 'Шинэ нууц үг өмнөхөөс ялгаатай байна';
    }

    try {
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: oldPassword,
      );

      await user.reauthenticateWithCredential(credential);

      await user.updatePassword(newPassword);

      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'wrong-password':
        case 'invalid-credential':
          return 'Одоогийн нууц үг буруу байна';
        case 'weak-password':
          return 'Шинэ нууц үг хэтэрхий сул байна';
        case 'network-request-failed':
          return 'Интернэт холболтоо шалгана уу';
        case 'too-many-requests':
          return 'Түр хүлээгээд дахин оролдоно уу';
        default:
          return 'Нууц үг солиход алдаа гарлаа';
      }
    } catch (_) {
      return 'Нууц үг солиход алдаа гарлаа';
    }
  }

  Future<void> logout() async {
    await _auth.signOut();

    uid = null;
    phone = null;
    name = null;
    role = null;
    error = null;

    notifyListeners();
  }
}
