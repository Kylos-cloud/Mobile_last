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

  // Төлөв нь ParcelStatus enum-ийн нэрүүдийн аль нэг байна.
  // Жин 0-ээс их, 1000 кг хүртэл. Жин, үнэ жинлэхээс өмнө NULL.
  static const createParcels = '''
CREATE TABLE parcels (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  track_code TEXT NOT NULL UNIQUE,
  description TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'registered'
    CHECK (status IN ('registered', 'inWarehouse', 'inTransit', 'arrivedUb', 'delivered')),
  weight_kg REAL CHECK (weight_kg IS NULL OR (weight_kg > 0 AND weight_kg <= 1000)),
  price INTEGER CHECK (price IS NULL OR price >= 0),
  created_at TEXT NOT NULL
)''';

  static const createStatusHistory = '''
CREATE TABLE status_history (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  parcel_id INTEGER NOT NULL REFERENCES parcels(id) ON DELETE CASCADE,
  status TEXT NOT NULL
    CHECK (status IN ('registered', 'inWarehouse', 'inTransit', 'arrivedUb', 'delivered')),
  changed_at TEXT NOT NULL
)''';

  // Хэрэглэгчийн ачаа, ачааны түүхийг хурдан хайхад зориулсан index.
  static const indexParcelsUser =
      'CREATE INDEX idx_parcels_user ON parcels(user_id)';
  static const indexHistoryParcel =
      'CREATE INDEX idx_history_parcel ON status_history(parcel_id)';

  static const all = [
    createUsers,
    createParcels,
    createStatusHistory,
    indexParcelsUser,
    indexHistoryParcel,
  ];
}
