/// SQLite хүснэгтийн схем.
class DbSchema {
  static const dbName = 'cargo.db';
  static const version = 1;

  static const createUsers = '''
CREATE TABLE users (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  phone TEXT NOT NULL UNIQUE,
  password_hash TEXT NOT NULL,
  role TEXT NOT NULL CHECK (role IN ('user', 'admin'))
)''';

  static const createParcels = '''
CREATE TABLE parcels (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  track_code TEXT NOT NULL UNIQUE,
  description TEXT NOT NULL,
  status TEXT NOT NULL,
  weight_kg REAL,
  price INTEGER,
  created_at TEXT NOT NULL
)''';

  static const createStatusHistory = '''
CREATE TABLE status_history (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  parcel_id INTEGER NOT NULL REFERENCES parcels(id) ON DELETE CASCADE,
  status TEXT NOT NULL,
  changed_at TEXT NOT NULL
)''';

  static const all = [createUsers, createParcels, createStatusHistory];
}
