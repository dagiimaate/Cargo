import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/shipment.dart';
import '../core/rules.dart';
import '../repositories/shipment_repository.dart';
import 'auth_provider.dart';

class ShipmentProvider extends ChangeNotifier {
  final AuthProvider auth;

  final ShipmentRepository repo;

  ShipmentProvider(this.auth, {ShipmentRepository? repository})
    : repo = repository ?? ShipmentRepository() {
    auth.addListener(_onAuthChanged);
    _bind();
  }

  StreamSubscription<List<Shipment>>? _subscription;

  List<Shipment> _items = [];

  String? _uid;
  Role? _role;

  bool loading = false;
  String? error;

  int _generation = 0;
  Timer? _timer;

  void _onAuthChanged() {
    if (_uid != auth.uid || _role != auth.role) {
      retry();
    }
  }

  void retry() {
    _bind();
    notifyListeners();
  }

  void _bind() {
    final version = ++_generation;

    _timer?.cancel();
    _subscription?.cancel();

    _items = [];

    _uid = auth.uid;
    _role = auth.role;

    error = null;
    loading = auth.isLoggedIn;

    if (!auth.isLoggedIn) return;

    _timer = Timer(const Duration(seconds: 15), () {
      if (version != _generation || !loading) return;

      loading = false;
      error = 'Интернэт холболтоо шалгана уу';

      notifyListeners();
    });

    _subscription = repo
        .watch(auth.uid!, auth.isAdmin)
        .listen(
          (shipments) {
            if (version != _generation) return;

            _timer?.cancel();

            _items = List.unmodifiable(shipments);

            loading = false;
            error = null;

            notifyListeners();
          },
          onError: (Object e) {
            if (version != _generation) return;

            _timer?.cancel();

            _items = [];
            loading = false;
            error = _errorMessage(e);

            notifyListeners();
          },
        );
  }

  List<Shipment> get myShipments {
    if (auth.role != Role.customer) return [];

    return _items.where((item) => item.ownerUid == auth.uid).toList();
  }

  List<Shipment> get allShipments {
    if (!auth.isAdmin) return [];

    return List.unmodifiable(_items);
  }

  int get totalPayment {
    int total = 0;

    for (final item in myShipments) {
      if (item.stage != Stage.delivered && item.weight != null) {
        total += price(item.weight!);
      }
    }

    return total;
  }

  int get pendingCount {
    return myShipments.where((item) => item.stage != Stage.delivered).length;
  }

  Shipment? getById(String id) {
    final list = auth.isAdmin ? allShipments : myShipments;

    for (final item in list) {
      if (item.id == id) return item;
    }

    return null;
  }

  String _errorMessage(Object e) {
    if (e is StateError) {
      return e.message;
    }

    if (e is FirebaseException) {
      return 'Firebase алдаа: ${e.code}';
    }

    return 'Ачааны мэдээлэл боловсруулахад алдаа гарлаа';
  }

  Future<String?> _run(Future<void> Function() action) async {
    try {
      await action();
      return null;
    } catch (e) {
      return _errorMessage(e);
    }
  }

  Future<String?> addShipment(String code, String description) {
    return _save(null, code, description);
  }

  Future<String?> updateShipment(String id, String code, String description) {
    return _save(id, code, description);
  }

  Future<String?> _save(String? id, String code, String description) async {
    if (auth.role != Role.customer || auth.uid == null) {
      return 'Ачаа бүртгэх эрхгүй байна';
    }

    if (!validTrackingCode(code)) {
      return 'Трак код 8-20 латин үсэг, тооноос бүрдэнэ';
    }

    if (description.trim().isEmpty || description.trim().length > 1000) {
      return 'Барааны тайлбар 1-1000 тэмдэгт байна';
    }

    return _run(
      () => repo.save(
        auth.uid!,
        auth.phone!,
        auth.name!,
        id,
        normalizeCode(code),
        description.trim(),
      ),
    );
  }

  Future<String?> deleteShipment(String id) async {
    if (auth.role != Role.customer || auth.uid == null) {
      return 'Ачаа устгах эрхгүй байна';
    }

    return _run(() => repo.remove(auth.uid!, id));
  }

  Future<String?> change(Shipment item, {double? kg}) async {
    if (!auth.isAdmin) {
      return 'Админ эрх шаардлагатай';
    }

    return _run(() => repo.adminChange(item, kg: kg));
  }

  @override
  void dispose() {
    _generation++;
    _timer?.cancel();
    _subscription?.cancel();
    auth.removeListener(_onAuthChanged);
    super.dispose();
  }
}
