import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/parcel.dart';
import '../../models/status_history.dart';
import '../../providers/admin_parcels_provider.dart';
import '../../utils/format.dart';
import '../../utils/parcel_rules.dart';
import '../../utils/price.dart';
import '../../utils/validators.dart';
import '../../widgets/parcel_info_card.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_timeline.dart';

/// Админ: ачааны дэлгэрэнгүй, жин бүртгэх, төлөв урагшлуулах.
class AdminParcelScreen extends StatefulWidget {
  const AdminParcelScreen({super.key, required this.parcelId});

  final int parcelId;

  @override
  State<AdminParcelScreen> createState() => _AdminParcelScreenState();
}

class _AdminParcelScreenState extends State<AdminParcelScreen> {
  final _formKey = GlobalKey<FormState>();
  final _weightController = TextEditingController();

  Parcel? _parcel;
  List<StatusHistory> _history = [];
  bool _isLoading = true;
  bool _isBusy = false; // хадгалж байх үед товчийг идэвхгүй болгоно
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final provider = context.read<AdminParcelsProvider>();
    try {
      final parcel = await provider.getParcel(widget.parcelId);
      final history = await provider.getHistory(widget.parcelId);
      if (!mounted) return;
      setState(() {
        _parcel = parcel;
        _history = history;
        _isLoading = false;
        _weightController.text = parcel?.weightKg?.toString() ?? '';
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

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _saveWeight() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final weight = parseWeight(_weightController.text)!;
    setState(() => _isBusy = true);
    final error = await context.read<AdminParcelsProvider>().setWeight(
      widget.parcelId,
      weight,
    );
    if (!mounted) return;
    setState(() => _isBusy = false);
    _showMessage(error ?? 'Жин хадгалагдлаа');
    await _load();
  }

  Future<void> _advance() async {
    setState(() => _isBusy = true);
    final error = await context.read<AdminParcelsProvider>().advanceStatus(
      widget.parcelId,
    );
    if (!mounted) return;
    setState(() => _isBusy = false);
    // Дүрэм зөрчвөл (жишээ нь жингүй) алдааны мессеж гарна.
    _showMessage(error ?? 'Төлөв шинэчлэгдлээ');
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ачаа удирдах')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const LoadingView();
    }
    if (_error != null) {
      return ErrorView(message: _error!, onRetry: _retry);
    }
    final parcel = _parcel;
    if (parcel == null) {
      return const EmptyView(message: 'Ачаа олдсонгүй');
    }

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        ParcelInfoCard(parcel: parcel, showOwner: true),
        if (canSetWeight(parcel)) _buildWeightCard(),
        _buildAdvanceButton(parcel),
        StatusTimeline(history: _history),
      ],
    );
  }

  Widget _buildWeightCard() {
    // Бичиж байхад үнийг шууд бодож харуулна.
    final weight = parseWeight(_weightController.text);
    final isValid = validateWeight(_weightController.text) == null;
    final previewPrice = isValid ? calculatePrice(weight!, tariffPerKg) : null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Жин бүртгэх',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _weightController,
                decoration: const InputDecoration(
                  labelText: 'Жин (кг)',
                  border: OutlineInputBorder(),
                  suffixText: 'кг',
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: validateWeight,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              Text(
                'Тариф: ${formatMoney(tariffPerKg)}/кг · '
                'Үнэ: ${previewPrice == null ? '-' : formatMoney(previewPrice)}',
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: _isBusy ? null : _saveWeight,
                child: const Text('Жин хадгалах'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAdvanceButton(Parcel parcel) {
    final next = parcel.status.next;
    if (next == null) {
      return const Card(
        child: ListTile(
          leading: Icon(Icons.check_circle, color: Colors.green),
          title: Text('Ачаа олгогдсон'),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: FilledButton.icon(
        onPressed: _isBusy ? null : _advance,
        icon: const Icon(Icons.arrow_forward),
        label: Text('«${next.label}» болгох'),
      ),
    );
  }
}
