import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/shipment.dart';
import '../core/rules.dart';
import '../data/local/shipment_dao.dart';

class ShipmentRepository {
  final ShipmentDao dao = ShipmentDao();

  FirebaseFirestore get db => FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get items =>
      db.collection('shipments');

  CollectionReference<Map<String, dynamic>> get codes =>
      db.collection('trackingCodes');

  Shipment decode(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();

    final history = Map<String, dynamic>.from(data['history'] as Map);

    return Shipment(
      id: doc.id,
      ownerUid: data['ownerUid'],
      ownerName: data['ownerName'],
      ownerPhone: data['ownerPhone'],
      code: data['code'],
      description: data['description'],
      stage: Stage.values.byName(data['stage']),
      weight: (data['weight'] as num?)?.toDouble(),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      history: Map.unmodifiable(
        history.map(
          (key, value) =>
              MapEntry(Stage.values.byName(key), (value as Timestamp).toDate()),
        ),
      ),
    );
  }

  Stream<List<Shipment>> watch(String uid, bool admin) async* {
    final accountId = admin ? 'admin_$uid' : 'customer_$uid';

    try {
      final localItems = await dao.getAll(accountId);

      if (localItems.isNotEmpty) {
        yield localItems;
      }
    } catch (e) {
      debugPrint('SQLite read error: $e');
    }

    final Query<Map<String, dynamic>> query = admin
        ? items
        : items.where('ownerUid', isEqualTo: uid);

    final stream = query
        .snapshots(includeMetadataChanges: true)
        .where(
          (snapshot) =>
              !snapshot.metadata.hasPendingWrites &&
              !snapshot.metadata.isFromCache,
        );

    await for (final snapshot in stream) {
      final list = snapshot.docs.map(decode).toList();

      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      yield list;

      try {
        await dao.saveAll(accountId, list);
      } catch (e) {
        debugPrint('SQLite save error: $e');
      }
    }
  }

  Future<void> save(
    String uid,
    String phone,
    String name,
    String? id,
    String code,
    String description,
  ) async {
    final ref = items.doc(id);

    await db.runTransaction<void>((transaction) async {
      String? oldCode;

      if (id != null) {
        final snapshot = await transaction.get(ref);
        final data = snapshot.data();

        if (data == null ||
            data['ownerUid'] != uid ||
            data['stage'] != 'registered') {
          throw StateError('Ачаа засах боломжгүй');
        }

        oldCode = data['code'] as String;
      }

      if (oldCode != code) {
        final codeRef = codes.doc(code);

        final existing = await transaction.get(codeRef);

        if (existing.exists) {
          throw StateError('Трак код бүртгэлтэй байна');
        }

        transaction.set(codeRef, {'id': ref.id});

        if (oldCode != null) {
          transaction.delete(codes.doc(oldCode));
        }
      }

      if (id == null) {
        transaction.set(ref, {
          'ownerUid': uid,
          'ownerPhone': phone,
          'ownerName': name,
          'code': code,
          'description': description,
          'stage': 'registered',
          'weight': null,
          'createdAt': FieldValue.serverTimestamp(),
          'history': {'registered': FieldValue.serverTimestamp()},
        });
      } else {
        transaction.update(ref, {'code': code, 'description': description});
      }
    });
  }

  Future<void> remove(String uid, String id) async {
    final ref = items.doc(id);

    await db.runTransaction<void>((transaction) async {
      final snapshot = await transaction.get(ref);
      final data = snapshot.data();

      if (data == null ||
          data['ownerUid'] != uid ||
          data['stage'] != 'registered') {
        throw StateError('Ачаа устгах боломжгүй');
      }

      transaction.delete(codes.doc(data['code']));
      transaction.delete(ref);
    });
  }

  Future<void> adminChange(Shipment current, {double? kg}) async {
    final ref = items.doc(current.id);

    await db.runTransaction<void>((transaction) async {
      final snapshot = await transaction.get(ref);
      final data = snapshot.data();

      if (data == null ||
          data['stage'] != current.stage.name ||
          data['weight'] != current.weight) {
        throw StateError('Мэдээлэл өөрчлөгдсөн байна. Дахин шалгана уу');
      }

      final stage = current.stage;

      if (kg != null) {
        if (stage != Stage.warehouse || !validWeight(kg)) {
          throw StateError('Жин буруу байна');
        }

        transaction.update(ref, {'weight': kg});

        return;
      }

      if (stage == Stage.delivered) {
        throw StateError('Ачаа олгогдсон байна');
      }

      if (stage == Stage.warehouse && !validWeight(current.weight ?? 0)) {
        throw StateError('Эхлээд жин оруулна уу');
      }

      final next = Stage.values[stage.index + 1].name;

      transaction.update(ref, {
        'stage': next,
        'history.$next': FieldValue.serverTimestamp(),
      });
    });
  }
}
