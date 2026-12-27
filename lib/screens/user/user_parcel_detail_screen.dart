import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/parcel.dart';
import '../../models/status_history.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_parcels_provider.dart';
import '../../utils/parcel_rules.dart';
import '../../widgets/parcel_info_card.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_timeline.dart';

/// Хэрэглэгчийн ачааны дэлгэрэнгүй: жин, үнэ, төлөвийн түүх.
class UserParcelDetailScreen extends StatefulWidget {
  const UserParcelDetailScreen({super.key, required this.parcelId});

  final int parcelId;

  @override
  State<UserParcelDetailScreen> createState() => _UserParcelDetailScreenState();
}

class _UserParcelDetailScreenState extends State<UserParcelDetailScreen> {
  Parcel? _parcel;
  List<StatusHistory> _history = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final provider = context.read<UserParcelsProvider>();
    try {
      final parcel = await provider.getParcel(widget.parcelId);
      final history = await provider.getHistory(widget.parcelId);
      if (!mounted) return;
      setState(() {
        _parcel = parcel;
        _history = history;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Алдаа гарлаа: $e';
        _isLoading = false;
      });
    }
  }

  void _retry() {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    _load();
  }

  Future<void> _edit() async {
    await context.push('/user/parcel/${widget.parcelId}/edit');
    if (!mounted) return;
    _retry(); // засварын дараа шинэчилнэ
  }

  Future<void> _delete() async {
    // Устгахын өмнө баталгаажуулна.
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ачаа устгах'),
        content: Text('${_parcel!.trackCode} ачааг устгах уу?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Болих'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Устгах'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final user = context.read<AuthProvider>().currentUser!;
    final error = await context.read<UserParcelsProvider>().deleteParcel(
      widget.parcelId,
      user.id!,
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(error ?? 'Ачаа устгагдлаа')));
    if (error == null) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final parcel = _parcel;
    final canModify =
        user != null && parcel != null && canUserModify(user, parcel);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ачааны дэлгэрэнгүй'),
        actions: [
          if (canModify) ...[
            IconButton(
              tooltip: 'Засах',
              icon: const Icon(Icons.edit),
              onPressed: _edit,
            ),
            IconButton(
              tooltip: 'Устгах',
              icon: const Icon(Icons.delete),
              onPressed: _delete,
            ),
          ],
        ],
      ),
      body: _buildBody(
        user != null && parcel != null && canViewParcel(user, parcel),
      ),
    );
  }

  Widget _buildBody(bool canView) {
    if (_isLoading) {
      return const LoadingView();
    }
    if (_error != null) {
      return ErrorView(message: _error!, onRetry: _retry);
    }
    // Өөр хүний ачааны id-г шууд бичсэн ч харуулахгүй.
    if (_parcel == null || !canView) {
      return const EmptyView(message: 'Ачаа олдсонгүй');
    }
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        ParcelInfoCard(parcel: _parcel!),
        StatusTimeline(history: _history),
        if (!canEditOrDelete(_parcel!))
          const Padding(
            padding: EdgeInsets.all(8),
            child: Text(
              'Ачаа «Бүртгүүлсэн» төлөвөөс гарсан тул засах, устгах боломжгүй.',
              style: TextStyle(color: Colors.grey),
            ),
          ),
      ],
    );
  }
}
