import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/parcel.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_parcels_provider.dart';
import '../../utils/format.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_chip.dart';

/// Хэрэглэгчийн нүүр: өөрийн ачааны жагсаалт ба нийт төлбөр.
class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({super.key});

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  @override
  void initState() {
    super.initState();
    // build дуусахаас өмнө notifyListeners дуудахгүйн тулд microtask.
    Future.microtask(_load);
  }

  Future<void> _load() async {
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;
    await context.read<UserParcelsProvider>().load(user.id!);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final provider = context.watch<UserParcelsProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text('Сайн уу, ${user?.name ?? ''}'),
        actions: [
          IconButton(
            tooltip: 'Гарах',
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthProvider>().logout(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/user/add'),
        icon: const Icon(Icons.add),
        label: const Text('Ачаа нэмэх'),
      ),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(12),
            color: Colors.indigo.shade50,
            child: ListTile(
              leading: const Icon(Icons.payments, color: Colors.indigo),
              title: const Text('Олгогдоогүй ачааны нийт төлбөр'),
              trailing: Text(
                formatMoney(provider.totalUnpaid),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Expanded(child: _buildList(provider)),
        ],
      ),
    );
  }

  Widget _buildList(UserParcelsProvider provider) {
    if (provider.isLoading) {
      return const LoadingView();
    }
    if (provider.error != null) {
      return ErrorView(message: provider.error!, onRetry: _load);
    }
    if (provider.parcels.isEmpty) {
      return const EmptyView(
        message: 'Танд ачаа алга байна.\n"Ачаа нэмэх" товчоор нэмээрэй.',
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 80),
        itemCount: provider.parcels.length,
        itemBuilder: (context, index) => _parcelTile(provider.parcels[index]),
      ),
    );
  }

  Widget _parcelTile(Parcel parcel) {
    final price = parcel.price;
    return ListTile(
      leading: const Icon(Icons.inventory_2_outlined),
      title: Text(parcel.trackCode),
      subtitle: Text(
        price == null ? 'Үнэ: жинлээгүй' : 'Үнэ: ${formatMoney(price)}',
      ),
      trailing: StatusChip(status: parcel.status),
      onTap: () => context.push('/user/parcel/${parcel.id}'),
    );
  }
}
