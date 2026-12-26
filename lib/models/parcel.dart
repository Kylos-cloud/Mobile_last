import 'parcel_status.dart';

class Parcel {
  const Parcel({
    this.id,
    required this.userId,
    required this.trackCode,
    required this.description,
    this.status = ParcelStatus.registered,
    this.weightKg,
    this.price,
    required this.createdAt,
    this.ownerName,
    this.ownerPhone,
  });

  final int? id;
  final int userId;
  final String trackCode;
  final String description;
  final ParcelStatus status;
  final double? weightKg;
  final int? price;
  final DateTime createdAt;

  // Эзний нэр, утас. Админы жагсаалтад users хүснэгттэй JOIN хийж авна.
  // parcels хүснэгтэд хадгалагдахгүй.
  final String? ownerName;
  final String? ownerPhone;

  factory Parcel.fromMap(Map<String, Object?> map) => Parcel(
    id: map['id'] as int?,
    userId: map['user_id'] as int,
    trackCode: map['track_code'] as String,
    description: map['description'] as String,
    status: ParcelStatus.fromName(map['status'] as String),
    weightKg: (map['weight_kg'] as num?)?.toDouble(),
    price: map['price'] as int?,
    createdAt: DateTime.parse(map['created_at'] as String),
    ownerName: map['owner_name'] as String?,
    ownerPhone: map['owner_phone'] as String?,
  );

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'user_id': userId,
    'track_code': trackCode,
    'description': description,
    'status': status.name,
    'weight_kg': weightKg,
    'price': price,
    'created_at': createdAt.toIso8601String(),
  };
}
