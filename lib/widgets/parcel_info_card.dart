import 'package:flutter/material.dart';

import '../models/parcel.dart';
import '../utils/format.dart';
import 'status_chip.dart';

/// Ачааны үндсэн мэдээлэл. Хэрэглэгч, админ хоёулаа ашиглана.
class ParcelInfoCard extends StatelessWidget {
  const ParcelInfoCard({
    super.key,
    required this.parcel,
    this.showOwner = false,
  });

  final Parcel parcel;
  final bool showOwner;

  @override
  Widget build(BuildContext context) {
    final weight = parcel.weightKg;
    final price = parcel.price;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    parcel.trackCode,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                StatusChip(status: parcel.status),
              ],
            ),
            const SizedBox(height: 8),
            Text(parcel.description),
            const Divider(height: 24),
            if (showOwner) ...[
              _row('Эзэн', parcel.ownerName ?? '-'),
              _row('Утас', parcel.ownerPhone ?? '-'),
            ],
            _row('Жин', weight == null ? 'Жинлээгүй' : '$weight кг'),
            _row('Үнэ', price == null ? '-' : formatMoney(price)),
            _row('Бүртгэсэн', formatDate(parcel.createdAt)),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(label, style: const TextStyle(color: Colors.grey)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
