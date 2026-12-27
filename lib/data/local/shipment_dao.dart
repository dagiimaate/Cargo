import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../../models/shipment.dart';

class ShipmentDao {
  static Future<Database>? _database;

  Future<Database> get database {
    return _database ??= openDb();
  }

  Future<Database> openDb() async {
    final path = join(await getDatabasesPath(), 'cargo.db');

    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE shipments (
            accountId TEXT NOT NULL,
            id TEXT NOT NULL,
            ownerUid TEXT NOT NULL,
            ownerName TEXT NOT NULL,
            ownerPhone TEXT NOT NULL,
            code TEXT NOT NULL,
            description TEXT NOT NULL,
            stage TEXT NOT NULL,
            weight REAL,
            createdAt INTEGER NOT NULL,
            PRIMARY KEY (accountId, id),
            UNIQUE (accountId, code)
          )
        ''');

        await db.execute('''
          CREATE TABLE shipment_history (
            accountId TEXT NOT NULL,
            shipmentId TEXT NOT NULL,
            stage TEXT NOT NULL,
            changedAt INTEGER NOT NULL,
            PRIMARY KEY (accountId, shipmentId, stage),
            FOREIGN KEY (accountId, shipmentId)
              REFERENCES shipments(accountId, id)
              ON DELETE CASCADE
          )
        ''');
      },
    );
  }

  Future<void> saveAll(String accountId, List<Shipment> items) async {
    final db = await database;

    await db.transaction((txn) async {
      await txn.delete(
        'shipments',
        where: 'accountId = ?',
        whereArgs: [accountId],
      );

      final batch = txn.batch();

      for (final item in items) {
        batch.insert('shipments', {
          'accountId': accountId,
          'id': item.id,
          'ownerUid': item.ownerUid,
          'ownerName': item.ownerName,
          'ownerPhone': item.ownerPhone,
          'code': item.code,
          'description': item.description,
          'stage': item.stage.name,
          'weight': item.weight,
          'createdAt': item.createdAt.millisecondsSinceEpoch,
        });

        for (final entry in item.history.entries) {
          batch.insert('shipment_history', {
            'accountId': accountId,
            'shipmentId': item.id,
            'stage': entry.key.name,
            'changedAt': entry.value.millisecondsSinceEpoch,
          });
        }
      }

      await batch.commit(noResult: true);
    });
  }

  Future<List<Shipment>> getAll(String accountId) async {
    final db = await database;

    return db.transaction((txn) async {
      final rows = await txn.query(
        'shipments',
        where: 'accountId = ?',
        whereArgs: [accountId],
        orderBy: 'createdAt DESC',
      );

      final histories = await txn.query(
        'shipment_history',
        where: 'accountId = ?',
        whereArgs: [accountId],
      );

      final historyMap = <String, Map<Stage, DateTime>>{};

      for (final row in histories) {
        final id = row['shipmentId'] as String;
        final stage = Stage.values.byName(row['stage'] as String);

        final date = DateTime.fromMillisecondsSinceEpoch(
          row['changedAt'] as int,
        );

        historyMap.putIfAbsent(id, () => {})[stage] = date;
      }

      return rows.map((row) {
        final id = row['id'] as String;

        return Shipment(
          id: id,
          ownerUid: row['ownerUid'] as String,
          ownerName: row['ownerName'] as String,
          ownerPhone: row['ownerPhone'] as String,
          code: row['code'] as String,
          description: row['description'] as String,
          stage: Stage.values.byName(row['stage'] as String),
          weight: (row['weight'] as num?)?.toDouble(),
          createdAt: DateTime.fromMillisecondsSinceEpoch(
            row['createdAt'] as int,
          ),
          history: historyMap[id] ?? {},
        );
      }).toList();
    });
  }
}
