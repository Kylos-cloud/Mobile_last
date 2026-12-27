import 'package:flutter/material.dart';

import '../models/parcel_status.dart';
import '../models/status_history.dart';
import '../utils/format.dart';

/// Төлөвийн түүх: 5 шат, хүрсэн шат бүрт орсон огноо.
class StatusTimeline extends StatelessWidget {
  const StatusTimeline({super.key, required this.history});

  final List<StatusHistory> history;

  /// Тухайн төлөвт орсон огноо, ороогүй бол null.
  DateTime? _dateFor(ParcelStatus status) {
    for (final h in history) {
      if (h.status == status) {
        return h.changedAt;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          const ListTile(
            title: Text(
              'Төлөвийн түүх',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          for (final status in ParcelStatus.values) _step(status),
        ],
      ),
    );
  }

  Widget _step(ParcelStatus status) {
    final date = _dateFor(status);
    final reached = date != null;
    return ListTile(
      dense: true,
      leading: Icon(
        reached ? Icons.check_circle : Icons.radio_button_unchecked,
        color: reached ? Colors.green : Colors.grey,
      ),
      title: Text(status.label),
      trailing: Text(reached ? formatDate(date) : '—'),
    );
  }
}
