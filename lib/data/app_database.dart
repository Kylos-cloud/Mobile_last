import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'db_schema.dart';

Future<Database> openCargoDb() async {
  return openDatabase(
    join(await getDatabasesPath(), DbSchema.dbName),
    version: DbSchema.version,
    onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
    onCreate: (db, version) async {
      for (final sql in DbSchema.all) {
        await db.execute(sql);
      }
    },
  );
}
