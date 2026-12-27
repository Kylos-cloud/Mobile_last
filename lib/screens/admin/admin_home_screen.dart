import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/parcel.dart';
import '../../models/parcel_status.dart';
import '../../providers/admin_parcels_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/format.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_chip.dart';

/// Админы нүүр: бүх ачаа, хайлт, төлвөөр шүүлт, төлөв тус бүрийн тоо.
class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() => context.read<AdminParcelsProvider>().load();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminParcelsProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Админ · Бүх ачаа'),
        actions: [
          IconButton(
            tooltip: 'Гарах',
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthProvider>().logout(),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Трак код эсвэл эзний утсаар хайх',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    provider.setSearch('');
                  },
                ),
              ),
              onChanged: provider.setSearch,
            ),
          ),
          _buildFilterChips(provider),
          Expanded(child: _buildList(provider)),
        ],
      ),
    );
  }

  /// Төлвөөр шүүх товчнууд, тус бүр дээр ачааны тоо.
  Widget _buildFilterChips(AdminParcelsProvider provider) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Row(
        children: [
          ChoiceChip(
            label: Text('Бүгд (${provider.totalCount})'),
            selected: provider.filter == null,
            onSelected: (_) => provider.setFilter(null),
          ),
          for (final status in ParcelStatus.values)
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: ChoiceChip(
                label: Text(
                  '${status.label} (${provider.counts[status] ?? 0})',
                ),
                selected: provider.filter == status,
                onSelected: (_) => provider.setFilter(status),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildList(AdminParcelsProvider provider) {
    if (provider.isLoading && provider.parcels.isEmpty) {
      return const LoadingView();
    }
    if (provider.error != null) {
      return ErrorView(message: provider.error!, onRetry: _load);
    }
    if (provider.parcels.isEmpty) {
      return const EmptyView(message: 'Ачаа олдсонгүй');
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        itemCount: provider.parcels.length,
        itemBuilder: (context, index) => _parcelTile(provider.parcels[index]),
      ),
    );
  }

  Widget _parcelTile(Parcel parcel) {
    final price = parcel.price;
    return ListTile(
      isThreeLine: true,
      leading: const Icon(Icons.inventory_2_outlined),
      title: Text(parcel.trackCode),
      subtitle: Text(
        '${parcel.ownerName} · ${parcel.ownerPhone}\n'
        '${price == null ? 'Жинлээгүй' : formatMoney(price)}',
      ),
      trailing: StatusChip(status: parcel.status),
      onTap: () => context.push('/admin/parcel/${parcel.id}'),
    );
  }
}
