import 'parcel_status.dart';

class StatusHistory {
  const StatusHistory({
    this.id,
    required this.parcelId,
    required this.status,
    required this.changedAt,
  });

  final int? id;
  final int parcelId;
  final ParcelStatus status;
  final DateTime changedAt;

  factory StatusHistory.fromMap(Map<String, Object?> map) => StatusHistory(
        id: map['id'] as int?,
        parcelId: map['parcel_id'] as int,
        status: ParcelStatus.fromName(map['status'] as String),
        changedAt: DateTime.parse(map['changed_at'] as String),
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'parcel_id': parcelId,
        'status': status.name,
        'changed_at': changedAt.toIso8601String(),
      };
}
