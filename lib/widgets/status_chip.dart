import 'package:flutter/material.dart';

import '../models/parcel_status.dart';

/// Төлөвийг өнгөтэй жижиг шошгоор харуулна.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final ParcelStatus status;

  static Color colorFor(ParcelStatus status) {
    switch (status) {
      case ParcelStatus.registered:
        return Colors.grey;
      case ParcelStatus.inWarehouse:
        return Colors.orange;
      case ParcelStatus.inTransit:
        return Colors.blue;
      case ParcelStatus.arrivedUb:
        return Colors.purple;
      case ParcelStatus.delivered:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = colorFor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
